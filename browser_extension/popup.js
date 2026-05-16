const BRIDGE_URL = 'http://127.0.0.1:1104';

const passwordSection = document.getElementById('passwordSection');
const accountsSection = document.getElementById('accountsSection');
const passwordInput = document.getElementById('password');
const unlockBtn = document.getElementById('unlockBtn');
const errorEl = document.getElementById('error');
const statusEl = document.getElementById('status');
const accountsList = document.getElementById('accountsList');
const domainNameEl = document.getElementById('domainName');
const backButton = document.getElementById('backButton');

let currentTabUrl = null;
let masterPassword = null;
let hasActiveSession = false;

backButton.addEventListener('click', showPasswordSection);
passwordInput.addEventListener('keypress', (e) => {
  if (e.key === 'Enter') handleUnlock();
});
unlockBtn.addEventListener('click', handleUnlock);

chrome.tabs.query({ active: true, currentWindow: true }, (tabs) => {
  if (tabs[0]) {
    currentTabUrl = tabs[0].url;
    const domain = new URL(currentTabUrl).hostname;
    domainNameEl.textContent = domain;
  }
});

window.addEventListener('DOMContentLoaded', async () => {
  try {
    const tabs = await chrome.tabs.query({ active: true, currentWindow: true });
    if (tabs[0] && tabs[0].url) {
      currentTabUrl = tabs[0].url;
      const domain = new URL(currentTabUrl).hostname;
      domainNameEl.textContent = domain;
    } else {
      console.warn('[Popup] No active tab found');
    }
  } catch (e) {
    console.error('[Popup] Error getting tab:', e);
  }

  const { bridge_token, session_expiry } = await chrome.storage.local.get(['bridge_token', 'session_expiry']);

  const isSessionValid = bridge_token && (!session_expiry || Date.now() < session_expiry);

  console.log('[Popup] Session check:', { 
    hasToken: !!bridge_token, 
    isValid: isSessionValid 
  });

  if (isSessionValid && currentTabUrl) {
    hasActiveSession = true;
    await loadAccountsForCurrentSite();
  } else {
    console.log('[Popup] Session invalid or no URL, showing password form');
    showPasswordSection();
  }
});

async function loadAccountsForCurrentSite() {
  if (!currentTabUrl) {
    showError('No active tab');
    showPasswordSection();
    return;
  }

  const { bridge_token } = await chrome.storage.local.get('bridge_token');
  if (!bridge_token) {
    showPasswordSection();
    return;
  }

  try {
    statusEl.textContent = 'Loading accounts...';

    const response = await fetch(`${BRIDGE_URL}/autofill`, {
      method: 'POST',
      headers: { 
        'Content-Type': 'application/json',
        'X-Auth': bridge_token
      },
      body: JSON.stringify({ url: currentTabUrl })
    });

    const data = await response.json();

    if (!response.ok) {
      if (response.status === 401) {
        await chrome.storage.local.remove(['bridge_token', 'session_expiry']);
        showPasswordSection();
        return;
      }
      showError(data.error || 'Failed to load data');
      return;
    }

    if (Array.isArray(data) && data.length > 1) {
      showAccountsList(data);
    } else if (Array.isArray(data) && data.length === 1) {
      await fillCredentials(data[0]);
      statusEl.textContent = '✓ Filled!';
      setTimeout(() => window.close(), 800);
    } else {
      showError('No accounts found for this site');
    }
  } catch (e) {
    console.error('Load accounts error:', e);
    showError('Bridge not responding');
  }
}

async function handleUnlock() {
  const password = passwordInput.value.trim();

  if (!password) {
    showError('Password is required');
    return;
  }

  masterPassword = password;
  setLoading(true);

  try {
    const unlockRes = await fetch(`${BRIDGE_URL}/unlock-with-password`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ password })
    });

    const unlockData = await unlockRes.json();

    if (!unlockRes.ok) {
      showError(unlockData.error || 'Unlock failed');
      setLoading(false);
      return;
    }

    if (unlockData.token) {
      const expiry = Date.now() + (15 * 60 * 1000);
      await chrome.storage.local.set({
        bridge_token: unlockData.token,
        session_expiry: expiry
      });
      console.log('[Popup] Token saved');
    } else {
      console.warn('[Popup] No token in unlock response');
    }

    await loadAccountsForCurrentSite();
  } catch (e) {
    console.error('Unlock error:', e);
    showError('Bridge not responding. Is SafeBox running?');
    setLoading(false);
  }
}

function showAccountsList(accounts) {
  passwordSection.classList.add('hidden');
  accountsSection.classList.add('visible');

  accountsList.innerHTML = '';

  accounts.forEach((account, index) => {
    const item = document.createElement('div');
    item.className = 'account-item';
    item.innerHTML = `
      <div class="account-username">${escapeHtml(account.login || account.username || 'No username')}</div>
      ${account.url ? `<div class="account-url">${escapeHtml(account.url)}</div>` : ''}
      ${account.description ? `<div class="account-description">${escapeHtml(account.description)}</div>` : ''}
    `;

    item.addEventListener('click', () => {
      fillCredentials(account);
    });

    accountsList.appendChild(item);
  });
}

async function fillCredentials(account) {
  try {
    const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
    if (!tab || !tab.url || (!tab.url.startsWith('http://') && !tab.url.startsWith('https://'))) {
      showError('Cannot fill on this page');
      return;
    }
    await chrome.tabs.sendMessage(tab.id, {
      action: 'fill_credentials',
      credentials: {
        username: account.login || account.username,
        password: account.password,
        description: account.description
      }
    });

    statusEl.textContent = '✓ Filled!';
    setTimeout(() => {
      statusEl.textContent = '';
    }, 2000);
  } catch (e) {
    showError('Failed to fill credentials');
    console.error(e);
  }
}

function showPasswordSection() {
  hasActiveSession = false;
  accountsSection.classList.remove('visible');
  passwordSection.classList.remove('hidden');
  passwordInput.value = '';
  passwordInput.focus();
  errorEl.textContent = '';
  statusEl.textContent = '';
  setLoading(false);
}

function setLoading(loading) {
  unlockBtn.disabled = loading;
  passwordInput.disabled = loading;
  unlockBtn.textContent = loading ? 'Unlocking...' : 'Unlock';
  if (loading) {
    statusEl.textContent = 'Connecting to SafeBox...';
    errorEl.textContent = '';
  }
}

function showError(message) {
  errorEl.textContent = message;
  statusEl.textContent = '';
}

function escapeHtml(text) {
  const div = document.createElement('div');
  div.textContent = text;
  return div.innerHTML;
}