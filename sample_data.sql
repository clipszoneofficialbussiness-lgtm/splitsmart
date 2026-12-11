USE splitsmart_db;
INSERT IGNORE INTO users(name,email,phone) VALUES
('Aarav Sharma','aarav@example.com','9876500001'),('Ananya Rao','ananya@example.com','9876500002'),
('Rohan Mehta','rohan@example.com','9876500003'),('Priya Nair','priya@example.com','9876500004'),
('Ishaan Patel','ishaan@example.com','9876500005'),('Meera Iyer','meera@example.com','9876500006'),
('Kabir Singh','kabir@example.com','9876500007'),('Diya Shah','diya@example.com','9876500008'),
('Arjun Kumar','arjun@example.com','9876500009'),('Sneha Das','sneha@example.com','9876500010'),
('Vikram Joshi','vikram@example.com','9876500011'),('Kavya Reddy','kavya@example.com','9876500012'),
('Aditya Menon','aditya@example.com','9876500013'),('Nisha Gupta','nisha@example.com','9876500014'),
('Rahul Verma','rahul@example.com','9876500015'),('Pooja Kulkarni','pooja@example.com','9876500016');
INSERT IGNORE INTO `groups`(group_name,description,created_by) VALUES
('Goa Trip','College friends trip',1),('Flat 402','Shared apartment',2),
('Project Team','Team expenses',3),('Weekend Squad','Weekend outings',4),
('Family Home','Household expenses',5);
INSERT IGNORE INTO group_members(group_id,user_id) VALUES
(1,1),(1,2),(1,3),(1,4),(1,5),(2,2),(2,6),(2,7),(2,8),
(3,3),(3,9),(3,10),(3,11),(4,4),(4,12),(4,13),(4,14),(5,5),(5,15),(5,16);
