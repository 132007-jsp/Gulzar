CREATE TABLE Authors (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL
);

CREATE TABLE Categories (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL
);

CREATE TABLE Books (
    id INT IDENTITY(1,1) PRIMARY KEY,
    title NVARCHAR(200) NOT NULL,
    author_id INT NOT NULL,
    category_id INT NOT NULL,
    price DECIMAL(10,2),
    FOREIGN KEY (author_id) REFERENCES Authors(id),
    FOREIGN KEY (category_id) REFERENCES Categories(id)
);

CREATE TABLE Customers (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    email NVARCHAR(100) NOT NULL
);

CREATE TABLE Reservations (
    id INT IDENTITY(1,1) PRIMARY KEY,
    book_id INT NOT NULL,
    customer_id INT NOT NULL,
    reservation_date DATETIME DEFAULT GETDATE(),
    return_due_date DATETIME,
    returned_date DATETIME,
    FOREIGN KEY (book_id) REFERENCES Books(id),
    FOREIGN KEY (customer_id) REFERENCES Customers(id)
);

CREATE TABLE ChangeLogs (
    id INT IDENTITY(1,1) PRIMARY KEY,
    table_name NVARCHAR(50),
    record_id INT,
    change_type NVARCHAR(50),
    change_date DATETIME DEFAULT GETDATE()
);

SELECT name FROM sys.tables;

INSERT INTO Authors (name)
VALUES ('George Orwell'), ('J.K. Rowling'),
       ('Agatha Christie');

INSERT INTO Categories (name)
VALUES ('Fiction'), ('Fantasy'), ('Mystery');

INSERT INTO Books (title, author_id, category_id, price)
VALUES ('1984', 1, 1, 15.99),
       ('Harry Potter', 2, 2, 25.99),
       ('Animal Farm', 1, 1, 12.99),
       ('Murder on the Orient Express', 3, 3, 19.99);

INSERT INTO Customers (name, email)
VALUES ('Ali', 'ali@example.com'),
       ('Aysel', 'aysel@example.com'),
       ('Murad', 'murad@example.com');

INSERT INTO Reservations (book_id, customer_id, return_due_date)
VALUES (1, 1, DATEADD(DAY, 14, GETDATE())),
       (2, 2, DATEADD(DAY, 14, GETDATE())),
       (3, 1, DATEADD(DAY, 14, GETDATE()));

INSERT INTO ChangeLogs (table_name, record_id, change_type)
VALUES ('Books', 1, 'INSERT'),
       ('Customers', 1, 'INSERT');

SELECT * FROM Books;
SELECT * FROM Customers;
SELECT * FROM Reservations;

CREATE UNIQUE INDEX IX_Customers_Email
ON Customers(email);

CREATE INDEX IX_Books_Title
ON Books(title);

CREATE INDEX IX_Reservations_Customer
ON Reservations(customer_id);

SELECT name, is_unique
FROM sys.indexes
WHERE name LIKE 'IX_%';

UPDATE Books
SET price = 17.99
WHERE id = 1;

DELETE FROM Reservations
WHERE id = 3;

TRUNCATE TABLE ChangeLogs;

SELECT * FROM Books;
SELECT * FROM Reservations;
SELECT * FROM ChangeLogs;

SELECT COUNT(*) AS total_books,
       SUM(price) AS total_price,
       AVG(price) AS average_price
FROM Books;

SELECT category_id, COUNT(*) AS book_count
FROM Books
GROUP BY category_id
ORDER BY book_count DESC;

SELECT * FROM Books
ORDER BY title ASC
OFFSET 0 ROWS FETCH NEXT 2 ROWS ONLY;

SELECT b.title, a.name AS author
FROM Books b
INNER JOIN Authors a ON b.author_id = a.id;

SELECT b.title, a.name AS author,
       c.name AS category
FROM Books b
JOIN Authors a ON b.author_id = a.id
JOIN Categories c ON b.category_id = c.id;

EXEC('CREATE VIEW BookDetails AS
SELECT b.title, a.name AS author,
       c.name AS category
FROM Books b
JOIN Authors a ON b.author_id = a.id
JOIN Categories c ON b.category_id = c.id');

SELECT * FROM BookDetails;

EXEC('CREATE PROCEDURE GetAllBooks
AS
BEGIN
    SELECT * FROM Books;
END');

EXEC GetAllBooks;

EXEC('CREATE FUNCTION GetBookCount()
RETURNS INT
AS
BEGIN
    RETURN (SELECT COUNT(*) FROM Books);
END');

SELECT dbo.GetBookCount() AS TotalBooks;

EXEC('CREATE TRIGGER BookUpdateTrigger
ON Books
AFTER UPDATE
AS
BEGIN
    INSERT INTO ChangeLogs
        (table_name, record_id, change_type)
    SELECT ''Books'', id, ''UPDATE''
    FROM inserted;
END');

UPDATE Books
SET price = 18.99
WHERE id = 1;

SELECT * FROM ChangeLogs;

BEGIN TRANSACTION;

UPDATE Books
SET price = 20.99
WHERE id = 1;

COMMIT TRANSACTION;

SELECT * FROM Books;
