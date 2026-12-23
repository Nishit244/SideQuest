/* =========================================================================
   SideQuest — Modern SaaS Marketplace Interactions (Vanilla JS + Lucide)
   ========================================================================= */

(function () {
    const ctx = window.SIDEQUEST_CTX || '';
    let activeFlashId = null;
    let activeProofQuestId = null;
    let activeSquadQuestId = null;
    let progressTimer = null;
    let activeCategoryFilter = 'all';

    function refreshIcons() {
        if (window.lucide && typeof window.lucide.createIcons === 'function') {
            window.lucide.createIcons();
        }
    }

    function iconHtml(name, cls) {
        return '<i data-lucide="' + name + '"' + (cls ? ' class="' + cls + '"' : '') + '></i>';
    }

    // ---------- Sidebar Drawer (Mobile < 1024px) ----------
    window.toggleSidebar = function (open) {
        const sidebar = document.getElementById('appSidebar');
        const overlay = document.getElementById('sidebarOverlay');
        if (!sidebar) return;
        const shouldOpen = typeof open === 'boolean' ? open : !sidebar.classList.contains('open');
        sidebar.classList.toggle('open', shouldOpen);
        if (overlay) overlay.classList.toggle('open', shouldOpen);
    };

    // ---------- Student / Employer Role Switcher ----------
    window.switchRole = function (role) {
        const studentBtn = document.getElementById('roleStudentBtn');
        const employerBtn = document.getElementById('roleEmployerBtn');
        const indicatorText = document.getElementById('roleIndicatorText');
        if (studentBtn) studentBtn.classList.toggle('active', role === 'Student');
        if (employerBtn) employerBtn.classList.toggle('active', role === 'Employer');
        if (indicatorText) indicatorText.textContent = role;

        window.showToast(
            'Switched to ' + role + ' Mode',
            role === 'Employer'
                ? 'You can now post verified campus gigs and review applicants.'
                : 'Browsing verified micro-gigs, event roles, and payouts.'
        );
    };

    // ---------- Frontend View Switching ----------
    window.switchAppView = function (viewName, fallbackUrl) {
        const target = document.getElementById('view-' + viewName);
        if (!target) {
            if (fallbackUrl) {
                window.location.href = fallbackUrl + (fallbackUrl.includes('?') ? '&' : '?') + 'view=' + viewName;
            }
            return;
        }

        document.querySelectorAll('.app-view').forEach((v) => {
            v.classList.toggle('active', v.id === 'view-' + viewName);
        });

        document.querySelectorAll('[data-nav-view]').forEach((el) => {
            el.classList.toggle('active', el.getAttribute('data-nav-view') === viewName);
        });

        if (viewName === 'explore') {
            window.syncExploreMirror();
        }

        window.toggleSidebar(false);
        window.scrollTo({ top: 0, behavior: 'smooth' });
        refreshIcons();
    };

    window.openPostGigFromAnywhere = function (homeUrl) {
        const modal = document.getElementById('postQuestModal');
        if (modal) {
            window.toggleSidebar(false);
            window.openModal('postQuestModal');
            if (typeof window.syncPostQuestForm === 'function') window.syncPostQuestForm();
        } else if (homeUrl) {
            window.location.href = homeUrl + '?post=1';
        }
    };

    // ---------- Search & Category Pill Filtering ----------
    function matchesCategory(haystack, cat) {
        if (!cat || cat === 'all') return true;
        if (cat === 'design') return /ppt|slide|design|poster|reel|edit|canva|photo|video|media/.test(haystack);
        if (cat === 'tech') return /java|code|debug|tech|dev|app|web|support|laptop|jdbc/.test(haystack);
        if (cat === 'event') return /event|fest|registration|stage|crew|booth|crowd|shift|audit/.test(haystack);
        if (cat === 'content') return /note|writing|journal|newsletter|content|copy|script|blog/.test(haystack);
        if (cat === 'tutoring') return /tutor|library|book|study|help|catalog|archive/.test(haystack);
        if (cat === 'research') return /lab|research|physics|chem|bio|ops|assistant|survey|data/.test(haystack);
        if (cat === 'quick') return /quick|instant|caf|brew|errand|hr|30m|1 hr/.test(haystack);
        return true;
    }

    window.selectCategoryPill = function (btn) {
        const cat = btn.getAttribute('data-cat') || 'all';
        activeCategoryFilter = cat;
        document.querySelectorAll('.cat-pill').forEach((p) => {
            p.classList.toggle('active', (p.getAttribute('data-cat') || 'all') === cat);
        });
        window.filterQuestCards();
    };

    window.filterQuestCards = function () {
        const input = document.getElementById('questSearchInput');
        const q = (input ? input.value : '').trim().toLowerCase();
        const cards = document.querySelectorAll('#questFeedGrid .quest-card');
        let visibleCount = 0;

        cards.forEach((card) => {
            const haystack = [
                card.getAttribute('data-title') || '',
                card.getAttribute('data-desc') || '',
                card.getAttribute('data-location') || '',
                card.getAttribute('data-category') || '',
                card.getAttribute('data-required-skill') || ''
            ].join(' ').toLowerCase();

            const show = (!q || haystack.includes(q)) && matchesCategory(haystack, activeCategoryFilter);
            card.classList.toggle('hidden-by-filter', !show);
            if (show) visibleCount++;
        });

        const empty = document.getElementById('emptySearchState');
        if (empty) empty.classList.toggle('visible', visibleCount === 0);

        if (document.getElementById('view-explore')?.classList.contains('active')) {
            window.applyExploreFilters();
        }
    };

    // ---------- Explore View Mirror & Filters ----------
    window.syncExploreMirror = function () {
        const source = document.getElementById('questFeedGrid');
        const mirror = document.getElementById('exploreMirrorGrid');
        if (!source || !mirror) return;
        mirror.innerHTML = '';
        source.querySelectorAll('.quest-card').forEach((card) => {
            const clone = card.cloneNode(true);
            clone.classList.remove('hidden-by-filter');
            mirror.appendChild(clone);
        });
        const empty = document.createElement('div');
        empty.id = 'exploreEmptyState';
        empty.className = 'empty-state';
        empty.innerHTML = '<div class="empty-state-icon">' + iconHtml('search', 'icon-md') + '</div>'
            + '<div style="font-weight:700;color:var(--ink);margin-bottom:4px;">No gigs match those filters</div>'
            + '<div style="font-size:0.86rem;">Try widening the payment range or switching back to All Categories.</div>';
        mirror.appendChild(empty);
        refreshIcons();
        window.applyExploreFilters();
    };

    window.applyExploreFilters = function () {
        const mirror = document.getElementById('exploreMirrorGrid');
        if (!mirror) return;
        const q = (document.getElementById('questSearchInput')?.value || '').trim().toLowerCase();
        const cat = document.getElementById('filterCategory')?.value || 'all';
        const loc = document.getElementById('filterLocation')?.value || 'all';
        const pay = document.getElementById('filterPay')?.value || 'all';
        const dur = document.getElementById('filterDuration')?.value || 'all';

        let visible = 0;
        mirror.querySelectorAll('.quest-card').forEach((card) => {
            const haystack = [
                card.getAttribute('data-title') || '',
                card.getAttribute('data-desc') || '',
                card.getAttribute('data-location') || '',
                card.getAttribute('data-category') || '',
                card.getAttribute('data-required-skill') || ''
            ].join(' ').toLowerCase();

            const cardLoc = (card.getAttribute('data-location') || '').toLowerCase();
            const cardPay = parseInt(card.getAttribute('data-payout') || '0', 10);
            const cardText = card.textContent.toLowerCase();

            let ok = (!q || haystack.includes(q)) && matchesCategory(haystack, cat);
            if (loc === 'remote') ok = ok && /remote|online/.test(cardLoc);
            if (loc === 'campus') ok = ok && !/remote|online/.test(cardLoc);

            if (pay !== 'all') {
                const [minP, maxP] = pay.split('-').map((n) => parseInt(n, 10));
                ok = ok && cardPay >= minP && cardPay <= maxP;
            }

            if (dur === 'quick') ok = ok && /1 hr|1\.5|30m|45m|2 hr|quick/.test(cardText);
            if (dur === 'half') ok = ok && /shift|3 hr|4 hr|5 hr|half|weekend/.test(cardText);
            if (dur === 'flex') ok = ok && /due|flex|day|pm|am/.test(cardText);

            card.classList.toggle('hidden-by-filter', !ok);
            if (ok) visible++;
        });

        const empty = document.getElementById('exploreEmptyState');
        if (empty) empty.classList.toggle('visible', visible === 0);
    };

    // ---------- Ctrl+K Shortcut ----------
    document.addEventListener('keydown', (e) => {
        if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
            e.preventDefault();
            const input = document.getElementById('questSearchInput');
            if (input) {
                input.focus();
                input.select();
            }
        }
        if (e.key === 'Escape') {
            document.querySelectorAll('.modal-backdrop.open').forEach((m) => m.classList.remove('open'));
            window.toggleSidebar(false);
            clearTimeout(progressTimer);
        }
    });

    // ---------- DOM Ready ----------
    document.addEventListener('DOMContentLoaded', () => {
        refreshIcons();
        const params = new URLSearchParams(window.location.search);
        const viewParam = params.get('view');
        if (viewParam && document.getElementById('view-' + viewParam)) {
            window.switchAppView(viewParam);
        }
        if (params.get('post') === '1' && document.getElementById('postQuestModal')) {
            window.openModal('postQuestModal');
            if (typeof window.syncPostQuestForm === 'function') window.syncPostQuestForm();
        }
    });

    // ---------- Quest Cleared Celebration Modal ----------
    window.openQuestClearedModal = function (opts) {
        const modal = document.getElementById('questClearedModal');
        if (!modal) return;
        const titleEl = document.getElementById('qcQuestTitle');
        const verifiedEl = document.getElementById('qcVerifiedBy');
        const xpEl = document.getElementById('qcXp');
        const payoutEl = document.getElementById('qcPayout');
        const progressEl = document.getElementById('qcProgress');
        const medalEl = document.getElementById('qcMedalIcon');

        if (titleEl) titleEl.textContent = opts.title || 'Quest Cleared';
        if (verifiedEl) verifiedEl.textContent = 'Verified by ' + (opts.verifiedBy || 'SideQuest Campus');
        if (xpEl) xpEl.textContent = '+' + (opts.xp || 400) + ' XP';
        if (payoutEl) payoutEl.textContent = '\u20B9' + (opts.payout || 500) + ' added';
        if (progressEl) progressEl.textContent = (opts.xp ? ('+' + opts.xp + ' XP added \u2022 ') : '') + 'Profile Updated';
        if (medalEl) medalEl.innerHTML = iconHtml(opts.icon || 'trophy', 'icon-lg');

        const layer = document.getElementById('confettiLayer');
        if (layer) {
            layer.innerHTML = '';
            const colors = ['#4055E8', '#5B6DF2', '#20A783', '#10B981', '#D97706'];
            for (let i = 0; i < 20; i++) {
                const dot = document.createElement('span');
                dot.className = 'confetti-dot';
                dot.style.left = (Math.random() * 94 + 3) + '%';
                dot.style.top = (Math.random() * 14 - 8) + '%';
                dot.style.background = colors[i % colors.length];
                dot.style.animationDelay = (Math.random() * 0.4) + 's';
                layer.appendChild(dot);
            }
        }

        refreshIcons();
        window.openModal('questClearedModal');
    };

    // ---------- Toast Helper ----------
    window.showToast = function (title, message, variant) {
        let container = document.getElementById('toastContainer');
        if (!container) {
            container = document.createElement('div');
            container.id = 'toastContainer';
            container.className = 'toast-container';
            document.body.appendChild(container);
        }
        const el = document.createElement('div');
        el.className = 'toast' + (variant ? ' ' + variant : '');
        el.innerHTML = '<div class="toast-title"></div><div class="toast-msg"></div>';
        el.querySelector('.toast-title').textContent = title;
        el.querySelector('.toast-msg').textContent = message;
        container.appendChild(el);
        setTimeout(() => {
            el.style.opacity = '0';
            el.style.transition = 'opacity 0.25s ease';
            setTimeout(() => el.remove(), 260);
        }, 3800);
    };

    // ---------- Modal Helpers ----------
    window.openModal = function (id) {
        const el = document.getElementById(id);
        if (el) el.classList.add('open');
        refreshIcons();
    };

    window.closeModal = function (id) {
        const el = document.getElementById(id);
        if (el) el.classList.remove('open');
        if (id === 'flashStoryModal' || id === 'profileStoryModal') {
            clearTimeout(progressTimer);
        }
    };

    document.addEventListener('click', (e) => {
        if (e.target.classList && e.target.classList.contains('modal-backdrop')) {
            e.target.classList.remove('open');
            clearTimeout(progressTimer);
        }
    });

    // ---------- "Test Without Skill" Toggle ----------
    window.toggleSkillDemo = function () {
        const btn = document.getElementById('skillDemoToggle');
        fetch(ctx + '/toggle-skill-demo', { method: 'POST' })
            .then((r) => r.json())
            .then((data) => {
                const on = !!data.testWithoutSkill;
                if (btn) btn.classList.toggle('active', on);
                const banner = document.getElementById('skillDemoBanner');
                if (banner) banner.classList.toggle('visible', on);

                document.querySelectorAll('[data-skill-gated="true"]').forEach((card) => {
                    const statusBadge = card.querySelector('.js-skill-badge');
                    const claimBtn = card.querySelector('.js-claim-btn');
                    const reqSkill = card.getAttribute('data-required-skill');
                    const hasSkill = card.getAttribute('data-has-skill') === 'true';
                    const isClaimed = card.getAttribute('data-claimed') === 'true';
                    const isPending = card.getAttribute('data-pending') === 'true';
                    if (isClaimed || isPending) return;

                    if (on || !hasSkill) {
                        if (statusBadge) {
                            statusBadge.className = 'tag-chip locked js-skill-badge';
                            statusBadge.innerHTML = iconHtml('lock', 'icon-xs') + ' Needs ' + reqSkill;
                        }
                        if (claimBtn) {
                            claimBtn.className = 'btn btn-amber btn-sm js-claim-btn';
                            claimBtn.textContent = 'Drop Proof';
                        }
                    } else {
                        if (statusBadge) {
                            statusBadge.className = 'tag-chip ok js-skill-badge';
                            statusBadge.innerHTML = iconHtml('check-circle-2', 'icon-xs') + ' ' + reqSkill;
                        }
                        if (claimBtn) {
                            claimBtn.className = 'btn btn-primary btn-sm js-claim-btn';
                            claimBtn.textContent = 'Apply Now';
                        }
                    }
                });

                refreshIcons();
                window.showToast(
                    on ? 'Demo Mode: Skill Gate Active' : 'Demo Mode: Skills Restored',
                    on ? 'Skill-gated gigs now open the 1-Tap Sample Proof Drop modal.' : 'Verified skills are active again.',
                    on ? 'warning' : ''
                );
            });
    };

    // ---------- Flash Story Drops Viewer ----------
    window.openFlashStory = function (el) {
        activeFlashId = el.getAttribute('data-id');
        const headline = el.getAttribute('data-headline');
        const detail = el.getAttribute('data-detail');
        const payout = el.getAttribute('data-payout');
        const timeLeft = el.getAttribute('data-time');
        const location = el.getAttribute('data-location');
        const poster = el.getAttribute('data-poster');
        const iconName = el.getAttribute('data-icon') || 'zap';
        const bg = el.getAttribute('data-bg');
        const claimed = el.getAttribute('data-claimed') === 'true';

        const card = document.getElementById('flashStoryCard');
        if (card && bg) card.style.background = bg;
        document.getElementById('fsPoster').textContent = poster + ' \u2022 Flash Drop';
        document.getElementById('fsTime').innerHTML = iconHtml('clock', 'icon-xs') + ' ' + timeLeft;
        document.getElementById('fsIconWrap').innerHTML = iconHtml(iconName, 'icon-lg');
        document.getElementById('fsHeadline').textContent = headline;
        document.getElementById('fsDetail').textContent = detail;
        document.getElementById('fsPayout').textContent = '\u20B9' + payout;
        document.getElementById('fsLocation').innerHTML = iconHtml('map-pin', 'icon-xs') + ' ' + location;

        const claimBtn = document.getElementById('fsClaimBtn');
        if (claimed) {
            claimBtn.innerHTML = iconHtml('check-circle-2', 'icon-sm') + ' Already Claimed';
            claimBtn.disabled = true;
            claimBtn.className = 'btn btn-claimed btn-block';
        } else {
            claimBtn.innerHTML = iconHtml('zap', 'icon-sm') + ' Claim Flash Gig (\u20B9' + payout + ')';
            claimBtn.disabled = false;
            claimBtn.className = 'btn btn-emerald btn-block';
        }

        const bar = document.getElementById('fsProgress');
        bar.classList.remove('running');
        bar.style.width = '0%';
        window.openModal('flashStoryModal');
        requestAnimationFrame(() => requestAnimationFrame(() => bar.classList.add('running')));
        clearTimeout(progressTimer);
        progressTimer = setTimeout(() => window.closeModal('flashStoryModal'), 7200);
    };

    window.claimActiveFlash = function () {
        if (!activeFlashId) return;
        const body = new URLSearchParams({ flashId: activeFlashId });
        fetch(ctx + '/claim', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                if (data.success) {
                    const trigger = document.querySelector('.flash-story-btn[data-id="' + activeFlashId + '"]');
                    if (trigger) {
                        trigger.setAttribute('data-claimed', 'true');
                        const ring = trigger.querySelector('.flash-ring');
                        if (ring) ring.classList.add('claimed');
                        const timeEl = trigger.querySelector('.flash-time');
                        if (timeEl) timeEl.textContent = 'Claimed';
                    }
                    window.showToast(data.title, data.message);
                    window.closeModal('flashStoryModal');
                    if (trigger) {
                        window.openQuestClearedModal({
                            title: trigger.getAttribute('data-headline'),
                            verifiedBy: trigger.getAttribute('data-poster'),
                            payout: trigger.getAttribute('data-payout'),
                            xp: 250,
                            icon: trigger.getAttribute('data-icon') || 'zap'
                        });
                    }
                } else {
                    window.showToast(data.title, data.message, 'warning');
                }
                refreshIcons();
            });
    };

    // ---------- Quest Claim ----------
    window.claimQuest = function (questId, squadTags) {
        const params = new URLSearchParams({ questId: questId });
        if (squadTags) params.append('squadTags', squadTags);

        fetch(ctx + '/claim', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body: params
        })
            .then((r) => r.json())
            .then((data) => {
                const card = document.querySelector('#questFeedGrid .quest-card[data-quest-id="' + questId + '"]');
                if (data.success) {
                    document.querySelectorAll('.quest-card[data-quest-id="' + questId + '"]').forEach((el) => {
                        el.setAttribute('data-claimed', 'true');
                        const spotEl = el.querySelector('.js-spots');
                        if (spotEl) {
                            const total = el.getAttribute('data-total-spots');
                            spotEl.innerHTML = '<strong>' + data.updatedSpotsLeft + ' of ' + total + '</strong> spots left';
                        }
                        const btn = el.querySelector('.js-claim-btn');
                        if (btn) {
                            btn.className = 'btn btn-claimed btn-sm js-claim-btn';
                            btn.innerHTML = iconHtml('check-circle-2', 'icon-xs') + ' Applied';
                            btn.disabled = true;
                        }
                        const squadBtn = el.querySelector('.js-squad-btn');
                        if (squadBtn) squadBtn.style.display = 'none';
                    });
                    window.showToast(data.title, data.message);
                    if (card) {
                        window.openQuestClearedModal({
                            title: card.getAttribute('data-title'),
                            verifiedBy: card.getAttribute('data-poster'),
                            payout: card.getAttribute('data-payout'),
                            xp: card.getAttribute('data-xp') || 250,
                            icon: 'trophy'
                        });
                    }
                } else if (data.status === 'PROOF_REQUIRED') {
                    window.openProofModal(questId, data.requiredSkill, card ? card.getAttribute('data-title') : 'Digital Gig');
                    window.showToast(data.title, 'Pick a quick sample proof to request approval.', 'warning');
                } else {
                    window.showToast(data.title, data.message, 'warning');
                }
                refreshIcons();
            });
    };

    // ---------- Squad Claim Modal ----------
    window.openSquadModal = function (questId, title, spotsLeft) {
        activeSquadQuestId = questId;
        document.getElementById('squadQuestTitle').textContent = title;
        document.getElementById('squadSpotsInfo').textContent = spotsLeft + ' spot(s) left \u2022 Apply together with friends';
        document.getElementById('squadTagsInput').value = '';
        window.openModal('squadModal');
    };

    window.submitSquadClaim = function (e) {
        e.preventDefault();
        if (!activeSquadQuestId) return;
        const tags = document.getElementById('squadTagsInput').value;
        window.closeModal('squadModal');
        window.claimQuest(activeSquadQuestId, tags);
    };

    // ---------- Proof Drop Modal ----------
    window.openProofModal = function (questId, requiredSkill, title) {
        activeProofQuestId = questId;
        document.getElementById('proofQuestTitle').textContent = title;
        document.getElementById('proofSkillTag').textContent = requiredSkill || 'Required Skill';
        document.getElementById('proofLinkInput').value = '';
        document.getElementById('proofNoteInput').value = '';
        document.querySelectorAll('.sample-option').forEach((opt, i) => {
            opt.classList.toggle('selected', i === 0);
            const radio = opt.querySelector('input[type="radio"]');
            if (radio) radio.checked = i === 0;
        });
        window.openModal('proofModal');
    };

    window.selectSampleOption = function (el) {
        document.querySelectorAll('.sample-option').forEach((o) => o.classList.remove('selected'));
        el.classList.add('selected');
        const radio = el.querySelector('input[type="radio"]');
        if (radio) radio.checked = true;
    };

    window.submitProofDrop = function (e) {
        e.preventDefault();
        if (!activeProofQuestId) return;
        const selected = document.querySelector('input[name="sampleTitle"]:checked');
        const body = new URLSearchParams({
            questId: activeProofQuestId,
            sampleTitle: selected ? selected.value : 'Profile Sample',
            proofLink: document.getElementById('proofLinkInput').value,
            note: document.getElementById('proofNoteInput').value
        });

        fetch(ctx + '/proof-drop', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                window.closeModal('proofModal');
                document.querySelectorAll('.quest-card[data-quest-id="' + activeProofQuestId + '"]').forEach((el) => {
                    el.setAttribute('data-pending', 'true');
                    const btn = el.querySelector('.js-claim-btn');
                    if (btn) {
                        btn.className = 'btn btn-pending btn-sm js-claim-btn';
                        btn.innerHTML = iconHtml('clock', 'icon-xs') + ' Proof Sent';
                        btn.disabled = true;
                    }
                });
                refreshIcons();
                window.showToast(data.title, data.message, 'warning');
            });
    };

    // ---------- Post a Gig Dynamic Fields ----------
    window.syncPostQuestForm = function () {
        const typeEl = document.getElementById('pqType');
        const gateEl = document.getElementById('pqSkillGated');
        const skillWrap = document.getElementById('pqSkillWrap');
        const squadWrap = document.getElementById('pqSquadWrap');
        if (!typeEl) return;
        if (squadWrap) squadWrap.style.display = typeEl.value === 'SHIFT' ? 'block' : 'none';
        if (skillWrap && gateEl) skillWrap.style.display = gateEl.checked ? 'block' : 'none';
    };

    // ---------- Profile: Live Status Switcher ----------
    window.updateLiveStatus = function (btn, statusText) {
        fetch(ctx + '/status', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body: new URLSearchParams({ status: statusText })
        })
            .then((r) => r.json())
            .then((data) => {
                if (data.success) {
                    document.querySelectorAll('.status-pill-btn').forEach((b) => {
                        b.classList.toggle('active', b.textContent.trim().includes(statusText));
                    });
                    window.showToast('Status Updated', 'Now showing: ' + data.status);
                }
            });
    };

    // ---------- Profile: Completed Story Viewer ----------
    window.openProfileStory = function (el) {
        const card = document.getElementById('profileStoryCard');
        card.style.background = el.getAttribute('data-bg');
        document.getElementById('psCat').textContent = el.getAttribute('data-cat');
        document.getElementById('psDate').textContent = el.getAttribute('data-date');
        document.getElementById('psIconWrap').innerHTML = iconHtml(el.getAttribute('data-icon') || 'trophy', 'icon-lg');
        document.getElementById('psTitle').textContent = el.getAttribute('data-title');
        document.getElementById('psSnippet').textContent = el.getAttribute('data-snippet');
        document.getElementById('psPayout').textContent = '\u20B9' + el.getAttribute('data-payout') + ' earned';
        document.getElementById('psVouch').textContent = '\u201C' + el.getAttribute('data-vouch') + '\u201D';
        document.getElementById('psVouchedBy').textContent = 'Vouched by ' + el.getAttribute('data-vouched-by');

        const bar = document.getElementById('psProgress');
        bar.classList.remove('running');
        bar.style.width = '0%';
        window.openModal('profileStoryModal');
        requestAnimationFrame(() => requestAnimationFrame(() => bar.classList.add('running')));
        clearTimeout(progressTimer);
        progressTimer = setTimeout(() => window.closeModal('profileStoryModal'), 7200);
    };
})();
