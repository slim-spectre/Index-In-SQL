CREATE DATABASE SHOP;
USE SHOP;

CREATE TABLE Orders(
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATETIME NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL,
    Status NVARCHAR(20) NOT NULL,
    ShippingAddress NVARCHAR(255) DEFAULT 'Some standard address str.,123'
);

SET NOCOUNT ON;
DECLARE @i INT = 0;

WHILE @i < 50000
BEGIN
    INSERT INTO Orders (CustomerID, OrderDate, TotalAmount, Status)
    VALUES (
        FLOOR(RAND() * 1000) + 1, -- 1000 різних клієнтів
        DATEADD(DAY, -FLOOR(RAND() * 365), GETDATE()), -- Випадкова дата за останній рік
        CAST(RAND() * 5000 AS DECIMAL(10,2)), -- Сума від 0 до 5000
        CASE FLOOR(RAND() * 4)
            WHEN 0 THEN 'New'
            WHEN 1 THEN 'Processing'
            WHEN 2 THEN 'Shipped'
            WHEN 3 THEN 'Delivered'
        END
    );
    SET @i = @i + 1;
END
SET NOCOUNT OFF;
PRINT 'Дані успішно згенеровано!';

SET STATISTICS IO ON;

SELECT * FROM Orders
WHERE OrderID = 25000
-- logical reads 2
-- тут використовувався clustered index
SELECT * FROM Orders WHERE CustomerID = 42;
-- logical reads 487
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID ON Orders(CustomerID);
-- після індексу 79 logical reads
-- почав працювати швидше у 25 РАЗІВ !!!
SELECT OrderDate, TotalAmount
FROM Orders
WHERE CustomerID = 42;
DROP INDEX IX_Orders_CustomerID ON Orders;
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID_Covering
ON Orders(CustomerID)
INCLUDE (OrderDate, TotalAmount);
CREATE NONCLUSTERED INDEX IX_Orders_Date_Status
ON Orders(OrderDate, Status);
--Чому ми не створюємо індекси на кожну колонку?
--тому що при кожному insert,delete базі доведеться не тільки оновлювать таблицю а ще й 20-30 індексів а це уповільнює запис
--ну і це займає велике місце на диску
