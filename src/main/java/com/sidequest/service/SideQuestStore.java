package com.sidequest.service;

import com.sidequest.dao.SideQuestDao;
import com.sidequest.model.ClaimResult;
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

import java.sql.SQLException;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * In-memory data store backed by Java Collections (ArrayList, HashMap, HashSet).
 * Pre-loaded at startup via SideQuestContextListener.
 */
public class SideQuestStore {
    public static final String CONTEXT_ATTR = "sideQuestStore";
    public static final String DEMO_USER_HANDLE = "@aditya.cs";

    private final Map<String, StudentProfile> profiles = new HashMap<>();
    private final List<Quest> quests = new ArrayList<>();
    private final List<FlashStoryDrop> flashDrops = new ArrayList<>();
    private final List<ProofDropRequest> proofRequests = new ArrayList<>();
    private final Map<String, ProofDropRequest> proofByQuestAndUser = new HashMap<>();
    private final List<SquadRequest> squadRequests = new ArrayList<>();
    private final List<InterestCommunity> communities = new ArrayList<>();
    private final List<QuestMessage> questMessagesFallback = new ArrayList<>();
    private final AtomicInteger questMsgCounter = new AtomicInteger(1);

    private final ClaimStrategy instantClaimStrategy = new InstantClaimStrategy();
    private final ClaimStrategy skillVerifiedClaimStrategy = new SkillVerifiedClaimStrategy();
    private final AtomicInteger questCounter = new AtomicInteger(100);
    private final AtomicInteger proofCounter = new AtomicInteger(1);
    private final AtomicInteger squadReqCounter = new AtomicInteger(10);
    private final AtomicInteger commMsgCounter = new AtomicInteger(100);

    private final SideQuestDao dao = new SideQuestDao();
    private volatile boolean dbEnabled = false;

    public SideQuestStore() {
        seedProfiles();
        seedFlashDrops();
        seedQuests();
        seedSquadRequests();
        seedCommunities();
    }

    public boolean isDbEnabled() {
        return dbEnabled;
    }

    /**
     * Loads live state from MySQL via JDBC PreparedStatements when reachable.
     * If MySQL is unreachable or empty, leaves the in-memory seed intact.
     */
    public synchronized boolean loadFromDatabase() {
        try {
            Map<String, StudentProfile> dbProfiles = dao.loadAllProfiles();
            if (!dbProfiles.isEmpty()) {
                profiles.clear();
                profiles.putAll(dbProfiles);
            }
            List<FlashStoryDrop> dbDrops = dao.loadAllFlashDrops();
            if (!dbDrops.isEmpty()) {
                flashDrops.clear();
                flashDrops.addAll(dbDrops);
            }
            List<Quest> dbQuests = dao.loadAllQuests();
            if (!dbQuests.isEmpty()) {
                quests.clear();
                quests.addAll(dbQuests);
                advanceCounterFromQuests(dbQuests);
            }
            List<ProofDropRequest> dbProofs = dao.loadAllProofDrops();
            proofRequests.clear();
            proofByQuestAndUser.clear();
            for (ProofDropRequest req : dbProofs) {
                proofRequests.add(req);
                proofByQuestAndUser.put(req.getQuestId() + "|" + req.getStudentHandle(), req);
            }
            List<SquadRequest> dbSquads = dao.loadAllSquadRequests();
            if (!dbSquads.isEmpty()) {
                squadRequests.clear();
                squadRequests.addAll(dbSquads);
            }
            List<InterestCommunity> dbCommunities = dao.loadAllCommunities();
            if (!dbCommunities.isEmpty()) {
                communities.clear();
                communities.addAll(dbCommunities);
            }
            dbEnabled = true;
            return true;
        } catch (SQLException ex) {
            dbEnabled = false;
            System.err.println("[SideQuest] WARNING: Could not load data from MySQL (" + ex.getMessage()
                    + "). Using in-memory seed data.");
            return false;
        }
    }

