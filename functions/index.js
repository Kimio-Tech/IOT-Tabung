const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.monitorTabungStatus = functions.database.ref('/sensor/status')
  .onWrite(async (change, context) => {
    const status = change.after.val();
    
    if (status && status.toString().toUpperCase() === 'FULL') {
      // Get all device tokens (you'll need to store these when users log in)
      const tokens = await admin.database().ref('/device_tokens').once('value');
      const tokenList = [];
      tokens.forEach(token => {
        tokenList.push(token.val());
      });

      if (tokenList.length > 0) {
        const message = {
          notification: {
            title: 'Tabung Full Alert',
            body: 'Your tabung is full! Please check immediately.',
          },
          data: {
            status: 'FULL',
            click_action: 'FLUTTER_NOTIFICATION_CLICK',
            screen: 'sensor_page'
          },
          android: {
            priority: 'high',
            notification: {
              channel_id: 'tabung_alerts',
              priority: 'max',
              default_sound: true,
              default_vibrate_timings: true,
            }
          },
          tokens: tokenList
        };

        try {
          await admin.messaging().sendMulticast(message);
        } catch (error) {
          console.error('Error sending message:', error);
        }
      }
    }
});

exports.monitorTabungMotion = functions.database.ref('/sensor/motion')
  .onWrite(async (change, context) => {
    const motion = change.after.val();
    
    if (motion && motion.toString().toLowerCase().includes('shaken')) {
      const tokens = await admin.database().ref('/device_tokens').once('value');
      const tokenList = [];
      tokens.forEach(token => {
        tokenList.push(token.val());
      });

      if (tokenList.length > 0) {
        const message = {
          notification: {
            title: 'Motion Alert',
            body: 'Tabung is being shaken! Check immediately.',
          },
          data: {
            motion: 'tabung is shaken',
            click_action: 'FLUTTER_NOTIFICATION_CLICK',
            screen: 'sensor_page'
          },
          android: {
            priority: 'high',
            notification: {
              channel_id: 'tabung_alerts',
              priority: 'max',
              default_sound: true,
              default_vibrate_timings: true,
            }
          },
          tokens: tokenList
        };

        try {
          await admin.messaging().sendMulticast(message);
        } catch (error) {
          console.error('Error sending message:', error);
        }
      }
    }
});
