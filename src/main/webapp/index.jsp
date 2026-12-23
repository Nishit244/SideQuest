<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SideQuest &mdash; Campus Micro-Gigs Marketplace</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/sidequest.css">
    <script src="https://unpkg.com/lucide@latest"></script>
</head>
<body>

<c:set var="userXpTotal" value="${currentUser.totalEarned}"/>
<c:set var="userXpCap" value="${userXpTotal >= 2800 ? userXpTotal + 500 : 2800}"/>
<c:set var="userXpPercent" value="${(userXpTotal * 100) / userXpCap}"/>

<div class="app-shell">
    <jsp:include page="/fragments/sidebar.jsp">
        <jsp:param name="page" value="home"/>
    </jsp:include>

    <div class="app-main">
        <jsp:include page="/fragments/navbar.jsp">
            <jsp:param name="page" value="home"/>
        </jsp:include>

        <main class="content-wrap">

            <!-- Demo Mode Banner when "Test Without Skill" is toggled ON -->
            <div id="skillDemoBanner" class="skill-demo-banner ${testWithoutSkill ? 'visible' : ''}">
                <span class="skill-demo-banner-text">
                    <i data-lucide="lock" class="icon-sm"></i>
                    <span><strong>DEMO MODE:</strong> Skill verification is simulated OFF. Clicking any skill-gated gig opens the <strong>1-Tap Sample Proof Drop</strong> modal.</span>
                </span>
                <button type="button" class="btn btn-outline btn-sm" onclick="toggleSkillDemo()">Restore Skills</button>
            </div>

            <!-- ============================================================
                 VIEW 1: HOME
                 ============================================================ -->
            <div class="app-view active" id="view-home">

                <!-- Greeting Header -->
                <header class="greeting-header">
                    <div>
                        <h1 class="greeting-title">Good evening, ${not empty currentUser.displayName ? fn:substringBefore(currentUser.displayName, ' ') : 'Explorer'}</h1>
                        <p class="greeting-subtitle">Discover verified campus micro-gigs, event crew roles, and quick paid shifts.</p>
                    </div>
                    <div class="greeting-actions">
                        <button type="button" class="btn btn-outline" onclick="switchAppView('events')">
                            <i data-lucide="calendar-days" class="icon-sm"></i>
                            Campus Events
                        </button>
                        <button type="button" class="btn btn-primary" onclick="switchAppView('explore')">
                            <i data-lucide="compass" class="icon-sm"></i>
                            Explore All Gigs
                        </button>
                    </div>
                </header>

                <!-- 4 Clean Stat Cards -->
                <section class="stats-grid" aria-label="Marketplace overview stats">
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Open Verified Gigs</span>
                            <span class="stat-icon-wrap"><i data-lucide="briefcase" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value-row">
                            <span class="stat-value">${allCount > 0 ? allCount : '24'}</span>
                            <span class="stat-trend">+4 today</span>
                        </div>
                        <span class="stat-sub">Updated across 8 clubs &amp; labs</span>
                    </div>

                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Active Applications</span>
                            <span class="stat-icon-wrap indigo"><i data-lucide="send" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value-row">
                            <span class="stat-value">4</span>
                            <span class="stat-sub">1 shortlisted</span>
                        </div>
                        <span class="stat-sub">Avg. response in 3 hrs</span>
                    </div>

                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Earned This Month</span>
                            <span class="stat-icon-wrap emerald"><i data-lucide="indian-rupee" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value-row">
                            <span class="stat-value">&#8377;${currentUser.totalEarned > 0 ? currentUser.totalEarned : '4,850'}</span>
                            <span class="stat-trend"><i data-lucide="trending-up" class="icon-xs"></i> +18%</span>
                        </div>
                        <span class="stat-sub">Verified payouts to wallet</span>
                    </div>

                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Student Rating</span>
                            <span class="stat-icon-wrap amber"><i data-lucide="star" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value-row">
                            <span class="stat-value">4.9</span>
                            <span class="stat-sub">(${currentUser.completedQuestsCount > 0 ? currentUser.completedQuestsCount : '12'} gigs)</span>
                        </div>
                        <div class="mini-xp-wrap">
                            <div class="mini-xp-labels">
                                <strong>Level 4</strong>
                                <span>${userXpTotal} / ${userXpCap} XP</span>
                            </div>
                            <div class="xp-track">
                                <div class="xp-fill" style="width: ${userXpPercent > 100 ? 100 : userXpPercent}%;"></div>
                            </div>
                        </div>
                    </div>
                </section>

                <!-- Featured Opportunity Banner -->
                <section class="featured-banner" aria-label="Featured campus opportunity">
                    <div class="featured-accent-bar"></div>
                    <img class="featured-banner-img"
                         src="https://images.unsplash.com/photo-1540575467063-178a50c2df87?auto=format&fit=crop&w=1400&q=80"
                         alt="Annual Campus Tech & Culture Fest stage">
                    <div class="featured-banner-overlay"></div>
                    <div class="featured-banner-content">
                        <div class="featured-banner-copy">
                            <span class="featured-badge">
                                <i data-lucide="sparkles" class="icon-xs"></i>
                                Featured Campus Event
                            </span>
                            <h2 class="featured-title">Aarohan Annual Tech &amp; Culture Fest</h2>
                            <p class="featured-desc">Join the official festival crew across stage management, live photography, registration desks, and tech support with instant verified badges.</p>
                            <div class="featured-meta">
                                <span class="featured-meta-item"><i data-lucide="calendar" class="icon-xs"></i> Oct 24 &ndash; 26</span>
                                <span class="featured-meta-item"><i data-lucide="map-pin" class="icon-xs"></i> Main Auditorium</span>
                                <span class="featured-meta-item stipend"><i data-lucide="wallet" class="icon-xs"></i> &#8377;1,200 &ndash; &#8377;2,500 stipend</span>
                            </div>
                        </div>
                        <div class="featured-actions">
                            <button type="button" class="btn btn-primary" onclick="switchAppView('events')">
                                View Event Role &rarr;
                            </button>
                            <button type="button" class="btn btn-frosted" onclick="switchAppView('events')">
                                All 5 Event Roles
                            </button>
                        </div>
                    </div>
                </section>

                <!-- Scrollable Category Pills -->
                <section class="category-strip-wrap" aria-label="Browse by category">
                    <div class="category-pills" role="tablist">
                        <button type="button" class="cat-pill active" data-cat="all" onclick="selectCategoryPill(this)">
                            <i data-lucide="layout-grid" class="icon-xs"></i> All Quests
                        </button>
                        <button type="button" class="cat-pill" data-cat="design" onclick="selectCategoryPill(this)">
                            <i data-lucide="palette" class="icon-xs"></i> Design &amp; Media
                        </button>
                        <button type="button" class="cat-pill" data-cat="tech" onclick="selectCategoryPill(this)">
                            <i data-lucide="code-2" class="icon-xs"></i> Tech &amp; Dev
                        </button>
                        <button type="button" class="cat-pill" data-cat="event" onclick="selectCategoryPill(this)">
                            <i data-lucide="calendar-days" class="icon-xs"></i> Campus Events
                        </button>
                        <button type="button" class="cat-pill" data-cat="content" onclick="selectCategoryPill(this)">
                            <i data-lucide="pen-line" class="icon-xs"></i> Content &amp; Writing
                        </button>
                        <button type="button" class="cat-pill" data-cat="tutoring" onclick="selectCategoryPill(this)">
                            <i data-lucide="book-open" class="icon-xs"></i> Tutoring
                        </button>
                        <button type="button" class="cat-pill" data-cat="research" onclick="selectCategoryPill(this)">
                            <i data-lucide="flask-conical" class="icon-xs"></i> Research &amp; Ops
                        </button>
                        <button type="button" class="cat-pill" data-cat="quick" onclick="selectCategoryPill(this)">
                            <i data-lucide="zap" class="icon-xs"></i> Quick Tasks
                        </button>
                    </div>
                </section>

                <!-- Compact 24h Flash Drops (Instagram Stories Strip) -->
                <c:if test="${not empty flashDrops}">
                    <section aria-label="24h Flash Story Drops">
                        <div class="section-head" style="margin-bottom:8px;">
                            <div>
                                <h2 class="section-title"><i data-lucide="zap" class="icon-sm" style="color:var(--primary);"></i> Flash Drops</h2>
                                <p class="section-sub">Urgent 24h micro-tasks expiring soon</p>
                            </div>
                        </div>
                        <div class="flash-strip">
                            <c:forEach var="drop" items="${flashDrops}">
                                <c:set var="dropIcon" value="${fn:contains(drop.shortLabel, 'Reel') ? 'video' : (fn:contains(drop.shortLabel, 'Java') ? 'coffee' : (fn:contains(drop.shortLabel, 'Notes') ? 'book-open' : 'zap'))}"/>
                                <button type="button"
                                        class="flash-story-btn"
                                        data-id="${drop.id}"
                                        data-headline="${drop.headline}"
                                        data-detail="${drop.detail}"
                                        data-payout="${drop.payout}"
                                        data-time="${drop.timeLeft}"
                                        data-location="${drop.location}"
                                        data-poster="${drop.postedByHandle}"
                                        data-icon="${dropIcon}"
                                        data-bg="linear-gradient(155deg, #202333 0%, #4055E8 68%, #20A783 100%)"
                                        data-claimed="${drop.claimed}"
                                        onclick="openFlashStory(this)">
                                    <span class="flash-ring ${drop.claimed ? 'claimed' : ''}">
                                        <span class="flash-ring-inner"><i data-lucide="${dropIcon}" class="icon-md"></i></span>
                                        <span class="flash-price-chip">&#8377;${drop.payout}</span>
                                    </span>
                                    <span class="flash-label">${drop.shortLabel}</span>
                                    <span class="flash-time">${drop.claimed ? 'Claimed' : drop.timeLeft}</span>
                                </button>
                            </c:forEach>
                        </div>
                    </section>
                </c:if>

                <!-- Instagram-Style Visual Marketplace Feed -->
                <section aria-label="Marketplace gig feed">
                    <div class="section-head" style="margin-bottom:14px;">
                        <div>
                            <h2 class="section-title">Fresh Campus Gigs</h2>
                            <p class="section-sub">Verified listings from student clubs, faculty labs, and campus teams</p>
                        </div>
                        <button type="button" class="btn btn-ghost btn-sm" onclick="switchAppView('explore')">
                            Filter &amp; Sort <i data-lucide="sliders-horizontal" class="icon-xs"></i>
                        </button>
                    </div>

                    <div class="quest-grid" id="questFeedGrid">
                        <c:forEach var="q" items="${quests}">
                            <c:set var="isClaimed" value="${claimedMap[q.id]}"/>
                            <c:set var="isPending" value="${pendingProofMap[q.id]}"/>
                            <c:set var="hasSkill" value="${currentUser.hasSkill(q.requiredSkill)}"/>
                            <c:set var="unlocked" value="${!q.skillGated || (hasSkill && !testWithoutSkill)}"/>
                            <c:set var="xpValue" value="${q.payout >= 450 ? 400 : (q.payout >= 300 ? 250 : 200)}"/>
                            <c:set var="lowerTitle" value="${fn:toLowerCase(q.title)}"/>
                            <c:set var="coverIcon" value="${fn:contains(lowerTitle, 'ppt') || fn:contains(lowerTitle, 'slide') || fn:contains(lowerTitle, 'design') || fn:contains(lowerTitle, 'notes') || fn:contains(lowerTitle, 'journal') ? 'palette' : (fn:contains(lowerTitle, 'java') || fn:contains(lowerTitle, 'jdbc') || fn:contains(lowerTitle, 'bug') || fn:contains(lowerTitle, 'code') ? 'code-2' : (fn:contains(lowerTitle, 'library') || fn:contains(lowerTitle, 'book') ? 'book-open' : (fn:contains(lowerTitle, 'lab') ? 'flask-conical' : (fn:contains(lowerTitle, 'caf') || fn:contains(lowerTitle, 'brew') ? 'coffee' : (fn:contains(lowerTitle, 'reel') || fn:contains(lowerTitle, 'camera') ? 'video' : (q.shift ? 'calendar-days' : 'zap'))))))}"/>
                            <c:set var="coverTheme" value="${q.shift ? 'shift-theme' : (fn:contains(lowerTitle, 'caf') ? 'amber-theme' : '')}"/>
                            <c:set var="orgInitials" value="${fn:toUpperCase(fn:substring(fn:replace(q.postedByHandle, '@', ''), 0, 2))}"/>

                            <article class="quest-card"
                                     data-quest-id="${q.id}"
                                     data-title="${q.title}"
                                     data-desc="${q.description}"
                                     data-location="${q.location}"
                                     data-payout="${q.payout}"
                                     data-xp="${xpValue}"
                                     data-poster="${q.postedByHandle}"
                                     data-category="${q.categoryLabel}"
                                     data-skill-gated="${q.skillGated}"
                                     data-required-skill="${q.requiredSkill}"
                                     data-has-skill="${hasSkill}"
                                     data-claimed="${isClaimed}"
                                     data-pending="${isPending}"
                                     data-total-spots="${q.totalSpots}">

                                <div class="quest-cover">
                                    <c:choose>
                                        <c:when test="${not empty q.coverImageUrl}">
                                            <img src="${q.coverImageUrl}" alt="${q.title}" loading="lazy">
                                        </c:when>
                                        <c:otherwise>
                                            <div class="quest-cover-placeholder ${coverTheme}">
                                                <div class="quest-cover-icon-box">
                                                    <i data-lucide="${coverIcon}" class="icon-lg"></i>
                                                </div>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                    <span class="quest-cover-category ${q.shift ? 'shift' : ''}">
                                        <i data-lucide="${q.digital ? 'zap' : 'calendar-days'}"></i>
                                        ${q.categoryLabel}
                                    </span>
                                </div>

                                <div class="quest-card-body">
                                    <div class="organizer-row">
                                        <a href="${pageContext.request.contextPath}/profile?handle=${q.postedByHandle}" class="organizer-meta">
                                            <span class="org-avatar">${orgInitials}</span>
                                            <span class="org-handle">${q.postedByHandle}<span class="verified-dot" title="Verified campus organizer"></span></span>
                                        </a>
                                        <span class="deadline-tag">
                                            <i data-lucide="clock" class="icon-xs"></i>
                                            ${q.timeWindow}
                                        </span>
                                    </div>

                                    <div>
                                        <h3 class="quest-title">${q.title}</h3>
                                        <p class="quest-desc" style="margin-top:5px;">${q.description}</p>
                                    </div>

                                    <div class="quest-tags">
                                        <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> ${q.location}</span>
                                        <span class="tag-chip xp">+${xpValue} XP</span>
                                        <c:choose>
                                            <c:when test="${q.skillGated && unlocked}">
                                                <span class="tag-chip ok js-skill-badge"><i data-lucide="check-circle-2" class="icon-xs"></i> ${q.requiredSkill}</span>
                                            </c:when>
                                            <c:when test="${q.skillGated && !unlocked}">
                                                <span class="tag-chip locked js-skill-badge"><i data-lucide="lock" class="icon-xs"></i> Needs ${q.requiredSkill}</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="tag-chip ok"><i data-lucide="zap" class="icon-xs"></i> Instant Claim</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>

                                    <div class="quest-card-footer">
                                        <div class="pay-stack">
                                            <span class="pay-amount">&#8377;${q.payout}<span class="pay-unit">${q.payoutUnit}</span></span>
                                            <span class="pay-unit js-spots">
                                                <c:choose>
                                                    <c:when test="${q.totalSpots > 1}">
                                                        <strong>${q.spotsLeft} of ${q.totalSpots}</strong> spots left
                                                    </c:when>
                                                    <c:when test="${q.spotsLeft > 0}">
                                                        <strong>1</strong> open slot
                                                    </c:when>
                                                    <c:otherwise>
                                                        <strong>Filled</strong>
                                                    </c:otherwise>
                                                </c:choose>
                                            </span>
                                        </div>

                                        <div class="quest-footer-actions">
                                            <c:if test="${q.squadClaimAllowed && !isClaimed && q.spotsLeft > 1}">
                                                <button type="button"
                                                        class="btn btn-outline btn-sm js-squad-btn"
                                                        onclick="openSquadModal('${q.id}', '${q.title}', ${q.spotsLeft})">
                                                    <i data-lucide="users" class="icon-xs"></i>
                                                </button>
                                            </c:if>

                                            <c:choose>
                                                <c:when test="${isClaimed}">
                                                    <button type="button" class="btn btn-claimed btn-sm js-claim-btn" disabled>
                                                        <i data-lucide="check-circle-2" class="icon-xs"></i> Applied
                                                    </button>
                                                </c:when>
                                                <c:when test="${isPending}">
                                                    <button type="button" class="btn btn-pending btn-sm js-claim-btn" disabled>
                                                        <i data-lucide="clock" class="icon-xs"></i> Proof Sent
                                                    </button>
                                                </c:when>
                                                <c:when test="${q.spotsLeft <= 0}">
                                                    <button type="button" class="btn btn-outline btn-sm" disabled>Filled</button>
                                                </c:when>
                                                <c:when test="${q.skillGated && !unlocked}">
                                                    <button type="button"
                                                            class="btn btn-amber btn-sm js-claim-btn"
                                                            onclick="claimQuest('${q.id}')">
                                                        Drop Proof
                                                    </button>
                                                </c:when>
                                                <c:otherwise>
                                                    <button type="button"
                                                            class="btn btn-primary btn-sm js-claim-btn"
                                                            onclick="claimQuest('${q.id}')">
                                                        Apply Now
                                                    </button>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                </div>
                            </article>
                        </c:forEach>

                        <div id="emptySearchState" class="empty-state">
                            <div class="empty-state-icon"><i data-lucide="search" class="icon-md"></i></div>
                            <div style="font-weight:700;color:var(--ink);margin-bottom:4px;">No matching gigs found</div>
                            <div style="font-size:0.86rem;">Try adjusting your search or clearing the category filter.</div>
                        </div>
                    </div>
                </section>
            </div>

            <!-- ============================================================
                 VIEW 2: EXPLORE GIGS (Filter Bar + Grid)
                 ============================================================ -->
            <div class="app-view" id="view-explore">
                <header class="greeting-header">
                    <div>
                        <h1 class="greeting-title">Explore Gigs</h1>
                        <p class="greeting-subtitle">Filter verified campus micro-gigs by category, location, pay, and duration.</p>
                    </div>
                    <button type="button" class="btn btn-primary" onclick="openModal('postQuestModal'); syncPostQuestForm();">
                        <i data-lucide="plus" class="icon-sm"></i> Post a Gig
                    </button>
                </header>

                <div class="filter-bar">
                    <div class="filter-field">
                        <label for="filterCategory">Category</label>
                        <select id="filterCategory" class="filter-select" onchange="applyExploreFilters()">
                            <option value="all">All Categories</option>
                            <option value="design">Design &amp; Media</option>
                            <option value="tech">Tech &amp; Dev</option>
                            <option value="event">Campus Events</option>
                            <option value="content">Content &amp; Writing</option>
                            <option value="tutoring">Tutoring</option>
                            <option value="research">Research &amp; Ops</option>
                            <option value="quick">Quick Tasks</option>
                        </select>
                    </div>
                    <div class="filter-field">
                        <label for="filterLocation">Location</label>
                        <select id="filterLocation" class="filter-select" onchange="applyExploreFilters()">
                            <option value="all">Any Location</option>
                            <option value="remote">Remote / Online</option>
                            <option value="campus">On-Campus</option>
                        </select>
                    </div>
                    <div class="filter-field">
                        <label for="filterPay">Payment Range</label>
                        <select id="filterPay" class="filter-select" onchange="applyExploreFilters()">
                            <option value="all">Any Stipend</option>
                            <option value="0-300">Up to &#8377;300</option>
                            <option value="300-500">&#8377;300 &ndash; &#8377;500</option>
                            <option value="500-9999">&#8377;500+</option>
                        </select>
                    </div>
                    <div class="filter-field">
                        <label for="filterDuration">Duration</label>
                        <select id="filterDuration" class="filter-select" onchange="applyExploreFilters()">
                            <option value="all">Any Duration</option>
                            <option value="quick">Under 2 Hours</option>
                            <option value="half">Half Day / Shift</option>
                            <option value="flex">Flexible Deadline</option>
                        </select>
                    </div>
                </div>

                <div class="quest-grid" id="exploreMirrorGrid"></div>
            </div>

            <!-- ============================================================
                 VIEW 3: CAMPUS EVENTS (5 Roles)
                 ============================================================ -->
            <div class="app-view" id="view-events">
                <header class="greeting-header">
                    <div>
                        <h1 class="greeting-title">Campus Events</h1>
                        <p class="greeting-subtitle">Official festival crew and event operations roles with verified organizer badges.</p>
                    </div>
                    <button type="button" class="btn btn-outline" onclick="switchAppView('home')">
                        &larr; Back to Home
                    </button>
                </header>

                <div class="event-role-grid">
                    <article class="event-role-card">
                        <div class="event-role-head">
                            <span class="event-role-icon"><i data-lucide="mic-2"></i></span>
                            <span class="tag-chip xp">+350 XP</span>
                        </div>
                        <h3 class="quest-title">Stage Management Crew</h3>
                        <p class="quest-desc">Coordinate backstage cues, mic handoffs, and speaker transitions for the Main Auditorium keynote sessions.</p>
                        <div class="quest-tags">
                            <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> Main Auditorium</span>
                            <span class="tag-chip"><i data-lucide="clock" class="icon-xs"></i> 6 hrs shift</span>
                        </div>
                        <div class="quest-card-footer">
                            <span class="pay-amount">&#8377;1,800</span>
                            <button type="button" class="btn btn-primary btn-sm" onclick="showToast('Role Application Sent', 'You applied for Stage Management Crew at Aarohan Fest.')">Apply Now</button>
                        </div>
                    </article>

                    <article class="event-role-card">
                        <div class="event-role-head">
                            <span class="event-role-icon"><i data-lucide="camera"></i></span>
                            <span class="tag-chip xp">+400 XP</span>
                        </div>
                        <h3 class="quest-title">Event Photography &amp; Reels</h3>
                        <p class="quest-desc">Capture highlight photos and 3 vertical reels during evening concerts and award ceremonies.</p>
                        <div class="quest-tags">
                            <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> Open Amphitheatre</span>
                            <span class="tag-chip"><i data-lucide="clock" class="icon-xs"></i> 5 hrs shift</span>
                        </div>
                        <div class="quest-card-footer">
                            <span class="pay-amount">&#8377;2,500</span>
                            <button type="button" class="btn btn-primary btn-sm" onclick="showToast('Role Application Sent', 'You applied for Event Photography & Reels.')">Apply Now</button>
                        </div>
                    </article>

                    <article class="event-role-card">
                        <div class="event-role-head">
                            <span class="event-role-icon"><i data-lucide="laptop"></i></span>
                            <span class="tag-chip xp">+300 XP</span>
                        </div>
                        <h3 class="quest-title">AV &amp; Tech Desk Lead</h3>
                        <p class="quest-desc">Manage slide decks, HDMI switching, and live stream checks across two seminar halls.</p>
                        <div class="quest-tags">
                            <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> Seminar Block B</span>
                            <span class="tag-chip"><i data-lucide="clock" class="icon-xs"></i> 4 hrs shift</span>
                        </div>
                        <div class="quest-card-footer">
                            <span class="pay-amount">&#8377;1,500</span>
                            <button type="button" class="btn btn-primary btn-sm" onclick="showToast('Role Application Sent', 'You applied for AV & Tech Desk Lead.')">Apply Now</button>
                        </div>
                    </article>

                    <article class="event-role-card">
                        <div class="event-role-head">
                            <span class="event-role-icon"><i data-lucide="users"></i></span>
                            <span class="tag-chip xp">+250 XP</span>
                        </div>
                        <h3 class="quest-title">Festival Crew &amp; Logistics</h3>
                        <p class="quest-desc">Assist with artist hospitality, signage setup, and crowd guidance between main zones.</p>
                        <div class="quest-tags">
                            <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> Campus Quad</span>
                            <span class="tag-chip"><i data-lucide="clock" class="icon-xs"></i> 5 hrs shift</span>
                        </div>
                        <div class="quest-card-footer">
                            <span class="pay-amount">&#8377;1,200</span>
                            <button type="button" class="btn btn-primary btn-sm" onclick="showToast('Role Application Sent', 'You applied for Festival Crew & Logistics.')">Apply Now</button>
                        </div>
                    </article>

                    <article class="event-role-card">
                        <div class="event-role-head">
                            <span class="event-role-icon"><i data-lucide="clipboard-check"></i></span>
                            <span class="tag-chip xp">+250 XP</span>
                        </div>
                        <h3 class="quest-title">Registration &amp; Check-In Desk</h3>
                        <p class="quest-desc">Scan QR passes, distribute welcome kits, and answer attendee questions at the front gate.</p>
                        <div class="quest-tags">
                            <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> Main Gate Plaza</span>
                            <span class="tag-chip"><i data-lucide="clock" class="icon-xs"></i> 4 hrs shift</span>
                        </div>
                        <div class="quest-card-footer">
                            <span class="pay-amount">&#8377;1,200</span>
                            <button type="button" class="btn btn-primary btn-sm" onclick="showToast('Role Application Sent', 'You applied for Registration & Check-In Desk.')">Apply Now</button>
                        </div>
                    </article>
                </div>
            </div>

            <!-- ============================================================
                 VIEW 4: MY APPLICATIONS
                 ============================================================ -->
            <div class="app-view" id="view-applications">
                <header class="greeting-header">
                    <div>
                        <h1 class="greeting-title">My Applications</h1>
                        <p class="greeting-subtitle">Track every gig you applied to from submission through payout.</p>
                    </div>
                </header>

                <div class="apps-list">
                    <div class="app-row-card">
                        <div class="app-row-left">
                            <span class="app-row-icon"><i data-lucide="palette"></i></span>
                            <div>
                                <div class="app-row-title">Design 5-Slide Hackathon Pitch Deck</div>
                                <div class="app-row-meta">@ecell.campus &middot; Applied 2 hrs ago &middot; Remote</div>
                            </div>
                        </div>
                        <div class="app-row-right">
                            <strong>&#8377;650</strong>
                            <span class="status-pill status-shortlisted">Shortlisted</span>
                        </div>
                    </div>

                    <div class="app-row-card">
                        <div class="app-row-left">
                            <span class="app-row-icon"><i data-lucide="camera"></i></span>
                            <div>
                                <div class="app-row-title">Aarohan Fest Event Photography</div>
                                <div class="app-row-meta">@aarohan.fest &middot; Applied yesterday &middot; Open Amphitheatre</div>
                            </div>
                        </div>
                        <div class="app-row-right">
                            <strong>&#8377;2,500</strong>
                            <span class="status-pill status-review">Under Review</span>
                        </div>
                    </div>

                    <div class="app-row-card">
                        <div class="app-row-left">
                            <span class="app-row-icon"><i data-lucide="code-2"></i></span>
                            <div>
                                <div class="app-row-title">Debug JDBC Connection Pool Lab Task</div>
                                <div class="app-row-meta">@cs.dept &middot; Applied 3 days ago &middot; Remote</div>
                            </div>
                        </div>
                        <div class="app-row-right">
                            <strong>&#8377;450</strong>
                            <span class="status-pill status-accepted">Accepted</span>
                        </div>
                    </div>

                    <div class="app-row-card">
                        <div class="app-row-left">
                            <span class="app-row-icon"><i data-lucide="book-open"></i></span>
                            <div>
                                <div class="app-row-title">Catalog New Engineering Journals</div>
                                <div class="app-row-meta">@central.library &middot; Applied 4 days ago &middot; Library Wing 2</div>
                            </div>
                        </div>
                        <div class="app-row-right">
                            <strong>&#8377;350</strong>
                            <span class="status-pill status-applied">Applied</span>
                        </div>
                    </div>

                    <div class="app-row-card">
                        <div class="app-row-left">
                            <span class="app-row-icon"><i data-lucide="pen-line"></i></span>
                            <div>
                                <div class="app-row-title">Edit 3-Page Robotics Club Newsletter</div>
                                <div class="app-row-meta">@robotics.club &middot; Last week &middot; Remote</div>
                            </div>
                        </div>
                        <div class="app-row-right">
                            <strong>&#8377;500</strong>
                            <span class="status-pill status-completed">Completed</span>
                        </div>
                    </div>

                    <div class="app-row-card">
                        <div class="app-row-left">
                            <span class="app-row-icon"><i data-lucide="video"></i></span>
                            <div>
                                <div class="app-row-title">Cut 60s Teaser Reel for Drama Night</div>
                                <div class="app-row-meta">@natya.society &middot; 2 weeks ago &middot; Remote</div>
                            </div>
                        </div>
                        <div class="app-row-right">
                            <strong>&#8377;400</strong>
                            <span class="status-pill status-rejected">Rejected</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- ============================================================
                 VIEW 5: EARNINGS
                 ============================================================ -->
            <div class="app-view" id="view-earnings">
                <header class="greeting-header">
                    <div>
                        <h1 class="greeting-title">Earnings</h1>
                        <p class="greeting-subtitle">Your verified campus payouts, pending clearances, and transaction history.</p>
                    </div>
                </header>

                <section class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Total Earnings</span>
                            <span class="stat-icon-wrap emerald"><i data-lucide="wallet" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value">&#8377;${currentUser.totalEarned > 0 ? currentUser.totalEarned : '14,650'}</div>
                        <span class="stat-sub">Lifetime verified payouts</span>
                    </div>
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Pending Clearance</span>
                            <span class="stat-icon-wrap amber"><i data-lucide="clock" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value">&#8377;1,100</div>
                        <span class="stat-sub">2 gigs in review</span>
                    </div>
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Completed Payouts</span>
                            <span class="stat-icon-wrap"><i data-lucide="check-circle-2" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value">${currentUser.completedQuestsCount > 0 ? currentUser.completedQuestsCount : '12'}</div>
                        <span class="stat-sub">100% on-time release</span>
                    </div>
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">XP Earned</span>
                            <span class="stat-icon-wrap indigo"><i data-lucide="trophy" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value">${userXpTotal}</div>
                        <span class="stat-sub">Level 4 Campus Member</span>
                    </div>
                </section>

                <div class="panel-card">
                    <div class="section-head" style="margin-bottom:14px;">
                        <h2 class="section-title">Transaction History</h2>
                    </div>
                    <div class="table-scroll">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Gig / Event Role</th>
                                    <th>Organizer</th>
                                    <th>Date</th>
                                    <th>Amount</th>
                                    <th>Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td><strong>Tech Fest Stage Coordinator</strong></td>
                                    <td>@rohan.events</td>
                                    <td>Oct 18, 2026</td>
                                    <td><strong>&#8377;1,500</strong></td>
                                    <td><span class="status-pill status-completed">Completed</span></td>
                                </tr>
                                <tr>
                                    <td><strong>Robotics Club Newsletter Edit</strong></td>
                                    <td>@robotics.club</td>
                                    <td>Oct 14, 2026</td>
                                    <td><strong>&#8377;500</strong></td>
                                    <td><span class="status-pill status-completed">Completed</span></td>
                                </tr>
                                <tr>
                                    <td><strong>Hackathon Pitch Deck Redesign</strong></td>
                                    <td>@ecell.campus</td>
                                    <td>Oct 19, 2026</td>
                                    <td><strong>&#8377;650</strong></td>
                                    <td><span class="status-pill status-review">Pending</span></td>
                                </tr>
                                <tr>
                                    <td><strong>JDBC Lab Debugging Support</strong></td>
                                    <td>@cs.dept</td>
                                    <td>Oct 17, 2026</td>
                                    <td><strong>&#8377;450</strong></td>
                                    <td><span class="status-pill status-accepted">Processing</span></td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

        </main>
    </div>
