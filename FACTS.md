# FACTS

Every number comes from the SQL in sql/ run on ops.db. Period 1 is 1 Aug to 30 Sep 2026 and Period 2 is 1 Oct to 30 Nov 2026, set by order_date. A reliable group has at least 20 orders in the period. Rates are percent to 1 decimal and averages to 2.

## Fact sheet

| ID | Statement | Scope | Source |
|----|-----------|-------|--------|
| F01 | Period 1 (1 Aug to 30 Sep 2026): 700 orders, 659 delivered, 41 cancelled, cancellation rate 5.9%, value lost INR 34,250, delivered revenue INR 571,318. | Cluster, Period 1 | sql/01 |
| F02 | Period 2 (1 Oct to 30 Nov 2026): 887 orders, 766 delivered, 121 cancelled, cancellation rate 13.6%, value lost INR 99,236, delivered revenue INR 678,491. The cluster rate for Period 2 is 13.6%. | Cluster, Period 2 | sql/01 |
| F03 | The cancellation rate rose by 7.7 percentage points from Period 1 to Period 2 (13.6 minus 5.9, the difference of the rounded rates). | Cluster | sql/08 |
| F04 | Across both periods together: 1,587 orders, 1,425 delivered, 162 cancelled, rate 10.2%, delivered revenue INR 1,249,809, value lost INR 133,486. This is Aug to Nov 2026 only, not a full year. | Cluster, 1 Aug to 30 Nov 2026 | sql/01 |
| F05 | Reliable stores in Period 1, highest rate first: Banjara Hills Hub 90 orders, 11 cancelled, 12.2%; Visakhapatnam Gajuwaka 146 orders, 13 cancelled, 8.9%; Gachibowli Hub 88 orders, 4 cancelled, 4.5%; Vijayawada Central 90 orders, 4 cancelled, 4.4%; Visakhapatnam MVP Colony 97 orders, 4 cancelled, 4.1%; Ameerpet Mart 104 orders, 4 cancelled, 3.8%; Vijayawada Bypass 85 orders, 1 cancelled, 1.2%. | Stores with 20 or more Period 1 orders | sql/02 |
| F06 | Reliable stores in Period 2, highest rate first: Vijayawada Central 125 orders, 35 cancelled, 28.0%; Visakhapatnam MVP Colony 115 orders, 22 cancelled, 19.1%; Gachibowli Hub 95 orders, 17 cancelled, 17.9%; Banjara Hills Hub 140 orders, 22 cancelled, 15.7%; Ameerpet Mart 126 orders, 10 cancelled, 7.9%; Visakhapatnam Gajuwaka 193 orders, 11 cancelled, 5.7%; Vijayawada Bypass 87 orders, 1 cancelled, 1.1%. | Stores with 20 or more Period 2 orders | sql/02 |
| F07 | Stores below the 20-order line: Guntur Brodipet had 0 orders in Period 1 and 6 orders in Period 2, of which 3 were cancelled. Warangal Hanamkonda had 0 orders in both periods. No rate is reported for either and neither is ranked. | Stores under 20 orders in the period | sql/02 |
| F08 | Opening dates of the stores below the line: Guntur Brodipet opened on 2026-10-26. Warangal Hanamkonda opened on 2026-11-20. | Stores below the line | sql/08 |
| F09 | Period 1 by sign-up channel: app 334 orders, 22 cancelled, 6.6%; referral 116 orders, 7 cancelled, 6.0%; website 228 orders, 9 cancelled, 3.9%. | Registered customers, Period 1 | sql/03 |
| F10 | Period 2 by sign-up channel: website 275 orders, 86 cancelled, 31.3%; app 452 orders, 28 cancelled, 6.2%; referral 128 orders, 7 cancelled, 5.5%. Website sign-ups have the highest rate of the three channels. | Registered customers, Period 2 | sql/03 |
| F11 | Unregistered orders (no customer on the order) are a non-channel row and are never ranked: Period 1 22 orders, 3 cancelled, 13.6%; Period 2 32 orders, 0 cancelled, 0.0%. They are included in the period totals. | Orders with no customer_id | sql/03 |
| F12 | Period 1 by store type and channel: Dark Store / app: 161 orders, 11 cancelled, 6.8%; Dark Store / referral: 51 orders, 2 cancelled, 3.9%; Dark Store / unregistered: 10 orders, 2 cancelled (under 20 orders, no rate shown); Dark Store / website: 143 orders, 8 cancelled, 5.6%; Retail Outlet / app: 173 orders, 11 cancelled, 6.4%; Retail Outlet / referral: 65 orders, 5 cancelled, 7.7%; Retail Outlet / unregistered: 12 orders, 1 cancelled (under 20 orders, no rate shown); Retail Outlet / website: 85 orders, 1 cancelled, 1.2%. | Store type x channel, Period 1 | sql/04 |
| F13 | Period 2 by store type and channel: Dark Store / app: 229 orders, 16 cancelled, 7.0%; Dark Store / referral: 66 orders, 3 cancelled, 4.5%; Dark Store / unregistered: 18 orders, 0 cancelled (under 20 orders, no rate shown); Dark Store / website: 168 orders, 80 cancelled, 47.6%; Retail Outlet / app: 223 orders, 12 cancelled, 5.4%; Retail Outlet / referral: 62 orders, 4 cancelled, 6.5%; Retail Outlet / unregistered: 14 orders, 0 cancelled (under 20 orders, no rate shown); Retail Outlet / website: 107 orders, 6 cancelled, 5.6%. | Store type x channel, Period 2 | sql/04 |
| F14 | Reliable Period 2 stores above the Period 2 cluster rate of 13.6%: Vijayawada Central 28.0%, Visakhapatnam MVP Colony 19.1%, Gachibowli Hub 17.9%, Banjara Hills Hub 15.7%. All four are Dark Stores. | Reliable Period 2 stores | sql/05 |
| F15 | Customers who never placed an order: 47 of 420. A NOT IN query returns 0 because unregistered orders carry a blank customer_id, so the correct count uses NOT EXISTS. | Customers table, all orders | sql/06 |
| F16 | Average delivered spend per registered customer is INR 3,149.15, taken over the 365 customers with at least one delivered order. 159 customers are above that average. | Registered customers with a delivered order | sql/07 |
| F17 | Website orders per dark store, the mean of the four reliable dark stores' own counts: 35.75 in Period 1 and 40.5 in Period 2. | Reliable dark stores | sql/08 |
| F18 | Vijayawada Central in Period 2: website sign-up orders were 62, of which 31 were cancelled (50.0%). Its other orders were 63, of which 4 were cancelled (6.3%). | Vijayawada Central, Period 2 | sql/08 |
| F19 | Dark-store website orders (an order at a Dark Store from a website sign-up) in Period 1: 143 orders, 8 cancelled, 5.6%. | Dark-store website orders, Period 1 | sql/08 |
| F20 | Dark-store website orders in Period 2: 168 orders, 80 cancelled, 47.6%. | Dark-store website orders, Period 2 | sql/08 |
| F21 | Period 2 orders outside dark-store website orders: 719 orders, 41 cancelled, 5.7%. | All Period 2 orders except dark-store website | sql/08 |
| F22 | Period 2 value lost in dark-store website orders: INR 67,504, out of INR 99,236 value lost in Period 2 overall. | Dark-store website orders, Period 2 | sql/08 |
| F23 | Mean rating over rated delivered orders: 3.72 in Period 1 (466 rated orders) and 3.77 in Period 2 (558 rated orders). | Rated delivered orders | sql/08 |
| F24 | Cancelled orders that carry a delivery date: 0. Delivery dates exist for delivered orders only, as a date with no time. | Cancelled orders | sql/08 |
| F25 | Scope: orders from 2026-08-01 to 2026-11-30, 1,587 clean orders, from 8 of the 9 stores (Warangal Hanamkonda has no orders). The data is synthetic and does not describe BigBasket's real customers or results. Channel means where a customer signed up, not how the order was placed. | Whole extract | sql/08 |
| F26 | Cleaning: 1,621 raw rows, 21 duplicate rows removed, 13 rows quarantined (5 negative, 2 above 100,000, 6 blank value), 1,587 clean orders. | Raw extract | CLEANING.md |
| F27 | Period 2 dark stores, website sign-up orders against other orders: Banjara Hills Hub website 39 orders, 18 cancelled, 46.2%, other 101 orders, 4 cancelled, 4.0%; Gachibowli Hub website 26 orders, 12 cancelled, 46.2%, other 69 orders, 5 cancelled, 7.2%; Vijayawada Central website 62 orders, 31 cancelled, 50.0%, other 63 orders, 4 cancelled, 6.3%; Visakhapatnam MVP Colony website 35 orders, 16 cancelled, 45.7%, other 80 orders, 6 cancelled, 7.5%. Guntur Brodipet (below the line) had 6 website orders, 3 cancelled, and no other orders, so no rate is shown. | Dark Stores, Period 2 | sql/08 |

