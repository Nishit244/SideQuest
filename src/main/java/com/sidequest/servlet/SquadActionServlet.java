package com.sidequest.servlet;

import com.sidequest.model.SquadJoinRequest;
import com.sidequest.model.SquadRequest;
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
 * Handles Squad Finder AJAX actions: Request to Join, Accept, and Reject.
 */
@WebServlet("/squad-action")
public class SquadActionServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile currentUser = SessionUser.get(req, store);
        PrintWriter out = resp.getWriter();
        if (currentUser == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write("{\"success\":false,\"title\":\"Sign in required\",\"message\":\"Please sign in to manage squads.\"}");
            return;
        }
        String action = req.getParameter("action");
        String squadId = req.getParameter("squadId");
        SquadRequest squad = store.getSquadById(squadId);

        if (squad == null) {
            out.write("{\"success\":false,\"title\":\"Squad Not Found\",\"message\":\"This team-up post is no longer available.\"}");
            return;
        }

        if ("request".equalsIgnoreCase(action)) {
            String note = req.getParameter("note");
            SquadJoinRequest created = store.requestToJoinSquad(squadId, currentUser, note);
            if (created == null) {
                out.write("{\"success\":false,\"title\":\"Request Not Sent\",\"message\":\"You already have a pending request, are in this squad, or it is full.\"}");
                return;
            }
            out.write("{\"success\":true,\"action\":\"request\","
                    + "\"squadId\":\"" + ClaimServlet.esc(squadId) + "\","
                    + "\"pendingCount\":" + squad.getPendingRequestsCount() + ","
                    + "\"title\":\"Request Sent\","
                    + "\"message\":\"Your join request was sent to " + ClaimServlet.esc(squad.getLeadHandle()) + ".\"}");
            return;
        }

        if ("accept".equalsIgnoreCase(action) || "reject".equalsIgnoreCase(action)) {
            if (!squad.isLead(currentUser.getHandle())) {
                out.write("{\"success\":false,\"title\":\"Lead Only\",\"message\":\"Only the squad lead can manage join requests.\"}");
                return;
            }
            String requestId = req.getParameter("requestId");
            boolean accept = "accept".equalsIgnoreCase(action);
            SquadJoinRequest target = squad.getJoinRequestById(requestId);
            if (target == null) {
                out.write("{\"success\":false,\"title\":\"Request Not Found\",\"message\":\"That applicant request could not be found.\"}");
                return;
            }
            boolean ok = store.decideSquadRequest(squadId, requestId, accept);
            if (!ok) {
                out.write("{\"success\":false,\"title\":\"Action Failed\",\"message\":\""
                        + (accept ? "Squad is already full or request was already handled." : "Request was already handled.")
                        + "\"}");
                return;
            }
            out.write("{\"success\":true,"
                    + "\"action\":\"" + (accept ? "accept" : "reject") + "\","
                    + "\"squadId\":\"" + ClaimServlet.esc(squadId) + "\","
                    + "\"requestId\":\"" + ClaimServlet.esc(requestId) + "\","
                    + "\"currentMembers\":" + squad.getCurrentMembers() + ","
                    + "\"maxMembers\":" + squad.getMaxMembers() + ","
                    + "\"spotsNeeded\":" + squad.getSpotsNeeded() + ","
                    + "\"pendingCount\":" + squad.getPendingRequestsCount() + ","
                    + "\"full\":" + squad.isFull() + ","
                    + "\"title\":\"" + (accept ? "Member Accepted" : "Request Rejected") + "\","
                    + "\"message\":\"" + ClaimServlet.esc(target.getApplicantHandle())
                    + (accept ? " joined your squad." : " request was declined.") + "\"}");
            return;
        }

        out.write("{\"success\":false,\"title\":\"Invalid Action\",\"message\":\"Unsupported squad action.\"}");
    }
}