</div>

<!-- Mobile Bottom Tab Bar (< 1024px) -->
<jsp:include page="/fragments/bottom-nav.jsp">
    <jsp:param name="page" value="home"/>
</jsp:include>

<!-- ============================================================
     MODALS (Preserved for Backend Servlet Integration)
     ============================================================ -->

<!-- 1. Quest Cleared! Modal -->
<div id="questClearedModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div class="quest-cleared-box">
        <div id="confettiLayer" class="confetti-layer" aria-hidden="true"></div>
        <h2 class="cleared-title"><i data-lucide="sparkles" class="icon-md" style="color:var(--primary);"></i> Quest Cleared</h2>
        <div id="qcMedalIcon" class="enamel-medal"><i data-lucide="trophy" class="icon-lg"></i></div>
        <div id="qcQuestTitle" class="cleared-quest-title">Tech Fest Stage Coordinator</div>
        <div id="qcVerifiedBy" class="cleared-verified">Verified by @rohan.events</div>
        <div class="cleared-rewards">
            <div class="cleared-reward-box">
                <span>XP EARNED</span>
                <div id="qcXp">+400 XP</div>
            </div>
            <div class="cleared-reward-box money">
                <span>PAYOUT</span>
                <div id="qcPayout">&#8377;500 added</div>
            </div>
        </div>
        <div class="cleared-passport-note">
            Stamp Added to Profile
            <small id="qcProgress">Level 4 Progress Updated</small>
        </div>
        <div class="cleared-actions">
            <a href="${pageContext.request.contextPath}/profile?handle=${currentUser.handle}" class="btn btn-primary btn-block">
                View My Profile
            </a>
            <button type="button" class="btn btn-outline btn-block" onclick="closeModal('questClearedModal')">
                Back to Marketplace
            </button>
        </div>
    </div>
