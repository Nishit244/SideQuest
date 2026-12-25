<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<div class="sidebar-overlay" id="sidebarOverlay" onclick="toggleSidebar(false)"></div>
<aside class="sidebar" id="appSidebar" aria-label="Primary Sidebar Navigation">
    <div class="sidebar-brand-row">
        <a href="${pageContext.request.contextPath}/home" class="brand-lockup">
            <span class="brand-logo"><i data-lucide="compass"></i></span>
            <span class="brand-text">
                <span class="brand-name">SideQuest</span>
                <span class="brand-tagline">Campus Micro-Gigs</span>
            </span>
        </a>
        <button type="button" class="sidebar-close-btn" aria-label="Close sidebar" onclick="toggleSidebar(false)">
            <i data-lucide="x" class="icon-md"></i>
        </button>
    </div>

    <div class="role-switcher" role="group" aria-label="Switch workspace role">
        <button type="button" class="role-btn active" id="roleStudentBtn" onclick="switchRole('Student')">Student</button>
        <button type="button" class="role-btn" id="roleEmployerBtn" onclick="switchRole('Employer')">Employer</button>
    </div>

    <div class="sidebar-scroll">
        <div>
            <div class="nav-section-label">Workspace</div>
            <nav class="side-nav">
                <button type="button"
                        class="side-nav-item ${param.page == 'home' ? 'active' : ''}"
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
                        data-nav-view="applications"
                        onclick="switchAppView('applications', '${pageContext.request.contextPath}/home')">
                    <span class="side-nav-left"><i data-lucide="file-text" class="icon-sm"></i><span>My Applications</span></span>
                    <span class="nav-badge">4</span>
                </button>
                <button type="button"
                        class="side-nav-item"
                        data-nav-view="earnings"
                        onclick="switchAppView('earnings', '${pageContext.request.contextPath}/home')">
                    <span class="side-nav-left"><i data-lucide="wallet" class="icon-sm"></i><span>Earnings</span></span>
                </button>
                <a href="${pageContext.request.contextPath}/profile?handle=${currentUser.handle}"
                   class="side-nav-item ${param.page == 'profile' ? 'active' : ''}">
                    <span class="side-nav-left"><i data-lucide="user-check" class="icon-sm"></i><span>My Profile</span></span>
                </a>
            </nav>
        </div>

        <div>
            <div class="nav-section-label">For Organizers</div>
            <button type="button"
                    class="organizer-post-btn"
                    onclick="openPostGigFromAnywhere('${pageContext.request.contextPath}/home')">
                <i data-lucide="plus-circle" class="icon-sm"></i>
                <span>Post a Gig</span>
            </button>
        </div>

        <c:if test="${param.page == 'home'}">
            <div>
                <div class="nav-section-label">Demo Utility</div>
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
            <span class="avatar-circle sm">${not empty currentUser.avatarInitials ? currentUser.avatarInitials : 'S2'}</span>
            <div class="sidebar-user-meta">
                <div class="sidebar-user-name">${not empty currentUser.displayName ? currentUser.displayName : 'Student #2481'}</div>
                <div class="sidebar-user-role">${not empty currentUser.handle ? currentUser.handle : 'Campus Member'}</div>
            </div>
        </div>
        <button type="button"
                class="sidebar-switch-btn"
                data-handle="${not empty currentUser.handle ? currentUser.handle : 'Student #2481'}"
                onclick="showToast('Switch Account', 'Signed in as ' + this.dataset.handle + ' (Campus Demo Mode).')">
            <i data-lucide="log-out" class="icon-xs"></i>
            <span>Sign out / Switch account</span>
        </button>

    </div>
</aside>
