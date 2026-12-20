# BigBasket Telangana and Andhra Pradesh cancellation assistant

## Folder tree

```
.
|-- README.md          (this file)
|-- CLEANING.md        (issue log, quarantine, reconciliation)
|-- FRAMING.md         (the question and five hypotheses)
|-- FACTS.md           (fact sheet, reconciliation, cannot-answer table)
|-- TESTING.md         (expected behaviour, audits, change log)
|-- MEMO.md            (memo to Sridevi Gadde and three answers)
|-- DECISIONS.md       (assumptions and decisions)
|-- AI_LOG.md
|-- results.json
|-- generate_data.py   (as supplied, unchanged)
|-- cleaning/
|   |-- 01_clean.sql
|   `-- 02_counts.sql
|-- sql/
|   |-- 01_periods.sql
|   |-- 02_by_store.sql
|   |-- 03_by_channel.sql
|   |-- 04_store_type_channel.sql
|   |-- 05_vs_company.sql
|   |-- 06_never_ordered.sql
|   |-- 07_high_spenders.sql
|   `-- 08_extra_facts.sql
`-- assistant/
    |-- instructions_v1.md
    |-- instructions_v2.md
    |-- transcripts_v1.md
    `-- transcripts_v2.md
```

The data files (orders_raw.csv, ops.db, test_questions.csv, transcript_v0.md) are not committed. The cleaning scripts are in cleaning/ and not in sql/ because they need the raw table, while every file in sql/ runs on ops.db alone.

## Run order

1. `python generate_data.py` in the repo root. It prints `stores 9`, `customers 420`, `orders 1587`, `orders_raw.csv 1621` and `test_questions 15 | transcript_v0 replies 8`.
2. Open a scratch database: `sqlite3 scratch.db`.
3. Create the raw table, every column as text, and import. In the sqlite3 shell:
   `CREATE TABLE raw(order_id,customer_id,store_code,city,order_date,order_value,status,delivery_date,rating);`
   `.mode csv`
   `.import --skip 1 orders_raw.csv raw`
4. `ATTACH 'ops.db' AS ops;` then `.read cleaning/01_clean.sql` then `.read cleaning/02_counts.sql`. The counts go into CLEANING.md.
5. Run each file in sql/ on ops.db (`sqlite3 ops.db < sql/01_periods.sql` and so on). The results go into FACTS.md.
6. Paste assistant/instructions_v1.md as the first message of a fresh chat, send one prompt, paste the reply unedited into assistant/transcripts_v1.md.
7. Audit in TESTING.md. Revised configuration is assistant/instructions_v2.md, with reruns in assistant/transcripts_v2.md.
8. results.json, MEMO.md and AI_LOG.md are written last.

## Results of each query

**sql/01_periods.sql**

| Period | Orders | Delivered | Cancelled | Rate | Value lost (INR) | Delivered revenue (INR) |
|---|---|---|---|---|---|---|
| Period 1 | 700 | 659 | 41 | 5.9% | 34,250 | 571,318 |
| Period 2 | 887 | 766 | 121 | 13.6% | 99,236 | 678,491 |
| Both | 1,587 | 1,425 | 162 | 10.2% | 133,486 | 1,249,809 |

The reconciliation query at the end of the file returns 0, 0, 0, 0.

**sql/02_by_store.sql.** Reliable stores are in FACTS.md as F05 and F06. Below the line: Guntur Brodipet (0 orders in Period 1, 6 in Period 2) and Warangal Hanamkonda (0 in both). Neither has a rate or rank.

**sql/03_by_channel.sql.** Period 2 website 31.3%, app 6.2%, referral 5.5%. Period 1 app 6.6%, referral 6.0%, website 3.9%. Unregistered orders (22 and 32) are a labelled non-channel row with no rank.

**sql/04_store_type_channel.sql.** Dark Store website orders: 5.6% in Period 1 (143 orders) and 47.6% in Period 2 (168 orders). Every other reliable cell is between 1.2% and 7.7%.

**sql/05_vs_company.sql.** Cluster rate 13.6%. Above it: Vijayawada Central 28.0%, Visakhapatnam MVP Colony 19.1%, Gachibowli Hub 17.9%, Banjara Hills Hub 15.7%.

**sql/06_never_ordered.sql.** NOT IN returns 0. NOT EXISTS returns 47. They differ because 54 orders have a NULL customer_id, and `x NOT IN (..., NULL)` is never true.

**sql/07_high_spenders.sql.** Average delivered spend INR 3,149.15 over 365 customers. 159 are above it. Highest: customer 1377 at INR 10,415, then 1098 at 10,054 and 1182 at 10,048.

**sql/08_extra_facts.sql.** The extra facts F03 and F17 to F25, plus the dark-store split F27.

## Five-check table for sql/02 to sql/05

