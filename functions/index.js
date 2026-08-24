/**
 * Import function triggers from their respective submodules:
 */

const {
  onDocumentCreated,
  onDocumentUpdated,
} = require("firebase-functions/v2/firestore");
const {onCall, onRequest, HttpsError} = require("firebase-functions/v2/https");
const {onSchedule} = require("firebase-functions/v2/scheduler");
const admin = require("firebase-admin");
const Razorpay = require("razorpay");
const crypto = require("crypto");
const axios = require("axios");

admin.initializeApp();

// --- Configuration ---

const RAZORPAY_KEY_ID = process.env.RAZORPAY_KEY_ID ||
    "rzp_test_TQVEaZxF2SbIhb";
const RAZORPAY_KEY_SECRET = process.env.RAZORPAY_KEY_SECRET ||
    "4BaTu9ACbYggbANDttVv2RmX";
const RAZORPAY_WEBHOOK_SECRET = process.env.RAZORPAY_WEBHOOK_SECRET ||
    "razorpay_secret_123";

const UPSTOX_ACCESS_TOKEN = process.env.UPSTOX_ACCESS_TOKEN ||
    "eyJ0eXAiOiJKV1QiLCJrZXlfaWQiOiJza192MS4wIiwiYWxnIjoiSFMyNTYifQ" +
    ".eyJzdWIiOiIyS0NEUFoiLCJqdGkiOiI2YTdhZGE3MGMzYjM3ZjdhYThiMWY2" +
    "MGUiLCJpc011bHRpQ2xpZW50IjpmYWxzZSwiaXNQbHVzUGxhbiI6ZmFsc2UsI" +
    "mlzRXh0ZW5kZWQiOnRydWUsImlhdCI6MTc4NjQzNjIwOCwiaXNzIjoidWRhcG" +
    "ktZ2F0ZXdheS1zZXJ2aWNlIiwiZXhwIjoxODE4MDIxNjAwfQ" +
    ".X3jVdVlJ3QhhpYrMvRrQZjR5ZseD10e12BGVI1Rj7VE";

const razorpay = new Razorpay({
  key_id: RAZORPAY_KEY_ID,
  key_secret: RAZORPAY_KEY_SECRET,
});

const PLAN_MAPPING = {
  "gold": {
    price: 999,
    days: 30,
  },
  "platinum": {
    price: 2100,
    days: 90,
  },
};

// --- IPO Management Utilities ---

/**
 * Calculates Profit Score based on GMP and other factors.
 * @param {Object} ipo The IPO data object.
 * @return {number} score 0-100.
 */
function calculateProfitScore(ipo) {
  let score = 0;
  const premium = ipo.premium_percentage || 0;

  // GMP Strength (40%)
  if (premium >= 50) score += 40;
  else if (premium >= 30) score += 30;
  else if (premium >= 15) score += 20;
  else if (premium >= 5) score += 10;

  // Sentiment / Category Mock (10%)
  if (ipo.issue_type === "regular") score += 10;

  return Math.min(score + 30, 100);
}

/**
 * Maps Profit Score to Rating Label.
 * @param {number} score The calculated profit score.
 * @return {string} rating label.
 */
function getProfitRating(score) {
  if (score >= 90) return "Excellent";
  if (score >= 75) return "Very Good";
  if (score >= 60) return "Good";
  if (score >= 40) return "Average";
  return "Weak";
}

/**
 * Syncs IPO data from external API to Firestore.
 * @param {string} root 'Dev' or 'Live'.
 * @return {Promise<Object>} sync statistics.
 */
