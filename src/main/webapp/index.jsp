<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SideQuest &mdash; Campus Micro-Gigs &amp; Weekend Shifts</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,700;9..144,900&family=Plus+Jakarta+Sans:wght@400;500;600;700&family=Space+Grotesk:wght@600;700&family=Space+Mono:wght@400;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/sidequest.css">
</head>
<body>

<jsp:include page="/fragments/navbar.jsp">
    <jsp:param name="page" value="home"/>
</jsp:include>

<main class="container">

    <!-- Demo Banner when "Test Without Skill" is toggled ON -->
    <div id="skillDemoBanner" class="skill-demo-banner ${testWithoutSkill ? 'visible' : ''}">
        <span>&#128274; <strong>DEMO MODE:</strong> Skill verification is simulated OFF. Clicking any skill-gated Digital Gig will open the <strong>1-Tap Sample Proof Drop</strong> modal.</span>
        <button type="button" class="btn btn-outline btn-sm" onclick="toggleSkillDemo()">Restore Skills</button>
    </div>

    <!-- 24h Flash Story Drops Bar -->
    <section class="stories-panel" aria-label="24h Flash Story Drops">
        <div class="section-header" style="margin-bottom:14px;">
            <div>
                <h2 class="section-title">&#9889; 24h Flash Story Drops</h2>
                <p class="section-sub">Tap a double-ring drop for urgent campus quests expiring soon</p>
            </div>
            <span class="pill pill-live"><span class="status-dot"></span> ${currentUser.liveStatus}</span>
        </div>

        <div class="stories-row">
            <c:forEach var="drop" items="${flashDrops}">
                <button type="button"
                        class="story-item"
                        data-id="${drop.id}"
                        data-headline="${drop.headline}"
                        data-detail="${drop.detail}"
                        data-payout="${drop.payout}"
                        data-time="${drop.timeLeft}"
                        data-location="${drop.location}"
                        data-poster="${drop.postedByHandle}"
                        data-emoji="${drop.emoji}"
                        data-bg="#2B59C3"
                        data-claimed="${drop.claimed}"
                        onclick="openFlashStory(this)">
                    <span class="story-ring ${drop.claimed ? 'claimed' : ''}">
                        <span class="story-ring-inner">${drop.emoji}</span>
                        <span class="story-price-tag">&#8377;${drop.payout}</span>
                    </span>
                    <span class="story-label">${drop.shortLabel}</span>
                    <span class="story-time">${drop.claimed ? 'CLAIMED' : drop.timeLeft}</span>
                </button>
            </c:forEach>
        </div>
    </section>

    <!-- Unified Hustle Feed Toolbar -->
    <div class="feed-toolbar">
        <div class="filter-tabs" role="tablist">
            <a href="${pageContext.request.contextPath}/home?tab=all"
               class="filter-tab ${activeFilter == 'all' ? 'active' : ''}">
                All Quests <span class="tab-count">${allCount}</span>
            </a>
            <a href="${pageContext.request.contextPath}/home?tab=digital"
               class="filter-tab ${activeFilter == 'digital' ? 'active' : ''}">
                Digital Gigs <span class="tab-count">${digitalCount}</span>
            </a>
            <a href="${pageContext.request.contextPath}/home?tab=shifts"
               class="filter-tab ${activeFilter == 'shifts' ? 'active' : ''}">
                Campus Shifts <span class="tab-count">${shiftsCount}</span>
            </a>
        </div>

        <div class="peer-strip" title="Click any handle to open their Insta-style Story-Card profile">
            <c:forEach var="peer" items="${allProfiles}">
                <a href="${pageContext.request.contextPath}/profile?handle=${peer.handle}" class="peer-chip">
                    <span class="avatar-xs" style="width:22px;height:22px;font-size:0.58rem;background:${peer.handle == '@aditya.cs' ? '#2B59C3' : '#111111'}">${peer.avatarInitials}</span>
                    <span>${peer.handle}</span>
                </a>
            </c:forEach>
        </div>
    </div>

    <!-- Stacked Quest Cards Grid -->
    <section class="quest-grid">
        <c:forEach var="q" items="${quests}">
            <c:set var="isClaimed" value="${claimedMap[q.id]}"/>
            <c:set var="isPending" value="${pendingProofMap[q.id]}"/>
            <c:set var="hasSkill" value="${currentUser.hasSkill(q.requiredSkill)}"/>
            <c:set var="unlocked" value="${!q.skillGated || (hasSkill && !testWithoutSkill)}"/>

            <article class="quest-card"
                     data-quest-id="${q.id}"
                     data-title="${q.title}"
                     data-skill-gated="${q.skillGated}"
                     data-required-skill="${q.requiredSkill}"
                     data-has-skill="${hasSkill}"
                     data-claimed="${isClaimed}"
                     data-pending="${isPending}"
                     data-total-spots="${q.totalSpots}">

                <div class="quest-top">
                    <div style="display:flex;gap:6px;flex-wrap:wrap;align-items:center;">
                        <span class="pill ${q.digital ? 'pill-digital' : 'pill-shift'}">
                            [${q.categoryLabel}]
                        </span>

                        <c:choose>
                            <c:when test="${q.skillGated && unlocked}">
                                <span class="pill pill-skill-ok js-skill-badge">&#10003; ${q.requiredSkill} VERIFIED</span>
                            </c:when>
                            <c:when test="${q.skillGated && !unlocked}">
                                <span class="pill pill-skill-locked js-skill-badge">&#128274; NEEDS ${q.requiredSkill}</span>
                            </c:when>
                            <c:otherwise>
                                <span class="pill pill-open">INSTANT CLAIM</span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="quest-payout">&#8377;${q.payout}<span>${q.payoutUnit}</span></div>
                </div>

                <div>
                    <h3 class="quest-title">${q.title}</h3>
                    <p class="quest-desc" style="margin-top:6px;">${q.description}</p>
                </div>

                <div class="quest-meta">
                    <span>&#9201; ${q.timeWindow}</span>
                    <span>&#128205; ${q.location}</span>
                    <span>BY <a href="${pageContext.request.contextPath}/profile?handle=${q.postedByHandle}">${q.postedByHandle}</a> &middot; ${q.postedAgo}</span>
                </div>

                <div class="quest-footer">
                    <div class="spots-label js-spots">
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
                    </div>

                    <div class="quest-actions">
                        <c:if test="${q.squadClaimAllowed && !isClaimed && q.spotsLeft > 1}">
                            <button type="button"
                                    class="btn btn-outline btn-sm js-squad-btn"
                                    onclick="openSquadModal('${q.id}', '${q.title}', ${q.spotsLeft})">
                                Squad Claim
                            </button>
                        </c:if>

                        <c:choose>
                            <c:when test="${isClaimed}">
                                <button type="button" class="btn btn-claimed btn-sm js-claim-btn" disabled>
                                    &#10003; ${q.skillGated ? 'Skill Claimed' : 'Spot Locked'}
                                </button>
                            </c:when>
                            <c:when test="${isPending}">
                                <button type="button" class="btn btn-pending btn-sm js-claim-btn" disabled>
                                    &#9203; Proof Sent
                                </button>
                            </c:when>
                            <c:when test="${q.spotsLeft <= 0}">
                                <button type="button" class="btn btn-outline btn-sm" disabled>Filled</button>
                            </c:when>
                            <c:when test="${q.skillGated && !unlocked}">
                                <button type="button"
                                        class="btn btn-amber btn-sm js-claim-btn"
                                        onclick="claimQuest('${q.id}')">
                                    Drop Proof to Claim
                                </button>
                            </c:when>
                            <c:when test="${q.skillGated && unlocked}">
                                <button type="button"
                                        class="btn btn-primary btn-sm js-claim-btn"
                                        onclick="claimQuest('${q.id}')">
                                    1-Tap Claim
                                </button>
                            </c:when>
                            <c:otherwise>
                                <button type="button"
                                        class="btn btn-primary btn-sm js-claim-btn"
                                        onclick="claimQuest('${q.id}')">
                                    Claim Shift
                                </button>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </article>
        </c:forEach>
    </section>

