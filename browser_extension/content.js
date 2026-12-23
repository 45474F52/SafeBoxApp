(() => {
    const t = (key) => chrome.i18n.getMessage(key);

    const USER_TYPES = new Set(['text', 'email', 'tel', '']);
    const MAX_RETRIES = 10;
    // Не мигаем при быстром локальном совпадении.
    const SEARCH_DELAY_MS = 280;

    let box = null, anchor = null, boxKind = null;
    let suppressUntil = 0, retryTimer = null, retries = 0;
    let searchTimer = null, requestToken = 0;
    let activeItems = null;

    function clearSearchTimer() {
        if (searchTimer) { clearTimeout(searchTimer); searchTimer = null; }
    }

    // Пароль живёт только пока открыт список.
    function wipeItems() {
        if (!activeItems) return;
        for (const item of activeItems) {
            item.password = '';
            item.username = '';
        }
        activeItems = null;
    }

    function remove() {
        clearSearchTimer();
        requestToken++;
        if (box) box.remove();
        box = null; anchor = null; boxKind = null;
        wipeItems();
        if (retryTimer) { clearTimeout(retryTimer); retryTimer = null; }
        retries = 0;
    }

    const isPw = (el) => el?.tagName === 'INPUT' && (el.type || '').toLowerCase() === 'password';

    function isUser(el) {
        if (el?.tagName !== 'INPUT') return false;
        const type = (el.type || 'text').toLowerCase();
        if (!USER_TYPES.has(type)) return false;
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
        const titleNode = document.createElement('div');
        titleNode.className = 'safebox-autofill-title';
        titleNode.textContent = title;
        r.appendChild(titleNode);
        if (sub) {
            const subNode = document.createElement('div');
            subNode.className = 'safebox-autofill-sub';
            subNode.textContent = sub;
            r.appendChild(subNode);
        }
        if (onPick) r.addEventListener('mousedown', (e) => { e.preventDefault(); onPick(); });
        return r;
    }

    function statusRow(text, busy) {
        const r = document.createElement('div');
        r.className = 'safebox-autofill-status';
        if (busy) {
            const spinner = document.createElement('span');
            spinner.className = 'safebox-autofill-spinner';
            r.appendChild(spinner);
        }
        const label = document.createElement('span');
        label.textContent = text;
        r.appendChild(label);
        return r;
    }

    function render(field, data, kind) {
        if (box && anchor === field && boxKind === kind && kind !== 'list') return;
        if (box) box.remove();
        wipeItems();
        anchor = field; boxKind = kind;
        box = document.createElement('div');
        box.className = 'safebox-autofill-dropdown';

        if (kind === 'searching') {
            box.appendChild(statusRow(t('searching'), true));
        } else if (kind === 'empty') {
            box.appendChild(statusRow(t('notFound'), false));
        } else if (kind === 'starting') {
            box.appendChild(statusRow(t('starting'), true));
        } else if (kind === 'locked') {
            box.appendChild(statusRow(t('locked'), false));
            box.appendChild(row(t('unlock'), null, () => {
                chrome.runtime.sendMessage({ type: 'safebox_unlock' });
                remove();
            }));
        } else {
            activeItems = data;
            for (const item of data) {
                box.appendChild(row(item.title || item.username || t('noTitle'), item.username || '', () => {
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
        clearSearchTimer();
        const token = ++requestToken;

        searchTimer = setTimeout(() => {
            searchTimer = null;
            if (token !== requestToken) return;
            if (document.activeElement !== field) return;
            render(field, null, 'searching');
        }, SEARCH_DELAY_MS);

        chrome.runtime.sendMessage({ type: 'safebox_lookup', url: location.href }, (resp) => {
            void chrome.runtime.lastError;
            if (token !== requestToken) return;
            clearSearchTimer();
            if (!resp || document.activeElement !== field) { remove(); return; }
            if (resp.error === 'starting') { render(field, null, 'starting'); scheduleRetry(field); return; }
            if (resp.error === 'locked') { render(field, null, 'locked'); return; }
            if (resp.error || !Array.isArray(resp.passwords)) { remove(); return; }
            retries = 0;
            if (!resp.passwords.length) { render(field, null, 'empty'); return; }
            render(field, resp.passwords, 'list');
        });
    }

    document.addEventListener('focusin', (e) => {
        const el = e.target;
        if (Date.now() < suppressUntil) return;
        if (!isPw(el) && !isUser(el)) return;
        suppressBrowserAutofill(el);
        if (anchor && anchor !== el) remove();
        lookup(el);
    });

    document.addEventListener('focusout', (e) => {
        if (!box) return;
        const next = e.relatedTarget;
        if (next && (box.contains(next) || next === anchor)) return;
        remove();
    }, true);

    document.addEventListener('click', (e) => {
        if (!box || !anchor) return;
        if (e.target !== anchor) return;
        if (boxKind === 'empty') lookup(anchor);
    }, true);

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
            const field = anchor;
            remove();
            lookup(field);
        }
    });
})();