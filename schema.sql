CREATE DATABASE IF NOT EXISTS splitsmart_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE splitsmart_db;

CREATE TABLE users (
 user_id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL,
 email VARCHAR(150) NOT NULL UNIQUE, phone VARCHAR(20),
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE `groups` (
 group_id INT AUTO_INCREMENT PRIMARY KEY, group_name VARCHAR(120) NOT NULL,
 description VARCHAR(500), created_by INT NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(created_by) REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE group_members (
 group_member_id INT AUTO_INCREMENT PRIMARY KEY, group_id INT NOT NULL,
 user_id INT NOT NULL, joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 UNIQUE(group_id,user_id),
 FOREIGN KEY(group_id) REFERENCES `groups`(group_id) ON DELETE CASCADE,
 FOREIGN KEY(user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
 INDEX idx_gm_user(user_id)
) ENGINE=InnoDB;

CREATE TABLE categories (
 category_id INT AUTO_INCREMENT PRIMARY KEY,
 category_name VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE expenses (
 expense_id INT AUTO_INCREMENT PRIMARY KEY, group_id INT NOT NULL,
 paid_by INT NOT NULL, category_id INT NOT NULL, description VARCHAR(255) NOT NULL,
 total_amount DECIMAL(12,2) NOT NULL CHECK(total_amount>0),
 split_type ENUM('Equal','Exact','Percentage') NOT NULL, expense_date DATE NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(group_id) REFERENCES `groups`(group_id) ON DELETE RESTRICT,
 FOREIGN KEY(paid_by) REFERENCES users(user_id) ON DELETE RESTRICT,
 FOREIGN KEY(category_id) REFERENCES categories(category_id) ON DELETE RESTRICT,
 INDEX idx_exp_group_date(group_id,expense_date), INDEX idx_exp_payer(paid_by)
) ENGINE=InnoDB;

CREATE TABLE expense_splits (
 split_id INT AUTO_INCREMENT PRIMARY KEY, expense_id INT NOT NULL,
 user_id INT NOT NULL, share_amount DECIMAL(12,2) NOT NULL CHECK(share_amount>=0),
 UNIQUE(expense_id,user_id),
 FOREIGN KEY(expense_id) REFERENCES expenses(expense_id) ON DELETE CASCADE,
 FOREIGN KEY(user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
 INDEX idx_split_user(user_id)
) ENGINE=InnoDB;

CREATE TABLE settlements (
 settlement_id INT AUTO_INCREMENT PRIMARY KEY, group_id INT NOT NULL,
 paid_by_user INT NOT NULL, received_by_user INT NOT NULL,
 amount DECIMAL(12,2) NOT NULL CHECK(amount>0),
 payment_method VARCHAR(40) NOT NULL DEFAULT 'Cash',
 settlement_date DATETIME DEFAULT CURRENT_TIMESTAMP,
 status ENUM('Pending','Completed','Cancelled') NOT NULL DEFAULT 'Pending',
 CHECK(paid_by_user<>received_by_user),
 FOREIGN KEY(group_id) REFERENCES `groups`(group_id) ON DELETE RESTRICT,
 FOREIGN KEY(paid_by_user) REFERENCES users(user_id) ON DELETE RESTRICT,
 FOREIGN KEY(received_by_user) REFERENCES users(user_id) ON DELETE RESTRICT,
 INDEX idx_set_group_status(group_id,status)
) ENGINE=InnoDB;

CREATE TABLE expense_notes (
 note_id INT AUTO_INCREMENT PRIMARY KEY, expense_id INT NOT NULL,
 user_id INT NOT NULL, note TEXT NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(expense_id) REFERENCES expenses(expense_id) ON DELETE CASCADE,
 FOREIGN KEY(user_id) REFERENCES users(user_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE activity_log (
 log_id BIGINT AUTO_INCREMENT PRIMARY KEY, group_id INT NOT NULL,
 user_id INT NOT NULL, action VARCHAR(255) NOT NULL,
 action_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(group_id) REFERENCES `groups`(group_id) ON DELETE CASCADE,
 FOREIGN KEY(user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
 INDEX idx_log_group_date(group_id,action_date)
) ENGINE=InnoDB;

INSERT IGNORE INTO categories(category_name) VALUES
('Food'),('Travel'),('Rent'),('Shopping'),('Electricity'),('Entertainment');

CREATE OR REPLACE VIEW vw_expense_summary AS
SELECT e.expense_id,e.group_id,g.group_name,e.description,c.category_name,
 u.name AS paid_by_name,e.total_amount,e.split_type,e.expense_date,
 COUNT(es.split_id) participant_count,COALESCE(SUM(es.share_amount),0) allocated_amount
FROM expenses e JOIN `groups` g USING(group_id)
JOIN users u ON u.user_id=e.paid_by JOIN categories c USING(category_id)
LEFT JOIN expense_splits es USING(expense_id)
GROUP BY e.expense_id,e.group_id,g.group_name,e.description,c.category_name,
 u.name,e.total_amount,e.split_type,e.expense_date;

-- Positive balance = should receive; negative balance = owes.
-- Completed payment sent increases sender balance; received decreases receiver balance.
CREATE OR REPLACE VIEW vw_group_balances AS
SELECT gm.group_id,gm.user_id,u.name,u.email,
 COALESCE(p.paid,0) total_paid,COALESCE(s.share,0) total_share,
 COALESCE(x.sent,0) repayments_sent,COALESCE(y.received,0) repayments_received,
 COALESCE(p.paid,0)-COALESCE(s.share,0)+COALESCE(x.sent,0)-COALESCE(y.received,0) net_balance
FROM group_members gm JOIN users u USING(user_id)
LEFT JOIN (SELECT group_id,paid_by,SUM(total_amount) paid FROM expenses GROUP BY group_id,paid_by) p
 ON p.group_id=gm.group_id AND p.paid_by=gm.user_id
LEFT JOIN (SELECT e.group_id,es.user_id,SUM(es.share_amount) share
 FROM expenses e JOIN expense_splits es USING(expense_id) GROUP BY e.group_id,es.user_id) s
 ON s.group_id=gm.group_id AND s.user_id=gm.user_id
LEFT JOIN (SELECT group_id,paid_by_user,SUM(amount) sent FROM settlements
 WHERE status='Completed' GROUP BY group_id,paid_by_user) x
 ON x.group_id=gm.group_id AND x.paid_by_user=gm.user_id
LEFT JOIN (SELECT group_id,received_by_user,SUM(amount) received FROM settlements
 WHERE status='Completed' GROUP BY group_id,received_by_user) y
 ON y.group_id=gm.group_id AND y.received_by_user=gm.user_id;

CREATE OR REPLACE VIEW vw_settlement_history AS
SELECT s.settlement_id,s.group_id,g.group_name,a.name paid_by,b.name received_by,
 s.amount,s.payment_method,s.settlement_date,s.status
FROM settlements s JOIN `groups` g USING(group_id)
JOIN users a ON a.user_id=s.paid_by_user
JOIN users b ON b.user_id=s.received_by_user;

DELIMITER $$
CREATE TRIGGER trg_expense_activity AFTER INSERT ON expenses FOR EACH ROW
BEGIN
 INSERT INTO activity_log(group_id,user_id,action)
 VALUES(NEW.group_id,NEW.paid_by,CONCAT('Created expense #',NEW.expense_id,': ',NEW.description));
END$$

CREATE TRIGGER trg_settlement_activity AFTER INSERT ON settlements FOR EACH ROW
BEGIN
 INSERT INTO activity_log(group_id,user_id,action)
 VALUES(NEW.group_id,NEW.paid_by_user,CONCAT('Recorded settlement #',NEW.settlement_id));
END$$

CREATE TRIGGER trg_expense_payer_member BEFORE INSERT ON expenses FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM group_members
               WHERE group_id=NEW.group_id AND user_id=NEW.paid_by) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payer must be a member of this group';
 END IF;
END$$

CREATE PROCEDURE sp_add_expense(
 IN p_group INT, IN p_payer INT, IN p_category INT, IN p_description VARCHAR(255),
 IN p_total DECIMAL(12,2), IN p_type VARCHAR(20), IN p_date DATE, IN p_splits JSON
)
BEGIN
 DECLARE v_id INT;
 DECLARE v_sum DECIMAL(14,2);
 DECLARE v_count INT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 IF p_total<=0 OR p_type NOT IN('Equal','Exact','Percentage') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid amount or split type';
 END IF;
 IF p_splits IS NULL OR JSON_TYPE(p_splits)<>'ARRAY' OR JSON_LENGTH(p_splits)=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='At least one split is required';
 END IF;
 SELECT ROUND(SUM(j.share_amount),2),COUNT(*) INTO v_sum,v_count
 FROM JSON_TABLE(p_splits,'$[*]' COLUMNS(
  user_id INT PATH '$.user_id',share_amount DECIMAL(12,2) PATH '$.share_amount'
 )) j;
 IF v_sum<>p_total OR v_count<>JSON_LENGTH(p_splits) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Split amounts must equal expense total';
 END IF;
 IF EXISTS(SELECT 1 FROM JSON_TABLE(p_splits,'$[*]' COLUMNS(user_id INT PATH '$.user_id')) j
  LEFT JOIN group_members gm ON gm.group_id=p_group AND gm.user_id=j.user_id
  WHERE gm.user_id IS NULL) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='All participants must be group members';
 END IF;
 START TRANSACTION;
 INSERT INTO expenses(group_id,paid_by,category_id,description,total_amount,split_type,expense_date)
 VALUES(p_group,p_payer,p_category,p_description,p_total,p_type,p_date);
 SET v_id=LAST_INSERT_ID();
 INSERT INTO expense_splits(expense_id,user_id,share_amount)
 SELECT v_id,j.user_id,j.share_amount
 FROM JSON_TABLE(p_splits,'$[*]' COLUMNS(
  user_id INT PATH '$.user_id',share_amount DECIMAL(12,2) PATH '$.share_amount'
 )) j;
 COMMIT;
 SELECT v_id AS expense_id;
END$$

CREATE PROCEDURE sp_group_balance_summary(IN p_group INT)
BEGIN
 SELECT user_id,name,total_paid,total_share,repayments_sent,repayments_received,net_balance,
 CASE WHEN net_balance>0 THEN 'To receive'
      WHEN net_balance<0 THEN 'Owes' ELSE 'Settled' END balance_status
 FROM vw_group_balances WHERE group_id=p_group ORDER BY net_balance DESC;
END$$
DELIMITER ;
