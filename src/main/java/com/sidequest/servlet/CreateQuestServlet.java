package com.sidequest.servlet;

import com.sidequest.model.Quest;
import com.sidequest.model.StudentProfile;
import com.sidequest.service.SideQuestStore;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Handles the Quick "Post a Quest (+)" modal form and prepends new quests to the in-memory feed.
 */
@WebServlet("/create-quest")
public class CreateQuestServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile currentUser = com.sidequest.service.SessionUser.get(req, store);
        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/auth");
            return;
        }

        String title = req.getParameter("title");
        String description = req.getParameter("description");
        String type = req.getParameter("type");
        String payoutStr = req.getParameter("payout");
        String timeWindow = req.getParameter("timeWindow");
        String location = req.getParameter("location");
        boolean skillGated = "on".equalsIgnoreCase(req.getParameter("skillGated")) || "true".equalsIgnoreCase(req.getParameter("skillGated"));
        String requiredSkill = req.getParameter("requiredSkill");
        String spotsStr = req.getParameter("totalSpots");
        boolean squadAllowed = "on".equalsIgnoreCase(req.getParameter("squadAllowed")) || "true".equalsIgnoreCase(req.getParameter("squadAllowed"));

        int payout = 300;
        try {
            payout = Integer.parseInt(payoutStr);
        } catch (Exception ignored) { }

        int totalSpots = 1;
        try {
            totalSpots = Integer.parseInt(spotsStr);
        } catch (Exception ignored) { }

        if (title != null && !title.trim().isEmpty()) {
            String safeType = Quest.TYPE_SHIFT.equals(type) ? Quest.TYPE_SHIFT : Quest.TYPE_DIGITAL;
            store.createQuest(
                    title.trim(),
                    (description == null || description.trim().isEmpty()) ? "Posted live during SideQuest campus demo." : description.trim(),
                    safeType,
                    payout,
                    (timeWindow == null || timeWindow.trim().isEmpty()) ? "Flexible today" : timeWindow.trim(),
                    (location == null || location.trim().isEmpty()) ? (Quest.TYPE_SHIFT.equals(safeType) ? "Matunga Campus" : "Remote / WhatsApp Drop") : location.trim(),
                    skillGated,
                    requiredSkill,
                    totalSpots,
                    squadAllowed,
                    currentUser.getHandle()
            );
        }

        resp.sendRedirect(req.getContextPath() + "/home?posted=1");
    }
}
