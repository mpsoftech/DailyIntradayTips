# Task List - Automate Membership Requests

- [x] Implement Link Pre-fill logic
    - [x] Update `lib/features/membership/payment_dialog.dart` to append contact info to Razorpay links
- [x] Implement Backend Automation (Webhook)
    - [x] Update `functions/index.js` to handle payments from static links
    - [x] Add logic to find users by phone number
    - [x] Add logic to create `MembershipRequests` automatically from webhook
- [x] Update Admin UI for automation
    - [x] Handle `razorpay_verified` placeholder in `MembershipRequestsScreen`
- [ ] Verification
    - [ ] Verify link pre-fill in the app
    - [ ] (Self) Analyze backend changes for potential edge cases (e.g. phone number formatting)