    private void seedProfiles() {
        // 1. Logged-in demo user: @aditya.cs
        StudentProfile aditya = new StudentProfile(
                "@aditya.cs",
                "Aditya Jena",
                "SY B.Sc. Computer Science",
                "Matunga Campus, Mumbai",
                "building cool stuff & down for weekend shifts",
                "AJ",
                "linear-gradient(135deg, #6366f1 0%, #a855f7 55%, #ec4899 100%)",
                "\uD83D\uDFE2 Free after 2 PM",
                2450,
                9
        );
        aditya.addSkill("PPT Design");
        aditya.addSkill("Java Debug");
        aditya.addSkill("Event Crew");
        aditya.setStampCount(StudentProfile.STAMP_HACKATHON, 4);
        aditya.setStampCount(StudentProfile.STAMP_PIXEL, 3);
        aditya.setStampCount(StudentProfile.STAMP_CREW, 5);
        aditya.setStampCount(StudentProfile.STAMP_SCRIBE, 6);
        aditya.addVouchBadge(new VouchBadge("PPT Pro", 5, "\uD83D\uDCCA", "linear-gradient(135deg, #a855f7, #ec4899)"));
        aditya.addVouchBadge(new VouchBadge("Reliable Crew", 4, "\u26A1", "linear-gradient(135deg, #22d3ee, #6366f1)"));
        aditya.addVouchBadge(new VouchBadge("Bug Slayer", 3, "\uD83D\uDEE0\uFE0F", "linear-gradient(135deg, #10b981, #3b82f6)"));
        aditya.addStoryCard(new StoryCard(
                "sc-a1",
                "15-Slide AI Seminar Deck",
                "PPT Design",
                450,
                "Saved our presentation literally 3 hours before viva. Super clean slides!",
                "@riya.design",
                "2d ago",
                "linear-gradient(160deg, #1e1b4b 0%, #4c1d95 55%, #7e22ce 100%)",
                "\uD83D\uDCCA",
                "Dark minimalist pitch deck • 15 slides • Custom diagrams & speaker notes"
        ));
        aditya.addStoryCard(new StoryCard(
                "sc-a2",
                "TechFest Stage & Registration",
                "Weekend Crew",
                600,
                "Showed up early, handled 120+ QR check-ins with zero chaos.",
                "@riya.design",
                "5d ago",
                "linear-gradient(160deg, #0f172a 0%, #0e7490 60%, #155e75 100%)",
                "\uD83C\uDFAA",
                "Saturday shift • 6 hrs • Auditorium front desk & wristband check-in"
        ));
        aditya.addStoryCard(new StoryCard(
                "sc-a3",
                "JDBC + Servlet Login Fix",
                "Java Debug",
                350,
                "Found the classpath bug in 10 mins and explained how Tomcat loads it.",
                "@aditya.cs",
                "1w ago",
                "linear-gradient(160deg, #064e3b 0%, #047857 55%, #0f766e 100%)",
                "\u2615",
                "Resolved MySQL Driver error + prepared statement leak in mini-project"
        ));
        aditya.addStoryCard(new StoryCard(
                "sc-a4",
                "Cloud Computing Notes Pack",
                "Notes",
                250,
                "Crisp handwritten flowcharts, easy to revise right before internals.",
                "@aditya.cs",
                "1w ago",
                "linear-gradient(160deg, #312e81 0%, #1d4ed8 60%, #0284c7 100%)",
                "\uD83D\uDCD3",
                "14 pages • Clean PDF scan • Highlighted architecture diagrams"
        ));
        aditya.addStoryCard(new StoryCard(
                "sc-a5",
                "IndiFest Aftermovie Reel Cut",
                "PPT Design",
                500,
                "Beat-synced transitions on point. Whole committee loved it.",
                "@riya.design",
                "2w ago",
                "linear-gradient(160deg, #4a044e 0%, #9d174d 60%, #e11d48 100%)",
                "\uD83C\uDFAC",
                "45s vertical reel • Kinetic captions • Exported in 1080x1920 60fps"
        ));
        aditya.addStoryCard(new StoryCard(
                "sc-a6",
                "Campus Book Fair Counter",
                "Weekend Crew",
                300,
                "Chill vibe, super polite with juniors and faculty all afternoon.",
                "@riya.design",
                "3w ago",
                "linear-gradient(160deg, #1e293b 0%, #334155 55%, #475569 100%)",
                "\uD83D\uDCDA",
                "Matunga Quad • 3.5 hrs • Cashier & inventory tallying"
        ));

        // 2. @riya.design
        StudentProfile riya = new StudentProfile(
                "@riya.design",
                "Riya Kulkarni",
                "TY B.Des / Multimedia",
                "Matunga Campus, Mumbai",
                "figma addict • posters, reels & iced coffee runs",
                "RK",
                "linear-gradient(135deg, #ec4899 0%, #f43f5e 55%, #f59e0b 100%)",
                "\u26A1 Weekend Shifts",
                3800,
                14
        );
        riya.addSkill("PPT Design");
        riya.addSkill("Reel Editing");
        riya.addSkill("Poster UI");
        riya.setStampCount(StudentProfile.STAMP_PIXEL, 7);
        riya.setStampCount(StudentProfile.STAMP_HACKATHON, 2);
        riya.setStampCount(StudentProfile.STAMP_SCRIBE, 3);
        riya.addVouchBadge(new VouchBadge("Design Ace", 7, "\u2728", "linear-gradient(135deg, #f43f5e, #f59e0b)"));
        riya.addVouchBadge(new VouchBadge("Fast Delivery", 5, "\uD83D\uDE80", "linear-gradient(135deg, #a855f7, #ec4899)"));
        riya.addStoryCard(new StoryCard(
                "sc-r1",
                "Malhar Promo Poster Series",
                "Poster UI",
                700,
                "Turned around 4 cohesive Instagram posters in one evening.",
                "@riya.design",
                "1d ago",
                "linear-gradient(160deg, #831843 0%, #be123c 60%, #ea580c 100%)",
                "\uD83C\uDFA8",
                "4-slide carousel + story teaser pack • Typography focused"
        ));
        riya.addStoryCard(new StoryCard(
                "sc-r2",
                "Startup Club Pitch Deck",
                "PPT Design",
                550,
                "VC-ready clean layouts, zero clutter.",
                "@aditya.cs",
                "4d ago",
                "linear-gradient(160deg, #3b0764 0%, #6d28d9 60%, #2563eb 100%)",
                "\uD83D\uDCCA",
                "18 slides • Custom icon grid & pricing comparison table"
        ));
        riya.addStoryCard(new StoryCard(
                "sc-r3",
                "Cafeteria Menu Redesign",
                "Poster UI",
                450,
                "Everyone actually reads the menu board now!",
                "@aditya.cs",
                "1w ago",
                "linear-gradient(160deg, #78350f 0%, #b45309 60%, #d97706 100%)",
                "\u2615",
                "A2 print-ready menu + QR table tent cards"
        ));

        // Keep only @aditya.cs (Peer) and @riya.design (Club & Lead) as demo profiles.
        aditya.setRole(StudentProfile.ROLE_PEER);
        riya.setRole(StudentProfile.ROLE_LEAD);
        profiles.put(aditya.getHandle(), aditya);
        profiles.put(riya.getHandle(), riya);
    }

    private void seedFlashDrops() {
        flashDrops.add(new FlashStoryDrop(
                "fd-1",
                "PPT Fix",
                "Need Laptop in Canteen Block for PPT Fix",
                "Seminar deck alignment broke on Google Slides right before our 4 PM slot. Need someone with PowerPoint on Windows to fix fonts + transitions fast.",
                250,
                "2h left",
                "Canteen Block, 1st Floor",
                "@riya.design",
                "\u26A1",
                "linear-gradient(45deg, #f59e0b, #ec4899, #8b5cf6)",
                "linear-gradient(165deg, #1f1235 0%, #5b21b6 50%, #be185d 100%)"
        ));
        flashDrops.add(new FlashStoryDrop(
                "fd-2",
                "Reel Shoot",
                "Fest Promo Reel Shoot",
                "Need a student with a steady phone camera (1080p/4K) to capture 6 quick b-roll clips around the main quad for tonight's TechFest announcement.",
                500,
                "4h left",
                "Main Quad & Stage",
                "@riya.design",
                "\uD83D\uDCF8",
                "linear-gradient(45deg, #06b6d4, #6366f1, #ec4899)",
                "linear-gradient(165deg, #0c1f38 0%, #0e7490 50%, #4338ca 100%)"
        ));
        flashDrops.add(new FlashStoryDrop(
                "fd-3",
                "Java Viva",
                "Quick JDBC Code Walkthrough",
                "Need 25 mins of calm 1-on-1 debugging in the IT lab before internal viva. Mostly PreparedStatement + Tomcat deployment help.",
                300,
                "3h left",
                "IT Lab 3, 2nd Floor",
                "@aditya.cs",
                "\u2615",
                "linear-gradient(45deg, #10b981, #06b6d4, #3b82f6)",
                "linear-gradient(165deg, #042f2e 0%, #047857 50%, #1d4ed8 100%)"
        ));
        flashDrops.add(new FlashStoryDrop(
                "fd-4",
                "Notes Scan",
                "Clean Scan of 18-Page Journal",
                "Looking for someone free between lectures to neatly scan & merge practical journal pages into one crisp PDF under 10 MB.",
                180,
                "5h left",
                "Library Reading Hall",
                "@riya.design",
                "\uD83D\uDCD1",
                "linear-gradient(45deg, #a855f7, #ec4899, #f43f5e)",
                "linear-gradient(165deg, #1e1b4b 0%, #6b21a8 55%, #9f1239 100%)"
        ));
    }

