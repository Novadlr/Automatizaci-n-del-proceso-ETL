USE CarDW;
GO

CREATE OR ALTER PROCEDURE stg.proc_DataCleaning
AS
-- =============================================
-- Author:      Herubiel Borbon
-- Create date: 2026-05-08
-- Database:    CarDW
-- Description: 
-- =============================================
-- Date         Author          Description  
-- ----------   --------------- ----------------
-- 
-- ----------   --------------- ----------------

BEGIN

    DECLARE @Name VARCHAR(100) = 'stg.proc_DataCleaning'

    PRINT 'Convertimos todo a mayusculas'
    -- Convertimos todo a mayusculas
    UPDATE stg.CarPrices
    SET make = UPPER(make)
       ,MODEL = UPPER(model)
       ,[trim] = UPPER([trim])
       ,body = UPPER(body)
       ,transmission = UPPER(transmission)
       ,vin = UPPER(vin)
       ,[state] = UPPER([state])
       ,color = UPPER(color)
       ,interior = UPPER(interior)
       ,seller = UPPER(seller)

    -- Regla: Si el año es null, blanco, cero o no numerico se elimina registro 
    PRINT 'Limpieza de campo year'

    UPDATE stg.CarPrices
    SET [status] = 'Error'
       ,comments = '"' + COALESCE([year], 'NULL') + '" ' + 'El valor de year no es numerico'
    WHERE ISNUMERIC([year]) = 0;

    -- Registrar errores en el log
    INSERT INTO Logs.ETLDataCleaningLog (EventSource, EventType, EventTypeDetail, FILENAME, MESSAGE)
        SELECT @Name AS EventSource
              ,'ERROR' AS EventType
              ,'' AS EventTypeDetail
              ,CP.FileName
              ,cp.comments
        FROM stg.CarPrices cp
        WHERE cp.status = 'Error'

    DELETE FROM stg.CarPrices
    WHERE ISNUMERIC([year]) = 0;

    DELETE FROM stg.CarPrices
    WHERE [year] IS NULL
        OR [year] = ''

    DELETE FROM stg.CarPrices
    WHERE CAST([year] AS INT) <= 0

    -- Regla: Si la condicion es no numerica se elimina
    DELETE FROM stg.CarPrices
    WHERE ISNUMERIC(condition) = 0
        AND NOT condition = '';

    -- Regla: Si la condicion es null o blanco se convierte en 0
    UPDATE stg.CarPrices
    SET condition = '0'
    WHERE condition IS NULL
        OR condition = ''

    -- Regla: Si el odometer es null, blanco, cero o no numerico se elimina registro 
    DELETE FROM stg.CarPrices
    WHERE ISNUMERIC(odometer) = 0;

    DELETE FROM stg.CarPrices
    WHERE odometer IS NULL
        OR odometer = ''

    DELETE FROM stg.CarPrices
    WHERE CAST(odometer AS INT) <= 0

    -- Regla: Si el market_value es null, blanco, cero o no numerico se elimina registro 
    DELETE FROM stg.CarPrices
    WHERE ISNUMERIC(MarketValue) = 0;

    DELETE FROM stg.CarPrices
    WHERE MarketValue IS NULL
        OR MarketValue = ''

    DELETE FROM stg.CarPrices
    WHERE CAST(MarketValue AS INT) <= 0

    -- Regla: Si el sellingprice es null, blanco, cero o no numerico se elimina registro 
    DELETE FROM stg.CarPrices
    WHERE ISNUMERIC(sellingprice) = 0;

    DELETE FROM stg.CarPrices
    WHERE sellingprice IS NULL
        OR sellingprice = ''

    DELETE FROM stg.CarPrices
    WHERE CAST(sellingprice AS INT) <= 0


    -- Extraemos la fecha y hora, offset y zona horaria
    UPDATE stg.CarPrices
    SET saledate2 = SUBSTRING(saledate, 5, 20)
       ,OFFSET = TRIM(SUBSTRING(saledate, 29, 5))
       ,[TimeZone] = TRIM(SUBSTRING(saledate, 36, 3))


    -- Marcamos registro con error en fecha
    UPDATE stg.CarPrices
    SET [status] = 'Error'
       ,comments = '"' + saledate + '" ' + 'No es una fecha valida'
    WHERE TRY_CAST(saledate2 AS DATETIME) IS NULL

     -- Registrar errores en el log
    INSERT INTO Logs.ETLDataCleaningLog (EventSource, EventType, EventTypeDetail, FILENAME, MESSAGE)
        SELECT @Name AS EventSource
              ,'ERROR' AS EventType
              ,'' AS EventTypeDetail
              ,CP.FileName
              ,cp.comments
        FROM stg.CarPrices cp
        WHERE cp.status = 'Error'

    -- Eliminamos registros con error de fecha
    DELETE FROM stg.CarPrices
    WHERE [status] = 'Error'


    -- Regla: Si Make es null, blanco se elimina registro 
    UPDATE stg.CarPrices
    SET [status] = 'Error'
       ,comments = 'La marca es nulla o vacia No es una fecha valida'
    WHERE Make IS NULL OR Make = ''

    -- Registrar errores en el log
    INSERT INTO Logs.ETLDataCleaningLog (EventSource, EventType, EventTypeDetail, FILENAME, MESSAGE)
        SELECT @Name AS EventSource
              ,'ERROR' AS EventType
              ,'' AS EventTypeDetail
              ,CP.FileName
              ,cp.comments
        FROM stg.CarPrices cp
        WHERE cp.status = 'Error'

    -- Eliminamos registros con error en marca
    DELETE FROM stg.CarPrices
    WHERE [status] = 'Error'


    -- Regla: Si vendedor es null o blanco se elimina registro 
    UPDATE stg.CarPrices
    SET [status] = 'Error'
       ,comments = 'El vendedor es nulla o vacia No es una fecha valida'
    WHERE Seller IS NULL OR Seller = ''

    -- Registrar errores en el log
    INSERT INTO Logs.ETLDataCleaningLog (EventSource, EventType, EventTypeDetail, FILENAME, MESSAGE)
        SELECT @Name AS EventSource
              ,'ERROR' AS EventType
              ,'' AS EventTypeDetail
              ,CP.FileName
              ,cp.comments
        FROM stg.CarPrices cp
        WHERE cp.status = 'Error'

    -- Eliminamos registros con error en marca
    DELETE FROM stg.CarPrices
    WHERE [status] = 'Error'

    -- Regla: Si Body es null o blanco actualizar el registro a NO DEFINIDO 

    UPDATE stg.CarPrices
    SET Body = 'NO DEFINIDO'
    WHERE Body = ''
        OR Body IS NULL
        OR LEN(Body) = 0


    -- Regla: Si Transmission es null o blanco actualizar el registro a NO DEFINIDO 

    UPDATE stg.CarPrices
    SET Body = 'NO DEFINIDO'
    WHERE Transmission = ''
        OR Transmission IS NULL
        OR LEN(Transmission) = 0


END