</div>

<!-- 2. Flash Story Drop Modal -->
<div id="flashStoryModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div id="flashStoryCard" class="story-viewer-card">
        <div>
            <div class="story-progress-track">
                <div id="fsProgress" class="story-progress-fill"></div>
            </div>
            <div class="story-viewer-head">
                <div style="min-width:0;">
                    <div id="fsPoster" style="font-size:0.82rem;font-weight:700;color:#fff;"></div>
                    <div id="fsTime" class="story-viewer-time"></div>
                </div>
                <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('flashStoryModal')" style="background:rgba(255,255,255,0.2);color:#fff;">
                    <i data-lucide="x" class="icon-sm"></i>
                </button>
            </div>
        </div>
        <div class="story-viewer-body">
            <div id="fsIconWrap" class="story-viewer-icon-wrap"><i data-lucide="zap" class="icon-lg"></i></div>
            <h3 id="fsHeadline" class="story-viewer-headline"></h3>
            <p id="fsDetail" class="story-viewer-desc"></p>
            <div class="story-viewer-meta">
                <span id="fsPayout" class="story-viewer-chip"></span>
                <span id="fsLocation" class="story-viewer-chip"></span>
            </div>
        </div>
        <div>
            <button type="button" id="fsClaimBtn" class="btn btn-emerald btn-block" onclick="claimActiveFlash()">
                Claim Flash Quest
            </button>
        </div>
    </div>
