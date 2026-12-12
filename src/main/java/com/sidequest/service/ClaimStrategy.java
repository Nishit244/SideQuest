package com.sidequest.service;

import com.sidequest.model.ClaimResult;
import com.sidequest.model.Quest;
import com.sidequest.model.StudentProfile;

import java.util.List;

/**
 * Two-tier claim strategy interface implementing anti-time-waste gating.
 */
public interface ClaimStrategy {
    ClaimResult claim(Quest quest, StudentProfile student, List<String> squadTags, boolean simulateWithoutSkill);
}
