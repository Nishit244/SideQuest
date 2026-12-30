-- SideQuest MySQL 8.0.46 Seed Data
-- Run manually AFTER sql/schema.sql:
--   mysql -u root -P 3307 -p sidequest < sql/seed.sql
--
-- Seeds ONLY @aditya.cs (PEER) and @riya.design (LEAD),
-- plus sample flash drops, quests, communities, squad requests,
-- and ONE Accepted/IN_PROGRESS application with Hand-Off PIN 4829.

USE sidequest;

-- ============================================================
-- 1. Profiles (ONLY @aditya.cs and @riya.design)
-- ============================================================
INSERT IGNORE INTO profiles
    (handle, display_name, department, campus, bio, avatar_initials, avatar_gradient, live_status, role, total_earned, completed_quests_count)
VALUES
    ('@aditya.cs', 'Aditya Jena', 'SY B.Sc. Computer Science', 'Matunga Campus, Mumbai',
     'building cool stuff & down for weekend shifts', 'AJ',
     'linear-gradient(135deg, #6366f1 0%, #a855f7 55%, #ec4899 100%)',
     '🟢 Free after 2 PM', 'PEER', 2450, 9),
    ('@riya.design', 'Riya Kulkarni', 'TY B.Des / Multimedia', 'Matunga Campus, Mumbai',
     'figma addict • posters, reels & iced coffee runs', 'RK',
     'linear-gradient(135deg, #ec4899 0%, #f43f5e 55%, #f59e0b 100%)',
     '⚡ Weekend Shifts', 'LEAD', 3800, 14);

-- Verified skills
INSERT IGNORE INTO profile_skills (handle, skill) VALUES
    ('@aditya.cs', 'PPT Design'),
    ('@aditya.cs', 'Java Debug'),
    ('@aditya.cs', 'Event Crew'),
    ('@riya.design', 'PPT Design'),
    ('@riya.design', 'Reel Editing'),
    ('@riya.design', 'Poster UI');

-- Campus stamps & milestone progress
INSERT IGNORE INTO profile_stamps (handle, stamp_key, stamp_count, category_progress) VALUES
    ('@aditya.cs', 'HACKATHON_SLAYER', 4, 12),
    ('@aditya.cs', 'PIXEL_ARCHITECT',  3, 9),
    ('@aditya.cs', 'CREW_COMMANDER',   5, 15),
    ('@aditya.cs', 'SCRIBE_SUPREME',   6, 18),
    ('@riya.design', 'PIXEL_ARCHITECT',  7, 21),
    ('@riya.design', 'HACKATHON_SLAYER', 2, 6),
    ('@riya.design', 'SCRIBE_SUPREME',   3, 9);

-- Peer vouch highlight badges
DELETE FROM vouch_badges WHERE handle IN ('@aditya.cs', '@riya.design');
INSERT INTO vouch_badges (handle, title, vouch_count, emoji, ring_gradient) VALUES
    ('@aditya.cs', 'PPT Pro',       5, '📊', 'linear-gradient(135deg, #a855f7, #ec4899)'),
    ('@aditya.cs', 'Reliable Crew', 4, '⚡', 'linear-gradient(135deg, #22d3ee, #6366f1)'),
    ('@aditya.cs', 'Bug Slayer',    3, '🛠️', 'linear-gradient(135deg, #10b981, #3b82f6)'),
    ('@riya.design', 'Design Ace',    7, '✨', 'linear-gradient(135deg, #f43f5e, #f59e0b)'),
    ('@riya.design', 'Fast Delivery', 5, '🚀', 'linear-gradient(135deg, #a855f7, #ec4899)');

-- Completed hustle story cards
INSERT IGNORE INTO story_cards
    (id, handle, title, category_tag, payout, peer_vouch, vouched_by_handle, completed_date, card_theme_gradient, emoji_icon, proof_snippet)
