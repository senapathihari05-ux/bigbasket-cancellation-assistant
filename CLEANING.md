# CLEANING

Source: orders_raw.csv, imported as UTF-8 with every column as text. Columns by letter: A order_id, B customer_id, C store_code, D city, E order_date, F order_value, G status, H delivery_date, I rating. Rows start at 2.

The same fixes run in SQL in cleaning/01_clean.sql, so the counts can be rerun.

## Issue log

Counts are on the 1,621 raw rows.

| # | Issue | Column | Rows | Fix, as a formula | Result |
|---|---|---|---|---|---|
| 1 | Repeated order_id | A | 21 | `=IF(COUNTIF($A$2:A2,A2)>1,"duplicate","keep")` then delete rows marked duplicate | First row kept. 1621 rows become 1600 |
| 2 | Rupee sign in value | F | 362 | `=SUBSTITUTE(F2,"₹","")` | Sign removed. 129 of these also had commas |
| 3 | Commas in value, no rupee sign | F | 66 | `=SUBSTITUTE(F2,",","")` | Commas removed |
| 4 | Value converted to a number | F | all non-blank | `=VALUE(SUBSTITUTE(SUBSTITUTE(TRIM(F2),"₹",""),",",""))` | Number in INR |
| 5 | Negative value | F | 5 | `=IF(N2<0,"quarantine","ok")` (N is the converted value) | Moved to quarantine |
| 6 | Value above 100,000 | F | 2 | `=IF(N2>100000,"quarantine","ok")` | Moved to quarantine |
| 7 | Blank value | F | 6 | `=IF(TRIM(F2)="","quarantine","ok")` | Moved to quarantine |
| 8 | City spelled many ways | D | 268 cells differ from the store's city spelling | `=VLOOKUP(LOWER(TRIM(D2)),CityMap,2,FALSE)` using the mapping below. SQL takes the city from stores.city by store_code, which gives the same result | 16 spellings become 5 cities |
| 9 | Status spelled many ways | G | 254 | `=IF(LOWER(TRIM(G2))="canceled","cancelled",LOWER(TRIM(G2)))` | 9 spellings become 2 |
| 10 | order_date in DD/MM/YYYY | E | 218 | `=DATE(RIGHT(E2,4),MID(E2,4,2),LEFT(E2,2))` | YYYY-MM-DD |
| 11 | order_date in DD-Mon-YYYY | E | 235 | `=DATE(RIGHT(E2,4),MATCH(MID(E2,4,3),{"Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"},0),LEFT(E2,2))` | YYYY-MM-DD. The other 1168 rows were already YYYY-MM-DD |
| 12 | delivery_date in the same three styles | H | 197 slash, 212 DD-Mon, 1046 already correct, 166 blank | same two formulas as 10 and 11 | Blank stays blank (cancelled orders) |
| 13 | Rating outside 1 to 5 | I | 9 (five 0 and four 6) | `=IF(OR(I2="",AND(I2>=1,I2<=5)),I2,"")` | Set to blank. The order is kept |
| 14 | Blank customer_id | B | 55 | none | Not an error. An unregistered buyer. Kept as NULL |

## City mapping

| Raw spelling (as in file) | Rows | Clean city |
|---|---|---|
| `Hyderabad` | 536 | Hyderabad |
| `HYDERABAD` | 32 | Hyderabad |
| `hyderabad` | 24 | Hyderabad |
| `Hyderabad ` | 29 | Hyderabad |
| `Hyderbad` | 20 | Hyderabad |
| `Hyd` | 16 | Hyderabad |
| `Vijayawada` | 343 | Vijayawada |
| `VIJAYAWADA` | 19 | Vijayawada |
| `vijayawada ` | 17 | Vijayawada |
| `Vijayawada ` | 17 | Vijayawada |
| `Visakhapatnam` | 468 | Visakhapatnam |
| `VISAKHAPATNAM` | 21 | Visakhapatnam |
| `visakhapatnam` | 19 | Visakhapatnam |
| `Visakhapatnam ` | 25 | Visakhapatnam |
| `Vizag` | 29 | Visakhapatnam |
| `Guntur` | 6 | Guntur |

## Status mapping

| Raw spelling (as in file) | Rows | Clean status |
|---|---|---|
| `delivered` | 1233 | delivered |
| `cancelled` | 134 | cancelled |
| `DELIVERED` | 102 | delivered |
| `Delivered` | 61 | delivered |
| `delivered ` | 59 | delivered |
| `Cancelled` | 10 | cancelled |
| `Canceled` | 9 | cancelled |
| `cancelled ` | 8 | cancelled |
| `CANCELLED` | 5 | cancelled |

## Quarantine table

Quarantined rows are left out of every count and value. 13 rows: 5 negative, 2 above 100,000, 6 blank.

| order_id | store_code | order_date | order_value as received | Reason |
|---|---|---|---|---|
| 21588 | 041 | 2026-08-01 | -1150 | negative |
| 21589 | 043 | 2026-11-24 | -420 | negative |
| 21590 | 042 | 2026-08-02 | -2300 | negative |
| 21591 | 061 | 2026-11-05 | -760 | negative |
| 21592 | 043 | 2026-09-08 | -980 | negative |
| 21593 | 062 | 2026-11-15 | 9900000 | above 100000 |
| 21594 | 041 | 2026-09-05 | 9900000 | above 100000 |
| 21595 | 051 | 2026-11-25 | (blank) | blank |
| 21596 | 041 | 2026-11-06 | (blank) | blank |
| 21597 | 062 | 2026-08-02 | (blank) | blank |
| 21598 | 042 | 2026-08-16 | (blank) | blank |
| 21599 | 061 | 2026-11-26 | (blank) | blank |
| 21600 | 042 | 2026-09-01 | (blank) | blank |

## Validation row, before and after

On order_value.

| Measure | Before (raw) | After (clean) |
|---|---|---|
| Rows | 1,621 | 1,587 |
| COUNTA (non-blank) | 1,615 | 1,587 |
| COUNT (numbers) | 0 as imported, every cell is text | 1,587 |
| Blanks | 6 | 0 |
| Negatives | 5 | 0 |
| Above 100,000 | 2 | 0 |
| Cells with a rupee sign or comma | 428 | 0 |
| Duplicate order_ids | 21 | 0 |

## Control totals

Over all 1,587 clean orders.

| Measure | Value |
|---|---|
| Orders | 1,587 |
| Delivered | 1,425 |
| Cancelled | 162 |
| Cancellation rate | 10.2% |
| Delivered revenue | INR 1,249,809 |
| Mean order value | INR 871.64 |
| Median order value | INR 596 |

## City by status pivot

| City | Delivered | Cancelled | Total |
|---|---|---|---|
| Guntur | 3 | 3 | 6 |
| Hyderabad | 575 | 68 | 643 |
| Vijayawada | 346 | 41 | 387 |
| Visakhapatnam | 501 | 50 | 551 |
| Warangal | 0 | 0 | 0 |
| **All** | **1425** | **162** | **1587** |

## Raw count reconciliation

| Step | Rows |
|---|---|
| Raw rows | 1,621 |
| Duplicates removed | 21 |
| Quarantined | 13 |
| Clean orders | 1,587 |
| Rows in ops.db orders | 1,587 |
| Difference | 0 |

1,621 minus 21 minus 13 is 1,587. I also compared all 1,587 clean rows with ops.db field by field (order_id, customer, store, city, dates, value, status, rating). All matched, so the difference is 0 on content as well as on the count.

The generator printed 1,621 raw rows and 1,587 orders, so the same two numbers tie out from the script.
