USE [Sepidar01-change-angel];
GO

-- قبل از تغییر - ببین الان چه قیمتی دارن
SELECT
    i.[ItemID],
    i.[Code],
    i.[Title],
    i.[Description],
    sp.[DefaultPrice]
FROM       [POS].[Item]          i
INNER JOIN [POS].[ItemSalePrice] sp ON sp.[ItemRef] = i.[ItemID]
WHERE
    i.[Code] = '01830005'
    OR
    i.[Description] = '01830005';

-- تغییر قیمت
UPDATE [POS].[ItemSalePrice]
SET    [DefaultPrice] = 32750000  -- قیمت جدید رو اینجا بذار
WHERE  [ItemRef] = (SELECT [ItemID] FROM [POS].[Item] WHERE [Code] = '01830005');

-- بعد از تغییر - چک کن دکانت‌ها آپدیت شدن
SELECT
    i.[ItemID],
    i.[Code],
    i.[Title],
    i.[Description],
    sp.[DefaultPrice]
FROM       [POS].[Item]          i
INNER JOIN [POS].[ItemSalePrice] sp ON sp.[ItemRef] = i.[ItemID]
WHERE
    i.[Code] = '01830005'
    OR
    i.[Description] = '01830005';