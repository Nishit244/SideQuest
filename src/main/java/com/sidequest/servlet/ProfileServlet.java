package com.sidequest.servlet;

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
@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        HttpSession session = req.getSession(true);

        String handleParam = req.getParameter("handle");
        StudentProfile currentUser = com.sidequest.service.SessionUser.get(req, store);
        if (currentUser == null) currentUser = store.getDemoUser();
        StudentProfile profile = store.getProfile(handleParam);
        boolean isOwnProfile = profile.getHandle().equals(currentUser.getHandle());
        boolean testWithoutSkill = Boolean.TRUE.equals(session.getAttribute("testWithoutSkill"));

        req.setAttribute("currentUser", currentUser);
        req.setAttribute("profile", profile);
        req.setAttribute("isOwnProfile", isOwnProfile);
        req.setAttribute("allProfiles", store.getAllProfiles());
        req.setAttribute("testWithoutSkill", testWithoutSkill);

        req.getRequestDispatcher("/profile.jsp").forward(req, resp);
    }
}
