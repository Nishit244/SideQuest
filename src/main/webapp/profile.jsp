<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile &mdash; ${profile.handle} &middot; SideQuest</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Cdefs%3E%3ClinearGradient id='bg' x1='0' y1='0' x2='1' y2='1'%3E%3Cstop offset='0%25' stop-color='%234055E8'/%3E%3Cstop offset='100%25' stop-color='%2306B6D4'/%3E%3C/linearGradient%3E%3ClinearGradient id='bolt' x1='16' y1='5.5' x2='16' y2='26.5' gradientUnits='userSpaceOnUse'%3E%3Cstop offset='0%25' stop-color='%23FFFFFF'/%3E%3Cstop offset='100%25' stop-color='%23A5F3FC'/%3E%3C/linearGradient%3E%3C/defs%3E%3Crect width='32' height='32' rx='8' fill='url(%23bg)'/%3E%3Cpath d='M17.2 5.5L8.2 17.5H15.2L14.2 26.5L23.8 14.5H16.8L17.2 5.5Z' fill='url(%23bolt)'/%3E%3C/svg%3E">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/sidequest.css?v=6">
    <script src="https://unpkg.com/lucide@latest"></script>
</head>
<body>

<c:set var="xpTotal" value="${profile.totalEarned}"/>
<c:set var="userRank" value="${profile.rank}"/>
<c:set var="nextRank" value="${profile.nextRank}"/>
<c:set var="xpCap" value="${profile.nextRankThreshold}"/>
<c:set var="xpPercent" value="${xpCap > 0 ? (xpTotal * 100) / xpCap : 100}"/>

