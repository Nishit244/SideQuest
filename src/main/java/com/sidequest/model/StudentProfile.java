package com.sidequest.model;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Represents a Mumbai college student profile on SideQuest.
 */
public class StudentProfile {
    private String handle;
    private String displayName;
    private String department;
    private String campus;
    private String bio;
    private String avatarInitials;
    private String avatarGradient;
    private String liveStatus;
    private int totalEarned;
    private int completedQuestsCount;
    private Set<String> verifiedSkills;
    private List<VouchBadge> vouchHighlights;
    private List<StoryCard> completedStories;

    public StudentProfile(String handle, String displayName, String department, String campus,
                          String bio, String avatarInitials, String avatarGradient,
                          String liveStatus, int totalEarned, int completedQuestsCount) {
        this.handle = handle;
        this.displayName = displayName;
        this.department = department;
        this.campus = campus;
        this.bio = bio;
        this.avatarInitials = avatarInitials;
        this.avatarGradient = avatarGradient;
        this.liveStatus = liveStatus;
        this.totalEarned = totalEarned;
        this.completedQuestsCount = completedQuestsCount;
        this.verifiedSkills = new HashSet<>();
        this.vouchHighlights = new ArrayList<>();
        this.completedStories = new ArrayList<>();
    }

    public String getHandle() { return handle; }
    public String getDisplayName() { return displayName; }
    public String getDepartment() { return department; }
    public String getCampus() { return campus; }
    public String getBio() { return bio; }
    public String getAvatarInitials() { return avatarInitials; }
    public String getAvatarGradient() { return avatarGradient; }
    public String getLiveStatus() { return liveStatus; }
    public void setLiveStatus(String liveStatus) { this.liveStatus = liveStatus; }
    public int getTotalEarned() { return totalEarned; }
    public void addEarnings(int amount) { this.totalEarned += amount; }
    public int getCompletedQuestsCount() { return completedQuestsCount; }
    public void incrementCompletedQuestsCount() { this.completedQuestsCount++; }

    public Set<String> getVerifiedSkills() { return verifiedSkills; }
    public void addSkill(String skill) { this.verifiedSkills.add(skill); }
    public boolean hasSkill(String skill) {
        if (skill == null || skill.trim().isEmpty()) {
            return true;
        }
        return verifiedSkills.contains(skill);
    }

    public List<VouchBadge> getVouchHighlights() { return vouchHighlights; }
    public void addVouchBadge(VouchBadge badge) { this.vouchHighlights.add(badge); }

    public List<StoryCard> getCompletedStories() { return completedStories; }
    public void addStoryCard(StoryCard card) { this.completedStories.add(card); }
}
