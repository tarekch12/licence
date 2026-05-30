const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

function asTrimmedString(value) {
  return typeof value === 'string' ? value.trim() : '';
}

function asStringMap(value) {
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    return {};
  }

  return Object.entries(value).reduce((result, [key, entryValue]) => {
    if (entryValue === undefined || entryValue === null) {
      return result;
    }

    result[key] = String(entryValue);
    return result;
  }, {});
}

async function removeInvalidTokens(userId, tokens, responses) {
  const invalidTokens = [];

  responses.forEach((response, index) => {
    const code = response.error && response.error.code;
    if (
      code === 'messaging/invalid-registration-token' ||
      code === 'messaging/registration-token-not-registered'
    ) {
      invalidTokens.push(tokens[index]);
    }
  });

  if (invalidTokens.length === 0) {
    return;
  }

  await db.collection('users').doc(userId).update({
    notificationTokens: admin.firestore.FieldValue.arrayRemove(...invalidTokens),
  });
}

exports.sendPushForUserNotification = functions.firestore
  .document('users/{userId}/notifications/{notificationId}')
  .onCreate(async (snapshot, context) => {
    const notification = snapshot.data();
    const userId = context.params.userId;

    if (!notification || !userId) {
      return null;
    }

    const title = asTrimmedString(notification.title);
    const body = asTrimmedString(notification.subtitle);

    if (!title || !body) {
      return null;
    }

    const userDoc = await db.collection('users').doc(userId).get();
    const tokens = Array.isArray(userDoc.get('notificationTokens'))
      ? userDoc.get('notificationTokens').filter((token) => typeof token === 'string' && token.trim())
      : [];

    if (tokens.length === 0) {
      return null;
    }

    const data = {
      notificationId: context.params.notificationId,
      type: asTrimmedString(notification.type),
      ...asStringMap(notification.data),
    };

    const response = await messaging.sendEachForMulticast({
      tokens,
      notification: {
        title,
        body,
      },
      data,
      android: {
        priority: 'high',
        notification: {
          channelId: 'khadamati_notifications',
          priority: 'high',
          sound: 'default',
        },
      },
      apns: {
        payload: {
          aps: {
            sound: 'default',
          },
        },
      },
    });

    await Promise.all([
      snapshot.ref.update({
        pushSent: response.successCount > 0,
        pushAttemptedAt: admin.firestore.FieldValue.serverTimestamp(),
        pushSuccessCount: response.successCount,
        pushFailureCount: response.failureCount,
      }),
      removeInvalidTokens(userId, tokens, response.responses),
    ]);

    return null;
  });
