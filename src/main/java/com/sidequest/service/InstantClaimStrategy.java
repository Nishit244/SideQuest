package com.sidequest.service;

import com.sidequest.model.ClaimResult;
import com.sidequest.model.Quest;
import com.sidequest.model.StudentProfile;

import java.util.List;

/**
 * Open / Instant Claim strategy for Campus Shifts with synchronized slot decrement.
 */
public class InstantClaimStrategy implements ClaimStrategy {

    @Override
    public ClaimResult claim(Quest quest, StudentProfile student, List<String> squadTags, boolean simulateWithoutSkill) {
        synchronized (quest) {
            if (quest.isClaimedBy(student.getHandle())) {
                return new ClaimResult(
                        false,
                        ClaimResult.STATUS_ALREADY_CLAIMED,
                        "Already Locked In",
                        "You already claimed a spot for \"" + quest.getTitle() + "\".",
                        null,
                        quest.getSpotsLeft(),
                        false,
                        quest.getId()
                );
            }

            int needed = 1 + (squadTags == null ? 0 : squadTags.size());
            if (quest.getSpotsLeft() <= 0) {
                return new ClaimResult(
                        false,
                        ClaimResult.STATUS_FULL,
                        "All Spots Taken",
                        "Sorry, this campus shift is already filled.",
                        null,
                        0,
                        false,
                        quest.getId()
                );
            }
            if (quest.getSpotsLeft() < needed) {
                return new ClaimResult(
                        false,
                        ClaimResult.STATUS_FULL,
                        "Not Enough Spots for Squad",
                        "Only " + quest.getSpotsLeft() + " spot(s) left, cannot claim " + needed + " spots together.",
                        null,
                        quest.getSpotsLeft(),
                        false,
                        quest.getId()
                );
            }

            boolean locked = quest.decrementSpotAndClaim(student.getHandle(), squadTags);
            if (!locked) {
                return new ClaimResult(
                        false,
                        ClaimResult.STATUS_FULL,
                        "Could Not Lock Spot",
                        "Another student claimed this spot just now.",
                        null,
                        quest.getSpotsLeft(),
                        false,
                        quest.getId()
                );
            }

            String squadNote = (squadTags != null && !squadTags.isEmpty())
                    ? " with squad " + String.join(", ", squadTags)
                    : "";
            return new ClaimResult(
                    true,
                    ClaimResult.STATUS_CLAIMED,
                    "Spot Locked Instantly!",
                    "You locked " + needed + " spot(s)" + squadNote + " for \"" + quest.getTitle() + "\". See you on campus!",
                    null,
                    quest.getSpotsLeft(),
                    false,
                    quest.getId()
            );
        }
    }
}
