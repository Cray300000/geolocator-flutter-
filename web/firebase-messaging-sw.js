importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js');

fetch('/assets/firebase_web.json')
  .then((response) => response.json())
  .then((config) => {
    const { vapidKey, ...firebaseConfig } = config;
    firebase.initializeApp(firebaseConfig);

    const messaging = firebase.messaging();
    messaging.onBackgroundMessage((payload) => {
      console.log('Background message received:', payload);
      const title = payload.notification?.title ?? 'New notification';
      const options = {
        body: payload.notification?.body ?? '',
        data: payload.data,
      };
      return self.registration.showNotification(title, options);
    });
  })
  .catch((error) => {
    console.error('firebase-messaging-sw.js failed to initialize:', error);
  });
