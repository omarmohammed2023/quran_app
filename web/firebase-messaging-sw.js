// Import مكتبات Firebase اللازمة في service worker
importScripts('https://www.gstatic.com/firebasejs/9.22.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.22.0/firebase-messaging-compat.js');

// إعداد Firebase config الخاص بك
firebase.initializeApp({
  apiKey: "AIzaSyAH7fnLKyk0cDCd6V6SORwjX6-0n6FsA2s",
  authDomain: "quran-4ebdb.firebaseapp.com",
  projectId: "quran-4ebdb",
  storageBucket: "quran-4ebdb.appspot.com",
  messagingSenderId: "1078870380141",
  appId: "1:1078870380141:web:c064c67045296278bc7964",
  measurementId: "G-9K5DE97PBJ"
});

// الحصول على instance الخاص بالرسائل
const messaging = firebase.messaging();

// هنا يمكنك التعامل مع الرسائل في الخلفية (اختياري)
messaging.onBackgroundMessage(function(payload) {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/firebase-logo.png'  // أو أي أيقونة عندك
  };

  self.registration.showNotification(notificationTitle,
    notificationOptions);
});