    private void seedQuests() {
        // 3 Digital Gigs (Skill-Gated)
        quests.add(new Quest(
                "q-1",
                "Clean 12-Slide Seminar PPT on Cloud Computing",
                "Need a sleek, dark minimalist deck covering IaaS/PaaS/SaaS, auto-scaling, and 2 comparison diagrams. Content bullets already ready in a Doc.",
                Quest.TYPE_DIGITAL,
                "Digital Gig",
                350,
                "",
                "Due Tonight, 11 PM",
                "Remote / WhatsApp Drop",
                "@riya.design",
                "12m ago",
                true,
                "PPT Design",
                1,
                1,
                false
        ));
        quests.add(new Quest(
                "q-2",
                "Handwritten Practical Journal Diagrams & Notes",
                "Copy 8 neat architecture diagrams and short observations into a standard A4 journal. Stationery provided, hand-off near library.",
                Quest.TYPE_DIGITAL,
                "Digital Gig",
                200,
                "",
                "Due Tomorrow Afternoon",
                "Campus Hand-off",
                "@aditya.cs",
                "28m ago",
                true,
                "Notes & Writing",
                1,
                1,
                false
        ));
        quests.add(new Quest(
                "q-3",
                "Fix Java JDBC Connection Bug in Mini-Project",
                "Tomcat throws ClassNotFoundException / null connection when submitting our servlet form. Need a quick 30-min fix + test.",
                Quest.TYPE_DIGITAL,
                "Digital Gig",
                300,
                "",
                "Free window: Today 3–6 PM",
                "Remote / AnyDesk or IT Lab",
                "@riya.design",
                "41m ago",
                true,
                "Java Debug",
                1,
                1,
                false
        ));

        // 3 Campus Shifts (Open / Instant Claim)
        quests.add(new Quest(
                "q-4",
                "Saturday College TechFest Registration Desk Crew",
                "Check in participants via QR passes, hand out event lanyards & food coupons. Fun team vibe + free lunch included!",
                Quest.TYPE_SHIFT,
                "Campus Shift",
                600,
                "/shift",
                "Saturday • 9 AM – 3 PM",
                "Main Auditorium Lobby",
                "@riya.design",
                "1h ago",
                false,
                null,
                4,
                2,
                true
        ));
        quests.add(new Quest(
                "q-5",
                "Weekend Caf\u00e9 Counter & Event Helper (Matunga)",
                "Help prep cold brew orders, clear tables during an open-mic evening, and guide guests. Chill indie caf\u00e9 5 mins from station.",
                Quest.TYPE_SHIFT,
                "Campus Shift",
                750,
                "",
                "5 hrs Sunday • 4 PM – 9 PM",
                "Matunga East (Near Station)",
                "@riya.design",
                "2h ago",
                false,
                null,
                2,
                2,
                false
        ));
        quests.add(new Quest(
                "q-6",
                "Library Book Sorting & Inventory Helper",
                "Assist the librarian in shelving returned CS/IT reference books and updating barcode counts on the register sheet.",
                Quest.TYPE_SHIFT,
                "Campus Shift",
                250,
                "",
                "Free window: Afternoon",
                "Central Library, 2nd Floor",
                "@aditya.cs",
                "3h ago",
                false,
                null,
                3,
                3,
                false
        ));
    }

    public synchronized boolean hasProfile(String handle) {
        if (handle == null) return false;
        String normalized = handle.trim().toLowerCase();
        if (!normalized.startsWith("@")) normalized = "@" + normalized;
        return profiles.containsKey(normalized);
    }

    public synchronized StudentProfile findProfile(String handle) {
        if (handle == null) return null;
        String normalized = handle.trim().toLowerCase();
        if (!normalized.startsWith("@")) normalized = "@" + normalized;
        return profiles.get(normalized);
    }

    public synchronized void addRegisteredProfile(StudentProfile profile) {
        if (profile == null || hasProfile(profile.getHandle())) {
            throw new IllegalArgumentException("Profile already exists");
        }
        profiles.put(profile.getHandle().toLowerCase(), profile);
        if (dbEnabled) {
            try {
                dao.insertProfile(profile);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to insert profile in MySQL: " + ex.getMessage());
            }
        }
    }

    public StudentProfile getDemoUser() {
        return profiles.get(DEMO_USER_HANDLE);
    }

    public StudentProfile getProfile(String handle) {
        if (handle == null || handle.trim().isEmpty()) {
            return null;
        }
        String normalized = handle.trim().toLowerCase();
        while (normalized.startsWith("@")) {
            normalized = normalized.substring(1);
        }
        if (normalized.isEmpty()) {
            return null;
        }
        return profiles.get("@" + normalized);
    }

    public List<StudentProfile> getAllProfiles() {
        return new ArrayList<>(profiles.values());
    }

    public List<Quest> getQuests(String filter) {
        if (filter == null || filter.isEmpty() || "all".equalsIgnoreCase(filter)) {
            return new ArrayList<>(quests);
        }
        List<Quest> filtered = new ArrayList<>();
        for (Quest q : quests) {
            if ("digital".equalsIgnoreCase(filter) && q.isDigital()) {
                filtered.add(q);
            } else if ("shifts".equalsIgnoreCase(filter) && q.isShift()) {
                filtered.add(q);
            }
        }
        return filtered;
    }

    public Quest getQuestById(String id) {
        for (Quest q : quests) {
            if (q.getId().equals(id)) {
                return q;
            }
        }
        return null;
    }

    /**
     * Refreshes only the quests cache from MySQL so newly posted quests show up immediately
     * across accounts and restarts.
     */
    public synchronized boolean refreshQuestsFromDatabase() {
        if (!dbEnabled) {
            return false;
        }
        try {
            List<Quest> dbQuests = dao.loadAllQuests();
            quests.clear();
            quests.addAll(dbQuests);
            advanceCounterFromQuests(dbQuests);
            return true;
        } catch (SQLException ex) {
            System.err.println("[SideQuest] WARNING: Failed to refresh quests from MySQL: " + ex.getMessage());
            return false;
        }
    }

    private void advanceCounterFromQuests(List<Quest> questList) {
        int maxId = questCounter.get();
        for (Quest q : questList) {
            String id = q.getId();
            if (id != null && id.startsWith("q-")) {
                try {
                    int n = Integer.parseInt(id.substring(2));
                    if (n > maxId) {
                        maxId = n;
                    }
                } catch (NumberFormatException ignored) { }
            }
        }
        questCounter.set(maxId);
    }

    public synchronized Quest createQuest(String title, String description, String type,
                                          int payout, String timeWindow, String location,
                                          boolean skillGated, String requiredSkill,
                                          int totalSpots, boolean squadAllowed, String postedBy) {
        return createQuest(title, description, type, payout, timeWindow, location,
                skillGated, requiredSkill, totalSpots, squadAllowed, postedBy, null);
    }

