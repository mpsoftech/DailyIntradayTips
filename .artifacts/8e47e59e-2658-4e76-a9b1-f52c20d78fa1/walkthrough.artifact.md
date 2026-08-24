# Walkthrough - Automated Membership Requests

I have automated the membership request process for payments made via the Razorpay Gold Plan link. Users no longer need to manually upload a screenshot if they pay using the link.

## New Automated Flow

### 1. Link Pre-filling ([PaymentDialog](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/membership/payment_dialog.dart))
When a user clicks "Pay via Razorpay Link", the app now automatically appends their phone number, name, and a generated email to the URL.
- This ensures that Razorpay captures the user's identifying info.
- Example link format: `https://rzp.io/rzp/9fXOcuNO?contact=9876543210&name=John&email=9876543210@dit.com`

### 2. Backend Webhook ([functions/index.js](file:///Users/mpcreative/development/DailyIntradayTips/functions/index.js))
The `razorpaywebhook` cloud function has been enhanced:
- **Phone Number Matching**: It now listens for payments that don't have an order ID (static links). It extracts the `contact` phone number and searches for a matching user in your Firestore database.
- **Automatic Request Creation**: If a match is found, it automatically creates a document in the `MembershipRequests` collection with:
    - `status: "pending"`
    - `imageUrl: "razorpay_verified"`
    - Payment details (Amount, Payment ID).

### 3. Admin Visibility ([MembershipRequestsScreen](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/admin/membership_requests_screen.dart))
In the Admin Panel, these automated requests will appear with a special **"Payment Verified by Razorpay"** badge and an icon, replacing the screenshot area. You can then approve them with a single click.

## Verification Instructions

> [!IMPORTANT]
> **Razorpay Configuration**: Ensure your Razorpay Webhook is set to point to your Firebase Function URL (ending in `/razorpaywebhook`) and that the `payment.captured` event is enabled.

1.  **Test the Link**: Open the app, go to Membership -> Gold, and tap the payment link. Verify that the Razorpay page shows your phone number pre-filled.
2.  **Verify Backend**: Complete a test payment (using Razorpay test mode if active).
3.  **Check Admin Panel**: Go to the Admin Panel -> Membership Requests. You should see a new entry with the blue "Verified by Razorpay" banner.