<div class="app-shell">
    <jsp:include page="/fragments/sidebar.jsp">
        <jsp:param name="page" value="profile"/>
    </jsp:include>

    <div class="app-main">
        <jsp:include page="/fragments/navbar.jsp">
            <jsp:param name="page" value="profile"/>
        </jsp:include>

        <main class="content-wrap">

            <!-- Header -->
            <header class="greeting-header">
                <div>
                    <h1 class="greeting-title">${isOwnProfile ? 'My Profile' : profile.displayName}</h1>
                    <p class="greeting-subtitle">${isOwnProfile ? 'Verified stamps, rank progress, skills, and completed campus work.' : 'Read-only campus profile preview.'}</p>
                </div>
                <c:if test="${!isOwnProfile}">
                    <a href="${pageContext.request.contextPath}/profile?handle=${currentUser.handle}" class="btn btn-outline btn-sm">
                        <i data-lucide="user" class="icon-xs"></i> Back to My Profile
                    </a>
                </c:if>
            </header>

            <!-- Profile Hero Card -->
            <section class="profile-hero-card" style="position:relative;">
                <c:if test="${isOwnProfile}">
                    <button type="button"
                            class="profile-edit-btn"
                            title="Edit Profile"
                            aria-label="Edit Profile"
                            onclick="openModal('editProfileModal')">
                        <i data-lucide="pencil" class="icon-sm"></i>
                    </button>
                </c:if>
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
                                <strong>Rank ${userRank} &bull; Verified Peer</strong>
                                <span><fmt:formatNumber value="${xpTotal}"/> / <fmt:formatNumber value="${xpCap}"/> pts to ${nextRank}</span>
                            </div>
                            <div class="xp-track lg" role="progressbar" aria-valuenow="${xpPercent}" aria-valuemin="0" aria-valuemax="100">
                                <div class="xp-fill" style="width: ${xpPercent > 100 ? 100 : xpPercent}%;"></div>
                            </div>
                        </div>
                    </div>

                    <div class="stats-grid profile-stats">
                        <div class="stat-card profile-stat-card">
                            <div class="stat-value profile-stat-points"><fmt:formatNumber value="${profile.totalEarned}"/></div>
                            <div class="stat-label">Points (pts)</div>
                        </div>
                        <div class="stat-card profile-stat-card">
                            <div class="stat-value profile-stat-rank">${userRank}</div>
                            <div class="stat-label">Tier Rank</div>
                        </div>
                        <div class="stat-card profile-stat-card">
                            <div class="stat-value">${isDemoProfile ? '4.9' : '&mdash;'}</div>
                            <div class="stat-label">Peer Rating</div>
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

            <!-- Physical Collegiate Campus Stamps -->
            <section class="panel-card">
                <div class="section-head">
                    <div>
                        <h2 class="section-title"><i data-lucide="award" class="icon-sm" style="color:var(--primary);"></i> Verified Campus Stamps</h2>
                        <p class="section-sub">Collegiate ink-press seals earned through squads, fests, and peer collaborations</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/home" class="btn btn-outline btn-sm">
                        Browse Quests
                    </a>
                </div>

                <c:choose>
                    <c:when test="${unlockedStampsCount > 0}">
                        <div class="campus-stamps-grid">
                            <c:if test="${stampHackathon > 0}">
                                <button type="button"
                                        class="ink-stamp-card ink-stamp-btn"
                                        data-stamp-key="HACKATHON"
                                        data-stamp-name="Hackathon Slayer"
                                        data-stamp-kicker="VERIFIED • CAMPUS"
                                        data-stamp-count="${stampHackathon}"
                                        data-stamp-icon="zap"
                                        data-stamp-theme="ink-indigo"
                                        onclick="openStampReceipt(this)">
                                    <div class="ink-stamp ink-indigo">
                                        <div class="ink-stamp-ring">
                                            <span class="ink-stamp-kicker">VERIFIED &bull; CAMPUS</span>
                                            <i data-lucide="zap" class="icon-md"></i>
                                            <span class="ink-stamp-label">HACKATHON<br>SLAYER</span>
                                            <span class="ink-stamp-count">${stampHackathon}x verified</span>
                                        </div>
                                    </div>
                                </button>
                            </c:if>

                            <c:if test="${stampPixel > 0}">
                                <button type="button"
                                        class="ink-stamp-card ink-stamp-btn"
                                        data-stamp-key="PIXEL"
                                        data-stamp-name="Pixel Architect"
                                        data-stamp-kicker="STUDIO • SEAL"
                                        data-stamp-count="${stampPixel}"
                                        data-stamp-icon="palette"
                                        data-stamp-theme="ink-cyan"
                                        onclick="openStampReceipt(this)">
                                    <div class="ink-stamp ink-cyan">
                                        <div class="ink-stamp-ring">
                                            <span class="ink-stamp-kicker">STUDIO &bull; SEAL</span>
                                            <i data-lucide="palette" class="icon-md"></i>
                                            <span class="ink-stamp-label">PIXEL<br>ARCHITECT</span>
                                            <span class="ink-stamp-count">${stampPixel}x verified</span>
                                        </div>
                                    </div>
                                </button>
                            </c:if>

                            <c:if test="${stampCrew > 0}">
                                <button type="button"
                                        class="ink-stamp-card ink-stamp-btn"
                                        data-stamp-key="CREW"
                                        data-stamp-name="Crew Commander"
                                        data-stamp-kicker="FEST • OPS"
                                        data-stamp-count="${stampCrew}"
                                        data-stamp-icon="mic-2"
                                        data-stamp-theme="ink-amber"
                                        onclick="openStampReceipt(this)">
                                    <div class="ink-stamp ink-amber">
                                        <div class="ink-stamp-ring">
                                            <span class="ink-stamp-kicker">FEST &bull; OPS</span>
                                            <i data-lucide="mic-2" class="icon-md"></i>
                                            <span class="ink-stamp-label">CREW<br>COMMANDER</span>
                                            <span class="ink-stamp-count">${stampCrew}x verified</span>
                                        </div>
                                    </div>
                                </button>
                            </c:if>

                            <c:if test="${stampScribe > 0}">
                                <button type="button"
                                        class="ink-stamp-card ink-stamp-btn"
                                        data-stamp-key="SCRIBE"
                                        data-stamp-name="Scribe Supreme"
                                        data-stamp-kicker="GUILD • PRESS"
                                        data-stamp-count="${stampScribe}"
                                        data-stamp-icon="pen-line"
                                        data-stamp-theme="ink-emerald"
                                        onclick="openStampReceipt(this)">
                                    <div class="ink-stamp ink-emerald">
                                        <div class="ink-stamp-ring">
                                            <span class="ink-stamp-kicker">GUILD &bull; PRESS</span>
                                            <i data-lucide="pen-line" class="icon-md"></i>
                                            <span class="ink-stamp-label">SCRIBE<br>SUPREME</span>
                                            <span class="ink-stamp-count">${stampScribe}x verified</span>
                                        </div>
                                    </div>
                                </button>
                            </c:if>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div style="text-align:center;padding:34px 20px;border:1px dashed var(--border,#E2E8F0);border-radius:14px;background:var(--surface-muted,#F8FAFC);">
                            <div style="width:44px;height:44px;margin:0 auto 12px;border-radius:12px;background:#FFFFFF;border:1px solid var(--border,#E2E8F0);display:flex;align-items:center;justify-content:center;color:var(--ink-secondary);">
                                <i data-lucide="lock" class="icon-md"></i>
                            </div>
                            <p style="margin:0 auto 16px;max-width:420px;font-size:0.9rem;color:var(--ink-secondary);line-height:1.5;">
                                No stamps unlocked yet. Complete 3 verified quests in any category to unlock your first campus seal.
                            </p>
                            <a href="${pageContext.request.contextPath}/home" class="btn btn-primary btn-sm">
                                Browse Quests
                            </a>
                        </div>
                    </c:otherwise>
                </c:choose>
            </section>

            <!-- Instagram-Style Campus Showcase / Posts & Reels -->
            <section class="panel-card">
                <div class="section-head">
                    <div>
                        <h2 class="section-title"><i data-lucide="layout-grid" class="icon-sm" style="color:var(--primary);"></i> Campus Showcase</h2>
                        <p class="section-sub">Posts, reels, and build highlights shared by ${profile.handle}</p>
                    </div>
                    <c:if test="${isOwnProfile}">
                        <button type="button" class="btn btn-primary btn-sm" onclick="openModal('newPostModal')">
                            <i data-lucide="plus" class="icon-xs"></i> New Post
                        </button>
                    </c:if>
                </div>

                <c:choose>
                    <c:when test="${not empty profilePosts}">
                        <div class="showcase-grid">
                            <c:forEach var="post" items="${profilePosts}">
                                <button type="button"
                                        class="showcase-tile"
                                        data-media-src="${pageContext.request.contextPath}${post.mediaPath}"
                                        data-media-type="${post.mediaType}"
                                        data-caption="${fn:escapeXml(post.caption)}"
                                        data-tag="${fn:escapeXml(post.tag)}"
                                        data-created="${fn:escapeXml(post.createdAt)}"
                                        data-author="${fn:escapeXml(post.authorHandle)}"
                                        onclick="openProfilePostViewer(this)">
                                    <c:choose>
                                        <c:when test="${post.video}">
                                            <video class="showcase-media" src="${pageContext.request.contextPath}${post.mediaPath}" muted playsinline preload="metadata"></video>
                                            <span class="showcase-play-badge" aria-label="Video post">
                                                <i data-lucide="play" class="icon-xs"></i>
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <img class="showcase-media" src="${pageContext.request.contextPath}${post.mediaPath}" alt="${fn:escapeXml(post.caption)}" loading="lazy">
                                        </c:otherwise>
                                    </c:choose>
                                    <c:if test="${not empty post.tag}">
                                        <span class="showcase-tag-chip">${post.tag}</span>
                                    </c:if>
                                </button>
                            </c:forEach>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="showcase-empty">
                            <div style="width:44px;height:44px;margin:0 auto 10px;border-radius:12px;background:#FFFFFF;border:1px solid #E2E8F0;display:flex;align-items:center;justify-content:center;color:#64748B;">
                                <i data-lucide="image" class="icon-md"></i>
                            </div>
                            <div style="font-weight:600;color:var(--ink);margin-bottom:4px;">No posts yet</div>
                            <div style="font-size:0.84rem;color:var(--muted);">
                                <c:choose>
                                    <c:when test="${isOwnProfile}">Share photos or short videos from hackathons, projects, or shifts.</c:when>
                                    <c:otherwise>${profile.handle} hasn&rsquo;t uploaded any showcase posts yet.</c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>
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
                    <c:choose>
                        <c:when test="${not empty profile.verifiedSkills}">
                            <c:forEach var="skill" items="${profile.verifiedSkills}">
                                <span class="skill-pill"><i data-lucide="check-circle-2" class="icon-xs"></i> ${skill}</span>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <span style="font-size:0.86rem;color:var(--ink-secondary);">No verified skills yet. Complete a quest or submit proof to earn skill tags.</span>
                        </c:otherwise>
                    </c:choose>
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
                    <c:choose>
                        <c:when test="${not empty profile.completedStories}">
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
                                        <span class="tag-chip ok">+${story.payout >= 500 ? 250 : 180} pts</span>
                                    </div>
                                    <div class="story-tile-icon"><i data-lucide="${storyIcon}" class="icon-md"></i></div>
                                    <div>
                                        <div class="story-tile-title">${story.title}</div>
                                        <div class="story-tile-vouch">&ldquo;${story.peerVouch}&rdquo;</div>
                                    </div>
                                </button>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div class="panel-card" style="grid-column:1 / -1;text-align:center;padding:32px 20px;">
                                <div style="font-weight:700;color:var(--ink);margin-bottom:4px;">No completed quests yet</div>
                                <div style="font-size:0.86rem;color:var(--ink-secondary);margin-bottom:14px;">Claim your first campus quest to build your verified portfolio and earn stamps.</div>
                                <a href="${pageContext.request.contextPath}/home" class="btn btn-primary btn-sm">Browse Quests</a>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </section>

        </main>
    </div>
