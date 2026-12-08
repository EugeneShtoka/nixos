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
