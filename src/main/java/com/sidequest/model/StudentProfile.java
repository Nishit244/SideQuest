package com.sidequest.model;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Represents a Mumbai college student profile on SideQuest.
 */
public class StudentProfile {
    public static final String ROLE_PEER = "PEER";
    public static final String ROLE_LEAD = "LEAD";

    private String handle;
    private String displayName;
    private String department;
    private String campus;
    private String bio;
    private String avatarInitials;
    private String avatarGradient;
    private String liveStatus;
    private String role = ROLE_PEER;
    private int totalEarned;
    private int completedQuestsCount;
    private Set<String> verifiedSkills;
    private List<VouchBadge> vouchHighlights;
    private List<StoryCard> completedStories;
    private List<ProfilePost> posts;
    private Map<String, Integer> stampCounts;
    private Map<String, Integer> categoryProgress;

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
        this.posts = new ArrayList<>();
        this.stampCounts = new LinkedHashMap<>();
        this.categoryProgress = new LinkedHashMap<>();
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
    public String getRole() { return role == null ? ROLE_PEER : role; }
    public boolean isLead() { return ROLE_LEAD.equalsIgnoreCase(getRole()); }
    public void setRole(String role) {
        if (role != null && (role.equalsIgnoreCase(ROLE_LEAD) || role.toLowerCase().contains("lead") || role.toLowerCase().contains("club"))) {
            this.role = ROLE_LEAD;
        } else {
            this.role = ROLE_PEER;
        }
    }
    public int getTotalEarned() { return totalEarned; }
    public void addEarnings(int amount) { this.totalEarned += amount; }
    public int getCompletedQuestsCount() { return completedQuestsCount; }
    public void incrementCompletedQuestsCount() { this.completedQuestsCount++; }

    private static final String[] RANK_LADDER = {
            "C3", "C2", "C1",
            "B9", "B8", "B7", "B6", "B5", "B4", "B3", "B2", "B1",
            "A9", "A8", "A7", "A6", "A5", "A4", "A3", "A2", "A1"
    };
    private static final int RANK_STEP_PTS = 300;

    public static String computeRank(int points) {
        int idx = Math.max(0, points) / RANK_STEP_PTS;
        if (idx >= RANK_LADDER.length) {
            idx = RANK_LADDER.length - 1;
        }
        return RANK_LADDER[idx];
    }

    public String getRank() {
        return computeRank(this.totalEarned);
    }

    public String getNextRank() {
        int idx = Math.max(0, this.totalEarned) / RANK_STEP_PTS;
        if (idx >= RANK_LADDER.length - 1) {
            return RANK_LADDER[RANK_LADDER.length - 1];
        }
        return RANK_LADDER[idx + 1];
    }

    public int getNextRankThreshold() {
        int idx = Math.max(0, this.totalEarned) / RANK_STEP_PTS;
        if (idx >= RANK_LADDER.length - 1) {
            return (RANK_LADDER.length - 1) * RANK_STEP_PTS;
        }
        return (idx + 1) * RANK_STEP_PTS;
    }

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

    public synchronized void updateProfileDetails(String displayName, String bio, String campus, String liveStatus) {
        updateProfileDetails(displayName, bio, campus, liveStatus, null);
    }

    public synchronized void updateProfileDetails(String displayName, String bio, String campus, String liveStatus, String role) {
        if (displayName != null && !displayName.trim().isEmpty()) {
            this.displayName = displayName.trim();
            String[] parts = this.displayName.split("\\s+");
            if (parts.length > 1) {
                this.avatarInitials = ("" + parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase();
            } else {
                this.avatarInitials = this.displayName.substring(0, Math.min(2, this.displayName.length())).toUpperCase();
            }
        }
        if (bio != null) {
            this.bio = bio.trim();
        }
        if (campus != null && !campus.trim().isEmpty()) {
            this.campus = campus.trim();
        }
        if (liveStatus != null && !liveStatus.trim().isEmpty()) {
            this.liveStatus = liveStatus.trim();
        }
        if (role != null && !role.trim().isEmpty()) {
            setRole(role);
        }
    }

    public synchronized List<ProfilePost> getPosts() {
        return Collections.unmodifiableList(new ArrayList<>(this.posts));
    }

    public synchronized void addPost(ProfilePost post) {
        if (post != null) {
            this.posts.add(0, post);
        }
    }

    public List<StoryCard> getCompletedStories() { return completedStories; }
    public void addStoryCard(StoryCard card) { this.completedStories.add(card); }

    public static final int STAMP_MILESTONE = 3;

    public static final String STAMP_HACKATHON = "HACKATHON_SLAYER";
    public static final String STAMP_PIXEL = "PIXEL_ARCHITECT";
    public static final String STAMP_CREW = "CREW_COMMANDER";
    public static final String STAMP_SCRIBE = "SCRIBE_SUPREME";

    public synchronized void setStampCount(String stampKey, int count) {
        if (stampKey != null && count > 0) {
            this.stampCounts.put(stampKey, count);
            this.categoryProgress.putIfAbsent(stampKey, count * STAMP_MILESTONE);
        }
    }

    public synchronized void incrementStamp(String stampKey) {
        if (stampKey != null && !stampKey.trim().isEmpty()) {
            this.stampCounts.put(stampKey, this.stampCounts.getOrDefault(stampKey, 0) + 1);
        }
    }

    /**
     * Increments verified quest count in a category and only unlocks/upgrades
     * the corresponding Campus Stamp every 3 verified quests (3, 6, 9, ...).
     * Returns true if a stamp was unlocked/upgraded on this completion.
     */
    public synchronized boolean incrementCategoryProgress(String stampKey) {
        if (stampKey == null || stampKey.trim().isEmpty()) {
            return false;
        }
        int next = this.categoryProgress.getOrDefault(stampKey, 0) + 1;
        this.categoryProgress.put(stampKey, next);
        if (next % STAMP_MILESTONE == 0) {
            incrementStamp(stampKey);
            return true;
        }
        return false;
    }

    public synchronized int getCategoryProgress(String stampKey) {
        if (stampKey == null) return 0;
        return this.categoryProgress.getOrDefault(stampKey, 0);
    }

    public synchronized int getCategoryProgressTowardNext(String stampKey) {
        int total = getCategoryProgress(stampKey);
        return total % STAMP_MILESTONE;
    }

    public synchronized int getStampCount(String stampKey) {
        return this.stampCounts.getOrDefault(stampKey, 0);
    }

    public synchronized Map<String, Integer> getStampCounts() {
        return Collections.unmodifiableMap(new LinkedHashMap<>(this.stampCounts));
    }

    public synchronized int getUnlockedStampsCount() {
        int total = 0;
        for (int c : this.stampCounts.values()) {
            if (c > 0) total++;
        }
        return total;
    }
}
