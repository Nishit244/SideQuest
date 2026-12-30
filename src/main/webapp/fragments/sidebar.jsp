<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<div class="sidebar-overlay" id="sidebarOverlay" onclick="toggleSidebar(false)"></div>
<aside class="sidebar" id="appSidebar" aria-label="Primary Sidebar Navigation">
    <div class="sidebar-brand-row">
        <a href="${pageContext.request.contextPath}/home" class="brand-lockup">
            <span class="brand-logo brand-logo-emblem" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" width="22" height="22" style="filter: drop-shadow(0 0 6px rgba(103, 232, 249, 0.55));">
                    <defs>
                        <linearGradient id="sqBoltSidebar" x1="12" y1="2" x2="12" y2="22" gradientUnits="userSpaceOnUse">
                            <stop offset="0%" stop-color="#FFFFFF"/>
                            <stop offset="100%" stop-color="#A5F3FC"/>
                        </linearGradient>
                    </defs>
                    <path d="M13 2L4.5 13.5H11.5L10.5 22L19.5 10.5H12.5L13 2Z" fill="url(#sqBoltSidebar)"/>
                </svg>
            </span>
            <span class="brand-text">
                <span class="brand-name">SideQuest</span>
                <span class="brand-tagline">Campus Collaboration &amp; Quests</span>
            </span>
        </a>
        <button type="button" class="sidebar-close-btn" aria-label="Close sidebar" onclick="toggleSidebar(false)">
            <i data-lucide="x" class="icon-md"></i>
        </button>
    </div>

    <c:set var="isLeadMode" value="${sessionScope.workspaceMode == 'lead'}"/>

    <div class="sidebar-scroll">
        <div id="sidebarNavPeer" style="${isLeadMode ? 'display:none;' : ''}">
            <div class="nav-section-label">Workspace</div>
            <nav class="side-nav">
                <button type="button"
                        class="side-nav-item ${param.page == 'home' && !isLeadMode ? 'active' : ''}"
                        data-nav-view="home"
                        onclick="switchAppView('home', '${pageContext.request.contextPath}/home')">
                    <span class="side-nav-left"><i data-lucide="home" class="icon-sm"></i><span>Home</span></span>
                </button>
                <button type="button"
                        class="side-nav-item"
                        data-nav-view="explore"
                        onclick="switchAppView('explore', '${pageContext.request.contextPath}/home')">
                    <span class="side-nav-left"><i data-lucide="compass" class="icon-sm"></i><span>Explore Gigs</span></span>
                </button>
                <button type="button"
                        class="side-nav-item"
                        data-nav-view="events"
                        onclick="switchAppView('events', '${pageContext.request.contextPath}/home')">
                    <span class="side-nav-left"><i data-lucide="calendar-days" class="icon-sm"></i><span>Campus Events</span></span>
                    <span class="nav-badge emerald">5</span>
                </button>
                <button type="button"
                        class="side-nav-item"
                        data-nav-view="squads"
                        onclick="switchAppView('squads', '${pageContext.request.contextPath}/home')">
                    <span class="side-nav-left"><i data-lucide="users" class="icon-sm"></i><span>Squads</span></span>
                    <span class="nav-badge" id="sidebarSquadBadge">${not empty squadRequests ? fn:length(squadRequests) : 4}</span>
                </button>
                <button type="button"
                        class="side-nav-item"
                        data-nav-view="communities"
                        onclick="switchAppView('communities', '${pageContext.request.contextPath}/home')">
                    <span class="side-nav-left"><i data-lucide="globe" class="icon-sm"></i><span>Communities</span></span>
                    <span class="nav-badge">${not empty communities ? fn:length(communities) : 5}</span>
                </button>
                <button type="button"
                        class="side-nav-item"
                        data-nav-view="applications"
                        onclick="switchAppView('applications', '${pageContext.request.contextPath}/home')">
                    <span class="side-nav-left"><i data-lucide="file-text" class="icon-sm"></i><span>My Applications</span></span>
                    <span class="nav-badge">${not empty myApplicationsCount ? myApplicationsCount : 0}</span>
                </button>
                <button type="button"
                        class="side-nav-item"
                        data-nav-view="earnings"
                        onclick="switchAppView('earnings', '${pageContext.request.contextPath}/home')">
                    <span class="side-nav-left"><i data-lucide="award" class="icon-sm"></i><span>Rank &amp; Points</span></span>
                </button>
                <a href="${pageContext.request.contextPath}/profile?handle=${currentUser.handle}"
                   class="side-nav-item ${param.page == 'profile' ? 'active' : ''}">
                    <span class="side-nav-left"><i data-lucide="user-check" class="icon-sm"></i><span>My Profile</span></span>
                </a>
            </nav>
        </div>

        <div id="sidebarNavLead" style="${!isLeadMode ? 'display:none;' : ''}">
            <div class="nav-section-label">Organizer Workspace</div>
            <nav class="side-nav">
                <button type="button"
                        class="side-nav-item"
                        data-nav-view="post-quest"
                        onclick="openPostGigFromAnywhere('${pageContext.request.contextPath}/home')">
                    <span class="side-nav-left"><i data-lucide="plus-circle" class="icon-sm"></i><span>Post a Quest</span></span>
                </button>
                <button type="button"
                        class="side-nav-item ${param.page == 'home' && isLeadMode ? 'active' : ''}"
                        data-nav-view="organizer"
                        onclick="switchAppView('organizer', '${pageContext.request.contextPath}/home?mode=lead')">
                    <span class="side-nav-left"><i data-lucide="clipboard-list" class="icon-sm"></i><span>Manage Posts</span></span>
                    <span class="nav-badge">${not empty myPostedQuests ? fn:length(myPostedQuests) : 0}</span>
                </button>
                <button type="button"
                        class="side-nav-item"
                        data-nav-view="squads"
                        onclick="switchAppView('squads', '${pageContext.request.contextPath}/home?mode=lead&amp;view=squads')">
                    <span class="side-nav-left"><i data-lucide="users" class="icon-sm"></i><span>Squad Requests</span></span>
                    <span class="nav-badge">${not empty squadRequests ? fn:length(squadRequests) : 4}</span>
                </button>
                <button type="button"
                        class="side-nav-item"
                        data-nav-view="events"
                        onclick="switchAppView('events', '${pageContext.request.contextPath}/home?mode=lead&amp;view=events')">
                    <span class="side-nav-left"><i data-lucide="calendar-days" class="icon-sm"></i><span>Club Events</span></span>
                    <span class="nav-badge emerald">5</span>
                </button>
                <a href="${pageContext.request.contextPath}/profile?handle=${currentUser.handle}"
                   class="side-nav-item ${param.page == 'profile' ? 'active' : ''}">
                    <span class="side-nav-left"><i data-lucide="user-check" class="icon-sm"></i><span>My Profile</span></span>
                </a>
            </nav>
        </div>

        <c:if test="${not empty currentUser and currentUser.lead}">
            <div>
                <div class="nav-section-label">For Club Leads &amp; Organizers</div>
                <button type="button"
                        class="organizer-post-btn"
                        onclick="openPostGigFromAnywhere('${pageContext.request.contextPath}/home')">
                    <i data-lucide="plus-circle" class="icon-sm"></i>
                    <span>Post a Quest</span>
                </button>
            </div>
        </c:if>

        <c:if test="${param.page == 'home'}">
            <div>
                <div class="nav-section-label">Demo Mode</div>
                <button type="button"
                        id="skillDemoToggle"
                        class="sidebar-demo-btn ${testWithoutSkill ? 'active' : ''}"
                        onclick="toggleSkillDemo()"
                        title="Simulate claiming a skill-gated gig without having the verified skill tag">
                    <span style="display:inline-flex;align-items:center;gap:6px;">
                        <i data-lucide="shield-off" class="icon-xs"></i>
                        <span>Test Without Skill</span>
                    </span>
                    <span class="toggle-pill"></span>
                </button>
            </div>
        </c:if>
    </div>

    <div class="sidebar-footer">
        <div class="sidebar-user-card">
            <span class="avatar-circle sm">${not empty currentUser.avatarInitials ? currentUser.avatarInitials : 'SQ'}</span>
            <div class="sidebar-user-meta">
                <div class="sidebar-user-name">${not empty currentUser.displayName ? currentUser.displayName : 'Guest Explorer'}</div>
                <div class="sidebar-user-role">${not empty currentUser.handle ? currentUser.handle : 'Not signed in'}</div>
            </div>
        </div>
        <c:choose>
            <c:when test="${sessionScope.loggedIn or sessionScope.demoMode or not empty sessionScope.userHandle}">
                <form method="post" action="${pageContext.request.contextPath}/logout" style="margin:0;">
                    <button type="submit" class="sidebar-switch-btn">
                        <i data-lucide="log-out" class="icon-xs"></i>
                        <span>Sign out</span>
                    </button>
                </form>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/auth" class="sidebar-switch-btn">
                    <i data-lucide="log-in" class="icon-xs"></i>
                    <span>Sign in / Create account</span>
                </a>
            </c:otherwise>
        </c:choose>
    </div>
</aside>
