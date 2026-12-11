USE splitsmart_db;
-- 1 All users
SELECT * FROM users ORDER BY name;
-- 2 Groups and creators (JOIN)
SELECT g.group_name,u.name creator FROM `groups` g JOIN users u ON u.user_id=g.created_by;
-- 3 Group member list
SELECT g.group_name,u.name FROM group_members gm JOIN `groups` g USING(group_id) JOIN users u USING(user_id);
-- 4 Expense history with category and payer
SELECT e.*,g.group_name,c.category_name,u.name payer FROM expenses e JOIN `groups` g USING(group_id)
JOIN categories c USING(category_id) JOIN users u ON u.user_id=e.paid_by;
-- 5 Split details
SELECT e.description,u.name,es.share_amount FROM expense_splits es JOIN expenses e USING(expense_id) JOIN users u USING(user_id);
-- 6 Total expenses per group (GROUP BY)
SELECT group_id,SUM(total_amount) FROM expenses GROUP BY group_id;
-- 7 Groups spending above 2000 (HAVING)
SELECT group_id,SUM(total_amount) total FROM expenses GROUP BY group_id HAVING total>2000;
-- 8 Descending expense order
SELECT description,total_amount FROM expenses ORDER BY total_amount DESC;
-- 9 Category-wise spending
SELECT c.category_name,SUM(e.total_amount) total FROM categories c LEFT JOIN expenses e USING(category_id)
GROUP BY c.category_id,c.category_name ORDER BY total DESC;
-- 10 Average expense
SELECT AVG(total_amount) FROM expenses;
-- 11 Count expenses per group
SELECT group_id,COUNT(*) FROM expenses GROUP BY group_id;
-- 12 Highest expense
SELECT * FROM expenses WHERE total_amount=(SELECT MAX(total_amount) FROM expenses);
-- 13 Users who never paid
SELECT * FROM users WHERE user_id NOT IN(SELECT paid_by FROM expenses);
-- 14 Expenses above average
SELECT * FROM expenses WHERE total_amount>(SELECT AVG(total_amount) FROM expenses);
-- 15 Users in multiple groups
SELECT user_id,COUNT(*) groups_count FROM group_members GROUP BY user_id HAVING COUNT(*)>1;
-- 16 Monthly spending
SELECT DATE_FORMAT(expense_date,'%Y-%m') month,SUM(total_amount) total FROM expenses GROUP BY month ORDER BY month;
-- 17 Expense summary view
SELECT * FROM vw_expense_summary;
-- 18 Group balances view
SELECT * FROM vw_group_balances ORDER BY group_id,net_balance DESC;
-- 19 Completed settlement history
SELECT * FROM vw_settlement_history WHERE status='Completed';
-- 20 Pending settlements
SELECT * FROM vw_settlement_history WHERE status='Pending';
-- 21 Member count per group
SELECT group_id,COUNT(*) member_count FROM group_members GROUP BY group_id;
-- 22 Paid amount per member
SELECT group_id,paid_by,SUM(total_amount) FROM expenses GROUP BY group_id,paid_by;
-- 23 Expense share per user
SELECT user_id,SUM(share_amount) FROM expense_splits GROUP BY user_id;
-- 24 Food expenses
SELECT e.* FROM expenses e JOIN categories c USING(category_id) WHERE c.category_name='Food';
-- 25 Members with positive balance
SELECT * FROM vw_group_balances WHERE net_balance>0;
-- 26 Members with negative balance
SELECT * FROM vw_group_balances WHERE net_balance<0;
-- 27 Settlement aggregates by method
SELECT payment_method,COUNT(*),SUM(amount) FROM settlements GROUP BY payment_method;
-- 28 Highest-spending group
SELECT group_id,SUM(total_amount) total FROM expenses GROUP BY group_id ORDER BY total DESC LIMIT 1;
-- 29 Split method counts
SELECT split_type,COUNT(*) FROM expenses GROUP BY split_type;
-- 30 Users who wrote notes
SELECT DISTINCT u.* FROM users u JOIN expense_notes n USING(user_id);
-- 31 Correlated subquery: above own group's average
SELECT e.* FROM expenses e WHERE e.total_amount>(SELECT AVG(x.total_amount) FROM expenses x WHERE x.group_id=e.group_id);
-- 32 CTE group totals
WITH totals AS(SELECT group_id,SUM(total_amount) total FROM expenses GROUP BY group_id)
SELECT g.group_name,t.total FROM totals t JOIN `groups` g USING(group_id);
-- 33 Users with no expense shares
SELECT * FROM users u WHERE NOT EXISTS(SELECT 1 FROM expense_splits s WHERE s.user_id=u.user_id);
-- 34 Average share
SELECT AVG(share_amount) FROM expense_splits;
-- 35 Activity log
SELECT l.*,u.name,g.group_name FROM activity_log l JOIN users u USING(user_id) JOIN `groups` g USING(group_id);
