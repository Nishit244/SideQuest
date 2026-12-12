<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<nav class="navbar">
    <div class="navbar-inner">
        <div class="nav-left">
            <a href="${pageContext.request.contextPath}/home" class="brand">
                <span class="brand-mark">&#9889;</span>
                <span>SideQuest</span>
            </a>
            <span class="brand-badge">[MUMBAI BETA]</span>
        </div>

        <div class="nav-center">
            <a href="${pageContext.request.contextPath}/home" class="nav-link ${param.page == 'home' ? 'active' : ''}">Feed</a>
            <a href="${pageContext.request.contextPath}/profile?handle=${currentUser.handle}" class="nav-link ${param.page == 'profile' ? 'active' : ''}">Story Profile</a>
        </div>

        <div class="nav-actions">
            <button type="button"
                    id="skillDemoToggle"
                    class="demo-toggle ${testWithoutSkill ? 'active' : ''}"
                    onclick="toggleSkillDemo()"
                    title="Simulate claiming a skill-gated gig without having the verified skill tag">
                <span>Test Without Skill</span>
                <span class="toggle-dot"></span>
            </button>

            <c:if test="${param.page == 'home'}">
                <button type="button" class="btn btn-primary btn-sm" onclick="openModal('postQuestModal'); syncPostQuestForm();">
                    + Post a Quest
                </button>
            </c:if>

            <a href="${pageContext.request.contextPath}/profile?handle=${currentUser.handle}" class="user-pill" title="${currentUser.liveStatus}">
                <span class="avatar-xs">${currentUser.avatarInitials}</span>
                <span>${currentUser.handle}</span>
                <span class="status-dot"></span>
            </a>
        </div>
    </div>
</nav>
