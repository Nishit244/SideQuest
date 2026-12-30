package com.sidequest.model;

/**
 * Represents a personal Lead <-> Peer message scoped to an active quest.
 */
public class QuestMessage {
    private final int id;
    private final String questId;
    private final String senderHandle;
    private final String receiverHandle;
    private final String messageText;
    private final String createdAt;

    public QuestMessage(int id, String questId, String senderHandle, String receiverHandle,
                        String messageText, String createdAt) {
        this.id = id;
        this.questId = questId;
        this.senderHandle = senderHandle;
        this.receiverHandle = receiverHandle;
        this.messageText = messageText;
        this.createdAt = createdAt;
    }

    public int getId() { return id; }
    public String getQuestId() { return questId; }
    public String getSenderHandle() { return senderHandle; }
    public String getReceiverHandle() { return receiverHandle; }
    public String getMessageText() { return messageText; }
    public String getCreatedAt() { return createdAt; }

    public static class NotificationItem {
        public final String questId;
        public final String questTitle;
        public final String questLeadHandle;
        public final String senderHandle;
        public final String messageText;
        public final String createdAt;

        public NotificationItem(String questId, String questTitle, String questLeadHandle,
                                String senderHandle, String messageText, String createdAt) {
            this.questId = questId;
            this.questTitle = questTitle;
            this.questLeadHandle = questLeadHandle;
            this.senderHandle = senderHandle;
            this.messageText = messageText;
            this.createdAt = createdAt;
        }
    }
}
