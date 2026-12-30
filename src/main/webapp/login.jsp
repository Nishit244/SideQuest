<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Log in &mdash; SideQuest</title>
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Cdefs%3E%3ClinearGradient id='bg' x1='0' y1='0' x2='1' y2='1'%3E%3Cstop offset='0%25' stop-color='%234055E8'/%3E%3Cstop offset='100%25' stop-color='%2306B6D4'/%3E%3C/linearGradient%3E%3ClinearGradient id='bolt' x1='16' y1='5.5' x2='16' y2='26.5' gradientUnits='userSpaceOnUse'%3E%3Cstop offset='0%25' stop-color='%23FFFFFF'/%3E%3Cstop offset='100%25' stop-color='%23A5F3FC'/%3E%3C/linearGradient%3E%3C/defs%3E%3Crect width='32' height='32' rx='8' fill='url(%23bg)'/%3E%3Cpath d='M17.2 5.5L8.2 17.5H15.2L14.2 26.5L23.8 14.5H16.8L17.2 5.5Z' fill='url(%23bolt)'/%3E%3C/svg%3E">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        *, *::before, *::after {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        html, body {
            height: 100vh;
            width: 100%;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: #E4E8F5;
            color: #0F172A;
            overflow: hidden;
            -webkit-font-smoothing: antialiased;
        }

        .auth-shell {
            display: grid;
            grid-template-columns: 1fr 1fr;
            height: 100vh;
            width: 100%;
            max-width: 100%;
            overflow: hidden;
            box-sizing: border-box;
        }

        /* Left Brand Panel */
        .auth-brand {
            background: linear-gradient(155deg, #1E3A8A 0%, #1E2A78 55%, #0F172A 100%);
            background-image:
                radial-gradient(circle at 18% 16%, rgba(129, 140, 248, 0.30) 0%, transparent 46%),
                radial-gradient(circle at 86% 84%, rgba(6, 182, 212, 0.24) 0%, transparent 48%),
                linear-gradient(155deg, #1E3A8A 0%, #1E2A78 55%, #0F172A 100%);
            color: #FFFFFF;
            padding: 40px 56px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            position: relative;
            overflow: hidden;
            min-width: 0;
        }

        .auth-dot-grid {
            position: absolute;
            inset: 0;
            background-image: radial-gradient(rgba(255, 255, 255, 0.08) 1px, transparent 1px);
            background-size: 26px 26px;
            mask-image: radial-gradient(circle at 42% 45%, rgba(0, 0, 0, 0.9) 0%, transparent 82%);
            -webkit-mask-image: radial-gradient(circle at 42% 45%, rgba(0, 0, 0, 0.9) 0%, transparent 82%);
            pointer-events: none;
            z-index: 0;
        }

        .auth-preview-chip {
            margin-top: 22px;
            display: inline-flex;
            align-items: center;
            gap: 10px;
            padding: 10px 14px;
            border-radius: 14px;
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(165, 243, 252, 0.28);
            backdrop-filter: blur(12px);
            box-shadow: 0 12px 30px rgba(15, 23, 42, 0.26);
            font-size: 12.5px;
            font-weight: 600;
            color: #F8FAFC;
            width: fit-content;
            transition: transform 0.25s cubic-bezier(0.22, 1, 0.36, 1), border-color 0.25s ease, background 0.25s ease;
        }

        .auth-preview-chip:hover {
            transform: translateY(-2px) rotate(-1deg);
            background: rgba(255, 255, 255, 0.16);
            border-color: rgba(165, 243, 252, 0.55);
        }

        .auth-preview-icon {
            width: 28px;
            height: 28px;
            border-radius: 9px;
            background: rgba(32, 167, 131, 0.28);
            border: 1px solid rgba(110, 231, 183, 0.45);
            color: #6EE7B7;
            display: grid;
            place-items: center;
            flex-shrink: 0;
        }

        .auth-preview-sub {
            display: block;
            font-size: 11px;
            font-weight: 500;
            color: rgba(226, 232, 240, 0.8);
            margin-top: 1px;
        }

        .auth-orb {
            position: absolute;
            border-radius: 50%;
            filter: blur(54px);
            pointer-events: none;
            opacity: 0.45;
            z-index: 0;
            animation: orbFloat 9s ease-in-out infinite alternate;
        }
        .auth-orb.orb-1 {
            width: 340px;
            height: 340px;
            top: 24%;
            left: 14%;
            opacity: 0.28;
            background: radial-gradient(circle, rgba(99, 102, 241, 0.85), rgba(34, 211, 238, 0.18) 55%, transparent 75%);
        }
        .auth-orb.orb-2 {
            display: none;
        }
        @keyframes orbFloat {
            from { transform: translate(0, 0) scale(1); }
            to { transform: translate(18px, 22px) scale(1.08); }
        }
        .auth-brand > *:not(.auth-orb):not(.auth-dot-grid) {
            position: relative;
            z-index: 1;
        }

        .brand-logo {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
            color: #FFFFFF;
            font-weight: 800;
            font-size: 18px;
            letter-spacing: -0.02em;
            width: fit-content;
        }

        .brand-logo-icon {
            width: 36px;
            height: 36px;
            border-radius: 10px;
            background: rgba(255, 255, 255, 0.18);
            border: 1px solid rgba(255, 255, 255, 0.24);
            backdrop-filter: blur(8px);
            display: grid;
            place-items: center;
        }

        .brand-copy {
            max-width: 440px;
            margin-top: auto;
            margin-bottom: auto;
            transform: translateY(-24px);
        }

        .brand-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 12px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            border: 1px solid rgba(255, 255, 255, 0.18);
            font-size: 12px;
            font-weight: 600;
            letter-spacing: 0.01em;
            margin-bottom: 18px;
        }

        .brand-copy h1 {
            font-size: clamp(28px, 3vw, 40px);
            line-height: 1.12;
            font-weight: 800;
            letter-spacing: -0.03em;
            margin-bottom: 14px;
        }

        .brand-copy p {
            font-size: 15px;
            line-height: 1.55;
            color: rgba(255, 255, 255, 0.85);
        }

        .brand-stats {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .stat-chip {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 9px 14px;
            border-radius: 12px;
            background: rgba(255, 255, 255, 0.12);
            border: 1px solid rgba(255, 255, 255, 0.18);
            font-size: 13px;
            font-weight: 500;
            white-space: nowrap;
            transition: transform 0.18s ease, background 0.18s ease, border-color 0.18s ease;
        }

        .stat-chip:hover {
            transform: translateY(-3px);
            background: rgba(255, 255, 255, 0.2);
            border-color: rgba(165, 243, 252, 0.5);
        }

        /* Right Form Panel */
        .auth-panel {
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 16px 24px;
            background: #E4E8F5;
            min-width: 0;
            width: 100%;
            height: 100vh;
            box-sizing: border-box;
            overflow: hidden;
        }

        .auth-card {
            width: 100%;
            max-width: 424px;
            min-width: 0;
            margin: 0 auto;
            box-sizing: border-box;
            background: #FFFFFF;
            border: 1px solid rgba(203, 213, 225, 0.9);
            border-radius: 20px;
            padding: 24px 28px;
            box-shadow: 0 20px 50px rgba(15, 23, 42, 0.08);
        }

        .auth-card-brand {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            color: #0F172A;
            font-weight: 800;
            font-size: 16px;
            letter-spacing: -0.02em;
            margin-bottom: 12px;
        }

        .auth-card-brand svg {
            width: 24px;
            height: 24px;
            display: block;
            flex-shrink: 0;
        }

        .auth-tabs {
            position: relative;
            display: grid;
            grid-template-columns: 1fr 1fr;
            background: #EDF0F9;
            border-radius: 12px;
            padding: 4px;
            margin-bottom: 14px;
            isolation: isolate;
        }

        .auth-tabs-indicator {
            position: absolute;
            top: 4px;
            left: 4px;
            width: calc(50% - 4px);
            height: calc(100% - 8px);
            border-radius: 9px;
            background: #FFFFFF;
            box-shadow: 0 2px 6px rgba(15, 23, 42, 0.09);
            transition: transform 0.24s cubic-bezier(0.22, 1, 0.36, 1);
            z-index: 0;
        }

        .auth-tabs.is-register .auth-tabs-indicator {
            transform: translateX(100%);
        }

        .auth-tab {
            position: relative;
            z-index: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            height: 34px;
            border-radius: 9px;
            font-size: 13px;
            font-weight: 600;
            color: #64748B;
            text-decoration: none;
            transition: color 0.18s ease;
        }

        .auth-tab.active {
            background: transparent;
            color: #0F172A;
            box-shadow: none;
        }

        .auth-header {
            margin-bottom: 14px;
        }

        .auth-header h2 {
            font-size: 20px;
            font-weight: 800;
            letter-spacing: -0.025em;
            color: #0F172A;
            margin-bottom: 3px;
        }

        .auth-header p {
            font-size: 13px;
            color: #6B7280;
        }

        .alert-error {
            display: flex;
            align-items: flex-start;
            gap: 8px;
            background: #FEF2F2;
            border: 1px solid #FECACA;
            color: #B91C1C;
            font-size: 12.5px;
            font-weight: 500;
            line-height: 1.4;
            padding: 10px 12px;
            border-radius: 10px;
            margin-bottom: 14px;
            animation: authShake 0.36s ease;
        }

        @keyframes authShake {
            0%, 100% { transform: translateX(0); }
            20%, 60% { transform: translateX(-5px); }
            40%, 80% { transform: translateX(5px); }
        }

        .field {
            margin-bottom: 11px;
        }

        .field label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            color: #374151;
            margin-bottom: 4px;
        }

        .input-wrap {
            position: relative;
            display: flex;
            align-items: center;
        }

        .input-icon {
            position: absolute;
            left: 12px;
            color: #9CA3AF;
            pointer-events: none;
            width: 16px;
            height: 16px;
        }

        .input-wrap input {
            width: 100%;
            height: 40px;
            padding: 0 38px 0 36px;
            border-radius: 10px;
            border: 1.5px solid #CBD5E1;
            background: #F8FAFC;
            color: #0F172A;
            font-size: 13px;
            font-family: inherit;
            outline: none;
            transition: border-color 0.16s ease, box-shadow 0.16s ease, background 0.16s ease;
        }

        .input-wrap input::placeholder {
            color: #94A3B8;
        }

        .input-wrap input:focus {
            background: #FFFFFF;
            border-color: #4055E8;
            box-shadow: 0 0 0 3.5px rgba(64, 85, 232, 0.16);
        }

        .toggle-pw {
            position: absolute;
            right: 8px;
            width: 28px;
            height: 28px;
            border: none;
            background: transparent;
            color: #6B7280;
            border-radius: 7px;
            cursor: pointer;
            display: grid;
            place-items: center;
            transition: background 0.15s ease, color 0.15s ease;
        }

        .toggle-pw:hover {
            background: #EDF0F9;
            color: #0F172A;
        }

        .btn-primary {
            width: 100%;
            height: 41px;
            margin-top: 2px;
            border: none;
            border-radius: 11px;
            background: #1E2A78;
            color: #FFFFFF;
            font-size: 13.5px;
            font-weight: 600;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: transform 0.12s ease, background 0.16s ease, box-shadow 0.16s ease;
            box-shadow: 0 4px 12px rgba(30, 42, 120, 0.24);
        }

        .btn-primary:hover {
            background: #3346D1;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(64, 85, 232, 0.28);
        }

        .btn-primary:active {
            transform: translateY(0);
        }

        .divider {
            display: flex;
            align-items: center;
            gap: 10px;
            margin: 16px 0;
            color: #9CA3AF;
            font-size: 12px;
        }

        .divider::before, .divider::after {
            content: '';
            flex: 1;
            height: 1px;
            background: #E5E7EB;
        }

        .btn-demo {
            width: 100%;
            height: 40px;
            border-radius: 11px;
            border: 1.5px solid #CBD5E1;
            background: #F8FAFC;
            color: #334155;
            font-size: 13px;
            font-weight: 600;
            font-family: inherit;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: border-color 0.15s ease, background 0.15s ease, color 0.15s ease;
        }

        .btn-demo:hover {
            border-color: #4055E8;
            color: #3346D1;
            background: #EEF1FD;
            transform: translateY(-1px);
            box-shadow: 0 4px 10px rgba(64, 85, 232, 0.12);
        }

        .demo-hint {
            margin-top: 8px;
            text-align: center;
            font-size: 11.5px;
            color: #64748B;
        }

        .auth-footer {
            margin-top: 12px;
            text-align: center;
            font-size: 12.5px;
            color: #64748B;
        }

        .auth-footer a {
            color: #1E2A78;
            font-weight: 600;
            text-decoration: none;
        }

        .auth-footer a:hover {
            text-decoration: underline;
        }

        @media (max-width: 860px) {
            html, body { height: auto; min-height: 100%; overflow-y: auto; overflow-x: hidden; }
            .auth-shell { grid-template-columns: 1fr; height: auto; min-height: 100vh; overflow: visible; }
            .auth-brand { display: none; }
            .auth-panel { height: auto; min-height: 100vh; padding: 24px 16px; overflow: visible; }
        }

        .auth-pane { display: none; animation: authFade 0.2s ease; }
        .auth-pane.active { display: block; }
        @keyframes authFade {
            from { opacity: 0; transform: translateY(4px); }
            to { opacity: 1; transform: translateY(0); }
        }
        button.auth-tab {
            border: none;
            background: transparent;
            font-family: inherit;
            cursor: pointer;
        }
        .field-row-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
        .field input.no-right { padding-right: 12px; }
        .role-cards { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-bottom: 14px; }
        .role-option {
            position: relative;
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            gap: 4px;
            padding: 11px 12px;
            border-radius: 11px;
            border: 1.5px solid #CBD5E1;
            background: #FFFFFF;
            cursor: pointer;
            transition: border-color 0.15s ease, background 0.15s ease, box-shadow 0.15s ease;
        }
        .role-option input { position: absolute; opacity: 0; pointer-events: none; }
        .role-option-title {
            display: block;
            width: 100%;
            font-size: 0.84rem;
            font-weight: 700;
            color: #0F172A;
            line-height: 1.25;
        }
        .role-option-title svg,
        .role-option-title i {
            vertical-align: -2px;
            margin-right: 5px;
        }
        .role-option-desc {
            display: block;
            width: 100%;
            font-size: 0.72rem;
            line-height: 1.3;
            color: #64748B;
        }
        .role-option.selected {
            border-color: #4055E8;
            background: #EEF1FD;
            box-shadow: 0 0 0 2px rgba(64, 85, 232, 0.16), 0 4px 12px rgba(64, 85, 232, 0.1);
        }
        .role-option.selected .role-option-title { color: #3346D1; }
        .role-check {
            position: absolute;
            top: 9px;
            right: 9px;
            width: 17px;
            height: 17px;
            border-radius: 50%;
            background: #4055E8;
            color: #FFFFFF;
            display: grid;
            place-items: center;
            opacity: 0;
            transform: scale(0.7);
            transition: opacity 0.16s ease, transform 0.16s ease;
            box-shadow: 0 0 0 3px rgba(64, 85, 232, 0.18);
        }
        .role-option.selected .role-check {
            opacity: 1;
            transform: scale(1);
        }
        .demo-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
        .btn-demo-sm { height: 38px; font-size: 12px; padding: 0 10px; }
        .inline-validation-msg {
            display: none;
            font-size: 12px;
            font-weight: 600;
            color: #E11D48;
            background: #FFE4E6;
            border: 1px solid rgba(225, 29, 72, 0.22);
            border-radius: 8px;
            padding: 8px 10px;
            margin-bottom: 12px;
        }
        .inline-validation-msg.visible { display: block; }
        @media (max-width: 520px) {
            .field-row-2, .role-cards, .demo-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <div class="auth-shell">
        <!-- Left Brand Side -->
        <aside class="auth-brand">
            <span class="auth-dot-grid" aria-hidden="true"></span>
            <span class="auth-orb orb-1" aria-hidden="true"></span>
            <span class="auth-orb orb-2" aria-hidden="true"></span>
            <a href="${pageContext.request.contextPath}/auth" class="brand-logo">
                <span class="brand-logo-icon">
                    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" width="22" height="22" style="filter: drop-shadow(0 0 6px rgba(103, 232, 249, 0.55));">
                        <defs>
                            <linearGradient id="sqBoltLogin" x1="12" y1="2" x2="12" y2="22" gradientUnits="userSpaceOnUse">
                                <stop offset="0%" stop-color="#FFFFFF"/>
                                <stop offset="100%" stop-color="#A5F3FC"/>
                            </linearGradient>
                        </defs>
                        <path d="M13 2L4.5 13.5H11.5L10.5 22L19.5 10.5H12.5L13 2Z" fill="url(#sqBoltLogin)"/>
                    </svg>
                </span>
                <span>SideQuest</span>
            </a>

            <div class="brand-copy">
                <div class="brand-pill">
                    <i data-lucide="sparkles" style="width: 13px; height: 13px;"></i>
                    <span>Campus Micro-Gigs &amp; Shifts</span>
                </div>
                <h1>Pick up paid quests between lectures.</h1>
                <p>Find verified event crew roles, quick design gigs, and weekend shifts &mdash; claim in one tap and track your points.</p>
            </div>

            <div class="brand-stats">
                <div class="stat-chip">
                    <i data-lucide="shield-check" style="width: 15px; height: 15px;"></i>
                    <span>Verified Clubs</span>
                </div>
                <div class="stat-chip">
                    <i data-lucide="zap" style="width: 15px; height: 15px;"></i>
                    <span>Instant Claims</span>
                </div>
                <div class="stat-chip">
                    <i data-lucide="award" style="width: 15px; height: 15px;"></i>
                    <span>Points &amp; Stamps</span>
                </div>
            </div>
        </aside>

        <!-- Right Form Side -->
        <main class="auth-panel">
            <div class="auth-card">
                <a href="${pageContext.request.contextPath}/auth" class="auth-card-brand">
                    <svg viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg" width="26" height="26" aria-hidden="true" style="filter: drop-shadow(0 0 6px rgba(103, 232, 249, 0.55));">
                        <defs>
                            <linearGradient id="sqBadgeLoginCard" x1="0" y1="0" x2="32" y2="32" gradientUnits="userSpaceOnUse">
                                <stop offset="0%" stop-color="#4055E8"/>
                                <stop offset="100%" stop-color="#06B6D4"/>
                            </linearGradient>
                            <linearGradient id="sqBoltLoginCard" x1="16" y1="5.5" x2="16" y2="26.5" gradientUnits="userSpaceOnUse">
                                <stop offset="0%" stop-color="#FFFFFF"/>
                                <stop offset="100%" stop-color="#A5F3FC"/>
                            </linearGradient>
                        </defs>
                        <rect width="32" height="32" rx="8" fill="url(#sqBadgeLoginCard)"/>
                        <path d="M17.2 5.5L8.2 17.5H15.2L14.2 26.5L23.8 14.5H16.8L17.2 5.5Z" fill="url(#sqBoltLoginCard)"/>
                    </svg>
                    <span>SideQuest</span>
                </a>
                <c:set var="isRegMode" value="${authMode == 'register'}"/>
                <div class="auth-tabs ${isRegMode ? 'is-register' : ''}" id="authTabsWrap" role="tablist">
                    <span class="auth-tabs-indicator" aria-hidden="true"></span>
                    <button type="button" class="auth-tab ${!isRegMode ? 'active' : ''}" id="tabLoginBtn" role="tab" aria-selected="${!isRegMode}" onclick="switchAuthTab('login')">Log in</button>
                    <button type="button" class="auth-tab ${isRegMode ? 'active' : ''}" id="tabRegisterBtn" role="tab" aria-selected="${isRegMode}" onclick="switchAuthTab('register')">Sign up</button>
                </div>

                <div class="auth-header">
                    <h2 id="authHeading">${isRegMode ? 'Create your account' : 'Welcome back'}</h2>
                    <p id="authSubheading">${isRegMode ? 'Join your campus marketplace and start claiming gigs.' : 'Log in to claim your next campus SideQuest.'}</p>
                </div>

                <c:if test="${not empty error}">
                    <div class="alert-error" id="serverAuthError" role="alert">
                        <i data-lucide="alert-circle" style="width: 15px; height: 15px; flex-shrink: 0; margin-top: 1px;"></i>
                        <span><c:out value="${error}"/></span>
                    </div>
                </c:if>

                <div class="inline-validation-msg" id="authInlineError" role="alert"></div>

                <!-- LOG IN PANE -->
                <div class="auth-pane ${!isRegMode ? 'active' : ''}" id="paneLogin">
                    <form action="${pageContext.request.contextPath}/auth" method="post" onsubmit="return validateLoginForm(event)">
                        <input type="hidden" name="action" value="login">

                        <div class="field">
                            <label for="identity">Email or handle</label>
                            <div class="input-wrap">
                                <i data-lucide="at-sign" class="input-icon"></i>
                                <input type="text" id="identity" name="identity" class="no-right" placeholder="you@campus.edu or @handle" required autocomplete="username">
                            </div>
                        </div>

                        <div class="field">
                            <label for="password">Password</label>
                            <div class="input-wrap">
                                <i data-lucide="lock" class="input-icon"></i>
                                <input type="password" id="password" name="password" placeholder="Enter your password" required autocomplete="current-password">
                                <button type="button" class="toggle-pw" data-target="password" aria-label="Show password">
                                    <i data-lucide="eye" style="width: 16px; height: 16px;"></i>
                                </button>
                            </div>
                        </div>

                        <button type="submit" class="btn-primary">
                            <span>Log In</span>
                            <i data-lucide="arrow-right" style="width: 16px; height: 16px;"></i>
                        </button>
                    </form>

                    <div class="divider">or try demo mode</div>

                    <div class="demo-grid">
                        <form action="${pageContext.request.contextPath}/auth" method="post" style="margin:0;">
                            <input type="hidden" name="action" value="demo">
                            <input type="hidden" name="demoHandle" value="@aditya.cs">
                            <button type="submit" class="btn-demo btn-demo-sm">
                                <i data-lucide="play-circle" style="width: 15px; height: 15px;"></i>
                                <span>Peer (@aditya.cs)</span>
                            </button>
                        </form>
                        <form action="${pageContext.request.contextPath}/auth" method="post" style="margin:0;">
                            <input type="hidden" name="action" value="demo">
                            <input type="hidden" name="demoHandle" value="@riya.design">
                            <button type="submit" class="btn-demo btn-demo-sm">
                                <i data-lucide="briefcase" style="width: 15px; height: 15px;"></i>
                                <span>Lead (@riya.design)</span>
                            </button>
                        </form>
                    </div>
                </div>

                <!-- SIGN UP PANE -->
                <div class="auth-pane ${isRegMode ? 'active' : ''}" id="paneRegister">
                    <form action="${pageContext.request.contextPath}/auth" method="post" onsubmit="return validateRegisterForm(event)">
                        <input type="hidden" name="action" value="register">

                        <div class="field-row-2">
                            <div class="field">
                                <label for="regName">Full name</label>
                                <div class="input-wrap">
                                    <i data-lucide="user" class="input-icon"></i>
                                    <input type="text" id="regName" name="name" class="no-right" placeholder="Aditya Jena" required minlength="2" maxlength="60" autocomplete="name">
                                </div>
                            </div>
                            <div class="field">
                                <label for="regHandle">Handle</label>
                                <div class="input-wrap">
                                    <i data-lucide="at-sign" class="input-icon"></i>
                                    <input type="text" id="regHandle" name="handle" class="no-right" placeholder="aditya.cs" required minlength="3" maxlength="25" pattern="@?[A-Za-z0-9_.]+">
                                </div>
                            </div>
                        </div>

                        <div class="field">
                            <label for="regEmail">Campus email</label>
                            <div class="input-wrap">
                                <i data-lucide="mail" class="input-icon"></i>
                                <input type="email" id="regEmail" name="email" class="no-right" placeholder="you@campus.edu" required autocomplete="email">
                            </div>
                        </div>

                        <div class="field-row-2">
                            <div class="field">
                                <label for="regPassword">Password</label>
                                <div class="input-wrap">
                                    <i data-lucide="lock" class="input-icon"></i>
                                    <input type="password" id="regPassword" name="password" placeholder="Min 8 chars" required minlength="8" maxlength="128" autocomplete="new-password">
                                    <button type="button" class="toggle-pw" data-target="regPassword" aria-label="Show password">
                                        <i data-lucide="eye" style="width: 15px; height: 15px;"></i>
                                    </button>
                                </div>
                            </div>
                            <div class="field">
                                <label for="regConfirm">Confirm password</label>
                                <div class="input-wrap">
                                    <i data-lucide="shield" class="input-icon"></i>
                                    <input type="password" id="regConfirm" name="confirmPassword" placeholder="Repeat password" required minlength="8" maxlength="128" autocomplete="new-password">
                                    <button type="button" class="toggle-pw" data-target="regConfirm" aria-label="Show password">
                                        <i data-lucide="eye" style="width: 15px; height: 15px;"></i>
                                    </button>
                                </div>
                            </div>
                        </div>

                        <div class="field" style="margin-bottom:6px;">
                            <label>Choose your role</label>
                            <div class="role-cards">
                                <label class="role-option selected" onclick="selectSignupRole(this)">
                                    <input type="radio" name="role" value="PEER" checked>
                                    <span class="role-check" aria-hidden="true"><i data-lucide="check" style="width:11px;height:11px;"></i></span>
                                    <span class="role-option-title"><i data-lucide="user-check" style="width:14px;height:14px;"></i>Peer</span>
                                    <span class="role-option-desc">Claim gigs &amp; earn stamps</span>
                                </label>
                                <label class="role-option" onclick="selectSignupRole(this)">
                                    <input type="radio" name="role" value="LEAD">
                                    <span class="role-check" aria-hidden="true"><i data-lucide="check" style="width:11px;height:11px;"></i></span>
                                    <span class="role-option-title"><i data-lucide="clipboard-list" style="width:14px;height:14px;"></i>Club &amp; Lead</span>
                                    <span class="role-option-desc">Post quests &amp; manage crew</span>
                                </label>
                            </div>
                        </div>

                        <button type="submit" class="btn-primary">
                            <span>Create Account</span>
                            <i data-lucide="arrow-right" style="width: 16px; height: 16px;"></i>
                        </button>
                    </form>
                </div>

                <p class="auth-footer" id="authFooterText">
                    <c:choose>
                        <c:when test="${isRegMode}">
                            Already registered? <a href="javascript:void(0)" onclick="switchAuthTab('login')">Log in</a>
                        </c:when>
                        <c:otherwise>
                            New here? <a href="javascript:void(0)" onclick="switchAuthTab('register')">Create an account</a>
                        </c:otherwise>
                    </c:choose>
                </p>
            </div>
        </main>
    </div>

    <script>
        function initAuthIcons() {
            if (window.lucide && typeof window.lucide.createIcons === 'function') {
                window.lucide.createIcons();
            }
        }
        document.addEventListener('DOMContentLoaded', initAuthIcons);
        window.addEventListener('load', initAuthIcons);

        function showAuthError(msg) {
            const box = document.getElementById('authInlineError');
            if (!box) return;
            box.textContent = msg || '';
            box.classList.remove('visible');
            if (msg) {
                void box.offsetWidth;
                box.style.animation = 'authShake 0.36s ease';
                box.classList.add('visible');
            }
        }

        function switchAuthTab(mode) {
            const isReg = mode === 'register';
            const tabsWrap = document.getElementById('authTabsWrap');
            if (tabsWrap) tabsWrap.classList.toggle('is-register', isReg);
            document.getElementById('tabLoginBtn').classList.toggle('active', !isReg);
            document.getElementById('tabRegisterBtn').classList.toggle('active', isReg);
            document.getElementById('tabLoginBtn').setAttribute('aria-selected', !isReg);
            document.getElementById('tabRegisterBtn').setAttribute('aria-selected', isReg);
            document.getElementById('paneLogin').classList.toggle('active', !isReg);
            document.getElementById('paneRegister').classList.toggle('active', isReg);
            document.getElementById('authHeading').textContent = isReg ? 'Create your account' : 'Welcome back';
            document.getElementById('authSubheading').textContent = isReg
                ? 'Join your campus marketplace and start claiming gigs.'
                : 'Log in to claim your next campus SideQuest.';
            document.getElementById('authFooterText').innerHTML = isReg
                ? 'Already registered? <a href="javascript:void(0)" onclick="switchAuthTab(\'login\')">Log in</a>'
                : 'New here? <a href="javascript:void(0)" onclick="switchAuthTab(\'register\')">Create an account</a>';
            showAuthError('');
            const serverErr = document.getElementById('serverAuthError');
            if (serverErr) serverErr.style.display = 'none';
            if (window.history && window.history.replaceState) {
                const url = isReg ? '${pageContext.request.contextPath}/auth?mode=register' : '${pageContext.request.contextPath}/auth';
                window.history.replaceState({}, '', url);
            }
            initAuthIcons();
        }

        function selectSignupRole(label) {
            document.querySelectorAll('.role-option').forEach(function (el) {
                el.classList.remove('selected');
            });
            label.classList.add('selected');
            const radio = label.querySelector('input[type="radio"]');
            if (radio) radio.checked = true;
        }

        function validateLoginForm(e) {
            const id = (document.getElementById('identity')?.value || '').trim();
            const pw = document.getElementById('password')?.value || '';
            if (!id || !pw) {
                e.preventDefault();
                showAuthError('Please enter both your email/handle and password.');
                return false;
            }
            showAuthError('');
            return true;
        }

        function validateRegisterForm(e) {
            const name = (document.getElementById('regName')?.value || '').trim();
            const handle = (document.getElementById('regHandle')?.value || '').trim().replace(/^@+/, '');
            const pw = document.getElementById('regPassword')?.value || '';
            const confirm = document.getElementById('regConfirm')?.value || '';
            if (name.length < 2) {
                e.preventDefault();
                showAuthError('Please enter your full name (at least 2 characters).');
                return false;
            }
            if (!/^[A-Za-z0-9_.]{3,24}$/.test(handle)) {
                e.preventDefault();
                showAuthError('Handle must be 3–24 characters (letters, numbers, dot, or underscore).');
                return false;
            }
            if (pw.length < 8) {
                e.preventDefault();
                showAuthError('Password must be at least 8 characters.');
                return false;
            }
            if (pw !== confirm) {
                e.preventDefault();
                showAuthError('Passwords do not match.');
                return false;
            }
            showAuthError('');
            return true;
        }

        document.querySelectorAll('.toggle-pw').forEach(function (btn) {
            btn.addEventListener('click', function () {
                const targetId = btn.getAttribute('data-target') || 'password';
                const pwInput = document.getElementById(targetId);
                if (!pwInput) return;
                const isHidden = pwInput.type === 'password';
                pwInput.type = isHidden ? 'text' : 'password';
                btn.setAttribute('aria-label', isHidden ? 'Hide password' : 'Show password');
                btn.innerHTML = '<i data-lucide="' + (isHidden ? 'eye-off' : 'eye') + '" style="width: 16px; height: 16px;"></i>';
                initAuthIcons();
            });
        });
    </script>
</body>
</html>
