---- data for TopGoldMember view
INSERT INTO Person VALUES ('P301', DATE '1993-04-12', 'M', 'Michael', NULL, 'Reed', '10 Birch Ln', 'Irving', '75060');
INSERT INTO Person VALUES ('P302', DATE '1988-12-22', 'F', 'Laura', 'Jane', 'Carter', '22 Willow Dr', 'Irving', '75061');
INSERT INTO Person VALUES ('P303', DATE '1999-07-18', 'O', 'Casey', NULL, 'Morgan', '45 Hilltop Rd', 'Irving', '75062');
INSERT INTO Person VALUES ('P304', DATE '1985-01-20', 'F', 'Angela', 'M', 'Park', '1 Station Rd', 'Irving', '75063');
INSERT INTO Person VALUES ('P305', DATE '1990-08-30', 'M', 'Robert', NULL, 'King', '2 Market St', 'Irving', '75064');

INSERT INTO Phone_Number VALUES ('P301', '601-111-1111');
INSERT INTO Phone_Number VALUES ('P302', '601-222-2222');
INSERT INTO Phone_Number VALUES ('P303', '601-333-3333');
INSERT INTO Phone_Number VALUES ('P304', '601-444-4444');
INSERT INTO Phone_Number VALUES ('P305', '601-555-5555');

INSERT INTO Employee VALUES ('P304', DATE '2017-06-01', 40);
INSERT INTO Employee VALUES ('P305', DATE '2019-09-15', 34);

INSERT INTO Trainer VALUES ('P304');
INSERT INTO Trainer VALUES ('P305');

INSERT INTO Receptionist VALUES ('P305', 'P304');

INSERT INTO Members VALUES ('P301', DATE '2024-06-01');
INSERT INTO Members VALUES ('P302', DATE '2024-06-10');
INSERT INTO Members VALUES ('P303', DATE '2024-07-05');

INSERT INTO Gold_Members VALUES ('P301');
INSERT INTO Silver_Members VALUES ('P302');

INSERT INTO Publisher VALUES (10, 'NewLeafPub');
INSERT INTO Publisher VALUES (11, 'BrightHouse');

INSERT INTO Book VALUES (3501, 'Fiction', 10, DATE '2021-01-05', 'Moonlight');
INSERT INTO Book VALUES (3502, 'Fiction', 10, DATE '2021-02-12', 'Rivers');
INSERT INTO Book VALUES (3503, 'Science', 11, DATE '2020-07-01', 'Quantum Intro');
INSERT INTO Book VALUES (3504, 'Science', 11, DATE '2020-09-15', 'Stars');
INSERT INTO Book VALUES (3505, 'History', 10, DATE '2019-05-20', 'Old Empires');
INSERT INTO Book VALUES (3506, 'History', 10, DATE '2018-11-11', 'War Tales');

INSERT INTO Payment_Details VALUES (7001, 'P301', 20250301, 0, 'cash');
INSERT INTO Payment_Details VALUES (7002, 'P302', 20250302, 0, 'credit');

-- Gold Member P301 – 6 borrows , i.e. the max
INSERT INTO Recordz VALUES (9901, 'P305', 'P301', 3501, DATE '2025-11-21', DATE '2025-11-25', 7001);
INSERT INTO Recordz VALUES (9902, 'P305', 'P301', 3502, DATE '2025-11-23', DATE '2025-11-27', 7001);
INSERT INTO Recordz VALUES (9903, 'P305', 'P301', 3503, DATE '2025-11-25', DATE '2025-11-29', 7001);
INSERT INTO Recordz VALUES (9904, 'P305', 'P301', 3504, DATE '2025-11-20', DATE '2025-11-21', 7001);
INSERT INTO Recordz VALUES (9905, 'P305', 'P301', 3505, DATE '2025-11-21', DATE '2025-11-23', 7001);
INSERT INTO Recordz VALUES (9906, 'P305', 'P301', 3506, DATE '2025-11-24', DATE '2025-11-25', 7001);
INSERT INTO Recordz VALUES (9911, 'P305', 'P302', 3501, DATE '2025-03-04', DATE '2025-03-18', 7002);
INSERT INTO Recordz VALUES (9912, 'P305', 'P302', 3502, DATE '2025-03-12', DATE '2025-03-26', 7002);
INSERT INTO Recordz VALUES (9921, 'P305', 'P303', 3503, DATE '2025-03-02', DATE '2025-03-16', 7001);

INSERT INTO Comments VALUES (TIMESTAMP '2025-03-06 10:00:00', 'P301', 3501, 5, 'Loved it!');

