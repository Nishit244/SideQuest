package com.sidequest.servlet;

import com.sidequest.model.StudentProfile;
import com.sidequest.service.AuthService;
import com.sidequest.service.SideQuestStore;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Pattern;

@WebServlet(urlPatterns = {"/auth", ""})
public class AuthServlet extends HttpServlet {
    private static final Pattern EMAIL = Pattern.compile("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");
    private static final Set<String> ALLOWED_DEMO_HANDLES = new HashSet<>(Arrays.asList("@aditya.cs", "@riya.design"));

    private AuthService auth() {
        synchronized (getServletContext()) {
            AuthService service = (AuthService) getServletContext().getAttribute(AuthService.CONTEXT_ATTR);
            if (service == null) {
                service = new AuthService();
                getServletContext().setAttribute(AuthService.CONTEXT_ATTR, service);
            }
            return service;
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        HttpSession existing = req.getSession(false);
        String mode = req.getParameter("mode");
        boolean hasSessionFlags = existing != null && (
                Boolean.TRUE.equals(existing.getAttribute("loggedIn"))
                        || Boolean.TRUE.equals(existing.getAttribute("demoMode"))
                        || existing.getAttribute("userHandle") instanceof String
        );
        if (hasSessionFlags) {
            if (store != null && com.sidequest.service.SessionUser.get(req, store) != null) {
                resp.sendRedirect(req.getContextPath() + "/home");
                return;
            }
            existing.invalidate();
        }
        String authMode = "register".equals(mode) ? "register" : "login";
        req.setAttribute("authMode", authMode);
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);

        if ("demo".equals(action)) {
            String demoHandle = trim(req.getParameter("demoHandle"));
            if (!demoHandle.isEmpty() && !ALLOWED_DEMO_HANDLES.contains(demoHandle.toLowerCase(Locale.ROOT))) {
                resp.sendRedirect(req.getContextPath() + "/auth");
                return;
            }
            StudentProfile demo = !demoHandle.isEmpty() ? store.findProfile(demoHandle) : store.getDemoUser();
            if (demo == null) demo = store.getDemoUser();
            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();
            HttpSession session = req.getSession(true);
            session.setAttribute("user", demo);
            session.setAttribute("userHandle", demo.getHandle());
            session.setAttribute("userFirstName", firstName(demo));
            session.setAttribute("workspaceMode", demo.isLead() ? "lead" : "peer");
            session.setAttribute("loggedIn", Boolean.TRUE);
            session.setAttribute("demoMode", Boolean.TRUE);
            session.setMaxInactiveInterval(30 * 60);
            resp.sendRedirect(req.getContextPath() + "/home");
            return;
        }

        if ("register".equals(action)) {
            String name = trim(req.getParameter("name"));
            String handle = trim(req.getParameter("handle")).replaceFirst("^@+", "").toLowerCase();
            String email = trim(req.getParameter("email")).toLowerCase();
            String password = req.getParameter("password");
            String confirm = req.getParameter("confirmPassword");
            String role = StudentProfile.ROLE_PEER;
            if (name.length() < 2 || name.length() > 60 || !handle.matches("[A-Za-z0-9_.]{3,24}")
                    || !EMAIL.matcher(email).matches() || password == null || password.length() < 8
                    || password.length() > 128 || !password.equals(confirm)) {
                req.setAttribute("authMode", "register");
                req.setAttribute("error", "Check your details. Use a 3–24 character handle and a password of at least 8 characters.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }
            StudentProfile profile = auth().register(name, handle, email, password, role, store);
            if (profile == null) {
                req.setAttribute("authMode", "register");
                req.setAttribute("error", "That handle or email is already registered, or the handle is unavailable.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }
            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();
            HttpSession session = req.getSession(true);
            session.setAttribute("user", profile);
            session.setAttribute("userHandle", profile.getHandle());
            session.setAttribute("userFirstName", firstName(profile));
            session.setAttribute("workspaceMode", profile.isLead() ? "lead" : "peer");
            session.setAttribute("loggedIn", Boolean.TRUE);
            session.setAttribute("demoMode", Boolean.FALSE);
            session.setMaxInactiveInterval(30 * 60);
            resp.sendRedirect(req.getContextPath() + "/home");
            return;
        }

        if ("login".equals(action)) {
            String identity = req.getParameter("identity");
            if (identity == null || identity.trim().isEmpty()) {
                identity = req.getParameter("identifier");
            }
            if (identity == null || identity.trim().isEmpty()) {
                identity = req.getParameter("email");
            }
            StudentProfile profile = auth().authenticate(identity, req.getParameter("password"), store);
            if (profile == null) {
                req.setAttribute("authMode", "login");
                req.setAttribute("error", "Invalid email/handle or password.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }
            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();
            HttpSession session = req.getSession(true);
            session.setAttribute("user", profile);
            session.setAttribute("userHandle", profile.getHandle());
            session.setAttribute("userFirstName", firstName(profile));
            session.setAttribute("workspaceMode", profile.isLead() ? "lead" : "peer");
            session.setAttribute("loggedIn", Boolean.TRUE);
            session.setAttribute("demoMode", "@aditya.cs".equalsIgnoreCase(profile.getHandle()) || "@riya.design".equalsIgnoreCase(profile.getHandle()));
            session.setMaxInactiveInterval(30 * 60);
            resp.sendRedirect(req.getContextPath() + "/home");
            return;
        }
        resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
    }

    private String trim(String value) { return value == null ? "" : value.trim(); }

    private String firstName(StudentProfile profile) {
        if (profile == null) return "Explorer";
        String display = trim(profile.getDisplayName());
        if (!display.isEmpty()) {
            int space = display.indexOf(' ');
            return space > 0 ? display.substring(0, space) : display;
        }
        String handle = trim(profile.getHandle());
        return handle.isEmpty() ? "Explorer" : handle;
    }
}
