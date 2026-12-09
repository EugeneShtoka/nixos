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

// AWS login: its device link as a short real link above the output, focused so Enter opens it (xterm's
// own links only take a mouse). It also opens by itself while the click that started it still counts.
let awsOutput = '', awsOutputId;
window.addEventListener('EventOutputChunk', ({ payload: p }) => {
	const term = window.terminal;
	if (!term?.element || p.executionTrackingId !== term.executionTrackingId) return;
	if (awsOutputId !== p.executionTrackingId) [awsOutputId, awsOutput] = [p.executionTrackingId, ''];
	awsOutput += p.output;
	// Up to the line end only, so a chunk ending mid-URL waits for the rest.
	const [, url, code] = awsOutput.match(/(https:\/\/\S*user_code=(\S+))\s/) ?? [];
	if (!url || term.element.parentElement.querySelector('.device-link')) return;
	const a = Object.assign(document.createElement('a'), { className: 'device-link', href: url, target: '_blank', rel: 'noopener', textContent: `Approve AWS login · ${code}` });
	term.element.before(a);
	a.focus();
	if (navigator.userActivation?.isActive) window.open(url, '_blank', 'noopener');
});
