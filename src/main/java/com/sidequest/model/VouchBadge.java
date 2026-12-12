package com.sidequest.model;

/**
 * Circular Peer Vouch Highlight badge shown on a student's profile.
 */
public class VouchBadge {
    private String title;
    private int vouchCount;
    private String emoji;
    private String ringGradient;

    public VouchBadge(String title, int vouchCount, String emoji, String ringGradient) {
        this.title = title;
        this.vouchCount = vouchCount;
        this.emoji = emoji;
        this.ringGradient = ringGradient;
    }

    public String getTitle() { return title; }
    public int getVouchCount() { return vouchCount; }
    public String getEmoji() { return emoji; }
    public String getRingGradient() { return ringGradient; }
}
