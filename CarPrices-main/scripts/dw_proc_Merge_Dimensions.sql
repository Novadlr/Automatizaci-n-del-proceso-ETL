USE CarDW;

GO

DROP PROCEDURE IF EXISTS dw.proc_Merge_Dimensions;

GO

CREATE PROCEDURE dw.proc_Merge_Dimensions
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

    MERGE dw.DimMake AS t
    USING (
        SELECT m.MakeKey
              ,m.Name AS MakeName
        FROM ods.Make m
    ) AS s
    ON s.MakeKey = t.MakeKey
    WHEN NOT MATCHED
        THEN INSERT(MakeKey
                   ,MakeName)
            VALUES(s.MakeKey
                  ,s.MakeName);

    MERGE dw.DimBody AS t
    USING (
        SELECT b.BodyKey
              ,b.Name AS BodyName
        FROM ods.Body b
    ) AS s
    ON s.BodyKey = t.BodyKey
    WHEN NOT MATCHED
        THEN INSERT(BodyKey
                   ,BodyName)
            VALUES(s.BodyKey
                  ,s.BodyName);

    MERGE dw.DimTransmission AS t
    USING (
        SELECT t.TransmissionKey
              ,t.Name AS Transmission
        FROM ods.Transmission t
    ) AS s
    ON s.TransmissionKey = t.TransmissionKey
    WHEN NOT MATCHED
        THEN INSERT(TransmissionKey
                   ,Transmission)
            VALUES(s.TransmissionKey
                  ,s.Transmission);

    MERGE dw.DimSeller AS t
    USING (
        SELECT s.SellerKey
              ,s.Name AS SellerName
        FROM ods.Seller s
    ) AS s
    ON s.SellerKey = t.SellerKey
    WHEN NOT MATCHED
        THEN INSERT(SellerKey
                   ,SellerName)
            VALUES(s.SellerKey
                  ,s.SellerName);

    MERGE dw.DimDate AS t
    USING (
        SELECT d.DateKey
              ,d.DayDate
              ,d.DayOfWeek
              ,d.DayName
              ,d.IsWorkingDay
              ,d.CalendarYear
              ,d.CalendarMonthOfYear
              ,d.CalendarDayOfMonth
              ,d.CalendarMonthName
              ,d.CalendarWeek
              ,d.CalendarQuarter
        FROM ODS.Dates d
    ) AS s
    ON s.DateKey = t.DateKey
    WHEN NOT MATCHED
        THEN INSERT(DateKey
                   ,DayDate
                   ,DayOfWeek
                   ,DayName
                   ,IsWorkingDay
                   ,CalendarYear
                   ,CalendarMonthOfYear
                   ,CalendarDayOfMonth
                   ,CalendarMonthName
                   ,CalendarWeek
                   ,CalendarQuarter)
            VALUES(s.DateKey
                  ,s.DayDate
                  ,s.DayOfWeek
                  ,s.DayName
                  ,s.IsWorkingDay
                  ,s.CalendarYear
                  ,s.CalendarMonthOfYear
                  ,s.CalendarDayOfMonth
                  ,s.CalendarMonthName
                  ,s.CalendarWeek
                  ,s.CalendarQuarter);

END