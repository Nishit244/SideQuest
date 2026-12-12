package com.sidequest.model;

/**
 * Stores a 1-tap sample proof drop submitted when a student lacks a required skill tag.
 */
public class ProofDropRequest {
    private String id;
    private String questId;
    private String questTitle;
    private String studentHandle;
    private String selectedSampleTitle;
    private String proofLink;
    private String note;
    private String status; // "PENDING_APPROVAL"

    public ProofDropRequest(String id, String questId, String questTitle, String studentHandle,
                            String selectedSampleTitle, String proofLink, String note) {
        this.id = id;
        this.questId = questId;
        this.questTitle = questTitle;
        this.studentHandle = studentHandle;
        this.selectedSampleTitle = selectedSampleTitle;
        this.proofLink = proofLink;
        this.note = note;
        this.status = "PENDING_APPROVAL";
    }

    public String getId() { return id; }
    public String getQuestId() { return questId; }
    public String getQuestTitle() { return questTitle; }
    public String getStudentHandle() { return studentHandle; }
    public String getSelectedSampleTitle() { return selectedSampleTitle; }
    public String getProofLink() { return proofLink; }
    public String getNote() { return note; }
    public String getStatus() { return status; }
}
