-- Views:

---- 1. (L) TopGoldMember view
CREATE OR REPLACE VIEW TopGoldMember AS
SELECT  p.firstname AS first_name, p.lastname AS last_name, m.enrollment_date
FROM    Gold_Members gm
        JOIN Members m  ON gm.ID = m.ID
        JOIN Person p   ON m.ID = p.ID
        JOIN Recordz r  ON m.ID = r.Person_ID
WHERE   r.issue_date >= TRUNC(ADD_MONTHS(SYSDATE, -1))  -- borrowed in past month
GROUP BY p.firstname, p.lastname, m.enrollment_date
HAVING COUNT(r.Record_ID) > 5;                          -- borrowed > 5 books
SELECT * FROM TopGoldMember;

-- 2. (E)
CREATE OR REPLACE VIEW PopularBooks AS
SELECT 
    b.Book_ID,
    b.book_title,
    b.Category,
    b.Publisher,
    COUNT(r.Record_ID) AS BorrowCount
FROM 
    Book b
    JOIN Recordz r ON b.Book_ID = r.Book_ID
WHERE 
    r.issue_date >= ADD_MONTHS(SYSDATE, -12)
GROUP BY 
    b.Book_ID, b.book_title, b.Category, b.Publisher;
select * from PopularBooks ORDER BY BorrowCount DESC;

-- 3. (H) This view returns the names of receptionists who resolved more than 5 inquiries from members in the past month
CREATE OR REPLACE VIEW ActiveReceptionist AS
SELECT P.firstname, P.middlename, P.lastname
FROM PERSON P
JOIN EMPLOYEE E ON E.ID = P.ID
JOIN RECEPTIONIST R ON R.ID = E.ID
JOIN INQUIRY I ON I.Employee_ID = R.ID
WHERE I.inquiry_time >= ADD_MONTHS(TRUNC(SYSDATE), -1)
GROUP BY P.firstname, P.middlename, P.lastname
HAVING COUNT (*) > 5;
SELECT * FROM ActiveReceptionist;

-- 4 (E)
CREATE OR REPLACE VIEW PotentialGoldMember AS
WITH BorrowActivity AS (
    SELECT 
        r.Person_ID,
        EXTRACT(YEAR FROM r.issue_date) AS yr,
        EXTRACT(MONTH FROM r.issue_date) AS mn
    FROM 
        Recordz r
    WHERE 
        r.issue_date >= ADD_MONTHS(TRUNC(SYSDATE), -12)
    GROUP BY 
        r.Person_ID, 
        EXTRACT(YEAR FROM r.issue_date),
        EXTRACT(MONTH FROM r.issue_date)
),
MonthlyCounts AS (
    SELECT 
        Person_ID,
        COUNT(*) AS months_borrowed
    FROM 
        BorrowActivity
    GROUP BY 
        Person_ID
    HAVING 
        COUNT(*) = 12   -- must have borrowed in all 12 months
)
SELECT 
    sm.ID, p.firstname,p.middlename, p.lastname, ph.phone#
FROM 
    Silver_Members sm
    JOIN MonthlyCounts mc ON sm.ID = mc.Person_ID
    JOIN Person p ON sm.ID = p.ID
    LEFT JOIN Phone_Number ph ON sm.ID = ph.ID;
    
select * from POTENTIALGOLDMEMBER;

-- 5. (H) This view returns the names of publishers whose books all have at least a 4.0 average rating score.
CREATE OR REPLACE VIEW BestRatingPublisher AS
SELECT P.Publisher_Name
FROM PUBLISHER P
WHERE NOT EXISTS (
    SELECT B.Book_ID
    FROM BOOK B
    JOIN COMMENTS C ON C.Book_ID = B.Book_ID
    WHERE B.Publisher = P.Publisher_ID
    GROUP BY B.Book_ID
    HAVING AVG(C.Rating_Score) < 4.0
);
SELECT * FROM BestRatingPublisher;


-- Queries:

---- 1. (L) List the details of all the supervisors of the library hired in the past two months.
SELECT  *
FROM    Library_Supervisor s
        JOIN Employee e ON s.ID = e.ID
        JOIN Person p   ON p.id = s.ID
WHERE e.start_date >= TRUNC(ADD_MONTHS(SYSDATE, -2)); -- hired in past 2 months

--question2 (E)
SELECT 
    e.ID,
    p.firstname,
    p.middlename,
    p.lastname,
    b.Book_ID,
    b.book_title,
    r.issue_date
