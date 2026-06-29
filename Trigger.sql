USE [Sepidar01-change-angel];
GO

CREATE OR ALTER TRIGGER [POS].[trg_ItemSalePrice_UpdateDecantPrices]
ON [POS].[ItemSalePrice]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF TRIGGER_NESTLEVEL() > 1
        RETURN;

    IF NOT UPDATE(DefaultPrice)
        RETURN;

    BEGIN TRY

        ;WITH ChangedMainProducts AS
        (
            SELECT
                mainItem.[ItemID]                           AS MainItemID,
                mainItem.[Code]                             AS MainCode,
                mainItem.[Title]                            AS MainTitle,
                ins.[DefaultPrice]                          AS NewMainPrice,
                dbo.GetVolumeFromTitle(mainItem.[Title])    AS MainVolumeML
            FROM inserted ins
            INNER JOIN deleted del
                ON ins.[ItemRef] = del.[ItemRef]
            INNER JOIN [POS].[Item] mainItem
                ON mainItem.[ItemID] = ins.[ItemRef]
            WHERE
                ins.[DefaultPrice] <> del.[DefaultPrice]
                AND dbo.GetVolumeFromTitle(mainItem.[Title]) IS NOT NULL
                AND dbo.GetVolumeFromTitle(mainItem.[Title]) > 0
        ),

        DecantNewPrices AS
        (
            SELECT
                decantItem.[ItemID]                                     AS DecantItemID,
                dbo.GetVolumeFromTitle(decantItem.[Title])              AS DecantVolumeML,

                -- =============================================
                -- ** فرمول قیمت **
                -- PricePerMl = NewMainPrice / MainVolumeML
                --
                -- ضریب سود بر اساس حجم دکانت:
                --   3ml  → × 1.20
                --   5ml  → × 1.15
                --   10ml → × 1.10
                --   20ml → × 1.05
                --   بقیه → × 1.00
                --
                -- گرد کردن به نزدیک‌ترین 50,000
                -- =============================================

                -- مرحله ۱: قیمت خام بر اساس حجم و ضریب
                CAST(
                    (cmp.NewMainPrice / cmp.MainVolumeML)
                    *
                    dbo.GetVolumeFromTitle(decantItem.[Title])
                    *
                    -- ضریب سود بر اساس حجم
                    CASE dbo.GetVolumeFromTitle(decantItem.[Title])
                        WHEN 3  THEN 1.20
                        WHEN 5  THEN 1.15
                        WHEN 10 THEN 1.10
                        WHEN 20 THEN 1.05
                        ELSE         1.00  -- حجم‌های دیگه بدون ضریب
                    END
                AS DECIMAL(18, 2))                                      AS RawPrice

            FROM [POS].[Item]           decantItem
            INNER JOIN ChangedMainProducts cmp
                ON decantItem.[Description] = cmp.[MainCode]
            WHERE
                dbo.GetVolumeFromTitle(decantItem.[Title]) IS NOT NULL
                AND dbo.GetVolumeFromTitle(decantItem.[Title]) > 0
        ),

        -- مرحله ۲: گرد کردن به نزدیک‌ترین 50,000
        DecantRoundedPrices AS
        (
            SELECT
                DecantItemID,
                -- ROUND(x / 50000, 0) * 50000
                CAST(
                    ROUND(RawPrice / 50000.0, 0) * 50000
                AS DECIMAL(18, 2))                                      AS CalculatedNewPrice
            FROM DecantNewPrices
        )

        UPDATE sp
        SET    sp.[DefaultPrice] = drp.CalculatedNewPrice
        FROM   [POS].[ItemSalePrice]    sp
        INNER JOIN DecantRoundedPrices  drp
            ON sp.[ItemRef] = drp.DecantItemID
        WHERE
            sp.[DefaultPrice] <> drp.CalculatedNewPrice;

    END TRY
    BEGIN CATCH

        DECLARE @ErrorMessage  NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT            = ERROR_SEVERITY();
        DECLARE @ErrorState    INT            = ERROR_STATE();
        DECLARE @ErrorLine     INT            = ERROR_LINE();

        RAISERROR(
            N'Trigger trg_ItemSalePrice_UpdateDecantPrices - Line %d: %s',
            @ErrorSeverity,
            @ErrorState,
            @ErrorLine,
            @ErrorMessage
        );

    END CATCH;

END;
GO