    public synchronized Quest createQuest(String title, String description, String type,
                                          int payout, String timeWindow, String location,
                                          boolean skillGated, String requiredSkill,
                                          int totalSpots, boolean squadAllowed, String postedBy,
                                          String coverImageUrl) {
        String id = "q-" + questCounter.incrementAndGet();
        String categoryLabel = Quest.TYPE_DIGITAL.equals(type) ? "Digital Gig" : "Campus Shift";
        String payoutUnit = Quest.TYPE_SHIFT.equals(type) ? "/shift" : "";
        String cleanSkill = skillGated && requiredSkill != null && !requiredSkill.trim().isEmpty()
                ? requiredSkill.trim() : null;
        int safeSpots = Math.max(1, totalSpots);

        Quest q = new Quest(
                id,
                title,
                description,
                type,
                categoryLabel,
                Math.max(50, payout),
                payoutUnit,
                timeWindow,
                location,
                postedBy,
                "Just now",
                skillGated && cleanSkill != null,
                cleanSkill,
                safeSpots,
                safeSpots,
                squadAllowed && Quest.TYPE_SHIFT.equals(type)
        );
        if (coverImageUrl != null && !coverImageUrl.trim().isEmpty()) {
            q.setCoverImageUrl(coverImageUrl.trim());
        }
        if (!dbEnabled) {
            String msg = "MySQL persistence is not enabled (failed to connect or load tables at startup).";
            System.err.println("[SideQuest] ERROR: Cannot persist quest '" + q.getId() + "': " + msg);
            throw new IllegalStateException(msg);
        }
        try {
            dao.insertQuest(q);
        } catch (SQLException ex) {
            System.err.println("[SideQuest] ERROR: Failed to insert quest '" + q.getId()
                    + "' (posted_by=" + q.getPostedByHandle() + ") in MySQL: " + ex.getMessage());
            ex.printStackTrace();
            throw new IllegalStateException("MySQL insert failed: " + ex.getMessage(), ex);
        }
        if (!refreshQuestsFromDatabase()) {
            String msg = "Quest '" + q.getId() + "' was inserted, but refreshQuestsFromDatabase() failed.";
            System.err.println("[SideQuest] ERROR: " + msg);
            throw new IllegalStateException(msg);
        }
        if (getQuestById(q.getId()) == null) {
            String msg = "Quest '" + q.getId() + "' was not found in MySQL after insert and refresh.";
            System.err.println("[SideQuest] ERROR: " + msg);
            throw new IllegalStateException(msg);
        }
        return q;
    }

    public List<FlashStoryDrop> getFlashDrops() {
        return Collections.unmodifiableList(flashDrops);
    }

    public FlashStoryDrop getFlashDropById(String id) {
        for (FlashStoryDrop drop : flashDrops) {
            if (drop.getId().equals(id)) {
                return drop;
            }
        }
        return null;
    }

    public ClaimResult claimQuest(String questId, String studentHandle, List<String> squadTags, boolean simulateWithoutSkill) {
        Quest quest = getQuestById(questId);
        if (quest == null) {
            return new ClaimResult(false, ClaimResult.STATUS_NOT_FOUND, "Quest Not Found",
                    "This quest could not be found.", null, 0, false, questId);
        }
        StudentProfile student = getProfile(studentHandle);
        ClaimStrategy strategy = quest.isSkillGated() ? skillVerifiedClaimStrategy : instantClaimStrategy;
        ClaimResult result = strategy.claim(quest, student, squadTags, simulateWithoutSkill);
        if (dbEnabled && result.isSuccess() && student != null) {
            try {
                dao.upsertQuestApplication(quest, student.getHandle(), squadTags);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to persist quest claim in MySQL: " + ex.getMessage());
            }
        }
        return result;
    }

    public synchronized ProofDropRequest submitProofDrop(String questId, String studentHandle,
                                                         String sampleTitle, String proofLink, String note) {
        Quest quest = getQuestById(questId);
        String questTitle = quest == null ? "SideQuest Gig" : quest.getTitle();
        String id = "pr-" + proofCounter.getAndIncrement();
        ProofDropRequest req = new ProofDropRequest(id, questId, questTitle, studentHandle, sampleTitle, proofLink, note);
        proofRequests.add(0, req);
        proofByQuestAndUser.put(questId + "|" + studentHandle, req);
        if (dbEnabled) {
            try {
                dao.insertProofDrop(req);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to insert proof drop in MySQL: " + ex.getMessage());
            }
        }
        return req;
    }

    public ProofDropRequest getProofDrop(String questId, String studentHandle) {
        if (questId == null || studentHandle == null) return null;
        ProofDropRequest exact = proofByQuestAndUser.get(questId + "|" + studentHandle);
        if (exact != null) return exact;
        for (ProofDropRequest pr : proofRequests) {
            if (questId.equals(pr.getQuestId())
                    && pr.getStudentHandle() != null
                    && pr.getStudentHandle().equalsIgnoreCase(studentHandle.trim())) {
                return pr;
            }
        }
        return null;
    }

    public List<ProofDropRequest> getProofRequests() {
        return Collections.unmodifiableList(proofRequests);
    }

    private void seedSquadRequests() {
        SquadRequest sq1 = new SquadRequest(
                "sq-1",
                "Campus AI Transit Tracker",
                "Inter-College 24h Hackathon",
                "@aditya.cs",
                2,
                4,
                Arrays.asList("Java", "UI/UX", "Frontend"),
                "Nov 8-9",
                "CS Lab Block",
                "Building a live shuttle ETA dashboard with Servlet backend and clean mobile web UI."
        );
        sq1.addJoinRequest(new SquadJoinRequest(
                "sjr-1",
                "@riya.design",
                "Riya Kulkarni",
                "RK",
                Arrays.asList("UI/UX", "Figma", "Poster UI"),
                3800,
                "Can own the complete interface flow and pitch deck visuals.",
                SquadJoinRequest.STATUS_PENDING
        ));
        sq1.addJoinRequest(new SquadJoinRequest(
                "sjr-2",
                "@aditya.cs",
                "Neha Sharma",
                "NS",
                Arrays.asList("Frontend", "Notes & Writing", "QA"),
                2900,
                "Comfortable with JSP/CSS layout and documenting our demo flow.",
                SquadJoinRequest.STATUS_PENDING
        ));

        SquadRequest sq2 = new SquadRequest(
                "sq-2",
                "Campus Redesign Sprint",
                "UI/UX Design Jam",
                "@riya.design",
                1,
                3,
                Arrays.asList("Figma", "Prototyping", "Copywriting"),
                "Nov 12",
                "Design Studio B",
                "Reimagining the college canteen pre-order flow in a 6-hour sprint with live user testing."
        );

        SquadRequest sq3 = new SquadRequest(
                "sq-3",
                "After-Hours Short Film Team",
                "Campus Film Fest Crew",
                "@riya.design",
                3,
                5,
                Arrays.asList("Cinematography", "Color Grading", "Sound Ops"),
                "Nov 18-20",
                "Open Amphitheatre",
                "Shooting a 4-minute campus anthology reel. Need a steady gimbal shooter and boom mic lead."
        );

        SquadRequest sq4 = new SquadRequest(
                "sq-4",
                "Lecture Summarizer Assistant",
                "AI Mini-Project Build",
                "@aditya.cs",
                2,
                4,
                Arrays.asList("Python", "Java API", "Data Viz"),
                "Nov 24",
                "IT Lab 3",
                "Turning recorded seminar slides into concise revision cards and quiz prompts before finals."
        );

        squadRequests.add(sq1);
        squadRequests.add(sq2);
        squadRequests.add(sq3);
        squadRequests.add(sq4);
    }

