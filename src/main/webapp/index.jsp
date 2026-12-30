<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SideQuest &mdash; Campus Micro-Gigs Marketplace</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Cdefs%3E%3ClinearGradient id='bg' x1='0' y1='0' x2='1' y2='1'%3E%3Cstop offset='0%25' stop-color='%234055E8'/%3E%3Cstop offset='100%25' stop-color='%2306B6D4'/%3E%3C/linearGradient%3E%3ClinearGradient id='bolt' x1='16' y1='5.5' x2='16' y2='26.5' gradientUnits='userSpaceOnUse'%3E%3Cstop offset='0%25' stop-color='%23FFFFFF'/%3E%3Cstop offset='100%25' stop-color='%23A5F3FC'/%3E%3C/linearGradient%3E%3C/defs%3E%3Crect width='32' height='32' rx='8' fill='url(%23bg)'/%3E%3Cpath d='M17.2 5.5L8.2 17.5H15.2L14.2 26.5L23.8 14.5H16.8L17.2 5.5Z' fill='url(%23bolt)'/%3E%3C/svg%3E">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/sidequest.css?v=6">
    <script src="https://unpkg.com/lucide@latest"></script>
</head>
<body>

<c:set var="userXpTotal" value="${currentUser.totalEarned}"/>
<c:set var="userXpCap" value="${userXpTotal >= 2800 ? userXpTotal + 500 : 2800}"/>
<c:set var="userXpPercent" value="${(userXpTotal * 100) / userXpCap}"/>
<c:set var="isLeadMode" value="${sessionScope.workspaceMode == 'lead'}"/>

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
            <div class="app-view ${!isLeadMode ? 'active' : ''}" id="view-home">

                <!-- Greeting Header (Clean, No Redundant Buttons) -->
                <header class="greeting-header">
                    <div>
                        <h1 class="greeting-title">${not empty greeting ? greeting : 'Good evening'}, ${not empty firstName ? firstName : (not empty userFirstName ? userFirstName : currentUser.handle)}</h1>
                        <p class="greeting-subtitle">Collaborate with peers, join hackathon squads, and earn campus points.</p>
                    </div>
                </header>

                <!-- Featured Events 3-Slide Carousel (Pure Dot Navigation, Single Sleek CTA) -->
                <section class="featured-banner featured-carousel" id="featuredCarousel" aria-label="Featured campus opportunities">
                    <div class="featured-slides-viewport">
                        <!-- Slide 1 -->
                        <div class="featured-slide active" data-slide-index="0">
                            <div class="featured-banner-content">
                                <div class="featured-banner-copy">
                                    <span class="featured-badge">
                                        <i data-lucide="sparkles" class="icon-xs"></i>
                                        Event Crew Call
                                    </span>
                                    <h2 class="featured-title">Aarohan Annual Tech &amp; Culture Fest</h2>
                                    <p class="featured-desc">Join the student crew for backstage ops, live photography, check-in desks, and AV support.</p>
                                    <div class="featured-meta">
                                        <span class="featured-meta-item"><i data-lucide="calendar" class="icon-xs"></i> Oct 24 &ndash; 26</span>
                                        <span class="featured-meta-item"><i data-lucide="map-pin" class="icon-xs"></i> Main Auditorium</span>
                                        <span class="featured-meta-item stipend"><i data-lucide="award" class="icon-xs"></i> +350 pts</span>
                                    </div>
                                </div>
                                <div class="featured-actions">
                                    <button type="button" class="btn btn-banner-solid" onclick="switchAppView('events')">
                                        Claim Crew Role &rarr;
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- Slide 2 -->
                        <div class="featured-slide" data-slide-index="1">
                            <div class="featured-banner-content">
                                <div class="featured-banner-copy">
                                    <span class="featured-badge">
                                        <i data-lucide="users" class="icon-xs"></i>
                                        Squad Finder &middot; Open Team
                                    </span>
                                    <h2 class="featured-title">Inter-College 24h Hackathon</h2>
                                    <p class="featured-desc">Campus AI Transit Tracker is actively recruiting builders for backend, UI/UX, and frontend tracks.</p>
                                    <div class="featured-meta">
                                        <span class="featured-meta-item"><i data-lucide="calendar" class="icon-xs"></i> Nov 8 &ndash; 9</span>
                                        <span class="featured-meta-item"><i data-lucide="map-pin" class="icon-xs"></i> CS Lab Block</span>
                                        <span class="featured-meta-item stipend"><i data-lucide="user-plus" class="icon-xs"></i> Need 2 Members &middot; 2/4</span>
                                    </div>
                                </div>
                                <div class="featured-actions">
                                    <button type="button" class="btn btn-banner-solid" onclick="switchAppView('squads')">
                                        Join Squad &rarr;
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- Slide 3 -->
                        <div class="featured-slide" data-slide-index="2">
                            <div class="featured-banner-content">
                                <div class="featured-banner-copy">
                                    <span class="featured-badge">
                                        <i data-lucide="mic-2" class="icon-xs"></i>
                                        Club Lead Callout
                                    </span>
                                    <h2 class="featured-title">E-Cell Startup Pitch Day</h2>
                                    <p class="featured-desc">Run founder check-ins, slide cues, AV switching, and live Q&amp;A ops with campus judges.</p>
                                    <div class="featured-meta">
                                        <span class="featured-meta-item"><i data-lucide="calendar" class="icon-xs"></i> Nov 15</span>
                                        <span class="featured-meta-item"><i data-lucide="map-pin" class="icon-xs"></i> Seminar Hall</span>
                                        <span class="featured-meta-item stipend"><i data-lucide="award" class="icon-xs"></i> +300 pts</span>
                                    </div>
                                </div>
                                <div class="featured-actions">
                                    <button type="button" class="btn btn-banner-solid" onclick="switchAppView('events')">
                                        Claim Crew Role &rarr;
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="carousel-dots" role="tablist" aria-label="Featured event slides">
                        <button type="button" class="carousel-dot active" aria-label="Slide 1" data-dot-index="0" onclick="goToCarouselSlide(0)"></button>
                        <button type="button" class="carousel-dot" aria-label="Slide 2" data-dot-index="1" onclick="goToCarouselSlide(1)"></button>
                        <button type="button" class="carousel-dot" aria-label="Slide 3" data-dot-index="2" onclick="goToCarouselSlide(2)"></button>
                    </div>
                </section>

                <!-- Category Filter Pills -->
                <section class="category-strip-wrap" aria-label="Browse by category">
                    <div class="category-pills" role="tablist">
                        <button type="button" class="cat-pill active" data-cat="all" onclick="selectCategoryPill(this)">
                            <i data-lucide="layout-grid" class="icon-xs"></i> All
                        </button>
                        <button type="button" class="cat-pill" data-cat="tech" onclick="selectCategoryPill(this)">
                            <i data-lucide="code-2" class="icon-xs"></i> Tech &amp; Dev
                        </button>
                        <button type="button" class="cat-pill" data-cat="design" onclick="selectCategoryPill(this)">
                            <i data-lucide="palette" class="icon-xs"></i> Design &amp; Media
                        </button>
                        <button type="button" class="cat-pill" data-cat="event" onclick="selectCategoryPill(this)">
                            <i data-lucide="calendar-days" class="icon-xs"></i> Events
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
                                        <span class="flash-price-chip">+${drop.payout >= 300 ? 180 : 120} &#10022;</span>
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
                            <c:if test="${!isClaimed && !isPending}">
                            <c:set var="hasSkill" value="${currentUser.hasSkill(q.requiredSkill)}"/>
                            <c:set var="unlocked" value="${!q.skillGated || (hasSkill && !testWithoutSkill)}"/>
                            <c:set var="xpValue" value="${q.payout >= 500 ? 250 : (q.payout >= 300 ? 180 : 120)}"/>
                            <c:set var="lowerTitle" value="${fn:toLowerCase(q.title)}"/>
                            <c:set var="isPeerAssist" value="${!q.shift && (fn:contains(lowerTitle, 'notes') || fn:contains(lowerTitle, 'journal') || fn:contains(lowerTitle, 'java') || fn:contains(lowerTitle, 'jdbc') || fn:contains(lowerTitle, 'ppt') || fn:contains(lowerTitle, 'slide'))}"/>
                            <c:set var="cardVariant" value="${q.squadClaimAllowed ? 'variant-squad' : (q.shift ? 'variant-crew' : (isPeerAssist ? 'variant-peer' : ''))}"/>
                            <c:set var="coverIcon" value="${fn:contains(lowerTitle, 'ppt') || fn:contains(lowerTitle, 'slide') || fn:contains(lowerTitle, 'design') || fn:contains(lowerTitle, 'notes') || fn:contains(lowerTitle, 'journal') ? 'book-open' : (fn:contains(lowerTitle, 'java') || fn:contains(lowerTitle, 'jdbc') || fn:contains(lowerTitle, 'bug') || fn:contains(lowerTitle, 'code') ? 'code-2' : (fn:contains(lowerTitle, 'library') || fn:contains(lowerTitle, 'book') ? 'book-open' : (fn:contains(lowerTitle, 'lab') ? 'flask-conical' : (fn:contains(lowerTitle, 'caf') || fn:contains(lowerTitle, 'brew') ? 'coffee' : (fn:contains(lowerTitle, 'reel') || fn:contains(lowerTitle, 'camera') ? 'camera' : (q.shift ? 'mic-2' : 'sparkles'))))))}"/>
                            <c:set var="coverTheme" value="${q.shift ? 'shift-theme' : (isPeerAssist ? 'peer-pastel-theme' : (fn:contains(lowerTitle, 'caf') ? 'amber-theme' : ''))}"/>
                            <c:set var="orgInitials" value="${fn:toUpperCase(fn:substring(fn:replace(q.postedByHandle, '@', ''), 0, 2))}"/>

                            <article class="quest-card ${cardVariant}"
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
                                            <img src="${fn:startsWith(q.coverImageUrl, 'http') ? q.coverImageUrl : pageContext.request.contextPath.concat(q.coverImageUrl)}" alt="${fn:escapeXml(q.title)}" loading="lazy">
                                        </c:when>
                                        <c:otherwise>
                                            <div class="quest-cover-placeholder ${coverTheme}">
                                                <div class="quest-cover-icon-box">
                                                    <i data-lucide="${coverIcon}" class="icon-lg"></i>
                                                </div>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                    <span class="quest-cover-category ${q.shift ? 'shift' : (isPeerAssist ? 'peer' : '')}">
                                        <i data-lucide="${q.squadClaimAllowed ? 'users' : (q.shift ? 'mic-2' : (isPeerAssist ? 'book-open' : 'sparkles'))}"></i>
                                        ${q.squadClaimAllowed ? 'Squad Team-Up' : (q.shift ? 'Event Crew' : (isPeerAssist ? 'Peer Assistance' : q.categoryLabel))}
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
                                        <span class="tag-chip ${q.shift ? 'venue-bold' : ''}"><i data-lucide="map-pin" class="icon-xs"></i> ${q.location}</span>
                                        <c:if test="${q.squadClaimAllowed}">
                                            <span class="mini-avatar-stack" aria-hidden="true">
                                                <span class="mini-av">RM</span>
                                                <span class="mini-av">AJ</span>
                                            </span>
                                        </c:if>
                                        <c:choose>
                                            <c:when test="${q.skillGated && unlocked}">
                                                <span class="tag-chip ok js-skill-badge"><i data-lucide="check-circle-2" class="icon-xs"></i> ${q.requiredSkill}</span>
                                            </c:when>
                                            <c:when test="${q.skillGated && !unlocked}">
                                                <span class="tag-chip locked js-skill-badge"><i data-lucide="lock" class="icon-xs"></i> Need ${q.requiredSkill}</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="tag-chip ok"><i data-lucide="zap" class="icon-xs"></i> Instant Claim</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>

                                    <div class="quest-card-footer">
                                        <div class="pay-stack">
                                            <span class="aura-reward-amount">+${xpValue} pts</span>
                                            <span class="pay-unit js-spots">
                                                <c:choose>
                                                    <c:when test="${q.totalSpots > 1}">
                                                        <strong>${q.totalSpots - q.spotsLeft}/${q.totalSpots}</strong> joined &middot; ${q.spotsLeft} open
                                                    </c:when>
                                                    <c:when test="${q.spotsLeft > 0}">
                                                        <strong>Perk:</strong> &#8377;${q.payout} stipend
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
                            </c:if>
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
                    <c:if test="${not empty currentUser and currentUser.lead}">
                        <button type="button" class="btn btn-primary" onclick="openModal('postQuestModal'); syncPostQuestForm();">
                            <i data-lucide="plus" class="icon-sm"></i> Post a Gig
                        </button>
                    </c:if>
                </header>

                <div class="explore-filters-wrap" id="exploreFiltersWrap">
                    <button type="button"
                            class="filter-toggle-btn"
                            id="exploreFilterToggleBtn"
                            aria-expanded="false"
                            aria-controls="exploreFilterBar"
                            onclick="toggleExploreFilters()">
                        <span class="filter-toggle-left">
                            <i data-lucide="sliders-horizontal" class="icon-sm"></i>
                            <span>Filter &amp; Sort</span>
                        </span>
                        <i data-lucide="chevron-down" class="icon-sm filter-toggle-chevron"></i>
                    </button>
                    <div class="filter-bar" id="exploreFilterBar">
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
                            <span class="tag-chip xp">+350 pts</span>
                        </div>
                        <h3 class="quest-title">Stage Management Crew</h3>
                        <p class="quest-desc">Coordinate backstage cues, mic handoffs, and speaker transitions for the Main Auditorium keynote sessions.</p>
                        <div class="quest-tags">
                            <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> Main Auditorium</span>
                            <span class="tag-chip"><i data-lucide="clock" class="icon-xs"></i> 6 hrs shift</span>
                        </div>
                        <div class="quest-card-footer">
                            <span class="aura-reward-amount">+350 pts</span>
                            <button type="button" class="btn btn-primary btn-sm" onclick="showToast('Crew Role Claimed', 'You joined Backstage &amp; Stage Ops at Aarohan Fest.')">Claim Role</button>
                        </div>
                    </article>

                    <article class="event-role-card">
                        <div class="event-role-head">
                            <span class="event-role-icon"><i data-lucide="camera"></i></span>
                            <span class="tag-chip venue-bold">Live Photography</span>
                        </div>
                        <h3 class="quest-title">Event Photography &amp; Reels</h3>
                        <p class="quest-desc">Capture highlight photos and 3 vertical reels during evening concerts and award ceremonies.</p>
                        <div class="quest-tags">
                            <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> Open Amphitheatre</span>
                            <span class="tag-chip"><i data-lucide="clock" class="icon-xs"></i> 5 hrs shift</span>
                        </div>
                        <div class="quest-card-footer">
                            <span class="aura-reward-amount">+400 pts</span>
                            <button type="button" class="btn btn-primary btn-sm" onclick="showToast('Crew Role Claimed', 'You joined Event Photography &amp; Reels.')">Claim Role</button>
                        </div>
                    </article>

                    <article class="event-role-card">
                        <div class="event-role-head">
                            <span class="event-role-icon"><i data-lucide="laptop"></i></span>
                            <span class="tag-chip venue-bold">AV Tech Desk</span>
                        </div>
                        <h3 class="quest-title">AV &amp; Tech Desk Lead</h3>
                        <p class="quest-desc">Manage slide decks, HDMI switching, and live stream checks across two seminar halls.</p>
                        <div class="quest-tags">
                            <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> Seminar Block B</span>
                            <span class="tag-chip"><i data-lucide="clock" class="icon-xs"></i> 4 hrs shift</span>
                        </div>
                        <div class="quest-card-footer">
                            <span class="aura-reward-amount">+300 pts</span>
                            <button type="button" class="btn btn-primary btn-sm" onclick="showToast('Crew Role Claimed', 'You joined AV &amp; Tech Desk Lead.')">Claim Role</button>
                        </div>
                    </article>

                    <article class="event-role-card">
                        <div class="event-role-head">
                            <span class="event-role-icon"><i data-lucide="users"></i></span>
                            <span class="tag-chip venue-bold">Festival Ops</span>
                        </div>
                        <h3 class="quest-title">Festival Crew &amp; Logistics</h3>
                        <p class="quest-desc">Assist with artist hospitality, signage setup, and crowd guidance between main zones.</p>
                        <div class="quest-tags">
                            <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> Campus Quad</span>
                            <span class="tag-chip"><i data-lucide="clock" class="icon-xs"></i> 5 hrs shift</span>
                        </div>
                        <div class="quest-card-footer">
                            <span class="aura-reward-amount">+250 pts</span>
                            <button type="button" class="btn btn-primary btn-sm" onclick="showToast('Crew Role Claimed', 'You joined Festival Crew &amp; Logistics.')">Claim Role</button>
                        </div>
                    </article>

                    <article class="event-role-card">
                        <div class="event-role-head">
                            <span class="event-role-icon"><i data-lucide="clipboard-check"></i></span>
                            <span class="tag-chip venue-bold">Check-In Desk</span>
                        </div>
                        <h3 class="quest-title">Registration &amp; Check-In Desk</h3>
                        <p class="quest-desc">Scan QR passes, distribute welcome kits, and answer attendee questions at the front gate.</p>
                        <div class="quest-tags">
                            <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> Main Gate Plaza</span>
                            <span class="tag-chip"><i data-lucide="clock" class="icon-xs"></i> 4 hrs shift</span>
                        </div>
                        <div class="quest-card-footer">
                            <span class="aura-reward-amount">+250 pts</span>
                            <button type="button" class="btn btn-primary btn-sm" onclick="showToast('Crew Role Claimed', 'You joined Registration &amp; Check-In Desk.')">Claim Role</button>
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
                    <c:if test="${not empty myApplications}">
                        <c:forEach var="app" items="${myApplications}">
                            <c:set var="appStatus" value="${applicationStatusMap[app.id]}"/>
                            <c:set var="appPayoutSt" value="${applicationPayoutMap[app.id]}"/>
                            <c:set var="isAppCompleted" value="${appStatus == 'COMPLETED' || applicationVerifiedMap[app.id]}"/>
                            <c:set var="isAppProofSent" value="${appStatus == 'PROOF_SENT'}"/>
                            <c:set var="isAppWaitlisted" value="${appStatus == 'WAITLISTED'}"/>
                            <c:set var="isAppSpotsFilled" value="${appStatus == 'SPOTS_FILLED' || appStatus == 'REJECTED'}"/>
                            <c:set var="isAppDisputed" value="${appStatus == 'DISPUTED'}"/>
                            <c:set var="isAppInProgress" value="${!isAppCompleted && !isAppProofSent && !isAppWaitlisted && !isAppSpotsFilled && !isAppDisputed}"/>
                            <c:set var="statusClass" value="${isAppCompleted ? 'status-completed' : (isAppDisputed ? 'status-rejected' : 'status-review')}"/>
                            <c:set var="statusLabel" value="${isAppCompleted ? 'Completed' : (isAppDisputed ? 'Disputed' : (isAppProofSent ? 'Proof Sent' : (isAppSpotsFilled ? 'Spots Filled' : (isAppWaitlisted ? 'Waitlisted' : 'In Progress'))))}"/>
                            <div class="app-row-card app-row-card-pin" id="appCard-${app.id}" data-quest-id="${app.id}">
                                <div class="app-row-main">
                                    <div class="app-row-left">
                                        <span class="app-row-icon"><i data-lucide="${app.shift ? 'calendar-days' : 'sparkles'}"></i></span>
                                        <div>
                                            <div class="app-row-title">${app.title}</div>
                                            <div class="app-row-meta">${app.postedByHandle} &middot; ${app.location}</div>
                                        </div>
                                    </div>
                                    <div class="app-row-right">
                                        <strong>&#8377;${app.payout}</strong>
                                        <span class="status-pill ${statusClass} js-app-status">${statusLabel}</span>
                                    </div>
                                </div>

                                <c:choose>
                                    <c:when test="${isAppInProgress}">
                                        <form class="pin-verify-bar js-pin-form" onsubmit="verifyQuestPin(event, '${app.id}')">
                                            <c:if test="${app.payout > 0}">
                                                <div class="pin-safety-note">
                                                    <i data-lucide="shield-alert" class="icon-xs"></i>
                                                    <span>Only enter the 4-digit PIN after cash or UPI is received.</span>
                                                </div>
                                            </c:if>
                                            <div class="pin-verify-copy">
                                                <i data-lucide="key-round" class="icon-xs"></i>
                                                <span>Enter 4-Digit Hand-Off PIN from <strong>${app.postedByHandle}</strong> to complete:</span>
                                            </div>
                                            <div class="pin-verify-controls">
                                                <input type="text"
                                                       name="pin"
                                                       class="pin-input"
                                                       inputmode="numeric"
                                                       pattern="\d{4}"
                                                       maxlength="4"
                                                       placeholder="____"
                                                       aria-label="4-digit completion PIN"
                                                       required>
                                                <button type="submit" class="btn btn-primary btn-sm pin-verify-btn">
                                                    <i data-lucide="check" class="icon-xs"></i> Verify
                                                </button>
                                            </div>
                                            <div class="pin-missing-row" style="display:flex;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap;">
                                                <button type="button" class="pin-missing-link" onclick="reportMissingPin('${app.id}')">
                                                    Organizer didn&rsquo;t share PIN?
                                                </button>
                                                <button type="button"
                                                        class="btn btn-outline btn-sm"
                                                        data-quest-id="${app.id}"
                                                        data-quest-title="${fn:escapeXml(app.title)}"
                                                        data-peer-handle="${fn:escapeXml(currentUser.handle)}"
                                                        data-other-handle="${fn:escapeXml(app.postedByHandle)}"
                                                        onclick="openQuestChatModal(this)">
                                                    <i data-lucide="message-circle" class="icon-xs"></i> Message Lead
                                                </button>
                                            </div>
                                            <div class="pin-error-msg js-pin-error" role="alert"></div>
                                        </form>
                                    </c:when>
                                    <c:when test="${isAppDisputed}">
                                        <div class="app-payout-bar js-payout-bar">
                                            <span class="payout-pill payout-pill-disputed">
                                                <i data-lucide="alert-triangle" class="icon-xs"></i> Disputed &middot; PIN Not Provided
                                            </span>
                                        </div>
                                    </c:when>
                                    <c:when test="${isAppProofSent}">
                                        <div class="app-payout-bar js-payout-bar">
                                            <span class="payout-pill payout-pill-pending">
                                                <i data-lucide="clock" class="icon-xs"></i> Proof submitted &mdash; waiting for organizer approval.
                                            </span>
                                        </div>
                                    </c:when>
                                    <c:when test="${isAppSpotsFilled}">
                                        <div class="app-payout-bar js-payout-bar">
                                            <span class="payout-pill payout-pill-pending">
                                                <i data-lucide="info" class="icon-xs"></i> Spots filled for this quest &mdash; check out similar open gigs!
                                            </span>
                                        </div>
                                    </c:when>
                                    <c:when test="${isAppWaitlisted}">
                                        <div class="app-payout-bar js-payout-bar">
                                            <span class="payout-pill payout-pill-pending">
                                                <i data-lucide="clock" class="icon-xs"></i> Waitlisted &mdash; we&rsquo;ll update you if a spot opens.
                                            </span>
                                        </div>
                                    </c:when>
                                    <c:when test="${isAppCompleted && app.payout > 0}">
                                        <c:set var="appPayRef" value="${applicationPayoutRefMap[app.id]}"/>
                                        <div class="app-payout-bar js-payout-bar">
                                            <c:choose>
                                                <c:when test="${appPayoutSt == 'PAID'}">
                                                    <span class="payout-pill payout-pill-paid">
                                                        <i data-lucide="badge-check" class="icon-xs"></i> Paid (Cash/UPI)
                                                    </span>
                                                </c:when>
                                                <c:when test="${appPayoutSt == 'DISPUTED'}">
                                                    <span class="payout-pill payout-pill-disputed">
                                                        <i data-lucide="alert-triangle" class="icon-xs"></i> Payout Disputed
                                                    </span>
                                                </c:when>
                                                <c:when test="${appPayoutSt == 'PAYMENT_CLAIMED'}">
                                                    <div class="payout-confirm-wrap">
                                                        <span class="payout-pill payout-pill-pending">
                                                            <i data-lucide="clock" class="icon-xs"></i>
                                                            Organizer marked sent<c:if test="${not empty appPayRef}"> &middot; Ref: ${appPayRef}</c:if>
                                                        </span>
                                                        <div class="payout-confirm-actions">
                                                            <button type="button" class="btn btn-emerald btn-sm" onclick="confirmQuestPayout('${app.id}', true)">
                                                                &#10003; Received
                                                            </button>
                                                            <button type="button" class="btn btn-danger-outline btn-sm" onclick="confirmQuestPayout('${app.id}', false)">
                                                                ! Not Received
                                                            </button>
                                                        </div>
                                                    </div>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="payout-pill payout-pill-pending">
                                                        <i data-lucide="clock" class="icon-xs"></i> Pending Cash/UPI (direct from organizer)
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </c:when>
                                </c:choose>
                            </div>
                        </c:forEach>
                    </c:if>

                    <c:if test="${empty myApplications}">
                        <div class="panel-card" style="text-align:center;padding:40px 24px;">
                            <div style="width:44px;height:44px;margin:0 auto 12px;border-radius:12px;background:var(--surface-muted,#F1F5F9);display:flex;align-items:center;justify-content:center;color:var(--ink-secondary);">
                                <i data-lucide="file-text" class="icon-md"></i>
                            </div>
                            <div style="font-weight:700;color:var(--ink);font-size:1rem;margin-bottom:6px;">You haven't applied to any quests yet.</div>
                            <div style="font-size:0.86rem;color:var(--ink-secondary);margin-bottom:16px;">Explore verified campus gigs, shifts, and hackathon roles to get started.</div>
                            <button type="button" class="btn btn-primary btn-sm" onclick="switchAppView('home')">Browse Quests</button>
                        </div>
                    </c:if>
                </div>
            </div>

            <!-- ============================================================
                 VIEW 5: EARNINGS
                 ============================================================ -->
            <div class="app-view" id="view-earnings">
                <header class="greeting-header">
                    <div>
                        <h1 class="greeting-title">Rank &amp; Points</h1>
                        <p class="greeting-subtitle">Track your campus rank, verified contributions, and peer stamps.</p>
                    </div>
                </header>

                <c:set var="userRankTier" value="${currentUser.rank}"/>
                <section class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Total Points</span>
                            <span class="stat-icon-wrap emerald"><i data-lucide="award" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value"><fmt:formatNumber value="${currentUser.totalEarned}"/> pts</div>
                        <span class="stat-sub">Rank ${userRankTier} Tier</span>
                    </div>
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Pending Cash/UPI</span>
                            <span class="stat-icon-wrap amber"><i data-lucide="clock" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value" id="earningsPendingVal">&#8377;<fmt:formatNumber value="${pendingPayoutTotal}"/></div>
                        <span class="stat-sub" id="earningsPendingSub">${pendingPayoutCount > 0 ? pendingPayoutCount : 0} ${pendingPayoutCount == 1 ? 'gig' : 'gigs'} pending payment</span>
                    </div>
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Completed Payouts</span>
                            <span class="stat-icon-wrap"><i data-lucide="check-circle-2" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value">${currentUser.completedQuestsCount}</div>
                        <span class="stat-sub">${currentUser.completedQuestsCount > 0 ? '100% on-time release' : 'No completed quests yet'}</span>
                    </div>
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Verified Stamps</span>
                            <span class="stat-icon-wrap indigo"><i data-lucide="shield-check" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value">${currentUser.unlockedStampsCount}</div>
                        <span class="stat-sub">${currentUser.unlockedStampsCount == 1 ? '1 campus seal earned' : (currentUser.unlockedStampsCount > 0 ? 'Campus seals earned' : 'Complete quests to unlock')}</span>
                    </div>
                </section>

                <div class="panel-card">
                    <div class="section-head" style="margin-bottom:14px;">
                        <h2 class="section-title">Transaction History</h2>
                    </div>
                    <c:choose>
                        <c:when test="${not empty myCompletedApplications}">
                            <div class="table-scroll">
                                <table class="data-table">
                                    <thead>
                                        <tr>
                                            <th>Gig / Event Role</th>
                                            <th>Organizer</th>
                                            <th>Date</th>
                                            <th>Amount</th>
                                            <th>Payout Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="cq" items="${myCompletedApplications}">
                                            <c:set var="cqPay" value="${applicationPayoutMap[cq.id]}"/>
                                            <tr>
                                                <td><strong>${cq.title}</strong></td>
                                                <td>${cq.postedByHandle}</td>
                                                <td>Just now</td>
                                                <td><strong>&#8377;${cq.payout}</strong></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${cqPay == 'PAID'}">
                                                            <span class="status-pill status-completed">Paid</span>
                                                        </c:when>
                                                        <c:when test="${cqPay == 'DISPUTED'}">
                                                            <span class="status-pill status-rejected">Payout Disputed</span>
                                                        </c:when>
                                                        <c:when test="${cqPay == 'PAYMENT_CLAIMED'}">
                                                            <span class="status-pill status-review">Waiting Confirmation</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="status-pill status-review">Pending Cash/UPI</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div style="text-align:center;padding:32px 16px;">
                                <div style="font-weight:600;color:var(--ink);margin-bottom:4px;">No transactions yet.</div>
                                <div style="font-size:0.86rem;color:var(--ink-secondary);">Complete a quest via 4-digit PIN verification to earn points and perks.</div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- ============================================================
                 VIEW 6: SQUAD FINDER (Hackathons & Competitions)
                 ============================================================ -->
            <div class="app-view" id="view-squads">
                <header class="greeting-header">
                    <div>
                        <h1 class="greeting-title">Squad Finder</h1>
                        <p class="greeting-subtitle">Team up for upcoming hackathons, pitch days, and campus competitions.</p>
                    </div>
                    <button type="button" class="btn btn-outline" onclick="switchAppView('communities')">
                        <i data-lucide="globe" class="icon-sm"></i>
                        Communities
                    </button>
                </header>

                <div class="squad-grid" id="squadGrid">
                    <c:forEach var="sq" items="${squadRequests}">
                        <c:set var="isSqLead" value="${sq.isLead(currentUser.handle)}"/>
                        <c:set var="isSqMember" value="${sq.isMember(currentUser.handle)}"/>
                        <c:set var="isSqPending" value="${sq.hasPendingRequest(currentUser.handle)}"/>
                        <c:set var="pendingCnt" value="${sq.pendingRequestsCount}"/>

                        <article class="squad-card is-interactive"
                                 id="squadCard-${sq.id}"
                                 data-squad-id="${sq.id}"
                                 data-squad-title="${sq.title}"
                                 data-competition="${sq.competitionName}"
                                 data-desc="${sq.description}"
                                 data-lead="${sq.leadHandle}"
                                 data-deadline="${sq.deadlineLabel}"
                                 data-location="${sq.location}"
                                 data-members="${sq.currentMembers}"
                                 data-max="${sq.maxMembers}"
                                 data-spots="${sq.spotsNeeded}"
                                 data-full="${sq.full}"
                                 data-is-lead="${isSqLead}"
                                 data-is-member="${isSqMember}"
                                 data-is-pending="${isSqPending}"
                                 data-skills="<c:forEach var='sk' items='${sq.neededSkills}' varStatus='skst'>${sk}${!skst.last ? ',' : ''}</c:forEach>"
                                 onclick="handleSquadCardClick(event, '${sq.id}')">
                            <div class="squad-card-head">
                                <span class="tag-chip ok"><i data-lucide="trophy" class="icon-xs"></i> ${sq.competitionName}</span>
                                <span class="squad-count-pill js-squad-count" id="squadCount-${sq.id}">
                                    <i data-lucide="users" class="icon-xs"></i>
                                    <span class="js-squad-members">${sq.currentMembers}</span> / ${sq.maxMembers} Members
                                </span>
                            </div>

                            <div>
                                <h3 class="quest-title">${sq.title}</h3>
                                <p class="quest-desc" style="margin-top:6px;">${sq.description}</p>
                            </div>

                            <div class="squad-meta-row">
                                <span class="mini-avatar-stack" aria-hidden="true">
                                    <span class="mini-av">${fn:toUpperCase(fn:substring(fn:replace(sq.leadHandle, '@', ''), 0, 2))}</span>
                                    <span class="mini-av">RK</span>
                                    <span class="mini-av alt">+${sq.spotsNeeded}</span>
                                </span>
                                <span class="squad-meta-item"><i data-lucide="user" class="icon-xs"></i> Lead: <strong>${sq.leadHandle}</strong></span>
                                <span class="squad-meta-item"><i data-lucide="calendar" class="icon-xs"></i> ${sq.deadlineLabel}</span>
                                <span class="squad-meta-item"><i data-lucide="map-pin" class="icon-xs"></i> ${sq.location}</span>
                            </div>

                            <div class="squad-skills-wrap">
                                <span class="squad-skills-label">Need</span>
                                <div class="quest-tags">
                                    <c:forEach var="skill" items="${sq.neededSkills}">
                                        <span class="tag-chip skill-need">${skill}</span>
                                    </c:forEach>
                                </div>
                            </div>

                            <div class="quest-card-footer">
                                <span class="pay-unit js-squad-spots" id="squadSpots-${sq.id}">
                                    <c:choose>
                                        <c:when test="${sq.full}">
                                            <strong>Squad Full</strong>
                                        </c:when>
                                        <c:otherwise>
                                            <strong>${sq.spotsNeeded}</strong> ${sq.spotsNeeded == 1 ? 'spot' : 'spots'} open
                                        </c:otherwise>
                                    </c:choose>
                                </span>

                                <div class="quest-footer-actions">
                                    <c:choose>
                                        <c:when test="${isSqLead}">
                                            <button type="button"
                                                    class="btn btn-primary btn-sm js-manage-btn"
                                                    id="manageBtn-${sq.id}"
                                                    onclick="openManageSquadModal('${sq.id}')">
                                                <i data-lucide="clipboard-list" class="icon-xs"></i>
                                                Manage Requests
                                                <span class="btn-count-pill js-pending-count" id="pendingBadge-${sq.id}">${pendingCnt}</span>
                                            </button>
                                        </c:when>
                                        <c:when test="${isSqMember}">
                                            <button type="button" class="btn btn-claimed btn-sm" disabled>
                                                <i data-lucide="check-circle-2" class="icon-xs"></i> Joined
                                            </button>
                                        </c:when>
                                        <c:when test="${isSqPending}">
                                            <button type="button" class="btn btn-pending btn-sm" disabled>
                                                <i data-lucide="clock" class="icon-xs"></i> Request Sent
                                            </button>
                                        </c:when>
                                        <c:when test="${sq.full}">
                                            <button type="button" class="btn btn-outline btn-sm" disabled>Squad Full</button>
                                        </c:when>
                                        <c:otherwise>
                                            <button type="button"
                                                    class="btn btn-primary btn-sm js-join-squad-btn"
                                                    id="joinSquadBtn-${sq.id}"
                                                    onclick="event.stopPropagation(); openSquadPreviewModal('${sq.id}', true)">
                                                <i data-lucide="user-plus" class="icon-xs"></i> Request to Join
                                            </button>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>

                            <!-- Server-rendered applicant data for Manage Requests modal -->
                            <div class="squad-req-data" id="squadData-${sq.id}" hidden>
                                <c:forEach var="jr" items="${sq.joinRequests}">
                                    <div class="js-req-item"
                                         data-req-id="${jr.id}"
                                         data-handle="${jr.applicantHandle}"
                                         data-name="${jr.applicantName}"
                                         data-initials="${jr.avatarInitials}"
                                         data-xp="${jr.xp}"
                                         data-status="${jr.status}"
                                         data-note="${jr.note}"
                                         data-skills="<c:forEach var='s' items='${jr.skills}' varStatus='st'>${s}${!st.last ? ',' : ''}</c:forEach>"></div>
                                </c:forEach>
                            </div>
                        </article>
                    </c:forEach>
                </div>
            </div>

            <!-- ============================================================
                 VIEW 7: INTEREST COMMUNITIES
                 ============================================================ -->
            <div class="app-view" id="view-communities">
                <header class="greeting-header">
                    <div>
                        <h1 class="greeting-title">Interest Communities</h1>
                        <p class="greeting-subtitle">Jump straight into your joined circles or discover more campus groups.</p>
                    </div>
                    <button type="button" class="btn btn-outline btn-sm" onclick="switchAppView('squads')">
                        <i data-lucide="users" class="icon-xs"></i>
                        Squad Finder
                    </button>
                </header>

                <c:set var="nonJoinedCount" value="0"/>
                <c:forEach var="cItem" items="${communities}">
                    <c:if test="${!cItem.isJoined(currentUser.handle)}">
                        <c:set var="nonJoinedCount" value="${nonJoinedCount + 1}"/>
                    </c:if>
                </c:forEach>
                <!-- Joined Communities Strip (Compact Above-the-Fold Row) -->
                <div class="comm-joined-section">
                    <div class="comm-section-head">
                        <span class="comm-section-label">Your Joined Circles</span>
                        <button type="button"
                                class="comm-discover-toggle"
                                id="commDiscoverToggleBtn"
                                aria-expanded="false"
                                aria-controls="commDiscoverWrap"
                                style="${nonJoinedCount == 0 ? 'display:none;' : ''}"
                                onclick="toggleDiscoverCommunities()">
                            <span id="commDiscoverToggleText">+ Discover More Communities (${nonJoinedCount})</span>
                        </button>
                    </div>

                    <div class="comm-joined-strip" id="commJoinedGrid">
                        <c:forEach var="comm" items="${communities}" varStatus="cst">
                            <c:set var="isJoined" value="${comm.isJoined(currentUser.handle)}"/>
                            <c:if test="${isJoined}">
                                <article class="community-card is-joined-tab ${cst.index == 0 ? 'active-circle' : ''}"
                                         id="commCard-${comm.id}"
                                         data-comm-id="${comm.id}"
                                         data-comm-name="${comm.name}"
                                         data-comm-focus="${comm.focus}"
                                         data-comm-icon="${comm.iconName}"
                                         data-joined="true"
                                         onclick="selectCommunity('${comm.id}')">
                                    <div class="community-head">
                                        <span class="event-role-icon comm-tab-icon"><i data-lucide="${comm.iconName}"></i></span>
                                        <span class="community-members js-comm-count" id="commCount-${comm.id}">
                                            <i data-lucide="users" class="icon-xs"></i>
                                            <span class="js-comm-num">${comm.memberCount}</span><span class="comm-members-word"> members</span>
                                        </span>
                                    </div>
                                    <div class="comm-tab-copy">
                                        <h3 class="quest-title">${comm.name}</h3>
                                        <p class="quest-desc comm-desc-text" style="margin-top:4px;">${comm.focus}</p>
                                    </div>
                                    <div class="community-card-meta">
                                        <span class="comm-msg-count" id="commMsgCount-${comm.id}">
                                            <i data-lucide="message-square" class="icon-xs"></i>
                                            <span class="js-comm-msg-num">${comm.messageCount}</span><span class="comm-msgs-word"> messages</span>
                                        </span>
                                    </div>
                                    <div class="community-footer">
                                        <button type="button"
                                                class="btn btn-claimed btn-sm btn-block js-comm-btn"
                                                id="commBtn-${comm.id}"
                                                data-joined="true"
                                                onclick="event.stopPropagation(); toggleCommunity('${comm.id}')">
                                            <i data-lucide="check-circle-2" class="icon-xs"></i>
                                            <span>Joined</span>
                                        </button>
                                    </div>

                                    <!-- Server-rendered predefined messages for this community -->
                                    <div class="comm-messages-data" id="commData-${comm.id}" hidden>
                                        <c:forEach var="msg" items="${comm.messages}">
                                            <div class="js-comm-msg"
                                                 data-msg-id="${msg.id}"
                                                 data-sender-name="${msg.senderName}"
                                                 data-sender-handle="${msg.senderHandle}"
                                                 data-initials="${msg.avatarInitials}"
                                                 data-time="${msg.timestamp}"
                                                 data-text="${msg.text}"></div>
                                        </c:forEach>
                                    </div>
                                </article>
                            </c:if>
                        </c:forEach>
                    </div>
                </div>

                <!-- Live Community Discussion Feed (Directly Below Joined Strip) -->
                <section class="panel-card community-chat-panel" id="communityChatPanel" aria-label="Community discussion feed">
                    <div class="comm-chat-header">
                        <div class="comm-chat-title-wrap">
                            <span class="event-role-icon" id="commChatIcon"><i data-lucide="code-2"></i></span>
                            <div>
                                <h2 class="section-title" id="commChatTitle">Tech &amp; Dev</h2>
                                <p class="section-sub" id="commChatFocus">Java backends, frontend builds, debugging sprints, and lab projects.</p>
                            </div>
                        </div>
                        <span class="tag-chip ok" id="commChatCountBadge">Live Circle Chat</span>
                    </div>

                    <div class="comm-chat-feed" id="commChatFeed"></div>

                    <form class="comm-chat-form" onsubmit="sendCommunityMessage(event)">
                        <input type="text"
                               id="commChatInput"
                               class="form-control comm-chat-input"
                               placeholder="Share an update, question, or project link..."
                               maxlength="400"
                               autocomplete="off">
                        <button type="submit" class="btn btn-primary btn-sm comm-chat-send-btn">
                            <i data-lucide="send" class="icon-xs"></i>
                            <span>Send</span>
                        </button>
                    </form>
                </section>

                <!-- Collapsible Non-Joined Communities Discovery Section -->
                <div class="comm-discover-wrap" id="commDiscoverWrap">
                    <div class="comm-section-label" style="margin-bottom:8px;">Discover More Communities</div>
                    <div class="community-grid" id="commDiscoverGrid">
                        <c:forEach var="comm" items="${communities}">
                            <c:set var="isJoined" value="${comm.isJoined(currentUser.handle)}"/>
                            <c:if test="${!isJoined}">
                                <article class="community-card"
                                         id="commCard-${comm.id}"
                                         data-comm-id="${comm.id}"
                                         data-comm-name="${comm.name}"
                                         data-comm-focus="${comm.focus}"
                                         data-comm-icon="${comm.iconName}"
                                         data-joined="false"
                                         onclick="selectCommunity('${comm.id}')">
                                    <div class="community-head">
                                        <span class="event-role-icon comm-tab-icon"><i data-lucide="${comm.iconName}"></i></span>
                                        <span class="community-members js-comm-count" id="commCount-${comm.id}">
                                            <i data-lucide="users" class="icon-xs"></i>
                                            <span class="js-comm-num">${comm.memberCount}</span><span class="comm-members-word"> members</span>
                                        </span>
                                    </div>
                                    <div class="comm-tab-copy">
                                        <h3 class="quest-title">${comm.name}</h3>
                                        <p class="quest-desc comm-desc-text" style="margin-top:4px;">${comm.focus}</p>
                                    </div>
                                    <div class="community-card-meta">
                                        <span class="comm-msg-count" id="commMsgCount-${comm.id}">
                                            <i data-lucide="message-square" class="icon-xs"></i>
                                            <span class="js-comm-msg-num">${comm.messageCount}</span><span class="comm-msgs-word"> messages</span>
                                        </span>
                                    </div>
                                    <div class="community-footer">
                                        <button type="button"
                                                class="btn btn-primary btn-sm btn-block js-comm-btn"
                                                id="commBtn-${comm.id}"
                                                data-joined="false"
                                                onclick="event.stopPropagation(); toggleCommunity('${comm.id}')">
                                            <i data-lucide="plus" class="icon-xs"></i>
                                            <span>Join</span>
                                        </button>
                                    </div>

                                    <!-- Server-rendered predefined messages for this community -->
                                    <div class="comm-messages-data" id="commData-${comm.id}" hidden>
                                        <c:forEach var="msg" items="${comm.messages}">
                                            <div class="js-comm-msg"
                                                 data-msg-id="${msg.id}"
                                                 data-sender-name="${msg.senderName}"
                                                 data-sender-handle="${msg.senderHandle}"
                                                 data-initials="${msg.avatarInitials}"
                                                 data-time="${msg.timestamp}"
                                                 data-text="${msg.text}"></div>
                                        </c:forEach>
                                    </div>
                                </article>
                            </c:if>
                        </c:forEach>
                    </div>
                </div>
            </div>

            <!-- ============================================================
                 VIEW 8: ORGANIZER CONSOLE (Club & Lead Mode)
                 ============================================================ -->
            <div class="app-view ${isLeadMode ? 'active' : ''}" id="view-organizer">
                <header class="greeting-header">
                    <div>
                        <h1 class="greeting-title">Manage Posts &amp; Applicants</h1>
                        <p class="greeting-subtitle">Review incoming peer applications, manage club events, and coordinate campus crews.</p>
                    </div>
                    <button type="button"
                            class="btn btn-primary"
                            id="orgPostNewGigBtn"
                            ${organizerHasDispute ? 'disabled title="Resolve disputed payout before posting a new gig"' : ''}
                            onclick="openModal('postQuestModal'); syncPostQuestForm();">
                        <i data-lucide="plus-circle" class="icon-sm"></i> Post a Quest
                    </button>
                </header>

                <c:if test="${organizerHasDispute}">
                    <div class="dispute-banner" role="alert">
                        <i data-lucide="alert-triangle" class="icon-sm"></i>
                        <span><strong>Payout Disputed:</strong> Posting new gigs is temporarily disabled until disputed payouts are resolved.</span>
                    </div>
                </c:if>

                <c:set var="totalOrgApplicants" value="${not empty myPostedApplicantsTotal ? myPostedApplicantsTotal : 0}"/>
                <c:set var="totalOrgOpen" value="${not empty myPostedOpenSpotsTotal ? myPostedOpenSpotsTotal : 0}"/>

                <section class="stats-grid" style="margin-bottom:20px;">
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Active Posts</span>
                            <span class="stat-icon-wrap"><i data-lucide="clipboard-list" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value">${fn:length(myPostedQuests)}</div>
                        <span class="stat-sub">Quests posted by you</span>
                    </div>
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Total Applicants</span>
                            <span class="stat-icon-wrap emerald"><i data-lucide="users" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value">${totalOrgApplicants}</div>
                        <span class="stat-sub">Ready for review</span>
                    </div>
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Open Spots</span>
                            <span class="stat-icon-wrap amber"><i data-lucide="user-plus" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value">${totalOrgOpen}</div>
                        <span class="stat-sub">Across all listings</span>
                    </div>
                    <div class="stat-card">
                        <div class="stat-top">
                            <span class="stat-label">Squad Requests</span>
                            <span class="stat-icon-wrap indigo"><i data-lucide="shield" class="icon-sm"></i></span>
                        </div>
                        <div class="stat-value">${not empty squadRequests ? fn:length(squadRequests) : 4}</div>
                        <span class="stat-sub">Pending team reviews</span>
                    </div>
                </section>

                <section>
                    <div class="section-head" style="margin-bottom:14px;">
                        <div>
                            <h2 class="section-title">Posted Quests &amp; Events</h2>
                            <p class="section-sub">Switch to Squad Requests in the sidebar to approve hackathon teammates.</p>
                        </div>
                        <button type="button" class="btn btn-outline btn-sm" onclick="switchAppView('squads')">
                            <i data-lucide="users" class="icon-xs"></i> Squad Requests
                        </button>
                    </div>

                    <div class="quest-grid">
                        <c:forEach var="oq" items="${myPostedQuests}">
                            <c:set var="oqApplicants" value="${fn:length(oq.claimedByHandles)}"/>
                            <c:set var="oqXp" value="${oq.payout >= 800 ? 400 : (oq.payout >= 500 ? 350 : (oq.payout >= 300 ? 250 : 180))}"/>
                            <article class="quest-card" id="orgQuestCard-${oq.id}">
                                <div class="quest-card-body" style="padding:18px;">
                                    <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;margin-bottom:10px;flex-wrap:wrap;">
                                        <span class="tag-chip ${oq.shift ? 'venue-bold' : 'ok'}">${oq.shift ? 'Event Shift' : 'Campus Quest'}</span>
                                        <div style="display:inline-flex;align-items:center;gap:6px;flex-wrap:wrap;">
                                            <c:if test="${oq.filled}">
                                                <span class="tag-chip locked js-org-filled-badge">FILLED</span>
                                            </c:if>
                                            <c:if test="${questDisputedMap[oq.id]}">
                                                <span class="payout-pill payout-pill-disputed js-card-dispute-tag"><i data-lucide="alert-triangle" class="icon-xs"></i> Payout Disputed</span>
                                            </c:if>
                                            <span class="tag-chip">${oq.postedByHandle}</span>
                                        </div>
                                    </div>
                                    <h3 class="quest-title" style="margin-bottom:6px;">${oq.title}</h3>
                                    <p class="quest-desc" style="margin-bottom:12px;">${oq.description}</p>
                                    <div class="quest-tags" style="margin-bottom:14px;">
                                        <span class="tag-chip"><i data-lucide="map-pin" class="icon-xs"></i> ${oq.location}</span>
                                        <span class="tag-chip"><i data-lucide="users" class="icon-xs"></i> ${oqApplicants} ${oqApplicants == 1 ? 'applicant' : 'applicants'}</span>
                                        <span class="tag-chip"><i data-lucide="award" class="icon-xs"></i> +${oqXp} pts</span>
                                    </div>
                                    <div class="quest-card-footer">
                                        <div class="pay-stack">
                                            <span class="aura-reward-amount">${oqApplicants} ${oqApplicants == 1 ? 'Applicant' : 'Applicants'}</span>
                                            <span class="pay-unit js-org-spots-label">${oq.filled ? '<strong>FILLED</strong>' : '<strong>'.concat(oq.spotsLeft).concat('</strong> ').concat(oq.spotsLeft == 1 ? 'spot' : 'spots').concat(' open')}</span>
                                        </div>
                                        <div class="quest-footer-actions">
                                            <button type="button"
                                                    class="btn btn-primary btn-sm"
                                                    data-quest-id="${oq.id}"
                                                    data-title="${fn:escapeXml(oq.title)}"
                                                    data-posted-by="${oq.postedByHandle}"
                                                    data-total-spots="${oq.totalSpots}"
                                                    data-spots-left="${oq.spotsLeft}"
                                                    data-applicant-count="${oqApplicants}"
                                                    data-applicant-details="${fn:escapeXml(questApplicantDetailsMap[oq.id])}"
                                                    data-applicants="<c:forEach var='h' items='${oq.claimedByHandles}' varStatus='st'>${h}${!st.last ? ',' : ''}</c:forEach>"
                                                    data-applicant-statuses="<c:forEach var='h' items='${oq.claimedByHandles}' varStatus='st'>${h}:${oq.getApplicationStatus(h)}${!st.last ? ',' : ''}</c:forEach>"
                                                    data-applicant-pins="${not empty questApplicantPinsMap[oq.id] ? questApplicantPinsMap[oq.id] : ''}"
                                                    data-applicant-payouts="${not empty questApplicantPayoutsMap[oq.id] ? questApplicantPayoutsMap[oq.id] : ''}"
                                                    data-applicant-refs="${not empty questApplicantRefsMap[oq.id] ? questApplicantRefsMap[oq.id] : ''}"
                                                    data-payout="${oq.payout}"
                                                    onclick="openQuestApplicantsModal(this)">
                                                <i data-lucide="eye" class="icon-xs"></i> View Applicants / Review
                                            </button>
                                        </div>
                                    </div>
                                </div>
                            </article>
                        </c:forEach>
                        <c:if test="${empty myPostedQuests}">
                            <div class="empty-state visible" style="grid-column:1 / -1;">
                                <div class="empty-state-icon"><i data-lucide="clipboard-list" class="icon-md"></i></div>
                                <div style="font-weight:700;color:var(--ink);margin-bottom:4px;">No quests posted yet</div>
                                <div style="font-size:0.86rem;">Click <strong>Post a Quest</strong> to publish your first campus gig or event shift.</div>
                            </div>
                        </c:if>
                    </div>
                </section>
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
        <div id="qcQuestTitle" class="cleared-quest-title">Quest Completed</div>
        <div id="qcVerifiedBy" class="cleared-verified">Verified by Organizer</div>
        <div class="cleared-rewards">
            <div class="cleared-reward-box">
                <span>POINTS EARNED</span>
                <div id="qcXp">+250 pts</div>
            </div>
            <div class="cleared-reward-box money">
                <span>SECONDARY PERK</span>
                <div id="qcPayout">Perk: &#8377;300 stipend</div>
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
            <div class="flash-urgency-box" id="fsUrgencyBox">
                <div class="flash-urgency-head">
                    <span id="fsUrgencyLabel">Time remaining</span>
                    <span id="fsUrgencyTime"></span>
                </div>
                <div class="flash-urgency-track">
                    <div id="fsUrgencyFill" class="flash-urgency-fill"></div>
                </div>
            </div>
        </div>
        <div>
            <button type="button" id="fsClaimBtn" class="btn btn-emerald btn-block" onclick="claimActiveFlash()">
                Claim Flash Drop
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
                <input type="text" id="squadTagsInput" class="form-control" placeholder="@handle1, @handle2">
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
            <h3 class="modal-title"><i data-lucide="plus-circle" class="icon-sm"></i> Post a Quest (Club Lead / Organizer)</h3>
            <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('postQuestModal')">
                <i data-lucide="x" class="icon-sm"></i>
            </button>
        </div>
        <form action="${pageContext.request.contextPath}/create-quest" method="post" enctype="multipart/form-data" onsubmit="return formatQuestTimeWindow()">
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
                    <label class="form-label" for="pqPayout">Optional Perk Stipend (&#8377;)</label>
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
            <div class="form-group">
                <label class="form-label" for="pqCoverFile">Or Upload Cover Image from Device (optional)</label>
                <input type="file" id="pqCoverFile" name="coverFile" accept="image/*" class="form-control">
            </div>
            <div class="form-group">
                <label class="form-label" for="pqDay">Schedule / Time Window</label>
                <input type="hidden" id="pqTime" name="timeWindow" value="">
                <div class="form-row" style="grid-template-columns: 1.2fr 1fr 1fr; gap: 10px;">
                    <select id="pqDay" class="form-control" onchange="previewQuestTimeWindow()" aria-label="Day">
                        <option value="Today">Today</option>
                        <option value="Tomorrow">Tomorrow</option>
                        <option value="Mon">Mon</option>
                        <option value="Tue">Tue</option>
                        <option value="Wed">Wed</option>
                        <option value="Thu">Thu</option>
                        <option value="Fri">Fri</option>
                        <option value="Sat" selected>Sat</option>
                        <option value="Sun">Sun</option>
                        <option value="Flexible">Flexible</option>
                    </select>
                    <input type="time" id="pqStartTime" class="form-control" value="09:00" onchange="previewQuestTimeWindow()" aria-label="Start time">
                    <input type="time" id="pqEndTime" class="form-control" value="15:00" onchange="previewQuestTimeWindow()" aria-label="End time">
                </div>
                <div id="pqTimePreview" style="font-size:0.74rem;color:var(--muted);margin-top:4px;">Sat &bull; 9:00 AM - 3:00 PM</div>
            </div>
            <div class="form-group">
                <label class="form-label" for="pqLoc">Location</label>
                <input type="text" id="pqLoc" name="location" class="form-control" placeholder="Remote / Main Auditorium">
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
                <button type="submit" class="btn btn-primary btn-sm">Publish Quest</button>
            </div>
        </form>
    </div>
</div>

<!-- 6. Manage Squad Join Requests Modal -->
<div id="manageSquadModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div class="modal-box">
        <div class="modal-header">
            <h3 class="modal-title"><i data-lucide="users" class="icon-sm"></i> Manage Requests</h3>
            <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('manageSquadModal')">
                <i data-lucide="x" class="icon-sm"></i>
            </button>
        </div>
        <div class="manage-squad-meta">
            <div id="manageSquadTitle" style="font-weight:700;color:var(--ink);"></div>
            <div id="manageSquadMembers" class="section-sub"></div>
        </div>
        <div id="manageSquadList" class="applicant-list"></div>
        <div style="display:flex;justify-content:flex-end;margin-top:14px;">
            <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('manageSquadModal')">Done</button>
        </div>
    </div>
</div>

<!-- 6b. Squad Quick-Preview & Pitch Note Modal -->
<div id="squadPreviewModal" class="modal-backdrop" role="dialog" aria-modal="true" aria-labelledby="spModalTitle">
    <div class="modal-box squad-preview-box">
        <div class="modal-header">
            <div style="display:flex;align-items:center;gap:8px;min-width:0;">
                <span class="tag-chip ok" id="spCompetition">Hackathon</span>
                <span class="squad-count-pill" id="spMemberCount"><i data-lucide="users" class="icon-xs"></i> 2 / 4 Members</span>
            </div>
            <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('squadPreviewModal')">
                <i data-lucide="x" class="icon-sm"></i>
            </button>
        </div>

        <h3 id="spModalTitle" class="squad-preview-title">Squad Title</h3>
        <p id="spDescription" class="squad-preview-desc"></p>

        <div class="squad-preview-meta">
            <span class="mini-avatar-stack" id="spAvatarStack" aria-hidden="true"></span>
            <span class="squad-meta-item"><i data-lucide="user" class="icon-xs"></i> Lead: <strong id="spLead"></strong></span>
            <span class="squad-meta-item"><i data-lucide="calendar" class="icon-xs"></i> <span id="spDeadline"></span></span>
            <span class="squad-meta-item"><i data-lucide="map-pin" class="icon-xs"></i> <span id="spLocation"></span></span>
        </div>

        <div class="squad-preview-skills">
            <span class="squad-skills-label">Open Roles / Skills Needed</span>
            <div class="quest-tags" id="spSkillsList"></div>
        </div>

        <form id="spJoinForm" class="squad-pitch-form" onsubmit="submitSquadJoinWithPitch(event)">
            <div class="form-group" id="spPitchGroup" style="margin-bottom:12px;">
                <label class="form-label" for="spPitchNote">Pitch Note <span style="font-weight:400;color:var(--muted);">(optional, 1-line)</span></label>
                <input type="text"
                       id="spPitchNote"
                       class="form-control"
                       maxlength="160"
                       placeholder="e.g., I know Java Servlets + JSP, free this weekend">
            </div>
            <div id="spActionFooter" class="squad-preview-actions">
                <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('squadPreviewModal')">Close</button>
                <button type="submit" class="btn btn-primary btn-sm" id="spSubmitBtn">
                    <i data-lucide="user-plus" class="icon-xs"></i> Request to Join
                </button>
            </div>
        </form>
    </div>
</div>

<!-- 7. Organizer: View Quest Applicants Modal -->
<div id="questApplicantsModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div class="modal-box" style="max-width:520px;">
        <div class="modal-header">
            <h2 class="modal-title" style="display:flex;align-items:center;gap:8px;">
                <i data-lucide="users" class="icon-md" style="color:var(--primary);"></i>
                <span id="qaModalTitle">Quest Applicants</span>
            </h2>
            <button type="button" class="modal-close" aria-label="Close modal" onclick="closeModal('questApplicantsModal')">
                <i data-lucide="x" class="icon-md"></i>
            </button>
        </div>
        <div class="manage-squad-meta">
            <div id="qaModalSub" class="section-sub"></div>
        </div>
        <div id="qaModalList" class="applicant-list"></div>
        <div style="display:flex;justify-content:flex-end;margin-top:14px;">
            <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('questApplicantsModal')">Done</button>
        </div>
    </div>
</div>

<!-- 8. Personal Lead <-> Peer Quest Chat Modal -->
<div id="questChatModal" class="modal-backdrop" role="dialog" aria-modal="true" aria-labelledby="qcChatTitle">
    <div class="modal-box quest-chat-modal-box">
        <div class="modal-header">
            <div style="min-width:0;">
                <h2 class="modal-title" style="display:flex;align-items:center;gap:8px;">
                    <i data-lucide="message-circle" class="icon-md" style="color:var(--primary);"></i>
                    <span id="qcChatTitle">Quest Chat</span>
                </h2>
                <div id="qcChatSub" class="section-sub" style="margin-top:2px;">Direct conversation</div>
            </div>
            <button type="button" class="modal-close" aria-label="Close chat" onclick="closeModal('questChatModal')">
                <i data-lucide="x" class="icon-md"></i>
            </button>
        </div>
        <div id="qcChatFeed" class="quest-chat-feed" role="log" aria-live="polite"></div>
        <form class="quest-chat-form" onsubmit="sendQuestChatMessage(event)">
            <input type="text"
                   id="qcChatInput"
                   class="form-control"
                   placeholder="Write a message..."
                   maxlength="1000"
                   autocomplete="off"
                   required>
            <button type="submit" class="btn btn-primary btn-sm" id="qcChatSendBtn">
                <i data-lucide="send" class="icon-xs"></i> Send
            </button>
        </form>
    </div>
</div>

<script>window.SIDEQUEST_CTX = '${pageContext.request.contextPath}';</script>
<script src="${pageContext.request.contextPath}/assets/js/sidequest.js?v=5"></script>
<c:if test="${initialView == 'gigs'}">
    <script>
        window.addEventListener('DOMContentLoaded', () => {
            if (typeof switchAppView === 'function') {
                switchAppView('explore');
            }
        });
    </script>
</c:if>
<c:if test="${param.posted == '1'}">
    <script>
        window.addEventListener('DOMContentLoaded', () => {
            showToast('Gig Published', 'Your new gig is now live at the top of the marketplace feed.');
        });
    </script>
</c:if>
<c:if test="${not empty param.postError}">
    <script>
        window.addEventListener('DOMContentLoaded', () => {
            const messages = {
                leadOnly: 'Only Club & Lead accounts can post new quests.',
                disputed: 'Resolve disputed payouts before posting a new quest.',
                titleRequired: 'Please enter a gig title before publishing.',
                coverType: 'Cover image must be a valid JPG, PNG, WebP, or GIF file.',
                coverSize: 'Cover image is too large (max 10 MB).',
                coverUpload: 'Could not read the uploaded cover image. Please try again.',
                coverStorage: 'Could not save the cover image on the server.',
                server: 'Could not save your quest due to a server or database error.'
            };
            const params = new URLSearchParams(window.location.search);
            const code = params.get('postError') || '';
            const detail = params.get('postErrorMsg') || '';
            showToast('Could Not Post Gig', detail || messages[code] || 'Please check your input and try again.', 'warning');
        });
    </script>
</c:if>
</body>
</html>
