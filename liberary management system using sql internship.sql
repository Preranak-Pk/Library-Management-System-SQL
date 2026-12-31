#create database
create database library_management;
use library_management;


#Create Tables

-- books table
CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    author VARCHAR(100) NOT NULL,
    category VARCHAR(100),
    total_copies INT NOT NULL,
    available_copies INT NOT NULL,
    CHECK (total_copies > 0),
    CHECK (available_copies >= 0
        AND available_copies <= total_copies)
);

-- member table
CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    join_date DATE NOT NULL,
    status ENUM('active', 'inactive')
);

-- book issues table
CREATE TABLE book_issues (
    issue_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT,
    member_id INT,
    issue_date DATE,
    due_date DATE,
    return_date DATE DEFAULT NULL,
    FOREIGN KEY (book_id)
        REFERENCES books (book_id),
    FOREIGN KEY (member_id)
        REFERENCES members (member_id)
);

# insert sample data into tables
-- books data
INSERT INTO books
(title, author, category, total_copies, available_copies)
VALUES
('Python Basics', 'John Smith', 'Programming', 5, 5),
('SQL Mastery', 'David Miller', 'Programming', 4, 4),
('Data Science', 'Andrew Ng', 'Technology', 6, 6),
('Machine Learning', 'Tom Mitchell', 'AI', 3, 3),
('Deep Learning', 'Ian Goodfellow', 'AI', 4, 4),
('Rich Dad Poor Dad', 'Robert Kiyosaki', 'Finance', 5, 5),
('Atomic Habits', 'James Clear', 'Self Help', 3, 3),
('The Alchemist', 'Paulo Coelho', 'Fiction', 4, 4),
('Power BI Guide', 'Mark Smith', 'Technology', 3, 3),
('Excel Advanced', 'Mike Ross', 'Technology', 5, 5);

select * from books;

-- members data
INSERT INTO members
(name, email, join_date, status)
VALUES
('Rahul Sharma', 'rahul@gmail.com', '2026-01-10', 'active'),
('Priya Patil', 'priya@gmail.com', '2026-02-15', 'active'),
('Amit Shah', 'amit@gmail.com', '2026-03-20', 'active'),
('Sneha Joshi', 'sneha@gmail.com', '2026-04-12', 'active'),
('Rohit Verma', 'rohit@gmail.com', '2026-05-05', 'inactive'),
('Neha Kulkarni', 'neha@gmail.com', '2026-06-18', 'active'),
('Karan Mehta', 'karan@gmail.com', '2026-07-22', 'active'),
('Pooja Desai', 'pooja@gmail.com', '2026-08-09', 'inactive'),
('Vikas Patil', 'vikas@gmail.com', '2026-09-14', 'active'),
('Anjali More', 'anjali@gmail.com', '2026-10-01', 'active');

select * from members;

-- book issues data
INSERT INTO book_issues
(book_id, member_id, issue_date, due_date, return_date)
VALUES
(1, 1, '2026-11-20', '2026-11-30', NULL),
(2, 2, '2026-11-22', '2026-12-02', NULL),
(3, 3, '2026-11-25', '2026-12-05', '2026-12-04'),
(1, 4, '2026-11-26', '2026-12-06', NULL),
(4, 6, '2026-11-28', '2026-12-08', '2026-12-07'),
(2, 1, '2026-12-01', '2026-12-11', NULL),
(5, 2, '2026-12-03', '2026-12-13', NULL),
(1, 3, '2026-12-04', '2026-12-14', NULL);

select * from book_issues;

# CRUD operations --> insert,select, update, delete
-- Add new books and member
insert into books (title, author, category, total_copies, available_copies) values
('The Discovery Of India','Jawaharlal Nehru','History',2,2),
('Shyam Chi Aai','Sane Guruji','Autobiographical Literature',3,3);

insert into members (name, email, join_date, status) values
('prerana kokane','prerana@gmail.com','2026-11-01','inactive'),
('Avyaan Awaghade','avyaan@gmail.com','2026-12-07','active');

-- Update book quantities
UPDATE books 
SET 
    total_copies = total_copies + 3,
    available_copies = available_copies + 3
WHERE
    book_id = 11;

-- Delete members or books with proper checks
# for books

SELECT * FROM books WHERE book_id = 5;
SELECT * FROM book_issues WHERE book_id = 5;

DELETE FROM books 
WHERE book_id = 5
AND NOT EXISTS( 
SELECT * FROM book_issues
WHERE book_issues.book_id = books.book_id);


-- for members
SELECT * FROM members WHERE member_id = 1;
SELECT * FROM book_issues WHERE member_id = 1;

DELETE FROM members 
WHERE member_id = 1
AND NOT EXISTS( 
SELECT * FROM book_issues
WHERE book_issues.member_id = members.member_id);


-- issue or return books
# for issue book

-- check member
select * from members where member_id = 1 and status = 'active';

-- Check book availability
select * from books where book_id = 1 and available_copies > 0;

-- Reduce available quantity
update books 
set available_copies = available_copies - 1
where book_id = 1
and available_copies > 0;

-- insert issue date
insert into book_issues(book_id, member_id, issue_date, due_date, return_date) values
(1, 1, CURDATE(),DATE_ADD(CURDATE(), interval 14 DAY),null);

select * from book_issues;

# for return book
-- Find issue record
select * from book_issues where issue_id = 1;

-- Update return date
update book_issues 
set return_date = curdate()
where issue_id = 1
and return_date is null;

-- increase available copies
update books 
set available_copies = available_copies + 1
where book_id = 1;

-- Check final result
SELECT *
FROM
    book_issues
        JOIN
    members ON book_issues.member_id = members.member_id
        JOIN
    books ON book_issues.book_id = books.book_id
WHERE
    book_issues.issue_id = 1;

# real world queries

-- how many books are available?
SELECT 
    SUM(available_copies) AS total_available_books
FROM
    books;

-- Which member has borrowed which book?
SELECT 
    members.member_id,
    members.name,
    books.book_id,
    books.title,
    book_issues.issue_date,
    book_issues.due_date
FROM
    book_issues
        INNER JOIN
    members ON book_issues.member_id = members.member_id
        INNER JOIN
    books ON book_issues.book_id = books.book_id;

-- Which books are overdue?
SELECT 
    members.name,
    books.title,
    book_issues.issue_date,
    book_issues.due_date,
    DATEDIFF(CURDATE(), book_issues.due_date) AS overdue_days
FROM
    book_issues
        INNER JOIN
    members ON book_issues.member_id = members.member_id
        INNER JOIN
    books ON book_issues.book_id = books.book_id
WHERE
    book_issues.return_date IS NULL
        AND book_issues.due_date < CURDATE();

-- What are the top 5 most borrowed books?
SELECT 
    books.book_id,
    books.title,
    COUNT(book_issues.issue_id) AS total_borrowed
FROM
    books
        INNER JOIN
    book_issues ON book_issues.book_id = books.book_id
GROUP BY books.book_id , books.title
ORDER BY total_borrowed DESC
LIMIT 5;