    private void seedCommunities() {
        InterestCommunity tech = new InterestCommunity(
                "comm-tech",
                "Tech & Dev",
                "Java backends, frontend builds, debugging sprints, and lab projects.",
                "code-2",
                148
        );
        tech.seedMember(DEMO_USER_HANDLE);
        tech.addMessage(new CommunityMessage("cm-1", "Aditya Jena", "@aditya.cs", "AJ", "10:12 AM",
                "Anyone else testing Tomcat 9 servlet reloads with the new Squad Finder endpoints?"));
        tech.addMessage(new CommunityMessage("cm-2", "Aditya Jena", "@aditya.cs", "AJ", "10:15 AM",
                "Yep! Run build.ps1 -Deploy and refresh /home. Worked cleanly on the first try."));
        tech.addMessage(new CommunityMessage("cm-3", "Riya Kulkarni", "@riya.design", "RK", "10:21 AM",
                "Reminder: CS Lab Block is open till 8 PM tonight if teams want to prep for the 24h hackathon."));
        tech.addMessage(new CommunityMessage("cm-4", "Riya Kulkarni", "@riya.design", "RK", "10:28 AM",
                "Drop your GitHub repo links here if you need a quick UI review before demo day."));
        tech.addMessage(new CommunityMessage("cm-5", "Aditya Jena", "@aditya.cs", "AJ", "10:34 AM",
                "I will share our AI Transit Tracker API schema in this thread after the 2 PM lecture."));

        InterestCommunity design = new InterestCommunity(
                "comm-design",
                "Design & UI/UX",
                "Figma critiques, event posters, pitch decks, and interface polish.",
                "palette",
                119
        );
        design.seedMember(DEMO_USER_HANDLE);
        design.addMessage(new CommunityMessage("cm-6", "Riya Kulkarni", "@riya.design", "RK", "9:40 AM",
                "Morning everyone! Switching our pitch deck to high-contrast off-white with Royal Blue accents."));
        design.addMessage(new CommunityMessage("cm-7", "Aditya Jena", "@aditya.cs", "AJ", "9:46 AM",
                "Much cleaner than dark neon slides. Projectors in Seminar Hall actually keep that legible."));
        design.addMessage(new CommunityMessage("cm-8", "Aditya Jena", "@aditya.cs", "AJ", "9:55 AM",
                "Just tested a 4px spacing grid on mobile cards. Huge difference on smaller phone screens."));
        design.addMessage(new CommunityMessage("cm-9", "Riya Kulkarni", "@riya.design", "RK", "10:02 AM",
                "Need 2 volunteers to sanity-check the Aarohan Fest stage banners before print at 5 PM."));

        InterestCommunity photo = new InterestCommunity(
                "comm-photo",
                "Photography",
                "Campus golden-hour walks, fest coverage, portraits, and lens swaps.",
                "camera",
                87
        );
        photo.addMessage(new CommunityMessage("cm-10", "Riya Kulkarni", "@riya.design", "RK", "Yesterday",
                "Who has a spare 50mm lens for the Friday evening amphitheatre soundcheck shoot?"));
        photo.addMessage(new CommunityMessage("cm-11", "Riya Kulkarni", "@riya.design", "RK", "Yesterday",
                "I can lend my nifty fifty! Meet near the Main Quad steps around 4:30 PM."));
        photo.addMessage(new CommunityMessage("cm-12", "Aditya Jena", "@aditya.cs", "AJ", "9:18 AM",
                "Golden hour light by the library courtyard has been unreal this week."));
        photo.addMessage(new CommunityMessage("cm-13", "Aditya Jena", "@aditya.cs", "AJ", "9:30 AM",
                "Shared a quick Lightroom preset pack for stage lighting in the club Drive folder."));

        InterestCommunity artists = new InterestCommunity(
                "comm-artists",
                "Artists & Illustrators",
                "Digital painting, sticker packs, sketchbooks, and zine collaborations.",
                "brush",
                74
        );
        artists.addMessage(new CommunityMessage("cm-14", "Riya Kulkarni", "@riya.design", "RK", "Yesterday",
                "Planning a campus mascot sticker sheet for Aarohan welcome kits. Drop doodle ideas!"));
        artists.addMessage(new CommunityMessage("cm-15", "Aditya Jena", "@aditya.cs", "AJ", "Yesterday",
                "A sleepy laptop owl with a coffee cup would be an instant hit with CS folks."));
        artists.addMessage(new CommunityMessage("cm-16", "Riya Kulkarni", "@riya.design", "RK", "11:05 AM",
                "We can reserve two display tables in the Quad for student prints on Saturday."));
        artists.addMessage(new CommunityMessage("cm-17", "Aditya Jena", "@aditya.cs", "AJ", "11:12 AM",
                "Count me in for grabbing a sticker pack as soon as prints are ready."));

        InterestCommunity writers = new InterestCommunity(
                "comm-writers",
                "Writers & Content",
                "Newsletters, event scripts, pitch copy, and study blog breakdowns.",
                "pen-line",
                96
        );
        writers.addMessage(new CommunityMessage("cm-18", "Aditya Jena", "@aditya.cs", "AJ", "8:50 AM",
                "Opening submissions for the November campus digest. 400-600 words, any student project story."));
        writers.addMessage(new CommunityMessage("cm-19", "Riya Kulkarni", "@riya.design", "RK", "9:05 AM",
                "Can someone help tighten the 60-second host intro script for E-Cell Startup Pitch Day?"));
        writers.addMessage(new CommunityMessage("cm-20", "Riya Kulkarni", "@riya.design", "RK", "9:14 AM",
                "Send over the rough draft and I will help match the cue lines to the slide deck."));
        writers.addMessage(new CommunityMessage("cm-21", "Aditya Jena", "@aditya.cs", "AJ", "9:22 AM",
                "Happy to proofread the hackathon recap post once judging wraps up."));

        communities.add(tech);
        communities.add(design);
        communities.add(photo);
        communities.add(artists);
        communities.add(writers);
    }

    public List<SquadRequest> getSquadRequests() {
        return Collections.unmodifiableList(squadRequests);
    }

    public SquadRequest getSquadById(String id) {
        if (id == null) return null;
        for (SquadRequest sq : squadRequests) {
            if (sq.getId().equals(id)) return sq;
        }
        return null;
    }

    public synchronized SquadJoinRequest requestToJoinSquad(String squadId, StudentProfile applicant, String note) {
        SquadRequest sq = getSquadById(squadId);
        if (sq == null || applicant == null || sq.isFull() || sq.isLead(applicant.getHandle())
                || sq.isMember(applicant.getHandle()) || sq.hasPendingRequest(applicant.getHandle())) {
            return null;
        }
        String reqId = "sjr-" + squadReqCounter.incrementAndGet();
        List<String> skills = new ArrayList<>(applicant.getVerifiedSkills());
        SquadJoinRequest req = new SquadJoinRequest(
                reqId,
                applicant.getHandle(),
                applicant.getDisplayName(),
                applicant.getAvatarInitials(),
                skills,
                applicant.getTotalEarned(),
                note,
                SquadJoinRequest.STATUS_PENDING
        );
        sq.addJoinRequest(req);
        if (dbEnabled) {
            try {
                dao.insertSquadJoinRequest(squadId, req);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to insert squad join request in MySQL: " + ex.getMessage());
            }
        }
        return req;
    }

