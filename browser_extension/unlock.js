const t = (key) => chrome.i18n.getMessage(key);

document.title = t('unlockTitle');
document.getElementById('title').textContent = t('unlockTitle');

const pw = document.getElementById('pw');
pw.placeholder = t('unlockPlaceholder');

const go = document.getElementById('go');
go.textContent = t('unlockSubmit');

const err = document.getElementById('err');

function submit() {
    err.textContent = '';
    go.disabled = true;
    const masterPassword = pw.value;
    pw.value = '';
    chrome.runtime.sendMessage({ type: 'safebox_unlock_submit', masterPassword }, (resp) => {
        void chrome.runtime.lastError;
        go.disabled = false;
        if (resp?.ok) return;
        err.textContent = resp?.error === 'wrong_password' ? t('unlockWrongPassword')
            : resp?.error === 'throttled' ? t('unlockThrottled')
                : t('unlockUnavailable');
        pw.focus();
    });
}

go.addEventListener('click', submit);
pw.addEventListener('keydown', (e) => { if (e.key === 'Enter') submit(); });
pw.focus();