# FRAMING

## The question

Using clean orders, with the period set by order_date, how much did the cancellation rate rise between Period 1 (1 Aug to 30 Sep 2026) and Period 2 (1 Oct to 30 Nov 2026), and which store, store type or sign-up channel carries the rise, measured in order counts, rate in points and order value lost, using only groups with at least 20 orders in the period?

## Five hypotheses

| ID | Hypothesis | Column(s) | Test | Testable? |
|----|------------|-----------|------|-----------|
| H1 | The rise sits in website sign-ups ordering at Dark Stores | store_type, sign_up_channel, status, order_date | Rate of dark-store website orders vs all other orders in each period (sql/04, sql/08, F27). If the other orders barely move, H1 holds | Yes |
| H2 | One store, Vijayawada Central, drives the rise | store_code, status, order_date | Store rate vs cluster rate in Period 2 (sql/02, sql/05), then Vijayawada Central website orders vs its other orders (sql/08). If its non-website orders look normal, the store is not the problem | Yes |
| H3 | App customers changed behaviour after the new offers | sign_up_channel, status, order_date | App rate in Period 1 vs Period 2 (sql/03). If the app rate is flat, H3 fails | Yes |
| H4 | Guntur Brodipet is the worst store in the cluster | store_code, date_opened, order count | Check its Period 2 order count against the 20-order line (sql/02, sql/08). Below the line means it cannot be ranked | Yes, and it fails the reliability rule |
| H5 | The Vijayawada Central manager lost control of dispatch | manager | No test. The data holds a manager name and nothing about dispatch, staffing, shifts, timestamps or cancel reasons | No |

## Why H5 cannot be tested

stores.manager is a name. Nothing in orders records who dispatched, when the order left the store, or why it was cancelled. A rate at a store says where cancellations happen, never who caused them. Naming a person from this extract would also be a wrong guess that blames the wrong person, which is the risk the brief warns about.

## What would count as evidence

A rise counts as "sitting" in a group only if the group is reliable (20 orders or more) and the rest of the cluster does not rise by a similar amount once the group is removed.

## What the facts say

| ID | Result |
|----|--------|
| H1 | Supported. Dark-store website orders went from 5.6% to 47.6%. All other Period 2 orders were 5.7% (F19 to F21) |
| H2 | Not supported as a store effect. Vijayawada Central's website orders cancelled 50.0% and its other orders 6.3%. Every dark store shows the same split (F18, F27) |
| H3 | Not supported. App sign-ups went from 6.6% to 6.2% (F09, F10) |
| H4 | Cannot be ranked. Guntur Brodipet has 6 orders in Period 2, below the 20-order line (F07) |
| H5 | Cannot be tested, for the reason above |