VALUES
    ('sc-a1', '@aditya.cs', '15-Slide AI Seminar Deck', 'PPT Design', 450,
     'Saved our presentation literally 3 hours before viva. Super clean slides!', '@riya.design', '2d ago',
     'linear-gradient(160deg, #1e1b4b 0%, #4c1d95 55%, #7e22ce 100%)', '📊',
     'Dark minimalist pitch deck • 15 slides • Custom diagrams & speaker notes'),
    ('sc-a2', '@aditya.cs', 'TechFest Stage & Registration', 'Weekend Crew', 600,
     'Showed up early, handled 120+ QR check-ins with zero chaos.', '@riya.design', '5d ago',
     'linear-gradient(160deg, #0f172a 0%, #0e7490 60%, #155e75 100%)', '🎪',
     'Saturday shift • 6 hrs • Auditorium front desk & wristband check-in'),
    ('sc-a3', '@aditya.cs', 'JDBC + Servlet Login Fix', 'Java Debug', 350,
     'Found the classpath bug in 10 mins and explained how Tomcat loads it.', '@aditya.cs', '1w ago',
     'linear-gradient(160deg, #064e3b 0%, #047857 55%, #0f766e 100%)', '☕',
     'Resolved MySQL Driver error + prepared statement leak in mini-project'),
    ('sc-a4', '@aditya.cs', 'Cloud Computing Notes Pack', 'Notes', 250,
     'Crisp handwritten flowcharts, easy to revise right before internals.', '@aditya.cs', '1w ago',
     'linear-gradient(160deg, #312e81 0%, #1d4ed8 60%, #0284c7 100%)', '📓',
     '14 pages • Clean PDF scan • Highlighted architecture diagrams'),
    ('sc-a5', '@aditya.cs', 'IndiFest Aftermovie Reel Cut', 'PPT Design', 500,
     'Beat-synced transitions on point. Whole committee loved it.', '@riya.design', '2w ago',
     'linear-gradient(160deg, #4a044e 0%, #9d174d 60%, #e11d48 100%)', '🎬',
     '45s vertical reel • Kinetic captions • Exported in 1080x1920 60fps'),
    ('sc-a6', '@aditya.cs', 'Campus Book Fair Counter', 'Weekend Crew', 300,
     'Chill vibe, super polite with juniors and faculty all afternoon.', '@riya.design', '3w ago',
     'linear-gradient(160deg, #1e293b 0%, #334155 55%, #475569 100%)', '📚',
     'Matunga Quad • 3.5 hrs • Cashier & inventory tallying'),
    ('sc-r1', '@riya.design', 'Malhar Promo Poster Series', 'Poster UI', 700,
     'Turned around 4 cohesive Instagram posters in one evening.', '@riya.design', '1d ago',
     'linear-gradient(160deg, #831843 0%, #be123c 60%, #ea580c 100%)', '🎨',
     '4-slide carousel + story teaser pack • Typography focused'),
    ('sc-r2', '@riya.design', 'Startup Club Pitch Deck', 'PPT Design', 550,
     'VC-ready clean layouts, zero clutter.', '@aditya.cs', '4d ago',
     'linear-gradient(160deg, #3b0764 0%, #6d28d9 60%, #2563eb 100%)', '📊',
     '18 slides • Custom icon grid & pricing comparison table'),
    ('sc-r3', '@riya.design', 'Cafeteria Menu Redesign', 'Poster UI', 450,
     'Everyone actually reads the menu board now!', '@aditya.cs', '1w ago',
     'linear-gradient(160deg, #78350f 0%, #b45309 60%, #d97706 100%)', '☕',
     'A2 print-ready menu + QR table tent cards');

-- ============================================================
-- 2. Flash Story Drops
-- ============================================================
INSERT IGNORE INTO flash_story_drops
    (id, short_label, headline, detail, payout, time_left, location, posted_by_handle, emoji, ring_gradient, card_gradient, claimed, claimed_by_handle)
VALUES
    ('fd-1', 'PPT Fix', 'Need Laptop in Canteen Block for PPT Fix',
     'Seminar deck alignment broke on Google Slides right before our 4 PM slot. Need someone with PowerPoint on Windows to fix fonts + transitions fast.',
     250, '2h left', 'Canteen Block, 1st Floor', '@riya.design', '⚡',
     'linear-gradient(45deg, #f59e0b, #ec4899, #8b5cf6)',
     'linear-gradient(165deg, #1f1235 0%, #5b21b6 50%, #be185d 100%)', 0, NULL),
    ('fd-2', 'Reel Shoot', 'Fest Promo Reel Shoot',
     'Need a student with a steady phone camera (1080p/4K) to capture 6 quick b-roll clips around the main quad for tonight''s TechFest announcement.',
     500, '4h left', 'Main Quad & Stage', '@riya.design', '📸',
     'linear-gradient(45deg, #06b6d4, #6366f1, #ec4899)',
     'linear-gradient(165deg, #0c1f38 0%, #0e7490 50%, #4338ca 100%)', 0, NULL),
    ('fd-3', 'Java Viva', 'Quick JDBC Code Walkthrough',
     'Need 25 mins of calm 1-on-1 debugging in the IT lab before internal viva. Mostly PreparedStatement + Tomcat deployment help.',
     300, '3h left', 'IT Lab 3, 2nd Floor', '@aditya.cs', '☕',
     'linear-gradient(45deg, #10b981, #06b6d4, #3b82f6)',
     'linear-gradient(165deg, #042f2e 0%, #047857 50%, #1d4ed8 100%)', 0, NULL),
    ('fd-4', 'Notes Scan', 'Clean Scan of 18-Page Journal',
     'Looking for someone free between lectures to neatly scan & merge practical journal pages into one crisp PDF under 10 MB.',
     180, '5h left', 'Library Reading Hall', '@riya.design', '📑',
     'linear-gradient(45deg, #a855f7, #ec4899, #f43f5e)',
     'linear-gradient(165deg, #1e1b4b 0%, #6b21a8 55%, #9f1239 100%)', 0, NULL);

