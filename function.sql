USE [Sepidar01-change-angel];
GO

-- تابع استخراج حجم از عنوان محصول
CREATE OR ALTER FUNCTION dbo.GetVolumeFromTitle (@Title NVARCHAR(500))
RETURNS DECIMAL(10, 2)
AS
BEGIN
    DECLARE @EndPos INT, @StartPos INT, @NumStr NVARCHAR(20), @WorkStr NVARCHAR(500);
    IF @Title IS NULL RETURN NULL;

    SET @WorkStr = UPPER(REPLACE(REPLACE(@Title, ' ML', 'ML'), '  ', ' '));
    SET @EndPos = CHARINDEX('ML', @WorkStr);
    IF @EndPos = 0 RETURN NULL;

    SET @StartPos = @EndPos - 1;
    WHILE @StartPos > 0 AND SUBSTRING(@WorkStr, @StartPos, 1) LIKE '[0-9.]'
        SET @StartPos = @StartPos - 1;

    SET @NumStr = SUBSTRING(@WorkStr, @StartPos + 1, @EndPos - (@StartPos + 1));
    RETURN CAST(@NumStr AS DECIMAL(10, 2));
END;
GO

-- تابع گرد کردن به ۵۰ هزار
CREATE OR ALTER FUNCTION dbo.roundTo50k (@Amount DECIMAL(18,2))
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN ROUND(@Amount / 50000, 0) * 50000;
END;
GO