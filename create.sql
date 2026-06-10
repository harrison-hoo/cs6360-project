-- create.sql
CREATE TABLE Person (
    ID              VARCHAR(4)         NOT NULL,
    date_of_birth   DATE,
    gender          CHAR(1)     NOT NULL,
    firstname       VARCHAR(15) NOT NULL,
    middlename      VARCHAR(15),
    lastname        VARCHAR(15) NOT NULL,
    street          VARCHAR(35),
    city            VARCHAR(20),
    zip             VARCHAR(5),
    --constraints
    PRIMARY KEY (ID),
    CONSTRAINT CHK_GENDER 
        CHECK (gender IN ('M', 'F', 'O')),
    CONSTRAINT ID_Check
        CHECK (REGEXP_LIKE(ID, '^P[0-9]{3}$'))
);
CREATE TABLE Phone_Number (
    ID              VARCHAR(4)         NOT NULL,
    -- xxx-xxx-xxxx where x is a number
    phone#          VARCHAR(12),
    --constraints
    PRIMARY KEY (phone#),
    CONSTRAINT FK_Phone_Person
    FOREIGN KEY (ID) REFERENCES Person(ID)
);

CREATE TABLE Employee (
    ID              VARCHAR(4)         NOT NULL,
    start_date      DATE        NOT NULL,
    age             INT         NOT NULL,
    --constraints
    PRIMARY KEY (ID),
    CONSTRAINT FK_EMP_Person
        FOREIGN KEY (ID) REFERENCES Person(ID),
    CONSTRAINT Age_Check
        CHECK (age >= 18)
);

CREATE TABLE Trainer (
    ID              VARCHAR(4)         NOT NULL,
    --constraints
    PRIMARY KEY (ID),
    CONSTRAINT FK_Trainer_EMP
        FOREIGN KEY (ID) REFERENCES Employee(ID)
);

CREATE TABLE Cataloging_Manager (
    ID              VARCHAR(4)         NOT NULL,
    date_managed    DATE        NOT NULL,
    --constraints CM=Cataloging Manger
    PRIMARY KEY (ID, date_managed),
    CONSTRAINT FK_CM_Trainer
        FOREIGN KEY (ID) REFERENCES Trainer(ID)
);

CREATE TABLE Library_Supervisor (
    ID              VARCHAR(4)         NOT NULL,
    --constraints LS= Library Supervisor
    PRIMARY KEY (ID),
    CONSTRAINT FK_LS_Trainer
        FOREIGN KEY (ID) REFERENCES Trainer(ID)
);

CREATE TABLE Receptionist (
    ID              VARCHAR(4)         NOT NULL,
    Trainer_ID      VARCHAR(4)         NOT NULL,
    --constraints R=Receptionist
    PRIMARY KEY (ID),
    CONSTRAINT FK_R_EMP
        FOREIGN KEY (ID) REFERENCES Employee(ID),
    CONSTRAINT FK_R_Trainer
        FOREIGN KEY (Trainer_ID) REFERENCES Trainer(ID)
     
);

CREATE TABLE Category (
    Cate_Name       VARCHAR(15)         NOT NULL,
    --constraints
    PRIMARY KEY (Cate_Name)
);

CREATE TABLE Publisher (
    Publisher_ID       INT         NOT NULL,
    publisher_name     VARCHAR(15),
    --constraints
    PRIMARY KEY (Publisher_ID)
);

CREATE TABLE Book   (
    Book_ID       INT         NOT NULL,
    Category     VARCHAR(15) NOT NULL,
    Publisher    INT         NOT NULL,
    publish_date  DATE,
    book_title   VARCHAR(50),  

    --constraints R=Receptionist
    PRIMARY KEY (Book_ID),
    CONSTRAINT FK_Book_Cat
        FOREIGN KEY (Category) REFERENCES Category(Cate_Name),
    CONSTRAINT FK_Book_Publish
        FOREIGN KEY (Publisher) REFERENCES Publisher(Publisher_ID)
);

CREATE TABLE Author (
    Author_ID       INT         NOT NULL,
    author_name     VARCHAR(15),
    --constraints
    PRIMARY KEY (Author_ID)
);

CREATE TABLE Authored (
    Author_ID       INT         NOT NULL,
    Book_ID         INT         NOT NULL,
    --constraints
    PRIMARY KEY (Author_ID, Book_ID),
    CONSTRAINT FK_Authored_Book
        FOREIGN KEY (Book_ID) REFERENCES Book(Book_ID),
    CONSTRAINT FK_Authored_Author
        FOREIGN KEY (Author_ID) REFERENCES Author(Author_ID)
);

CREATE TABLE Comments (
    Comment_Time       TIMESTAMP         NOT NULL,
    Person_ID          VARCHAR(4)        NOT NULL,
    Book_ID            INT               NOT NULL,
    rating_score       INT,
    comment_content    VARCHAR(100),      
    --constraints
    PRIMARY KEY (Comment_Time),
    CONSTRAINT FK_Comment_Person
        FOREIGN KEY (Person_ID) REFERENCES Person(ID),
    CONSTRAINT FK_Comment_Book
        FOREIGN KEY (Book_ID) REFERENCES Book(Book_ID)
);
CREATE TABLE Members (
    ID          VARCHAR(4)        NOT NULL,   
    enrollment_date DATE        NOT NULL,
    --constraints
    PRIMARY KEY (ID),
    CONSTRAINT FK_Member_Person
        FOREIGN KEY (ID) REFERENCES Person(ID)
);

CREATE TABLE Payment_Details (
    Payment_ID        INT              NOT NULL,
    Member_ID         VARCHAR(4)        NOT NULL,
    payment_time      INT,
    amount_paid       INT,
    payment_method    VARCHAR(100),      
    --constraints PD= Payment_Details
    PRIMARY KEY (Payment_ID),
    CONSTRAINT CHK_PAYMENT 
        CHECK (payment_method IN ('cash', 'credit', 'debit')),
    CONSTRAINT FK_PD_Member
        FOREIGN KEY (Member_ID) REFERENCES Members(ID)
);

CREATE TABLE Recordz (
    Record_ID          INT               NOT NULL,
    Receptionist_ID    VARCHAR(4)        NOT NULL,
    Person_ID          VARCHAR(4)        NOT NULL,
    Book_ID            INT               NOT NULL,
    issue_date         DATE,
    due_date           DATE,
    Payment_ID         INT               NOT NULL,
    --constraints PD= Payment_Details
    PRIMARY KEY (Record_ID),
    CONSTRAINT FK_Record_Receptionist
        FOREIGN KEY (Receptionist_ID) REFERENCES Receptionist(ID),
    CONSTRAINT FK_Record_Person
        FOREIGN KEY (Person_ID) REFERENCES Person(ID),
    CONSTRAINT FK_Record_Book
        FOREIGN KEY (Book_ID) REFERENCES Book(Book_ID),
    CONSTRAINT FK_Record_PD
        FOREIGN KEY (Payment_ID) REFERENCES Payment_Details(Payment_ID)
);

CREATE TABLE Gold_Members (
    ID          VARCHAR(4)        NOT NULL,   
    --constraints GM= Gold_Members
    PRIMARY KEY (ID),
    CONSTRAINT FK_GM_Members
        FOREIGN KEY (ID) REFERENCES Members(ID)
);

CREATE TABLE Silver_Members (
    ID          VARCHAR(4)        NOT NULL,   
    --constraints SM= Gold_Members
    PRIMARY KEY (ID),
    CONSTRAINT FK_SM_Members
        FOREIGN KEY (ID) REFERENCES Members(ID)
);

CREATE TABLE Invites (
    Invite_Time     TIMESTAMP       NOT NULL,
    Member_ID       VARCHAR(4)      NOT NULL,
    Person_ID       VARCHAR(4)      NOT NULL,
    PRIMARY KEY (Invite_Time, Member_ID, Person_ID),
    CONSTRAINT FK_Invites_Person 
        FOREIGN KEY (Person_ID) REFERENCES Person(ID),
    CONSTRAINT FK_Invites_GM     
        FOREIGN KEY (Member_ID) REFERENCES Gold_Members(ID)
);

CREATE TABLE Guest_Log (
    Guest_ID        INT           NOT NULL,
    Invite_Time     TIMESTAMP     NOT NULL,
    Member_ID       VARCHAR(4)    NOT NULL,
    Person_ID       VARCHAR(4)    NOT NULL,
    PRIMARY KEY (Member_ID, Guest_ID),
    CONSTRAINT FK_GuestLog_Invite
        FOREIGN KEY (Invite_Time, Member_ID, Person_ID)
        REFERENCES Invites(Invite_Time, Member_ID, Person_ID)
);


CREATE TABLE Library_Card (
    Card_ID            INT               NOT NULL,
    Member_ID          VARCHAR(4)        NOT NULL,
    issue_date         DATE              NOT NULL,
    member_level       VARCHAR(15),
    --constraint LC= Libary Card
    PRIMARY KEY (Card_ID),
    CONSTRAINT FK_LC_Members
        FOREIGN KEY (Member_ID) REFERENCES Members(ID)
);

CREATE TABLE Promotion (
    Promotion_Code     INT               NOT NULL,
    Card_ID            INT               NOT NULL,
    Description        VARCHAR(100),
    --constraint LC= Libary Card
    PRIMARY KEY (Promotion_Code),
    CONSTRAINT FK_Promotion_LC
        FOREIGN KEY (Card_ID) REFERENCES Library_Card(Card_ID)
);

CREATE TABLE Inquiry (
    Inquiry_ID         INT               NOT NULL,
    Member_ID          VARCHAR(4)        NOT NULL,
    Employee_ID        VARCHAR(4)        NOT NULL,
    inquiry_time       TIMESTAMP,
    resolution_status  VARCHAR(15),
    member_level       VARCHAR(15),
    --constraint
    PRIMARY KEY (Inquiry_ID),
    CONSTRAINT FK_Inquiry_Members
        FOREIGN KEY (Member_ID) REFERENCES Members(ID),
    CONSTRAINT FK_Inquiry_Employee
        FOREIGN KEY (Employee_ID) REFERENCES Employee(ID)
);

--SELECT * FROM PHONE_NUMBER;
--DROP TABLE Cataloging_Manager;