-- ============================================================
-- 3. Sample Quests (3 Digital Gigs + 3 Campus Shifts)
-- ============================================================
INSERT IGNORE INTO quests
    (id, title, description, type, category_label, payout, payout_unit, time_window, location, posted_by_handle, posted_ago, skill_gated, required_skill, total_spots, spots_left, squad_claim_allowed, cover_image_url)
VALUES
    ('q-1', 'Clean 12-Slide Seminar PPT on Cloud Computing',
     'Need a sleek, dark minimalist deck covering IaaS/PaaS/SaaS, auto-scaling, and 2 comparison diagrams. Content bullets already ready in a Doc.',
     'DIGITAL', 'Digital Gig', 350, '', 'Due Tonight, 11 PM', 'Remote / WhatsApp Drop',
     '@riya.design', '12m ago', 1, 'PPT Design', 1, 1, 0,
     'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=900&q=80'),
    ('q-2', 'Handwritten Practical Journal Diagrams & Notes',
     'Copy 8 neat architecture diagrams and short observations into a standard A4 journal. Stationery provided, hand-off near library.',
     'DIGITAL', 'Digital Gig', 200, '', 'Due Tomorrow Afternoon', 'Campus Hand-off',
     '@aditya.cs', '28m ago', 1, 'Notes & Writing', 1, 1, 0,
     'https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=900&q=80'),
    ('q-3', 'Fix Java JDBC Connection Bug in Mini-Project',
     'Tomcat throws ClassNotFoundException / null connection when submitting our servlet form. Need a quick 30-min fix + test.',
     'DIGITAL', 'Digital Gig', 300, '', 'Free window: Today 3–6 PM', 'Remote / AnyDesk or IT Lab',
     '@riya.design', '41m ago', 1, 'Java Debug', 1, 1, 0,
     'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&w=900&q=80'),
    ('q-4', 'Saturday College TechFest Registration Desk Crew',
     'Check in participants via QR passes, hand out event lanyards & food coupons. Fun team vibe + free lunch included!',
     'SHIFT', 'Campus Shift', 600, '/shift', 'Saturday • 9 AM – 3 PM', 'Main Auditorium Lobby',
     '@riya.design', '1h ago', 0, NULL, 4, 2, 1,
     'https://images.unsplash.com/photo-1540575467063-178a50c2df87?auto=format&fit=crop&w=900&q=80'),
    ('q-5', 'Weekend Café Counter & Event Helper (Matunga)',
     'Help prep cold brew orders, clear tables during an open-mic evening, and guide guests. Chill indie café 5 mins from station.',
     'SHIFT', 'Campus Shift', 750, '', '5 hrs Sunday • 4 PM – 9 PM', 'Matunga East (Near Station)',
     '@riya.design', '2h ago', 0, NULL, 2, 2, 0,
     'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=900&q=80'),
    ('q-6', 'Library Book Sorting & Inventory Helper',
     'Assist the librarian in shelving returned CS/IT reference books and updating barcode counts on the register sheet.',
     'SHIFT', 'Campus Shift', 250, '', 'Free window: Afternoon', 'Central Library, 2nd Floor',
     '@aditya.cs', '3h ago', 0, NULL, 3, 3, 0,
     'https://images.unsplash.com/photo-1507842217343-583bb7270b66?auto=format&fit=crop&w=900&q=80');