</div>

<!-- Mobile Bottom Tab Bar -->
<jsp:include page="/fragments/bottom-nav.jsp">
    <jsp:param name="page" value="profile"/>
</jsp:include>

<!-- Edit Profile Modal -->
<c:if test="${isOwnProfile}">
<div id="editProfileModal" class="modal-backdrop" role="dialog" aria-modal="true" aria-labelledby="editProfileTitle">
    <div class="modal-box" style="max-width:460px;">
        <div class="modal-header">
            <h3 class="modal-title" id="editProfileTitle"><i data-lucide="pencil" class="icon-sm"></i> Edit Profile</h3>
            <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('editProfileModal')">
                <i data-lucide="x" class="icon-sm"></i>
            </button>
        </div>
        <form action="${pageContext.request.contextPath}/profile" method="post">
            <div class="form-group">
                <label class="form-label" for="epDisplayName">Full Name</label>
                <input type="text" id="epDisplayName" name="displayName" class="form-control" value="${fn:escapeXml(profile.displayName)}" maxlength="60" required>
            </div>
            <div class="form-group">
                <label class="form-label" for="epBio">Bio / Tagline</label>
                <textarea id="epBio" name="bio" class="form-control" rows="2" maxlength="180" placeholder="Building cool stuff &amp; down for weekend shifts">${fn:escapeXml(profile.bio)}</textarea>
            </div>
            <div class="form-group">
                <label class="form-label" for="epCampus">Campus / Year Line</label>
                <input type="text" id="epCampus" name="campus" class="form-control" value="${fn:escapeXml(profile.campus)}" maxlength="80" placeholder="Matunga Campus, Mumbai">
            </div>
            <div class="form-group">
                <label class="form-label" for="epStatus">Default Availability Status</label>
                <select id="epStatus" name="liveStatus" class="form-control">
                    <option value="Free after 2 PM" ${fn:contains(profile.liveStatus, 'Free after 2 PM') ? 'selected' : ''}>Free after 2 PM</option>
                    <option value="Weekend Shifts" ${fn:contains(profile.liveStatus, 'Weekend Shifts') ? 'selected' : ''}>Weekend Shifts</option>
                    <option value="In Lectures" ${fn:contains(profile.liveStatus, 'In Lectures') ? 'selected' : ''}>In Lectures</option>
                </select>
            </div>
            <div class="form-group">
                <label class="form-label" for="epRole">Workspace Role</label>
                <select id="epRole" name="role" class="form-control">
                    <option value="PEER" ${sessionScope.workspaceMode != 'lead' ? 'selected' : ''}>Peer (Claim gigs &amp; earn stamps)</option>
                    <option value="LEAD" ${sessionScope.workspaceMode == 'lead' ? 'selected' : ''}>Club &amp; Lead (Post quests &amp; manage crew)</option>
                </select>
            </div>
            <div style="display:flex;justify-content:flex-end;gap:8px;margin-top:12px;">
                <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('editProfileModal')">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Save Changes</button>
            </div>
        </form>
    </div>
