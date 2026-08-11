/**
 * Import function triggers from their respective submodules:
 */

const {onDocumentCreated} = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");
admin.initializeApp();

// 1. Notify on New Tip
exports.ontipcreated = onDocumentCreated("{root}/Data/Tips/{tipId}",
    async (event) => {
      const data = event.data.data();

      const payload = {
        notification: {
          title: "Equity Tip! 📈",
          body: `${data.company}: ${data.bs} @ ${data.buyPrice}`,
        },
        android: {
          notification: {
            sound: "default",
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
            },
          },
        },
        topic: event.params.root === "Dev" ? "admin" : "global",
      };

      return admin.messaging().send(payload);
    });

// 2. Notify on New Trust Box Item
exports.ontrustboxcreated = onDocumentCreated("{root}/Data/TrustBox/{id}",
    async (event) => {
      const data = event.data.data();

      const payload = {
        notification: {
          title: "Trust Box Verified! ✅",
          body: data.status.includes("Profit") ?
                `New verified profit of ${data.message} shared!` :
                "New performance proof shared in Trust Box!",
        },
        android: {
          notification: {
            sound: "default",
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
            },
          },
        },
        topic: event.params.root === "Dev" ? "admin" : "global",
      };

      return admin.messaging().send(payload);
    });

// 3. Notify on Special Tips Review
exports.onspecialtipsreviewcreated = onDocumentCreated(
    "{root}/Data/NiftyTips/{id}",
    async (event) => {
      const data = event.data.data();

      const payload = {
        notification: {
          title: data.type === "image" ?
                 "Nifty Tips Review 📸" :
                 "Nifty Tips Update 🔔",
          body: data.message || "New performance screenshots shared!",
        },
        android: {
          notification: {
            sound: "default",
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
            },
          },
        },
        topic: event.params.root === "Dev" ? "admin" : "global",
      };

      return admin.messaging().send(payload);
    });

// 4. Notify on News (App/Global)
exports.onnewscreated = onDocumentCreated("{root}/Data/{category}/{id}",
    async (event) => {
      const category = event.params.category;
      if (category !== "AppNews" && category !== "GlobalNews") return null;

      const data = event.data.data();

      const payload = {
        notification: {
          title: category === "AppNews" ? "App Update 📱" : "Global News 🌍",
          body: data.content,
        },
        android: {
          notification: {
            sound: "default",
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
            },
          },
        },
        topic: event.params.root === "Dev" ? "admin" : "global",
      };

      return admin.messaging().send(payload);
    });

// 5. Notify Admin on New Membership Request
exports.onmembershiprequestcreated = onDocumentCreated(
    "{root}/Data/MembershipRequests/{id}",
    async (event) => {
      const data = event.data.data();

      const payload = {
        notification: {
          title: "New Membership Request 💎",
          body: `${data.userName} requested ${data.planName} plan. ` +
                "Check admin panel!",
        },
        android: {
          notification: {
            sound: "default",
            priority: "high",
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
            },
          },
        },
        topic: "admin", // Admins should subscribe to 'admin' topic
      };

      // Also send to 'global' if you want all admins to see it
      // (assuming admins are part of global)
      // but 'admin' topic is safer for private notifications.
      return admin.messaging().send(payload);
    });

// 6. Notify Admin on New User Login (Sign up)
exports.onusercreated = onDocumentCreated(
    "{root}/Data/Users/{uid}",
    async (event) => {
      const data = event.data.data();

      // 1. Increment New User Count for Admins
      const statsRef = admin.firestore()
          .doc(`${event.params.root}/Data/AdminStats/notifications`);

      await statsRef.set({
        newUsersCount: admin.firestore.FieldValue.increment(1),
        lastUserJoined: data.name,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      }, {merge: true});

      // 2. Send Push Notification to Admins
      const payload = {
        notification: {
          title: "New User Joined! 🚀",
          body: `${data.name} (${data.phone}) just signed up.`,
        },
        android: {
          notification: {
            sound: "default",
            priority: "high",
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
            },
          },
        },
        topic: "admin",
      };

      return admin.messaging().send(payload);
    });
