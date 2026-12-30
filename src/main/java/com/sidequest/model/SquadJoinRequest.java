package com.sidequest.model;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Represents a student's request to join a hackathon or competition squad.
 */
public class SquadJoinRequest {
    public static final String STATUS_PENDING = "PENDING";
    public static final String STATUS_ACCEPTED = "ACCEPTED";
    public static final String STATUS_REJECTED = "REJECTED";

    private final String id;
    private final String applicantHandle;
    private final String applicantName;
    private final String avatarInitials;
    private final List<String> skills;
    private final int xp;
    private final String note;
    private String status;

    public SquadJoinRequest(String id, String applicantHandle, String applicantName,
                            String avatarInitials, List<String> skills, int xp,
                            String note, String status) {
        this.id = id;
        this.applicantHandle = applicantHandle;
        this.applicantName = applicantName;
        this.avatarInitials = avatarInitials;
        this.skills = skills == null ? new ArrayList<String>() : new ArrayList<String>(skills);
        this.xp = xp;
        this.note = note == null ? "" : note;
        this.status = status == null ? STATUS_PENDING : status;
    }

    public String getId() { return id; }
    public String getApplicantHandle() { return applicantHandle; }
    public String getApplicantName() { return applicantName; }
    public String getAvatarInitials() { return avatarInitials; }
    public List<String> getSkills() { return Collections.unmodifiableList(skills); }
    public int getXp() { return xp; }
    public String getNote() { return note; }
    public String getStatus() { return status; }

    public void setStatus(String status) {
        this.status = status;
    }

    public boolean isPending() {
        return STATUS_PENDING.equals(status);
    }

    public boolean isAccepted() {
        return STATUS_ACCEPTED.equals(status);
    }

    public boolean isRejected() {
        return STATUS_REJECTED.equals(status);
    }
}