</div>

<!-- New Post / Reel Upload Modal -->
<div id="newPostModal" class="modal-backdrop" role="dialog" aria-modal="true" aria-labelledby="newPostTitle">
    <div class="modal-box" style="max-width:460px;">
        <div class="modal-header">
            <h3 class="modal-title" id="newPostTitle"><i data-lucide="upload" class="icon-sm"></i> New Showcase Post</h3>
            <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('newPostModal')">
                <i data-lucide="x" class="icon-sm"></i>
            </button>
        </div>
        <form action="${pageContext.request.contextPath}/profile-post" method="post" enctype="multipart/form-data">
            <div class="form-group">
                <label class="form-label" for="npMedia">Photo or Video (MP4 / WebM)</label>
                <input type="file" id="npMedia" name="media" class="form-control file-drop-input" accept="image/*,video/mp4,video/webm" required>
            </div>
            <div class="form-group">
                <label class="form-label" for="npCaption">Caption</label>
                <textarea id="npCaption" name="caption" class="form-control" rows="2" maxlength="400" placeholder="Share what you built, designed, or shipped..."></textarea>
            </div>
            <div class="form-group">
                <label class="form-label">Tag (optional)</label>
                <div class="tag-radio-pills">
                    <label class="tag-radio-pill"><input type="radio" name="tag" value="Hackathon" checked><span>Hackathon</span></label>
                    <label class="tag-radio-pill"><input type="radio" name="tag" value="Project"><span>Project</span></label>
                    <label class="tag-radio-pill"><input type="radio" name="tag" value="Shift"><span>Shift</span></label>
                    <label class="tag-radio-pill"><input type="radio" name="tag" value="Design"><span>Design</span></label>
                </div>
            </div>
            <div style="display:flex;justify-content:flex-end;gap:8px;margin-top:14px;">
                <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('newPostModal')">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm"><i data-lucide="upload" class="icon-xs"></i> Publish Post</button>
            </div>
        </form>
    </div>
