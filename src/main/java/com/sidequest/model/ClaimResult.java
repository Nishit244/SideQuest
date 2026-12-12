package com.sidequest.model;

/**
 * Result returned by a ClaimStrategy execution.
 */
public class ClaimResult {
    public static final String STATUS_CLAIMED = "CLAIMED";
    public static final String STATUS_PROOF_REQUIRED = "PROOF_REQUIRED";
    public static final String STATUS_ALREADY_CLAIMED = "ALREADY_CLAIMED";
    public static final String STATUS_FULL = "FULL";
    public static final String STATUS_NOT_FOUND = "NOT_FOUND";

    private boolean success;
    private String status;
    private String title;
    private String message;
    private String requiredSkill;
    private int updatedSpotsLeft;
    private boolean skillVerified;
    private String questId;

    public ClaimResult(boolean success, String status, String title, String message,
                       String requiredSkill, int updatedSpotsLeft, boolean skillVerified, String questId) {
        this.success = success;
        this.status = status;
        this.title = title;
        this.message = message;
        this.requiredSkill = requiredSkill;
        this.updatedSpotsLeft = updatedSpotsLeft;
        this.skillVerified = skillVerified;
        this.questId = questId;
    }

    public boolean isSuccess() { return success; }
    public String getStatus() { return status; }
    public String getTitle() { return title; }
    public String getMessage() { return message; }
    public String getRequiredSkill() { return requiredSkill; }
    public int getUpdatedSpotsLeft() { return updatedSpotsLeft; }
    public boolean isSkillVerified() { return skillVerified; }
    public String getQuestId() { return questId; }
}
