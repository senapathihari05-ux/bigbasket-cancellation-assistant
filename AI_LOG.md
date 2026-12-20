# AI LOG

## Tools

- Claude (claude.ai chat): drafted the cleaning and SQL scripts, the fact sheet, the assistant instructions and guardrails, the framing, the memo and the audit tables. It also wrote the MANUAL test replies in assistant/transcripts_v1.md and transcripts_v2.md, because no separate chat assistant was used for testing.
- SQLite through Python (sqlite3): ran the scripts and queries on orders_raw.csv and ops.db.

## Chat logs

Tool: Claude (Claude Sonnet 5.5, claude.ai chat)
Stage: Stage 1 to Stage 3 (cleaning and framing, fact base and assistant, testing and memo)
Used for: Getting the BigBasket cancellation capstone built from the brief: cleaning, SQL, fact sheet, assistant instructions, testing and memo.
My key prompts:
You are a senior data analyst with 10+ years of experience in SQL and retail operations.
Task: complete the BigBasket cancellation capstone using the attached brief and data.
Constraints: use only the data provided; state every assumption; show each number with its source query; write in plain, human language with no em dashes.
Output: the repo files listed in the brief, with every figure reconciled to the clean order count.
If anything is missing or unclear, ask me before guessing.
What you gave:
1. Said the capstone could not be finished honestly because the script was cut off in the screenshots, asked for the full script, and gave an untested first draft of the SQL.
2. Built the cleaning scripts, SQL queries and the framing, assistant, testing and memo files, with the 17 test replies written by hand and labelled MANUAL.
3. Asked for the text of generate_data.py, then ran it and produced the full set of repo files with real numbers.
Corrections: None

## One catch

Claude's first version of the sql/08 query for Period 2 orders outside dark-store website orders used NOT (store_type = 'Dark Store' AND channel = 'website'). That drops unregistered orders, because their channel is NULL.
I found it in the reconciliation: 168 plus 701 did not add up to 887, so 18 orders were missing.
I changed the test to use COALESCE on the channel. The count became 719 orders with 41 cancelled, 5.7%.
