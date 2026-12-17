// Service Worker do sistema Bendito Sabor
// Mantem os dados sempre atualizados direto da rede (ideal para Supabase em tempo real)
// e atende aos requisitos do Google Chrome para liberar a instalacao como app (PWA).

const CACHE_NAME = 'bendito-sabor-v1';

// Ativa a nova versao do Service Worker imediatamente
self.addEventListener('install', (event) => {
  self.skipWaiting();
});

// Assume o controle das abas abertas e limpa caches antigos se houver
self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) => {
      return Promise.all(
        keys
          .filter((key) => key !== CACHE_NAME)
          .map((key) => caches.delete(key))
      );
    }).then(() => self.clients.claim())
  );
});

// Busca sempre a versao mais recente na internet (network-first)
self.addEventListener('fetch', (event) => {
  const request = event.request;

  // Ignora requisicoes que nao sejam GET (ex: gravar pedidos no Supabase)
  // e requisicoes externas para nao interferir em APIs ou bibliotecas CDN
  if (request.method !== 'GET' || !request.url.startsWith(self.location.origin)) {
    return;
  }

  event.respondWith(
    fetch(request).catch(() => {
      return caches.match(request);
    })
  );
});
