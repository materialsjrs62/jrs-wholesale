self.addEventListener('install', event => {
  self.skipWaiting();
});

self.addEventListener('activate', event => {
  event.waitUntil(self.clients.claim());
});

// Pass network requests through unchanged; existing app behaviour is preserved.
self.addEventListener('fetch', event => {});
