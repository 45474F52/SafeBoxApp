const HOST = 'com.safebox.bridge';
let unlockWinId = null, unlockTabId = null;

function native(req, cb) {
    chrome.runtime.sendNativeMessage(HOST, req, (resp) => {
        cb(chrome.runtime.lastError ? { error: chrome.runtime.lastError.message } : (resp || { error: 'empty' }));
    });
}

chrome.runtime.onMessage.addListener((msg, sender, sendResponse) => {
    if (!msg) return;

    if (msg.type === 'safebox_lookup') {
        native({ action: 'lookup', url: msg.url || sender.tab?.url || '' }, sendResponse);
        return true;
    }

    if (msg.type === 'safebox_unlock') {
        unlockTabId = sender.tab?.id ?? null;
        chrome.windows.create({
            url: chrome.runtime.getURL('unlock.html'),
            type: 'popup', width: 380, height: 260, focused: true,
        }, (w) => { unlockWinId = w?.id ?? null; });
        sendResponse({ ok: true });
        return;
    }

    if (msg.type === 'safebox_unlock_submit') {
        native({ action: 'unlock', masterPassword: msg.masterPassword || '' }, (resp) => {
            sendResponse(resp);
            if (resp.ok) {
                if (unlockWinId != null) chrome.windows.remove(unlockWinId).catch(() => { });
                if (unlockTabId != null) chrome.tabs.sendMessage(unlockTabId, { type: 'safebox_unlocked' }).catch(() => { });
                unlockWinId = unlockTabId = null;
            }
        });
        return true;
    }
});