</main>

<!-- 1. Full-Screen Vertical Flash Story Drop Overlay -->
<div id="flashStoryModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div id="flashStoryCard" class="story-viewer-card">
        <div>
            <div class="story-progress-track">
                <div id="fsProgress" class="story-progress-fill"></div>
            </div>
            <div class="story-viewer-head">
                <div>
                    <div id="fsPoster" style="font-family:var(--font-mono);font-size:0.78rem;font-weight:700;color:#fff;"></div>
                    <div id="fsTime" style="font-family:var(--font-mono);font-size:0.7rem;color:rgba(255,255,255,0.82);"></div>
                </div>
                <button type="button" class="modal-close" onclick="closeModal('flashStoryModal')">&times;</button>
            </div>
        </div>

        <div class="story-viewer-body">
            <div id="fsEmoji" class="story-viewer-emoji"></div>
            <h3 id="fsHeadline" class="story-viewer-headline"></h3>
            <p id="fsDetail" class="story-viewer-desc"></p>
            <div class="story-viewer-meta">
                <span id="fsPayout" class="story-viewer-chip"></span>
                <span id="fsLocation" class="story-viewer-chip"></span>
            </div>
        </div>

        <div class="story-viewer-footer">
            <button type="button" id="fsClaimBtn" class="btn btn-primary" onclick="claimActiveFlash()" style="box-shadow:3px 3px 0px #FFFFFF;">
                Claim Flash Quest
            </button>
        </div>
    </div>
</div>

