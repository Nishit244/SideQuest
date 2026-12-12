/* =========================================================================
   SideQuest — Vanilla JS Interactions
   ========================================================================= */

(function () {
    const ctx = window.SIDEQUEST_CTX || '';
    let activeFlashId = null;
    let activeProofQuestId = null;
    let activeSquadQuestId = null;
    let progressTimer = null;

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
        }, 4200);
    };

    // ---------- Modal Helpers ----------
    window.openModal = function (id) {
        const el = document.getElementById(id);
        if (el) el.classList.add('open');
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

    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') {
            document.querySelectorAll('.modal-backdrop.open').forEach((m) => m.classList.remove('open'));
            clearTimeout(progressTimer);
        }
    });

    // ---------- "Test Without Skill" Navbar Toggle ----------
    window.toggleSkillDemo = function () {
        const btn = document.getElementById('skillDemoToggle');
        if (!btn) return;
        fetch(ctx + '/toggle-skill-demo', { method: 'POST' })
            .then((r) => r.json())
            .then((data) => {
                const on = !!data.testWithoutSkill;
                btn.classList.toggle('active', on);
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
                            statusBadge.className = 'pill pill-skill-locked js-skill-badge';
                            statusBadge.textContent = '\uD83D\uDD12 NEEDS ' + reqSkill.toUpperCase();
                        }
                        if (claimBtn) {
                            claimBtn.className = 'btn btn-amber btn-sm js-claim-btn';
                            claimBtn.textContent = 'Drop Proof to Claim';
                        }
                    } else {
                        if (statusBadge) {
                            statusBadge.className = 'pill pill-skill-ok js-skill-badge';
                            statusBadge.textContent = '\u2713 ' + reqSkill.toUpperCase() + ' VERIFIED';
                        }
                        if (claimBtn) {
                            claimBtn.className = 'btn btn-primary btn-sm js-claim-btn';
                            claimBtn.textContent = '1-Tap Claim';
                        }
                    }
                });

                showToast(
                    on ? 'Demo Mode: Skill Gate Blocked' : 'Demo Mode: Verified Skills Restored',
                    on
                        ? 'Skill-gated gigs will now open the 1-Tap Sample Proof Drop modal.'
                        : 'Your verified HashSet tags (PPT Design, Java Debug, Event Crew) are active again.',
                    on ? 'warning' : ''
                );
            });
    };

    // ---------- 24h Flash Story Drops Viewer ----------
    window.openFlashStory = function (el) {
        activeFlashId = el.getAttribute('data-id');
        const headline = el.getAttribute('data-headline');
        const detail = el.getAttribute('data-detail');
        const payout = el.getAttribute('data-payout');
        const timeLeft = el.getAttribute('data-time');
        const location = el.getAttribute('data-location');
        const poster = el.getAttribute('data-poster');
        const emoji = el.getAttribute('data-emoji');
        const bg = el.getAttribute('data-bg');
        const claimed = el.getAttribute('data-claimed') === 'true';

        const card = document.getElementById('flashStoryCard');
        card.style.background = bg;
        document.getElementById('fsPoster').textContent = poster + ' \u2022 Flash Drop';
        document.getElementById('fsTime').textContent = '\u23F3 ' + timeLeft;
        document.getElementById('fsEmoji').textContent = emoji;
        document.getElementById('fsHeadline').textContent = headline;
        document.getElementById('fsDetail').textContent = detail;
        document.getElementById('fsPayout').textContent = '\u20B9' + payout;
        document.getElementById('fsLocation').textContent = '\uD83D\uDCCD ' + location;

        const claimBtn = document.getElementById('fsClaimBtn');
        if (claimed) {
            claimBtn.textContent = '\u2713 Already Claimed';
            claimBtn.disabled = true;
            claimBtn.className = 'btn btn-claimed';
        } else {
            claimBtn.textContent = '\u26A1 Claim Flash Quest (\u20B9' + payout + ')';
            claimBtn.disabled = false;
            claimBtn.className = 'btn btn-emerald';
        }

        const bar = document.getElementById('fsProgress');
        bar.classList.remove('running');
        bar.style.width = '0%';
        openModal('flashStoryModal');
        requestAnimationFrame(() => {
            requestAnimationFrame(() => bar.classList.add('running'));
        });
        clearTimeout(progressTimer);
        progressTimer = setTimeout(() => closeModal('flashStoryModal'), 7200);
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
                    const trigger = document.querySelector('.story-item[data-id="' + activeFlashId + '"]');
                    if (trigger) {
                        trigger.setAttribute('data-claimed', 'true');
                        const ring = trigger.querySelector('.story-ring');
                        if (ring) ring.classList.add('claimed');
                    }
                    const btn = document.getElementById('fsClaimBtn');
                    btn.textContent = '\u2713 Claimed!';
                    btn.disabled = true;
                    btn.className = 'btn btn-claimed';
                    showToast(data.title, data.message);
                } else {
                    showToast(data.title, data.message, 'warning');
                }
            });
    };

    // ---------- Quest Claim (Instant vs Skill-Verified) ----------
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
                const card = document.querySelector('.quest-card[data-quest-id="' + questId + '"]');
                if (data.success) {
                    if (card) {
                        card.setAttribute('data-claimed', 'true');
                        const spotEl = card.querySelector('.js-spots');
                        if (spotEl) {
                            const total = card.getAttribute('data-total-spots');
                            spotEl.innerHTML = '<strong>' + data.updatedSpotsLeft + ' of ' + total + '</strong> spots left';
                        }
                        const btn = card.querySelector('.js-claim-btn');
                        if (btn) {
                            btn.className = 'btn btn-claimed btn-sm js-claim-btn';
                            btn.textContent = data.skillVerified ? '\u2713 Skill Claimed' : '\u2713 Spot Locked';
                            btn.disabled = true;
                        }
                        const squadBtn = card.querySelector('.js-squad-btn');
                        if (squadBtn) squadBtn.style.display = 'none';
                    }
                    showToast(data.title, data.message);
                } else if (data.status === 'PROOF_REQUIRED') {
                    openProofModal(questId, data.requiredSkill, card ? card.getAttribute('data-title') : 'Digital Gig');
                    showToast(data.title, 'Pick a quick sample proof to request instant approval.', 'warning');
                } else {
                    showToast(data.title, data.message, 'warning');
                }
            });
    };

    // ---------- Squad Claim Modal ----------
    window.openSquadModal = function (questId, title, spotsLeft) {
        activeSquadQuestId = questId;
        document.getElementById('squadQuestTitle').textContent = title;
        document.getElementById('squadSpotsInfo').textContent = spotsLeft + ' spot(s) left \u2022 You + tagged friends claim together';
        document.getElementById('squadTagsInput').value = '';
        openModal('squadModal');
    };

    window.submitSquadClaim = function (e) {
        e.preventDefault();
        if (!activeSquadQuestId) return;
        const tags = document.getElementById('squadTagsInput').value;
        closeModal('squadModal');
        claimQuest(activeSquadQuestId, tags);
    };

    // ---------- 1-Tap Sample Proof Drop Modal ----------
    window.openProofModal = function (questId, requiredSkill, title) {
        activeProofQuestId = questId;
        document.getElementById('proofQuestTitle').textContent = title;
        document.getElementById('proofSkillTag').textContent = requiredSkill || 'Required Skill';
        document.getElementById('proofLinkInput').value = '';
        document.getElementById('proofNoteInput').value = '';
        const options = document.querySelectorAll('.sample-option');
        options.forEach((opt, i) => {
            opt.classList.toggle('selected', i === 0);
            const radio = opt.querySelector('input[type="radio"]');
            if (radio) radio.checked = (i === 0);
        });
        openModal('proofModal');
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
        const sampleTitle = selected ? selected.value : 'Profile Grid Sample';
        const proofLink = document.getElementById('proofLinkInput').value;
        const note = document.getElementById('proofNoteInput').value;

        const body = new URLSearchParams({
            questId: activeProofQuestId,
            sampleTitle: sampleTitle,
            proofLink: proofLink,
            note: note
        });

        fetch(ctx + '/proof-drop', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                closeModal('proofModal');
                const card = document.querySelector('.quest-card[data-quest-id="' + activeProofQuestId + '"]');
                if (card) {
                    card.setAttribute('data-pending', 'true');
                    const btn = card.querySelector('.js-claim-btn');
                    if (btn) {
                        btn.className = 'btn btn-pending btn-sm js-claim-btn';
                        btn.textContent = '\u23F3 Proof Sent';
                        btn.disabled = true;
                    }
                }
                showToast(data.title, data.message, 'warning');
            });
    };

    // ---------- Post a Quest (+) Modal Dynamic Fields ----------
    window.syncPostQuestForm = function () {
        const typeEl = document.getElementById('pqType');
        const gateEl = document.getElementById('pqSkillGated');
        const skillWrap = document.getElementById('pqSkillWrap');
        const squadWrap = document.getElementById('pqSquadWrap');
        if (!typeEl) return;
        const isShift = typeEl.value === 'SHIFT';
        if (squadWrap) squadWrap.style.display = isShift ? 'block' : 'none';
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
                    document.querySelectorAll('.status-pill-btn').forEach((b) => b.classList.remove('active'));
                    btn.classList.add('active');
                    showToast('Status Updated', 'You are now showing: ' + data.status);
                }
            });
    };

    // ---------- Profile: Completed Hustle Story Viewer ----------
    window.openProfileStory = function (el) {
        const card = document.getElementById('profileStoryCard');
        card.style.background = el.getAttribute('data-bg');
        document.getElementById('psCat').textContent = el.getAttribute('data-cat');
        document.getElementById('psDate').textContent = el.getAttribute('data-date');
        document.getElementById('psEmoji').textContent = el.getAttribute('data-emoji');
        document.getElementById('psTitle').textContent = el.getAttribute('data-title');
        document.getElementById('psSnippet').textContent = el.getAttribute('data-snippet');
        document.getElementById('psPayout').textContent = '\u20B9' + el.getAttribute('data-payout') + ' earned';
        document.getElementById('psVouch').textContent = '\u201C' + el.getAttribute('data-vouch') + '\u201D';
        document.getElementById('psVouchedBy').textContent = 'Vouched by ' + el.getAttribute('data-vouched-by');

        const bar = document.getElementById('psProgress');
        bar.classList.remove('running');
        bar.style.width = '0%';
        openModal('profileStoryModal');
        requestAnimationFrame(() => {
            requestAnimationFrame(() => bar.classList.add('running'));
        });
        clearTimeout(progressTimer);
        progressTimer = setTimeout(() => closeModal('profileStoryModal'), 7200);
    };
})();