</div>

<!-- 3. Squad Claim Modal -->
<div id="squadModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div class="modal-box">
        <div class="modal-header">
            <h3 class="modal-title"><i data-lucide="users" class="icon-sm"></i> Squad Claim</h3>
            <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('squadModal')">
                <i data-lucide="x" class="icon-sm"></i>
            </button>
        </div>
        <p id="squadQuestTitle" style="font-weight:700;margin:0 0 4px;"></p>
        <p id="squadSpotsInfo" class="section-sub" style="margin:0 0 14px;"></p>
        <form onsubmit="submitSquadClaim(event)">
            <div class="form-group">
                <label class="form-label" for="squadTagsInput">Tag friends to lock spots together (comma-separated)</label>
                <input type="text" id="squadTagsInput" class="form-control" placeholder="@riya.design" value="@riya.design">
            </div>
            <div style="display:flex;justify-content:flex-end;gap:8px;flex-wrap:wrap;">
                <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('squadModal')">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Lock Squad Spots</button>
            </div>
        </form>
    </div>
</div>

<!-- 4. 1-Tap Sample Proof Drop Modal -->
<div id="proofModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div class="modal-box">
        <div class="modal-header">
            <h3 class="modal-title"><i data-lucide="lock" class="icon-sm"></i> 1-Tap Sample Proof Drop</h3>
            <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('proofModal')">
                <i data-lucide="x" class="icon-sm"></i>
            </button>
        </div>
        <p style="font-size:0.84rem;color:var(--muted);margin:0 0 12px;">
            <strong id="proofQuestTitle" style="color:var(--ink);"></strong> requires the verified
            <span id="proofSkillTag" class="tag-chip locked" style="margin:0 3px;"></span> skill.
            Pick a completed sample from your profile to request quick approval:
        </p>
        <form onsubmit="submitProofDrop(event)">
            <div class="sample-picker">
                <c:forEach var="story" items="${currentUser.completedStories}" varStatus="st">
                    <c:if test="${st.index < 3}">
                        <c:set var="sampleIcon" value="${st.index == 0 ? 'palette' : (st.index == 1 ? 'calendar-days' : 'coffee')}"/>
                        <label class="sample-option ${st.index == 0 ? 'selected' : ''}" onclick="selectSampleOption(this)">
                            <input type="radio" name="sampleTitle" value="${story.title}" ${st.index == 0 ? 'checked' : ''} style="accent-color:#4055E8;">
                            <span class="sample-option-icon"><i data-lucide="${sampleIcon}" class="icon-sm"></i></span>
                            <div style="min-width:0;">
                                <div style="font-size:0.84rem;font-weight:700;color:var(--ink);">${story.title}</div>
                                <div style="font-size:0.72rem;color:var(--muted);">${story.categoryTag} &middot; &#8377;${story.payout} &middot; ${story.completedDate}</div>
                            </div>
                        </label>
                    </c:if>
                </c:forEach>
            </div>
            <div class="form-group">
                <label class="form-label" for="proofLinkInput">Optional Drive / Portfolio Link</label>
                <input type="text" id="proofLinkInput" class="form-control" placeholder="https://drive.google.com/...">
            </div>
            <div class="form-group">
                <label class="form-label" for="proofNoteInput">Quick 1-line note</label>
                <input type="text" id="proofNoteInput" class="form-control" placeholder="Free right now, can share draft in 20 mins.">
            </div>
            <div style="display:flex;justify-content:flex-end;gap:8px;flex-wrap:wrap;">
                <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('proofModal')">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Send Proof &amp; Request Approval</button>
            </div>
        </form>
    </div>
