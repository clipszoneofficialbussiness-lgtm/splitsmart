# Database test plan
1. Insert a user; confirm unique email.
2. Attempt duplicate email; expect rejection.
3. Create group and verify creator foreign key.
4. Add duplicate group member; expect unique constraint rejection.
5. Add equal, exact and percentage-derived split records through sp_add_expense.
6. Submit shares not equal to total; expect SIGNAL and no expense row.
7. Submit non-member participant; expect rejection.
8. Verify vw_group_balances paid/share totals.
9. Add Pending settlement; verify balances unchanged.
10. Mark settlement Completed; verify sender balance increases and receiver balance decreases.
11. Test group, category and monthly reports.
12. Delete referenced user; expect RESTRICT.
13. Force a split insert failure; verify procedure rollback leaves no partial expense.
