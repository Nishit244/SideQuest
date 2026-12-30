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
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Main controller for the Unified Hustle Feed & 24h Flash Story Drops bar.
 */
@WebServlet(urlPatterns = {"/home", "/gigs"})
public class HomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        HttpSession session = req.getSession(false);
        boolean loggedIn = session != null && (
                Boolean.TRUE.equals(session.getAttribute("loggedIn"))
                        || Boolean.TRUE.equals(session.getAttribute("demoMode"))
        );
        StudentProfile currentUser = com.sidequest.service.SessionUser.get(req, store);
        if (!loggedIn || currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/auth");
            return;
        }

        if (store.isDbEnabled()) {
            store.refreshQuestsFromDatabase();
        }
        String initialView = "/gigs".equals(req.getServletPath()) ? "gigs" : "home";
        req.setAttribute("initialView", initialView);

        boolean testWithoutSkill = Boolean.TRUE.equals(session.getAttribute("testWithoutSkill"));
        String workspaceMode = currentUser.isLead() ? "lead" : "peer";
        session.setAttribute("workspaceMode", workspaceMode);

        String activeFilter = req.getParameter("tab");
        if (activeFilter == null || activeFilter.isEmpty()) {
            activeFilter = "all";
        }

        List<Quest> allQuests = store.getQuests("all");
        List<Quest> quests = store.getQuests(activeFilter);

        Map<String, Boolean> pendingProofMap = new HashMap<>();
        Map<String, Boolean> claimedMap = new HashMap<>();
        Map<String, String> applicationStatusMap = new HashMap<>();
        Map<String, String> applicationPayoutMap = new HashMap<>();
        Map<String, String> applicationPayoutRefMap = new HashMap<>();
        Map<String, Boolean> applicationVerifiedMap = new HashMap<>();
        Map<String, Boolean> questDisputedMap = new HashMap<>();
        Map<String, String> questApplicantPinsMap = new HashMap<>();
        Map<String, String> questApplicantPayoutsMap = new HashMap<>();
        Map<String, String> questApplicantRefsMap = new HashMap<>();
        Map<String, String> questApplicantDetailsMap = new HashMap<>();
        List<Quest> myPostedQuests = new ArrayList<>();
        List<Quest> myApplications = new ArrayList<>();
        List<Quest> myCompletedApplications = new ArrayList<>();
        int pendingPayoutTotal = 0;
        int pendingPayoutCount = 0;
        int myPostedApplicantsTotal = 0;
        int myPostedOpenSpotsTotal = 0;
        for (Quest q : allQuests) {
            if (q.getPostedByHandle() != null && q.getPostedByHandle().equalsIgnoreCase(currentUser.getHandle())) {
                myPostedQuests.add(q);
                myPostedApplicantsTotal += q.getClaimedByHandles().size();
                myPostedOpenSpotsTotal += q.getSpotsLeft();
            }
            questDisputedMap.put(q.getId(), q.hasDisputedPayout());
            StringBuilder pinsSb = new StringBuilder();
            StringBuilder payoutsSb = new StringBuilder();
            StringBuilder refsSb = new StringBuilder();
            List<String> sortedHandles = new ArrayList<>(q.getClaimedByHandles());
            final String requiredSkill = q.getRequiredSkill();
            sortedHandles.sort((h1, h2) -> {
                StudentProfile p1 = store.findProfile(h1);
                StudentProfile p2 = store.findProfile(h2);
                boolean m1 = (requiredSkill == null || requiredSkill.trim().isEmpty()) || (p1 != null && p1.hasSkill(requiredSkill));
                boolean m2 = (requiredSkill == null || requiredSkill.trim().isEmpty()) || (p2 != null && p2.hasSkill(requiredSkill));
                if (m1 != m2) return m1 ? -1 : 1;
                int pts1 = p1 != null ? p1.getTotalEarned() : 0;
                int pts2 = p2 != null ? p2.getTotalEarned() : 0;
                if (pts1 != pts2) return Integer.compare(pts2, pts1);
                return Long.compare(q.getAppliedAtMillis(h1), q.getAppliedAtMillis(h2));
            });
            StringBuilder detailsSb = new StringBuilder("[");
            boolean firstDetail = true;
            for (String h : sortedHandles) {
                StudentProfile ap = store.findProfile(h);
                boolean skillMatch = (requiredSkill == null || requiredSkill.trim().isEmpty())
                        || (ap != null && ap.hasSkill(requiredSkill));
                int pts = ap != null ? ap.getTotalEarned() : 0;
                String rank = ap != null ? ap.getRank() : "C3";
                String initials = ap != null && ap.getAvatarInitials() != null && !ap.getAvatarInitials().isEmpty()
                        ? ap.getAvatarInitials()
                        : h.replaceFirst("^@+", "").substring(0, Math.min(2, h.replaceFirst("^@+", "").length())).toUpperCase();
                if (!firstDetail) detailsSb.append(",");
                firstDetail = false;
                detailsSb.append("{")
                        .append("\"handle\":\"").append(ClaimServlet.esc(h)).append("\",")
                        .append("\"initials\":\"").append(ClaimServlet.esc(initials)).append("\",")
                        .append("\"rank\":\"").append(ClaimServlet.esc(rank)).append("\",")
                        .append("\"pts\":").append(pts).append(",")
                        .append("\"skillMatch\":").append(skillMatch).append(",")
                        .append("\"appliedAt\":").append(q.getAppliedAtMillis(h) == Long.MAX_VALUE ? 0 : q.getAppliedAtMillis(h)).append(",")
                        .append("\"status\":\"").append(ClaimServlet.esc(q.getApplicationStatus(h))).append("\",")
                        .append("\"pin\":\"").append(ClaimServlet.esc(q.ensureCompletionPin(h))).append("\",")
                        .append("\"payoutStatus\":\"").append(ClaimServlet.esc(q.getPayoutStatus(h))).append("\",")
                        .append("\"payoutRef\":\"").append(ClaimServlet.esc(q.getPayoutRef(h))).append("\"")
                        .append("}");
                if (pinsSb.length() > 0) pinsSb.append(",");
                pinsSb.append(h).append(":").append(q.ensureCompletionPin(h));
                if (payoutsSb.length() > 0) payoutsSb.append(",");
                payoutsSb.append(h).append(":").append(q.getPayoutStatus(h));
                if (refsSb.length() > 0) refsSb.append(",");
                refsSb.append(h).append(":").append(q.getPayoutRef(h));
            }
            detailsSb.append("]");
            questApplicantDetailsMap.put(q.getId(), detailsSb.toString());
            questApplicantPinsMap.put(q.getId(), pinsSb.toString());
            questApplicantPayoutsMap.put(q.getId(), payoutsSb.toString());
            questApplicantRefsMap.put(q.getId(), refsSb.toString());
            boolean claimed = q.isClaimedBy(currentUser.getHandle());
            boolean hasProof = store.getProofDrop(q.getId(), currentUser.getHandle()) != null;
            claimedMap.put(q.getId(), claimed);
            pendingProofMap.put(q.getId(), hasProof);
            if (claimed || hasProof) {
                myApplications.add(q);
                String st = claimed ? q.getApplicationStatus(currentUser.getHandle()) : "PROOF_SENT";
                applicationStatusMap.put(q.getId(), st);
                String pSt = claimed ? q.getPayoutStatus(currentUser.getHandle()) : "";
                applicationPayoutMap.put(q.getId(), pSt);
                applicationPayoutRefMap.put(q.getId(), claimed ? q.getPayoutRef(currentUser.getHandle()) : "");
                boolean verified = claimed && (q.isPinVerified(currentUser.getHandle()) || Quest.APP_COMPLETED.equals(st));
                applicationVerifiedMap.put(q.getId(), verified);
                if (verified) {
                    myCompletedApplications.add(q);
                    if (Quest.PAY_PENDING.equals(pSt) || Quest.PAY_CLAIMED.equals(pSt)) {
                        pendingPayoutTotal += q.getPayout();
                        pendingPayoutCount++;
                    }
                }
            }
        }

        int hour = LocalTime.now(ZoneId.of("Asia/Kolkata")).getHour();
        String greeting;
        if (hour >= 5 && hour <= 11) {
            greeting = "Good morning";
        } else if (hour >= 12 && hour <= 16) {
            greeting = "Good afternoon";
        } else {
            greeting = "Good evening";
        }

        String fullName = currentUser.getDisplayName();
        String firstName = (fullName != null && !fullName.trim().isEmpty())
                ? fullName.trim().split("\\s+")[0]
                : currentUser.getHandle();
        session.setAttribute("userFirstName", firstName);

        boolean isDemoUser = Boolean.TRUE.equals(session.getAttribute("demoMode"))
                || "@aditya.cs".equalsIgnoreCase(currentUser.getHandle());
        int myApplicationsCount = myApplications.size();

        int digitalCount = store.getQuests("digital").size();
        int shiftsCount = store.getQuests("shifts").size();

        req.setAttribute("currentUser", currentUser);
        req.setAttribute("greeting", greeting);
        req.setAttribute("firstName", firstName);
        req.setAttribute("userFirstName", firstName);
        req.setAttribute("isDemoUser", isDemoUser);
        req.setAttribute("myApplications", myApplications);
        req.setAttribute("myCompletedApplications", myCompletedApplications);
        req.setAttribute("myApplicationsCount", myApplicationsCount);
        req.setAttribute("applicationStatusMap", applicationStatusMap);
        req.setAttribute("applicationPayoutMap", applicationPayoutMap);
        req.setAttribute("applicationPayoutRefMap", applicationPayoutRefMap);
        req.setAttribute("applicationVerifiedMap", applicationVerifiedMap);
        req.setAttribute("questDisputedMap", questDisputedMap);
        req.setAttribute("questApplicantPinsMap", questApplicantPinsMap);
        req.setAttribute("questApplicantPayoutsMap", questApplicantPayoutsMap);
        req.setAttribute("questApplicantRefsMap", questApplicantRefsMap);
        req.setAttribute("questApplicantDetailsMap", questApplicantDetailsMap);
        req.setAttribute("myPostedQuests", myPostedQuests);
        req.setAttribute("myPostedApplicantsTotal", myPostedApplicantsTotal);
        req.setAttribute("myPostedOpenSpotsTotal", myPostedOpenSpotsTotal);
        req.setAttribute("organizerHasDispute", store.hasDisputedPayout(currentUser.getHandle()));
        req.setAttribute("pendingPayoutTotal", pendingPayoutTotal);
        req.setAttribute("pendingPayoutCount", pendingPayoutCount);
        req.setAttribute("allProfiles", store.getAllProfiles());
        req.setAttribute("flashDrops", store.getFlashDrops());
        req.setAttribute("quests", quests);
        req.setAttribute("activeFilter", activeFilter);
        req.setAttribute("allCount", allQuests.size());
        req.setAttribute("digitalCount", digitalCount);
        req.setAttribute("shiftsCount", shiftsCount);
        req.setAttribute("testWithoutSkill", testWithoutSkill);
        req.setAttribute("workspaceMode", workspaceMode);
        req.setAttribute("claimedMap", claimedMap);
        req.setAttribute("pendingProofMap", pendingProofMap);
        req.setAttribute("proofRequests", store.getProofRequests());
        req.setAttribute("squadRequests", store.getSquadRequests());
        req.setAttribute("communities", store.getCommunities());

        req.getRequestDispatcher("/index.jsp").forward(req, resp);
    }
}
