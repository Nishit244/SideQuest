package com.sidequest.servlet;

import com.sidequest.model.StudentProfile;
import com.sidequest.service.SessionUser;
import com.sidequest.service.SideQuestStore;
import com.sidequest.service.SideQuestStore.PinVerifyResult;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.net.URLEncoder;

/**
 * Verifies a student's 4-digit completion Hand-Off PIN to mark a quest COMPLETED,
 * award points, set stipend status to Pending Cash/UPI, and track 3-quest milestone stamps.
 */
@WebServlet("/complete-quest")
public class CompleteQuestServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile currentUser = SessionUser.get(req, store);

        String acceptHeader = req.getHeader("Accept");
        String xrw = req.getHeader("X-Requested-With");
        boolean wantsJson = (acceptHeader != null && acceptHeader.contains("application/json"))
                || "XMLHttpRequest".equalsIgnoreCase(xrw)
                || "json".equalsIgnoreCase(req.getParameter("format"));

        if (currentUser == null) {
            if (wantsJson) {
                resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                resp.setContentType("application/json;charset=UTF-8");
                resp.getWriter().write("{\"success\":false,\"status\":\"LOGIN_REQUIRED\",\"message\":\"Please sign in to verify a quest PIN.\"}");
            } else {
                resp.sendRedirect(req.getContextPath() + "/auth");
            }
            return;
        }

        String action = req.getParameter("action");
        String questId = req.getParameter("questId");

        if ("missingPin".equalsIgnoreCase(action)) {
            String updatedStatus = store.reportMissingPin(questId, currentUser.getHandle());
            if (wantsJson) {
                resp.setContentType("application/json;charset=UTF-8");
                if (updatedStatus == null) {
                    resp.getWriter().write("{\"success\":false,\"message\":\"Unable to flag this application.\"}");
                } else {
                    resp.getWriter().write("{\"success\":true,"
                            + "\"questId\":\"" + ClaimServlet.esc(questId) + "\","
                            + "\"status\":\"DISPUTED\","
                            + "\"reason\":\"PIN Not Provided\","
                            + "\"title\":\"Flagged as Disputed\","
                            + "\"message\":\"Reason: PIN Not Provided. The organizer's posting ability is paused until resolved.\"}");
                }
            } else {
                resp.sendRedirect(req.getContextPath() + "/home?view=applications&pinStatus=disputed");
            }
            return;
        }

        if ("confirmPayout".equalsIgnoreCase(action)) {
            boolean received = "true".equalsIgnoreCase(req.getParameter("received"));
            String updatedStatus = store.confirmQuestPayout(questId, currentUser.getHandle(), received);
            if (wantsJson) {
                resp.setContentType("application/json;charset=UTF-8");
                if (updatedStatus == null) {
                    resp.getWriter().write("{\"success\":false,\"message\":\"Unable to update payout status.\"}");
                } else {
                    String title = received ? "Payment Confirmed" : "Payout Disputed";
                    String msg = received
                            ? "Thanks! Payout is now marked Paid."
                            : "Flagged as Disputed. The organizer's posting ability is paused until resolved.";
                    resp.getWriter().write("{\"success\":true,"
                            + "\"questId\":\"" + ClaimServlet.esc(questId) + "\","
                            + "\"payoutStatus\":\"" + ClaimServlet.esc(updatedStatus) + "\","
                            + "\"title\":\"" + ClaimServlet.esc(title) + "\","
                            + "\"message\":\"" + ClaimServlet.esc(msg) + "\"}");
                }
            } else {
                resp.sendRedirect(req.getContextPath() + "/home?view=applications&payoutStatus=" + (updatedStatus == null ? "error" : updatedStatus));
            }
            return;
        }

        String pin = req.getParameter("pin");

        PinVerifyResult result = store.verifyCompletionPin(questId, currentUser.getHandle(), pin);

        if (wantsJson) {
            resp.setContentType("application/json;charset=UTF-8");
            PrintWriter out = resp.getWriter();
            out.write("{"
                    + "\"success\":" + result.success + ","
                    + "\"status\":\"" + ClaimServlet.esc(result.status) + "\","
                    + "\"message\":\"" + ClaimServlet.esc(result.message) + "\","
                    + "\"questId\":\"" + ClaimServlet.esc(questId) + "\","
                    + "\"questTitle\":\"" + ClaimServlet.esc(result.questTitle) + "\","
                    + "\"verifiedBy\":\"" + ClaimServlet.esc(result.verifiedBy) + "\","
                    + "\"awardedPts\":" + result.awardedPts + ","
                    + "\"totalPts\":" + result.totalPts + ","
                    + "\"stampKey\":\"" + ClaimServlet.esc(result.stampKey) + "\","
                    + "\"stampName\":\"" + ClaimServlet.esc(result.stampName) + "\","
                    + "\"stampUnlocked\":" + result.stampUnlocked + ","
                    + "\"stampCount\":" + result.stampCount + ","
                    + "\"milestoneProgress\":" + result.milestoneProgress + ","
                    + "\"milestoneTarget\":" + result.milestoneTarget + ","
                    + "\"payout\":" + result.payout + ","
                    + "\"payoutStatus\":\"" + ClaimServlet.esc(result.payoutStatus) + "\""
                    + "}");
            return;
        }

        if (result.success) {
            String encodedStamp = URLEncoder.encode(result.stampName, "UTF-8");
            resp.sendRedirect(req.getContextPath() + "/home?view=applications&pinStatus=success&stamp=" + encodedStamp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/home?view=applications&pinStatus=invalid");
        }
    }
}
