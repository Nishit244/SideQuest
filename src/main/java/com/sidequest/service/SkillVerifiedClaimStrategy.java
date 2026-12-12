package com.sidequest.service;

import com.sidequest.model.ClaimResult;
import com.sidequest.model.Quest;
import com.sidequest.model.StudentProfile;

import java.util.List;

/**
 * Skill-Gated Claim strategy for Digital Gigs.
 * Allows 1-tap instant claim if the student's HashSet contains the required skill tag;
 * otherwise blocks instant claim and prompts a 1-tap Sample Proof Drop.
 */
public class SkillVerifiedClaimStrategy implements ClaimStrategy {

    @Override
    public ClaimResult claim(Quest quest, StudentProfile student, List<String> squadTags, boolean simulateWithoutSkill) {
        synchronized (quest) {
            if (quest.isClaimedBy(student.getHandle())) {
                return new ClaimResult(
                        false,
                        ClaimResult.STATUS_ALREADY_CLAIMED,
                        "Already Claimed",
                        "You already claimed \"" + quest.getTitle() + "\".",
                        quest.getRequiredSkill(),
                        quest.getSpotsLeft(),
                        true,
                        quest.getId()
                );
            }

            String requiredSkill = quest.getRequiredSkill();
            boolean hasRequiredSkill = !simulateWithoutSkill && student.hasSkill(requiredSkill);

            if (!hasRequiredSkill) {
                return new ClaimResult(
                        false,
                        ClaimResult.STATUS_PROOF_REQUIRED,
                        "Skill Gate: " + requiredSkill + " Required",
                        "Your profile doesn't have the verified \"" + requiredSkill + "\" badge yet. Drop a quick sample proof from your Story Grid to request approval!",
                        requiredSkill,
                        quest.getSpotsLeft(),
                        false,
                        quest.getId()
                );
            }

            if (quest.getSpotsLeft() <= 0) {
                return new ClaimResult(
                        false,
                        ClaimResult.STATUS_FULL,
                        "Gig Already Claimed",
                        "Another verified student already grabbed this quest.",
                        requiredSkill,
                        0,
                        true,
                        quest.getId()
                );
            }

            quest.decrementSpotAndClaim(student.getHandle(), null);
            return new ClaimResult(
                    true,
                    ClaimResult.STATUS_CLAIMED,
                    "Skill Verified \u2713 \u2014 1-Tap Claim",
                    "Your verified \"" + requiredSkill + "\" tag unlocked instant access! \"" + quest.getTitle() + "\" is now yours.",
                    requiredSkill,
                    quest.getSpotsLeft(),
                    true,
                    quest.getId()
            );
        }
    }
}
