# Digital Library Management System

A MySQL database project for managing a small digital library. The database stores author, book, and user information, tracks book issues and returns, and includes queries for checking availability and reviewing borrowing activity.

## Project Files

- `digital_library.sql` — creates the database and tables, inserts sample records, demonstrates issue/return updates, and runs the reporting queries.
- `README.md` — project overview and instructions for setting up and running the SQL script.

## Database Schema

The SQL script creates a database named `library` and defines four tables.

### 1. `authors`

Stores author information.

| Column | Description |
|---|---|
| `author_id` | Primary key; auto-incrementing author ID |
| `author_name` | Author's name; required |

### 2. `books`

Stores the library's book catalogue and copy counts.

| Column | Description |
|---|---|
| `book_id` | Primary key; auto-incrementing book ID |
| `title` | Book title; required |
| `author_id` | Author ID associated with the book |
| `category` | Book category |
| `total_copies` | Total number of copies; must be zero or greater |
| `available_copies` | Number of available copies; must be between zero and `total_copies` |

The `author_id` column associates a book with an author in the sample data. **Note:** the current SQL script does not declare a foreign-key constraint on `books.author_id`.

### 3. `users`

Stores people registered with the library.

| Column | Description |
|---|---|
| `user_id` | Primary key; auto-incrementing user ID |
| `name` | User's name; required |
| `email` | Email address; unique when provided |
| `phone` | Phone number |
| `registration_date` | Registration date; defaults to the current date |

### 4. `transactions`

Stores book issue and return records.

| Column | Description |
|---|---|
| `transaction_id` | Primary key; auto-incrementing transaction ID |
| `book_id` | Book being borrowed; foreign key referencing `books.book_id` |
| `user_id` | Borrowing user; foreign key referencing `users.user_id` |
| `issue_date` | Date the book was issued; required |
| `due_date` | Due date; required and cannot be earlier than the issue date |
| `return_date` | Date the book was returned; empty until returned |
| `status` | `ISSUED` or `RETURNED`; defaults to `ISSUED` |

The transaction table has foreign-key relationships to both `books` and `users`. Its check constraints validate the due date and return date.

## Database Relationships

- One author can be associated with multiple books through `books.author_id` (the current script uses this association but does not enforce it with a foreign key).
- A book can appear in multiple transaction records over time.
- A user can have multiple transaction records.
- Each transaction references one book and one user through foreign keys.

## Requirements

- MySQL Server (MySQL 8.0 or a compatible version)
- MySQL Workbench or another MySQL client (optional, but useful for running and viewing the script)

Download MySQL from the official website: https://dev.mysql.com/downloads/installer/

Choose the installer that matches your operating system and system architecture.

## How to Run `digital_library.sql`

### Option 1: MySQL Workbench

1. Install and start MySQL Server.
2. Open MySQL Workbench and connect to your local MySQL server.
3. Open `digital_library.sql` using **File → Open SQL Script**.
4. Execute the script. It creates and selects the `library` database, creates the tables, inserts sample data, performs the example updates, and runs the SELECT queries.
5. Review the result grids for the queries at the end of the script.

### Option 2: MySQL command line

1. Open a terminal or command prompt.
2. Change to the directory containing `digital_library.sql`, or provide the full path to the file.
3. Log in to MySQL:

   ```bash
   mysql -u root -p
   ```

4. Run the SQL file from your system shell:

   ```bash
   mysql -u root -p < digital_library.sql
   ```

   Enter your MySQL password when prompted. The script itself creates the `library` database and selects it.

5. To connect and inspect the database afterwards:

   ```bash
   mysql -u root -p
   ```

   Then run:

   ```sql
   USE library;
   SHOW TABLES;
   SELECT * FROM authors;
   SELECT * FROM books;
   SELECT * FROM users;
   SELECT * FROM transactions;
   ```

**Important:** The script uses `CREATE DATABASE library` and `CREATE TABLE` statements without `IF NOT EXISTS`. If you have already run it, running it again may produce “database already exists” or “table already exists” errors. Use a fresh database, or intentionally remove the existing `library` database before rerunning the script if you do not need its data.

## Sample Data

The script inserts three authors:

- Robert C. Martin
- James Clear
- R.K. Narayan

It inserts three books:

- *Clean Code* — Programming
- *Atomic Habits* — Self Help
- *Malgudi Days* — Fiction

It also inserts three sample library users. The issue example creates a transaction for book ID `1` and user ID `1`.

## Transactions and Updates Included

### Issuing a book

The script starts a transaction, decreases the available copy count for book ID `1` only when at least one copy is available, inserts an `ISSUED` transaction with a due date 14 days after the issue date, and commits the changes.

The SQL comment says to continue only if exactly one book row was updated. The script does not itself check the affected-row count or conditionally stop the insert.

### Returning a book

The script starts another transaction, changes transaction ID `1` to `RETURNED`, records the current date as the return date, increases the available copy count for book ID `1`, and commits the changes.

The SQL comment says to continue only if exactly one transaction row was updated. The script does not itself check the affected-row count or conditionally stop the book-copy update.

## Queries Included

The final section of `digital_library.sql` contains three SELECT query blocks:

1. **Available books** — selects all columns for books where `available_copies` is greater than zero.
2. **Currently issued books** — joins `transactions` to `users` and `books` to show the transaction ID, user name, book title, issue date, due date, and status for transactions whose status is `ISSUED`.
3. **Borrowing history for one user** — joins `transactions` to `users` and `books` and displays the book title, issue date, return date, and status for user ID `1`.
4. **User transaction summary** — uses a `LEFT JOIN` from `users` to `transactions` and groups by user to show each user's transaction count and a status value. `COALESCE` displays `NOT ISSUED` when the aggregate status is `NULL`.

Across these query blocks, the script contains five JOIN operations: four `JOIN` clauses in the two transaction-detail queries and one `LEFT JOIN` in the user summary.

## Notes

- Run the script in the order written because the transaction table depends on the `books` and `users` tables.
- The sample issue and return operations use fixed IDs (`book_id = 1`, `user_id = 1`, and `transaction_id = 1`); these examples assume the sample data is inserted as shown.
- The SQL file currently has four tables and three final SELECT query blocks. The five JOIN operations are within those query blocks, not five separate JOIN query statements.


