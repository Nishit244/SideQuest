package com.sidequest.model;

/**
 * Urgent 24h Flash Story Drop displayed in the top Instagram-style story ring bar.
 */
public class FlashStoryDrop {
    private String id;
    private String shortLabel;
    private String headline;
    private String detail;
    private int payout;
    private String timeLeft;
    private String location;
    private String postedByHandle;
    private String emoji;
    private String ringGradient;
    private String cardGradient;
    private boolean claimed;
    private String claimedByHandle;

    public FlashStoryDrop(String id, String shortLabel, String headline, String detail,
                          int payout, String timeLeft, String location, String postedByHandle,
                          String emoji, String ringGradient, String cardGradient) {
        this.id = id;
        this.shortLabel = shortLabel;
        this.headline = headline;
        this.detail = detail;
        this.payout = payout;
        this.timeLeft = timeLeft;
        this.location = location;
        this.postedByHandle = postedByHandle;
        this.emoji = emoji;
        this.ringGradient = ringGradient;
        this.cardGradient = cardGradient;
        this.claimed = false;
    }

    public String getId() { return id; }
    public String getShortLabel() { return shortLabel; }
    public String getHeadline() { return headline; }
    public String getDetail() { return detail; }
    public int getPayout() { return payout; }
    public String getTimeLeft() { return timeLeft; }
    public String getLocation() { return location; }
    public String getPostedByHandle() { return postedByHandle; }
    public String getEmoji() { return emoji; }
    public String getRingGradient() { return ringGradient; }
    public String getCardGradient() { return cardGradient; }
    public boolean isClaimed() { return claimed; }
    public String getClaimedByHandle() { return claimedByHandle; }

    public synchronized boolean claim(String handle) {
        if (claimed) {
            return false;
        }
        this.claimed = true;
        this.claimedByHandle = handle;
        return true;
    }
}
