document.addEventListener('focusin', async (event) => {
    const target = event.target;
    if (!target || target.type !== 'password' || target.dataset.safebox_filled) {
        return;
    }

    const form = target.closest('form') || document.body;
    const userField = [...form.querySelectorAll('input')]
        .find(i => ['text', 'email', 'username'].includes(i.type) && !i.disabled);

    if (!userField) return;

    window.lastPasswordField = target;
    window.lastUserField = userField;
});

chrome.runtime.onMessage.addListener((msg, sender, sendResponse) => {
    if (msg.action === 'fill_credentials' && msg.credentials) {
        console.log('[SafeBox] Received credentials to fill');

        const { username, password } = msg.credentials;
        const activeField = document.activeElement;
        let passwordField = null;
        let userField = null;

        if (window.lastPasswordField && window.lastUserField) {
            passwordField = window.lastPasswordField;
            userField = window.lastUserField;
        }
        else if (activeField?.type === 'password') {
            passwordField = activeField;
            const form = activeElement.closest('form') || document.body;
            userField = [...form.querySelectorAll('input')]
                .find(i => ['text', 'email', 'username'].includes(i.type) && !i.disabled);
        }
        else {
            passwordField = document.querySelector('input[type="password"]');
            if (passwordField) {
                const form = passwordField.closest('form') || document.body;
                userField = [...form.querySelectorAll('input')]
                    .find(i => ['text', 'email', 'username'].includes(i.type) && !i.disabled);
            }
        }

        if (userField && passwordField && username && password) {
            fillField(userField, username);
            fillField(passwordField, password);
            passwordField.dataset.safebox_filled = 'true';
            console.log('[SafeBox] Fields filled successfully');
        } else {
            console.warn('[SafeBox] Could not find fields to fill', {
                hasUserField: !!userField,
                hasPasswordField: !!passwordField,
                hasUsername: !!username,
                hasPassword: !!password
            });
        }

        sendResponse({ status: 'ok' });
    }
    return true;
});

function fillFields(userField, passwordField, username, password) {
    fillField(userField, username);
    fillField(passwordField, password);
    passwordField.dataset.safebox_filled = 'true';
}

function fillField(el, value) {
    if (!el || !value) return;
    el.value = value;
    el.dispatchEvent(new Event('input', { bubbles: true }));
    el.dispatchEvent(new Event('change', { bubbles: true }));
    console.log('[SafeBox] Dispatched input/change events');
}

window.addEventListener('load', () => {
    setTimeout(() => {
        const passwordField = document.querySelector('input[type="password"]');
        if (passwordField && !passwordField.dataset.safebox_filled) {
            passwordField.dispatchEvent(new Event('focusin', { bubbles: true }));
        }
    }, 1000);
});