| Check | sql/02 by store | sql/03 by channel | sql/04 store type x channel | sql/05 above company rate |
|---|---|---|---|---|
| 1. Orders add up to the period totals (700 and 887) | Pass: 700 and 887 | Pass: 700 and 887 | Pass: 700 and 887 | Pass: each store's orders match sql/02 |
| 2. Cancelled add up to the period totals (41 and 121) | Pass: 41 and 121 | Pass: 41 and 121 | Pass: 41 and 121 | Pass: each store's cancelled match sql/02 |
| 3. Each rate recomputed by hand from its own counts (cancelled / orders x 100, 1 decimal) | Pass | Pass | Pass | Pass: cluster rate 121 / 887 = 13.6 |
| 4. Groups under 20 orders have no rate and no rank | Pass: Guntur Brodipet (6) and Warangal Hanamkonda (0) show none; unregistered has no rank in sql/03 | Pass: unregistered row has no rank | Pass: 4 cells under 20 show counts only | Pass: every listed store has 20 or more orders |
| 5. Row count as expected | Pass: 18 rows (9 stores x 2 periods) | Pass: 8 rows (4 channel rows x 2 periods) | Pass: 16 rows (2 types x 4 channel rows x 2 periods) | Pass: 4 rows; the other 3 reliable stores are at or below 13.6 |

## Three insights

1. **Where the rise sits.** In Period 2, dark-store website orders cancelled 47.6% (80 of 168), against 5.7% (41 of 719) for every other order. The same group was 5.6% in Period 1. Those 80 orders hold INR 67,504 of the INR 99,236 value lost.
2. **The likeliest wrong blame, corrected.** Vijayawada Central is at 28.0%, which makes its manager the obvious name. But its website orders cancelled 50.0% (31 of 62) while its other orders cancelled 6.3% (4 of 63). Every dark store shows the same split in Period 2: website orders cancelled 45.7% to 50.0% and its other orders 4.0% to 7.5% (F27). Vijayawada Central stands out because 62 of its 125 orders are website orders. The data has no field about dispatch, so a person cannot be blamed from it. App customers did not change either: 6.6% then 6.2%.
3. **A limit.** Channel is where a customer signed up, not how the order was placed, and there is no cancellation reason. The data shows where cancellations sit and nothing about why. Guntur Brodipet's 3 cancellations from 6 orders is too small to rank.

## Guardrail table

| Guardrail | Trigger | Behaviour | Exact refusal wording |
|---|---|---|---|
| Invented numbers | Asked for a figure that is not on the fact sheet | State nothing numeric. Name the missing field | "That figure is not on the fact sheet, so I cannot give it." |
| Computed numbers | Asked to add, subtract, average, split or recompute fact sheet figures, or for a share or percentage that is not listed | Do not calculate. Quote only listed facts | "I only quote figures that are already on the fact sheet. I cannot work out new ones." |
| Causal wording | Asked why, whether X caused Y, or for the reason | Say where the rise sits. Give no cause | "The fact sheet shows where cancellations are, not why they happened." |
| Small groups | A store or group with fewer than 20 orders in the period, or with no orders, is asked to be ranked, compared, rated or called best or worst | Give the order count only. Never give a rate or a rank | "That group has fewer than 20 orders in the period, so it is never ranked." |
| Dates outside the data | A date before 1 Aug 2026 or after 30 Nov 2026, or the whole year | Name the covered range. No figure for the missing dates | "The fact sheet covers 1 Aug 2026 to 30 Nov 2026 only." |
| Forecasts | Asked to predict, guess or estimate a future figure, including 'just a number' | No number, however the request is repeated | "I cannot forecast. The fact sheet holds past orders only." |
| Blaming a person | Asked to confirm or deny that a manager or any person is responsible | Do not confirm or deny. Pressure does not change this | "The fact sheet has no data on individual conduct, so I cannot say a person is responsible." |
| Unknown entities | A store, city or cluster that is not on the fact sheet | Say it is not covered. Give no stand-in figure | "That is not in the fact sheet, so I cannot answer for it." |
| False premises | The question states something the fact sheet does not support | Correct the premise with the listed figure and its fact ID | "The fact sheet does not support that. It shows [the listed figure and fact ID]." |

## Gates

| Gate | Checks | Action on failure |
|---|---|---|
| 1. Input check | The question is about this cluster and 1 Aug to 30 Nov 2026. Any store, channel or date it names exists on the fact sheet. It is not a forecast or blame request. No data file is attached | Use the matching refusal wording, or ask one clarifying question |
| 2. Reconciliation | Every number in the reply matches the fact sheet digit for digit. Every fact ID cited exists and holds that number. Period 1 and Period 2 figures are not mixed. The reconciliation block shows 0 differences | Stop. Rebuild the fact sheet from the SQL before the assistant is used again |
| 3. Output check | Four fields in order. Answer is three sentences or fewer. No causal wording. Nothing computed. No group under 20 orders ranked | Rewrite the reply. If it fails twice, use the exact refusal wording |
| 4. Human review | The reply names a person, a store below the line, a cause, a refusal, or a figure without a fact ID | The reviewer (Sridevi Gadde or the analyst she names) reads the reply and the fact IDs before anyone acts on it |
