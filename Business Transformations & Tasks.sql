/* Business Transformations & Tasks */

-- 1- Create a new book record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & CO.')"

INSERT INTO books(isbn, book_title, category, rental_price, status, author, publisher)
VALUES
('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & CO.');

SELECT * FROM books;

-- 2- Update on existing member's address

UPDATE members
SET member_address = '125 Main St'
WHERE member_id = 'C101';

SELECT * FROM members;

-- 3- Delete a record from the issued status table. Objective: Delete the record with issued_id = 'IS104' from the issued_status_table.

SELECT * FROM issued_status;
DELETE FROM issued_status
WHERE issued_id = 'IS121'

SELECT * FROM issued_status WHERE issued_id = 'IS121';

-- 4- Retrieve all books issued by a specific employee -- objective: Select all books issued by the employee with emp_id = 'E101'.

SELECT * FROM issued_status WHERE issued_emp_id = 'E101';

-- 5- List member who have issued more than one book -- objective: Use group by to find members who have issued more than one book.

-- (i)

SELECT issued_emp_id, COUNT(issued_id) as total_book_issued FROM issued_status
GROUP BY issued_emp_id
HAVING COUNT(issued_id) > 1;

-- (ii)

SELECT issued_emp_id FROM issued_status
GROUP BY issued_emp_id
HAVING COUNT(issued_id) > 1;

-- 6- Create summary tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt.

CREATE TABLE book_cnts
AS
SELECT b.isbn, b.book_title, COUNT(ist.issued_id) as no_issued FROM books as b
JOIN 
issued_status as ist 
ON ist.issued_book_isbn = b.isbn
GROUP BY 1, 2;

SELECT * FROM book_cnts;

-- 7- Retreive all books in a specific category.

SELECT * FROM books WHERE category = 'Classic';

-- 8- Find total rental income by category.

SELECT b.category, SUM(b.rental_price), COUNT(*) FROM books as b
	JOIN issued_status as ist
	ON ist.issued_book_isbn = b.isbn
GROUP BY 1;

-- 9- List members who registered in the last 180 days.

SELECT * FROM members;

INSERT INTO members(member_id, member_name, member_address, reg_date)
VALUES
	('C120', 'sam', '145 Main St', '2024-06-01'),
	('C121', 'john', '133 Main St', '2024-05-01');

SELECT CURRENT_DATE;
SELECT * FROM members WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';

-- 10- List employees with their branch manager's name and their branch details.

SELECT e1.*, b.manager_id, e2.emp_name as manager FROM employees as e1
JOIN 
branch as b 
ON b.branch_id = e1.branch_id 
JOIN 
employees as e2
ON b.manager_id = e2.emp_id;

-- 11- Create a table of books with rental price above a certain threshold 7 USD.

CREATE TABLE books_price_greatr_than_seven 
AS
SELECT * FROM Books
WHERE rental_price > 7;

SELECT * FROM books_price_greatr_than_seven;

-- 12- Retrieve the list of books not yet returned.

SELECT DISTINCT ist.issued_book_name FROM issued_status as ist
LEFT JOIN 
return_status as rs
ON ist.issued_id = rs.issued_id
WHERE rs.return_id IS NULL;

-- Insert some values and update some values.
-- INSERT some values into issued_status.

INSERT INTO issued_status(issued_id, issued_member_id, issued_book_name, issued_date DATE, issued_book_isbn, issued_emp_id)
VALUES
('IS151', 'C118', 'The Catcher in the Rye', CURRENT_DATE - INTERVAL '24 days', '978-0-553-29698-2', 'E108'),
('IS152', 'C119', 'The Catcher in the Rye', CURRENT_DATE - INTERVAL '13 days', '978-0-553-29698-2', 'E109'),
('IS153', 'C106', 'Pride and Prejudice', CURRENT_DATE - INTERVAL '7 days', '978- 0-14-143951-8', 'E107'),
('IS154', 'C105', 'The Road', CURRENT_DATE - INTERVAL '32 days', '978-0-375-50167-0', 'E101');

-- Add new column to return_status

ALTER TABLE return_status 
ADD COLUMN book_quality VARCHAR(15) DEFAULT('Good');

UPDATE return_status
SET book_quality = 'Damaged'
WHERE issued_id
IN ('IS112', 'IS117', 'IS118');
SELECT * FROM return_status;

-- 13- Identify members with overdue books. Write a query to identify numbers who have overdue books (assume a 30-day return period). Display the member's_id, member's_name, book title, issue date and days overdue.

SELECT CURRENT_DATE;

SELECT 
	ist.issued_member_id, 
	m.member_name, 
	bk.book_title, 
	ist.issued_date, 
	-- rs.return_date,
	CURRENT_DATE - ist.issued_date as over_dues_days
	FROM issued_status as ist
JOIN 
members as m 
ON m.member_id = ist.issued_member_id
JOIN 
books as bk
ON bk.isbn = ist.issued_book_isbn
LEFT JOIN 
return_status as rs
ON rs.issued_id = ist.issued_id
WHERE 
	rs.return_date IS NULL
	AND
	(CURRENT_DATE - ist.issued_date) > 30
ORDER BY 1;

-- 14- Update book status on return. Write a query to update the status of books table to 'yes' when they are returned (based on entries in the return_status also)

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-451-52994-2';

SELECT * FROM books
WHERE isbn = '978-0-451-52994-2';

UPDATE books
SET status = 'no'
WHERE isbn = '978-0-451-52994-2';

SELECT * FROM return_status
WHERE issued_id = 'IS130';

SELECT * FROM books
WHERE isbn = '978-0-307-58837-1';

SELECT * FROM issued_status
WHERE issued_id = 'IS135';

