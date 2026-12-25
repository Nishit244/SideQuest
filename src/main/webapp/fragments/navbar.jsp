<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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
                   placeholder="Search gigs, skills, clubs, or events..."
                   autocomplete="off"
                   oninput="filterQuestCards()">
            <span class="kbd-pill">Ctrl K</span>
        </div>
    </div>

    <div class="topbar-right">
        <span class="role-indicator-pill" id="roleIndicatorPill">
            <span class="role-indicator-dot"></span>
            <span id="roleIndicatorText">Student</span>
        </span>

        <div class="wallet-pill" title="Verified Campus Wallet">
            <i data-lucide="wallet" class="icon-xs"></i>
            <span>&#8377;${currentUser.totalEarned > 0 ? currentUser.totalEarned : '14,650'}</span>
        </div>

        <button type="button"
                class="topbar-icon-btn"
                title="Notifications"
                aria-label="Notifications"
                onclick="showToast('All caught up', 'New verified campus gigs and event roles drop every morning.')">
            <i data-lucide="bell" class="icon-sm"></i>
            <span class="notif-dot"></span>
        </button>

        <a href="${pageContext.request.contextPath}/profile?handle=${currentUser.handle}"
           class="topbar-avatar-link"
           title="View My Profile">
            <span class="avatar-circle sm">${not empty currentUser.avatarInitials ? currentUser.avatarInitials : 'SQ'}</span>
        </a>

        <c:choose>
            <c:when test="${not empty sessionScope.userHandle}">
                <form method="post" action="${pageContext.request.contextPath}/logout" class="nav-logout-form">
                    <button type="submit" class="topbar-icon-btn" title="Log out" aria-label="Log out">Log out</button>
                </form>
            </c:when>
            <c:otherwise>
                <a class="topbar-icon-btn" href="${pageContext.request.contextPath}/auth">Log in</a>
                <a class="topbar-icon-btn" href="${pageContext.request.contextPath}/auth?mode=register">Sign up</a>
            </c:otherwise>
        </c:choose>
    </div>
</header>
