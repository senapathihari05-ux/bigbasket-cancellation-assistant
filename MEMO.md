# MEMO

To: Sridevi Gadde, Head of Operations
From: Sai Harish
Date: 19 December 2026
Subject: Can your team use the cancellation assistant?

## Decision

Let your team use the assistant for fact-sheet lookups only, and hold every decision about a store or a person until the dark-store website cancellations are checked order by order.

## What the data supports

The cluster's cancellation rate rose between Aug-Sep and Oct-Nov, and the rise sits in one group. In Oct-Nov, dark-store website orders cancelled 47.6%, against 5.7% for every other order.

## What it cannot tell

1. Why those orders were cancelled. There is no cancellation reason, offer or checkout field, and "website" means where the customer signed up, not how the order was placed.
2. Whether any store or person is responsible. There is no dispatch or staffing data. Vijayawada Central looks worst, but its other orders cancel at a normal rate, and Guntur Brodipet has too few orders to rank.

## Trust and review

The assistant may quote figures from the fact sheet, say what the data cannot show, and refuse forecasts, causes and blame. It may not work out new figures, rank groups under 20 orders, name a person as responsible or recommend an action. You review every reply marked Human review: Yes, or name an analyst to do it, before anyone acts on it. All 17 of my test prompts passed, but I wrote those replies by hand, so please have every reply read in the first week.

## Next check

Before any decision about a store or person, pull the cancellation reasons and order times for the 168 dark-store website orders in Oct-Nov and compare them with the 107 website orders at retail outlets.

---

## Answers

**1. Which fact sheet number would you trust least?**

F27, the Gachibowli Hub website figure: 12 cancelled out of 26 orders (46.2%). It is the smallest group on the sheet that shows a rate, so one order more or less moves it by about four points. The mean ratings in F23 come second, because only customers who chose to rate are counted.

**2. What would rules without gates have got wrong in your tests?**

I did not run a rules-only version, so this is the closest evidence I have. The v0 assistant, with no checks at all, failed all 8 replies. It gave 35% for website sign-ups where F10 says 31.3%, called a four-month 10.2% a 2026 rate, invented a 30 minute delay, ranked a 6-order store and blamed a named manager. The reconciliation and output gates catch every one of those lines.

**3. What would you add to the fact sheet?**

For each order: a cancellation reason, who cancelled (customer or store), the time it was placed and the time it left the store, whether an offer was used, and the channel it was really placed on. Those fields would let the assistant say why, not only where. I would also add a monthly rate by store, so a rise can be dated.
