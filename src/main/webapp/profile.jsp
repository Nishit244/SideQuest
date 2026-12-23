<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile &mdash; ${profile.handle} &middot; SideQuest</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/sidequest.css">
    <script src="https://unpkg.com/lucide@latest"></script>
</head>
<body>

<c:set var="xpTotal" value="${profile.totalEarned}"/>
<c:set var="xpCap" value="${xpTotal >= 2800 ? xpTotal + 500 : 2800}"/>
<c:set var="xpPercent" value="${(xpTotal * 100) / xpCap}"/>

<div class="app-shell">
    <jsp:include page="/fragments/sidebar.jsp">
        <jsp:param name="page" value="profile"/>
    </jsp:include>

    <div class="app-main">
        <jsp:include page="/fragments/navbar.jsp">
            <jsp:param name="page" value="profile"/>
        </jsp:include>

        <main class="content-wrap">

            <!-- Header & Peer Switcher -->
            <header class="greeting-header">
                <div>
                    <h1 class="greeting-title">My Profile</h1>
                    <p class="greeting-subtitle">Verified stamps, XP progress, skills, and completed campus work.</p>
                </div>
                <div class="peer-strip">
                    <c:forEach var="peer" items="${allProfiles}">
                        <a href="${pageContext.request.contextPath}/profile?handle=${peer.handle}"
                           class="peer-chip ${peer.handle == profile.handle ? 'active' : ''}">
                            <span class="avatar-circle sm" style="width:22px;height:22px;font-size:0.6rem;">${peer.avatarInitials}</span>
                            <span>${peer.handle}</span>
                        </a>
                    </c:forEach>
                </div>
            </header>

            <!-- Profile Hero Card -->
            <section class="profile-hero-card">
                <div class="profile-hero-top">
                    <span class="avatar-circle lg">${profile.avatarInitials}</span>

                    <div class="profile-info">
                        <div class="profile-name-row">
                            <h2 class="profile-name">${profile.displayName}</h2>
                            <span class="handle-pill">${profile.handle}</span>
                        </div>
                        <div class="profile-meta">${profile.department} &middot; ${profile.campus}</div>

                        <div class="profile-xp-box">
                            <div class="mini-xp-labels" style="margin-bottom:6px;">
                                <strong>Level 4 &bull; Verified Member</strong>
                                <span>${xpTotal} / ${xpCap} XP</span>
                            </div>
                            <div class="xp-track lg" role="progressbar" aria-valuenow="${xpPercent}" aria-valuemin="0" aria-valuemax="100">
                                <div class="xp-fill" style="width: ${xpPercent > 100 ? 100 : xpPercent}%;"></div>
                            </div>
                        </div>
                    </div>

                    <div class="stats-grid" style="grid-template-columns:repeat(3, minmax(96px, 1fr));gap:10px;width:auto;">
                        <div class="stat-card" style="padding:12px 14px;text-align:center;">
                            <div class="stat-value" style="font-size:1.25rem;">${profile.completedQuestsCount}</div>
                            <div class="stat-label" style="font-size:0.72rem;">Completed</div>
                        </div>
                        <div class="stat-card" style="padding:12px 14px;text-align:center;">
                            <div class="stat-value" style="font-size:1.25rem;color:var(--emerald);">&#8377;${profile.totalEarned}</div>
                            <div class="stat-label" style="font-size:0.72rem;">Earned</div>
                        </div>
                        <div class="stat-card" style="padding:12px 14px;text-align:center;">
                            <div class="stat-value" style="font-size:1.25rem;">4.9</div>
                            <div class="stat-label" style="font-size:0.72rem;">Rating</div>
                        </div>
                    </div>
                </div>

                <p style="margin:0;font-size:0.9rem;color:var(--ink-secondary);line-height:1.55;">${profile.bio}</p>

                <c:choose>
                    <c:when test="${isOwnProfile}">
                        <div class="status-switcher">
                            <button type="button"
                                    class="status-pill-btn ${fn:contains(profile.liveStatus, 'Free after 2 PM') ? 'active' : ''}"
                                    onclick="updateLiveStatus(this, 'Free after 2 PM')">
                                <span class="status-dot"></span> Free after 2 PM
                            </button>
                            <button type="button"
                                    class="status-pill-btn ${fn:contains(profile.liveStatus, 'Weekend Shifts') ? 'active' : ''}"
                                    onclick="updateLiveStatus(this, 'Weekend Shifts')">
                                <span class="status-dot amber"></span> Weekend Shifts
                            </button>
                            <button type="button"
                                    class="status-pill-btn ${fn:contains(profile.liveStatus, 'In Lectures') ? 'active' : ''}"
                                    onclick="updateLiveStatus(this, 'In Lectures')">
                                <span class="status-dot rose"></span> In Lectures
                            </button>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div>
                            <span class="status-pill status-accepted">
                                ${fn:replace(fn:replace(fn:replace(profile.liveStatus, '🟢 ', ''), '⚡ ', ''), '🔴 ', '')}
                            </span>
                        </div>
                    </c:otherwise>
                </c:choose>
            </section>

            <!-- Minimalist Verified Stamps Grid -->
            <section class="panel-card">
                <div class="section-head">
                    <div>
                        <h2 class="section-title"><i data-lucide="award" class="icon-sm" style="color:var(--primary);"></i> Verified Stamps</h2>
                        <p class="section-sub">Minimalist metallic badges unlocked by completing campus gigs</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/home" class="btn btn-outline btn-sm">
                        Browse Gigs
                    </a>
                </div>

                <div class="stamps-grid">
                    <c:forEach var="vouch" items="${profile.vouchHighlights}" varStatus="vs">
                        <c:set var="stampVariant" value="${vs.index % 2 == 0 ? '' : 'emerald'}"/>
                        <c:set var="stampIcon" value="${vs.index % 6 == 0 ? 'trophy' : (vs.index % 6 == 1 ? 'zap' : (vs.index % 6 == 2 ? 'code-2' : (vs.index % 6 == 3 ? 'book-open' : (vs.index % 6 == 4 ? 'flask-conical' : 'award'))))}"/>
                        <div class="stamp-card">
                            <div class="stamp-badge ${stampVariant}">
                                <div class="stamp-badge-inner">
                                    <i data-lucide="${stampIcon}" class="icon-lg"></i>
                                </div>
                                <span class="stamp-count-chip">${vouch.vouchCount}x</span>
                            </div>
                            <div class="stamp-title">${vouch.title}</div>
                            <div class="stamp-sub">${vouch.vouchCount}x verified</div>
                        </div>
                    </c:forEach>

                    <div class="stamp-card">
                        <div class="stamp-badge locked">
                            <div class="stamp-badge-inner">
                                <i data-lucide="lock" class="icon-md"></i>
                            </div>
                            <span class="stamp-count-chip">0/10</span>
                        </div>
                        <div class="stamp-title">Campus Legend</div>
                        <div class="stamp-sub">Complete 10 gigs</div>
                    </div>
                </div>
            </section>

            <!-- Verified Skill Tags -->
            <section class="panel-card">
                <div class="section-head">
                    <div>
                        <h2 class="section-title"><i data-lucide="check-circle-2" class="icon-sm" style="color:var(--emerald);"></i> Verified Skills</h2>
                        <p class="section-sub">Used for instant claim eligibility across campus gigs</p>
                    </div>
                </div>
                <div class="skill-tags-row">
                    <c:forEach var="skill" items="${profile.verifiedSkills}">
                        <span class="skill-pill"><i data-lucide="check-circle-2" class="icon-xs"></i> ${skill}</span>
                    </c:forEach>
                </div>
            </section>

            <!-- Portfolio / Completed Gigs -->
            <section>
                <div class="section-head">
                    <div>
                        <h2 class="section-title"><i data-lucide="layers" class="icon-sm" style="color:var(--primary);"></i> Completed Portfolio</h2>
                        <p class="section-sub">Tap any card to preview the verified proof and organizer vouch</p>
                    </div>
                </div>

                <div class="story-grid">
                    <c:forEach var="story" items="${profile.completedStories}" varStatus="st">
                        <c:set var="lowerCat" value="${fn:toLowerCase(story.categoryTag)}"/>
                        <c:set var="storyIcon" value="${fn:contains(lowerCat, 'ppt') || fn:contains(lowerCat, 'poster') ? 'palette' : (fn:contains(lowerCat, 'java') ? 'code-2' : (fn:contains(lowerCat, 'note') ? 'book-open' : (fn:contains(lowerCat, 'crew') ? 'calendar-days' : 'trophy')))}"/>
                        <button type="button"
                                class="story-card-tile"
                                data-title="${story.title}"
                                data-cat="${story.categoryTag}"
                                data-payout="${story.payout}"
                                data-vouch="${story.peerVouch}"
                                data-vouched-by="${story.vouchedByHandle}"
                                data-date="${story.completedDate}"
                                data-icon="${storyIcon}"
                                data-snippet="${story.proofSnippet}"
                                data-bg="linear-gradient(155deg, #202333 0%, #4055E8 68%, #20A783 100%)"
                                onclick="openProfileStory(this)">
                            <div class="story-tile-top">
                                <span class="tag-chip">${story.categoryTag}</span>
                                <span class="tag-chip ok">&#8377;${story.payout}</span>
                            </div>
                            <div class="story-tile-icon"><i data-lucide="${storyIcon}" class="icon-md"></i></div>
                            <div>
                                <div class="story-tile-title">${story.title}</div>
                                <div class="story-tile-vouch">&ldquo;${story.peerVouch}&rdquo;</div>
                            </div>
                        </button>
                    </c:forEach>
                </div>
            </section>

        </main>
    </div>
