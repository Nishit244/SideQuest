package com.sidequest.model;

import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * Represents a hackathon or competition team-up post in the Squad Finder.
 */
public class SquadRequest {
    private final String id;
    private final String title;
    private final String competitionName;
    private final String leadHandle;
    private int currentMembers;
    private final int maxMembers;
    private final List<String> neededSkills;
    private final String deadlineLabel;
    private final String location;
    private final String description;
    private final Set<String> memberHandles = new LinkedHashSet<>();
    private final List<SquadJoinRequest> joinRequests = new ArrayList<>();

    public SquadRequest(String id, String title, String competitionName, String leadHandle,
                        int currentMembers, int maxMembers, List<String> neededSkills,
                        String deadlineLabel, String location, String description) {
        this.id = id;
        this.title = title;
        this.competitionName = competitionName;
        this.leadHandle = leadHandle;
        this.currentMembers = currentMembers;
        this.maxMembers = maxMembers;
        this.neededSkills = neededSkills == null ? new ArrayList<String>() : new ArrayList<String>(neededSkills);
        this.deadlineLabel = deadlineLabel;
        this.location = location;
        this.description = description;
        if (leadHandle != null) {
            this.memberHandles.add(leadHandle);
        }
    }

    public String getId() { return id; }
    public String getTitle() { return title; }
    public String getCompetitionName() { return competitionName; }
    public String getLeadHandle() { return leadHandle; }
    public synchronized int getCurrentMembers() { return currentMembers; }
    public int getMaxMembers() { return maxMembers; }
    public List<String> getNeededSkills() { return Collections.unmodifiableList(neededSkills); }
    public String getDeadlineLabel() { return deadlineLabel; }
    public String getLocation() { return location; }
    public String getDescription() { return description; }
    public Set<String> getMemberHandles() { return Collections.unmodifiableSet(memberHandles); }
    public synchronized List<SquadJoinRequest> getJoinRequests() { return new ArrayList<>(joinRequests); }

    public synchronized int getSpotsNeeded() {
        return Math.max(0, maxMembers - currentMembers);
    }

    public synchronized boolean isFull() {
        return currentMembers >= maxMembers;
    }

    public synchronized boolean isLead(String handle) {
        return handle != null && handle.equalsIgnoreCase(leadHandle);
    }

    public synchronized boolean isMember(String handle) {
        return handle != null && memberHandles.contains(handle);
    }

    public synchronized boolean hasPendingRequest(String handle) {
        if (handle == null) return false;
        for (SquadJoinRequest req : joinRequests) {
            if (req.isPending() && handle.equalsIgnoreCase(req.getApplicantHandle())) {
                return true;
            }
        }
        return false;
    }

    public synchronized int getPendingRequestsCount() {
        int count = 0;
        for (SquadJoinRequest req : joinRequests) {
            if (req.isPending()) count++;
        }
        return count;
    }

    public synchronized void addJoinRequest(SquadJoinRequest request) {
        if (request != null) {
            joinRequests.add(request);
        }
    }

    public synchronized SquadJoinRequest getJoinRequestById(String requestId) {
        for (SquadJoinRequest req : joinRequests) {
            if (req.getId().equals(requestId)) {
                return req;
            }
        }
        return null;
    }

    public synchronized boolean acceptRequest(String requestId) {
        SquadJoinRequest req = getJoinRequestById(requestId);
        if (req == null || !req.isPending() || isFull()) {
            return false;
        }
        req.setStatus(SquadJoinRequest.STATUS_ACCEPTED);
        if (memberHandles.add(req.getApplicantHandle()) || currentMembers < maxMembers) {
            currentMembers = Math.min(maxMembers, currentMembers + 1);
        }
        return true;
    }

    public synchronized boolean rejectRequest(String requestId) {
        SquadJoinRequest req = getJoinRequestById(requestId);
        if (req == null || !req.isPending()) {
            return false;
        }
        joinRequests.remove(req);
        return true;
    }
}
