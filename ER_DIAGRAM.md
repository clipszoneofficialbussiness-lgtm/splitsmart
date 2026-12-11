# SplitSmart ER Diagram

```mermaid
erDiagram
 USERS ||--o{ GROUPS : creates
 USERS ||--o{ GROUP_MEMBERS : joins
 GROUPS ||--o{ GROUP_MEMBERS : contains
 GROUPS ||--o{ EXPENSES : records
 USERS ||--o{ EXPENSES : pays
 CATEGORIES ||--o{ EXPENSES : classifies
 EXPENSES ||--o{ EXPENSE_SPLITS : has
 USERS ||--o{ EXPENSE_SPLITS : participates
 GROUPS ||--o{ SETTLEMENTS : contains
 USERS ||--o{ SETTLEMENTS : sends
 USERS ||--o{ SETTLEMENTS : receives
 EXPENSES ||--o{ EXPENSE_NOTES : has
 USERS ||--o{ EXPENSE_NOTES : writes
 GROUPS ||--o{ ACTIVITY_LOG : logs
 USERS ||--o{ ACTIVITY_LOG : performs
```
