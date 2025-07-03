const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.sendCommentNotification = functions.firestore
  .document('comments/{commentId}')
  .onCreate(async (snap, context) => {
    const comment = snap.data();
    const postOwnerId = comment.postOwnerId;

    const userDoc = await admin.firestore().collection('users').doc(postOwnerId).get();
    const token = userDoc.data().fcmToken;

    if (token) {
      await admin.messaging().send({
        token: token,
        notification: {
          title: 'New Comment!',
          body: `${comment.username} commented on your post.`,
        },
      });
    }
  });
