package com.sidequest.servlet;

import com.sidequest.model.Quest;
import com.sidequest.model.QuestMessage;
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
import java.util.List;

/**
 * Personal Lead <-> Peer chat endpoint scoped to a quest and user pair.
 * GET  /api/messages?questId=...&peerHandle=...
 * POST /api/messages (questId, peerHandle, message)
 */
@WebServlet(urlPatterns = {"/api/messages", "/api/notifications"})
public class ChatServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile currentUser = SessionUser.get(req, store);
        PrintWriter out = resp.getWriter();

        if (currentUser == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write("{\"success\":false,\"message\":\"Sign in required.\"}");
            return;
        }

        String servletPath = req.getServletPath();
        String action = trim(req.getParameter("action"));
        if ("/api/notifications".equals(servletPath) || "unread".equalsIgnoreCase(action)) {
            String me = normalizeHandle(currentUser.getHandle());
            List<QuestMessage.NotificationItem> items = store.getUnreadNotifications(me);
            StringBuilder sb = new StringBuilder();
            sb.append("{\"success\":true,\"unreadCount\":").append(items.size()).append(",\"items\":[");
            for (int i = 0; i < items.size(); i++) {
                QuestMessage.NotificationItem n = items.get(i);
                if (i > 0) sb.append(",");
                boolean iAmLead = n.questLeadHandle != null && n.questLeadHandle.equalsIgnoreCase(me);
                String peerHandle = iAmLead ? n.senderHandle : me;
                sb.append("{")
                        .append("\"questId\":\"").append(ClaimServlet.esc(n.questId)).append("\",")
                        .append("\"questTitle\":\"").append(ClaimServlet.esc(n.questTitle)).append("\",")
                        .append("\"senderHandle\":\"").append(ClaimServlet.esc(n.senderHandle)).append("\",")
                        .append("\"peerHandle\":\"").append(ClaimServlet.esc(peerHandle)).append("\",")
                        .append("\"messageText\":\"").append(ClaimServlet.esc(n.messageText)).append("\",")
                        .append("\"createdAt\":\"").append(ClaimServlet.esc(n.createdAt)).append("\"")
                        .append("}");
            }
            sb.append("]}");
            out.write(sb.toString());
            return;
        }

        String questId = trim(req.getParameter("questId"));
        String peerHandle = normalizeHandle(req.getParameter("peerHandle"));
        Quest quest = store.getQuestById(questId);
        if (quest == null || peerHandle.isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.write("{\"success\":false,\"message\":\"Missing questId or peerHandle.\"}");
            return;
        }

        String leadHandle = normalizeHandle(quest.getPostedByHandle());
        String me = normalizeHandle(currentUser.getHandle());
        boolean allowed = me.equalsIgnoreCase(leadHandle) || me.equalsIgnoreCase(peerHandle);
        if (!allowed) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            out.write("{\"success\":false,\"message\":\"Not authorized to view this conversation.\"}");
            return;
        }

        String otherHandle = me.equalsIgnoreCase(leadHandle) ? peerHandle : leadHandle;
        store.markQuestMessagesRead(questId, me, otherHandle);

        List<QuestMessage> messages = store.getQuestMessages(questId, leadHandle, peerHandle);
        writeMessagesJson(out, questId, leadHandle, peerHandle, me, messages);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        SideQuestStore store = (SideQuestStore) getServletContext().getAttribute(SideQuestStore.CONTEXT_ATTR);
        StudentProfile currentUser = SessionUser.get(req, store);
        PrintWriter out = resp.getWriter();

        if (currentUser == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write("{\"success\":false,\"message\":\"Sign in required.\"}");
            return;
        }

        String questId = trim(req.getParameter("questId"));
        String peerHandle = normalizeHandle(req.getParameter("peerHandle"));
        String text = trim(req.getParameter("message"));
        if (text.isEmpty()) {
            text = trim(req.getParameter("messageText"));
        }

        Quest quest = store.getQuestById(questId);
        if (quest == null || peerHandle.isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.write("{\"success\":false,\"message\":\"Missing questId or peerHandle.\"}");
            return;
        }
        if (text.isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.write("{\"success\":false,\"message\":\"Message cannot be empty.\"}");
            return;
        }
        if (text.length() > 1000) {
            text = text.substring(0, 1000);
        }

        String leadHandle = normalizeHandle(quest.getPostedByHandle());
        String me = normalizeHandle(currentUser.getHandle());
        boolean allowed = me.equalsIgnoreCase(leadHandle) || me.equalsIgnoreCase(peerHandle);
        if (!allowed) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            out.write("{\"success\":false,\"message\":\"Not authorized to send messages in this conversation.\"}");
            return;
        }

        String receiver = me.equalsIgnoreCase(leadHandle) ? peerHandle : leadHandle;
        store.addQuestMessage(questId, me, receiver, text);
        String otherHandle = me.equalsIgnoreCase(leadHandle) ? peerHandle : leadHandle;
        store.markQuestMessagesRead(questId, me, otherHandle);

        List<QuestMessage> messages = store.getQuestMessages(questId, leadHandle, peerHandle);
        writeMessagesJson(out, questId, leadHandle, peerHandle, me, messages);
    }

    private void writeMessagesJson(PrintWriter out, String questId, String leadHandle,
                                   String peerHandle, String me, List<QuestMessage> messages) {
        StringBuilder sb = new StringBuilder();
        sb.append("{\"success\":true,")
                .append("\"questId\":\"").append(ClaimServlet.esc(questId)).append("\",")
                .append("\"leadHandle\":\"").append(ClaimServlet.esc(leadHandle)).append("\",")
                .append("\"peerHandle\":\"").append(ClaimServlet.esc(peerHandle)).append("\",")
                .append("\"messages\":[");
        for (int i = 0; i < messages.size(); i++) {
            QuestMessage m = messages.get(i);
            if (i > 0) sb.append(",");
            boolean mine = m.getSenderHandle() != null && m.getSenderHandle().equalsIgnoreCase(me);
            sb.append("{")
                    .append("\"id\":").append(m.getId()).append(",")
                    .append("\"senderHandle\":\"").append(ClaimServlet.esc(m.getSenderHandle())).append("\",")
                    .append("\"receiverHandle\":\"").append(ClaimServlet.esc(m.getReceiverHandle())).append("\",")
                    .append("\"messageText\":\"").append(ClaimServlet.esc(m.getMessageText())).append("\",")
                    .append("\"createdAt\":\"").append(ClaimServlet.esc(m.getCreatedAt())).append("\",")
                    .append("\"mine\":").append(mine)
                    .append("}");
        }
        sb.append("]}");
        out.write(sb.toString());
    }

    private String trim(String v) {
        return v == null ? "" : v.trim();
    }

    private String normalizeHandle(String v) {
        String t = trim(v);
        if (t.isEmpty()) return "";
        return t.startsWith("@") ? t.toLowerCase() : "@" + t.toLowerCase();
    }
}
