<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${profile.handle} &mdash; SideQuest Story Profile</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,700;9..144,900&family=Plus+Jakarta+Sans:wght@400;500;600;700&family=Space+Grotesk:wght@600;700&family=Space+Mono:wght@400;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/sidequest.css">
</head>
<body>

<jsp:include page="/fragments/navbar.jsp">
    <jsp:param name="page" value="profile"/>
</jsp:include>

<main class="container">

    <!-- Quick Campus Profile Switcher -->
    <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;margin-bottom:16px;flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/home" class="btn btn-outline btn-sm">&larr; Back to Feed</a>
        <div class="peer-strip">
            <c:forEach var="peer" items="${allProfiles}">
                <a href="${pageContext.request.contextPath}/profile?handle=${peer.handle}"
                   class="peer-chip"
                   style="${peer.handle == profile.handle ? 'background:#2B59C3;color:#FFFFFF;box-shadow:2px 2px 0px #111111;' : ''}">
                    <span class="avatar-xs" style="width:20px;height:20px;font-size:0.56rem;background:${peer.handle == profile.handle ? '#111111' : '#111111'}">${peer.avatarInitials}</span>
                    <span>${peer.handle}</span>
                </a>
            </c:forEach>
        </div>
    </div>

    <!-- Minimalist Insta-Style Profile Header -->
    <section class="profile-hero">
        <div class="profile-avatar-ring">
            <div class="profile-avatar">${profile.avatarInitials}</div>
        </div>

        <div class="profile-info">
            <div class="profile-handle-row">
                <h1 class="profile-handle">${profile.handle}</h1>
                <span class="dept-badge">${profile.department}</span>
            </div>
            <div class="profile-name-sub">${profile.displayName} &middot; ${profile.campus}</div>
            <p class="profile-bio">${profile.bio}</p>

            <!-- Interactive Live Status Switcher -->
            <c:choose>
                <c:when test="${isOwnProfile}">
                    <div class="status-switcher">
                        <button type="button"
                                class="status-pill-btn ${profile.liveStatus == '🟢 Free after 2 PM' ? 'active' : ''}"
                                onclick="updateLiveStatus(this, '🟢 Free after 2 PM')">
                            &#128994; Free after 2 PM
                        </button>
                        <button type="button"
                                class="status-pill-btn ${profile.liveStatus == '⚡ Weekend Shifts' ? 'active' : ''}"
                                onclick="updateLiveStatus(this, '⚡ Weekend Shifts')">
                            &#9889; Weekend Shifts
                        </button>
                        <button type="button"
                                class="status-pill-btn ${profile.liveStatus == '🔴 In Lectures' ? 'active' : ''}"
                                onclick="updateLiveStatus(this, '🔴 In Lectures')">
                            &#128308; In Lectures
                        </button>
                    </div>
                </c:when>
                <c:otherwise>
                    <span class="pill pill-live">${profile.liveStatus}</span>
                </c:otherwise>
            </c:choose>
        </div>

        <div class="profile-stats">
            <div class="stat-card">
                <div class="stat-label">Pocket Money</div>
                <div class="stat-value money">&#8377;${profile.totalEarned}</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Quests Done</div>
                <div class="stat-value">${profile.completedQuestsCount}</div>
            </div>
        </div>
    </section>

    <!-- Verified Skill Tags (HashSet) -->
    <section class="profile-row-panel">
        <div class="section-header" style="margin-bottom:4px;">
            <h2 class="section-title">&#10003; Verified Skill Tags</h2>
            <span class="section-sub">Backed by Java <code>HashSet</code> for instant claim unlocking</span>
        </div>
        <div class="skill-tags">
            <c:forEach var="skill" items="${profile.verifiedSkills}">
                <span class="skill-chip">&#10003; ${skill}</span>
            </c:forEach>
        </div>
    </section>

    <!-- Peer Vouch Highlights (Circular Badges) -->
    <section class="profile-row-panel">
        <div class="section-header" style="margin-bottom:4px;">
            <h2 class="section-title">&#10024; Peer Vouch Highlights</h2>
            <span class="section-sub">Campus reputation earned from fellow students</span>
        </div>
        <div class="vouch-highlights">
            <c:forEach var="vouch" items="${profile.vouchHighlights}">
                <div class="vouch-circle">
                    <div class="vouch-ring">
                        <div class="vouch-ring-inner">${vouch.emoji}</div>
                    </div>
                    <div class="vouch-title">${vouch.title}</div>
                    <div class="vouch-count">${vouch.vouchCount} VOUCHES</div>
                </div>
            </c:forEach>
        </div>
    </section>

    <!-- Completed Hustle Stories (3-Column Vertical Grid) -->
    <section>
        <div class="section-header">
            <h2 class="section-title">&#128248; Completed Hustle Stories</h2>
            <span class="section-sub">Tap any vertical card to open the Story Viewer</span>
        </div>

        <div class="story-grid">
            <c:forEach var="story" items="${profile.completedStories}" varStatus="st">
                <c:set var="tileTheme" value="${st.index % 3 == 0 ? 'accent-cobalt' : (st.index % 3 == 1 ? 'accent-paper' : 'accent-ink')}"/>
                <c:set var="viewerBg" value="${st.index % 3 == 0 ? '#2B59C3' : (st.index % 3 == 1 ? '#111111' : '#2B59C3')}"/>
                <button type="button"
                        class="story-card-tile ${tileTheme}"
                        data-title="${story.title}"
                        data-cat="${story.categoryTag}"
                        data-payout="${story.payout}"
                        data-vouch="${story.peerVouch}"
                        data-vouched-by="${story.vouchedByHandle}"
                        data-date="${story.completedDate}"
                        data-emoji="${story.emojiIcon}"
                        data-snippet="${story.proofSnippet}"
                        data-bg="${viewerBg}"
                        onclick="openProfileStory(this)">
                    <div class="story-tile-top">
                        <span class="story-cat-pill">${story.categoryTag}</span>
                        <span class="story-payout-badge">&#8377;${story.payout}</span>
                    </div>

                    <div class="story-tile-emoji">${story.emojiIcon}</div>

                    <div>
                        <div class="story-tile-title">${story.title}</div>
                        <div class="story-tile-vouch">&ldquo;${story.peerVouch}&rdquo;</div>
                    </div>
                </button>
            </c:forEach>
        </div>
    </section>