</div>

<!-- 5. Post a Gig Modal -->
<div id="postQuestModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div class="modal-box">
        <div class="modal-header">
            <h3 class="modal-title"><i data-lucide="plus-circle" class="icon-sm"></i> Post a Gig</h3>
            <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('postQuestModal')">
                <i data-lucide="x" class="icon-sm"></i>
            </button>
        </div>
        <form action="${pageContext.request.contextPath}/create-quest" method="post">
            <div class="form-group">
                <label class="form-label" for="pqTitle">Gig Title</label>
                <input type="text" id="pqTitle" name="title" class="form-control" placeholder="e.g., Design 5-Slide Hackathon Pitch Deck" required>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="pqType">Category</label>
                    <select id="pqType" name="type" class="form-control" onchange="syncPostQuestForm()">
                        <option value="DIGITAL">Digital Gig</option>
                        <option value="SHIFT">Campus Shift</option>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label" for="pqPayout">Payout (&#8377;)</label>
                    <input type="number" id="pqPayout" name="payout" class="form-control" value="400" min="50" step="50" required>
                </div>
            </div>
            <div class="form-group">
                <label class="form-label" for="pqDesc">Details</label>
                <textarea id="pqDesc" name="description" class="form-control" rows="2" placeholder="What needs to be done &amp; any quick context..."></textarea>
            </div>
            <div class="form-group">
                <label class="form-label" for="pqCoverUrl">Cover Image URL (optional)</label>
                <input type="url" id="pqCoverUrl" name="coverImageUrl" class="form-control" placeholder="https://images.unsplash.com/...">
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="pqTime">Time Window</label>
                    <input type="text" id="pqTime" name="timeWindow" class="form-control" placeholder="2.5 hrs / Due 5 PM">
                </div>
                <div class="form-group">
                    <label class="form-label" for="pqLoc">Location</label>
                    <input type="text" id="pqLoc" name="location" class="form-control" placeholder="Remote / Main Auditorium">
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="pqSpots">Spots Available</label>
                    <input type="number" id="pqSpots" name="totalSpots" class="form-control" value="1" min="1" max="10">
                </div>
                <div class="form-group" style="display:flex;align-items:flex-end;padding-bottom:10px;">
                    <label class="checkbox-row">
                        <input type="checkbox" id="pqSkillGated" name="skillGated" onchange="syncPostQuestForm()" checked style="accent-color:#4055E8;">
                        Skill-Gate this Gig
                    </label>
                </div>
            </div>
            <div class="form-group" id="pqSkillWrap">
                <label class="form-label" for="pqSkill">Required Skill Tag</label>
                <select id="pqSkill" name="requiredSkill" class="form-control">
                    <option value="PPT Design">PPT Design</option>
                    <option value="Java Debug">Java Debug</option>
                    <option value="Notes &amp; Writing">Notes &amp; Writing</option>
                    <option value="Event Crew">Event Crew</option>
                    <option value="Reel Editing">Reel Editing</option>
                </select>
            </div>
            <div class="form-group" id="pqSquadWrap" style="display:none;">
                <label class="checkbox-row">
                    <input type="checkbox" name="squadAllowed" checked style="accent-color:#4055E8;">
                    Allow Squad Claim (Tag Friends)
                </label>
            </div>
            <div style="display:flex;justify-content:flex-end;gap:8px;margin-top:12px;flex-wrap:wrap;">
                <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('postQuestModal')">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Publish Gig</button>
            </div>
        </form>
    </div>
</div>

<script>window.SIDEQUEST_CTX = '${pageContext.request.contextPath}';</script>
<script src="${pageContext.request.contextPath}/assets/js/sidequest.js"></script>
<c:if test="${param.posted == '1'}">
    <script>
        window.addEventListener('DOMContentLoaded', () => {
            showToast('Gig Published', 'Your new gig is now live at the top of the marketplace feed.');
        });
    </script>
</c:if>
</body>
</html>
