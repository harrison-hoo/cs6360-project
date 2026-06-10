-- harrison queries and views

-- 3. This view returns the names of receptionists who resolved more than 5 inquiries from members in the past month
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

-- 5. This view returns the names of publishers whose books all have at least a 4.0 average rating score.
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

-- 3. Find the average number of books borrowed by the top five gold members in the library
SELECT AVG(TopFiveGold.num_borrowed)
FROM (
    SELECT R.Person_ID, COUNT(*) AS num_borrowed -- first find the number of borrows by gold members in the library (join on recordz)
    FROM RECORDZ R
    JOIN GOLD_MEMBERS G ON G.ID = R.Person_ID
    GROUP BY R.Person_ID 
    ORDER BY num_borrowed DESC -- order by the number of records each person has and take the top 5
    FETCH FIRST 5 ROWS ONLY
) TopFiveGold;

-- 6. Find the members who have borrowed all the books wrote by the most popular author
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

-- 9. Find the names of members who borrowed the most popular books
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


-- 12. Find the names of receptionists and their trainers who resolve at least 2 inquiries every month in the past 3 months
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

-- 14. List the Cataloging Managers who cataloged all categories every week in the past 4 weeks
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
