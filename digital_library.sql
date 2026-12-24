-- create database --
create database library;
use library;
-- create table ---
create table authors(author_id INT primary key auto_increment,author_name VARCHAR(100) NOT NULL);

create table books(book_id int primary key AUTO_INCREMENT, title varchar(100) NOT NULL, author_id INT,category VARCHAR(50),total_copies INT NOT NULL, available_copies INT NOT NULL, check(total_copies >= 0), check(available_copies >= 0),check(available_copies <= total_copies));

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    registration_date DATE DEFAULT (CURRENT_DATE)
);






INSERT INTO users (name, email, phone)
VALUES
('Vipin', 'vipin@gmail.com', '9876543210'),
('Rahul', 'rahul@gmail.com', '9876543211'),
('Amit', 'amit@gmail.com', '9876543212');


CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT NOT NULL,
    user_id INT NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    status ENUM('ISSUED', 'RETURNED') DEFAULT 'ISSUED',

    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),

    CHECK (due_date >= issue_date),
    CHECK (return_date IS NULL OR return_date >= issue_date)
);

INSERT INTO authors (author_name)
VALUES
('Robert C. Martin'),
('James Clear'),
('R.K. Narayan');

INSERT INTO books
(title, author_id, category, total_copies, available_copies)
VALUES
('Clean Code', 1, 'Programming', 5, 5),
('Atomic Habits', 2, 'Self Help', 3, 3),
('Malgudi Days', 3, 'Fiction', 4, 4);



START TRANSACTION;

UPDATE books
SET available_copies = available_copies - 1
WHERE book_id = 1
AND available_copies > 0;

-- Continue only if exactly one row was updated.

INSERT INTO transactions
(book_id, user_id, issue_date, due_date, status)
VALUES
(1, 1, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 14 DAY), 'ISSUED');

COMMIT;

START TRANSACTION;

UPDATE transactions
SET
    status = 'RETURNED',
    return_date = CURDATE()
WHERE transaction_id = 1
AND status = 'ISSUED';

-- Continue only if exactly one row was updated.

UPDATE books
SET available_copies = available_copies + 1
WHERE book_id = 1;

COMMIT;



SELECT *
FROM books
WHERE available_copies > 0;

SELECT
    t.transaction_id,
    u.name,
    b.title,
    t.issue_date,
    t.due_date,
    t.status
FROM transactions t
JOIN users u ON t.user_id = u.user_id
JOIN books b ON t.book_id = b.book_id
WHERE t.status = 'ISSUED';

SELECT
    u.name,
    b.title,
    t.issue_date,
    t.return_date,
    t.status
FROM transactions t
JOIN users u ON t.user_id = u.user_id
JOIN books b ON t.book_id = b.book_id
WHERE u.user_id = 1;

SELECT
    u.name,
    COUNT(t.transaction_id) AS total_issued,
    COALESCE(
        MAX(t.status),
        'NOT ISSUED'
    ) AS Status
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
GROUP BY u.user_id, u.name;