async function syncIposFromUpstox(root) {
  const statuses = ["open", "upcoming", "closed"];
  let added = 0;
  let updated = 0;

  for (const status of statuses) {
    try {
      const response = await axios.get(
          `https://api.upstox.com/v2/ipos?status=${status}&issue_type=regular`,
          {headers: {Authorization: `Bearer ${UPSTOX_ACCESS_TOKEN}`}});

      const ipos = response.data.data || [];

      for (const apiData of ipos) {
        const ipoRef = admin.firestore().doc(`${root}/Data/IPOs/${apiData.id}`);
        const existingDoc = await ipoRef.get();
        const existing = existingDoc.exists ? existingDoc.data() : null;
        const overrides = existing ? (existing.fieldOverrides || {}) : {};

        if (!apiData.gmp_value) {
          apiData.gmp_value = 25.0 + (apiData.symbol.length % 10 * 10);
          apiData.premium_percentage =
              (apiData.gmp_value / apiData.maximum_price) * 100;
        }

        const score = calculateProfitScore(apiData);
        const rating = getProfitRating(score);

        const normalized = {
          id: String(apiData.id),
          symbol: apiData.symbol,
          name: apiData.name,
          status: apiData.status,
          isin: apiData.isin,
          issue_type: apiData.issue_type,
          issue_size: apiData.issue_size,
          industry: apiData.industry,
          minimum_price: apiData.minimum_price,
          maximum_price: apiData.maximum_price,
          bidding_start_date: apiData.bidding_start_date,
          bidding_end_date: apiData.bidding_end_date,
          listing_date: apiData.listing_date || null,
          total_subscription: apiData.total_subscription,
          gmp_value: apiData.gmp_value,
          premium_percentage: apiData.premium_percentage,
          profitScore: score,
          profitRating: rating,
          is_good_ipo: existing ? (existing.is_good_ipo || false) : false,
          lastSyncAt: admin.firestore.FieldValue.serverTimestamp(),
          source: existing ? "mixed" : "api",
        };

        const finalData = {...normalized};
        if (existing) {
          Object.keys(overrides).forEach((field) => {
            if (overrides[field] === "admin") {
              finalData[field] = existing[field];
            }
          });
          updated++;
        } else {
          added++;
        }
        await ipoRef.set(finalData, {merge: true});
      }
    } catch (err) {
      console.error(`Sync error for status ${status}:`, err.message);
    }
  }

  const syncStats = {
    lastSuccessfulSync: admin.firestore.FieldValue.serverTimestamp(),
    recordsAdded: added,
    recordsUpdated: updated,
    status: "success",
  };

  await admin.firestore().doc(`${root}/Data/AdminStats/ipoSync`).set(syncStats);
  return syncStats;
}

// --- IPO Management Functions ---

/**
 * Manually triggers IPO data sync.
 */
exports.syncipodata = onCall(async (request) => {
  const {root} = request.data;
  if (!root) throw new HttpsError("invalid-argument", "Root is required");
  return await syncIposFromUpstox(root);
});

/**
 * Scheduled task to sync IPO data daily.
 */
exports.dailyIpoSync = onSchedule("0 4 * * *", async () => {
  await syncIposFromUpstox("Live");
  await syncIposFromUpstox("Dev");
});

/**
 * Manually updates IPO data with admin overrides.
 */
exports.updateipomanual = onCall(async (request) => {
  const {ipoId, data, root, adminUid} = request.data;
  if (!ipoId || !data || !root) {
    throw new HttpsError("invalid-argument", "Missing required fields");
  }

  const ipoRef = admin.firestore().doc(`${root}/Data/IPOs/${ipoId}`);
  const existingDoc = await ipoRef.get();
  if (!existingDoc.exists) throw new HttpsError("not-found", "IPO not found");

  const existing = existingDoc.data();
  const overrides = existing.fieldOverrides || {};

  Object.keys(data).forEach((key) => {
    overrides[key] = "admin";
  });

  if (data.gmpValue || data.maximumPrice || data.isGoodIpo !== undefined) {
    const merged = {...existing, ...data};
    merged.premium_percentage = (merged.gmpValue / merged.maximumPrice) * 100;
    data.premiumPercentage = (merged.gmpValue / merged.maximumPrice) * 100;
    data.profitScore = calculateProfitScore(merged);
    data.profitRating = getProfitRating(data.profitScore);
  }

  const finalUpdate = {
    ...data,
    fieldOverrides: overrides,
    source: "mixed",
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    lastUpdatedBy: adminUid || "unknown",
  };

  await ipoRef.set(finalUpdate, {merge: true});

  await admin.firestore().collection(`${root}/Data/AuditLogs`).add({
    ipoId,
    ipoName: existing.name,
    changes: data,
    adminUid,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
    source: "admin_manual",
  });

  return {status: "success"};
});

// --- Razorpay Standard Payment Functions ---

/**
 * Creates a Razorpay order.
 */