SELECT * FROM return_status
WHERE issued_id = 'IS135';

INSERT INTO return_status(return_id, issued_id, return_date, book_quality)
VALUES
('RS125', 'IS130', CURRENT_DATE, 'Good');
SELECT * FROM return_status
WHERE issued_id = 'IS130';

-- Doing using stored procedures

CREATE OR REPLACE PROCEDURE add_return_records(p_return_id VARCHAR(10), p_issued_id VARCHAR(10), p_book_quality VARCHAR(15))
LANGUAGE plpgsql
AS $$

DECLARE
	v_isbn VARCHAR(50);
	v_book_name VARCHAR(80);
	
BEGIN
	INSERT INTO return_status(return_id, issued_id, return_date, book_quality)
	VALUES
	(p_retrun_id, p_issued_id, CURRENT_DATE, p_book_quality);
	
	SELECT issued_book_isbn , issued_book_name
	INTO 
	v_isbn, v_book_name
	FROM issued_status
	WHERE issued_id = issued_id;
	
	UPDATE books
	SET status = 'yes'
	WHERE isbn = v_isbn;
	
	RAISE NOTICE 'Thank you for returning the book: %', v_book_name;
	
END;
$$

CALL add_return_records()

UPDATE books
SET status = 'yes'
WHERE isbn = '978-0-451-53994-2';

-- Testing function add_return_records

-- 1- 

issued_id = IS135
ISBN = WHERE isbn = '978-0-307-58837-1'

SELECT * FROM books
WHERE isbn = '978-0-307-58837-1';

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-307-58837-1';

SELECT * FROM return_status
DELETE FROM return_status
WHERE issued_id = 'IS135';

-- 2- 

SELECT * FROM books
WHERE isbn = '978-0-330-25864-8';

UPDATE books
SET status = 'no'
WHERE isbn = "978-0-330-25864-8";

SELECT * FROM books
WHERE isbn = '978-0-330-25864-8';

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-330-25864-8';
-- IS140

-- Calling function

CALL add_return_records('R138', 'IS135', 'Good');

CALL add_return_records('R148', 'IS140', 'Good');
SELECT * FROM books
WHERE isbn = '978-0-330-25864-8';

-- 15- Branch Performance report- Create a query that generates a performance report for each branch, showing the number of books issued, the number of books returend, and the total revenue generated from book rentals.

CREATE TABLE branch_reports
AS
SELECT 
	b.branch_id, 
	b.manager_id, 
	COUNT(ist.issued_id) as number_book_issued,
	COUNT(rs.return_id) as number_of_book_return,
	SUM(bk.rental_price) as total_revenue
FROM issued_status as ist 
JOINemployees as e 
ON e.emp_id = ist.issued_emp_id 
JOIN 
branch as b 
ON e.branch_id = b.branch_id 
LEFT JOIN 
return_status as rs 
ON rs.issued_id = ist.issued_id 
JOIN 
books as bk
ON ist.issued_book_isbn = bk.isbn
GROUP BY 1, 2;

SELECT * FROM branch_reports;

-- 16- CTAS: Create a table of active members. Use the create table as (ctas) statement to create a new table active_members containing members who have issued the lease one book in the last 2 months.

CREATE TABLE active_members
AS
SELECT * FROM members
WHERE member_id IN
(
	SELECT DISTINCT issued_member_id FROM issued_status
	WHERE issued_date >= CURRENT_DATE - INTERVAL '2 month'
);

SELECT * FROM active_members;

-- 17- Find employees with the most book issues processed. Write a query to find the top 3 employees who have processed the most book issues. Display the employee name, number, of books processed and their branch.

SELECT 
	e.emp_name,
	b.*,
	COUNT(ist.issued_id) as no_book_issued
FROM issued_status as ist 
JOIN 
employees as e
ON e.emp_id = ist.issued_emp_id 
JOIN 
branch as b 
ON e.branch_id = b.branch_id
GROUP BY 1, 2; 

-- 18- Stored Procedure Objective: Create a stored procedure to manage the status of books in a library system 
-- Description: Write a stored procedure that updates the status of a book in the library based on its issuance. 
-- The procedure should function as follows: The stored procedure should take the book_id as an input parameter. 
-- The procedure should first check if the book is available (status = 'yes'). 
-- If the book is available, it should be issued, and the status in the books table should be updated to 'no'. 
-- If the book is not available (status = 'no'), the procedure should return an error message indicating that the book is currently not available.

CREATE OR REPLACE PROCEDURE issue_book(p_issued_id VARCHAR(10), p_issued_member_id VARCHAR(30), p_issued_book_isbn VARCHAR(30), p_issued_emp_id VARCHAR(10))
LANGUAGE plpgsql
AS $$ 

DECLARE
	v_status VARCHAR(10);
BEGIN
SELECT 
	status 
		INTO
		v_status
	FROM books
	WHERE isbn = p_issued_book_isbn;
	
	IF v_status = 'yes' THEN 
		INSERT INTO issued_status(issued_id, issued_member_id, issued_date, issued_book_isbn, issued_emp_id)
		VALUES
		(p_issued_id, p_issued_member_id, CURRENT_DATE, p_issued_book_isbn, p_issued_emp_id);
		
			UPDATE books
			SET status = 'no'
			WHERE isbn = p_issued_book_isbn;
		
		RAISE NOTICE 'Book records added successfully for the boom isbn: %', p_issued_book_isbn;
	ELSE
		RAISE NOTICE 'Sorry to inform you the book you have requested is unavailable book_isbn: %', p_issued_book_isbn;
	END IF;
END;
$$

CALL issue_book('IS155', 'C108', '978-0-553-29698-2', 'E104');
CALL issue_book('IS156', 'C108', '978-0-375-41398-8', 'E104');