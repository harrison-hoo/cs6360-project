 -- ethan views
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
   
--ethan queries
--question2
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

--question 5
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

--question 8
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

--question 11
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

--question 13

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