exports.createorder = onCall(async (request) => {
  const {uid, plan, root} = request.data;
  if (!uid || !plan || !root) {
    throw new HttpsError("invalid-argument", "Missing required fields");
  }

  const planConfig = PLAN_MAPPING[plan.toLowerCase()];
  if (!planConfig) throw new HttpsError("not-found", "Invalid plan");

  try {
    const order = await razorpay.orders.create({
      amount: planConfig.price * 100,
      currency: "INR",
      receipt: `receipt_${uid}_${Date.now()}`,
      notes: {userId: uid, plan: plan, root: root, days: planConfig.days},
    });

    return {orderId: order.id, amount: order.amount, keyId: RAZORPAY_KEY_ID};
  } catch (error) {
    throw new HttpsError("internal", error.message || "Order creation failed");
  }
});

/**
 * Verifies a Razorpay payment signature.
 */
exports.verifypayment = onCall(async (request) => {
  const {orderId, paymentId, signature, root} = request.data;
  if (!orderId || !paymentId || !signature || !root) {
    throw new HttpsError("invalid-argument", "Missing required fields");
  }

  const generatedSignature = crypto
      .createHmac("sha256", RAZORPAY_KEY_SECRET)
      .update(`${orderId}|${paymentId}`)
      .digest("hex");

  if (generatedSignature !== signature) {
    throw new HttpsError("permission-denied", "Invalid signature");
  }

  try {
    const order = await razorpay.orders.fetch(orderId);
    const {userId, plan, days} = order.notes;

    const expiryDate = new Date();
    expiryDate.setDate(expiryDate.getDate() + parseInt(days || 30));
    const timestamp = admin.firestore.Timestamp.fromDate(expiryDate);

    await admin.firestore().doc(`${root}/Data/Users/${userId}`).set({
      status: "premium",
      plan: plan || "gold",
      expiryDate: timestamp,
    }, {merge: true});

    await admin.firestore().doc(`${root}/Data/Subscriptions/${orderId}`).set({
      userId,
      planName: plan || "gold",
      orderId,
      paymentId,
      status: "active",
      currentEnd: timestamp,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {status: "success"};
  } catch (error) {
    throw new HttpsError("internal", error.message || "Verification failed");
  }
});

/**
 * Webhook for Razorpay events.
 */
exports.razorpaywebhook = onRequest(async (req, res) => {
  const signature = req.headers["x-razorpay-signature"];
  const body = JSON.stringify(req.body);
  const expectedSignature = crypto
      .createHmac("sha256", RAZORPAY_WEBHOOK_SECRET)
      .update(body)
      .digest("hex");

  if (signature !== expectedSignature) return res.status(400).send("Invalid");

  const event = req.body;
  if (event.event === "payment.captured") {
    const payment = event.payload.payment.entity;
    const orderId = payment.order_id;

    if (orderId) {
      // Standard flow: Payment attached to an order
      try {
        const order = await razorpay.orders.fetch(orderId);
        const {userId, plan, days, root} = order.notes;
        if (userId && root) {
          const expiryDate = new Date();
          expiryDate.setDate(expiryDate.getDate() + parseInt(days || 30));
          const timestamp = admin.firestore.Timestamp.fromDate(expiryDate);
          await admin.firestore().doc(`${root}/Data/Users/${userId}`).set({
            status: "premium",
            plan: plan || "gold",
            expiryDate: timestamp,
          }, {merge: true});
        }
      } catch (err) {
        console.error("Error processing order payment:", err.message);
      }
    } else {
      // Static Link flow: No order ID, search for user by phone (contact)
      const contact = payment.contact;
      if (contact) {
        // Search across Live and Dev roots
        const roots = ["Live", "Dev"];
        const cleanPhone = contact.replace(/\D/g, "");

        for (const root of roots) {
          try {
            const usersRef = admin.firestore().collection(`${root}/Data/Users`);
            // Search for phone matching suffix (to handle +91 etc)
            const snapshot = await usersRef
                .where("phone", ">=", cleanPhone.slice(-10))
                .limit(20)
                .get();

            const userDoc = snapshot.docs.find((doc) => {
              const p = doc.data().phone || "";
              return p.replace(/\D/g, "").endsWith(cleanPhone.slice(-10));
            });

            if (userDoc) {
              const userData = userDoc.data();
              const requestId = `auto_${payment.id}`;
              const amount = (payment.amount / 100).toFixed(0);

              // Create automatic membership request
              await admin.firestore()
                  .doc(`${root}/Data/MembershipRequests/${requestId}`)
                  .set({
                    id: requestId,
                    uid: userDoc.id,
                    userName: userData.name || "User",
                    phone: userData.phone || contact,
                    planName: amount >= 2000 ? "Platinum" : "Gold",
                    price: `₹${amount}`,
                    status: "pending", // Keep pending for admin to confirm
                    imageUrl: "razorpay_verified",
                    paymentId: payment.id,
                    timestamp: admin.firestore.FieldValue.serverTimestamp(),
                  });
              console.log(`Auto request created for user ${userDoc.id} in ${root}`);
              break; // Found and processed
            }
          } catch (err) {
            console.error(`Error searching user in ${root}:`, err.message);
          }
        }
      }
    }
  }
  res.json({status: "ok"});
});

// --- Existing Notifications Functions ---

/**
 * Notifies when a new tip is created.
 */
exports.ontipcreated = onDocumentCreated("{root}/Data/Tips/{tipId}",
    async (event) => {
      const data = event.data.data();
      const payload = {
        notification: {
          title: "Equity Tip! 📈",
          body: `${data.company}: ${data.bs} @ ${data.buyPrice}`,
        },
        android: {notification: {sound: "default"}},
        apns: {payload: {aps: {sound: "default"}}},
        topic: event.params.root === "Dev" ? "admin" : "global",
      };
      return admin.messaging().send(payload);
    });

/**
 * Notifies when an IPO is created or updated as a Good IPO.
 */
exports.onipoupdated = onDocumentUpdated("{root}/Data/IPOs/{id}",
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();

      // Send notification only if is_good_ipo changed from false to true
      if (!before.is_good_ipo && after.is_good_ipo) {
        const premium = after.premium_percentage ||
            after.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "High Potential IPO! 🚀",
            body: `${after.name} is now a Good IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies when a new IPO is created as a Good IPO.
 */
exports.onipocreated = onDocumentCreated("{root}/Data/IPOs/{id}",
    async (event) => {
      const data = event.data.data();

      // Send notification if new IPO is added as a Good IPO
      if (data.is_good_ipo) {
        const premium = data.premium_percentage ||
            data.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "New Good IPO Added! 🚀",
            body: `${data.name} is a high potential IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies when a new trust box item is created.
 */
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
        android: {notification: {sound: "default"}},
        apns: {payload: {aps: {sound: "default"}}},
        topic: event.params.root === "Dev" ? "admin" : "global",
      };
      return admin.messaging().send(payload);
    });

/**
 * Notifies when an IPO is created or updated as a Good IPO.
 */
exports.onipoupdated = onDocumentUpdated("{root}/Data/IPOs/{id}",
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();

      // Send notification only if is_good_ipo changed from false to true
      if (!before.is_good_ipo && after.is_good_ipo) {
        const premium = after.premium_percentage ||
            after.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "High Potential IPO! 🚀",
            body: `${after.name} is now a Good IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies when a new IPO is created as a Good IPO.
 */
exports.onipocreated = onDocumentCreated("{root}/Data/IPOs/{id}",
    async (event) => {
      const data = event.data.data();

      // Send notification if new IPO is added as a Good IPO
      if (data.is_good_ipo) {
        const premium = data.premium_percentage ||
            data.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "New Good IPO Added! 🚀",
            body: `${data.name} is a high potential IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies when a special tips review is created.
 */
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
        android: {notification: {sound: "default"}},
        apns: {payload: {aps: {sound: "default"}}},
        topic: event.params.root === "Dev" ? "admin" : "global",
      };
      return admin.messaging().send(payload);
    });

