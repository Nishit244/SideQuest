package com.sidequest.model;

/**
 * Instagram-style vertical Story Card displayed in a student's completed hustle grid.
 */
public class StoryCard {
    private String id;
    private String title;
    private String categoryTag;
    private int payout;
    private String peerVouch;
    private String vouchedByHandle;
    private String completedDate;
    private String cardThemeGradient;
    private String emojiIcon;
    private String proofSnippet;

    public StoryCard(String id, String title, String categoryTag, int payout,
                     String peerVouch, String vouchedByHandle, String completedDate,
                     String cardThemeGradient, String emojiIcon, String proofSnippet) {
        this.id = id;
        this.title = title;
        this.categoryTag = categoryTag;
        this.payout = payout;
        this.peerVouch = peerVouch;
        this.vouchedByHandle = vouchedByHandle;
        this.completedDate = completedDate;
        this.cardThemeGradient = cardThemeGradient;
        this.emojiIcon = emojiIcon;
        this.proofSnippet = proofSnippet;
    }

    public String getId() { return id; }
    public String getTitle() { return title; }
    public String getCategoryTag() { return categoryTag; }
    public int getPayout() { return payout; }
    public String getPeerVouch() { return peerVouch; }
    public String getVouchedByHandle() { return vouchedByHandle; }
    public String getCompletedDate() { return completedDate; }
    public String getCardThemeGradient() { return cardThemeGradient; }
    public String getEmojiIcon() { return emojiIcon; }
    public String getProofSnippet() { return proofSnippet; }
}
