-- liz query
---- TopGoldMember view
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

---- 1. List the details of all the supervisors of the library hired in the past two months.
SELECT  *
FROM    Library_Supervisor s
        JOIN Employee e ON s.ID = e.ID
        JOIN Person p   ON p.id = s.ID
WHERE e.start_date >= TRUNC(ADD_MONTHS(SYSDATE, -2)); -- hired in past 2 months

---- 4. Find the name of the publishers and the title of the most popular book for each publisher.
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

---- 7. Find the Gold Member with the greatest number of guests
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
                            
---- 10: List all the employees that have enrolled into gold membership within a month of being employed
SELECT e.ID, p.firstname, p.middlename, p.lastname, e.start_date, m.enrollment_date
FROM Employee e
    JOIN Person p       ON e.ID = p.ID
    JOIN Members m      ON e.ID = m.ID
    JOIN Gold_Members g ON m.ID = g.ID
    WHERE m.enrollment_date <= ADD_MONTHS(e.start_date, 1); -- enrolled within 1 month of start


