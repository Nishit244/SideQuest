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

    // ---------- Organizer: View Quest Applicants Modal ----------
    window.openQuestApplicantsModal = function (btn) {
        const modal = document.getElementById('questApplicantsModal');
        if (!modal || !btn) return;
        const questId = btn.getAttribute('data-quest-id') || '';
        const title = btn.getAttribute('data-title') || 'Quest Applicants';
        const postedBy = btn.getAttribute('data-posted-by') || '@campus';
        const total = parseInt(btn.getAttribute('data-total-spots') || '1', 10);
        const left = parseInt(btn.getAttribute('data-spots-left') || '0', 10);
        const questPayout = parseInt(btn.getAttribute('data-payout') || '0', 10);

        let details = [];
        try {
            const rawDetails = btn.getAttribute('data-applicant-details') || '';
            if (rawDetails) details = JSON.parse(rawDetails);
        } catch (err) {
            details = [];
        }

        const rawStatuses = (btn.getAttribute('data-applicant-statuses') || '').trim();
        const statusMap = {};
        if (rawStatuses) {
            rawStatuses.split(',').forEach((pair) => {
                const idx = pair.lastIndexOf(':');
                if (idx > 0) statusMap[pair.slice(0, idx).trim()] = pair.slice(idx + 1).trim();
            });
        }
        const rawPins = (btn.getAttribute('data-applicant-pins') || '').trim();
        const pinMap = {};
        if (rawPins) {
            rawPins.split(',').forEach((pair) => {
                const idx = pair.lastIndexOf(':');
                if (idx > 0) pinMap[pair.slice(0, idx).trim()] = pair.slice(idx + 1).trim();
            });
        }
        const rawPayouts = (btn.getAttribute('data-applicant-payouts') || '').trim();
        const payoutMap = {};
        if (rawPayouts) {
            rawPayouts.split(',').forEach((pair) => {
                const idx = pair.lastIndexOf(':');
                if (idx > 0) payoutMap[pair.slice(0, idx).trim()] = pair.slice(idx + 1).trim();
            });
        }
        const rawRefs = (btn.getAttribute('data-applicant-refs') || '').trim();
        const refMap = {};
        if (rawRefs) {
            rawRefs.split(',').forEach((pair) => {
                const idx = pair.lastIndexOf(':');
                if (idx > 0) refMap[pair.slice(0, idx).trim()] = pair.slice(idx + 1).trim();
            });
        }

        if (!details.length) {
            const rawList = (btn.getAttribute('data-applicants') || '').trim();
            const handles = rawList ? rawList.split(',').map((s) => s.trim()).filter(Boolean) : [];
            details = handles.map((h) => {
                const clean = h.replace(/^@/, '');
                return {
                    handle: h,
                    initials: clean.slice(0, 2).toUpperCase() || 'SQ',
                    rank: 'C3',
                    pts: 0,
                    skillMatch: true,
                    status: statusMap[h] || 'IN_PROGRESS',
                    pin: pinMap[h] || '',
                    payoutStatus: payoutMap[h] || '',
                    payoutRef: refMap[h] || ''
                };
            });
        } else {
            details = details.map((d) => ({
                handle: d.handle,
                initials: d.initials || (d.handle || 'SQ').replace(/^@/, '').slice(0, 2).toUpperCase(),
                rank: d.rank || 'C3',
                pts: typeof d.pts === 'number' ? d.pts : 0,
                skillMatch: !!d.skillMatch,
                status: statusMap[d.handle] || d.status || 'IN_PROGRESS',
                pin: pinMap[d.handle] || d.pin || '',
                payoutStatus: payoutMap[d.handle] || d.payoutStatus || '',
                payoutRef: refMap[d.handle] || d.payoutRef || ''
            }));
        }

        const titleEl = document.getElementById('qaModalTitle');
        const subEl = document.getElementById('qaModalSub');
        const listEl = document.getElementById('qaModalList');
        if (titleEl) titleEl.textContent = title;
        const acceptedCount = Math.max(0, total - left);
        if (subEl) {
            subEl.textContent = postedBy + ' \u2022 ' + acceptedCount + ' / ' + total + ' filled \u2022 ' + left + ' open'
                + (left <= 0 ? ' \u2022 FILLED' : '')
                + ' (Sorted: Skill Match \u2192 Rank/Pts \u2192 Applied)';
        }

        if (listEl) {
            listEl.innerHTML = '';
            if (details.length === 0) {
                listEl.innerHTML = '<div class="empty-state" style="display:block;padding:24px 12px;">'
                    + '<div style="font-weight:700;color:var(--ink);margin-bottom:4px;">No applicants yet</div>'
                    + '<div style="font-size:0.84rem;color:var(--ink-secondary);">Share this quest with campus circles to start receiving applications.</div>'
                    + '</div>';
            } else {
                details.forEach((d) => {
                    const h = d.handle;
                    const initials = d.initials;
                    const st = d.status === 'REJECTED' ? 'SPOTS_FILLED' : d.status;
                    const pin = d.pin;
                    const paySt = d.payoutStatus;
                    const payRef = d.payoutRef;
                    const row = document.createElement('div');
                    row.className = 'applicant-card';
                    row.style.marginBottom = '10px';
                    row.setAttribute('data-handle', h);

                    const pillCls = st === 'COMPLETED' ? 'status-completed'
                        : st === 'DISPUTED' ? 'status-rejected' : 'status-review';
                    const pillLabel = st === 'COMPLETED' ? 'Completed'
                        : st === 'DISPUTED' ? 'Disputed'
                        : st === 'SPOTS_FILLED' ? 'Spots Filled'
                        : st === 'WAITLISTED' ? 'Waitlisted'
                        : st === 'APPLIED' ? 'Pending Review' : 'Accepted';

                    let pinHtml = '';
                    if ((st === 'IN_PROGRESS' || st === 'ACCEPTED') && pin) {
                        pinHtml = '<div class="handoff-pin-row">'
                            + '<span class="handoff-pin-pill">'
                            + iconHtml('key-round', 'icon-xs')
                            + '<span>Hand-Off PIN: <strong>' + pin + '</strong></span>'
                            + '</span>'
                            + '<button type="button" class="pin-copy-btn" onclick="copyHandOffPin(\'' + pin + '\', this)" title="Copy PIN">'
                            + iconHtml('copy', 'icon-xs') + ' Copy'
                            + '</button>'
                            + '</div>';
                    }

                    let actionsHtml = '';
                    if (st === 'DISPUTED') {
                        actionsHtml = '<span class="payout-pill payout-pill-disputed">' + iconHtml('alert-triangle', 'icon-xs') + ' Disputed' + (payRef ? ' (' + payRef + ')' : '') + '</span>';
                    } else if (st === 'APPLIED' || st === 'WAITLISTED') {
                        actionsHtml = '<button type="button" class="btn btn-emerald btn-sm" onclick="decideQuestApplicant(\'' + questId + '\', \'' + h + '\', \'accept\', this)">Accept</button>'
                            + '<button type="button" class="btn btn-outline btn-sm" onclick="decideQuestApplicant(\'' + questId + '\', \'' + h + '\', \'waitlist\', this)">Waitlist</button>'
                            + '<button type="button" class="btn btn-outline btn-sm" onclick="decideQuestApplicant(\'' + questId + '\', \'' + h + '\', \'spotfilled\', this)">Spot Filled</button>';
                    } else if (st === 'IN_PROGRESS' || st === 'ACCEPTED') {
                        actionsHtml = '<button type="button" class="btn btn-emerald btn-sm" onclick="decideQuestApplicant(\'' + questId + '\', \'' + h + '\', \'complete\', this)">Mark Complete</button>'
                            + '<button type="button" class="btn btn-outline btn-sm" data-quest-id="' + escapeChatHtml(questId) + '" data-peer-handle="' + escapeChatHtml(h) + '" data-other-handle="' + escapeChatHtml(h) + '" data-quest-title="' + escapeChatHtml(title) + '" onclick="openQuestChatModal(this)">'
                            + iconHtml('message-circle', 'icon-xs') + ' Message Peer</button>'
                            + '<button type="button" class="btn btn-outline btn-sm" onclick="decideQuestApplicant(\'' + questId + '\', \'' + h + '\', \'waitlist\', this)">Waitlist</button>'
                            + '<button type="button" class="btn btn-outline btn-sm" onclick="decideQuestApplicant(\'' + questId + '\', \'' + h + '\', \'spotfilled\', this)">Spot Filled</button>';
                    } else if (st === 'COMPLETED' && questPayout > 0) {
                        if (paySt === 'PAID') {
                            actionsHtml = '<span class="payout-pill payout-pill-paid">' + iconHtml('badge-check', 'icon-xs') + ' Paid</span>';
                        } else if (paySt === 'DISPUTED') {
                            actionsHtml = '<span class="payout-pill payout-pill-disputed">' + iconHtml('alert-triangle', 'icon-xs') + ' Payout Disputed</span>';
                        } else if (paySt === 'PAYMENT_CLAIMED') {
                            actionsHtml = '<span class="payout-pill payout-pill-pending">' + iconHtml('clock', 'icon-xs') + ' Waiting for Peer Confirmation' + (payRef ? ' (' + payRef + ')' : '') + '</span>';
                        } else {
                            actionsHtml = '<div class="org-payout-claim-row">'
                                + '<input type="text" class="payout-ref-input js-payout-ref-input" maxlength="20" placeholder="Last 4 digits UTR or Cash">'
                                + '<button type="button" class="btn btn-primary btn-sm" onclick="claimOrganizerPayout(\'' + questId + '\', \'' + h + '\', this)">I Sent &#8377;' + questPayout + '</button>'
                                + '</div>';
                        }
                    }
                    actionsHtml += '<a class="btn btn-outline btn-sm" href="' + ctx + '/profile?handle=' + encodeURIComponent(h) + '">View Profile</a>';

                    const matchTag = d.skillMatch
                        ? '<span class="tag-chip ok" style="font-size:0.68rem;padding:2px 7px;">Skill Match</span>'
                        : '<span class="tag-chip" style="font-size:0.68rem;padding:2px 7px;">No Skill Tag</span>';

                    row.innerHTML = '<div class="applicant-top">'
                        + '<div class="applicant-identity">'
                        + '<span class="avatar-circle sm">' + initials + '</span>'
                        + '<div><div class="applicant-handle">' + h + '</div>'
                        + '<div class="applicant-sub" style="display:flex;align-items:center;gap:6px;flex-wrap:wrap;">'
                        + '<span>' + d.rank + ' &bull; ' + d.pts + ' pts</span>'
                        + matchTag
                        + '</div></div>'
                        + '</div>'
                        + '<span class="status-pill ' + pillCls + ' js-qa-status">' + pillLabel + '</span>'
                        + '</div>'
                        + pinHtml
                        + '<div class="applicant-actions js-qa-actions">' + actionsHtml + '</div>';
                    listEl.appendChild(row);
                });
            }
        }
        window.openModal('questApplicantsModal');
        refreshIcons();
    };

    window.decideQuestApplicant = function (questId, applicantHandle, action, btnEl) {
        if (!questId || !applicantHandle) return;
        const body = new URLSearchParams({ questId, applicantHandle, action });
        fetch(ctx + '/quest-decision', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                if (!data.success) {
                    window.showToast(data.title || 'Action Failed', data.message || 'Could not update applicant.', 'warning');
                    return;
                }
                const triggerBtn = document.querySelector('[data-quest-id="' + questId + '"][onclick*="openQuestApplicantsModal"]');
                if (triggerBtn) {
                    if (data.allStatuses) {
                        const serialized = Object.keys(data.allStatuses).map((k) => k + ':' + data.allStatuses[k]).join(',');
                        triggerBtn.setAttribute('data-applicant-statuses', serialized);
                    }
                    if (typeof data.spotsLeft === 'number') {
                        triggerBtn.setAttribute('data-spots-left', String(data.spotsLeft));
                    }
                    const rawPins = (triggerBtn.getAttribute('data-applicant-pins') || '').trim();
                    if (data.completionPin) {
                        const pMap = {};
                        if (rawPins) {
                            rawPins.split(',').forEach((p) => {
                                const i = p.lastIndexOf(':');
                                if (i > 0) pMap[p.slice(0, i).trim()] = p.slice(i + 1).trim();
                            });
                        }
                        pMap[applicantHandle] = data.completionPin;
                        triggerBtn.setAttribute('data-applicant-pins', Object.keys(pMap).map((k) => k + ':' + pMap[k]).join(','));
                    }
                    window.openQuestApplicantsModal(triggerBtn);
                }
                window.showToast(data.title, data.message);
                refreshIcons();
            });
    };

    // ---------- Personal Lead <-> Peer Quest Chat ----------
    let activeChatQuestId = '';
    let activeChatPeerHandle = '';

    function escapeChatHtml(text) {
        return String(text == null ? '' : text)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function renderQuestChatMessages(messages) {
        const feed = document.getElementById('qcChatFeed');
        if (!feed) return;
        if (!messages || messages.length === 0) {
            feed.innerHTML = '<div class="quest-chat-empty">No messages yet. Say hello to coordinate details!</div>';
            return;
        }
        feed.innerHTML = messages.map((m) => {
            const cls = m.mine ? 'mine' : 'theirs';
            return '<div class="quest-chat-bubble ' + cls + '">'
                + '<div class="quest-chat-sender">' + escapeChatHtml(m.senderHandle) + ' &bull; ' + escapeChatHtml(m.createdAt || '') + '</div>'
                + '<div class="quest-chat-text">' + escapeChatHtml(m.messageText) + '</div>'
                + '</div>';
        }).join('');
        feed.scrollTop = feed.scrollHeight;
    }

    window.openQuestChatModal = function (questIdOrBtn, peerHandle, questTitle) {
        if (!questIdOrBtn) return;
        if (typeof questIdOrBtn === 'object' && typeof questIdOrBtn.getAttribute === 'function') {
            window.openQuestChat(
                questIdOrBtn.getAttribute('data-quest-id') || '',
                questIdOrBtn.getAttribute('data-peer-handle') || '',
                questIdOrBtn.getAttribute('data-other-handle') || questIdOrBtn.getAttribute('data-peer-handle') || '',
                questIdOrBtn.getAttribute('data-quest-title') || 'Quest Chat'
            );
            return;
        }
        window.openQuestChat(
            String(questIdOrBtn),
            String(peerHandle || ''),
            String(peerHandle || ''),
            String(questTitle || 'Quest Chat')
        );
    };

    window.openQuestChat = function (questId, peerHandle, otherHandle, questTitle) {
        activeChatQuestId = questId;
        activeChatPeerHandle = peerHandle;
        const titleEl = document.getElementById('qcChatTitle');
        const subEl = document.getElementById('qcChatSub');
        const feed = document.getElementById('qcChatFeed');
        const input = document.getElementById('qcChatInput');
        if (titleEl) titleEl.textContent = otherHandle ? ('Chat with ' + otherHandle) : 'Quest Chat';
        if (subEl) subEl.textContent = questTitle || 'Active quest conversation';
        if (feed) feed.innerHTML = '<div class="quest-chat-empty">Loading messages...</div>';
        if (input) input.value = '';
        window.openModal('questChatModal');
        refreshIcons();

        fetch(ctx + '/api/messages?questId=' + encodeURIComponent(questId) + '&peerHandle=' + encodeURIComponent(peerHandle))
            .then((r) => r.json())
            .then((data) => {
                if (!data.success) {
                    if (feed) feed.innerHTML = '<div class="quest-chat-empty">' + escapeChatHtml(data.message || 'Could not load messages.') + '</div>';
                    return;
                }
                renderQuestChatMessages(data.messages);
                window.loadNotifications();
                if (input) input.focus();
            })
            .catch(() => {
                if (feed) feed.innerHTML = '<div class="quest-chat-empty">Could not load messages. Please try again.</div>';
            });
    };

    window.sendQuestChatMessage = function (e) {
        e.preventDefault();
        const input = document.getElementById('qcChatInput');
        const sendBtn = document.getElementById('qcChatSendBtn');
        const message = (input ? input.value : '').trim();
        if (!message || !activeChatQuestId || !activeChatPeerHandle) return;
        if (sendBtn) sendBtn.disabled = true;

        fetch(ctx + '/api/messages', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body: new URLSearchParams({
                questId: activeChatQuestId,
                peerHandle: activeChatPeerHandle,
                message: message
            })
        })
            .then((r) => r.json())
            .then((data) => {
                if (sendBtn) sendBtn.disabled = false;
                if (!data.success) {
                    window.showToast('Message Not Sent', data.message || 'Could not send message.', 'warning');
                    return;
                }
                if (input) input.value = '';
                renderQuestChatMessages(data.messages);
            })
            .catch(() => {
                if (sendBtn) sendBtn.disabled = false;
                window.showToast('Message Not Sent', 'Network error. Please try again.', 'warning');
            });
    };

    // ---------- Organizer: I Sent ₹[amount] (Two-Sided Payout Handshake) ----------
    window.claimOrganizerPayout = function (questId, applicantHandle, btnEl) {
        const card = btnEl ? btnEl.closest('.applicant-card') : null;
        const refInput = card ? card.querySelector('.js-payout-ref-input') : null;
        const payoutRef = refInput ? refInput.value.trim() : '';
        if (btnEl) btnEl.disabled = true;

        const body = new URLSearchParams({
            questId: questId,
            applicantHandle: applicantHandle,
            action: 'claimPayout',
            payoutRef: payoutRef
        });
        fetch(ctx + '/quest-decision', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                if (!data.success) {
                    if (btnEl) btnEl.disabled = false;
                    window.showToast(data.title || 'Action Failed', data.message || 'Could not update payout.', 'warning');
                    return;
                }
                const actions = card ? card.querySelector('.js-qa-actions') : null;
                if (actions) {
                    const profileLink = '<a class="btn btn-outline btn-sm" href="' + ctx + '/profile?handle=' + encodeURIComponent(applicantHandle) + '">View Profile</a>';
                    const refLabel = data.payoutRef ? ' (' + data.payoutRef + ')' : '';
                    actions.innerHTML = '<span class="payout-pill payout-pill-pending">' + iconHtml('clock', 'icon-xs') + ' Waiting for Peer Confirmation' + refLabel + '</span>' + profileLink;
                }
                const triggerBtn = document.querySelector('[data-quest-id="' + questId + '"][onclick*="openQuestApplicantsModal"]');
                if (triggerBtn) {
                    const rawPay = (triggerBtn.getAttribute('data-applicant-payouts') || '').trim();
                    const pMap = {};
                    if (rawPay) {
                        rawPay.split(',').forEach((p) => {
                            const i = p.lastIndexOf(':');
                            if (i > 0) pMap[p.slice(0, i).trim()] = p.slice(i + 1).trim();
                        });
                    }
                    pMap[applicantHandle] = 'PAYMENT_CLAIMED';
                    triggerBtn.setAttribute('data-applicant-payouts', Object.keys(pMap).map((k) => k + ':' + pMap[k]).join(','));
                }
                refreshIcons();
                window.showToast(data.title, data.message);
            });
    };

    // ---------- Peer: Flag Missing PIN (Disputed) ----------
    window.reportMissingPin = function (questId) {
        const body = new URLSearchParams({
            action: 'missingPin',
            questId: questId,
            format: 'json'
        });
        fetch(ctx + '/complete-quest', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8',
                'Accept': 'application/json'
            },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                if (!data.success) {
                    window.showToast('Action Failed', data.message || 'Could not flag this application.', 'warning');
                    return;
                }
                const card = document.getElementById('appCard-' + questId);
                if (card) {
                    const pill = card.querySelector('.js-app-status');
                    if (pill) {
                        pill.className = 'status-pill status-rejected js-app-status';
                        pill.textContent = 'Disputed';
                    }
                    const form = card.querySelector('.js-pin-form');
                    if (form) {
                        const disputedBar = document.createElement('div');
                        disputedBar.className = 'app-payout-bar js-payout-bar';
                        disputedBar.innerHTML = '<span class="payout-pill payout-pill-disputed">'
                            + iconHtml('alert-triangle', 'icon-xs')
                            + ' Disputed \u00B7 PIN Not Provided</span>';
                        form.replaceWith(disputedBar);
                    }
                }
                const postBtn = document.getElementById('orgPostNewGigBtn');
                if (postBtn) postBtn.disabled = true;
                refreshIcons();
                window.showToast(data.title, data.message, 'warning');
            });
    };

    // ---------- Peer: Confirm Payment Received / Not Received ----------
    window.confirmQuestPayout = function (questId, received) {
        const body = new URLSearchParams({
            action: 'confirmPayout',
            questId: questId,
            received: received ? 'true' : 'false',
            format: 'json'
        });
        fetch(ctx + '/complete-quest', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8',
                'Accept': 'application/json'
            },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                if (!data.success) {
                    window.showToast('Update Failed', data.message || 'Could not update payout status.', 'warning');
                    return;
                }
                const card = document.getElementById('appCard-' + questId);
                const bar = card ? card.querySelector('.js-payout-bar') : null;
                if (bar) {
                    if (data.payoutStatus === 'PAID') {
                        bar.innerHTML = '<span class="payout-pill payout-pill-paid">' + iconHtml('badge-check', 'icon-xs') + ' Paid (Cash/UPI)</span>';
                    } else {
                        bar.innerHTML = '<span class="payout-pill payout-pill-disputed">' + iconHtml('alert-triangle', 'icon-xs') + ' Payout Disputed</span>';
                    }
                }
                if (data.payoutStatus === 'DISPUTED') {
                    const postBtn = document.getElementById('orgPostNewGigBtn');
                    if (postBtn) postBtn.disabled = true;
                }
                refreshIcons();
                window.showToast(data.title, data.message, data.payoutStatus === 'DISPUTED' ? 'warning' : '');
            });
    };

    window.copyHandOffPin = function (pin, btnEl) {
        if (!pin) return;
        const done = () => {
            if (btnEl) {
                btnEl.innerHTML = iconHtml('check', 'icon-xs') + ' Copied';
                refreshIcons();
                setTimeout(() => {
                    btnEl.innerHTML = iconHtml('copy', 'icon-xs') + ' Copy';
                    refreshIcons();
                }, 1600);
            }
            window.showToast('PIN Copied', 'Share ' + pin + ' with the student when work is delivered.');
        };
        if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(pin).then(done).catch(done);
        } else {
            done();
        }
    };

    // ---------- Peer: Verify 4-Digit Hand-Off PIN ----------
    window.verifyQuestPin = function (e, questId) {
        e.preventDefault();
        const form = e.target;
        const input = form.querySelector('.pin-input');
        const errEl = form.querySelector('.js-pin-error');
        const submitBtn = form.querySelector('.pin-verify-btn');
        const pin = (input ? input.value : '').trim();

        if (errEl) errEl.textContent = '';
        form.classList.remove('pin-error-shake');

        if (!/^\d{4}$/.test(pin)) {
            if (errEl) errEl.textContent = 'Enter a 4-digit numeric PIN.';
            void form.offsetWidth;
            form.classList.add('pin-error-shake');
            return;
        }

        if (submitBtn) submitBtn.disabled = true;
        const body = new URLSearchParams({ questId: questId, pin: pin, format: 'json' });
        fetch(ctx + '/complete-quest', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8',
                'Accept': 'application/json'
            },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                if (submitBtn) submitBtn.disabled = false;
                if (!data.success) {
                    if (errEl) errEl.textContent = data.message || 'Invalid PIN \u2014 ask the organizer for the 4-digit hand-off code.';
                    void form.offsetWidth;
                    form.classList.add('pin-error-shake');
                    if (input) input.select();
                    return;
                }

                const card = document.getElementById('appCard-' + questId);
                if (card) {
                    const pill = card.querySelector('.js-app-status');
                    if (pill) {
                        pill.className = 'status-pill status-completed js-app-status';
                        pill.textContent = 'Completed';
                    }
                    const payBar = document.createElement('div');
                    payBar.className = 'app-payout-bar js-payout-bar';
                    payBar.innerHTML = '<span class="payout-pill payout-pill-pending">'
                        + iconHtml('clock', 'icon-xs')
                        + ' Pending Cash/UPI (direct from organizer)</span>';
                    form.replaceWith(payBar);
                }

                const stampProgressText = data.stampUnlocked
                    ? data.stampName + ' stamp unlocked (' + data.stampCount + 'x verified)!'
                    : data.milestoneProgress + ' / ' + data.milestoneTarget + ' to ' + data.stampName;

                window.openQuestClearedModal({
                    title: data.questTitle || 'Quest Cleared',
                    verifiedBy: data.verifiedBy || 'SideQuest Campus',
                    payout: data.payout || 0,
                    payoutLabel: 'Pending Cash/UPI (direct from organizer)',
                    xp: data.awardedPts || 120,
                    progressText: stampProgressText,
                    icon: data.stampUnlocked ? 'award' : 'trophy'
                });
                window.showToast('Quest Verified!', data.message);
                refreshIcons();
            })
            .catch(() => {
                if (submitBtn) submitBtn.disabled = false;
                if (errEl) errEl.textContent = 'Could not verify right now. Please try again.';
            });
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

    // ---------- Explore Mobile Collapsible Filters ----------
    window.toggleExploreFilters = function () {
        const wrap = document.getElementById('exploreFiltersWrap');
        const btn = document.getElementById('exploreFilterToggleBtn');
        if (!wrap || !btn) return;
        const isOpen = wrap.classList.toggle('open');
        btn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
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
            if (typeof window.closeProfilePostViewer === 'function') {
                const wrap = document.getElementById('pvMediaWrap');
                if (wrap) {
                    const vid = wrap.querySelector('video');
                    if (vid) vid.pause();
                    wrap.innerHTML = '';
                }
            }
            window.toggleSidebar(false);
            clearTimeout(progressTimer);
        }
    });

    // ---------- Prevent Scroll Jump on Refresh ----------
    if ('scrollRestoration' in window.history) {
        window.history.scrollRestoration = 'manual';
    }

    // ---------- Topbar Notification Bell (Unread quest_messages) ----------
    let notifItemsCache = [];

    function updateNotifUI(data) {
        const badge = document.getElementById('notifBadge');
        const list = document.getElementById('notifDropdownList');
        const countLabel = document.getElementById('notifDropdownCount');
        const count = (data && typeof data.unreadCount === 'number') ? data.unreadCount : 0;
        notifItemsCache = (data && Array.isArray(data.items)) ? data.items : [];

        if (badge) {
            if (count > 0) {
                badge.textContent = count > 99 ? '99+' : String(count);
                badge.style.display = 'inline-flex';
            } else {
                badge.textContent = '0';
                badge.style.display = 'none';
            }
        }
        if (countLabel) {
            countLabel.textContent = count > 0 ? (count + ' unread') : '';
        }
        if (!list) return;
        if (count === 0 || notifItemsCache.length === 0) {
            list.innerHTML = '<div class="notif-empty">All caught up</div>';
            return;
        }
        list.innerHTML = notifItemsCache.map((n, idx) => {
            const rawTitle = n.questTitle || 'Quest';
            const shortTitle = rawTitle.length > 26 ? rawTitle.slice(0, 26) + '...' : rawTitle;
            const rawMsg = n.messageText || '';
            const shortMsg = rawMsg.length > 64 ? rawMsg.slice(0, 64) + '...' : rawMsg;
            return '<button type="button" class="notif-item" onclick="openNotificationChat(' + idx + ')">'
                + '<div class="notif-item-title"><strong>' + escapeChatHtml(n.senderHandle) + '</strong> sent a message on <strong>' + escapeChatHtml(shortTitle) + '</strong></div>'
                + '<div class="notif-item-preview">' + escapeChatHtml(shortMsg) + '</div>'
                + '<div class="notif-item-time">' + escapeChatHtml(n.createdAt || '') + '</div>'
                + '</button>';
        }).join('');
    }

    window.loadNotifications = function () {
        if (!document.getElementById('notifBellBtn')) return;
        fetch(ctx + '/api/notifications')
            .then((r) => r.ok ? r.json() : null)
            .then((data) => {
                if (data && data.success) updateNotifUI(data);
            })
            .catch(() => { });
    };

    window.toggleNotificationsDropdown = function (e) {
        if (e) e.stopPropagation();
        const dd = document.getElementById('notifDropdown');
        const btn = document.getElementById('notifBellBtn');
        if (!dd || !btn) return;
        const willOpen = !dd.classList.contains('open');
        dd.classList.toggle('open', willOpen);
        btn.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
        if (willOpen) {
            window.loadNotifications();
        }
    };

    window.openNotificationChat = function (idx) {
        const item = notifItemsCache[idx];
        const dd = document.getElementById('notifDropdown');
        const btn = document.getElementById('notifBellBtn');
        if (dd) dd.classList.remove('open');
        if (btn) btn.setAttribute('aria-expanded', 'false');
        if (!item) return;
        window.openQuestChat(item.questId, item.peerHandle || item.senderHandle, item.senderHandle, item.questTitle);
        setTimeout(() => { window.loadNotifications(); }, 350);
    };

    document.addEventListener('click', (e) => {
        const wrap = document.getElementById('notifWrap');
        const dd = document.getElementById('notifDropdown');
        const btn = document.getElementById('notifBellBtn');
        if (dd && dd.classList.contains('open') && wrap && !wrap.contains(e.target)) {
            dd.classList.remove('open');
            if (btn) btn.setAttribute('aria-expanded', 'false');
        }
    });

    // ---------- DOM Ready ----------
    document.addEventListener('DOMContentLoaded', () => {
        window.scrollTo(0, 0);
        refreshIcons();
        initFeaturedCarousel();
        initCommunityChat();
        initUrgentFlashDrops();
        window.loadNotifications();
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
    window.addEventListener('load', refreshIcons);
    refreshIcons();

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
        if (xpEl) xpEl.textContent = '+' + (opts.xp || 250) + ' pts';
        if (payoutEl) payoutEl.textContent = opts.payoutLabel || ('Perk: \u20B9' + (opts.payout || 300) + ' stipend');
        if (progressEl) progressEl.textContent = opts.progressText || ((opts.xp ? ('+' + opts.xp + ' pts added \u2022 ') : '') + 'Stamp Progress Updated');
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

    // ---------- Flash Drop Urgency Helper ----------
    function parseHoursLeft(timeStr) {
        if (!timeStr) return 24;
        const s = String(timeStr).toLowerCase();
        const hrMatch = s.match(/(\d+(?:\.\d+)?)\s*h/);
        const minMatch = s.match(/(\d+)\s*m/);
        if (hrMatch && minMatch) return parseFloat(hrMatch[1]) + parseInt(minMatch[1], 10) / 60;
        if (hrMatch) return parseFloat(hrMatch[1]);
        if (minMatch) return parseInt(minMatch[1], 10) / 60;
        return 24;
    }

    function initUrgentFlashDrops() {
        document.querySelectorAll('.flash-story-btn').forEach((btn) => {
            const claimed = btn.getAttribute('data-claimed') === 'true';
            const hrs = parseHoursLeft(btn.getAttribute('data-time'));
            const ring = btn.querySelector('.flash-ring');
            if (ring && !claimed && hrs <= 2) {
                ring.classList.add('urgent');
            }
        });
    }

    // ---------- Flash Story Drops Viewer ----------
    window.openFlashStory = function (el) {
        activeFlashId = el.getAttribute('data-id');
        const headline = el.getAttribute('data-headline');
        const detail = el.getAttribute('data-detail');
        const payout = el.getAttribute('data-payout');
        const timeLeft = el.getAttribute('data-time') || '';
        const location = el.getAttribute('data-location');
        const poster = el.getAttribute('data-poster');
        const iconName = el.getAttribute('data-icon') || 'zap';
        const claimed = el.getAttribute('data-claimed') === 'true';
        const hrsLeft = parseHoursLeft(timeLeft);
        const isUrgent = !claimed && hrsLeft <= 2;

        const card = document.getElementById('flashStoryCard');
        if (card) {
            card.style.background = isUrgent
                ? 'linear-gradient(155deg, #1E1B4B 0%, #3730A3 55%, #0E7490 100%)'
                : 'linear-gradient(155deg, #0F172A 0%, #3346D1 60%, #0284C7 100%)';
        }
        document.getElementById('fsPoster').textContent = poster + ' \u2022 Flash Drop';
        document.getElementById('fsTime').innerHTML = iconHtml('clock', 'icon-xs') + ' ' + timeLeft;
        document.getElementById('fsIconWrap').innerHTML = iconHtml(iconName, 'icon-lg');
        document.getElementById('fsHeadline').textContent = headline;
        document.getElementById('fsDetail').textContent = detail;
        const ptsReward = parseInt(payout || '0', 10) >= 300 ? 180 : 120;
        document.getElementById('fsPayout').textContent = '+' + ptsReward + ' pts';
        document.getElementById('fsLocation').innerHTML = iconHtml('map-pin', 'icon-xs') + ' ' + location;

        // Animated urgency bar
        const urgencyBox = document.getElementById('fsUrgencyBox');
        const urgencyLabel = document.getElementById('fsUrgencyLabel');
        const urgencyTime = document.getElementById('fsUrgencyTime');
        const urgencyFill = document.getElementById('fsUrgencyFill');
        if (urgencyBox && urgencyLabel && urgencyTime && urgencyFill) {
            const pct = claimed ? 100 : Math.max(12, Math.min(98, Math.round((1 - Math.min(hrsLeft, 24) / 24) * 100)));
            urgencyLabel.textContent = claimed ? 'Claimed' : (isUrgent ? 'Urgent \u2022 Ending Soon' : 'Time Remaining');
            urgencyTime.textContent = claimed ? 'Locked in' : timeLeft;
            urgencyFill.classList.toggle('is-urgent', isUrgent);
            urgencyFill.style.width = '0%';
            requestAnimationFrame(() => requestAnimationFrame(() => {
                urgencyFill.style.width = pct + '%';
            }));
        }

        const claimBtn = document.getElementById('fsClaimBtn');
        if (claimed) {
            claimBtn.innerHTML = iconHtml('check-circle-2', 'icon-sm') + ' Already Claimed';
            claimBtn.disabled = true;
            claimBtn.className = 'btn btn-claimed btn-block';
        } else {
            claimBtn.innerHTML = iconHtml('zap', 'icon-sm') + ' Claim Flash Drop (+' + ptsReward + ' pts)';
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
                            btn.className = 'btn btn-pending btn-sm js-claim-btn';
                            btn.innerHTML = iconHtml('clock', 'icon-xs') + ' In Progress';
                            btn.disabled = true;
                        }
                        const squadBtn = el.querySelector('.js-squad-btn');
                        if (squadBtn) squadBtn.style.display = 'none';
                    });
                    window.showToast(
                        'Application Submitted \u2014 In Progress',
                        'Go to My Applications and enter the organizer\'s 4-digit Hand-Off PIN once the task is done to unlock points.'
                    );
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
    function formatTime12h(hhmm) {
        if (!hhmm || !hhmm.includes(':')) return '';
        const parts = hhmm.split(':');
        let h = parseInt(parts[0], 10);
        const m = parts[1];
        if (isNaN(h)) return '';
        const suffix = h >= 12 ? 'PM' : 'AM';
        h = h % 12;
        if (h === 0) h = 12;
        return h + ':' + m + ' ' + suffix;
    }

    function buildQuestTimeWindow() {
        const dayEl = document.getElementById('pqDay');
        const startEl = document.getElementById('pqStartTime');
        const endEl = document.getElementById('pqEndTime');
        const day = dayEl ? dayEl.value : 'Flexible';
        if (day === 'Flexible') {
            return 'Flexible today';
        }
        const s = formatTime12h(startEl ? startEl.value : '');
        const e = formatTime12h(endEl ? endEl.value : '');
        if (s && e) return day + ' \u2022 ' + s + ' - ' + e;
        if (s) return day + ' \u2022 ' + s;
        if (e) return day + ' \u2022 Until ' + e;
        return day;
    }

    window.previewQuestTimeWindow = function () {
        const dayEl = document.getElementById('pqDay');
        const startEl = document.getElementById('pqStartTime');
        const endEl = document.getElementById('pqEndTime');
        const hiddenEl = document.getElementById('pqTime');
        const previewEl = document.getElementById('pqTimePreview');
        const isFlex = dayEl && dayEl.value === 'Flexible';
        if (startEl) startEl.disabled = !!isFlex;
        if (endEl) endEl.disabled = !!isFlex;
        const formatted = buildQuestTimeWindow();
        if (hiddenEl) hiddenEl.value = formatted;
        if (previewEl) previewEl.textContent = formatted;
    };

    window.formatQuestTimeWindow = function () {
        const hiddenEl = document.getElementById('pqTime');
        if (hiddenEl) hiddenEl.value = buildQuestTimeWindow();
        return true;
    };

    window.syncPostQuestForm = function () {
        const typeEl = document.getElementById('pqType');
        const gateEl = document.getElementById('pqSkillGated');
        const skillWrap = document.getElementById('pqSkillWrap');
        const squadWrap = document.getElementById('pqSquadWrap');
        if (!typeEl) return;
        if (squadWrap) squadWrap.style.display = typeEl.value === 'SHIFT' ? 'block' : 'none';
        if (skillWrap && gateEl) skillWrap.style.display = gateEl.checked ? 'block' : 'none';
        if (typeof window.previewQuestTimeWindow === 'function') window.previewQuestTimeWindow();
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

    // ---------- Profile: Verified Campus Stamp Verification Receipt Modal ----------
    const STAMP_SAMPLE_QUESTS = {
        HACKATHON: [
            { title: 'Inter-College 24h Hackathon Squad', meta: 'Backend & API Sprint' },
            { title: 'Debug JDBC Connection Pool Lab Task', meta: '@cs.dept \u2022 Verified' },
            { title: 'Campus AI Transit Tracker Prototype', meta: 'Squad Build \u2022 Completed' }
        ],
        PIXEL: [
            { title: 'Design 5-Slide Hackathon Pitch Deck', meta: '@ecell.campus \u2022 Verified' },
            { title: 'Aarohan Fest Event Photography & Reels', meta: '@aarohan.fest \u2022 Completed' },
            { title: 'Club Launch Poster & Social Kit', meta: 'Design Studio \u2022 Verified' }
        ],
        CREW: [
            { title: 'Tech Fest Stage Management Crew', meta: 'Main Auditorium \u2022 Verified' },
            { title: 'Registration & Check-In Desk Lead', meta: 'Main Gate Plaza \u2022 Completed' },
            { title: 'AV & Tech Desk Operations Shift', meta: 'Seminar Block B \u2022 Verified' }
        ],
        SCRIBE: [
            { title: 'Edit 3-Page Robotics Club Newsletter', meta: '@robotics.club \u2022 Verified' },
            { title: 'Catalog New Engineering Journals', meta: '@central.library \u2022 Completed' },
            { title: 'Compile Semester Lab Study Notes', meta: 'Peer Archive \u2022 Verified' }
        ]
    };

    window.openStampReceipt = function (el) {
        if (!el) return;
        const key = el.getAttribute('data-stamp-key') || 'HACKATHON';
        const name = el.getAttribute('data-stamp-name') || 'Campus Stamp';
        const kicker = el.getAttribute('data-stamp-kicker') || 'VERIFIED \u2022 CAMPUS';
        const count = parseInt(el.getAttribute('data-stamp-count') || '1', 10);
        const iconName = el.getAttribute('data-stamp-icon') || 'award';
        const theme = el.getAttribute('data-stamp-theme') || 'ink-indigo';

        const seal = document.getElementById('srSeal');
        if (seal) {
            seal.className = 'ink-stamp ink-stamp-sm ' + theme;
            seal.innerHTML = '<div class="ink-stamp-ring">' + iconHtml(iconName, 'icon-md') + '</div>';
        }
        document.getElementById('srKicker').textContent = kicker;
        document.getElementById('srTitle').textContent = name;
        document.getElementById('srCountBadge').textContent = count + 'x verified';

        // Match real completed stories from the profile page first, then fill with relevant sample entries
        const matcher = key === 'HACKATHON' ? /java|code|hack|debug|jdbc|dev|app/
            : key === 'PIXEL' ? /ppt|slide|poster|design|reel|photo|video/
            : key === 'CREW' ? /crew|fest|stage|event|shift|ops|check/
            : /note|journal|newsletter|write|edit|catalog|script/;

        const entries = [];
        document.querySelectorAll('.story-card-tile').forEach((tile) => {
            const cat = (tile.getAttribute('data-cat') || '').toLowerCase();
            const title = tile.getAttribute('data-title') || '';
            const hay = (cat + ' ' + title).toLowerCase();
            if (matcher.test(hay)) {
                entries.push({
                    title: title,
                    meta: (tile.getAttribute('data-vouched-by') || '@campus') + ' \u2022 ' + (tile.getAttribute('data-date') || 'Verified')
                });
            }
        });

        const fallback = STAMP_SAMPLE_QUESTS[key] || STAMP_SAMPLE_QUESTS.HACKATHON;
        let idx = 0;
        const targetLen = Math.min(Math.max(entries.length, Math.min(count, 3)), 4);
        while (entries.length < targetLen && idx < fallback.length) {
            const candidate = fallback[idx++];
            if (!entries.some((e) => e.title.toLowerCase() === candidate.title.toLowerCase())) {
                entries.push(candidate);
            }
        }

        const listEl = document.getElementById('srQuestsList');
        if (listEl) {
            listEl.innerHTML = entries.map((item) =>
                '<li class="receipt-item">'
                + '<span class="receipt-item-dot">' + iconHtml('check-circle-2', 'icon-xs') + '</span>'
                + '<div class="receipt-item-copy">'
                + '<div class="receipt-item-title"></div>'
                + '<div class="receipt-item-meta"></div>'
                + '</div>'
                + '</li>'
            ).join('');
            const rows = listEl.querySelectorAll('.receipt-item');
            entries.forEach((item, i) => {
                rows[i].querySelector('.receipt-item-title').textContent = item.title;
                rows[i].querySelector('.receipt-item-meta').textContent = item.meta;
            });
        }

        window.openModal('stampReceiptModal');
        refreshIcons();
    };

    // ---------- Profile: Instagram-Style Showcase Post Viewer ----------
    window.openProfilePostViewer = function (el) {
        if (!el) return;
        const src = el.getAttribute('data-media-src') || '';
        const type = el.getAttribute('data-media-type') || 'image';
        const caption = el.getAttribute('data-caption') || '';
        const tag = el.getAttribute('data-tag') || '';
        const created = el.getAttribute('data-created') || '';
        const author = el.getAttribute('data-author') || '';

        const wrap = document.getElementById('pvMediaWrap');
        if (wrap) {
            wrap.innerHTML = '';
            if (type === 'video') {
                const video = document.createElement('video');
                video.src = src;
                video.controls = true;
                video.autoplay = true;
                video.playsInline = true;
                wrap.appendChild(video);
            } else {
                const img = document.createElement('img');
                img.src = src;
                img.alt = caption || 'Showcase post';
                wrap.appendChild(img);
            }
        }
        const authorEl = document.getElementById('pvAuthor');
        const tagEl = document.getElementById('pvTag');
        const capEl = document.getElementById('pvCaption');
        const createdEl = document.getElementById('pvCreated');
        if (authorEl) authorEl.textContent = author;
        if (tagEl) {
            tagEl.textContent = tag;
            tagEl.style.display = tag ? '' : 'none';
        }
        if (capEl) capEl.textContent = caption;
        if (createdEl) createdEl.textContent = created;

        window.openModal('profilePostViewerModal');
        refreshIcons();
    };

    window.closeProfilePostViewer = function () {
        const wrap = document.getElementById('pvMediaWrap');
        if (wrap) {
            const vid = wrap.querySelector('video');
            if (vid) vid.pause();
            wrap.innerHTML = '';
        }
        window.closeModal('profilePostViewerModal');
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
        document.getElementById('psPayout').textContent = '+' + el.getAttribute('data-payout') + ' pts';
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

    // ---------- Featured Events 3-Slide Carousel ----------
    let carouselIndex = 0;
    let carouselTimer = null;

    function renderCarouselSlide(index) {
        const root = document.getElementById('featuredCarousel');
        if (!root) return;
        const slides = root.querySelectorAll('.featured-slide');
        const dots = root.querySelectorAll('.carousel-dot');
        if (!slides.length) return;
        carouselIndex = (index + slides.length) % slides.length;
        slides.forEach((s, i) => s.classList.toggle('active', i === carouselIndex));
        dots.forEach((d, i) => d.classList.toggle('active', i === carouselIndex));
    }

    function startCarouselAuto() {
        stopCarouselAuto();
        carouselTimer = setInterval(() => {
            renderCarouselSlide(carouselIndex + 1);
        }, 6000);
    }

    function stopCarouselAuto() {
        if (carouselTimer) {
            clearInterval(carouselTimer);
            carouselTimer = null;
        }
    }

    function initFeaturedCarousel() {
        const root = document.getElementById('featuredCarousel');
        if (!root) return;
        renderCarouselSlide(0);
        startCarouselAuto();
        root.addEventListener('mouseenter', stopCarouselAuto);
        root.addEventListener('mouseleave', startCarouselAuto);
    }

    window.moveCarousel = function (delta) {
        renderCarouselSlide(carouselIndex + delta);
        startCarouselAuto();
    };

    window.goToCarouselSlide = function (index) {
        renderCarouselSlide(index);
        startCarouselAuto();
    };

    // ---------- Squad Finder: Quick-Preview, Pitch Note, Request to Join & Manage Requests ----------
    let activeManageSquadId = null;
    let activePreviewSquadId = null;

    window.handleSquadCardClick = function (e, squadId) {
        if (e && e.target && e.target.closest('button, a, input, textarea, select')) {
            return;
        }
        window.openSquadPreviewModal(squadId, false);
    };

    window.openSquadPreviewModal = function (squadId, focusPitch) {
        const card = document.getElementById('squadCard-' + squadId);
        if (!card) return;
        activePreviewSquadId = squadId;

        const title = card.getAttribute('data-squad-title') || 'Squad';
        const comp = card.getAttribute('data-competition') || 'Competition';
        const desc = card.getAttribute('data-desc') || '';
        const lead = card.getAttribute('data-lead') || '@campus';
        const deadline = card.getAttribute('data-deadline') || '';
        const location = card.getAttribute('data-location') || '';
        const members = card.getAttribute('data-members') || '0';
        const maxMembers = card.getAttribute('data-max') || '4';
        const spots = card.getAttribute('data-spots') || '0';
        const isFull = card.getAttribute('data-full') === 'true';
        const isLead = card.getAttribute('data-is-lead') === 'true';
        const isMember = card.getAttribute('data-is-member') === 'true';
        const isPending = card.getAttribute('data-is-pending') === 'true';
        const skillsRaw = (card.getAttribute('data-skills') || '').trim();
        const skills = skillsRaw ? skillsRaw.split(',').map((s) => s.trim()).filter(Boolean) : [];

        document.getElementById('spCompetition').textContent = comp;
        document.getElementById('spMemberCount').innerHTML = iconHtml('users', 'icon-xs') + ' ' + members + ' / ' + maxMembers + ' Members';
        document.getElementById('spModalTitle').textContent = title;
        document.getElementById('spDescription').textContent = desc;
        document.getElementById('spLead').textContent = lead;
        document.getElementById('spDeadline').textContent = deadline;
        document.getElementById('spLocation').textContent = location;

        const avatarStack = document.getElementById('spAvatarStack');
        if (avatarStack) {
            const leadInit = lead.replace(/^@/, '').slice(0, 2).toUpperCase() || 'SQ';
            avatarStack.innerHTML = '<span class="mini-av">' + leadInit + '</span>'
                + '<span class="mini-av">RK</span>'
                + '<span class="mini-av alt">+' + spots + '</span>';
        }

        const skillsEl = document.getElementById('spSkillsList');
        if (skillsEl) {
            skillsEl.innerHTML = skills.length
                ? skills.map((s) => '<span class="tag-chip skill-need">' + s + '</span>').join('')
                : '<span class="tag-chip">Open Role</span>';
        }

        const pitchGroup = document.getElementById('spPitchGroup');
        const pitchInput = document.getElementById('spPitchNote');
        const submitBtn = document.getElementById('spSubmitBtn');
        const canJoin = !isLead && !isMember && !isPending && !isFull;

        if (pitchGroup) pitchGroup.style.display = canJoin ? '' : 'none';
        if (pitchInput) pitchInput.value = '';
        if (submitBtn) {
            if (isLead) {
                submitBtn.style.display = '';
                submitBtn.type = 'button';
                submitBtn.disabled = false;
                submitBtn.className = 'btn btn-primary btn-sm';
                submitBtn.innerHTML = iconHtml('clipboard-list', 'icon-xs') + ' Manage Requests';
                submitBtn.onclick = function () {
                    window.closeModal('squadPreviewModal');
                    window.openManageSquadModal(squadId);
                };
            } else if (isMember) {
                submitBtn.style.display = '';
                submitBtn.type = 'button';
                submitBtn.disabled = true;
                submitBtn.className = 'btn btn-claimed btn-sm';
                submitBtn.innerHTML = iconHtml('check-circle-2', 'icon-xs') + ' Joined';
                submitBtn.onclick = null;
            } else if (isPending) {
                submitBtn.style.display = '';
                submitBtn.type = 'button';
                submitBtn.disabled = true;
                submitBtn.className = 'btn btn-pending btn-sm';
                submitBtn.innerHTML = iconHtml('clock', 'icon-xs') + ' Request Sent';
                submitBtn.onclick = null;
            } else if (isFull) {
                submitBtn.style.display = '';
                submitBtn.type = 'button';
                submitBtn.disabled = true;
                submitBtn.className = 'btn btn-outline btn-sm';
                submitBtn.textContent = 'Squad Full';
                submitBtn.onclick = null;
            } else {
                submitBtn.style.display = '';
                submitBtn.type = 'submit';
                submitBtn.disabled = false;
                submitBtn.className = 'btn btn-primary btn-sm';
                submitBtn.innerHTML = iconHtml('user-plus', 'icon-xs') + ' Request to Join';
                submitBtn.onclick = null;
            }
        }

        window.openModal('squadPreviewModal');
        if (focusPitch && canJoin && pitchInput) {
            setTimeout(() => pitchInput.focus(), 140);
        }
    };

    window.submitSquadJoinWithPitch = function (e) {
        e.preventDefault();
        if (!activePreviewSquadId) return;
        const note = (document.getElementById('spPitchNote')?.value || '').trim();
        window.requestJoinSquad(activePreviewSquadId, note);
    };

    window.requestJoinSquad = function (squadId, pitchNote) {
        const body = new URLSearchParams({ action: 'request', squadId: squadId });
        if (pitchNote) body.append('note', pitchNote);
        fetch(ctx + '/squad-action', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                if (data.success) {
                    const card = document.getElementById('squadCard-' + squadId);
                    if (card) card.setAttribute('data-is-pending', 'true');
                    const btn = document.getElementById('joinSquadBtn-' + squadId);
                    if (btn) {
                        btn.className = 'btn btn-pending btn-sm';
                        btn.disabled = true;
                        btn.innerHTML = iconHtml('clock', 'icon-xs') + ' Request Sent';
                    }
                    window.closeModal('squadPreviewModal');
                    refreshIcons();
                    window.showToast(data.title, data.message);
                } else {
                    window.showToast(data.title || 'Could not send request', data.message || 'Please try again.', 'warning');
                }
            });
    };

    function renderManageSquadList(squadId) {
        const dataBox = document.getElementById('squadData-' + squadId);
        const listEl = document.getElementById('manageSquadList');
        const countEl = document.getElementById('squadCount-' + squadId);
        const titleEl = document.getElementById('manageSquadTitle');
        const membersEl = document.getElementById('manageSquadMembers');
        const card = document.getElementById('squadCard-' + squadId);
        if (!dataBox || !listEl) return;

        if (titleEl && card) titleEl.textContent = card.getAttribute('data-squad-title') || 'Squad Requests';
        if (membersEl && countEl) membersEl.textContent = countEl.textContent.trim();

        const items = dataBox.querySelectorAll('.js-req-item');
        listEl.innerHTML = '';

        if (!items.length) {
            listEl.innerHTML = '<div class="section-sub" style="padding:12px 0;text-align:center;">No join requests yet.</div>';
            return;
        }

        items.forEach((item) => {
            const reqId = item.getAttribute('data-req-id');
            const handle = item.getAttribute('data-handle') || '';
            const name = item.getAttribute('data-name') || handle;
            const initials = item.getAttribute('data-initials') || 'SQ';
            const xp = item.getAttribute('data-xp') || '0';
            const status = item.getAttribute('data-status') || 'PENDING';
            const note = item.getAttribute('data-note') || '';
            const skillsRaw = item.getAttribute('data-skills') || '';
            const skills = skillsRaw ? skillsRaw.split(',').filter(Boolean) : [];

            const cardDiv = document.createElement('div');
            cardDiv.className = 'applicant-card';

            let skillChips = '';
            skills.forEach((s) => {
                skillChips += '<span class="tag-chip">' + s.trim() + '</span>';
            });

            let actionHtml = '';
            if (status === 'PENDING') {
                actionHtml = '<button type="button" class="btn btn-outline btn-sm" onclick="decideSquadRequest(\'' + squadId + '\', \'' + reqId + '\', false)">Reject</button>'
                    + '<button type="button" class="btn btn-primary btn-sm" onclick="decideSquadRequest(\'' + squadId + '\', \'' + reqId + '\', true)">Accept</button>';
            } else if (status === 'ACCEPTED') {
                actionHtml = '<span class="status-pill status-accepted">Accepted</span>';
            } else {
                actionHtml = '<span class="status-pill status-rejected">Rejected</span>';
            }

            cardDiv.innerHTML = '<div class="applicant-top">'
                + '<div class="applicant-identity">'
                + '<span class="avatar-circle sm">' + initials + '</span>'
                + '<div><div class="applicant-handle">' + handle + '</div>'
                + '<div class="applicant-sub">' + name + '</div></div>'
                + '</div>'
                + '<span class="applicant-xp">' + xp + ' pts</span>'
                + '</div>'
                + (note ? '<p class="applicant-note">' + note + '</p>' : '')
                + '<div class="quest-tags">' + skillChips + '</div>'
                + '<div class="applicant-actions">' + actionHtml + '</div>';

            listEl.appendChild(cardDiv);
        });
        refreshIcons();
    }

    window.openManageSquadModal = function (squadId) {
        activeManageSquadId = squadId;
        renderManageSquadList(squadId);
        window.openModal('manageSquadModal');
    };

    window.decideSquadRequest = function (squadId, requestId, accept) {
        const body = new URLSearchParams({
            action: accept ? 'accept' : 'reject',
            squadId: squadId,
            requestId: requestId
        });
        fetch(ctx + '/squad-action', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                if (!data.success) {
                    window.showToast(data.title || 'Action failed', data.message || 'Please try again.', 'warning');
                    return;
                }
                const dataItem = document.querySelector('#squadData-' + squadId + ' .js-req-item[data-req-id="' + requestId + '"]');
                if (dataItem) {
                    if (accept) {
                        dataItem.setAttribute('data-status', 'ACCEPTED');
                    } else {
                        dataItem.remove();
                    }
                }
                const countEl = document.getElementById('squadCount-' + squadId);
                if (countEl) {
                    const numEl = countEl.querySelector('.js-squad-members');
                    if (numEl) numEl.textContent = String(data.currentMembers);
                }
                const spotsEl = document.getElementById('squadSpots-' + squadId);
                if (spotsEl) {
                    spotsEl.innerHTML = data.full
                        ? '<strong>Squad Full</strong>'
                        : '<strong>' + data.spotsNeeded + '</strong> ' + (data.spotsNeeded === 1 ? 'spot' : 'spots') + ' open';
                }
                const badgeEl = document.getElementById('pendingBadge-' + squadId);
                if (badgeEl) badgeEl.textContent = String(data.pendingCount);

                renderManageSquadList(squadId);
                window.showToast(data.title, data.message);
            });
    };

    // ---------- Interest Communities Join / Joined Toggle + Discover Collapse ----------
    function syncDiscoverToggleLabel() {
        const discoverGrid = document.getElementById('commDiscoverGrid');
        const wrap = document.getElementById('commDiscoverWrap');
        const textEl = document.getElementById('commDiscoverToggleText');
        const btn = document.getElementById('commDiscoverToggleBtn');
        if (!discoverGrid || !wrap || !textEl || !btn) return;
        const count = discoverGrid.querySelectorAll('.community-card').length;
        const isOpen = wrap.classList.contains('open');
        if (count === 0) {
            btn.style.display = 'none';
            wrap.classList.remove('open');
            return;
        }
        btn.style.display = '';
        textEl.textContent = isOpen
            ? 'Hide non-joined communities'
            : '+ Discover More Communities (' + count + ')';
        btn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
    }

    window.toggleDiscoverCommunities = function () {
        const wrap = document.getElementById('commDiscoverWrap');
        if (!wrap) return;
        const isOpen = wrap.classList.toggle('open');
        syncDiscoverToggleLabel();
        if (isOpen) {
            wrap.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        }
    };

    window.toggleCommunity = function (communityId) {
        const body = new URLSearchParams({ communityId: communityId });
        fetch(ctx + '/community-toggle', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                if (!data.success) {
                    window.showToast(data.title || 'Error', data.message || 'Could not update community.', 'warning');
                    return;
                }
                const joined = !!data.joined;
                const card = document.getElementById('commCard-' + communityId);
                const btn = document.getElementById('commBtn-' + communityId);
                const countWrap = document.getElementById('commCount-' + communityId);
                const joinedGrid = document.getElementById('commJoinedGrid');
                const discoverGrid = document.getElementById('commDiscoverGrid');

                if (btn) {
                    btn.setAttribute('data-joined', String(joined));
                    btn.className = 'btn ' + (joined ? 'btn-claimed' : 'btn-primary') + ' btn-sm btn-block js-comm-btn';
                    btn.innerHTML = iconHtml(joined ? 'check-circle-2' : 'plus', 'icon-xs') + ' <span>' + (joined ? 'Joined' : 'Join') + '</span>';
                }
                if (countWrap) {
                    const num = countWrap.querySelector('.js-comm-num');
                    if (num) num.textContent = String(data.memberCount);
                }
                if (card) {
                    card.setAttribute('data-joined', String(joined));
                    card.classList.toggle('is-joined-tab', joined);
                    if (joined && joinedGrid) {
                        joinedGrid.appendChild(card);
                    } else if (!joined && discoverGrid) {
                        discoverGrid.appendChild(card);
                    }
                }
                syncDiscoverToggleLabel();
                refreshIcons();
                window.showToast(data.title, data.message);
            });
    };

    // ---------- Community Live Discussion Feed ----------
    let activeCommunityId = null;

    function renderCommunityChat(communityId) {
        const card = document.getElementById('commCard-' + communityId);
        const dataBox = document.getElementById('commData-' + communityId);
        const feed = document.getElementById('commChatFeed');
        if (!card || !dataBox || !feed) return;

        activeCommunityId = communityId;
        document.querySelectorAll('.community-card').forEach((c) => {
            c.classList.toggle('active-circle', c.getAttribute('data-comm-id') === communityId);
        });

        const titleEl = document.getElementById('commChatTitle');
        const focusEl = document.getElementById('commChatFocus');
        const iconEl = document.getElementById('commChatIcon');
        const countBadge = document.getElementById('commChatCountBadge');

        if (titleEl) titleEl.textContent = card.getAttribute('data-comm-name') || 'Community';
        if (focusEl) focusEl.textContent = card.getAttribute('data-comm-focus') || '';
        if (iconEl) iconEl.innerHTML = iconHtml(card.getAttribute('data-comm-icon') || 'globe');

        const msgs = dataBox.querySelectorAll('.js-comm-msg');
        if (countBadge) countBadge.textContent = msgs.length + ' messages';

        feed.innerHTML = '';
        if (!msgs.length) {
            feed.innerHTML = '<div class="section-sub" style="padding:18px 0;text-align:center;">No messages yet. Start the conversation!</div>';
            refreshIcons();
            return;
        }

        msgs.forEach((m) => {
            appendMessageBubble(feed, {
                senderName: m.getAttribute('data-sender-name') || 'Student',
                senderHandle: m.getAttribute('data-sender-handle') || '',
                avatarInitials: m.getAttribute('data-initials') || 'SQ',
                timestamp: m.getAttribute('data-time') || 'Now',
                text: m.getAttribute('data-text') || ''
            });
        });

        feed.scrollTop = feed.scrollHeight;
        refreshIcons();
    }

    function appendMessageBubble(feed, msg) {
        const row = document.createElement('div');
        row.className = 'comm-msg-row';

        const avatar = document.createElement('span');
        avatar.className = 'avatar-circle sm';
        avatar.textContent = msg.avatarInitials || 'SQ';

        const body = document.createElement('div');
        body.className = 'comm-msg-body';

        const meta = document.createElement('div');
        meta.className = 'comm-msg-meta';

        const nameEl = document.createElement('strong');
        nameEl.textContent = msg.senderName || 'Student';
        const handleEl = document.createElement('span');
        handleEl.className = 'comm-msg-handle';
        handleEl.textContent = msg.senderHandle || '';
        const timeEl = document.createElement('span');
        timeEl.className = 'comm-msg-time';
        timeEl.textContent = msg.timestamp || 'Just now';

        meta.appendChild(nameEl);
        if (msg.senderHandle) meta.appendChild(handleEl);
        meta.appendChild(timeEl);

        const textEl = document.createElement('p');
        textEl.className = 'comm-msg-text';
        textEl.textContent = msg.text || '';

        body.appendChild(meta);
        body.appendChild(textEl);
        row.appendChild(avatar);
        row.appendChild(body);
        feed.appendChild(row);
    }

    function initCommunityChat() {
        syncDiscoverToggleLabel();
        const firstJoined = document.querySelector('#commJoinedGrid .community-card[data-comm-id]');
        const firstCard = firstJoined || document.querySelector('.community-card[data-comm-id]');
        if (firstCard) {
            renderCommunityChat(firstCard.getAttribute('data-comm-id'));
        }
    }

    window.selectCommunity = function (communityId) {
        renderCommunityChat(communityId);
    };

    window.sendCommunityMessage = function (e) {
        e.preventDefault();
        if (!activeCommunityId) return;
        const input = document.getElementById('commChatInput');
        if (!input) return;
        const text = input.value.trim();
        if (!text) return;

        const body = new URLSearchParams({
            communityId: activeCommunityId,
            text: text
        });

        fetch(ctx + '/community-message', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body
        })
            .then((r) => r.json())
            .then((data) => {
                if (!data.success) {
                    window.showToast(data.title || 'Error', data.message || 'Could not send message.', 'warning');
                    return;
                }
                input.value = '';
                const dataBox = document.getElementById('commData-' + activeCommunityId);
                if (dataBox) {
                    const div = document.createElement('div');
                    div.className = 'js-comm-msg';
                    div.setAttribute('data-msg-id', data.id);
                    div.setAttribute('data-sender-name', data.senderName);
                    div.setAttribute('data-sender-handle', data.senderHandle);
                    div.setAttribute('data-initials', data.avatarInitials);
                    div.setAttribute('data-time', data.timestamp);
                    div.setAttribute('data-text', data.text);
                    dataBox.appendChild(div);
                }
                const numEl = document.querySelector('#commMsgCount-' + activeCommunityId + ' .js-comm-msg-num');
                if (numEl) numEl.textContent = String(data.messageCount);

                const countBadge = document.getElementById('commChatCountBadge');
                if (countBadge) countBadge.textContent = data.messageCount + ' messages';

                const feed = document.getElementById('commChatFeed');
                if (feed) {
                    appendMessageBubble(feed, data);
                    feed.scrollTop = feed.scrollHeight;
                }
                refreshIcons();
            });
    };
})();
