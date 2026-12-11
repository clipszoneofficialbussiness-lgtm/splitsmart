# SplitSmart – Shared Expense & Debt Settlement Management System

Database-first mini-project using MySQL 8+, Python Flask, MySQL Connector/Python, HTML and CSS.

## Setup (Windows PowerShell)
```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```
Edit `.env` with your MySQL password, start MySQL Server, then run:
```bash
mysql -u root -p < database/schema.sql
mysql -u root -p < database/sample_data.sql
mysql -u root -p < database/sample_expenses.sql
python run.py
```
Open http://127.0.0.1:5000.

## API
- GET/POST `/api/users`
- GET/POST `/api/groups`
- GET `/api/groups/<group_id>/members`
- GET `/api/groups/<group_id>/balances`
- GET/POST `/api/expenses` (optional group_id query)
- GET/POST `/api/settlements`
- PATCH `/api/settlements/<settlement_id>/complete`
- GET `/api/reports/monthly`

## Database files
- `database/schema.sql`: 9 tables, constraints, indexes, 3 views, 3 triggers and 2 procedures.
- `database/sample_data.sql`: 16 users, 5 groups, memberships and 6 categories.
- `database/sample_expenses.sql`: sample expenses/splits and 10 settlement records.
- `database/queries.sql`: 35 SQL examples.
- `docs/ER_DIAGRAM.md`: Mermaid relationship diagram.
- `docs/NORMALIZATION.md`: 1NF, 2NF and 3NF explanation.
- `tests/test_plan.md`: manual database test checklist.

## Balance rule
Positive means a member should receive; negative means they owe. Correct signed formula:
`paid - expense shares + completed repayments sent - completed repayments received`.
This is the mathematically consistent direction: when a debtor sends money, their balance moves upward toward zero. Pending and cancelled settlements do not affect balances.

## Notes
Expense insertion uses `sp_add_expense` to validate split totals and group membership, then save the expense and split rows in one transaction. All SQL values in Flask routes use parameterized statements. The starter frontend is deliberately minimal; this first build establishes the database and core API. Add CRUD forms and full group-member administration in the next iteration. Do not expose this development app publicly without authentication, authorization and production configuration.