-- ============================================================
-- 4. One Accepted / IN_PROGRESS Application with Hand-Off PIN 4829
-- ============================================================
INSERT IGNORE INTO quest_applications
    (quest_id, applicant_handle, application_status, completion_pin, pin_verified, payout_status, payout_ref)
VALUES
    ('q-4', '@aditya.cs', 'IN_PROGRESS', '4829', 0, '', '');

-- ============================================================
-- 5. Squad Finder Requests (referencing only @aditya.cs & @riya.design)
-- ============================================================
INSERT IGNORE INTO squad_requests
    (id, title, competition_name, lead_handle, current_members, max_members, deadline_label, location, description)
VALUES
    ('sq-1', 'Campus AI Transit Tracker', 'Inter-College 24h Hackathon', '@aditya.cs', 2, 4,
     'Nov 8-9', 'CS Lab Block',
     'Building a live shuttle ETA dashboard with Servlet backend and clean mobile web UI.'),
    ('sq-2', 'Campus Redesign Sprint', 'UI/UX Design Jam', '@riya.design', 1, 3,
     'Nov 12', 'Design Studio B',
     'Reimagining the college canteen pre-order flow in a 6-hour sprint with live user testing.'),
    ('sq-3', 'After-Hours Short Film Team', 'Campus Film Fest Crew', '@riya.design', 3, 5,
     'Nov 18-20', 'Open Amphitheatre',
     'Shooting a 4-minute campus anthology reel. Need a steady gimbal shooter and boom mic lead.'),
    ('sq-4', 'Lecture Summarizer Assistant', 'AI Mini-Project Build', '@aditya.cs', 2, 4,
     'Nov 24', 'IT Lab 3',
     'Turning recorded seminar slides into concise revision cards and quiz prompts before finals.');

DELETE FROM squad_needed_skills WHERE squad_id IN ('sq-1', 'sq-2', 'sq-3', 'sq-4');
INSERT INTO squad_needed_skills (squad_id, skill) VALUES
    ('sq-1', 'Java'), ('sq-1', 'UI/UX'), ('sq-1', 'Frontend'),
    ('sq-2', 'Figma'), ('sq-2', 'Prototyping'), ('sq-2', 'Copywriting'),
    ('sq-3', 'Cinematography'), ('sq-3', 'Color Grading'), ('sq-3', 'Sound Ops'),
    ('sq-4', 'Python'), ('sq-4', 'Java API'), ('sq-4', 'Data Viz');

INSERT IGNORE INTO squad_members (squad_id, member_handle) VALUES
    ('sq-1', '@aditya.cs'),
    ('sq-2', '@riya.design'),
    ('sq-3', '@riya.design'),
    ('sq-4', '@aditya.cs');

INSERT IGNORE INTO squad_join_requests
    (id, squad_id, applicant_handle, applicant_name, avatar_initials, xp, note, status)
VALUES
    ('sjr-1', 'sq-1', '@riya.design', 'Riya Kulkarni', 'RK', 3800,
     'Can own the complete interface flow and pitch deck visuals.', 'PENDING');

DELETE FROM squad_join_request_skills WHERE request_id = 'sjr-1';
INSERT INTO squad_join_request_skills (request_id, skill) VALUES
    ('sjr-1', 'UI/UX'), ('sjr-1', 'Figma'), ('sjr-1', 'Poster UI');

-- ============================================================
-- 6. Interest Communities & Sample Messages
-- ============================================================
INSERT IGNORE INTO communities (id, name, focus, icon_name, member_count) VALUES
    ('comm-tech',    'Tech & Dev',             'Java backends, frontend builds, debugging sprints, and lab projects.', 'code-2',   148),
    ('comm-design',  'Design & UI/UX',         'Figma critiques, event posters, pitch decks, and interface polish.',  'palette',  119),
    ('comm-photo',   'Photography',            'Campus golden-hour walks, fest coverage, portraits, and lens swaps.', 'camera',    87),
    ('comm-artists', 'Artists & Illustrators', 'Digital painting, sticker packs, sketchbooks, and zine collaborations.', 'brush',  74),
    ('comm-writers', 'Writers & Content',      'Newsletters, event scripts, pitch copy, and study blog breakdowns.',  'pen-line',  96);

INSERT IGNORE INTO community_members (community_id, member_handle) VALUES
    ('comm-tech',   '@aditya.cs'),
    ('comm-design', '@aditya.cs');

INSERT IGNORE INTO community_messages
    (id, community_id, sender_name, sender_handle, avatar_initials, timestamp_label, message_text)
