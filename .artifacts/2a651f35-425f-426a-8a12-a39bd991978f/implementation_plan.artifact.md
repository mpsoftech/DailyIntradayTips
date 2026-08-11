# Global Top Gainers & Losers Logic

The user wants the "Top Gainers" and "Top Losers" screens to calculate rankings across all NSE companies defined in `nse_symbol.csv`, rather than relying on a hardcoded Nifty 50 list.

## User Review Required

> [!WARNING]
> Fetching live quotes for all ~6,000 NSE companies every minute may lead to significant performance issues on mobile devices and potential rate-limiting by the Yahoo Finance API.
> I recommend either:
> 1. Limiting the search to a broader but still curated list (e.g., Nifty 500).
> 2. Fetching in larger chunks and only periodically updating the full list.
>
> For now, I will implement a chunked fetching logic to attempt the full list as requested, but we should monitor performance.

## Proposed Changes

### [Market Data Service]

#### [MODIFY] [market_data_service.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/network/market_data_service.dart)

- Update `fetchQuotesBatch` to handle large lists of symbols by automatically chunking them into groups of 50 (the safe limit for Yahoo Finance batch requests).
- Add a method `getAllEquitySymbols()` that reads `nse_symbol.csv` and returns a list of symbols, excluding known indices (e.g., symbols starting with "NIFTY" or "INDIAVIX").

### [Market Movers Feature]

#### [MODIFY] [market_movers_provider.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/market_movers/market_movers_provider.dart)

- Remove the hardcoded `_nifty50` list.
- Update `fetchMovers` to:
    1. Load all symbols using `_service.getAllEquitySymbols()`.
    2. Fetch quotes for all these symbols in chunks.
    3. Calculate the percentage change using the logic provided: `((currentPrice - previousClose) / previousClose) * 100` (Note: Yahoo Finance already provides this as `percentChange`).
    4. Sort the entire list by `percentChange` descending for Gainers and ascending for Losers.
    5. Take the top 20 for each.

## Verification Plan

### Manual Verification
- Open the **Gainers** screen.
- Verify that stocks appearing are the actual top gainers in the NSE (e.g., small-cap stocks that might be gaining 10-20% which weren't in the Nifty 50).
- Monitor the loading time and ensure the app remains responsive during the fetch.
