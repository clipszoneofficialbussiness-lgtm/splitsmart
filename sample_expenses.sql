USE splitsmart_db;
CALL sp_add_expense(1,1,2,'Train tickets',6000,'Equal','2026-11-10',
 JSON_ARRAY(JSON_OBJECT('user_id',1,'share_amount',1200),JSON_OBJECT('user_id',2,'share_amount',1200),
 JSON_OBJECT('user_id',3,'share_amount',1200),JSON_OBJECT('user_id',4,'share_amount',1200),
 JSON_OBJECT('user_id',5,'share_amount',1200)));
CALL sp_add_expense(1,2,1,'Dinner',2500,'Exact','2026-11-11',
 JSON_ARRAY(JSON_OBJECT('user_id',1,'share_amount',500),JSON_OBJECT('user_id',2,'share_amount',700),
 JSON_OBJECT('user_id',3,'share_amount',400),JSON_OBJECT('user_id',4,'share_amount',400),
 JSON_OBJECT('user_id',5,'share_amount',500)));
CALL sp_add_expense(2,2,3,'Monthly rent',24000,'Equal','2026-11-01',
 JSON_ARRAY(JSON_OBJECT('user_id',2,'share_amount',6000),JSON_OBJECT('user_id',6,'share_amount',6000),
 JSON_OBJECT('user_id',7,'share_amount',6000),JSON_OBJECT('user_id',8,'share_amount',6000)));
CALL sp_add_expense(2,6,5,'Electricity bill',1800,'Percentage','2026-11-05',
 JSON_ARRAY(JSON_OBJECT('user_id',2,'share_amount',450),JSON_OBJECT('user_id',6,'share_amount',450),
 JSON_OBJECT('user_id',7,'share_amount',450),JSON_OBJECT('user_id',8,'share_amount',450)));
CALL sp_add_expense(3,3,1,'Team lunch',1600,'Equal','2026-11-15',
 JSON_ARRAY(JSON_OBJECT('user_id',3,'share_amount',400),JSON_OBJECT('user_id',9,'share_amount',400),
 JSON_OBJECT('user_id',10,'share_amount',400),JSON_OBJECT('user_id',11,'share_amount',400)));
CALL sp_add_expense(4,4,6,'Movie tickets',1200,'Equal','2026-11-20',
 JSON_ARRAY(JSON_OBJECT('user_id',4,'share_amount',300),JSON_OBJECT('user_id',12,'share_amount',300),
 JSON_OBJECT('user_id',13,'share_amount',300),JSON_OBJECT('user_id',14,'share_amount',300)));
CALL sp_add_expense(5,5,4,'Household shopping',3200,'Equal','2026-11-22',
 JSON_ARRAY(JSON_OBJECT('user_id',5,'share_amount',1066.67),JSON_OBJECT('user_id',15,'share_amount',1066.66),
 JSON_OBJECT('user_id',16,'share_amount',1066.67)));
INSERT INTO settlements(group_id,paid_by_user,received_by_user,amount,payment_method,status) VALUES
(1,2,1,300,'UPI','Completed'),(1,3,1,200,'UPI','Pending'),
(2,7,2,500,'Cash','Completed'),(2,8,2,250,'UPI','Pending'),
(3,9,3,150,'UPI','Completed'),(4,12,4,100,'Cash','Cancelled'),
(5,15,5,400,'UPI','Completed'),(5,16,5,250,'UPI','Pending'),
(1,4,1,100,'UPI','Completed'),(3,10,3,125,'Cash','Completed');

CALL sp_add_expense(1,3,1,'Beach snacks',850,'Equal','2026-11-12',
 JSON_ARRAY(JSON_OBJECT('user_id',1,'share_amount',170),JSON_OBJECT('user_id',2,'share_amount',170),
 JSON_OBJECT('user_id',3,'share_amount',170),JSON_OBJECT('user_id',4,'share_amount',170),JSON_OBJECT('user_id',5,'share_amount',170)));
CALL sp_add_expense(1,4,4,'Sunscreen and supplies',1250,'Exact','2026-11-13',
 JSON_ARRAY(JSON_OBJECT('user_id',1,'share_amount',250),JSON_OBJECT('user_id',2,'share_amount',250),
 JSON_OBJECT('user_id',3,'share_amount',250),JSON_OBJECT('user_id',4,'share_amount',300),JSON_OBJECT('user_id',5,'share_amount',200)));
CALL sp_add_expense(1,5,1,'Breakfast',900,'Equal','2026-11-14',
 JSON_ARRAY(JSON_OBJECT('user_id',1,'share_amount',180),JSON_OBJECT('user_id',2,'share_amount',180),
 JSON_OBJECT('user_id',3,'share_amount',180),JSON_OBJECT('user_id',4,'share_amount',180),JSON_OBJECT('user_id',5,'share_amount',180)));
CALL sp_add_expense(1,1,2,'Local taxi',1500,'Percentage','2026-11-15',
 JSON_ARRAY(JSON_OBJECT('user_id',1,'share_amount',300),JSON_OBJECT('user_id',2,'share_amount',300),
 JSON_OBJECT('user_id',3,'share_amount',300),JSON_OBJECT('user_id',4,'share_amount',300),JSON_OBJECT('user_id',5,'share_amount',300)));
