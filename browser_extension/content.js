(() => {
    const RU = (navigator.language || '').toLowerCase().startsWith('ru');
    const T = RU
        ? {
            locked: 'SafeBox заблокирован', unlock: 'Разблокировать',
            starting: 'Запускаю SafeBox…', noTitle: '(без названия)'
        }
        : {
            locked: 'SafeBox is locked', unlock: 'Unlock',
            starting: 'Starting SafeBox…', noTitle: '(no title)'
        };
    const USER_TYPES = new Set(['text', 'email', 'tel', '']);
    const MAX_RETRIES = 10;

    let box = null, anchor = null, boxKind = null;
    let suppressUntil = 0, retryTimer = null, retries = 0;

    function remove() {
        if (box) box.remove();
        box = null; anchor = null; boxKind = null;
        if (retryTimer) { clearTimeout(retryTimer); retryTimer = null; }
        retries = 0;
    }

    const isPw = (el) => el?.tagName === 'INPUT' && (el.type || '').toLowerCase() === 'password';

    function isUser(el) {
        if (el?.tagName !== 'INPUT') return false;
        const t = (el.type || 'text').toLowerCase();
        if (!USER_TYPES.has(t)) return false;
        const ac = (el.getAttribute('autocomplete') || '').toLowerCase();
        if (ac === 'username' || ac === 'email') return true;
        const scope = el.form || document;
        const pw = scope.querySelector('input[type="password"]');
        if (!pw) return false;
        const all = [...scope.querySelectorAll('input')];
        return all.indexOf(el) < all.indexOf(pw);
    }

    function suppressBrowserAutofill(el) {
        el.setAttribute('autocomplete', isPw(el) ? 'new-password' : 'off');
    }

    function findUsernameField(pw) {
        const scope = pw.form || document;
        const inputs = [...scope.querySelectorAll('input')];
        for (let i = inputs.indexOf(pw) - 1; i >= 0; i--) {
            const el = inputs[i];
            if (USER_TYPES.has((el.type || '').toLowerCase()) && !el.disabled && el.offsetParent !== null) return el;
        }
        return null;
    }

    function setNativeValue(el, value) {
        const desc = Object.getOwnPropertyDescriptor(Object.getPrototypeOf(el), 'value');
        if (desc && desc.set) desc.set.call(el, value); else el.value = value;
        el.dispatchEvent(new Event('input', { bubbles: true }));
        el.dispatchEvent(new Event('change', { bubbles: true }));
    }

    function fill(field, item) {
        const pw = isPw(field) ? field : (field.form || document).querySelector('input[type="password"]');
        const user = isPw(field) ? findUsernameField(field) : field;
        suppressUntil = Date.now() + 500;
        if (user && item.username) setNativeValue(user, item.username);
        if (pw && item.password) setNativeValue(pw, item.password);
        (pw || field).focus();
    }

    function position() {
        if (!box || !anchor) return;
        const r = anchor.getBoundingClientRect();
        box.style.left = `${scrollX + r.left}px`;
        box.style.top = `${scrollY + r.bottom + 4}px`;
        box.style.minWidth = `${r.width}px`;
    }

    function row(title, sub, onPick) {
        const r = document.createElement('div');
        r.className = 'safebox-autofill-item';
        const t = document.createElement('div');
        t.className = 'safebox-autofill-title';
        t.textContent = title;
        r.appendChild(t);
        if (sub) {
            const s = document.createElement('div');
            s.className = 'safebox-autofill-sub';
            s.textContent = sub;
            r.appendChild(s);
        }
        if (onPick) r.addEventListener('mousedown', (e) => { e.preventDefault(); onPick(); });
        return r;
    }

    function render(field, data, kind) {
        if (box && anchor === field && boxKind === kind) return;
        if (box) box.remove();
        anchor = field; boxKind = kind;
        box = document.createElement('div');
        box.className = 'safebox-autofill-dropdown';

        if (kind === 'starting') {
            box.appendChild(row(T.starting, null, null));
        } else if (kind === 'locked') {
            box.appendChild(row(T.locked, null, null));
            box.appendChild(row(T.unlock, null, () => {
                chrome.runtime.sendMessage({ type: 'safebox_unlock' });
                remove();
            }));
        } else {
            for (const item of data) {
                box.appendChild(row(item.title || item.username || T.noTitle, item.username || '', () => {
                    fill(field, item);
                    remove();
                }));
            }
        }
        document.body.appendChild(box);
        position();
    }

    function scheduleRetry(field) {
        if (retryTimer || retries >= MAX_RETRIES) return;
        retries++;
        retryTimer = setTimeout(() => {
            retryTimer = null;
            if (document.activeElement === field) lookup(field);
        }, 1500);
    }

    function lookup(field) {
        chrome.runtime.sendMessage({ type: 'safebox_lookup', url: location.href }, (resp) => {
            if (chrome.runtime.lastError || !resp) return;
            if (document.activeElement !== field) return;
            if (resp.error === 'starting') { render(field, null, 'starting'); scheduleRetry(field); return; }
            if (resp.error === 'locked') { render(field, null, 'locked'); return; }
            if (resp.error || !Array.isArray(resp.passwords) || !resp.passwords.length) { remove(); return; }
            retries = 0;
            render(field, resp.passwords, 'list');
        });
    }

    document.addEventListener('focusin', (e) => {
        const el = e.target;
        if (Date.now() < suppressUntil) return;
        if (!isPw(el) && !isUser(el)) return;
        suppressBrowserAutofill(el);
        lookup(el);
    });

    document.addEventListener('pointerdown', (e) => {
        if (!box) return;
        if (box.contains(e.target) || e.target === anchor) return;
        remove();
    }, true);
    document.addEventListener('keydown', (e) => { if (e.key === 'Escape') remove(); });

    const reposition = () => { if (box) requestAnimationFrame(position); };
    window.addEventListener('scroll', reposition, true);
    window.addEventListener('resize', reposition);

    chrome.runtime.onMessage.addListener((msg) => {
        if (msg?.type === 'safebox_unlocked' && anchor) {
            const f = anchor;
            remove();
            lookup(f);
        }
    });
})();