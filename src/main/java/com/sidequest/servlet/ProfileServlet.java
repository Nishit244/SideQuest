package com.sidequest.servlet;

import com.sidequest.model.Quest;
import com.sidequest.model.StudentProfile;
import com.sidequest.service.SideQuestStore;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Renders the Instagram-style Story-Card profile page for any campus student handle.
 */
@WebServlet(name = "com.sidequest.servlet.ProfileServlet", urlPatterns = {"/profile"})
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        HttpSession session = req.getSession(false);
        boolean loggedIn = session != null && (
                Boolean.TRUE.equals(session.getAttribute("loggedIn"))
                        || Boolean.TRUE.equals(session.getAttribute("demoMode"))
        );
        StudentProfile currentUser = com.sidequest.service.SessionUser.get(req, store);
        if (!loggedIn || currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/auth");
            return;
        }

        String handleParam = req.getParameter("handle");
        StudentProfile profile = (handleParam == null || handleParam.trim().isEmpty())
                ? currentUser
                : store.getProfile(handleParam);
        if (profile == null) {
            resp.sendRedirect(req.getContextPath() + "/home");
            return;
        }
        boolean isOwnProfile = profile.getHandle().equalsIgnoreCase(currentUser.getHandle());
        boolean testWithoutSkill = Boolean.TRUE.equals(session.getAttribute("testWithoutSkill"));
        boolean isDemoUser = Boolean.TRUE.equals(session.getAttribute("demoMode"))
                || "@aditya.cs".equalsIgnoreCase(currentUser.getHandle());
        boolean isDemoProfile = "@aditya.cs".equalsIgnoreCase(profile.getHandle());
        int realAppsCount = 0;
        for (Quest q : store.getQuests("all")) {
            if (q.isClaimedBy(currentUser.getHandle())) {
                realAppsCount++;
            }
        }
        int myApplicationsCount = realAppsCount;

        req.setAttribute("currentUser", currentUser);
        req.setAttribute("profile", profile);
        req.setAttribute("isOwnProfile", isOwnProfile);
        req.setAttribute("isDemoUser", isDemoUser);
        req.setAttribute("isDemoProfile", isDemoProfile);
        req.setAttribute("unlockedStampsCount", profile.getUnlockedStampsCount());
        req.setAttribute("stampHackathon", profile.getStampCount(StudentProfile.STAMP_HACKATHON));
        req.setAttribute("stampPixel", profile.getStampCount(StudentProfile.STAMP_PIXEL));
        req.setAttribute("stampCrew", profile.getStampCount(StudentProfile.STAMP_CREW));
        req.setAttribute("stampScribe", profile.getStampCount(StudentProfile.STAMP_SCRIBE));
        req.setAttribute("progHackathon", profile.getCategoryProgressTowardNext(StudentProfile.STAMP_HACKATHON));
        req.setAttribute("progPixel", profile.getCategoryProgressTowardNext(StudentProfile.STAMP_PIXEL));
        req.setAttribute("progCrew", profile.getCategoryProgressTowardNext(StudentProfile.STAMP_CREW));
        req.setAttribute("progScribe", profile.getCategoryProgressTowardNext(StudentProfile.STAMP_SCRIBE));
        req.setAttribute("stampMilestone", StudentProfile.STAMP_MILESTONE);
        req.setAttribute("profilePosts", profile.getPosts());
        req.setAttribute("myApplicationsCount", myApplicationsCount);
        req.setAttribute("testWithoutSkill", testWithoutSkill);

        req.getRequestDispatcher("/profile.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile currentUser = com.sidequest.service.SessionUser.get(req, store);
        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/auth");
            return;
        }

        String displayName = req.getParameter("displayName");
        String bio = req.getParameter("bio");
        String campus = req.getParameter("campus");
        String liveStatus = req.getParameter("liveStatus");
        String role = currentUser.getRole();

        store.updateProfile(currentUser.getHandle(), displayName, bio, campus, liveStatus, role);
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.setAttribute("workspaceMode", currentUser.isLead() ? "lead" : "peer");
        }
        resp.sendRedirect(req.getContextPath() + "/profile?handle=" + currentUser.getHandle() + "&updated=1");
    }
}
