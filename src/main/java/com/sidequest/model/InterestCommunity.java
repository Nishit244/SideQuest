package com.sidequest.model;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Represents a lightweight campus interest community circle with live chat messages.
 */
public class InterestCommunity {
    private final String id;
    private final String name;
    private final String focus;
    private final String iconName;
    private int memberCount;
    private final Set<String> memberHandles = new HashSet<>();
    private final List<CommunityMessage> messages = new ArrayList<>();

    public InterestCommunity(String id, String name, String focus, String iconName, int memberCount) {
        this.id = id;
        this.name = name;
        this.focus = focus;
        this.iconName = iconName;
        this.memberCount = memberCount;
    }

    public String getId() { return id; }
    public String getName() { return name; }
    public String getFocus() { return focus; }
    public String getIconName() { return iconName; }
    public synchronized int getMemberCount() { return memberCount; }

    public synchronized boolean isJoined(String handle) {
        return handle != null && memberHandles.contains(handle);
    }

    public synchronized boolean toggleMembership(String handle) {
        if (handle == null || handle.trim().isEmpty()) {
            return false;
        }
        if (memberHandles.contains(handle)) {
            memberHandles.remove(handle);
            memberCount = Math.max(0, memberCount - 1);
            return false;
        } else {
            memberHandles.add(handle);
            memberCount++;
            return true;
        }
    }

    public synchronized void seedMember(String handle) {
        if (handle != null && !handle.trim().isEmpty()) {
            memberHandles.add(handle);
        }
    }

    public synchronized List<CommunityMessage> getMessages() {
        return new ArrayList<>(messages);
    }

    public synchronized int getMessageCount() {
        return messages.size();
    }

    public synchronized void addMessage(CommunityMessage message) {
        if (message != null) {
            messages.add(message);
        }
    }
}
