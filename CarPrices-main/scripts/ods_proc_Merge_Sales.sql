USE CarDW;

GO

DROP PROCEDURE IF EXISTS ods.proc_Merge_Sales;

GO

CREATE PROCEDURE ods.proc_Merge_Sales AS
-- =============================================
-- Author:      Herubiel Borbon
-- Create date: 2026-05-21
-- Database:    CarDW
-- Description: 
-- =============================================
-- Date         Author          Description  
-- ----------   --------------- ----------------
--
-- ----------   --------------- ----------------


BEGIN

    MERGE ods.Sales AS t
    USING (


        SELECT cp.Year
               --,cp.Make
              ,m.MakeKey
               --,cp.Model
               --,cp.Trim
               --,cp.Body
              ,b.BodyKey
               -- ,cp.Transmission
              ,t.TransmissionKey
               -- ,cp.Vin
              ,c.CarKey
               -- ,cp.State
              ,cp.Condition
              ,cp.Odometer
               --,cp.Color
               --,cp.Interior
               --,cp.Seller
              ,s.SellerKey
              ,cp.MarketValue
              ,cp.SellingPrice
               --,cp.SaleDate
               --,cp.SaleDate2
              ,CONVERT(INT, FORMAT(TODATETIMEOFFSET(SaleDate2, SUBSTRING([Offset], 1, 3) + ':' + SUBSTRING([Offset], 4, 2)), 'yyyyMMdd')) AS FechaId
        --,f.FechaId
        --,cp.Offset
        --,cp.TimeZone
        --,cp.FileName
        --,cp.Status
        --,cp.Comments
        FROM stg.CarPrices cp
            INNER JOIN ods.Make m
                ON cp.Make = m.Name
            INNER JOIN ods.Body b
                ON cp.Body = b.Name
            INNER JOIN ODS.Transmission t
                ON cp.Transmission = t.Name
            INNER JOIN ods.Car c
                ON cp.vin = c.VIN
            INNER JOIN ods.Seller s
                ON cp.Seller = s.Name

    ) AS s
    ON s.FechaId = t.SaleDateKey
        AND s.SellerKey = t.SellerKey
        AND s.CarKey = t.Car_Key
    WHEN NOT MATCHED
        THEN INSERT(year
                   ,MakeKey
                   ,BodyKey
                   ,TransmissionKey
                   ,Car_Key
                   ,Condition
                   ,Odometer
                   ,SellerKey
                   ,MarketValue
                   ,SellingPrice
                   ,SaleDateKey
                   ,SaleCount)
            VALUES(s.Year
                  ,s.MakeKey
                  ,s.BodyKey
                  ,s.TransmissionKey
                  ,s.CarKey
                  ,s.Condition
                  ,s.Odometer
                  ,s.SellerKey
                  ,s.MakeKey
                  ,s.SellingPrice
                  ,s.FechaId
                  ,1);

END