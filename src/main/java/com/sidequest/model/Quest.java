package com.sidequest.model;


import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Represents either a Digital Gig (skill-gated) or an Offline Campus Shift (open/instant claim).
 */
public class Quest {
    public static final String TYPE_DIGITAL = "DIGITAL";
    public static final String TYPE_SHIFT = "SHIFT";

    private String id;
    private String title;
    private String description;
    private String type; // DIGITAL or SHIFT
    private String categoryLabel;
    private int payout;
    private String payoutUnit; // e.g., "", "/shift"
    private String timeWindow;
    private String location;
    private String postedByHandle;
    private String postedAgo;
    private boolean skillGated;
    private String requiredSkill;
    private int totalSpots;
    private int spotsLeft;
    private boolean squadClaimAllowed;
    private Set<String> claimedByHandles;
    private List<String> taggedSquadMembers;
    private String coverImageUrl;

    public Quest(String id, String title, String description, String type, String categoryLabel,
                 int payout, String payoutUnit, String timeWindow, String location,
                 String postedByHandle, String postedAgo, boolean skillGated,
                 String requiredSkill, int totalSpots, int spotsLeft, boolean squadClaimAllowed) {
        this.id = id;
        this.title = title;
        this.description = description;
        this.type = type;
        this.categoryLabel = categoryLabel;
        this.payout = payout;
        this.payoutUnit = payoutUnit == null ? "" : payoutUnit;
        this.timeWindow = timeWindow;
        this.location = location;
        this.postedByHandle = postedByHandle;
        this.postedAgo = postedAgo;
        this.skillGated = skillGated;
        this.requiredSkill = requiredSkill;
        this.totalSpots = totalSpots;
        this.spotsLeft = spotsLeft;
        this.squadClaimAllowed = squadClaimAllowed;
        this.claimedByHandles = new HashSet<>();
        this.taggedSquadMembers = new ArrayList<>();
    }

    public String getId() { return id; }
    public String getTitle() { return title; }
    public String getDescription() { return description; }
    public String getType() { return type; }
    public String getCategoryLabel() { return categoryLabel; }
    public int getPayout() { return payout; }
    public String getPayoutUnit() { return payoutUnit; }
    public String getTimeWindow() { return timeWindow; }
    public String getLocation() { return location; }
    public String getPostedByHandle() { return postedByHandle; }
    public String getPostedAgo() { return postedAgo; }
    public boolean isSkillGated() { return skillGated; }
    public String getRequiredSkill() { return requiredSkill; }
    public int getTotalSpots() { return totalSpots; }
    public int getSpotsLeft() { return spotsLeft; }
    public void setSpotsLeft(int spotsLeft) { this.spotsLeft = spotsLeft; }
    public boolean isSquadClaimAllowed() { return squadClaimAllowed; }
    public Set<String> getClaimedByHandles() { return claimedByHandles; }
    public List<String> getTaggedSquadMembers() { return taggedSquadMembers; }

    public synchronized boolean isClaimedBy(String handle) {
        return claimedByHandles.contains(handle);
    }

    public synchronized boolean decrementSpotAndClaim(String handle, List<String> squadTags) {
        int needed = 1 + (squadTags == null ? 0 : squadTags.size());
        if (spotsLeft < needed || claimedByHandles.contains(handle)) {
            return false;
        }
        spotsLeft -= needed;
        claimedByHandles.add(handle);
        if (squadTags != null && !squadTags.isEmpty()) {
            for (String tag : squadTags) {
                if (tag != null && !tag.trim().isEmpty()) {
                    taggedSquadMembers.add(tag.trim());
                }
            }
        }
        return true;
    }

    public boolean isDigital() { return TYPE_DIGITAL.equals(type); }
    public boolean isShift() { return TYPE_SHIFT.equals(type); }
public String getCoverImageUrl() {
    return coverImageUrl;
}

public void setCoverImageUrl(String coverImageUrl) {
    this.coverImageUrl = coverImageUrl;
}


}
