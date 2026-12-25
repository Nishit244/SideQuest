package com.sidequest.servlet;

import com.sidequest.model.Quest;
import com.sidequest.model.StudentProfile;
import com.sidequest.service.SideQuestStore;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Main controller for the Unified Hustle Feed & 24h Flash Story Drops bar.
 */
@WebServlet(urlPatterns = {"/home", ""})
public class HomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        HttpSession session = req.getSession(true);

        boolean testWithoutSkill = Boolean.TRUE.equals(session.getAttribute("testWithoutSkill"));
        String activeFilter = req.getParameter("tab");
        if (activeFilter == null || activeFilter.isEmpty()) {
            activeFilter = "all";
        }

        StudentProfile currentUser = com.sidequest.service.SessionUser.get(req, store);
        if (currentUser == null) currentUser = store.getDemoUser();
        List<Quest> allQuests = store.getQuests("all");
        List<Quest> quests = store.getQuests(activeFilter);

        Map<String, Boolean> pendingProofMap = new HashMap<>();
        Map<String, Boolean> claimedMap = new HashMap<>();
        for (Quest q : allQuests) {
            claimedMap.put(q.getId(), q.isClaimedBy(currentUser.getHandle()));
            pendingProofMap.put(q.getId(), store.getProofDrop(q.getId(), currentUser.getHandle()) != null);
        }

        int digitalCount = store.getQuests("digital").size();
        int shiftsCount = store.getQuests("shifts").size();

        req.setAttribute("currentUser", currentUser);
        req.setAttribute("allProfiles", store.getAllProfiles());
        req.setAttribute("flashDrops", store.getFlashDrops());
        req.setAttribute("quests", quests);
        req.setAttribute("activeFilter", activeFilter);
        req.setAttribute("allCount", allQuests.size());
        req.setAttribute("digitalCount", digitalCount);
        req.setAttribute("shiftsCount", shiftsCount);
        req.setAttribute("testWithoutSkill", testWithoutSkill);
        req.setAttribute("claimedMap", claimedMap);
        req.setAttribute("pendingProofMap", pendingProofMap);
        req.setAttribute("proofRequests", store.getProofRequests());

        req.getRequestDispatcher("/index.jsp").forward(req, resp);
    }
}
