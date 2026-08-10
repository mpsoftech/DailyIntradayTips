# Implementation Plan - ROI Logic Correction

The current ROI logic contains mathematical errors and inconsistencies between screens. This plan corrects the ROI formula and ensures it behaves correctly when a target is hit.

## Analysis of Current Logic
In `tips_screen.dart`:
```dart
if(tip.targetDone){
  roiValue = entry - targetPrice * 100;
}
```
**Issues:**
1. **Operator Precedence**: `entry - targetPrice * 100` calculates `entry - (targetPrice * 100)`.
2. **Incorrect Formula**: Standard ROI is `((Sell - Buy) / Buy) * 100`.
3. **Missing Division**: It doesn't divide by the entry price.

## Proposed Changes

### [MODIFY] [tips_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/tips/tips_screen.dart)
- Update ROI calculation to use the standard formula.
- Use `targetPrice` when `targetDone` is true, otherwise use `current`.
- Fix `tip.price.first` bug (since `price` is a `String`).

### [MODIFY] [home_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_screen.dart)
- Update ROI calculation to be consistent with `tips_screen.dart`, accounting for `targetDone` and `targetPrice`.

## Corrected Logic Snippet:
```dart
double roiValue = 0.0;
if (entry > 0) {
  // Use targetPrice if hit, otherwise use current market price
  final double sellPrice = (tip.targetDone && targetPrice > 0) ? targetPrice : current;

  if (sellPrice > 0) {
    roiValue = ((sellPrice - entry) / entry) * 100;

    // Maintain the -21.0 cap for current price fluctuations if not targetDone
    if (!tip.targetDone && roiValue < -21.0) {
      roiValue = -21.0;
    }
  }
}
```

## Verification Plan
1. **Manual Check**: Verify ROI on Home and Tips screens.
2. **Target Done Test**: Set a tip as `targetDone` in Firestore and verify the ROI reflects the target price correctly.
3. **Compilation Check**: Ensure `tip.price.first` error is resolved.
