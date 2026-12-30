<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<header class="topbar">
    <div class="topbar-left">
        <button type="button" class="mobile-menu-btn" aria-label="Open menu" onclick="toggleSidebar(true)">
            <i data-lucide="menu"></i>
        </button>

        <div class="topbar-search">
            <span class="topbar-search-icon" aria-hidden="true">
                <i data-lucide="search" class="icon-sm"></i>
            </span>
            <input type="search"
                   id="questSearchInput"
                   class="topbar-search-input"
                   placeholder="Search squads, skills, clubs, or quests..."
                   autocomplete="off"
                   oninput="filterQuestCards()">
            <span class="kbd-pill">Ctrl K</span>
        </div>
    </div>

    <div class="topbar-right">
        <c:choose>
            <c:when test="${sessionScope.loggedIn or sessionScope.demoMode or not empty sessionScope.userHandle}">
                <c:set var="userRank" value="${not empty currentUser ? currentUser.rank : 'C3'}"/>
                <div class="aura-pill" title="${userRank}">
                    <i data-lucide="award" class="icon-xs"></i>
                    <span>${userRank}</span>
                </div>

                <div class="notif-wrap" id="notifWrap">
                    <button type="button"
                            class="topbar-icon-btn"
                            id="notifBellBtn"
                            title="Notifications"
                            aria-label="Notifications"
                            aria-expanded="false"
                            aria-controls="notifDropdown"
                            onclick="toggleNotificationsDropdown(event)">
                        <i data-lucide="bell" class="icon-sm"></i>
                        <span class="notif-badge" id="notifBadge" style="display:none;">0</span>
                    </button>
                    <div class="notif-dropdown" id="notifDropdown" role="menu" aria-label="Unread messages">
                        <div class="notif-dropdown-head">
                            <strong>Messages</strong>
                            <span id="notifDropdownCount" class="section-sub"></span>
                        </div>
                        <div class="notif-dropdown-list" id="notifDropdownList">
                            <div class="notif-empty">All caught up</div>
                        </div>
                    </div>
                </div>

                <a href="${pageContext.request.contextPath}/profile?handle=${currentUser.handle}"
                   class="topbar-avatar-link"
                   title="View My Profile">
                    <span class="avatar-circle sm">${not empty currentUser.avatarInitials ? currentUser.avatarInitials : 'SQ'}</span>
                </a>
            </c:when>
            <c:otherwise>
                <a class="topbar-auth-btn" href="${pageContext.request.contextPath}/auth">Log in</a>
                <a class="topbar-auth-btn primary" href="${pageContext.request.contextPath}/auth?mode=register">Sign up</a>
            </c:otherwise>
        </c:choose>
    </div>
</header>