</div>

<!-- Mobile Bottom Tab Bar -->
<jsp:include page="/fragments/bottom-nav.jsp">
    <jsp:param name="page" value="profile"/>
</jsp:include>

<!-- Story Card Viewer Modal -->
<div id="profileStoryModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div id="profileStoryCard" class="story-viewer-card">
        <div>
            <div class="story-progress-track">
                <div id="psProgress" class="story-progress-fill"></div>
            </div>
            <div class="story-viewer-head">
                <div>
                    <div id="psCat" style="font-size:0.8rem;font-weight:700;text-transform:uppercase;color:#fff;"></div>
                    <div id="psDate" style="font-size:0.72rem;color:rgba(255,255,255,0.78);"></div>
                </div>
                <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('profileStoryModal')" style="background:rgba(255,255,255,0.2);color:#fff;">
                    <i data-lucide="x" class="icon-sm"></i>
                </button>
            </div>
        </div>
        <div class="story-viewer-body">
            <div id="psIconWrap" class="story-viewer-icon-wrap"><i data-lucide="trophy" class="icon-lg"></i></div>
            <h3 id="psTitle" class="story-viewer-headline"></h3>
            <p id="psSnippet" class="story-viewer-desc"></p>
            <div class="story-viewer-meta">
                <span id="psPayout" class="story-viewer-chip"></span>
            </div>
        </div>
        <div style="background:rgba(32,35,51,0.55);border:1px solid rgba(255,255,255,0.2);border-radius:14px;padding:12px 14px;">
            <div id="psVouch" style="font-size:0.84rem;color:#fff;font-style:italic;line-height:1.4;"></div>
            <div id="psVouchedBy" style="font-size:0.72rem;color:#6EE7B7;font-weight:700;margin-top:4px;"></div>
        </div>
    </div>
</div>

<script>window.SIDEQUEST_CTX = '${pageContext.request.contextPath}';</script>
<script src="${pageContext.request.contextPath}/assets/js/sidequest.js"></script>
</body>
</html>
