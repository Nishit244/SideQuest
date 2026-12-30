package com.sidequest.model;


import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ThreadLocalRandom;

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
    public static final String APP_APPLIED = "APPLIED";
    public static final String APP_IN_PROGRESS = "IN_PROGRESS";
    public static final String APP_ACCEPTED = "ACCEPTED";
    public static final String APP_WAITLISTED = "WAITLISTED";
    public static final String APP_SPOTS_FILLED = "SPOTS_FILLED";
    public static final String APP_COMPLETED = "COMPLETED";
    public static final String APP_REJECTED = "REJECTED";
    public static final String APP_DISPUTED = "DISPUTED";

    public static final String PAY_PENDING = "PENDING_PAYMENT";
    public static final String PAY_CLAIMED = "PAYMENT_CLAIMED";
    public static final String PAY_PAID = "PAID";
    public static final String PAY_DISPUTED = "DISPUTED";

    private Set<String> claimedByHandles;
    private Map<String, String> applicationStatuses;
    private Map<String, String> completionPins;
    private Map<String, Boolean> pinVerifiedMap;
    private Map<String, String> payoutStatuses;
    private Map<String, String> payoutRefs;
    private Map<String, Long> appliedAtMillis;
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
        this.applicationStatuses = new HashMap<>();
        this.completionPins = new HashMap<>();
        this.pinVerifiedMap = new HashMap<>();
        this.payoutStatuses = new HashMap<>();
        this.payoutRefs = new HashMap<>();
        this.appliedAtMillis = new HashMap<>();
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
        if (handle == null) return false;
        String target = handle.trim();
        for (String h : claimedByHandles) {
            if (h != null && h.equalsIgnoreCase(target)) {
                return true;
            }
        }
        return false;
    }

    public synchronized boolean decrementSpotAndClaim(String handle, List<String> squadTags) {
        int needed = 1 + (squadTags == null ? 0 : squadTags.size());
        if (spotsLeft < needed || claimedByHandles.contains(handle)) {
            return false;
        }
        spotsLeft -= needed;
        claimedByHandles.add(handle);
        applicationStatuses.put(handle, APP_IN_PROGRESS);
        appliedAtMillis.put(handle, System.currentTimeMillis());
        completionPins.put(handle, generatePin());
        pinVerifiedMap.put(handle, Boolean.FALSE);
        if (squadTags != null && !squadTags.isEmpty()) {
            for (String tag : squadTags) {
                if (tag != null && !tag.trim().isEmpty()) {
                    taggedSquadMembers.add(tag.trim());
                }
            }
        }
        return true;
    }

    public static String generatePin() {
        return String.format("%04d", ThreadLocalRandom.current().nextInt(1000, 10000));
    }

    public synchronized String getCompletionPin(String handle) {
        if (handle == null) return "";
        return completionPins.getOrDefault(handle, "");
    }

    public synchronized String ensureCompletionPin(String handle) {
        if (handle == null) return "";
        String pin = completionPins.get(handle);
        if (pin == null || pin.trim().isEmpty()) {
            pin = generatePin();
            completionPins.put(handle, pin);
        }
        return pin;
    }

    public synchronized void setCompletionPin(String handle, String pin) {
        if (handle != null && pin != null && !pin.trim().isEmpty()) {
            completionPins.put(handle, pin.trim());
        }
    }

    public synchronized boolean isPinVerified(String handle) {
        if (handle == null) return false;
        return Boolean.TRUE.equals(pinVerifiedMap.get(handle));
    }

    public synchronized void setPinVerified(String handle, boolean verified) {
        if (handle != null) {
            pinVerifiedMap.put(handle, verified);
        }
    }

    public synchronized String getPayoutStatus(String handle) {
        if (handle == null) return "";
        return payoutStatuses.getOrDefault(handle, "");
    }

    public synchronized void setPayoutStatus(String handle, String status) {
        if (handle != null && status != null) {
            payoutStatuses.put(handle, status);
        }
    }

    public synchronized String getPayoutRef(String handle) {
        if (handle == null) return "";
        return payoutRefs.getOrDefault(handle, "");
    }

    public synchronized void setPayoutRef(String handle, String ref) {
        if (handle != null) {
            payoutRefs.put(handle, ref == null ? "" : ref.trim());
        }
    }

    public synchronized boolean hasDisputedPayout() {
        for (String st : payoutStatuses.values()) {
            if (PAY_DISPUTED.equals(st)) {
                return true;
            }
        }
        for (String st : applicationStatuses.values()) {
            if (APP_DISPUTED.equals(st)) {
                return true;
            }
        }
        return false;
    }

    public synchronized String getApplicationStatus(String handle) {
        if (handle == null) return APP_IN_PROGRESS;
        return applicationStatuses.getOrDefault(handle, claimedByHandles.contains(handle) ? APP_IN_PROGRESS : "");
    }

    public synchronized void setApplicationStatus(String handle, String status) {
        if (handle != null && status != null) {
            applicationStatuses.put(handle, status);
        }
    }

    public synchronized long getAppliedAtMillis(String handle) {
        if (handle == null) return Long.MAX_VALUE;
        return appliedAtMillis.getOrDefault(handle, Long.MAX_VALUE);
    }

    public synchronized void setAppliedAtMillis(String handle, long millis) {
        if (handle != null) {
            appliedAtMillis.put(handle, millis);
        }
    }

    public synchronized int getAcceptedCount() {
        int count = 0;
        for (String handle : claimedByHandles) {
            String st = getApplicationStatus(handle);
            if (APP_ACCEPTED.equals(st) || APP_IN_PROGRESS.equals(st) || APP_COMPLETED.equals(st)) {
                count++;
            }
        }
        return count;
    }

    public synchronized boolean isFilled() {
        return spotsLeft <= 0 || getAcceptedCount() >= totalSpots;
    }

    public synchronized void releaseSpot(String handle) {
        if (claimedByHandles.contains(handle)) {
            applicationStatuses.put(handle, APP_SPOTS_FILLED);
            spotsLeft = Math.min(totalSpots, spotsLeft + 1);
        }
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
