<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<nav class="bottom-nav" aria-label="Mobile navigation">
    <div class="bottom-nav-inner">
        <button type="button"
                class="bottom-nav-item ${param.page == 'home' ? 'active' : ''}"
                data-nav-view="home"
                onclick="switchAppView('home', '${pageContext.request.contextPath}/home')">
            <i data-lucide="home" class="icon-md"></i>
            <span>Home</span>
        </button>
        <button type="button"
                class="bottom-nav-item"
                data-nav-view="explore"
                onclick="switchAppView('explore', '${pageContext.request.contextPath}/home')">
            <i data-lucide="compass" class="icon-md"></i>
            <span>Explore</span>
        </button>
        <button type="button"
                class="bottom-nav-item"
                data-nav-view="events"
                onclick="switchAppView('events', '${pageContext.request.contextPath}/home')">
            <i data-lucide="calendar-days" class="icon-md"></i>
            <span>Events</span>
        </button>
        <button type="button"
                class="bottom-nav-item"
                data-nav-view="applications"
                onclick="switchAppView('applications', '${pageContext.request.contextPath}/home')">
            <i data-lucide="file-text" class="icon-md"></i>
            <span>Applied</span>
        </button>
        <a href="${pageContext.request.contextPath}/profile?handle=${currentUser.handle}"
           class="bottom-nav-item ${param.page == 'profile' ? 'active' : ''}">
            <i data-lucide="user" class="icon-md"></i>
            <span>Profile</span>
        </a>
    </div>
</nav>