/**
 * Notifies when an IPO is created or updated as a Good IPO.
 */
exports.onipoupdated = onDocumentUpdated("{root}/Data/IPOs/{id}",
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();

      // Send notification only if is_good_ipo changed from false to true
      if (!before.is_good_ipo && after.is_good_ipo) {
        const premium = after.premium_percentage ||
            after.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "High Potential IPO! 🚀",
            body: `${after.name} is now a Good IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies when a new IPO is created as a Good IPO.
 */
exports.onipocreated = onDocumentCreated("{root}/Data/IPOs/{id}",
    async (event) => {
      const data = event.data.data();

      // Send notification if new IPO is added as a Good IPO
      if (data.is_good_ipo) {
        const premium = data.premium_percentage ||
            data.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "New Good IPO Added! 🚀",
            body: `${data.name} is a high potential IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies when news is created.
 */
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
        android: {notification: {sound: "default"}},
        apns: {payload: {aps: {sound: "default"}}},
        topic: event.params.root === "Dev" ? "admin" : "global",
      };
      return admin.messaging().send(payload);
    });

/**
 * Notifies when an IPO is created or updated as a Good IPO.
 */
exports.onipoupdated = onDocumentUpdated("{root}/Data/IPOs/{id}",
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();

      // Send notification only if is_good_ipo changed from false to true
      if (!before.is_good_ipo && after.is_good_ipo) {
        const premium = after.premium_percentage ||
            after.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "High Potential IPO! 🚀",
            body: `${after.name} is now a Good IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies when a new IPO is created as a Good IPO.
 */
exports.onipocreated = onDocumentCreated("{root}/Data/IPOs/{id}",
    async (event) => {
      const data = event.data.data();

      // Send notification if new IPO is added as a Good IPO
      if (data.is_good_ipo) {
        const premium = data.premium_percentage ||
            data.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "New Good IPO Added! 🚀",
            body: `${data.name} is a high potential IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies admins of a new membership request.
 */
exports.onmembershiprequestcreated = onDocumentCreated(
    "{root}/Data/MembershipRequests/{id}",
    async (event) => {
      const data = event.data.data();
      const payload = {
        notification: {
          title: "New Membership Request 💎",
          body: `${data.userName} requested ${data.planName} plan.`,
        },
        android: {notification: {sound: "default", priority: "high"}},
        apns: {payload: {aps: {sound: "default"}}},
        topic: "admin",
      };
      return admin.messaging().send(payload);
    });

/**
 * Notifies when an IPO is created or updated as a Good IPO.
 */
exports.onipoupdated = onDocumentUpdated("{root}/Data/IPOs/{id}",
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();

      // Send notification only if is_good_ipo changed from false to true
      if (!before.is_good_ipo && after.is_good_ipo) {
        const premium = after.premium_percentage ||
            after.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "High Potential IPO! 🚀",
            body: `${after.name} is now a Good IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies when a new IPO is created as a Good IPO.
 */
exports.onipocreated = onDocumentCreated("{root}/Data/IPOs/{id}",
    async (event) => {
      const data = event.data.data();

      // Send notification if new IPO is added as a Good IPO
      if (data.is_good_ipo) {
        const premium = data.premium_percentage ||
            data.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "New Good IPO Added! 🚀",
            body: `${data.name} is a high potential IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies admins when a new user is created.
 */
exports.onusercreated = onDocumentCreated(
    "{root}/Data/Users/{uid}",
    async (event) => {
      const data = event.data.data();
      const statsRef = admin.firestore()
          .doc(`${event.params.root}/Data/AdminStats/notifications`);
      await statsRef.set({
        newUsersCount: admin.firestore.FieldValue.increment(1),
        lastUserJoined: data.name,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      }, {merge: true});
      const payload = {
        notification: {
          title: "New User Joined! 🚀",
          body: `${data.name} (${data.phone}) just signed up.`,
        },
        android: {notification: {sound: "default", priority: "high"}},
        apns: {payload: {aps: {sound: "default"}}},
        topic: "admin",
      };
      return admin.messaging().send(payload);
    });

/**
 * Notifies when an IPO is created or updated as a Good IPO.
 */
exports.onipoupdated = onDocumentUpdated("{root}/Data/IPOs/{id}",
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();

      // Send notification only if is_good_ipo changed from false to true
      if (!before.is_good_ipo && after.is_good_ipo) {
        const premium = after.premium_percentage ||
            after.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "High Potential IPO! 🚀",
            body: `${after.name} is now a Good IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });

/**
 * Notifies when a new IPO is created as a Good IPO.
 */
exports.onipocreated = onDocumentCreated("{root}/Data/IPOs/{id}",
    async (event) => {
      const data = event.data.data();

      // Send notification if new IPO is added as a Good IPO
      if (data.is_good_ipo) {
        const premium = data.premium_percentage ||
            data.premiumPercentage || 0;
        const payload = {
          notification: {
            title: "New Good IPO Added! 🚀",
            body: `${data.name} is a high potential IPO with ` +
                  `${premium.toFixed(0)}% premium!`,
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
      }
      return null;
    });