## Reconciliation block

Every difference is 0.

| Check | Left | Right | Difference |
|-------|------|-------|------------|
| Period 1 orders + Period 2 orders = clean orders | 1,587 | 1,587 | 0 |
| Delivered + cancelled = clean orders | 1,587 | 1,587 | 0 |
| Cancelled P1 + P2 = control cancelled | 162 | 162 | 0 |
| Delivered revenue P1 + P2 = control delivered revenue | 1,249,809 | 1,249,809 | 0 |
| Value lost P1 + P2 = sum of cancelled order_value | 133,486 | 133,486 | 0 |
| Reliable stores' Period 1 orders = Period 1 orders (no store below the line has Period 1 orders) | 700 | 700 | 0 |
| Reliable stores' Period 2 orders + Guntur Brodipet 6 = Period 2 orders | 887 | 887 | 0 |
| Channels incl. unregistered, Period 1 orders | 700 | 700 | 0 |
| Channels incl. unregistered, Period 2 orders | 887 | 887 | 0 |
| Store type x channel, Period 1 orders | 700 | 700 | 0 |
| Store type x channel, Period 2 orders | 887 | 887 | 0 |
| Dark-store website P2 + all other P2 orders = P2 orders | 887 | 887 | 0 |
| Dark-store website P2 cancelled + other P2 cancelled = P2 cancelled | 121 | 121 | 0 |
| Vijayawada Central website + other P2 orders = its P2 orders | 125 | 125 | 0 |
| Dark-store website P2 orders by store (62+39+26+35+6) = F20 total | 168 | 168 | 0 |
| Raw rows - duplicates - quarantined = clean | 1,587 | 1,587 | 0 |
| Clean orders built from the raw file = rows in ops.db orders | 1,587 | 1,587 | 0 |
| Customers who ordered + never ordered = customers | 420 | 420 | 0 |

## Cannot answer

| Question type | Missing field |
|---------------|---------------|
| Why a customer cancelled | No cancellation reason field |
| Whether a manager or any person caused cancellations | No dispatch, staffing or shift data. The manager column is a name only |
| Delivery speed or delay for any order | Only a delivery date with no time, and cancelled orders have none |
| Whether the new offers changed behaviour | No offer, coupon or campaign field |
| Any forecast, including December or later | No data after 30 Nov 2026 |
| The whole of 2026 or any date before 1 Aug 2026 | No orders outside 1 Aug to 30 Nov 2026 |
| Another cluster, such as Bengaluru | Only the nine stores in this cluster |
| How an order was placed (app, website or other) | Only the customer's sign-up channel, no order-level channel |
| A rate for a store with no orders, such as Warangal Hanamkonda | No orders to divide |
| A rate or rank for any group under 20 orders in a period | Below the reliable line |
| Which customers cancel repeatedly, or why | No customer-level cancellation history in the fact sheet |
