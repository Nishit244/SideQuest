package com.sidequest.servlet;

import com.sidequest.model.CommunityMessage;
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
 * Appends a live chat message into an interest community circle.
 */
@WebServlet("/community-message")
public class CommunityMessageServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile currentUser = SessionUser.get(req, store);
        PrintWriter out = resp.getWriter();

        if (currentUser == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write("{\"success\":false,\"title\":\"Sign in required\",\"message\":\"Please sign in to send a message.\"}");
            return;
        }

        String communityId = req.getParameter("communityId");
        String text = req.getParameter("text");
        if (text == null || text.trim().isEmpty()) {
            out.write("{\"success\":false,\"title\":\"Empty message\",\"message\":\"Type a message before sending.\"}");
            return;
        }
        String cleanText = text.trim();
        if (cleanText.length() > 400) {
            cleanText = cleanText.substring(0, 400);
        }

        InterestCommunity comm = store.getCommunityById(communityId);
        if (comm == null) {
            out.write("{\"success\":false,\"title\":\"Not found\",\"message\":\"Community circle not found.\"}");
            return;
        }

        CommunityMessage msg = store.postCommunityMessage(communityId, currentUser, cleanText);
        out.write("{\"success\":true,"
                + "\"communityId\":\"" + ClaimServlet.esc(communityId) + "\","
                + "\"id\":\"" + ClaimServlet.esc(msg.getId()) + "\","
                + "\"senderName\":\"" + ClaimServlet.esc(msg.getSenderName()) + "\","
                + "\"senderHandle\":\"" + ClaimServlet.esc(msg.getSenderHandle()) + "\","
                + "\"avatarInitials\":\"" + ClaimServlet.esc(msg.getAvatarInitials()) + "\","
                + "\"timestamp\":\"" + ClaimServlet.esc(msg.getTimestamp()) + "\","
                + "\"text\":\"" + ClaimServlet.esc(msg.getText()) + "\","
                + "\"messageCount\":" + comm.getMessageCount()
                + "}");
    }
}
