const admin = require('firebase-admin');
require('dotenv').config();

let isInitialized = false;

function initFirebase() {
  const adminObj = admin.default || admin;
  const currentApps = adminObj.apps || [];

  if (isInitialized || currentApps.length > 0) {
    return adminObj;
  }

  const projectId = process.env.FIREBASE_PROJECT_ID;
  const clientEmail = process.env.FIREBASE_CLIENT_EMAIL;
  let privateKey = process.env.FIREBASE_PRIVATE_KEY;

  if (privateKey) {
    privateKey = privateKey.replace(/\\n/g, '\n');
  }

  try {
    if (projectId && clientEmail && privateKey) {
      adminObj.initializeApp({
        credential: adminObj.credential.cert({
          projectId,
          clientEmail,
          privateKey,
        }),
      });
      isInitialized = true;
      console.log('Firebase Admin initialized with service account environment variables');
    } else if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
      adminObj.initializeApp({
        credential: adminObj.credential.applicationDefault(),
      });
      isInitialized = true;
      console.log('Firebase Admin initialized with applicationDefault credentials');
    } else {
      adminObj.initializeApp({
        projectId: projectId || 'demo-chat-app',
      });
      isInitialized = true;
      console.log('Firebase Admin initialized in demo/project mode');
    }
  } catch (e) {
    console.warn('Firebase Admin initialization warning:', e.message);
  }

  return adminObj;
}

const firebaseInstance = initFirebase();

module.exports = firebaseInstance;
