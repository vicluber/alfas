// Minimal service worker — enables PWA installability on Android Chrome.
// No caching strategy: all requests go straight to the network.

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', () => self.clients.claim());
self.addEventListener('fetch', (event) => {
    event.respondWith(fetch(event.request));
});
