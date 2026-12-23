// Ersatz-Worker: schaltet einen früher installierten Service Worker des Spiels ab (ADR-0010, Rollback plan).
// `tools/build/web-build.sh` legt ihn in jedem Build ohne PWA-Option als `index.service.worker.js` ab. Er löscht nur die
// Caches des Spiels und meldet sich ab. Er hat kein `fetch`, lädt keine Seite neu und greift nicht auf Spielstände zu.
'use strict';

// Gleich dem Präfix im Worker des Exports; Godot kürzt den Projektnamen dort auf 16 Zeichen.
// `tools/build/service_worker.py` bricht ab, wenn beide verschieden sind.
const CACHE_PREFIX = 'Ocean Trade Domi-sw-cache-';

self.addEventListener('install', () => {
	self.skipWaiting();
});

self.addEventListener('activate', (event) => {
	event.waitUntil(caches.keys()
		.then((namen) => Promise.all(namen.filter((name) => name.startsWith(CACHE_PREFIX)).map((name) => caches.delete(name))))
		.then(() => self.registration.unregister()));
});
