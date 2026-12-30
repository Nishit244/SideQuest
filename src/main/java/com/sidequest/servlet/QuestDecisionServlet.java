package com.sidequest.servlet;

import com.sidequest.model.Quest;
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
 * Handles Organizer / Club Lead decisions on quest applicants: accept, complete, or reject.
 * Completing a quest awards points (pts), adds a portfolio StoryCard, and unlocks the corresponding Campus Stamp.
 */
@WebServlet("/quest-decision")
public class QuestDecisionServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile currentUser = SessionUser.get(req, store);
        PrintWriter out = resp.getWriter();

        if (currentUser == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write("{\"success\":false,\"title\":\"Sign in required\",\"message\":\"Please sign in to review applicants.\"}");
            return;
        }

        String questId = req.getParameter("questId");
        String applicantHandle = req.getParameter("applicantHandle");
        String action = req.getParameter("action");

        Quest quest = store.getQuestById(questId);
        if (quest == null) {
            out.write("{\"success\":false,\"title\":\"Quest Not Found\",\"message\":\"This quest could not be found.\"}");
            return;
        }
        if (quest.getPostedByHandle() == null || !quest.getPostedByHandle().equalsIgnoreCase(currentUser.getHandle())) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            out.write("{\"success\":false,\"title\":\"Unauthorized\",\"message\":\"Only the organizer who posted this quest can manage applicants.\"}");
            return;
        }
        if (applicantHandle == null || !quest.isClaimedBy(applicantHandle)) {
            out.write("{\"success\":false,\"title\":\"Applicant Not Found\",\"message\":\"This peer has not applied to this quest.\"}");
            return;
        }

        String newStatus;
        if ("claimPayout".equalsIgnoreCase(action) || "sent".equalsIgnoreCase(action)) {
            String payoutRef = req.getParameter("payoutRef");
            newStatus = store.claimQuestPayout(questId, applicantHandle, payoutRef);
        } else {
            newStatus = store.decideQuestApplication(questId, applicantHandle, action, currentUser);
        }
        if (newStatus == null) {
            out.write("{\"success\":false,\"title\":\"Invalid Action\",\"message\":\"Unsupported applicant action.\"}");
            return;
        }
        if ("QUEST_FULL".equals(newStatus)) {
            resp.setStatus(HttpServletResponse.SC_CONFLICT);
            out.write("{\"success\":false,\"title\":\"Quest Already Filled\",\"message\":\"All spots (" + quest.getTotalSpots() + "/" + quest.getTotalSpots() + ") are already filled. Move an accepted applicant to Waitlist or Spot Filled first.\"}");
            return;
        }

        StudentProfile applicant = store.findProfile(applicantHandle);
        int awardedPts = Quest.APP_COMPLETED.equals(newStatus)
                ? (quest.getPayout() >= 500 ? 250 : (quest.getPayout() >= 300 ? 180 : 120))
                : 0;
        int applicantPts = applicant != null ? applicant.getTotalEarned() : 0;
        String stampKey = store.resolveStampForQuest(quest);

        String title;
        String message;
        if (Quest.APP_IN_PROGRESS.equals(newStatus) || Quest.APP_ACCEPTED.equals(newStatus)) {
            String pin = quest.ensureCompletionPin(applicantHandle);
            title = "Applicant Accepted";
            message = quest.isFilled()
                    ? applicantHandle + " is confirmed (PIN: " + pin + "). Quest is now FILLED — remaining pending applicants were set to Spots Filled."
                    : applicantHandle + " is confirmed. Hand-Off PIN: " + pin;
        } else if (Quest.APP_WAITLISTED.equals(newStatus)) {
            title = "Applicant Waitlisted";
            message = applicantHandle + " was moved to the waitlist.";
        } else if (Quest.APP_COMPLETED.equals(newStatus)) {
            title = "Quest Marked Complete";
            message = applicantHandle + " earned +" + awardedPts + " pts! Stipend is Pending Cash/UPI.";
        } else if (Quest.PAY_CLAIMED.equals(newStatus)) {
            String ref = quest.getPayoutRef(applicantHandle);
            title = "Payment Sent \u2014 Waiting Confirmation";
            message = "Waiting for " + applicantHandle + " to confirm receipt"
                    + (!ref.isEmpty() ? " (Ref: " + ref + ")." : ".");
        } else if (Quest.PAY_PAID.equals(newStatus)) {
            title = "Marked as Paid";
            message = "Cash/UPI payout for " + applicantHandle + " is now marked Paid.";
        } else {
            title = "Marked as Spot Filled";
            message = applicantHandle + " was updated to Spots Filled and the spot is open.";
        }

        StringBuilder statusesJson = new StringBuilder("{");
        boolean first = true;
        for (String h : quest.getClaimedByHandles()) {
            if (!first) statusesJson.append(",");
            first = false;
            statusesJson.append("\"").append(ClaimServlet.esc(h)).append("\":\"")
                    .append(ClaimServlet.esc(quest.getApplicationStatus(h))).append("\"");
        }
        statusesJson.append("}");

        out.write("{\"success\":true,"
                + "\"questId\":\"" + ClaimServlet.esc(questId) + "\","
                + "\"applicantHandle\":\"" + ClaimServlet.esc(applicantHandle) + "\","
                + "\"status\":\"" + ClaimServlet.esc(newStatus) + "\","
                + "\"completionPin\":\"" + ClaimServlet.esc(quest.getCompletionPin(applicantHandle)) + "\","
                + "\"payoutStatus\":\"" + ClaimServlet.esc(quest.getPayoutStatus(applicantHandle)) + "\","
                + "\"payoutRef\":\"" + ClaimServlet.esc(quest.getPayoutRef(applicantHandle)) + "\","
                + "\"awardedPts\":" + awardedPts + ","
                + "\"applicantPts\":" + applicantPts + ","
                + "\"stampKey\":\"" + ClaimServlet.esc(stampKey) + "\","
                + "\"spotsLeft\":" + quest.getSpotsLeft() + ","
                + "\"filled\":" + quest.isFilled() + ","
                + "\"allStatuses\":" + statusesJson + ","
                + "\"title\":\"" + ClaimServlet.esc(title) + "\","
                + "\"message\":\"" + ClaimServlet.esc(message) + "\"}");
    }
}
