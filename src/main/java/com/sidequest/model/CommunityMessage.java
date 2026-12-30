package com.sidequest.model;

/**
 * Represents a single chat message inside an interest community circle.
 */
public class CommunityMessage {
    private final String id;
    private final String senderName;
    private final String senderHandle;
    private final String avatarInitials;
    private final String timestamp;
    private final String text;

    public CommunityMessage(String id, String senderName, String senderHandle,
                            String avatarInitials, String timestamp, String text) {
        this.id = id;
        this.senderName = senderName;
        this.senderHandle = senderHandle;
        this.avatarInitials = avatarInitials;
        this.timestamp = timestamp;
        this.text = text;
    }

    public String getId() { return id; }
    public String getSenderName() { return senderName; }
    public String getSenderHandle() { return senderHandle; }
    public String getAvatarInitials() { return avatarInitials; }
    public String getTimestamp() { return timestamp; }
    public String getText() { return text; }
}
