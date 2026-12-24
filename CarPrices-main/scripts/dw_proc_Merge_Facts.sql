USE CarDW;

GO

DROP PROCEDURE IF EXISTS dw.proc_Merge_Facts;

GO

CREATE PROCEDURE dw.proc_Merge_Facts
AS
-- =============================================
-- Author:      Herubiel Borbon
-- Create date: 2026-05-22
-- Database:    CarDW
-- Description: 
-- =============================================
-- Date         Author          Description  
-- ----------   --------------- ----------------
--
-- ----------   --------------- ----------------

BEGIN

    MERGE dw.FactCarSales AS t
    USING (
        SELECT s.SalesKey
              ,s.year
              ,s.MakeKey
              ,s.BodyKey
              ,s.TransmissionKey
              ,s.Car_Key
              ,s.Condition
              ,s.Odometer
              ,s.SellerKey
              ,s.MarketValue
              ,s.SellingPrice
              ,s.SellingPrice - s.MarketValue AS PriceDelta
              ,s.SaleDateKey
              ,s.SaleCount
              ,s.InsertedAt
              ,s.UpdatedAt
        FROM ods.Sales s

    ) AS s
    ON s.SalesKey = t.FactCarSalesId
    WHEN NOT MATCHED
        THEN INSERT(FactCarSalesId
                   ,MakeKey
                   ,BodyKey
                   ,TransmissionKey
                   ,CarKey
                   ,SellerKey
                   ,SaleDateKey
                   ,Odometer
                   ,MarketValue
                   ,SellingPrice
                   ,PriceDelta
                   ,CarSalesCount)
            VALUES(s.SalesKey
                  ,s.MakeKey
                  ,s.BodyKey
                  ,s.TransmissionKey
                  ,s.Car_Key
                  ,s.SellerKey
                  ,s.SaleDateKey
                  ,s.Odometer
                  ,s.MarketValue
                  ,s.SellingPrice
                  ,s.PriceDelta
                  ,s.SaleCount);
END