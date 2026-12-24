USE CarDW;

GO

DROP PROCEDURE IF EXISTS ods.proc_PopulateDates;

GO

CREATE PROCEDURE ods.proc_PopulateDates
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
    SET NOCOUNT ON;

    DECLARE @StartDate DATE = '2010-01-01';
    DECLARE @EndDate DATE;

    DECLARE @CurrentDate DATE;
    DECLARE @IdFecha INT = 1;

    SET @EndDate = DATEADD(YEAR, 2, GETDATE())

    SELECT @CurrentDate = MAX(d.DayDate)
    FROM ods.Dates d


    IF (@CurrentDate IS NULL)
    BEGIN
        SET @CurrentDate = @StartDate
    END
    ELSE
    BEGIN
        SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate)
    END

    WHILE @CurrentDate < @EndDate
    BEGIN
        INSERT INTO ods.Dates (DateKey, DayDate, DAYOFWEEK, DAYNAME, IsWorkingDay, CalendarYear, CalendarMonthOfYear, CalendarDayOfMonth, CalendarMonthName, CalendarWeek, CalendarQuarter)
            SELECT CONVERT(INT, FORMAT(@CurrentDate, 'yyyyMMdd')) AS DateKey
                  ,@CurrentDate AS DayDate
                  ,DATEPART(WEEKDAY, @CurrentDate) AS DayOfWeek
                  ,DATENAME(WEEKDAY, @CurrentDate) AS DayName
                  ,CASE
                       WHEN DATEPART(WEEKDAY, @CurrentDate) BETWEEN 2 AND 6
                           THEN 1
                       ELSE 0
                   END AS IsWorkingDay
                  ,YEAR(@CurrentDate) AS CalendarYear
                  ,MONTH(@CurrentDate) AS CalendarMonthOfYear
                  ,DAY(@CurrentDate) AS CalendarDayOfMonth
                  ,DATENAME(MONTH, @CurrentDate) AS CalendarMonthName
                  ,CAST(YEAR(@CurrentDate) AS VARCHAR) + CAST(DATEPART(WEEK, @CurrentDate) AS VARCHAR) AS CalendarWeek
                  ,CAST(YEAR(@CurrentDate) AS VARCHAR) + CAST(DATEPART(QUARTER, @CurrentDate) AS VARCHAR) AS CalendarQuarter
            ;

        SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
        SET @IdFecha = @IdFecha + 1;
    END;
END

GO
