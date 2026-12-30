package com.sidequest.dao;

import com.sidequest.model.CommunityMessage;
import com.sidequest.model.FlashStoryDrop;
import com.sidequest.model.InterestCommunity;
import com.sidequest.model.ProfilePost;
import com.sidequest.model.ProofDropRequest;
import com.sidequest.model.Quest;
import com.sidequest.model.QuestMessage;
import com.sidequest.model.SquadJoinRequest;
import com.sidequest.model.SquadRequest;
import com.sidequest.model.StoryCard;
import com.sidequest.model.StudentProfile;
import com.sidequest.model.VouchBadge;
import com.sidequest.util.DbConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * JDBC Data Access Object for SideQuest entities using PreparedStatement and try-with-resources.
 */
public class SideQuestDao {

    // -------------------------------------------------------------------------
    // Profiles
    // -------------------------------------------------------------------------

    public Map<String, StudentProfile> loadAllProfiles() throws SQLException {
        Map<String, StudentProfile> map = new HashMap<>();
        String sql = "SELECT handle, display_name, department, campus, bio, avatar_initials, "
                + "avatar_gradient, live_status, role, total_earned, completed_quests_count "
                + "FROM profiles ORDER BY handle";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                StudentProfile p = new StudentProfile(
                        rs.getString("handle"),
                        rs.getString("display_name"),
                        rs.getString("department"),
                        rs.getString("campus"),
                        rs.getString("bio"),
                        rs.getString("avatar_initials"),
                        rs.getString("avatar_gradient"),
                        rs.getString("live_status"),
                        rs.getInt("total_earned"),
                        rs.getInt("completed_quests_count")
                );
                p.setRole(rs.getString("role"));
                map.put(p.getHandle().toLowerCase(), p);
            }
        }
        if (map.isEmpty()) {
            return map;
        }
        loadProfileSkills(map);
        loadProfileStamps(map);
        loadVouchBadges(map);
        loadStoryCards(map);
        loadProfilePosts(map);
        return map;
    }

    private void loadProfileSkills(Map<String, StudentProfile> map) throws SQLException {
        String sql = "SELECT handle, skill FROM profile_skills";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                StudentProfile p = map.get(rs.getString("handle").toLowerCase());
                if (p != null) {
                    p.addSkill(rs.getString("skill"));
                }
            }
        }
    }

    private void loadProfileStamps(Map<String, StudentProfile> map) throws SQLException {
        String sql = "SELECT handle, stamp_key, stamp_count, category_progress FROM profile_stamps";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                StudentProfile p = map.get(rs.getString("handle").toLowerCase());
                if (p != null) {
                    String key = rs.getString("stamp_key");
                    int count = rs.getInt("stamp_count");
                    if (count > 0) {
                        p.setStampCount(key, count);
                    }
                }
            }
        }
    }

    private void loadVouchBadges(Map<String, StudentProfile> map) throws SQLException {
        String sql = "SELECT handle, title, vouch_count, emoji, ring_gradient FROM vouch_badges ORDER BY id";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                StudentProfile p = map.get(rs.getString("handle").toLowerCase());
                if (p != null) {
                    p.addVouchBadge(new VouchBadge(
                            rs.getString("title"),
                            rs.getInt("vouch_count"),
                            rs.getString("emoji"),
                            rs.getString("ring_gradient")
                    ));
                }
            }
        }
    }

    private void loadStoryCards(Map<String, StudentProfile> map) throws SQLException {
        String sql = "SELECT id, handle, title, category_tag, payout, peer_vouch, vouched_by_handle, "
                + "completed_date, card_theme_gradient, emoji_icon, proof_snippet "
                + "FROM story_cards ORDER BY created_at DESC, id";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                StudentProfile p = map.get(rs.getString("handle").toLowerCase());
                if (p != null) {
                    p.addStoryCard(new StoryCard(
                            rs.getString("id"),
                            rs.getString("title"),
                            rs.getString("category_tag"),
                            rs.getInt("payout"),
                            rs.getString("peer_vouch"),
                            rs.getString("vouched_by_handle"),
                            rs.getString("completed_date"),
                            rs.getString("card_theme_gradient"),
                            rs.getString("emoji_icon"),
                            rs.getString("proof_snippet")
                    ));
                }
            }
        }
    }

    private void loadProfilePosts(Map<String, StudentProfile> map) throws SQLException {
        String sql = "SELECT id, author_handle, media_path, media_type, caption, tag, created_at_label "
                + "FROM profile_posts ORDER BY created_at ASC";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                StudentProfile p = map.get(rs.getString("author_handle").toLowerCase());
                if (p != null) {
                    p.addPost(new ProfilePost(
                            rs.getString("id"),
                            rs.getString("author_handle"),
                            rs.getString("media_path"),
                            rs.getString("media_type"),
                            rs.getString("caption"),
                            rs.getString("tag"),
                            rs.getString("created_at_label")
                    ));
                }
            }
        }
    }

    public void insertProfile(StudentProfile profile) throws SQLException {
        String sql = "INSERT INTO profiles (handle, display_name, department, campus, bio, "
                + "avatar_initials, avatar_gradient, live_status, role, total_earned, completed_quests_count) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, profile.getHandle().toLowerCase());
            ps.setString(2, profile.getDisplayName());
            ps.setString(3, profile.getDepartment());
            ps.setString(4, profile.getCampus());
            ps.setString(5, profile.getBio());
            ps.setString(6, profile.getAvatarInitials());
            ps.setString(7, profile.getAvatarGradient());
            ps.setString(8, profile.getLiveStatus());
            ps.setString(9, profile.getRole());
            ps.setInt(10, profile.getTotalEarned());
            ps.setInt(11, profile.getCompletedQuestsCount());
            ps.executeUpdate();
        }
    }

    public void updateProfileDetails(StudentProfile profile) throws SQLException {
        String sql = "UPDATE profiles SET display_name = ?, bio = ?, campus = ?, live_status = ?, "
                + "avatar_initials = ?, role = ? WHERE handle = ?";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, profile.getDisplayName());
            ps.setString(2, profile.getBio());
            ps.setString(3, profile.getCampus());
            ps.setString(4, profile.getLiveStatus());
            ps.setString(5, profile.getAvatarInitials());
            ps.setString(6, profile.getRole());
            ps.setString(7, profile.getHandle().toLowerCase());
            ps.executeUpdate();
        }
    }

    public void updateProfileRewards(StudentProfile profile, String stampKey) throws SQLException {
        String updateProfileSql = "UPDATE profiles SET total_earned = ?, completed_quests_count = ? WHERE handle = ?";
        String upsertStampSql = "INSERT INTO profile_stamps (handle, stamp_key, stamp_count, category_progress) "
                + "VALUES (?, ?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE stamp_count = VALUES(stamp_count), category_progress = VALUES(category_progress)";
        try (Connection conn = DbConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(updateProfileSql)) {
                ps.setInt(1, profile.getTotalEarned());
                ps.setInt(2, profile.getCompletedQuestsCount());
                ps.setString(3, profile.getHandle().toLowerCase());
                ps.executeUpdate();
            }
            if (stampKey != null && !stampKey.trim().isEmpty()) {
                try (PreparedStatement ps = conn.prepareStatement(upsertStampSql)) {
                    ps.setString(1, profile.getHandle().toLowerCase());
                    ps.setString(2, stampKey);
                    ps.setInt(3, profile.getStampCount(stampKey));
                    ps.setInt(4, profile.getCategoryProgress(stampKey));
                    ps.executeUpdate();
                }
            }
        }
    }

    public void insertStoryCard(String handle, StoryCard card) throws SQLException {
        String sql = "INSERT INTO story_cards (id, handle, title, category_tag, payout, peer_vouch, "
                + "vouched_by_handle, completed_date, card_theme_gradient, emoji_icon, proof_snippet) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, card.getId());
            ps.setString(2, handle.toLowerCase());
            ps.setString(3, card.getTitle());
            ps.setString(4, card.getCategoryTag());
            ps.setInt(5, card.getPayout());
            ps.setString(6, card.getPeerVouch());
            ps.setString(7, card.getVouchedByHandle());
            ps.setString(8, card.getCompletedDate());
            ps.setString(9, card.getCardThemeGradient());
            ps.setString(10, card.getEmojiIcon());
            ps.setString(11, card.getProofSnippet());
            ps.executeUpdate();
        }
    }

    public void insertProfilePost(ProfilePost post) throws SQLException {
        String sql = "INSERT INTO profile_posts (id, author_handle, media_path, media_type, caption, tag, created_at_label) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, post.getId());
            ps.setString(2, post.getAuthorHandle().toLowerCase());
            ps.setString(3, post.getMediaPath());
            ps.setString(4, post.getMediaType());
            ps.setString(5, post.getCaption());
            ps.setString(6, post.getTag());
            ps.setString(7, post.getCreatedAt());
            ps.executeUpdate();
        }
    }

    // -------------------------------------------------------------------------
    // Flash Story Drops
    // -------------------------------------------------------------------------

    public List<FlashStoryDrop> loadAllFlashDrops() throws SQLException {
        List<FlashStoryDrop> list = new ArrayList<>();
        String sql = "SELECT id, short_label, headline, detail, payout, time_left, location, "
                + "posted_by_handle, emoji, ring_gradient, card_gradient, claimed, claimed_by_handle "
                + "FROM flash_story_drops ORDER BY id";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                FlashStoryDrop drop = new FlashStoryDrop(
                        rs.getString("id"),
                        rs.getString("short_label"),
                        rs.getString("headline"),
                        rs.getString("detail"),
                        rs.getInt("payout"),
                        rs.getString("time_left"),
                        rs.getString("location"),
                        rs.getString("posted_by_handle"),
                        rs.getString("emoji"),
                        rs.getString("ring_gradient"),
                        rs.getString("card_gradient")
                );
                if (rs.getBoolean("claimed")) {
                    drop.claim(rs.getString("claimed_by_handle"));
                }
                list.add(drop);
            }
        }
        return list;
    }

    // -------------------------------------------------------------------------
    // Quests & Applications
    // -------------------------------------------------------------------------

    public List<Quest> loadAllQuests() throws SQLException {
        List<Quest> list = new ArrayList<>();
        Map<String, Quest> byId = new HashMap<>();
        String sql = "SELECT id, title, description, type, category_label, payout, payout_unit, "
                + "time_window, location, posted_by_handle, posted_ago, skill_gated, required_skill, "
                + "total_spots, spots_left, squad_claim_allowed, cover_image_url "
                + "FROM quests ORDER BY created_at DESC, id";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Quest q = new Quest(
                        rs.getString("id"),
                        rs.getString("title"),
                        rs.getString("description"),
                        rs.getString("type"),
                        rs.getString("category_label"),
                        rs.getInt("payout"),
                        rs.getString("payout_unit"),
                        rs.getString("time_window"),
                        rs.getString("location"),
                        rs.getString("posted_by_handle"),
                        rs.getString("posted_ago"),
                        rs.getBoolean("skill_gated"),
                        rs.getString("required_skill"),
                        rs.getInt("total_spots"),
                        rs.getInt("spots_left"),
                        rs.getBoolean("squad_claim_allowed")
                );
                q.setCoverImageUrl(rs.getString("cover_image_url"));
                list.add(q);
                byId.put(q.getId(), q);
            }
        }
        if (!byId.isEmpty()) {
            loadQuestApplications(byId);
            loadQuestSquadTags(byId);
        }
        return list;
    }

    private void loadQuestApplications(Map<String, Quest> byId) throws SQLException {
        String sql = "SELECT quest_id, applicant_handle, application_status, completion_pin, "
                + "pin_verified, payout_status, payout_ref, applied_at FROM quest_applications";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Quest q = byId.get(rs.getString("quest_id"));
                if (q != null) {
                    String handle = rs.getString("applicant_handle");
                    q.getClaimedByHandles().add(handle);
                    q.setApplicationStatus(handle, rs.getString("application_status"));
                    java.sql.Timestamp appliedTs = rs.getTimestamp("applied_at");
                    if (appliedTs != null) {
                        q.setAppliedAtMillis(handle, appliedTs.getTime());
                    }
                    String pin = rs.getString("completion_pin");
                    if (pin != null && !pin.trim().isEmpty()) {
                        q.setCompletionPin(handle, pin);
                    }
                    q.setPinVerified(handle, rs.getBoolean("pin_verified"));
                    String payoutStatus = rs.getString("payout_status");
                    if (payoutStatus != null && !payoutStatus.isEmpty()) {
                        q.setPayoutStatus(handle, payoutStatus);
                    }
                    String payoutRef = rs.getString("payout_ref");
                    if (payoutRef != null && !payoutRef.isEmpty()) {
                        q.setPayoutRef(handle, payoutRef);
                    }
                }
            }
        }
    }

    private void loadQuestSquadTags(Map<String, Quest> byId) throws SQLException {
        String sql = "SELECT quest_id, member_tag FROM quest_squad_tags ORDER BY id";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Quest q = byId.get(rs.getString("quest_id"));
                if (q != null) {
                    q.getTaggedSquadMembers().add(rs.getString("member_tag"));
                }
            }
        }
    }

    public void insertQuest(Quest q) throws SQLException {
        String sql = "INSERT INTO quests (id, title, description, type, category_label, payout, payout_unit, "
                + "time_window, location, posted_by_handle, posted_ago, skill_gated, required_skill, "
                + "total_spots, spots_left, squad_claim_allowed, cover_image_url) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, q.getId());
            ps.setString(2, q.getTitle());
            ps.setString(3, q.getDescription());
            ps.setString(4, q.getType());
            ps.setString(5, q.getCategoryLabel());
            ps.setInt(6, q.getPayout());
            ps.setString(7, q.getPayoutUnit());
            ps.setString(8, q.getTimeWindow());
            ps.setString(9, q.getLocation());
            ps.setString(10, q.getPostedByHandle());
            ps.setString(11, q.getPostedAgo());
            ps.setBoolean(12, q.isSkillGated());
            ps.setString(13, q.getRequiredSkill());
            ps.setInt(14, q.getTotalSpots());
            ps.setInt(15, q.getSpotsLeft());
            ps.setBoolean(16, q.isSquadClaimAllowed());
            ps.setString(17, q.getCoverImageUrl());
            ps.executeUpdate();
        }
    }

    public void upsertQuestApplication(Quest q, String applicantHandle, List<String> squadTags) throws SQLException {
        String updateSpotsSql = "UPDATE quests SET spots_left = ? WHERE id = ?";
        String upsertAppSql = "INSERT INTO quest_applications "
                + "(quest_id, applicant_handle, application_status, completion_pin, pin_verified, payout_status, payout_ref) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE "
                + "application_status = VALUES(application_status), "
                + "completion_pin = VALUES(completion_pin), "
                + "pin_verified = VALUES(pin_verified), "
                + "payout_status = VALUES(payout_status), "
                + "payout_ref = VALUES(payout_ref)";
        String insertTagSql = "INSERT INTO quest_squad_tags (quest_id, member_tag) VALUES (?, ?)";

        try (Connection conn = DbConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(updateSpotsSql)) {
                ps.setInt(1, q.getSpotsLeft());
                ps.setString(2, q.getId());
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(upsertAppSql)) {
                ps.setString(1, q.getId());
                ps.setString(2, applicantHandle);
                ps.setString(3, q.getApplicationStatus(applicantHandle));
                ps.setString(4, q.getCompletionPin(applicantHandle));
                ps.setBoolean(5, q.isPinVerified(applicantHandle));
                ps.setString(6, q.getPayoutStatus(applicantHandle));
                ps.setString(7, q.getPayoutRef(applicantHandle));
                ps.executeUpdate();
            }
            if (squadTags != null && !squadTags.isEmpty()) {
                try (PreparedStatement ps = conn.prepareStatement(insertTagSql)) {
                    for (String tag : squadTags) {
                        if (tag != null && !tag.trim().isEmpty()) {
                            ps.setString(1, q.getId());
                            ps.setString(2, tag.trim());
                            ps.addBatch();
                        }
                    }
                    ps.executeBatch();
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // Proof Drop Requests
    // -------------------------------------------------------------------------

    public List<ProofDropRequest> loadAllProofDrops() throws SQLException {
        List<ProofDropRequest> list = new ArrayList<>();
        String sql = "SELECT id, quest_id, quest_title, student_handle, selected_sample_title, proof_link, note "
                + "FROM proof_drop_requests ORDER BY created_at DESC";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new ProofDropRequest(
                        rs.getString("id"),
                        rs.getString("quest_id"),
                        rs.getString("quest_title"),
                        rs.getString("student_handle"),
                        rs.getString("selected_sample_title"),
                        rs.getString("proof_link"),
                        rs.getString("note")
                ));
            }
        }
        return list;
    }

    public void insertProofDrop(ProofDropRequest req) throws SQLException {
        String sql = "INSERT INTO proof_drop_requests "
                + "(id, quest_id, quest_title, student_handle, selected_sample_title, proof_link, note, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, req.getId());
            ps.setString(2, req.getQuestId());
            ps.setString(3, req.getQuestTitle());
            ps.setString(4, req.getStudentHandle());
            ps.setString(5, req.getSelectedSampleTitle());
            ps.setString(6, req.getProofLink());
            ps.setString(7, req.getNote());
            ps.setString(8, req.getStatus());
            ps.executeUpdate();
        }
    }

    // -------------------------------------------------------------------------
    // Squad Requests
    // -------------------------------------------------------------------------

    public List<SquadRequest> loadAllSquadRequests() throws SQLException {
        List<SquadRequest> list = new ArrayList<>();
        Map<String, SquadRequest> byId = new HashMap<>();
        Map<String, List<String>> skillsBySquad = new HashMap<>();

        String skillsSql = "SELECT squad_id, skill FROM squad_needed_skills ORDER BY id";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(skillsSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String squadId = rs.getString("squad_id");
                skillsBySquad.computeIfAbsent(squadId, k -> new ArrayList<>()).add(rs.getString("skill"));
            }
        }

        String sql = "SELECT id, title, competition_name, lead_handle, current_members, max_members, "
                + "deadline_label, location, description FROM squad_requests ORDER BY id";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String id = rs.getString("id");
                SquadRequest sq = new SquadRequest(
                        id,
                        rs.getString("title"),
                        rs.getString("competition_name"),
                        rs.getString("lead_handle"),
                        rs.getInt("current_members"),
                        rs.getInt("max_members"),
                        skillsBySquad.getOrDefault(id, new ArrayList<>()),
                        rs.getString("deadline_label"),
                        rs.getString("location"),
                        rs.getString("description")
                );
                list.add(sq);
                byId.put(id, sq);
            }
        }

        if (!byId.isEmpty()) {
            loadSquadJoinRequests(byId);
        }
        return list;
    }

    private void loadSquadJoinRequests(Map<String, SquadRequest> byId) throws SQLException {
        Map<String, List<String>> skillsByReq = new HashMap<>();
        String skillsSql = "SELECT request_id, skill FROM squad_join_request_skills ORDER BY id";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(skillsSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String reqId = rs.getString("request_id");
                skillsByReq.computeIfAbsent(reqId, k -> new ArrayList<>()).add(rs.getString("skill"));
            }
        }

        String sql = "SELECT id, squad_id, applicant_handle, applicant_name, avatar_initials, xp, note, status "
                + "FROM squad_join_requests ORDER BY id";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                SquadRequest sq = byId.get(rs.getString("squad_id"));
                if (sq != null) {
                    String id = rs.getString("id");
                    sq.addJoinRequest(new SquadJoinRequest(
                            id,
                            rs.getString("applicant_handle"),
                            rs.getString("applicant_name"),
                            rs.getString("avatar_initials"),
                            skillsByReq.getOrDefault(id, new ArrayList<>()),
                            rs.getInt("xp"),
                            rs.getString("note"),
                            rs.getString("status")
                    ));
                }
            }
        }
    }

    public void insertSquadJoinRequest(String squadId, SquadJoinRequest req) throws SQLException {
        String sql = "INSERT INTO squad_join_requests "
                + "(id, squad_id, applicant_handle, applicant_name, avatar_initials, xp, note, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        String skillSql = "INSERT INTO squad_join_request_skills (request_id, skill) VALUES (?, ?)";
        try (Connection conn = DbConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, req.getId());
                ps.setString(2, squadId);
                ps.setString(3, req.getApplicantHandle());
                ps.setString(4, req.getApplicantName());
                ps.setString(5, req.getAvatarInitials());
                ps.setInt(6, req.getXp());
                ps.setString(7, req.getNote());
                ps.setString(8, req.getStatus());
                ps.executeUpdate();
            }
            if (!req.getSkills().isEmpty()) {
                try (PreparedStatement ps = conn.prepareStatement(skillSql)) {
                    for (String skill : req.getSkills()) {
                        ps.setString(1, req.getId());
                        ps.setString(2, skill);
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }
            }
        }
    }

    public void updateSquadDecision(SquadRequest squad, String requestId, boolean accept) throws SQLException {
        try (Connection conn = DbConnection.getConnection()) {
            if (accept) {
                String updReq = "UPDATE squad_join_requests SET status = ? WHERE id = ? AND squad_id = ?";
                String updSquad = "UPDATE squad_requests SET current_members = ? WHERE id = ?";
                try (PreparedStatement ps = conn.prepareStatement(updReq)) {
                    ps.setString(1, SquadJoinRequest.STATUS_ACCEPTED);
                    ps.setString(2, requestId);
                    ps.setString(3, squad.getId());
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = conn.prepareStatement(updSquad)) {
                    ps.setInt(1, squad.getCurrentMembers());
                    ps.setString(2, squad.getId());
                    ps.executeUpdate();
                }
            } else {
                String delReq = "DELETE FROM squad_join_requests WHERE id = ? AND squad_id = ?";
                try (PreparedStatement ps = conn.prepareStatement(delReq)) {
                    ps.setString(1, requestId);
                    ps.setString(2, squad.getId());
                    ps.executeUpdate();
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // Interest Communities
    // -------------------------------------------------------------------------

    public List<InterestCommunity> loadAllCommunities() throws SQLException {
        List<InterestCommunity> list = new ArrayList<>();
        Map<String, InterestCommunity> byId = new HashMap<>();

        String sql = "SELECT id, name, focus, icon_name, member_count FROM communities ORDER BY id";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                InterestCommunity c = new InterestCommunity(
                        rs.getString("id"),
                        rs.getString("name"),
                        rs.getString("focus"),
                        rs.getString("icon_name"),
                        rs.getInt("member_count")
                );
                list.add(c);
                byId.put(c.getId(), c);
            }
        }

        if (!byId.isEmpty()) {
            loadCommunityMembers(byId);
            loadCommunityMessages(byId);
        }
        return list;
    }

    private void loadCommunityMembers(Map<String, InterestCommunity> byId) throws SQLException {
        String sql = "SELECT community_id, member_handle FROM community_members";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                InterestCommunity c = byId.get(rs.getString("community_id"));
                if (c != null) {
                    c.seedMember(rs.getString("member_handle"));
                }
            }
        }
    }

    private void loadCommunityMessages(Map<String, InterestCommunity> byId) throws SQLException {
        String sql = "SELECT id, community_id, sender_name, sender_handle, avatar_initials, timestamp_label, message_text "
                + "FROM community_messages ORDER BY created_at ASC, id ASC";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                InterestCommunity c = byId.get(rs.getString("community_id"));
                if (c != null) {
                    c.addMessage(new CommunityMessage(
                            rs.getString("id"),
                            rs.getString("sender_name"),
                            rs.getString("sender_handle"),
                            rs.getString("avatar_initials"),
                            rs.getString("timestamp_label"),
                            rs.getString("message_text")
                    ));
                }
            }
        }
    }

    public void updateCommunityMembership(InterestCommunity community, String handle, boolean joined) throws SQLException {
        String updCount = "UPDATE communities SET member_count = ? WHERE id = ?";
        try (Connection conn = DbConnection.getConnection()) {
            if (joined) {
                String ins = "INSERT IGNORE INTO community_members (community_id, member_handle) VALUES (?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(ins)) {
                    ps.setString(1, community.getId());
                    ps.setString(2, handle);
                    ps.executeUpdate();
                }
            } else {
                String del = "DELETE FROM community_members WHERE community_id = ? AND member_handle = ?";
                try (PreparedStatement ps = conn.prepareStatement(del)) {
                    ps.setString(1, community.getId());
                    ps.setString(2, handle);
                    ps.executeUpdate();
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(updCount)) {
                ps.setInt(1, community.getMemberCount());
                ps.setString(2, community.getId());
                ps.executeUpdate();
            }
        }
    }

    public void insertCommunityMessage(String communityId, CommunityMessage msg) throws SQLException {
        String sql = "INSERT INTO community_messages "
                + "(id, community_id, sender_name, sender_handle, avatar_initials, timestamp_label, message_text) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, msg.getId());
            ps.setString(2, communityId);
            ps.setString(3, msg.getSenderName());
            ps.setString(4, msg.getSenderHandle());
            ps.setString(5, msg.getAvatarInitials());
            ps.setString(6, msg.getTimestamp());
            ps.setString(7, msg.getText());
            ps.executeUpdate();
        }
    }

    // -------------------------------------------------------------------------
    // Personal Quest Chat Messages (Lead <-> Peer)
    // -------------------------------------------------------------------------

    public List<QuestMessage> loadQuestMessages(String questId, String userA, String userB) throws SQLException {
        List<QuestMessage> list = new ArrayList<>();
        String sql = "SELECT id, quest_id, sender_handle, receiver_handle, message_text, "
                + "DATE_FORMAT(created_at, '%h:%i %p') AS created_label "
                + "FROM quest_messages "
                + "WHERE quest_id = ? AND ((LOWER(sender_handle) = ? AND LOWER(receiver_handle) = ?) "
                + "   OR (LOWER(sender_handle) = ? AND LOWER(receiver_handle) = ?)) "
                + "ORDER BY created_at ASC, id ASC";
        String a = userA == null ? "" : userA.trim().toLowerCase();
        String b = userB == null ? "" : userB.trim().toLowerCase();
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, questId);
            ps.setString(2, a);
            ps.setString(3, b);
            ps.setString(4, b);
            ps.setString(5, a);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new QuestMessage(
                            rs.getInt("id"),
                            rs.getString("quest_id"),
                            rs.getString("sender_handle"),
                            rs.getString("receiver_handle"),
                            rs.getString("message_text"),
                            rs.getString("created_label")
                    ));
                }
            }
        }
        return list;
    }

    public void insertQuestMessage(String questId, String senderHandle, String receiverHandle, String messageText) throws SQLException {
        String sql = "INSERT INTO quest_messages (quest_id, sender_handle, receiver_handle, message_text, is_read) "
                + "VALUES (?, ?, ?, ?, 0)";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, questId);
            ps.setString(2, senderHandle);
            ps.setString(3, receiverHandle);
            ps.setString(4, messageText);
            ps.executeUpdate();
        }
    }

    public int markQuestMessagesRead(String questId, String receiverHandle, String senderHandle) throws SQLException {
        String sql = "UPDATE quest_messages SET is_read = 1 "
                + "WHERE quest_id = ? AND LOWER(receiver_handle) = ? AND LOWER(sender_handle) = ? AND is_read = 0";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, questId);
            ps.setString(2, receiverHandle == null ? "" : receiverHandle.trim().toLowerCase());
            ps.setString(3, senderHandle == null ? "" : senderHandle.trim().toLowerCase());
            return ps.executeUpdate();
        }
    }

    public List<QuestMessage.NotificationItem> loadUnreadNotifications(String receiverHandle) throws SQLException {
        List<QuestMessage.NotificationItem> list = new ArrayList<>();
        String sql = "SELECT m.quest_id, q.title, q.posted_by_handle, m.sender_handle, m.message_text, "
                + "DATE_FORMAT(m.created_at, '%h:%i %p') AS created_label "
                + "FROM quest_messages m "
                + "JOIN quests q ON q.id = m.quest_id "
                + "WHERE LOWER(m.receiver_handle) = ? AND m.is_read = 0 "
                + "ORDER BY m.created_at DESC, m.id DESC "
                + "LIMIT 30";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, receiverHandle == null ? "" : receiverHandle.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new QuestMessage.NotificationItem(
                            rs.getString("quest_id"),
                            rs.getString("title"),
                            rs.getString("posted_by_handle"),
                            rs.getString("sender_handle"),
                            rs.getString("message_text"),
                            rs.getString("created_label")
                    ));
                }
            }
        }
        return list;
    }
}