    public synchronized boolean decideSquadRequest(String squadId, String requestId, boolean accept) {
        SquadRequest sq = getSquadById(squadId);
        if (sq == null) return false;
        boolean ok = accept ? sq.acceptRequest(requestId) : sq.rejectRequest(requestId);
        if (dbEnabled && ok) {
            try {
                dao.updateSquadDecision(sq, requestId, accept);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to persist squad decision in MySQL: " + ex.getMessage());
            }
        }
        return ok;
    }

    public synchronized String decideQuestApplication(String questId, String applicantHandle, String action, StudentProfile organizer) {
        Quest quest = getQuestById(questId);
        if (quest == null || applicantHandle == null || !quest.isClaimedBy(applicantHandle)) {
            return null;
        }
        String normalizedAction = action == null ? "" : action.trim().toLowerCase();
        String currentStatus = quest.getApplicationStatus(applicantHandle);
        StudentProfile applicant = findProfile(applicantHandle);

        if ("accept".equals(normalizedAction)) {
            boolean alreadyAccepted = Quest.APP_IN_PROGRESS.equals(currentStatus)
                    || Quest.APP_ACCEPTED.equals(currentStatus)
                    || Quest.APP_COMPLETED.equals(currentStatus);
            if (!alreadyAccepted && quest.getAcceptedCount() >= quest.getTotalSpots()) {
                return "QUEST_FULL";
            }
            quest.setApplicationStatus(applicantHandle, Quest.APP_IN_PROGRESS);
            quest.ensureCompletionPin(applicantHandle);
            recomputeSpotsAndAutoFill(quest, applicantHandle);
            if (dbEnabled) {
                try {
                    dao.upsertQuestApplication(quest, applicantHandle, null);
                } catch (SQLException ex) {
                    System.err.println("[SideQuest] WARNING: Failed to update quest application in MySQL: " + ex.getMessage());
                }
            }
            return Quest.APP_IN_PROGRESS;
        }
        if ("waitlist".equals(normalizedAction)) {
            quest.setApplicationStatus(applicantHandle, Quest.APP_WAITLISTED);
            recomputeSpotsAndAutoFill(quest, applicantHandle);
            if (dbEnabled) {
                try {
                    dao.upsertQuestApplication(quest, applicantHandle, null);
                } catch (SQLException ex) {
                    System.err.println("[SideQuest] WARNING: Failed to update waitlisted application in MySQL: " + ex.getMessage());
                }
            }
            return Quest.APP_WAITLISTED;
        }
        if ("claimpayout".equals(normalizedAction) || "sent".equals(normalizedAction)) {
            if (Quest.APP_COMPLETED.equals(currentStatus)) {
                quest.setPayoutStatus(applicantHandle, Quest.PAY_CLAIMED);
                if (dbEnabled) {
                    try {
                        dao.upsertQuestApplication(quest, applicantHandle, null);
                    } catch (SQLException ex) {
                        System.err.println("[SideQuest] WARNING: Failed to update payout status in MySQL: " + ex.getMessage());
                    }
                }
                return Quest.PAY_CLAIMED;
            }
            return null;
        }
        if ("markpaid".equals(normalizedAction) || "paid".equals(normalizedAction)) {
            if (Quest.APP_COMPLETED.equals(currentStatus)) {
                quest.setPayoutStatus(applicantHandle, Quest.PAY_PAID);
                if (dbEnabled) {
                    try {
                        dao.upsertQuestApplication(quest, applicantHandle, null);
                    } catch (SQLException ex) {
                        System.err.println("[SideQuest] WARNING: Failed to update payout status in MySQL: " + ex.getMessage());
                    }
                }
                return Quest.PAY_PAID;
            }
            return null;
        }
        if ("complete".equals(normalizedAction)) {
            if (!Quest.APP_COMPLETED.equals(currentStatus)) {
                completeQuestWithRewards(quest, applicantHandle, organizer != null ? organizer.getHandle() : quest.getPostedByHandle());
            }
            return Quest.APP_COMPLETED;
        }
        if ("spotfilled".equals(normalizedAction) || "spots_filled".equals(normalizedAction) || "reject".equals(normalizedAction)) {
            quest.setApplicationStatus(applicantHandle, Quest.APP_SPOTS_FILLED);
            recomputeSpotsAndAutoFill(quest, applicantHandle);
            if (dbEnabled) {
                try {
                    dao.upsertQuestApplication(quest, applicantHandle, null);
                } catch (SQLException ex) {
                    System.err.println("[SideQuest] WARNING: Failed to update spot-filled application in MySQL: " + ex.getMessage());
                }
            }
            return Quest.APP_SPOTS_FILLED;
        }
        return null;
    }

    private void recomputeSpotsAndAutoFill(Quest quest, String excludedHandle) {
        int accepted = quest.getAcceptedCount();
        int newSpotsLeft = Math.max(0, quest.getTotalSpots() - accepted);
        quest.setSpotsLeft(newSpotsLeft);
        if (accepted >= quest.getTotalSpots()) {
            for (String h : quest.getClaimedByHandles()) {
                if (h == null || h.equalsIgnoreCase(excludedHandle)) continue;
                String st = quest.getApplicationStatus(h);
                if (Quest.APP_APPLIED.equals(st) || Quest.APP_WAITLISTED.equals(st)) {
                    quest.setApplicationStatus(h, Quest.APP_SPOTS_FILLED);
                    if (dbEnabled) {
                        try {
                            dao.upsertQuestApplication(quest, h, null);
                        } catch (SQLException ex) {
                            System.err.println("[SideQuest] WARNING: Failed to auto-mark SPOTS_FILLED for " + h + ": " + ex.getMessage());
                        }
                    }
                }
            }
        }
    }

    public static class PinVerifyResult {
        public final boolean success;
        public final String status;
        public final String message;
        public final int awardedPts;
        public final int totalPts;
        public final String stampKey;
        public final String stampName;
        public final boolean stampUnlocked;
        public final int stampCount;
        public final int milestoneProgress;
        public final int milestoneTarget;
        public final int payout;
        public final String payoutStatus;
        public final String questTitle;
        public final String verifiedBy;

        public PinVerifyResult(boolean success, String status, String message, int awardedPts, int totalPts,
                               String stampKey, String stampName, boolean stampUnlocked, int stampCount,
                               int milestoneProgress, int milestoneTarget, int payout, String payoutStatus,
                               String questTitle, String verifiedBy) {
            this.success = success;
            this.status = status;
            this.message = message;
            this.awardedPts = awardedPts;
            this.totalPts = totalPts;
            this.stampKey = stampKey;
            this.stampName = stampName;
            this.stampUnlocked = stampUnlocked;
            this.stampCount = stampCount;
            this.milestoneProgress = milestoneProgress;
            this.milestoneTarget = milestoneTarget;
            this.payout = payout;
            this.payoutStatus = payoutStatus;
            this.questTitle = questTitle;
            this.verifiedBy = verifiedBy;
        }
    }

