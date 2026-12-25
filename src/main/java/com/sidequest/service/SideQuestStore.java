package com.sidequest.service;

import com.sidequest.model.ClaimResult;
import com.sidequest.model.FlashStoryDrop;
import com.sidequest.model.ProofDropRequest;
import com.sidequest.model.Quest;
import com.sidequest.model.StoryCard;
import com.sidequest.model.StudentProfile;
import com.sidequest.model.VouchBadge;

import java.util.ArrayList;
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

    private final ClaimStrategy instantClaimStrategy = new InstantClaimStrategy();
    private final ClaimStrategy skillVerifiedClaimStrategy = new SkillVerifiedClaimStrategy();
    private final AtomicInteger questCounter = new AtomicInteger(100);
    private final AtomicInteger proofCounter = new AtomicInteger(1);

    public SideQuestStore() {
        seedProfiles();
        seedFlashDrops();
        seedQuests();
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
                "@rohan.events",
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
                "@neha.notes",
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
                "@neha.notes",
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
                "@rohan.events",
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
        riya.addVouchBadge(new VouchBadge("Design Ace", 7, "\u2728", "linear-gradient(135deg, #f43f5e, #f59e0b)"));
        riya.addVouchBadge(new VouchBadge("Fast Delivery", 5, "\uD83D\uDE80", "linear-gradient(135deg, #a855f7, #ec4899)"));
        riya.addStoryCard(new StoryCard(
                "sc-r1",
                "Malhar Promo Poster Series",
                "Poster UI",
                700,
                "Turned around 4 cohesive Instagram posters in one evening.",
                "@rohan.events",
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
                "@neha.notes",
                "1w ago",
                "linear-gradient(160deg, #78350f 0%, #b45309 60%, #d97706 100%)",
                "\u2615",
                "A2 print-ready menu + QR table tent cards"
        ));

        // 3. @rohan.events
        StudentProfile rohan = new StudentProfile(
                "@rohan.events",
                "Rohan Mehta",
                "TY BMS",
                "Dadar / Matunga, Mumbai",
                "fest core • coordinating crews, stages & sound",
                "RM",
                "linear-gradient(135deg, #06b6d4 0%, #3b82f6 55%, #6366f1 100%)",
                "\uD83D\uDD34 In Lectures",
                5100,
                19
        );
        rohan.addSkill("Event Crew");
        rohan.addSkill("Logistics");
        rohan.addVouchBadge(new VouchBadge("Fest Captain", 8, "\uD83C\uDFC6", "linear-gradient(135deg, #06b6d4, #6366f1)"));
        rohan.addVouchBadge(new VouchBadge("Zero Flakes", 6, "\uD83D\uDD25", "linear-gradient(135deg, #f97316, #ef4444)"));
        rohan.addStoryCard(new StoryCard(
                "sc-ro1",
                "Hackathon Night Shift Lead",
                "Weekend Crew",
                1200,
                "Kept snacks, wifi & check-ins running smoothly till 2 AM.",
                "@aditya.cs",
                "3d ago",
                "linear-gradient(160deg, #082f49 0%, #0369a1 60%, #4f46e5 100%)",
                "\uD83C\uDF19",
                "10-hour overnight shift • 40 teams managed"
        ));
        rohan.addStoryCard(new StoryCard(
                "sc-ro2",
                "Acoustic Eve Sound Setup",
                "Weekend Crew",
                800,
                "Mic checks done 45 mins ahead of schedule.",
                "@riya.design",
                "1w ago",
                "linear-gradient(160deg, #172554 0%, #1d4ed8 60%, #0891b2 100%)",
                "\uD83C\uDFA4",
                "Main quad stage setup • Cables, mixers & lighting cue sheet"
        ));

        // 4. @neha.notes
        StudentProfile neha = new StudentProfile(
                "@neha.notes",
                "Neha Sharma",
                "SY B.Sc. IT",
                "Matunga Campus, Mumbai",
                "neat handwriting • practical journals & exam prep packs",
                "NS",
                "linear-gradient(135deg, #10b981 0%, #14b8a6 55%, #06b6d4 100%)",
                "\uD83D\uDFE2 Free after 2 PM",
                2900,
                11
        );
        neha.addSkill("Notes & Writing");
        neha.addSkill("PPT Design");
        neha.addVouchBadge(new VouchBadge("Top Notes", 6, "\uD83D\uDCDD", "linear-gradient(135deg, #10b981, #06b6d4)"));
        neha.addVouchBadge(new VouchBadge("Neat Journals", 4, "\uD83D\uDCD0", "linear-gradient(135deg, #34d399, #3b82f6)"));
        neha.addStoryCard(new StoryCard(
                "sc-n1",
                "DBMS ER-Diagram Journal",
                "Notes",
                350,
                "Teacher literally showed it as the neatest submission in class.",
                "@aditya.cs",
                "2d ago",
                "linear-gradient(160deg, #064e3b 0%, #0d9488 60%, #0891b2 100%)",
                "\uD83D\uDCD0",
                "12 neat hand-drawn ER diagrams with ruled headings"
        ));
        neha.addStoryCard(new StoryCard(
                "sc-n2",
                "OS Unit 1-3 Cheat Sheet",
                "Notes",
                300,
                "Every scheduling formula in 4 clean color-coded pages.",
                "@rohan.events",
                "6d ago",
                "linear-gradient(160deg, #134e4a 0%, #047857 60%, #15803d 100%)",
                "\uD83D\uDCD3",
                "Scanned PDF • Color-coded definitions & PYQ hints"
        ));

        profiles.put(aditya.getHandle(), aditya);
        profiles.put(riya.getHandle(), riya);
        profiles.put(rohan.getHandle(), rohan);
        profiles.put(neha.getHandle(), neha);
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
                "@rohan.events",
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
                "@neha.notes",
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
                "@neha.notes",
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
                "@rohan.events",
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
                "@rohan.events",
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
                "@neha.notes",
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
    }

    public StudentProfile getDemoUser() {
        return profiles.get(DEMO_USER_HANDLE);
    }

    public StudentProfile getProfile(String handle) {
        if (handle == null) {
            return getDemoUser();
        }
        String normalized = handle.startsWith("@") ? handle : "@" + handle;
        return profiles.getOrDefault(normalized, getDemoUser());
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

    public synchronized Quest createQuest(String title, String description, String type,
                                          int payout, String timeWindow, String location,
                                          boolean skillGated, String requiredSkill,
                                          int totalSpots, boolean squadAllowed, String postedBy) {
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
        quests.add(0, q);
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
        return strategy.claim(quest, student, squadTags, simulateWithoutSkill);
    }

    public synchronized ProofDropRequest submitProofDrop(String questId, String studentHandle,
                                                         String sampleTitle, String proofLink, String note) {
        Quest quest = getQuestById(questId);
        String questTitle = quest == null ? "SideQuest Gig" : quest.getTitle();
        String id = "pr-" + proofCounter.getAndIncrement();
        ProofDropRequest req = new ProofDropRequest(id, questId, questTitle, studentHandle, sampleTitle, proofLink, note);
        proofRequests.add(0, req);
        proofByQuestAndUser.put(questId + "|" + studentHandle, req);
        return req;
    }

    public ProofDropRequest getProofDrop(String questId, String studentHandle) {
        return proofByQuestAndUser.get(questId + "|" + studentHandle);
    }

    public List<ProofDropRequest> getProofRequests() {
        return Collections.unmodifiableList(proofRequests);
    }
}
