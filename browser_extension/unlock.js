const RU = (navigator.language || '').toLowerCase().startsWith('ru');
const T = RU
    ? {
        title: 'Разблокировать SafeBox', ph: 'Мастер-пароль', go: 'Разблокировать',
        wrong: 'Неверный пароль', throttled: 'Слишком часто, подождите', other: 'Приложение недоступно'
    }
    : {
        title: 'Unlock SafeBox', ph: 'Master password', go: 'Unlock',
        wrong: 'Wrong password', throttled: 'Too many attempts, wait', other: 'App is not available'
    };

document.getElementById('title').textContent = T.title;
const pw = document.getElementById('pw');
pw.placeholder = T.ph;
const go = document.getElementById('go');
go.textContent = T.go;
const err = document.getElementById('err');

function submit() {
    err.textContent = '';
    go.disabled = true;
    chrome.runtime.sendMessage({ type: 'safebox_unlock_submit', masterPassword: pw.value }, (resp) => {
        go.disabled = false;
        pw.value = '';
        if (resp?.ok) return;
        err.textContent = resp?.error === 'wrong_password' ? T.wrong
            : resp?.error === 'throttled' ? T.throttled : T.other;
        pw.focus();
    });
}
go.addEventListener('click', submit);
pw.addEventListener('keydown', (e) => { if (e.key === 'Enter') submit(); });