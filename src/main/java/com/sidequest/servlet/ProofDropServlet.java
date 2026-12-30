package com.sidequest.servlet;

import com.sidequest.model.ProofDropRequest;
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
 * Handles the "1-Tap Sample Proof Drop" modal submission for skill-gated quests.
 */
@WebServlet("/proof-drop")
public class ProofDropServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile currentUser = com.sidequest.service.SessionUser.get(req, store);
        if (currentUser == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("{\"success\":false,\"message\":\"Please log in first.\"}");
            return;
        }

        String questId = req.getParameter("questId");
        String sampleTitle = req.getParameter("sampleTitle");
        String proofLink = req.getParameter("proofLink");
        String note = req.getParameter("note");

        if (sampleTitle == null || sampleTitle.trim().isEmpty()) {
            sampleTitle = "Profile Grid Sample";
        }

        ProofDropRequest saved = store.submitProofDrop(questId, currentUser.getHandle(), sampleTitle.trim(),
                proofLink == null ? "" : proofLink.trim(), note == null ? "" : note.trim());

        PrintWriter out = resp.getWriter();
        if (saved == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.write("{\"success\":false,\"title\":\"Could Not Submit Proof\",\"message\":\"This quest could not be found or is no longer accepting proof.\"}");
            return;
        }
        out.write("{\"success\":true,\"id\":\"" + ClaimServlet.esc(saved.getId())
                + "\",\"questId\":\"" + ClaimServlet.esc(saved.getQuestId())
                + "\",\"title\":\"Proof Dropped for Approval!\""
                + ",\"message\":\"Sent \\\"" + ClaimServlet.esc(saved.getSelectedSampleTitle())
                + "\\\" to the quest poster. You'll get a ping once approved.\"}");
    }
}