FROM 
    Employee e
    JOIN Members m ON e.ID = m.ID         
    JOIN Person p ON e.ID = p.ID          
    JOIN Recordz r ON e.ID = r.Person_ID  
    JOIN Book b ON r.Book_ID = b.Book_ID 
WHERE 
    r.issue_date >= ADD_MONTHS(TRUNC(SYSDATE), -1)
ORDER BY 
    e.ID, r.issue_date DESC;

-- 3. (H) Find the average number of books borrowed by the top five gold members in the library
SELECT AVG(TopFiveGold.num_borrowed)
FROM (
    SELECT R.Person_ID, COUNT(*) AS num_borrowed -- first find the number of borrows by gold members in the library (join on recordz)
    FROM RECORDZ R
    JOIN GOLD_MEMBERS G ON G.ID = R.Person_ID
    GROUP BY R.Person_ID 
    ORDER BY num_borrowed DESC -- order by the number of records each person has and take the top 5
    FETCH FIRST 5 ROWS ONLY
) TopFiveGold;

---- 4. (L) Find the name of the publishers and the title of the most popular book for each publisher.
-- DENSE RANK orders rows (by popularity), FIRST takes the first row, and DESC orders in descending order
   -- use popularity from inner-query to order and select the most popular book for each publisher
SELECT  publisher_name,
        MAX(book_title) KEEP (DENSE_RANK FIRST ORDER BY popularity DESC) AS most_popular_book
-- select all publisher_names + book_titles, and the number of recordz for each book (its popularity)
FROM (  SELECT  p.publisher_name, b.book_title, COUNT(r.record_id) AS popularity
        FROM    Publisher p
                JOIN Book b             ON p.Publisher_ID = b.Publisher
                LEFT JOIN Recordz r     ON b.Book_ID = r.Book_ID          
        GROUP BY p.publisher_name, b.book_title )
GROUP BY publisher_name;

--question 5 (E)
SELECT 
    b.Book_ID,
    b.book_title
FROM 
    Book b
WHERE 
    b.Book_ID NOT IN (
        SELECT r.Book_ID
        FROM Recordz r
        WHERE r.issue_date >= ADD_MONTHS(TRUNC(SYSDATE), -5)
    );

-- 6. (H) Find the members who have borrowed all the books wrote by the most popular author
WITH BorrowCounts AS (
    SELECT A.Author_ID, COUNT(*) AS author_total_borrows
    FROM AUTHORED A
    JOIN RECORDZ R ON R.Book_ID = A.Book_ID
    GROUP BY A.Author_ID
),
MostPopularAuthor AS (
    SELECT BC.Author_ID
    FROM BorrowCounts BC
    WHERE BC.author_total_borrows = (
        SELECT MAX(author_total_borrows)
        FROM BorrowCounts
    )
),
PopularAuthorBooks AS (
    SELECT A.Book_ID
    FROM AUTHORED A
    JOIN MostPopularAuthor MPA ON mpa.Author_ID = A.Author_ID
)
SELECT P.firstname, P.middlename, P.lastname
FROM PERSON P
WHERE NOT EXISTS (
    SELECT 1
    FROM PopularAuthorBooks PAB
    WHERE NOT EXISTS (
        SELECT 1
        FROM RECORDZ R
        WHERE R.Person_ID = P.ID AND R.Book_ID = PAB.Book_ID
    )
);

---- 7. (L) Find the Gold Member with the greatest number of guests
-- select Member_ID for Member who has maximum number of guests
SELECT      g.Member_ID, COUNT(*) AS num_guests
FROM        Guest_Log g
GROUP BY    g.Member_ID
                -- this member has the max number of guests
HAVING COUNT(*) = ( SELECT MAX(num_guests)
                    -- get number of guests for each member
                    FROM (  SELECT COUNT(*) AS num_guests
                            FROM Guest_Log
                            GROUP BY Member_ID) );

--question 8 (E)
SELECT year_borrowed, borrow_count
FROM (
    SELECT 
        EXTRACT(YEAR FROM issue_date) AS year_borrowed,
        COUNT(*) AS borrow_count
    FROM 
        Recordz
    GROUP BY 
        EXTRACT(YEAR FROM issue_date)
    ORDER BY 
        borrow_count DESC
)
WHERE ROWNUM = 1;

-- 9. (H) Find the names of members who borrowed the most popular books
WITH BorrowCounts AS (
    SELECT R.Book_ID, COUNT(*) AS book_total_borrows
    FROM RECORDZ R
    GROUP BY R.Book_ID
),
MostPopular3Books AS (
    SELECT BC.Book_ID
    FROM BorrowCounts BC
    ORDER BY book_total_borrows DESC
    FETCH FIRST 3 ROWS ONLY
)
SELECT DISTINCT P.firstname, P.middlename, P.lastname
FROM PERSON P
JOIN RECORDZ R ON R.Person_ID = P.ID
JOIN MostPopular3Books MPB ON MPB.Book_ID = R.Book_ID;