    public synchronized PinVerifyResult verifyCompletionPin(String questId, String studentHandle, String enteredPin) {
        Quest quest = getQuestById(questId);
        if (quest == null) {
            return new PinVerifyResult(false, "NOT_FOUND", "Quest not found.", 0, 0, "", "", false, 0, 0, StudentProfile.STAMP_MILESTONE, 0, "", "", "");
        }
        if (studentHandle == null || !quest.isClaimedBy(studentHandle)) {
            return new PinVerifyResult(false, "NOT_CLAIMED", "You have not applied to this quest.", 0, 0, "", "", false, 0, 0, StudentProfile.STAMP_MILESTONE, 0, "", quest.getTitle(), quest.getPostedByHandle());
        }
        if (quest.isPinVerified(studentHandle) || Quest.APP_COMPLETED.equals(quest.getApplicationStatus(studentHandle))) {
            StudentProfile p = findProfile(studentHandle);
            String sKey = resolveStampForQuest(quest);
            return new PinVerifyResult(false, "ALREADY_VERIFIED", "This quest is already verified and completed.", 0, p != null ? p.getTotalEarned() : 0, sKey, getStampDisplayName(sKey), false, p != null ? p.getStampCount(sKey) : 0, p != null ? p.getCategoryProgressTowardNext(sKey) : 0, StudentProfile.STAMP_MILESTONE, quest.getPayout(), quest.getPayoutStatus(studentHandle), quest.getTitle(), quest.getPostedByHandle());
        }
        String storedPin = quest.ensureCompletionPin(studentHandle);
        String cleanEntered = enteredPin == null ? "" : enteredPin.trim();
        if (!cleanEntered.matches("\\d{4}") || !storedPin.equals(cleanEntered)) {
            return new PinVerifyResult(false, "INVALID_PIN", "Invalid PIN \u2014 ask the organizer for the 4-digit hand-off code.", 0, 0, "", "", false, 0, 0, StudentProfile.STAMP_MILESTONE, 0, "", quest.getTitle(), quest.getPostedByHandle());
        }

        return completeQuestWithRewards(quest, studentHandle, quest.getPostedByHandle());
    }

    private PinVerifyResult completeQuestWithRewards(Quest quest, String studentHandle, String verifiedByHandle) {
        quest.setApplicationStatus(studentHandle, Quest.APP_COMPLETED);
        quest.setPinVerified(studentHandle, true);
        if (quest.getPayout() > 0 && quest.getPayoutStatus(studentHandle).isEmpty()) {
            quest.setPayoutStatus(studentHandle, Quest.PAY_PENDING);
        }

        int xp = quest.getPayout() >= 500 ? 250 : (quest.getPayout() >= 300 ? 180 : 120);
        String stampKey = resolveStampForQuest(quest);
        String stampName = getStampDisplayName(stampKey);
        boolean stampUnlocked = false;
        int stampCount = 0;
        int totalPts = 0;
        int progressToward = 0;

        StudentProfile applicant = findProfile(studentHandle);
        if (applicant != null) {
            applicant.addEarnings(xp);
            applicant.incrementCompletedQuestsCount();
            stampUnlocked = applicant.incrementCategoryProgress(stampKey);
            stampCount = applicant.getStampCount(stampKey);
            totalPts = applicant.getTotalEarned();
            progressToward = stampUnlocked ? StudentProfile.STAMP_MILESTONE : applicant.getCategoryProgressTowardNext(stampKey);

            String cardId = "sc-live-" + questCounter.incrementAndGet();
            StoryCard storyCard = new StoryCard(
                    cardId,
                    quest.getTitle(),
                    quest.getCategoryLabel(),
                    quest.getPayout(),
                    "Completed and PIN-verified with " + verifiedByHandle + ".",
                    verifiedByHandle,
                    "Just now",
                    "linear-gradient(155deg, #202333 0%, #4055E8 68%, #20A783 100%)",
                    "\uD83C\uDFC6",
                    quest.getDescription()
            );
            applicant.addStoryCard(storyCard);
            if (dbEnabled) {
                try {
                    dao.upsertQuestApplication(quest, studentHandle, null);
                    dao.updateProfileRewards(applicant, stampKey);
                    dao.insertStoryCard(applicant.getHandle(), storyCard);
                } catch (SQLException ex) {
                    System.err.println("[SideQuest] WARNING: Failed to persist quest completion in MySQL: " + ex.getMessage());
                }
            }
        }

        String msg = stampUnlocked
                ? "Quest Verified! +" + xp + " pts \u2022 " + stampName + " stamp unlocked (" + stampCount + "x verified)"
                : "Quest Verified! +" + xp + " pts \u2022 " + progressToward + " / " + StudentProfile.STAMP_MILESTONE + " to " + stampName;

        return new PinVerifyResult(
                true,
                "VERIFIED",
                msg,
                xp,
                totalPts,
                stampKey,
                stampName,
                stampUnlocked,
                stampCount,
                progressToward,
                StudentProfile.STAMP_MILESTONE,
                quest.getPayout(),
                quest.getPayoutStatus(studentHandle),
                quest.getTitle(),
                verifiedByHandle
        );
    }

    public String getStampDisplayName(String stampKey) {
        if (StudentProfile.STAMP_PIXEL.equals(stampKey)) return "Pixel Architect";
        if (StudentProfile.STAMP_CREW.equals(stampKey)) return "Crew Commander";
        if (StudentProfile.STAMP_SCRIBE.equals(stampKey)) return "Scribe Supreme";
        return "Hackathon Slayer";
    }

    public synchronized String claimQuestPayout(String questId, String applicantHandle, String ref) {
        Quest quest = getQuestById(questId);
        if (quest == null || applicantHandle == null || !quest.isClaimedBy(applicantHandle)) {
            return null;
        }
        if (!Quest.APP_COMPLETED.equals(quest.getApplicationStatus(applicantHandle))) {
            return null;
        }
        quest.setPayoutStatus(applicantHandle, Quest.PAY_CLAIMED);
        if (ref != null && !ref.trim().isEmpty()) {
            quest.setPayoutRef(applicantHandle, ref.trim());
        }
        if (dbEnabled) {
            try {
                dao.upsertQuestApplication(quest, applicantHandle, null);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to persist payout claim in MySQL: " + ex.getMessage());
            }
        }
        return Quest.PAY_CLAIMED;
    }

    public synchronized String confirmQuestPayout(String questId, String studentHandle, boolean received) {
        Quest quest = getQuestById(questId);
        if (quest == null || studentHandle == null || !quest.isClaimedBy(studentHandle)) {
            return null;
        }
        if (!Quest.PAY_CLAIMED.equals(quest.getPayoutStatus(studentHandle))
                && !Quest.PAY_PENDING.equals(quest.getPayoutStatus(studentHandle))) {
            return null;
        }
        String nextStatus = received ? Quest.PAY_PAID : Quest.PAY_DISPUTED;
        quest.setPayoutStatus(studentHandle, nextStatus);
        if (dbEnabled) {
            try {
                dao.upsertQuestApplication(quest, studentHandle, null);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to persist payout confirmation in MySQL: " + ex.getMessage());
            }
        }
        return nextStatus;
    }