</main>

<!-- Interactive Instagram-Style Story Card Viewer Modal -->
<div id="profileStoryModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div id="profileStoryCard" class="story-viewer-card">
        <div>
            <div class="story-progress-track">
                <div id="psProgress" class="story-progress-fill"></div>
            </div>
            <div class="story-viewer-head">
                <div>
                    <div id="psCat" style="font-family:var(--font-mono);font-size:0.8rem;font-weight:700;text-transform:uppercase;color:#fff;"></div>
                    <div id="psDate" style="font-family:var(--font-mono);font-size:0.7rem;color:rgba(255,255,255,0.8);"></div>
                </div>
                <button type="button" class="modal-close" onclick="closeModal('profileStoryModal')">&times;</button>
            </div>
        </div>

        <div class="story-viewer-body">
            <div id="psEmoji" class="story-viewer-emoji"></div>
            <h3 id="psTitle" class="story-viewer-headline"></h3>
            <p id="psSnippet" class="story-viewer-desc"></p>
            <div class="story-viewer-meta">
                <span id="psPayout" class="story-viewer-chip"></span>
            </div>
        </div>

        <div class="story-viewer-footer" style="background:rgba(17,17,17,0.45);border:1.5px solid #FFFFFF;border-radius:14px;padding:12px 14px;">
            <div id="psVouch" style="font-size:0.85rem;color:#fff;font-style:italic;line-height:1.4;"></div>
            <div id="psVouchedBy" style="font-family:var(--font-mono);font-size:0.7rem;color:rgba(255,255,255,0.88);font-weight:700;"></div>
        </div>
    </div>
</div>

<script>window.SIDEQUEST_CTX = '${pageContext.request.contextPath}';</script>
<script src="${pageContext.request.contextPath}/assets/js/sidequest.js"></script>
</body>
</html>