VALUES
    ('cm-1',  'comm-tech',    'Aditya Jena',   '@aditya.cs',   'AJ', '10:12 AM', 'Anyone else testing Tomcat 9 servlet reloads with the new Squad Finder endpoints?'),
    ('cm-2',  'comm-tech',    'Aditya Jena',   '@aditya.cs',   'AJ', '10:15 AM', 'Yep! Run build.ps1 -Deploy and refresh /home. Worked cleanly on the first try.'),
    ('cm-3',  'comm-tech',    'Riya Kulkarni', '@riya.design', 'RK', '10:21 AM', 'Reminder: CS Lab Block is open till 8 PM tonight if teams want to prep for the 24h hackathon.'),
    ('cm-4',  'comm-tech',    'Riya Kulkarni', '@riya.design', 'RK', '10:28 AM', 'Drop your GitHub repo links here if you need a quick UI review before demo day.'),
    ('cm-5',  'comm-tech',    'Aditya Jena',   '@aditya.cs',   'AJ', '10:34 AM', 'I will share our AI Transit Tracker API schema in this thread after the 2 PM lecture.'),
    ('cm-6',  'comm-design',  'Riya Kulkarni', '@riya.design', 'RK', '9:40 AM',  'Morning everyone! Switching our pitch deck to high-contrast off-white with Royal Blue accents.'),
    ('cm-7',  'comm-design',  'Aditya Jena',   '@aditya.cs',   'AJ', '9:46 AM',  'Much cleaner than dark neon slides. Projectors in Seminar Hall actually keep that legible.'),
    ('cm-8',  'comm-design',  'Aditya Jena',   '@aditya.cs',   'AJ', '9:55 AM',  'Just tested a 4px spacing grid on mobile cards. Huge difference on smaller phone screens.'),
    ('cm-9',  'comm-design',  'Riya Kulkarni', '@riya.design', 'RK', '10:02 AM', 'Need 2 volunteers to sanity-check the Aarohan Fest stage banners before print at 5 PM.'),
    ('cm-10', 'comm-photo',   'Riya Kulkarni', '@riya.design', 'RK', 'Yesterday', 'Who has a spare 50mm lens for the Friday evening amphitheatre soundcheck shoot?'),
    ('cm-11', 'comm-photo',   'Riya Kulkarni', '@riya.design', 'RK', 'Yesterday', 'I can lend my nifty fifty! Meet near the Main Quad steps around 4:30 PM.'),
    ('cm-12', 'comm-photo',   'Aditya Jena',   '@aditya.cs',   'AJ', '9:18 AM',  'Golden hour light by the library courtyard has been unreal this week.'),
    ('cm-13', 'comm-photo',   'Aditya Jena',   '@aditya.cs',   'AJ', '9:30 AM',  'Shared a quick Lightroom preset pack for stage lighting in the club Drive folder.'),
    ('cm-14', 'comm-artists', 'Riya Kulkarni', '@riya.design', 'RK', 'Yesterday', 'Planning a campus mascot sticker sheet for Aarohan welcome kits. Drop doodle ideas!'),
    ('cm-15', 'comm-artists', 'Aditya Jena',   '@aditya.cs',   'AJ', 'Yesterday', 'A sleepy laptop owl with a coffee cup would be an instant hit with CS folks.'),
    ('cm-16', 'comm-artists', 'Riya Kulkarni', '@riya.design', 'RK', '11:05 AM', 'We can reserve two display tables in the Quad for student prints on Saturday.'),
    ('cm-17', 'comm-artists', 'Aditya Jena',   '@aditya.cs',   'AJ', '11:12 AM', 'Count me in for grabbing a sticker pack as soon as prints are ready.'),
    ('cm-18', 'comm-writers', 'Aditya Jena',   '@aditya.cs',   'AJ', '8:50 AM',  'Opening submissions for the November campus digest. 400-600 words, any student project story.'),
    ('cm-19', 'comm-writers', 'Riya Kulkarni', '@riya.design', 'RK', '9:05 AM',  'Can someone help tighten the 60-second host intro script for E-Cell Startup Pitch Day?'),
    ('cm-20', 'comm-writers', 'Riya Kulkarni', '@riya.design', 'RK', '9:14 AM',  'Send over the rough draft and I will help match the cue lines to the slide deck.'),
    ('cm-21', 'comm-writers', 'Aditya Jena',   '@aditya.cs',   'AJ', '9:22 AM',  'Happy to proofread the hackathon recap post once judging wraps up.');
