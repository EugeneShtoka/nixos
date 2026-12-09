// Actions and Logs as direct icons at the left of the header; the menu at the right edge keeps the
// rest. Vue owns the header, so the observer puts them back if a re-render drops them.
const router = () => document.getElementById('app')?.__vue_app__?.config.globalProperties.$router;

new MutationObserver(() => {
	const header = document.querySelector('header');
	if (!header || header.querySelector('.quick-nav')) return;
	const nav = document.createElement('nav');
	nav.className = 'quick-nav';
	for (const [path, icon, title] of [['/', 'home', 'Actions'], ['/logs', 'text-box-outline', 'Logs']]) {
		const a = document.createElement('a');
		a.href = path;
		a.title = title;
		a.setAttribute('aria-label', title);
		a.innerHTML = `<span class="mdi" style="--icon: url(/custom-webui/mdi/${icon}.svg)"></span>`;
		// Through the router, so the page and its live updates stay instead of a full reload.
		a.onclick = e => { const r = router(); if (r) { e.preventDefault(); r.push(path); } };
		nav.append(a);
	}
	header.prepend(nav);
}).observe(document.body, { childList: true, subtree: true });

// Our own favicon instead of the OliveTin logo built into the page; the apple-touch-icons are that
// logo too, so they go and home-screen shortcuts fall back to the favicon.
document.querySelectorAll('link[rel~="apple-touch-icon"]').forEach(l => l.remove());
const icon = document.querySelector('link[rel~="icon"]');
if (icon) Object.assign(icon, { type: 'image/svg+xml', href: '/custom-webui/favicon.svg' });

// AWS login: a dialog over the output with the code and its device link (which fills the code in) as a
// short real link, focused so Enter opens it and Vimium hints it (xterm's own links only take a mouse).
// It also opens by itself while the click that started it still counts. The dialog follows the login and
// closes itself once AWS reports it done; Rerun starts a fresh one.
// window.terminal is OliveTin's wrapper around xterm (.terminal); every byte shown, live chunks and the
// output loaded when the popup opens alike, goes through its write(), so the hook sits there.
new MutationObserver(() => {
	const term = window.terminal;
	if (!term?.terminal?.element || term.deviceLinkHook) return;
	term.deviceLinkHook = true;
	let output = '', dialog = null;
	const write = term.write.bind(term), reset = term.reset.bind(term);
	term.reset = () => { output = ''; dialog?.remove(); dialog = null; return reset(); };
	term.write = (text, done) => {
		output += text;
		// aws-sso-login.sh prints "Code: <code>", then the autofill URL (no fixed shape: AWS changed it once).
		// Up to the line end only, so a chunk ending mid-URL waits for the rest.
		const [, code, url] = output.match(/Code: (\S+)\s+(https:\/\/\S+)\s/) ?? [];
		if (url && !dialog) {
			dialog = document.createElement('dialog');
			dialog.className = 'device-login';
			dialog.innerHTML = '<h2>AWS login</h2><p class="code"></p><a target="_blank" rel="noopener">Approve in AWS</a>'
				+ '<p class="state">Waiting for approval…</p><button type="button">Close</button>';
			dialog.querySelector('.code').textContent = code;
			dialog.querySelector('a').href = url;
			dialog.querySelector('button').onclick = () => dialog.close();
			// Inside the view, so leaving the page takes the dialog with it.
			term.terminal.element.before(dialog);
			dialog.showModal();
			dialog.querySelector('a').focus();
			if (navigator.userActivation?.isActive) window.open(url, '_blank', 'noopener');
		}
		if (dialog) {
			// The script passes on only AWS's success and error lines.
			const ok = /Successfully logged in/.test(output), error = output.match(/^.*[Ee]rror.*$/m)?.[0];
			if ((ok || error) && !dialog.dataset.done) {
				dialog.dataset.done = ok ? 'ok' : 'error';
				dialog.querySelector('.state').textContent = ok ? 'Logged in.' : error;
				if (ok) setTimeout(() => dialog?.close(), 1500);
			}
		}
		return write(text, done);
	};
}).observe(document.body, { childList: true, subtree: true });
