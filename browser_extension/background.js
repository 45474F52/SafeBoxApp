const WS_URL = 'ws://127.0.0.1:1104/ws';
const BRIDGE_URL = 'http://127.0.0.1:1104';

const SESSION_TTL_MS = 15 * 60 * 1000;
let sessionTimer = null;

let ws = null;
let reconnectDelay = 1000;
let reconnectTimer = null;

async function clearSession() {
  console.log('[SafeBox] Clearing session');
  await chrome.storage.local.remove('bridge_token');
  await chrome.storage.local.remove('session_expiry');
  if (sessionTimer) {
    clearTimeout(sessionTimer);
    sessionTimer = null;
  }
}

async function setSessionToken(token) {
  const expiry = Date.now() + SESSION_TTL_MS;
  
  await chrome.storage.local.set({
    bridge_token: token,
    session_expiry: expiry
  });
  
  if (sessionTimer) {
    clearTimeout(sessionTimer);
  }
  
  sessionTimer = setTimeout(() => {
    clearSession();
  }, SESSION_TTL_MS);
  
  console.log(`[SafeBox] Session set, expires in ${SESSION_TTL_MS / 1000}s`);
}

async function checkSession() {
  const { bridge_token, session_expiry } = await chrome.storage.local.get(['bridge_token', 'session_expiry']);
  
  if (bridge_token && session_expiry) {
    if (Date.now() < session_expiry) {
      const remaining = session_expiry - Date.now();
      sessionTimer = setTimeout(() => {
        clearSession();
      }, remaining);
      console.log(`[SafeBox] Session restored, ${remaining / 1000}s remaining`);
    } else {
      await clearSession();
    }
  }
}

chrome.runtime.onStartup.addListener(async () => {
  console.log('[SafeBox] Browser started — clearing session');
  await clearSession();
});

checkSession();

self.addEventListener('unload', () => {
    if (sessionTimer) {
        clearTimeout(sessionTimer);
    }
});

function connectWS() {
    if (ws?.readyState === WebSocket.OPEN) return;
    clearTimeout(reconnectTimer);

    ws = new WebSocket(WS_URL);
    ws.onopen = () => {
        reconnectDelay = 1000;
        chrome.storage.local.get('bridge_token', ({ bridge_token }) => {
            if (bridge_token && ws?.readyState === WebSocket.OPEN) {
                ws.send(JSON.stringify({ type: 'auth', token: bridge_token }));
            }
        });
    };

    ws.onmessage = async (event) => {
        try {
            const msg = JSON.parse(event.data);
            console.log('[SafeBox] WS received:', msg.type, 'token:', msg.token ? '***' : 'null');
            if (msg.type === 'token_update' && msg.token) {
                console.log('[SafeBox] Token updated via WS');
                await setSessionToken(msg.token);
                await new Promise(resolve => setTimeout(resolve, 200));
                if (lastRequestUrl) {
                    console.log('[SafeBox] Retrying autofill for ', lastRequestUrl);
                    try {
                      const creds = await doAutofill(lastRequestUrl);
                      if (creds?.username && creds?.password) {
                        const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
                        chrome.tabs.sendMessage(tab.id, { 
                          action: 'fill_credentials', 
                          credentials: creds 
                        }).catch(() => {});
                      }
                    } catch (e) {
                      console.error('[SafeBox] Retry failed:', e);
                    }
                }
            } else if (msg.type === 'locked') {
                await clearSession();
            }
        } catch (e) {
            console.error('[SafeBox] WS parse error:', e);
        }
    };

    ws.onclose = () => {
        reconnectTimer = setTimeout(() => {
            reconnectDelay = Math.min(reconnectDelay * 2, 10_000);
            connectWS();
        }, reconnectDelay);
    };
    ws.onerror = () => ws?.close();
}

connectWS();

// Обработчик от content.js
chrome.runtime.onMessage.addListener((msg, sender, sendResponse) => {
    if (msg.action === 'request_credentials') {
        chrome.storage.local.get(['bridge_token', 'session_expiry'], async ({ bridge_token, session_expiry}) => {
            if (!bridge_token || (session_expiry && Date.now() > session_expiry)) {
                if (session_expiry && Date.now() > session_expiry) {
                    await clearSession();
                }
                sendResponse({error:'locked'});
                return;
            }
        })

        doAutofill(msg.url).then(sendResponse).catch(err => {
            console.error('[SafeBox] Autofill error:', err);
            sendResponse({ error: err.message });
        });
        return true; // async
    }
});

let lastRequestUrl = null;

async function doAutofill(url) {
    lastRequestUrl = url;

    const { bridge_token } = await chrome.storage.local.get('bridge_token');

    console.log('[SafeBox] doAutofill called for', url, 'token:', bridge_token ? '***' : 'null');

    if (!bridge_token) {
        return { error: 'locked' };
    }

    try {
        const res = await fetch(`${BRIDGE_URL}/autofill`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'X-Auth': bridge_token },
            body: JSON.stringify({ url })
        });

        console.log('[SafeBox] Bridge response:', res.status, await res.clone().text());

        if (!res.ok) {
            const data = await res.json().catch(() => ({}));
            throw new Error(data.error || `HTTP ${res.status}`);
        }

        return await res.json();
    } catch (e) {
        if (e.message.includes('Failed to fetch')) {
            throw new Error('SafeBox Bridge not running');
        }
        throw e;
    }
}