# SideQuest — Campus Micro-Gigs & Weekend Shifts

A clean, minimalist, Gen-Z aesthetic Java Web Application prototype built with **Servlets + JSP + JSTL** using a strict **MVC architecture** and an **in-memory Java Collections store** (`ArrayList`, `HashMap`, `HashSet`) pre-loaded via `ServletContextListener`. No database setup required.

## Project Structure

```text
SideQuest/
├── pom.xml                                        # Maven WAR config (Servlet 3.1, JSP 2.3, JSTL 1.2)
├── build.ps1                                      # Zero-Maven compile & deploy script for Tomcat 8.5/9.x
└── src/main/
    ├── java/com/sidequest/
    │   ├── model/
    │   │   ├── StudentProfile.java                # Student handle, bio, status, HashSet skills, stories
    │   │   ├── Quest.java                         # Digital Gig / Campus Shift + synchronized spot locking
    │   │   ├── StoryCard.java                     # Vertical Insta-style completed hustle card
    │   │   ├── VouchBadge.java                    # Circular Peer Vouch Highlight badge
    │   │   ├── FlashStoryDrop.java                # 24h urgent Flash Story Drop ring
    │   │   ├── ClaimResult.java                   # Strategy return payload
    │   │   └── ProofDropRequest.java              # 1-Tap Sample Proof Drop submission
    │   ├── service/
    │   │   ├── ClaimStrategy.java                 # Two-tier claim strategy interface
    │   │   ├── InstantClaimStrategy.java          # Open shifts (synchronized slot decrement + Squad Claim)
    │   │   ├── SkillVerifiedClaimStrategy.java    # Digital gigs (HashSet skill check vs proof drop gate)
    │   │   ├── SideQuestStore.java                # Hardcoded Mumbai college data (ArrayList/HashMap/HashSet)
    │   │   └── SideQuestContextListener.java      # Loads store on Tomcat startup
    │   └── servlet/
    │       ├── HomeServlet.java                   # GET /home (or /) -> Unified Hustle Feed
    │       ├── ProfileServlet.java                # GET /profile?handle=@... -> Story-Card profile
    │       ├── ClaimServlet.java                  # POST /claim -> Quests & Flash Drops (JSON)
    │       ├── ProofDropServlet.java              # POST /proof-drop -> Sample proof submission (JSON)
    │       ├── CreateQuestServlet.java            # POST /create-quest -> Quick "Post a Quest (+)"
    │       ├── UpdateStatusServlet.java           # POST /status -> Live Status Pill switcher (JSON)
    │       └── ToggleSkillDemoServlet.java        # POST /toggle-skill-demo -> "Test Without Skill" toggle
    └── webapp/
        ├── WEB-INF/web.xml
        ├── assets/css/sidequest.css               # Minimalist dark/slate Gen-Z UI
        ├── assets/js/sidequest.js                 # Story viewer, modals, AJAX claim/status logic
        ├── fragments/navbar.jsp
        ├── index.jsp                              # Flash Drops + Unified Hustle Feed + modals
        └── profile.jsp                            # Insta-style Story-Card profile page
```

## Demo Accounts & Data (Pre-Loaded)

- **Logged-in user:** `@aditya.cs` (SY B.Sc. CS, Mumbai • `₹2,450` earned • Verified skills: `PPT Design`, `Java Debug`, `Event Crew`)
- **Campus peers:** `@riya.design`, `@rohan.events`, `@neha.notes` (click any handle to open their Story-Card profile)
- **4 Flash Story Drops** in the top Instagram-style ring bar with full-screen vertical overlay viewer & 1-tap claim
- **6 Quests** across **All Quests / Digital Gigs / Campus Shifts** filter tabs

## How to Run on Apache Tomcat (8.5 / 9.x)

### Option A: Using Maven
```bash
mvn clean package
```
Copy `target/SideQuest.war` into your Tomcat `webapps/` folder, start Tomcat, and open:
```text
http://localhost:8080/SideQuest/home
```

### Option B: Without Maven (XAMPP Tomcat at `C:\xampp\tomcat`)
1. Place `jstl-1.2.jar` into `src\main\webapp\WEB-INF\lib\` (needed by Tomcat 8.5/9.x for JSTL `<c:...>` tags).
2. Run the included build & deploy script:
   ```powershell
   .\build.ps1 -Deploy
   ```
3. Start Tomcat from XAMPP Control Panel (or `C:\xampp\tomcat\catalina_start.bat`) and open:
   ```text
   http://localhost:8080/SideQuest/home
   ```

## Testing the Two-Tier Claim Logic During a Demo
1. Click **Claim Shift** or **Squad Claim** on *Saturday College TechFest Registration Desk Crew* — uses `InstantClaimStrategy` with `synchronized` spot decrement.
2. Click **1-Tap Claim** on *Clean 12-Slide Seminar PPT on Cloud Computing* — `@aditya.cs` has `PPT Design` in their `HashSet`, so `SkillVerifiedClaimStrategy` approves immediately.
3. Click **Test Without Skill** in the navbar (turns amber), then click any skill-gated Digital Gig — instant claim is blocked and the **1-Tap Sample Proof Drop** modal opens.
4. Click **Story Profile** to switch `@aditya.cs`'s Live Status pill and tap any vertical card in the 3-column grid to open the Story viewer modal.
