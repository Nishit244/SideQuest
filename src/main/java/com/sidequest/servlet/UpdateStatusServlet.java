package com.sidequest.servlet;

import com.sidequest.model.StudentProfile;
import com.sidequest.service.SideQuestStore;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

/**
 * Updates the interactive Live Status Pill on @aditya.cs's profile.
 */
@WebServlet("/status")
public class UpdateStatusServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile user = com.sidequest.service.SessionUser.get(req, store);
        if (user == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("{\"success\":false,\"message\":\"Please log in first.\"}");
            return;
        }
        String newStatus = req.getParameter("status");

        if (newStatus != null && !newStatus.trim().isEmpty()) {
            user.setLiveStatus(newStatus.trim());
        }

        PrintWriter out = resp.getWriter();
        out.write("{\"success\":true,\"status\":\"" + ClaimServlet.esc(user.getLiveStatus()) + "\"}");
    }
}
