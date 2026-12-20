# AI LOG

## Tools

- Claude (claude.ai chat): drafted the cleaning and SQL scripts, the fact sheet, the assistant instructions and guardrails, the framing, the memo and the audit tables. It also wrote the MANUAL test replies in assistant/transcripts_v1.md and transcripts_v2.md, because no separate chat assistant was used for testing.
- SQLite through Python (sqlite3): ran the scripts and queries on orders_raw.csv and ops.db.

## Chat logs

Fill this part yourself. At the end of each chat that shaped the work (up to 3), paste the AI log prompt, then paste the reply below and fill in the Stage line. Read it once and fix anything it got wrong.

Block 1

Tool:
Stage:
Used for:
My key prompts:
What you gave:
Corrections:

## One catch

Claude's first version of the sql/08 query for Period 2 orders outside dark-store website orders used NOT (store_type = 'Dark Store' AND channel = 'website'). That drops unregistered orders, because their channel is NULL.
I found it in the reconciliation: 168 plus 701 did not add up to 887, so 18 orders were missing.
I changed the test to use COALESCE on the channel. The count became 719 orders with 41 cancelled, 5.7%.