INSERT INTO Invites VALUES (TIMESTAMP '2025-03-10 08:00:00', 'P301', 'P302');

---- data for query 1, Library Supervisor
INSERT INTO Person VALUES ('P100', DATE '1980-04-15', 'F', 'Linda', 'Grace', 'Henderson', '120 Maple Lane', 'Austin', '73301');
INSERT INTO Employee VALUES ('P100', DATE '2025-11-02', 45);
INSERT INTO Trainer VALUES ('P100');
INSERT INTO Library_Supervisor VALUES ('P100');
INSERT INTO Person VALUES ('P101', DATE '1990-10-10', 'M', 'Richard', 'Michael', 'Thompson', '114 Sticks Hill', 'Irving', '73301');
INSERT INTO Employee VALUES ('P101', DATE '2025-10-22', 35);
INSERT INTO Trainer VALUES ('P101');
INSERT INTO Library_Supervisor VALUES ('P101');

---- data for query 7: additional guests to be invited by Person 'P001'
INSERT INTO Person VALUES ('P102', DATE '1990-05-05', 'M', 'Stephen', NULL, 'Wright', '867 Old Bend Creek', 'Arlington', '76001');
INSERT INTO Person VALUES ('P201', DATE '1990-01-15', 'M', 'George', NULL, 'Doe', '123 Main St', 'Dallas', '75001');
INSERT INTO Person VALUES ('P202', DATE '1985-06-22', 'F', 'Missy', 'A', 'Smith', '456 Oak St', 'Austin', '73301');
INSERT INTO Person VALUES ('P203', DATE '1992-09-10', 'M', 'Mike', NULL, 'Johnson', '789 Pine St', 'Houston', '77001');
INSERT INTO Person VALUES ('P204', DATE '1988-12-05', 'F', 'Emily', NULL, 'Brown', '321 Maple St', 'Dallas', '75201');
INSERT INTO Person VALUES ('P205', DATE '1995-03-18', 'O', 'Alex', NULL, 'Taylor', '654 Cedar St', 'Austin', '73301');

INSERT INTO Gold_Members VALUES ('P302');

INSERT INTO Invites VALUES (TIMESTAMP '2025-03-10 08:00:00', 'P001', 'P102');
INSERT INTO Invites VALUES (TIMESTAMP '2025-12-01 10:00:00', 'P301', 'P201');
INSERT INTO Invites VALUES (TIMESTAMP '2025-12-01 10:05:00', 'P301', 'P202');
INSERT INTO Invites VALUES (TIMESTAMP '2025-12-02 11:00:00', 'P302', 'P203');
INSERT INTO Invites VALUES (TIMESTAMP '2025-12-02 11:15:00', 'P302', 'P204');
INSERT INTO Invites VALUES (TIMESTAMP '2025-12-03 09:30:00', 'P301', 'P205');

INSERT INTO Guest_Log VALUES (7, TIMESTAMP '2025-03-10 08:00:00', 'P001', 'P102');
INSERT INTO Guest_Log VALUES (1, TIMESTAMP '2025-12-01 10:00:00', 'P301', 'P201');
INSERT INTO Guest_Log VALUES (2, TIMESTAMP '2025-12-01 10:05:00', 'P301', 'P202');
INSERT INTO Guest_Log VALUES (1, TIMESTAMP '2025-12-02 11:00:00', 'P302', 'P203');
INSERT INTO Guest_Log VALUES (2, TIMESTAMP '2025-12-02 11:15:00', 'P302', 'P204');
INSERT INTO Guest_Log VALUES (3, TIMESTAMP '2025-12-03 09:30:00', 'P301', 'P205');

---- data for query 10: Employees who enrolled sa Gold Members within a month of being employed
INSERT INTO Person VALUES ('P221', DATE '1990-05-12', 'M', 'Marcus', 'Wurst', 'Dawson', '123 Elm St', 'Austin', '78701');
INSERT INTO Employee VALUES ('P221', DATE '2025-11-01', 35);

INSERT INTO Person VALUES ('P222', DATE '1985-03-25', 'F', 'Jamie', NULL, 'Doctor', '456 Oak St', 'Dallas', '75201');
INSERT INTO Employee VALUES ('P222', DATE '2025-10-15', 40);


INSERT INTO Members VALUES ('P221', DATE '2025-11-25'); -- enrolled as gold member less than a month after being hired
INSERT INTO Gold_Members  VALUES ('P221');
INSERT INTO Members VALUES ('P222', DATE '2025-10-20');
INSERT INTO Gold_Members VALUES ('P222');
