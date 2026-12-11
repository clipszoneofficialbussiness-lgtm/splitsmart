# Normalization up to 3NF

**1NF:** Each field contains one atomic value. Group memberships and expense participants are separate rows, not comma-separated lists.

**2NF:** Every non-key attribute depends on its complete candidate key. The junction tables enforce UNIQUE(group_id,user_id) and UNIQUE(expense_id,user_id), so membership and share facts are recorded once per pair.

**3NF:** Non-key attributes depend only on the key. Category names are held in Categories, user contact details in Users, and group creator references Users. Expenses and settlements store foreign keys rather than repeating descriptive user/category data. Reporting views join the normalized base tables without duplicating stored facts.

**Relationships:** Users–Groups is many-to-many through Group_Members; Expenses–Users is many-to-many through Expense_Splits; Groups have many Expenses and Settlements; Expenses have many Notes and Splits.
