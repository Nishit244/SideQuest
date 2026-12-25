package com.sidequest.servlet;

import com.sidequest.model.StudentProfile;
import com.sidequest.service.AuthService;
import com.sidequest.service.SideQuestStore;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.regex.Pattern;

@WebServlet("/auth")
public class AuthServlet extends HttpServlet {
    private static final Pattern EMAIL = Pattern.compile("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");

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
        String page = "register".equals(req.getParameter("mode")) ? "register.jsp" : "login.jsp";
        req.getRequestDispatcher("/" + page).forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);

        if ("register".equals(action)) {
            String name = trim(req.getParameter("name"));
            String handle = trim(req.getParameter("handle"));
            String email = trim(req.getParameter("email"));
            String password = req.getParameter("password");
            String confirm = req.getParameter("confirmPassword");
            if (name.length() < 2 || name.length() > 60 || !handle.matches("[A-Za-z0-9_.]{3,24}")
                    || !EMAIL.matcher(email).matches() || password == null || password.length() < 8
                    || password.length() > 128 || !password.equals(confirm)) {
                req.setAttribute("error", "Check your details. Use a 3–24 character handle and a password of at least 8 characters.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }
            StudentProfile profile = auth().register(name, handle, email, password, store);
            if (profile == null) {
                req.setAttribute("error", "That handle or email is already registered, or the handle is unavailable.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }
            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();
            HttpSession session = req.getSession(true);
            session.setAttribute("userHandle", profile.getHandle());
            session.setMaxInactiveInterval(30 * 60);
            resp.sendRedirect(req.getContextPath() + "/home");
            return;
        }

        if ("login".equals(action)) {
            StudentProfile profile = auth().authenticate(req.getParameter("identity"),
                    req.getParameter("password"), store);
            if (profile == null) {
                req.setAttribute("error", "Invalid email/handle or password.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }
            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();
            HttpSession session = req.getSession(true);
            session.setAttribute("userHandle", profile.getHandle());
            session.setMaxInactiveInterval(30 * 60);
            resp.sendRedirect(req.getContextPath() + "/home");
            return;
        }
        resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
    }

    private String trim(String value) { return value == null ? "" : value.trim(); }
}
