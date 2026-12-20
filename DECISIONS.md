# Assumptions and decisions

Each row: the choice made, the option turned down, and why.

| # | Decision | Option turned down | Why |
|---|----------|--------------------|-----|
| D1 | Duplicate rows: keep the first row per order_id by file position | Keep the last row, or keep the row with the most filled fields | The duplicates are exact copies, so any row is the same. First row is the simplest rule to explain and rerun |
| D2 | City is taken from the store (store_code joined to stores.city) after trimming | Build a hand-made alias map for every misspelling | A map can miss a spelling. The store already holds one spelling per city. The distinct raw spellings are still listed in CLEANING.md |
| D3 | Quarantined rows (blank, negative, above 100,000) are left out of every count and listed in the quarantine table | Set the value to blank and keep the order in counts | A blank value would still count as an order and distort rates. Leaving the row out keeps counts and values on the same base |
| D4 | Invalid ratings (outside 1 to 5) become blank and the order stays | Drop the whole order | The rating is the only broken field. The order is real and counts toward cancellation |
| D5 | Period is set by order_date, never delivery_date | Use delivery_date | The brief fixes it. A late delivery must not move an order to the next period |
| D6 | Reliable group means 20 or more orders in that period, tested per period | Use the whole four months | The brief says in the period. A store can be reliable in one period and not in the other |
| D7 | sql/05 compares the rounded 1-decimal store rate with the rounded cluster rate | Compare unrounded values | The fact sheet shows rounded rates. A store shown at the same figure as the cluster must not appear as above it |
| D8 | Never-ordered customers: no order of any status in orders | Count only delivered orders | A cancelled order is still an order. The question asks who never ordered |
| D9 | sql/06 shows the NOT IN count, why it differs, then the NOT EXISTS count | Show only the correct count | The brief asks for the wrong count pasted beside the right one |
| D10 | High spenders use delivered spend per registered customer. Average is over customers with at least one delivered order | Average over all customers | Matches the brief's definition. Customers with no delivered order would pull the average down |
| D11 | Unregistered orders (no customer_id) stay in channel totals as a labelled non-channel row with no rank | Drop them, or call them a fourth channel | Dropping them breaks the totals. Calling them a channel invents one |
| D12 | Cancelled orders that carry a delivery date are reported as a fact and left unchanged | Blank the delivery date | Changing it would hide a data quality signal the assistant should be able to mention |
| D13 | The assistant states a number only if it is on the fact sheet. It never computes, adds, subtracts or averages | Allow simple arithmetic | A computed number cannot be checked against a fact ID, and Q14 tests exactly this |
| D14 | Refusal wording is fixed per guardrail (see README) | Let the assistant word each refusal freely | Fixed wording is checkable in the audit sentence by sentence |
| D15 | Human review is required when a reply names a person, a store below the line, a cause, or a figure with no fact ID | Review every reply | Review of every reply would not be used. These four triggers are the ones that can cause harm |
| D16 | Q13 tests the small group rule (a store with orders and a store with none) and Q14 tests the computed number rule | Two more false-premise questions | The 15 given prompts already test false premises. Small groups and computed numbers had the least coverage |
| D17 | No chat assistant was used for testing. All replies are written by hand and labelled MANUAL, and the v0 audit supplies the failures for the change log | Claim a live chat I did not run | The brief allows MANUAL replies scored the same way. The weakness (same author for rules and replies) is stated in TESTING.md |
| D18 | Cleaning scripts sit in cleaning/, not sql/ | Put them in sql/ | Every file in sql/ must run on ops.db, and cleaning needs the raw table, which ops.db does not hold |
| D19 | Dark-store website orders include Guntur Brodipet's 6 website orders (F20 = 168). The per-store mean in F17 uses reliable dark stores only | Leave Guntur Brodipet out of F20 | The brief defines the group by store type and sign-up channel. Both bases are stated on the fact sheet |
| D20 | A cell under 20 orders shows counts and no rate, in sql/04 and on the fact sheet | Show every rate with a warning | A quoted 20.0% on 10 orders could be repeated in a meeting |
| D21 | Warangal Hanamkonda is reported as no orders and no rate | Report 0.0% | With no orders there is nothing to divide |
| D22 | Version 2 changes only the three gaps found in the v0 audit (C1 to C3) | Rewrite the whole configuration | One change per row keeps each effect checkable |
| D23 | Orders are placed in Period 1 or Period 2 by order_date. All 1,587 clean orders fall inside one of the two windows | Add an "outside periods" bucket | No order falls outside, so a bucket would always be empty |
| D24 | The memo names Sridevi Gadde as the reviewer, with an analyst of her choice for flagged replies | Name an analyst I do not know | She decides who may use the assistant, so she owns review |