---- 10: (L) List all the employees that have enrolled into gold membership within a month of being employed
SELECT e.ID, p.firstname, p.middlename, p.lastname, e.start_date, m.enrollment_date
FROM Employee e
    JOIN Person p       ON e.ID = p.ID
    JOIN Members m      ON e.ID = m.ID
    JOIN Gold_Members g ON m.ID = g.ID
    WHERE m.enrollment_date <= ADD_MONTHS(e.start_date, 1); -- enrolled within 1 month of start

--question 11 (E)
SELECT
    r.ID AS receptionist_id,
    p.firstname,
    p.middlename,
    p.lastname,
    AVG(c.rating_score) AS avg_rating
FROM
    Receptionist r
    JOIN Person   p ON p.ID = r.ID              
    JOIN Inquiry  i ON i.Employee_ID = r.ID     
    JOIN Comments c ON c.Person_ID = i.Member_ID 
WHERE
    i.resolution_status = 'Resolved'
GROUP BY
    r.ID, p.firstname, p.middlename, p.lastname
HAVING
    AVG(c.rating_score) = 4.0;

-- 12. (H) Find the names of receptionists and their trainers who resolve at least 2 inquiries every month in the past 3 months
WITH ReceptionistMonthlyInquiries AS (
    SELECT R.ID, COUNT(*) AS inquiries_in_month
    FROM RECEPTIONIST R
    JOIN EMPLOYEE E ON E.ID = R.ID
    JOIN INQUIRY I ON I.Employee_ID = E.ID
    WHERE I.inquiry_time >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -2)
    GROUP BY R.ID, TRUNC(I.inquiry_time, 'MM')
),
ValidReceptionists AS (
    SELECT R.ID
    FROM ReceptionistMonthlyInquiries R
    WHERE inquiries_in_month >= 2 -- at least 2 inquiries in each month
    GROUP BY R.ID
    HAVING COUNT(*) = 3 -- 3 valid months
)
SELECT PR.firstname AS receptionist_firstname,
    PR.middlename AS receptionist_middlename,
    PR.lastname AS receptionist_lastname,
    PT.firstname AS trainer_firstname,
    PT.middlename AS trainer_middlename,
    PT.lastname AS trainer_lastname
FROM ValidReceptionists VR
JOIN RECEPTIONIST R ON R.ID = VR.ID
JOIN EMPLOYEE ER ON ER.ID = R.ID
JOIN PERSON PR ON PR.ID = ER.ID
JOIN TRAINER T ON T.ID = R.Trainer_ID
JOIN EMPLOYEE ET ON ET.ID = T.ID
JOIN PERSON PT ON PT.ID = ET.ID;

--question 13 (E)
SELECT 
    t.ID AS trainer_id,
    p.firstname,
    p.middlename,
    p.lastname,
    COUNT(r.ID) AS total_trained
FROM 
    Trainer t
    JOIN Employee e ON t.ID = e.ID
    JOIN Person p ON p.ID = t.ID
    LEFT JOIN Receptionist r ON r.Trainer_ID = t.ID
GROUP BY 
    t.ID, p.firstname, p.middlename, p.lastname
HAVING 
    COUNT(r.ID) = (
        SELECT MAX(c)
        FROM (
            SELECT COUNT(*) AS c
            FROM Receptionist
            GROUP BY Trainer_ID
        )
    );

-- 14. (H) List the Cataloging Managers who cataloged all categories every week in the past 4 weeks
WITH CatalogsPast4Weeks AS (
    SELECT C.ID, TRUNC(C.date_managed, 'IW') AS weeks_managed
    FROM CATALOGING_MANAGER C
    WHERE C.date_managed >= TRUNC(SYSDATE, 'IW') -21 -- 4 weeks
    GROUP BY C.ID, TRUNC(C.date_managed, 'IW')
),
ValidManagers AS (
    SELECT CPW.ID
    FROM CatalogsPast4Weeks CPW
    GROUP BY CPW.ID
    HAVING COUNT(DISTINCT CPW.weeks_managed) = 4 -- managers who cataloged in 4/4 past weeks
)
SELECT P.firstname, P.middlename, P.lastname
FROM ValidManagers V
JOIN TRAINER T ON T.ID = V.ID
JOIN EMPLOYEE E ON E.ID = T.ID
JOIN PERSON P ON P.ID = E.ID;