</div>
</c:if>

<!-- Post Lightbox / Viewer Modal -->
<div id="profilePostViewerModal" class="modal-backdrop" role="dialog" aria-modal="true" aria-label="Post viewer">
    <div class="modal-box post-viewer-box">
        <div class="modal-header">
            <div style="display:flex;align-items:center;gap:8px;min-width:0;">
                <strong id="pvAuthor" style="font-size:0.88rem;color:var(--ink);"></strong>
                <span class="tag-chip ok" id="pvTag" style="display:none;"></span>
            </div>
            <button type="button" class="modal-close" aria-label="Close" onclick="closeProfilePostViewer()">
                <i data-lucide="x" class="icon-sm"></i>
            </button>
        </div>
        <div class="post-viewer-media-wrap" id="pvMediaWrap"></div>
        <p class="post-viewer-caption" id="pvCaption"></p>
        <div class="post-viewer-meta" id="pvCreated"></div>
    </div>
</div>

<!-- Stamp Verification Receipt Modal -->
<div id="stampReceiptModal" class="modal-backdrop" role="dialog" aria-modal="true" aria-labelledby="srTitle">
    <div class="modal-box stamp-receipt-box">
        <div class="modal-header">
            <span class="receipt-kicker"><i data-lucide="shield-check" class="icon-xs"></i> Stamp Verification Receipt</span>
            <button type="button" class="modal-close" aria-label="Close" onclick="closeModal('stampReceiptModal')">
                <i data-lucide="x" class="icon-sm"></i>
            </button>
        </div>

        <div class="stamp-receipt-hero">
            <div class="ink-stamp ink-stamp-sm ink-indigo" id="srSeal">
                <div class="ink-stamp-ring">
                    <i data-lucide="zap" class="icon-md" id="srSealIcon"></i>
                </div>
            </div>
            <div style="min-width:0;flex:1;">
                <div class="receipt-seal-kicker" id="srKicker">VERIFIED &bull; CAMPUS</div>
                <h3 class="receipt-title" id="srTitle">Hackathon Slayer</h3>
                <span class="status-pill status-accepted" id="srCountBadge">1x verified</span>
            </div>
        </div>

        <div class="receipt-list-wrap">
            <div class="receipt-list-label">Unlocked Through</div>
            <ul class="receipt-list" id="srQuestsList"></ul>
        </div>

        <div class="receipt-footer">
            <span class="receipt-verified-badge">
                <i data-lucide="badge-check" class="icon-sm"></i>
                Verified by Campus Peer Network
            </span>
            <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('stampReceiptModal')">Done</button>
        </div>
    </div>
</div>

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
<script src="${pageContext.request.contextPath}/assets/js/sidequest.js?v=5"></script>
</body>
</html>