    public synchronized String reportMissingPin(String questId, String studentHandle) {
        Quest quest = getQuestById(questId);
        if (quest == null || studentHandle == null || !quest.isClaimedBy(studentHandle)) {
            return null;
        }
        if (Quest.APP_COMPLETED.equals(quest.getApplicationStatus(studentHandle))) {
            return null;
        }
        quest.setApplicationStatus(studentHandle, Quest.APP_DISPUTED);
        quest.setPayoutRef(studentHandle, "PIN Not Provided");
        if (dbEnabled) {
            try {
                dao.upsertQuestApplication(quest, studentHandle, null);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to persist missing PIN report in MySQL: " + ex.getMessage());
            }
        }
        return Quest.APP_DISPUTED;
    }

    public synchronized void updateProfile(String handle, String displayName, String bio, String campus, String liveStatus) {
        updateProfile(handle, displayName, bio, campus, liveStatus, null);
    }

    public synchronized void updateProfile(String handle, String displayName, String bio, String campus, String liveStatus, String role) {
        StudentProfile profile = findProfile(handle);
        if (profile != null) {
            profile.updateProfileDetails(displayName, bio, campus, liveStatus, role);
            if (dbEnabled) {
                try {
                    dao.updateProfileDetails(profile);
                } catch (SQLException ex) {
                    System.err.println("[SideQuest] WARNING: Failed to update profile in MySQL: " + ex.getMessage());
                }
            }
        }
    }

    public synchronized ProfilePost addProfilePost(String authorHandle, String mediaPath, String mediaType, String caption, String tag) {
        StudentProfile profile = findProfile(authorHandle);
        if (profile == null) return null;
        String id = "post-" + questCounter.incrementAndGet();
        ProfilePost post = new ProfilePost(id, profile.getHandle(), mediaPath, mediaType, caption, tag, "Just now");
        profile.addPost(post);
        if (dbEnabled) {
            try {
                dao.insertProfilePost(post);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to insert profile post in MySQL: " + ex.getMessage());
            }
        }
        return post;
    }

    public synchronized boolean hasDisputedPayout(String organizerHandle) {
        if (organizerHandle == null || organizerHandle.trim().isEmpty()) {
            return false;
        }
        String target = organizerHandle.trim();
        for (Quest q : quests) {
            if (q.getPostedByHandle() != null
                    && q.getPostedByHandle().equalsIgnoreCase(target)
                    && q.hasDisputedPayout()) {
                return true;
            }
        }
        return false;
    }

    public String resolveStampForQuest(Quest quest) {
        if (quest == null) return StudentProfile.STAMP_HACKATHON;
        String text = ((quest.getTitle() == null ? "" : quest.getTitle()) + " "
                + (quest.getRequiredSkill() == null ? "" : quest.getRequiredSkill())).toLowerCase();
        if (quest.isShift() || text.contains("fest") || text.contains("crew") || text.contains("event") || text.contains("stage") || text.contains("caf")) {
            return StudentProfile.STAMP_CREW;
        }
        if (text.contains("ppt") || text.contains("slide") || text.contains("design") || text.contains("poster") || text.contains("reel") || text.contains("ui")) {
            return StudentProfile.STAMP_PIXEL;
        }
        if (text.contains("note") || text.contains("journal") || text.contains("write") || text.contains("newsletter") || text.contains("book")) {
            return StudentProfile.STAMP_SCRIBE;
        }
        return StudentProfile.STAMP_HACKATHON;
    }

    public List<InterestCommunity> getCommunities() {
        return Collections.unmodifiableList(communities);
    }

    public InterestCommunity getCommunityById(String id) {
        if (id == null) return null;
        for (InterestCommunity c : communities) {
            if (c.getId().equals(id)) return c;
        }
        return null;
    }

    public synchronized Boolean toggleCommunityMembership(String communityId, String handle) {
        InterestCommunity c = getCommunityById(communityId);
        if (c == null || handle == null || handle.trim().isEmpty()) return null;
        boolean joined = c.toggleMembership(handle);
        if (dbEnabled) {
            try {
                dao.updateCommunityMembership(c, handle, joined);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to update community membership in MySQL: " + ex.getMessage());
            }
        }
        return joined;
    }

    public synchronized CommunityMessage postCommunityMessage(String communityId, StudentProfile sender, String text) {
        InterestCommunity c = getCommunityById(communityId);
        if (c == null || sender == null || text == null || text.trim().isEmpty()) return null;
        String id = "cm-" + commMsgCounter.incrementAndGet();
        CommunityMessage msg = new CommunityMessage(
                id,
                sender.getDisplayName(),
                sender.getHandle(),
                sender.getAvatarInitials(),
                "Just now",
                text.trim()
        );
        c.addMessage(msg);
        if (dbEnabled) {
            try {
                dao.insertCommunityMessage(communityId, msg);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to insert community message in MySQL: " + ex.getMessage());
            }
        }
        return msg;
    }

    public synchronized List<QuestMessage> getQuestMessages(String questId, String userA, String userB) {
        if (dbEnabled) {
            try {
                return dao.loadQuestMessages(questId, userA, userB);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] ERROR: Failed to load quest messages from MySQL: " + ex.getMessage());
                ex.printStackTrace();
            }
        }
        List<QuestMessage> filtered = new ArrayList<>();
        String a = userA == null ? "" : userA.trim().toLowerCase();
        String b = userB == null ? "" : userB.trim().toLowerCase();
        for (QuestMessage m : questMessagesFallback) {
            if (!questId.equals(m.getQuestId())) continue;
            String s = m.getSenderHandle().toLowerCase();
            String r = m.getReceiverHandle().toLowerCase();
            if ((s.equals(a) && r.equals(b)) || (s.equals(b) && r.equals(a))) {
                filtered.add(m);
            }
        }
        return filtered;
    }

    public synchronized void addQuestMessage(String questId, String senderHandle, String receiverHandle, String messageText) {
        if (dbEnabled) {
            try {
                dao.insertQuestMessage(questId, senderHandle, receiverHandle, messageText);
                return;
            } catch (SQLException ex) {
                System.err.println("[SideQuest] ERROR: Failed to insert quest message into MySQL: " + ex.getMessage());
                ex.printStackTrace();
                throw new IllegalStateException("Failed to save message in MySQL: " + ex.getMessage(), ex);
            }
        }
        questMessagesFallback.add(new QuestMessage(
                questMsgCounter.getAndIncrement(),
                questId,
                senderHandle,
                receiverHandle,
                messageText,
                "Just now"
        ));
    }

    public synchronized void markQuestMessagesRead(String questId, String receiverHandle, String senderHandle) {
        if (dbEnabled) {
            try {
                dao.markQuestMessagesRead(questId, receiverHandle, senderHandle);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] WARNING: Failed to mark quest messages as read: " + ex.getMessage());
            }
        }
    }

    public synchronized List<QuestMessage.NotificationItem> getUnreadNotifications(String receiverHandle) {
        if (dbEnabled) {
            try {
                return dao.loadUnreadNotifications(receiverHandle);
            } catch (SQLException ex) {
                System.err.println("[SideQuest] ERROR: Failed to load unread notifications from MySQL: " + ex.getMessage());
                ex.printStackTrace();
            }
        }
        return Collections.emptyList();
    }
}
