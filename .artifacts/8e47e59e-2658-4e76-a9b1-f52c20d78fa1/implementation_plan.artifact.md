# Implementation Plan - Automate Membership Requests via Razorpay Link

The goal is to automatically notify the admin and create a membership request whenever a payment is completed via the Razorpay payment link. This removes the need for users to manually upload a screenshot if they pay using the provided link.

## User Review Required

> [!IMPORTANT]
> To match payments to users automatically, we will pre-fill the user's phone number on the Razorpay payment page. The system will then search for a matching user in Firestore when the payment is captured.
>
> **Action Required**: Please ensure your Razorpay Webhook is pointed to your Firebase Function URL and is listening for the `payment.captured` event.

## Proposed Changes

### [Membership Feature]

#### [MODIFY] [payment_dialog.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/membership/payment_dialog.dart)
- Update `_launchPaymentLink` to append user details as query parameters:
    - `contact`: User's phone number (cleaned of non-numeric characters).
    - `email`: User's email (or a placeholder if empty).
- This ensures the payment record in Razorpay contains the identifying information needed for automation.

---

### [Backend / Firebase Functions]

#### [MODIFY] [index.js](file:///Users/mpcreative/development/DailyIntradayTips/functions/index.js)
- Enhance the `razorpaywebhook` function:
    - Handle `payment.captured` events even when no `order_id` is present (static links).
    - Extract the `contact` (phone) from the payment payload.
    - Query the Firestore `Users` collection (across both `Dev` and `Live` roots if necessary, or based on a URL parameter) for a matching phone number.
    - If a matching user is found:
        1. Create a new document in the `MembershipRequests` collection.
        2. Set `status: 'paid'` and `imageUrl: 'razorpay_verified'`.
        3. Include payment details (Amount, Payment ID).
    - This will automatically trigger the existing admin notification for new requests.

## Verification Plan

### Automated/Manual Testing
1. **Link Pre-fill**: Open the Gold Plan dialog in the app, click "Pay via Razorpay Link", and verify the phone number is pre-filled on the Razorpay page.
2. **Webhook Simulation**: Use the Firebase Emulator or a manual Firestore trigger to simulate a successful payment webhook and verify the `MembershipRequest` is created.
