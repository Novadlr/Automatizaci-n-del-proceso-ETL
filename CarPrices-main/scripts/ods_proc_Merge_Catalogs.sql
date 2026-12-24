USE CarDW;

GO

DROP PROCEDURE IF EXISTS ods.proc_Merge_Catalogs

GO

CREATE PROCEDURE ods.proc_Merge_Catalogs AS 
-- =============================================
-- Author:      Herubiel Borbon
-- Create date: 2026-05-20
-- Database:    CarDW
-- Description: 
-- =============================================
-- Date         Author          Description  
-- ----------   --------------- ----------------
--
-- ----------   --------------- ----------------


BEGIN

    -- Insertamos defaults

    MERGE ods.Body AS t
    USING (
        SELECT 'NO DEFINIDO' AS Body
    ) AS s
    ON s.Body = t.Name
    WHEN NOT MATCHED
        THEN INSERT(Name)
            VALUES(s.Body)
    ;

    MERGE ods.Transmission AS t
    USING (
        SELECT 'NO DEFINIDO' AS Transmission
    ) AS s
    ON s.Transmission = t.Name
    WHEN NOT MATCHED
        THEN INSERT(Name)
            VALUES(s.Transmission)
    ;

    -- Insertamos las marcas
    MERGE ods.Make AS t
    USING (
        SELECT DISTINCT cp.Make
        FROM stg.CarPrices cp
    ) AS s
    ON s.Make = t.Name
    WHEN NOT MATCHED
        THEN INSERT(Name)
            VALUES(s.Make)
    ;

    MERGE ods.Body AS t
    USING (
        SELECT DISTINCT cp.Body
        FROM stg.CarPrices cp
    ) AS s
    ON s.Body = t.Name
    WHEN NOT MATCHED
        THEN INSERT(Name)
            VALUES(s.Body)
    ;

    MERGE ods.Transmission AS t
    USING (
        SELECT DISTINCT cp.Transmission
        FROM stg.CarPrices cp
    ) AS s
    ON s.Transmission = t.Name
    WHEN NOT MATCHED
        THEN INSERT(Name)
            VALUES(s.Transmission)
    ;

    MERGE ods.Car AS t
    USING (
        SELECT DISTINCT cp.Vin
        FROM stg.CarPrices cp
    ) AS s
    ON s.Vin = t.VIN
    WHEN NOT MATCHED
        THEN INSERT(VIN)
            VALUES(s.VIN)
    ;

    MERGE ods.Seller AS t
    USING (
        SELECT DISTINCT cp.Seller
        FROM stg.CarPrices cp
    ) AS s
    ON s.Seller = t.Name
    WHEN NOT MATCHED
        THEN INSERT(Name)
            VALUES(s.Seller)
    ;

END



