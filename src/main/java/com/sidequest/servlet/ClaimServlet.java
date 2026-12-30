package com.sidequest.servlet;

import com.sidequest.model.ClaimResult;
import com.sidequest.model.FlashStoryDrop;
import com.sidequest.model.StudentProfile;
import com.sidequest.service.SideQuestStore;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.List;

/**
 * Handles both standard Quest claims (via ClaimStrategy) and 24h Flash Story Drop claims.
 */
@WebServlet("/claim")
public class ClaimServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        HttpSession session = req.getSession(true);
        boolean testWithoutSkill = Boolean.TRUE.equals(session.getAttribute("testWithoutSkill"));
        StudentProfile currentUser = com.sidequest.service.SessionUser.get(req, store);
        if (currentUser == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("{\"success\":false,\"status\":\"LOGIN_REQUIRED\",\"title\":\"Login required\",\"message\":\"Please log in to claim a quest.\"}");
            return;
        }

        String flashId = req.getParameter("flashId");
        PrintWriter out = resp.getWriter();

        if (flashId != null && !flashId.trim().isEmpty()) {
            FlashStoryDrop drop = store.getFlashDropById(flashId.trim());
            if (drop == null) {
                out.write("{\"success\":false,\"status\":\"NOT_FOUND\",\"title\":\"Not Found\",\"message\":\"Flash drop not found.\"}");
                return;
            }
            boolean ok = drop.claim(currentUser.getHandle());
            if (ok) {
                out.write("{\"success\":true,\"status\":\"CLAIMED\",\"title\":\"Flash Quest Claimed!\",\"message\":\"You grabbed \\\""
                        + esc(drop.getHeadline()) + "\\\" (₹" + drop.getPayout() + "). Head to "
                        + esc(drop.getLocation()) + "!\"}");
            } else {
                out.write("{\"success\":false,\"status\":\"ALREADY_CLAIMED\",\"title\":\"Already Claimed\",\"message\":\"This Flash Drop was already claimed by "
                        + esc(drop.getClaimedByHandle()) + ".\"}");
            }
            return;
        }

        String questId = req.getParameter("questId");
        com.sidequest.model.Quest targetQuest = store.getQuestById(questId);
        if (targetQuest != null && targetQuest.getPostedByHandle() != null
                && targetQuest.getPostedByHandle().equalsIgnoreCase(currentUser.getHandle())) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.write("{\"success\":false,\"status\":\"OWN_QUEST\",\"title\":\"Cannot Apply to Your Own Quest\",\"message\":\"You posted this quest as organizer, so you cannot apply to it.\"}");
            return;
        }
        String squadRaw = req.getParameter("squadTags");
        List<String> squadTags = new ArrayList<>();
        if (squadRaw != null && !squadRaw.trim().isEmpty()) {
            for (String s : squadRaw.split(",")) {
                String trimmed = s.trim();
                if (!trimmed.isEmpty()) {
                    squadTags.add(trimmed.startsWith("@") ? trimmed : "@" + trimmed);
                }
            }
        }

        ClaimResult result = store.claimQuest(questId, currentUser.getHandle(), squadTags, testWithoutSkill);

        String json = "{"
                + "\"success\":" + result.isSuccess() + ","
                + "\"status\":\"" + esc(result.getStatus()) + "\","
                + "\"title\":\"" + esc(result.getTitle()) + "\","
                + "\"message\":\"" + esc(result.getMessage()) + "\","
                + "\"requiredSkill\":\"" + esc(result.getRequiredSkill()) + "\","
                + "\"updatedSpotsLeft\":" + result.getUpdatedSpotsLeft() + ","
                + "\"skillVerified\":" + result.isSkillVerified() + ","
                + "\"questId\":\"" + esc(result.getQuestId()) + "\""
                + "}";
        out.write(json);
    }

    static String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "");
    }
}