CALL sp_add_expense(2,7,1,'Groceries',3200,'Equal','2026-11-07',
 JSON_ARRAY(JSON_OBJECT('user_id',2,'share_amount',800),JSON_OBJECT('user_id',6,'share_amount',800),
 JSON_OBJECT('user_id',7,'share_amount',800),JSON_OBJECT('user_id',8,'share_amount',800)));
CALL sp_add_expense(2,8,5,'Internet bill',999,'Equal','2026-11-09',
 JSON_ARRAY(JSON_OBJECT('user_id',2,'share_amount',249.75),JSON_OBJECT('user_id',6,'share_amount',249.75),
 JSON_OBJECT('user_id',7,'share_amount',249.75),JSON_OBJECT('user_id',8,'share_amount',249.75)));
CALL sp_add_expense(2,2,4,'Cleaning supplies',640,'Exact','2026-11-12',
 JSON_ARRAY(JSON_OBJECT('user_id',2,'share_amount',200),JSON_OBJECT('user_id',6,'share_amount',140),
 JSON_OBJECT('user_id',7,'share_amount',150),JSON_OBJECT('user_id',8,'share_amount',150)));
CALL sp_add_expense(2,6,1,'Dinner ingredients',1100,'Equal','2026-11-18',
 JSON_ARRAY(JSON_OBJECT('user_id',2,'share_amount',275),JSON_OBJECT('user_id',6,'share_amount',275),
 JSON_OBJECT('user_id',7,'share_amount',275),JSON_OBJECT('user_id',8,'share_amount',275)));
CALL sp_add_expense(3,9,4,'Presentation printouts',480,'Equal','2026-11-16',
 JSON_ARRAY(JSON_OBJECT('user_id',3,'share_amount',120),JSON_OBJECT('user_id',9,'share_amount',120),
 JSON_OBJECT('user_id',10,'share_amount',120),JSON_OBJECT('user_id',11,'share_amount',120)));
CALL sp_add_expense(3,10,1,'Coffee break',720,'Equal','2026-11-17',
 JSON_ARRAY(JSON_OBJECT('user_id',3,'share_amount',180),JSON_OBJECT('user_id',9,'share_amount',180),
 JSON_OBJECT('user_id',10,'share_amount',180),JSON_OBJECT('user_id',11,'share_amount',180)));
CALL sp_add_expense(3,11,2,'Auto fare',360,'Exact','2026-11-18',
 JSON_ARRAY(JSON_OBJECT('user_id',3,'share_amount',90),JSON_OBJECT('user_id',9,'share_amount',90),
 JSON_OBJECT('user_id',10,'share_amount',80),JSON_OBJECT('user_id',11,'share_amount',100)));
CALL sp_add_expense(3,3,4,'Project stationery',950,'Equal','2026-11-19',
 JSON_ARRAY(JSON_OBJECT('user_id',3,'share_amount',237.50),JSON_OBJECT('user_id',9,'share_amount',237.50),
 JSON_OBJECT('user_id',10,'share_amount',237.50),JSON_OBJECT('user_id',11,'share_amount',237.50)));
CALL sp_add_expense(4,12,1,'Cafe snacks',680,'Equal','2026-11-21',
 JSON_ARRAY(JSON_OBJECT('user_id',4,'share_amount',170),JSON_OBJECT('user_id',12,'share_amount',170),
 JSON_OBJECT('user_id',13,'share_amount',170),JSON_OBJECT('user_id',14,'share_amount',170)));
CALL sp_add_expense(4,13,2,'Cab to mall',520,'Equal','2026-11-22',
 JSON_ARRAY(JSON_OBJECT('user_id',4,'share_amount',130),JSON_OBJECT('user_id',12,'share_amount',130),
 JSON_OBJECT('user_id',13,'share_amount',130),JSON_OBJECT('user_id',14,'share_amount',130)));
CALL sp_add_expense(4,14,6,'Bowling',1600,'Percentage','2026-11-23',
 JSON_ARRAY(JSON_OBJECT('user_id',4,'share_amount',400),JSON_OBJECT('user_id',12,'share_amount',400),
 JSON_OBJECT('user_id',13,'share_amount',400),JSON_OBJECT('user_id',14,'share_amount',400)));
CALL sp_add_expense(4,4,1,'Lunch',1040,'Exact','2026-11-24',
 JSON_ARRAY(JSON_OBJECT('user_id',4,'share_amount',260),JSON_OBJECT('user_id',12,'share_amount',240),
 JSON_OBJECT('user_id',13,'share_amount',280),JSON_OBJECT('user_id',14,'share_amount',260)));
CALL sp_add_expense(5,15,5,'Water bill',750,'Equal','2026-11-25',
 JSON_ARRAY(JSON_OBJECT('user_id',5,'share_amount',250),JSON_OBJECT('user_id',15,'share_amount',250),
 JSON_OBJECT('user_id',16,'share_amount',250)));
CALL sp_add_expense(5,16,1,'Vegetables',540,'Equal','2026-11-26',
 JSON_ARRAY(JSON_OBJECT('user_id',5,'share_amount',180),JSON_OBJECT('user_id',15,'share_amount',180),
 JSON_OBJECT('user_id',16,'share_amount',180)));
