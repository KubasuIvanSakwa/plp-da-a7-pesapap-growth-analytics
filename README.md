# PLP Data Analysis Assignment 7: PesaPap Growth Analytics

## Project Summary
End-to-end growth analytics deliverable for **PesaPap**, a Kenyan digital-payments start-up. This repository audits raw platform logs, answers core business and cohort questions in SQL (`sql/queries.sql`), builds an executive KPI scorecard and RFM segmentation in Python (`pesapap_analysis.ipynb`), evaluates the onboarding A/B experiment, and delivers an executive rollout memo (`reports/growth_memo.md`).

## Database Schema & Keys
- **`users`** (`users.csv`) — **Primary Key:** `user_id`. Stores user registration metadata (`user_id`, `signup_date`, `county`, `acquisition_channel`).
- **`transactions`** / **`valid_transactions`** (`transactions.csv`) — **Primary Key:** `txn_id`; **Foreign Key:** `user_id` → `users(user_id)`. Records payment events (`txn_id`, `user_id`, `txn_date`, `product`, `amount`). `valid_transactions` filters out pre-signup anomalies where `txn_date < signup_date`.
- **`experiment`** (`experiment.csv`) — **Primary Key / Foreign Key:** `user_id` → `users(user_id)`. Records randomized onboarding test assignments (`group`: `A` control vs. `B` simplified screen) and binary `converted` outcomes.

## How to Run
1. Install dependencies:
   ```bash
   pip install -r requirements.txt
