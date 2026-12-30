package com.sidequest.servlet;

import com.sidequest.model.InterestCommunity;
import com.sidequest.model.StudentProfile;
import com.sidequest.service.SessionUser;
import com.sidequest.service.SideQuestStore;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

/**
 * Toggles Join / Joined state for an interest community circle.
 */
@WebServlet("/community-toggle")
public class CommunityToggleServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile currentUser = SessionUser.get(req, store);
        PrintWriter out = resp.getWriter();
        if (currentUser == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write("{\"success\":false,\"title\":\"Sign in required\",\"message\":\"Please sign in to join communities.\"}");
            return;
        }

        String communityId = req.getParameter("communityId");
        InterestCommunity community = store.getCommunityById(communityId);

        if (community == null) {
            out.write("{\"success\":false,\"title\":\"Not Found\",\"message\":\"Community circle not found.\"}");
            return;
        }

        Boolean joined = store.toggleCommunityMembership(communityId, currentUser.getHandle());
        boolean isJoined = Boolean.TRUE.equals(joined);

        out.write("{\"success\":true,"
                + "\"communityId\":\"" + ClaimServlet.esc(communityId) + "\","
                + "\"joined\":" + isJoined + ","
                + "\"memberCount\":" + community.getMemberCount() + ","
                + "\"title\":\"" + (isJoined ? "Joined " : "Left ") + ClaimServlet.esc(community.getName()) + "\","
                + "\"message\":\"" + (isJoined ? "You are now part of this campus circle." : "You left this campus circle.") + "\"}");
    }
}
