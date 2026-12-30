-- SideQuest MySQL 8.0.46 Schema (port 3307)
-- Run manually in MySQL Workbench or mysql CLI:
--   mysql -u root -P 3307 -p < sql/schema.sql

CREATE DATABASE IF NOT EXISTS sidequest
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE sidequest;

-- 1. Student profiles
CREATE TABLE IF NOT EXISTS profiles (
    handle                  VARCHAR(64)  NOT NULL,
    display_name            VARCHAR(120) NOT NULL,
    department              VARCHAR(120) NOT NULL DEFAULT 'Student',
    campus                  VARCHAR(120) NOT NULL DEFAULT 'Mumbai Campus',
    bio                     TEXT,
    avatar_initials         VARCHAR(8)   NOT NULL DEFAULT 'SQ',
    avatar_gradient         VARCHAR(255) NOT NULL DEFAULT 'linear-gradient(135deg, #6366f1 0%, #a855f7 55%, #ec4899 100%)',
    live_status             VARCHAR(120) NOT NULL DEFAULT 'Available',
    role                    VARCHAR(16)  NOT NULL DEFAULT 'PEER',
    total_earned            INT          NOT NULL DEFAULT 0,
    completed_quests_count  INT          NOT NULL DEFAULT 0,
    created_at              TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (handle)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Auth accounts (salted PBKDF2WithHmacSHA256 hashes)
CREATE TABLE IF NOT EXISTS accounts (
    handle         VARCHAR(64)  NOT NULL,
    email          VARCHAR(191) NOT NULL,
    password_salt  VARCHAR(128) NOT NULL,
    password_hash  VARCHAR(255) NOT NULL,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (handle),
    UNIQUE KEY uq_accounts_email (email),
    CONSTRAINT fk_accounts_profile
        FOREIGN KEY (handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Verified skills per profile
CREATE TABLE IF NOT EXISTS profile_skills (
    handle VARCHAR(64) NOT NULL,
    skill  VARCHAR(80) NOT NULL,
    PRIMARY KEY (handle, skill),
    CONSTRAINT fk_profile_skills_profile
        FOREIGN KEY (handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Campus stamps & milestone progress per profile
CREATE TABLE IF NOT EXISTS profile_stamps (
    handle            VARCHAR(64) NOT NULL,
    stamp_key         VARCHAR(64) NOT NULL,
    stamp_count       INT         NOT NULL DEFAULT 0,
    category_progress INT         NOT NULL DEFAULT 0,
    PRIMARY KEY (handle, stamp_key),
    CONSTRAINT fk_profile_stamps_profile
        FOREIGN KEY (handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Peer vouch highlight badges
CREATE TABLE IF NOT EXISTS vouch_badges (
    id            INT          NOT NULL AUTO_INCREMENT,
    handle        VARCHAR(64)  NOT NULL,
    title         VARCHAR(80)  NOT NULL,
    vouch_count   INT          NOT NULL DEFAULT 0,
    emoji         VARCHAR(16)  NOT NULL DEFAULT '',
    ring_gradient VARCHAR(255) NOT NULL,
    PRIMARY KEY (id),
    KEY idx_vouch_badges_handle (handle),
    CONSTRAINT fk_vouch_badges_profile
        FOREIGN KEY (handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Completed hustle story cards
CREATE TABLE IF NOT EXISTS story_cards (
    id                  VARCHAR(64)  NOT NULL,
    handle              VARCHAR(64)  NOT NULL,
    title               VARCHAR(160) NOT NULL,
    category_tag        VARCHAR(64)  NOT NULL,
    payout              INT          NOT NULL DEFAULT 0,
    peer_vouch          TEXT,
    vouched_by_handle   VARCHAR(64),
    completed_date      VARCHAR(64)  NOT NULL DEFAULT 'Just now',
    card_theme_gradient VARCHAR(255) NOT NULL,
    emoji_icon          VARCHAR(16)  NOT NULL DEFAULT '',
    proof_snippet       TEXT,
    created_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_story_cards_handle (handle),
    CONSTRAINT fk_story_cards_profile
        FOREIGN KEY (handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Profile showcase posts
CREATE TABLE IF NOT EXISTS profile_posts (
    id               VARCHAR(64)  NOT NULL,
    author_handle    VARCHAR(64)  NOT NULL,
    media_path       VARCHAR(500) NOT NULL,
    media_type       VARCHAR(16)  NOT NULL DEFAULT 'image',
    caption          TEXT,
    tag              VARCHAR(80),
    created_at_label VARCHAR(64)  NOT NULL DEFAULT 'Just now',
    created_at       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_profile_posts_author (author_handle),
    CONSTRAINT fk_profile_posts_profile
        FOREIGN KEY (author_handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Urgent 24h flash story drops
CREATE TABLE IF NOT EXISTS flash_story_drops (
    id                VARCHAR(64)  NOT NULL,
    short_label       VARCHAR(64)  NOT NULL,
    headline          VARCHAR(180) NOT NULL,
    detail            TEXT         NOT NULL,
    payout            INT          NOT NULL DEFAULT 0,
    time_left         VARCHAR(64)  NOT NULL,
    location          VARCHAR(160) NOT NULL,
    posted_by_handle  VARCHAR(64)  NOT NULL,
    emoji             VARCHAR(16)  NOT NULL DEFAULT '',
    ring_gradient     VARCHAR(255) NOT NULL,
    card_gradient     VARCHAR(255) NOT NULL,
    claimed           TINYINT(1)   NOT NULL DEFAULT 0,
    claimed_by_handle VARCHAR(64)  DEFAULT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_flash_drops_poster
        FOREIGN KEY (posted_by_handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. Quests (Digital Gigs & Campus Shifts)
CREATE TABLE IF NOT EXISTS quests (
    id                  VARCHAR(64)  NOT NULL,
    title               VARCHAR(180) NOT NULL,
    description         TEXT         NOT NULL,
    type                VARCHAR(16)  NOT NULL, -- DIGITAL or SHIFT
    category_label      VARCHAR(64)  NOT NULL,
    payout              INT          NOT NULL DEFAULT 0,
    payout_unit         VARCHAR(32)  NOT NULL DEFAULT '',
    time_window         VARCHAR(120) NOT NULL,
    location            VARCHAR(160) NOT NULL,
    posted_by_handle    VARCHAR(64)  NOT NULL,
    posted_ago          VARCHAR(64)  NOT NULL DEFAULT 'Just now',
    skill_gated         TINYINT(1)   NOT NULL DEFAULT 0,
    required_skill      VARCHAR(80)  DEFAULT NULL,
    total_spots         INT          NOT NULL DEFAULT 1,
    spots_left          INT          NOT NULL DEFAULT 1,
    squad_claim_allowed TINYINT(1)   NOT NULL DEFAULT 0,
    cover_image_url     VARCHAR(500) DEFAULT NULL,
    created_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_quests_type (type),
    KEY idx_quests_poster (posted_by_handle),
    CONSTRAINT fk_quests_poster
        FOREIGN KEY (posted_by_handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. Quest applications / claims / Hand-Off PIN / payout state
CREATE TABLE IF NOT EXISTS quest_applications (
    quest_id           VARCHAR(64)  NOT NULL,
    applicant_handle   VARCHAR(64)  NOT NULL,
    application_status VARCHAR(32)  NOT NULL DEFAULT 'IN_PROGRESS',
    completion_pin     CHAR(4)      NOT NULL DEFAULT '',
    pin_verified       TINYINT(1)   NOT NULL DEFAULT 0,
    payout_status      VARCHAR(32)  NOT NULL DEFAULT '',
    payout_ref         VARCHAR(160) NOT NULL DEFAULT '',
    applied_at         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (quest_id, applicant_handle),
    CONSTRAINT fk_quest_apps_quest
        FOREIGN KEY (quest_id) REFERENCES quests (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_quest_apps_applicant
        FOREIGN KEY (applicant_handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. Squad tags attached to a quest claim
CREATE TABLE IF NOT EXISTS quest_squad_tags (
    id         INT         NOT NULL AUTO_INCREMENT,
    quest_id   VARCHAR(64) NOT NULL,
    member_tag VARCHAR(80) NOT NULL,
    PRIMARY KEY (id),
    KEY idx_quest_squad_tags_quest (quest_id),
    CONSTRAINT fk_quest_squad_tags_quest
        FOREIGN KEY (quest_id) REFERENCES quests (id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. Proof-drop requests for skill-gated quests
CREATE TABLE IF NOT EXISTS proof_drop_requests (
    id                    VARCHAR(64)  NOT NULL,
    quest_id              VARCHAR(64)  NOT NULL,
    quest_title           VARCHAR(180) NOT NULL,
    student_handle        VARCHAR(64)  NOT NULL,
    selected_sample_title VARCHAR(180) NOT NULL,
    proof_link            VARCHAR(500),
    note                  TEXT,
    status                VARCHAR(32)  NOT NULL DEFAULT 'PENDING_APPROVAL',
    created_at            TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_proof_drops_quest_student (quest_id, student_handle),
    CONSTRAINT fk_proof_drops_quest
        FOREIGN KEY (quest_id) REFERENCES quests (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_proof_drops_student
        FOREIGN KEY (student_handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 13. Squad Finder posts
CREATE TABLE IF NOT EXISTS squad_requests (
    id               VARCHAR(64)  NOT NULL,
    title            VARCHAR(180) NOT NULL,
    competition_name VARCHAR(180) NOT NULL,
    lead_handle      VARCHAR(64)  NOT NULL,
    current_members  INT          NOT NULL DEFAULT 1,
    max_members      INT          NOT NULL DEFAULT 4,
    deadline_label   VARCHAR(64)  NOT NULL,
    location         VARCHAR(160) NOT NULL,
    description      TEXT         NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_squad_requests_lead
        FOREIGN KEY (lead_handle) REFERENCES profiles (handle)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS squad_needed_skills (
    id       INT         NOT NULL AUTO_INCREMENT,
    squad_id VARCHAR(64) NOT NULL,
    skill    VARCHAR(80) NOT NULL,
    PRIMARY KEY (id),
    KEY idx_squad_needed_skills_squad (squad_id),
    CONSTRAINT fk_squad_needed_skills_squad
        FOREIGN KEY (squad_id) REFERENCES squad_requests (id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS squad_members (
    squad_id      VARCHAR(64) NOT NULL,
    member_handle VARCHAR(64) NOT NULL,
    PRIMARY KEY (squad_id, member_handle),
    CONSTRAINT fk_squad_members_squad
        FOREIGN KEY (squad_id) REFERENCES squad_requests (id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS squad_join_requests (
    id               VARCHAR(64)  NOT NULL,
    squad_id         VARCHAR(64)  NOT NULL,
    applicant_handle VARCHAR(64)  NOT NULL,
    applicant_name   VARCHAR(120) NOT NULL,
    avatar_initials  VARCHAR(8)   NOT NULL,
    xp               INT          NOT NULL DEFAULT 0,
    note             TEXT,
    status           VARCHAR(32)  NOT NULL DEFAULT 'PENDING',
    PRIMARY KEY (id),
    KEY idx_squad_join_requests_squad (squad_id),
    CONSTRAINT fk_squad_join_requests_squad
        FOREIGN KEY (squad_id) REFERENCES squad_requests (id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS squad_join_request_skills (
    id         INT         NOT NULL AUTO_INCREMENT,
    request_id VARCHAR(64) NOT NULL,
    skill      VARCHAR(80) NOT NULL,
    PRIMARY KEY (id),
    KEY idx_squad_join_req_skills_req (request_id),
    CONSTRAINT fk_squad_join_req_skills_req
        FOREIGN KEY (request_id) REFERENCES squad_join_requests (id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 14. Interest communities & chat messages
CREATE TABLE IF NOT EXISTS communities (
    id           VARCHAR(64)  NOT NULL,
    name         VARCHAR(120) NOT NULL,
    focus        TEXT         NOT NULL,
    icon_name    VARCHAR(64)  NOT NULL,
    member_count INT          NOT NULL DEFAULT 0,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS community_members (
    community_id  VARCHAR(64) NOT NULL,
    member_handle VARCHAR(64) NOT NULL,
    PRIMARY KEY (community_id, member_handle),
    CONSTRAINT fk_comm_members_comm
        FOREIGN KEY (community_id) REFERENCES communities (id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS community_messages (
    id              VARCHAR(64)  NOT NULL,
    community_id    VARCHAR(64)  NOT NULL,
    sender_name     VARCHAR(120) NOT NULL,
    sender_handle   VARCHAR(64)  NOT NULL,
    avatar_initials VARCHAR(8)   NOT NULL,
    timestamp_label VARCHAR(64)  NOT NULL DEFAULT 'Just now',
    message_text    TEXT         NOT NULL,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_comm_messages_comm (community_id),
    CONSTRAINT fk_comm_messages_comm
        FOREIGN KEY (community_id) REFERENCES communities (id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 15. Personal Lead <-> Peer quest chat messages
CREATE TABLE IF NOT EXISTS quest_messages (
    id              INT          NOT NULL AUTO_INCREMENT,
    quest_id        VARCHAR(64)  NOT NULL,
    sender_handle   VARCHAR(64)  NOT NULL,
    receiver_handle VARCHAR(64)  NOT NULL,
    message_text    TEXT         NOT NULL,
    is_read         TINYINT(1)   NOT NULL DEFAULT 0,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_quest_messages_quest (quest_id),
    KEY idx_quest_messages_pair (quest_id, sender_handle, receiver_handle),
    KEY idx_quest_messages_unread (receiver_handle, is_read),
    CONSTRAINT fk_quest_messages_quest
        FOREIGN KEY (quest_id) REFERENCES quests (id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