<!-- 2. Squad Claim Modal -->
<div id="squadModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div class="modal-box">
        <div class="modal-header">
            <h3 class="modal-title">&#129309; Squad Claim</h3>
            <button type="button" class="modal-close" onclick="closeModal('squadModal')">&times;</button>
        </div>
        <p id="squadQuestTitle" style="font-family:var(--font-heading);font-weight:700;margin-bottom:4px;"></p>
        <p id="squadSpotsInfo" class="section-sub" style="margin-bottom:14px;"></p>

        <form onsubmit="submitSquadClaim(event)">
            <div class="form-group">
                <label class="form-label" for="squadTagsInput">Tag friends to lock spots together (comma-separated)</label>
                <input type="text" id="squadTagsInput" class="form-control" placeholder="@riya.design" value="@riya.design">
            </div>
            <div style="display:flex;justify-content:flex-end;gap:8px;">
                <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('squadModal')">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Lock Squad Spots</button>
            </div>
        </form>
    </div>
</div>

<!-- 3. 1-Tap Sample Proof Drop Modal (Skill-Gate Fallback) -->
<div id="proofModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div class="modal-box">
        <div class="modal-header">
            <h3 class="modal-title">&#128274; 1-Tap Sample Proof Drop</h3>
            <button type="button" class="modal-close" onclick="closeModal('proofModal')">&times;</button>
        </div>
        <p style="font-size:0.85rem;color:var(--muted);margin-bottom:12px;">
            <strong id="proofQuestTitle" style="color:var(--ink);"></strong> requires the verified
            <span id="proofSkillTag" class="pill pill-skill-locked" style="margin:0 3px;"></span> badge.
            Pick a Story Card from your profile grid to request quick approval:
        </p>

        <form onsubmit="submitProofDrop(event)">
            <div class="sample-picker">
                <c:forEach var="story" items="${currentUser.completedStories}" varStatus="st">
                    <c:if test="${st.index < 3}">
                        <label class="sample-option ${st.index == 0 ? 'selected' : ''}" onclick="selectSampleOption(this)">
                            <input type="radio" name="sampleTitle" value="${story.title}" ${st.index == 0 ? 'checked' : ''} style="accent-color:#2B59C3;">
                            <span style="font-size:1.25rem;">${story.emojiIcon}</span>
                            <div>
                                <div style="font-family:var(--font-heading);font-size:0.86rem;font-weight:700;">${story.title}</div>
                                <div style="font-family:var(--font-mono);font-size:0.68rem;color:var(--muted);">${story.categoryTag} &middot; &#8377;${story.payout} &middot; ${story.completedDate}</div>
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
                <input type="text" id="proofNoteInput" class="form-control" placeholder="Free right now, can share draft in 20 mins!">
            </div>

            <div style="display:flex;justify-content:flex-end;gap:8px;">
                <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('proofModal')">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Send Proof &amp; Request Approval</button>
            </div>
        </form>
    </div>
</div>

<!-- 4. Quick "Post a Quest (+)" Modal -->
<div id="postQuestModal" class="modal-backdrop" role="dialog" aria-modal="true">
    <div class="modal-box">
        <div class="modal-header">
            <h3 class="modal-title">&#9889; Post a Quest</h3>
            <button type="button" class="modal-close" onclick="closeModal('postQuestModal')">&times;</button>
        </div>

        <form action="${pageContext.request.contextPath}/create-quest" method="post">
            <div class="form-group">
                <label class="form-label" for="pqTitle">Quest Title</label>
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

            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="pqTime">Time Window</label>
                    <input type="text" id="pqTime" name="timeWindow" class="form-control" placeholder="Due Tomorrow, 5 PM">
                </div>
                <div class="form-group">
                    <label class="form-label" for="pqLoc">Location</label>
                    <input type="text" id="pqLoc" name="location" class="form-control" placeholder="Remote / Canteen Block">
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="pqSpots">Spots Available</label>
                    <input type="number" id="pqSpots" name="totalSpots" class="form-control" value="1" min="1" max="10">
                </div>
                <div class="form-group" style="display:flex;align-items:flex-end;padding-bottom:10px;">
                    <label class="checkbox-row">
                        <input type="checkbox" id="pqSkillGated" name="skillGated" onchange="syncPostQuestForm()" checked style="accent-color:#2B59C3;">
                        Skill-Gate this Quest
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
                    <input type="checkbox" name="squadAllowed" checked style="accent-color:#2B59C3;">
                    Allow Squad Claim (Tag Friends)
                </label>
            </div>

            <div style="display:flex;justify-content:flex-end;gap:8px;margin-top:12px;">
                <button type="button" class="btn btn-outline btn-sm" onclick="closeModal('postQuestModal')">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Drop Quest to Feed</button>
            </div>
        </form>
    </div>
</div>

<script>window.SIDEQUEST_CTX = '${pageContext.request.contextPath}';</script>
<script src="${pageContext.request.contextPath}/assets/js/sidequest.js"></script>
<c:if test="${param.posted == '1'}">
    <script>
        window.addEventListener('DOMContentLoaded', () => {
            showToast('Quest Dropped!', 'Your new quest is now live at the top of the Hustle Feed.');
        });
    </script>
</c:if>
</body>
</html>
