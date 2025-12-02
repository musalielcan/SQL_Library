-- 2.Library database-i qurursunuz
CREATE DATABASE LibraryDB
USE LibraryDB
----------------------------------------------------------------------------------------------------------------------
-- Authors
--  - Id
--  - Name
--  - Surname
CREATE TABLE Authors(
Id INT PRIMARY KEY IDENTITY,
Name NVARCHAR(100),
Surname NVARCHAR(100)
)
----------------------------------------------------------------------------------------------------------------------
-- Books
--  - Id
--  - AuthorId
--  - Name - max 100, min 2
--  - PageCount - min 10
CREATE TABLE Books(
Id INT PRIMARY KEY IDENTITY,
AuthorId INT,
Name VARCHAR(100) NOT NULL CHECK(LEN(Name) >= 2),
PageCount INT CHECK(PageCount >= 10),

FOREIGN KEY (AuthorId) REFERENCES Authors(Id)
)
----------------------------------------------------------------------------------------------------------------------
-- Books ve Authors table-lariniz olsun (one to many realtion) 
--  Id,Name,PageCount ve AuthorFullName columnlarinin valuelarini qaytaran bir VIEW yaradin
CREATE VIEW VW_BookAuthors
AS
SELECT 
    b.Id,
    b.Name,
    b.PageCount,
    (a.Name + ' ' + a.Surname) AS AuthorFullName
FROM Books b
JOIN Authors a ON b.AuthorId = a.Id;
----------------------------------------------------------------------------------------------------------------------
-- Gonderilmis axtaris deyirene gore hemin axtaris deyeri Boook.name ve ya Author.Name olan Book-lari
--  Id,Name,PageCount,AuthorFullName columnlari seklinde gosteren procedure yazin
CREATE PROCEDURE SP_SearchBooks
    @Search NVARCHAR(100)
AS
BEGIN
    SELECT 
        b.Id,
        b.Name,
        b.PageCount,
        (a.Name + ' ' + a.Surname) AS AuthorFullName
    FROM Books b
    JOIN Authors a ON b.AuthorId = a.Id
    WHERE b.Name LIKE '%' + @Search + '%'
       OR a.Name LIKE '%' + @Search + '%';
END;
----------------------------
-- test
EXEC SP_SearchBooks 'Eyyub';
EXEC SP_SearchBooks 'Fesiller';
----------------------------------------------------------------------------------------------------------------------
-- Bir Function yaradin.MinPageCount parametri qebul etsin.Default deyeri 10 olsun;
-- PageCount gonderilmis deyerden boyuk olan kitablarin sayini qaytarsin.
CREATE FUNCTION FN_GetBooksCount(@MinPageCount INT = 10)
RETURNS INT
AS
BEGIN
DECLARE @Count INT
SELECT @Count=COUNT(*) FROM Books WHERE PageCount>@MinPageCount
RETURN @Count
END;
--------------------------------------------
-- test
SELECT dbo.FN_GetBooksCount(15);
----------------------------------------------------------------------------------------------------------------------
-- DeletedBooks table yaradin
-- - Id 
-- - AuthorId
-- - Name
-- - PageCount
CREATE TABLE DeletedBooks (
    Id INT,
    AuthorId INT,
    Name VARCHAR(100),
    PageCount INT,
);
----------------------------------------------------------------------------------------------------------------------
-- trigger yaradirsiz.
-- Books tablesindən kitab silinən zaman silinmiş kitab deleted books tablesinə düşsün
-- Birinci dbdesigner-de sturukturu qurub onun seklini atirsiniz sonra queryler
CREATE TRIGGER TR_BookDeleted
ON Books
AFTER DELETE
AS
BEGIN
    INSERT INTO DeletedBooks (Id, AuthorId, Name, PageCount)
    SELECT Id, AuthorId, Name, PageCount
    FROM deleted;
END;
-------------------------------
-- test
DELETE FROM Books WHERE Id = 3;

-------------------------------
SELECT * FROM Books;
SELECT * FROM Authors;
SELECT * FROM DeletedBooks;