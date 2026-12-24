-- Crear la base de datos
CREATE DATABASE CarDW;
GO

USE CarDW;

GO

-- Crear los esquemas
CREATE SCHEMA Logs;
GO

CREATE SCHEMA stg;
GO

CREATE SCHEMA ods;
GO

CREATE SCHEMA dw;

GO

DROP TABLE IF EXISTS Logs.ETLLog;

GO

CREATE TABLE Logs.ETLLog (
    LogId BIGINT IDENTITY (1, 1) NOT NULL
        CONSTRAINT [PK_ETLLog] PRIMARY KEY
   ,EventTime DATETIME2 NOT NULL
        CONSTRAINT [DF_ETLLog_EventTime] DEFAULT (SYSDATETIME())
   ,EventType VARCHAR(20) NOT NULL -- INFO, WARN, ERROR
   ,ProjectName VARCHAR(200) NOT NULL -- Nombre del projecto
   ,ProcessName VARCHAR(200) NOT NULL -- Nombre del proceso ETL
   ,TaskName VARCHAR(200) NOT NULL -- Nombre de la tarea
   ,Message VARCHAR(MAX) NOT NULL -- Descripción del evento
   ,AdditionalInfo VARCHAR(500) NULL -- Datos opcionales (archivo, tabla, etc.)
)

GO

DROP TABLE IF EXISTS Logs.ETLDataCleaningLog;

GO

-- Create a log table for tracking the issues in the CSV
CREATE TABLE Logs.ETLDataCleaningLog (
    LogId BIGINT IDENTITY (1, 1)
        CONSTRAINT PK_ETLDataCleaningLog PRIMARY KEY
   ,EventTime DATETIME2
        CONSTRAINT DF_ETLDataCleaningLog_EventTime DEFAULT SYSDATETIME()
   ,EventSource VARCHAR(255) -- e.g., 'proc_DataCleaning'
   ,EventType VARCHAR(50)  -- INFO, WARNING, ERROR
   ,EventTypeDetail VARCHAR(255) -- e.g., 'Validation', 'Transformation', 'Load'
   ,FileName VARCHAR(255)
   ,Message VARCHAR(1000)
   ,AdditionalInfo VARCHAR(1000) -- JSON or XML for any additional structured information
)

GO

DROP TABLE IF EXISTS stg.FilesToProcess;

GO

CREATE TABLE stg.FilesToProcess (
    FileId BIGINT IDENTITY (1, 1) 
        CONSTRAINT [PK_FilesToProcess] PRIMARY KEY
   ,[FileName] VARCHAR(300) NOT NULL    -- Nombre del archivo
   ,FullPath VARCHAR(1000) NOT NULL     -- Ruta completa
   ,FileType VARCHAR(10) NOT NULL       -- CSV, XML, JSON
   ,FileSizeBytes BIGINT NULL           -- Tamaño del archivo
   ,DetectedAt DATETIME2 NOT NULL 
        CONSTRAINT [DF_FilesToProcess_DetectedAt] DEFAULT (SYSDATETIME())
   ,ProcessStatus VARCHAR(20) NOT NULL 
     CONSTRAINT [DF_FilesToProcess_ProcessStatus]  DEFAULT 'PENDING' -- PENDING, PROCESSING, SUCCESS, FAILED
   ,ProcessedAt DATETIME2 NULL
   ,ErrorMessage VARCHAR(MAX) NULL
);
GO

DROP TABLE IF EXISTS stg.CarPrices;

GO

CREATE TABLE stg.CarPrices (
    [Year] VARCHAR(100)
   ,Make VARCHAR(100)
   ,Model VARCHAR(100)
   ,[Trim] VARCHAR(100)
   ,Body VARCHAR(100)
   ,Transmission VARCHAR(100)
   ,Vin VARCHAR(100)
   ,[State] VARCHAR(100)
   ,Condition VARCHAR(100)
   ,Odometer VARCHAR(100)
   ,Color VARCHAR(100)
   ,Interior VARCHAR(100)
   ,Seller VARCHAR(150)
   ,MarketValue VARCHAR(100)
   ,SellingPrice VARCHAR(100)
   ,SaleDate VARCHAR(100)
   ,SaleDate2 VARCHAR(100)
   ,Offset VARCHAR(100)
   ,TimeZone VARCHAR(100)
   ,[FileName] NVARCHAR(100)
   ,[Status] VARCHAR(100)
   ,Comments VARCHAR(500)
);
GO

-- TRUNCATE TABLE ods.Make

-- Tablas de ODS
DROP TABLE IF EXISTS ods.Make;

GO

CREATE TABLE ods.Make (
    MakeKey INT NOT NULL IDENTITY (1, 1)
    CONSTRAINT [PK_Make] PRIMARY KEY
   ,[Name] VARCHAR(100) NOT NULL
   ,InsertedAt DATETIME NOT NULL
    CONSTRAINT [DF_Make_InsertedAt] DEFAULT (GETDATE())
   ,UpdatedAt DATETIME NOT NULL
    CONSTRAINT [DF_Make_UpdatedAt] DEFAULT (GETDATE())
)

GO

CREATE UNIQUE NONCLUSTERED INDEX [IUX_Make_Name]
ON ods.Make (
[Name] ASC
)
GO

DROP TABLE IF EXISTS ods.Body;

GO

CREATE TABLE ods.Body (
    BodyKey INT NOT NULL IDENTITY (1, 1)
    CONSTRAINT [PK_Body] PRIMARY KEY
   ,[Name] VARCHAR(100) NOT NULL
   ,InsertedAt DATETIME NOT NULL
    CONSTRAINT [DF_Body_InsertedAt] DEFAULT (GETDATE())
   ,UpdatedAt DATETIME NOT NULL
    CONSTRAINT [DF_Body_UpdatedAt] DEFAULT (GETDATE())
)

GO

CREATE UNIQUE NONCLUSTERED INDEX [IUX_Body_Name]
ON ods.Body (
[Name] ASC
)

GO

DROP TABLE IF EXISTS ods.Transmission;

GO

CREATE TABLE ods.Transmission (
    TransmissionKey INT NOT NULL IDENTITY (1, 1)
    CONSTRAINT [PK_Transmission] PRIMARY KEY
   ,[Name] VARCHAR(100) NOT NULL
   ,InsertedAt DATETIME NOT NULL
    CONSTRAINT [DF_Transmission_InsertedAt] DEFAULT (GETDATE())
   ,UpdatedAt DATETIME NOT NULL
    CONSTRAINT [DF_Transmission_UpdatedAt] DEFAULT (GETDATE())
)

GO

CREATE UNIQUE NONCLUSTERED INDEX [IUX_Transmission_Name]
ON ods.Transmission (
[Name] ASC
)

GO

DROP TABLE IF EXISTS ods.Car;

GO

CREATE TABLE ods.Car (
    CarKey BIGINT IDENTITY(1,1) NOT NULL
        CONSTRAINT [PK_Car] PRIMARY KEY
    , VIN VARCHAR(100)
    ,InsertedAt DATETIME NOT NULL
    CONSTRAINT [DF_Car_InsertedAt] DEFAULT (GETDATE())
   ,UpdatedAt DATETIME NOT NULL
    CONSTRAINT [DF_Car_UpdatedAt] DEFAULT (GETDATE())
)

GO

CREATE UNIQUE NONCLUSTERED INDEX [IXU_Car_VIN]
ON ods.Car (
	VIN ASC
)
GO

DROP TABLE IF EXISTS ods.Seller;

GO

CREATE TABLE ods.Seller (
    SellerKey INT NOT NULL IDENTITY (1, 1)
        CONSTRAINT [PK_Seller] PRIMARY KEY
   ,[Name] VARCHAR(100) NOT NULL
   ,InsertedAt DATETIME NOT NULL
    CONSTRAINT [DF_Seller_InsertedAt] DEFAULT (GETDATE())
   ,UpdatedAt DATETIME NOT NULL
    CONSTRAINT [DF_Seller_UpdatedAt] DEFAULT (GETDATE())
)

GO

CREATE UNIQUE NONCLUSTERED INDEX [IUX_Seller_Name]
ON ods.Seller (
[Name] ASC
)

GO

DROP TABLE IF EXISTS ods.Dates

GO

CREATE TABLE ods.Dates (
    DateKey BIGINT NOT NULL
        CONSTRAINT [PK_Dates] PRIMARY KEY (DateKey)
   , DayDate DATE NOT NULL
   ,[DayOfWeek] TINYINT NOT NULL -- 1=Lunes, 7=Domingo
   ,[DayName] VARCHAR(20) -- Ej: 'Lunes'
   ,IsWorkingDay BIT NOT NULL
   ,CalendarYear SMALLINT NOT NULL
   ,CalendarMonthOfYear TINYINT NOT NULL
   ,CalendarDayOfMonth TINYINT NOT NULL
   ,CalendarMonthName VARCHAR(20) -- Ej: 'Enero'
   ,CalendarWeek INT NOT NULL
   ,CalendarQuarter INT NOT NULL
);


DROP TABLE IF EXISTS ods.Sales

GO

CREATE TABLE ods.Sales (
    SalesKey BIGINT NOT NULL IDENTITY (1, 1)
        CONSTRAINT [PK_Sales] PRIMARY KEY
   ,[year] INT
   ,MakeKey INT
    -- ,model VARCHAR(100)
    -- ,[trim] VARCHAR(100)
    -- ,body VARCHAR(100)
   ,BodyKey INT
   ,TransmissionKey INT
   ,Car_Key BIGINT
   -- vin VARCHAR(100)
    -- ,[state] VARCHAR(100)
   ,Condition INT
   ,Odometer INT
    --,color VARCHAR(100)
    --,interior VARCHAR(100)
   ,SellerKey INT
   ,MarketValue DECIMAL(18, 2)
   ,SellingPrice DECIMAL(18, 2)
   ,SaleDateKey BIGINT
   ,SaleCount INT
   ,InsertedAt DATETIME NOT NULL
    CONSTRAINT [DF_Sales_InsertedAt] DEFAULT (GETDATE())
   ,UpdatedAt DATETIME NOT NULL
    CONSTRAINT [DF_Sales_UpdatedAt] DEFAULT (GETDATE())
);


   -- Relationships
   ALTER TABLE ods.Sales ADD
       CONSTRAINT FK_Sales_Make
       FOREIGN KEY (MakeKey) REFERENCES ods.Make (MakeKey),

       CONSTRAINT FK_Sales_Body
       FOREIGN KEY (BodyKey) REFERENCES ods.Body (BodyKey),

       CONSTRAINT FK_Sales_Transmission
       FOREIGN KEY (TransmissionKey) REFERENCES ods.Transmission (TransmissionKey),

       CONSTRAINT FK_Sales_Seller
       FOREIGN KEY (SellerKey) REFERENCES ods.Seller (SellerKey),

       CONSTRAINT FK_Sales_Dates
       FOREIGN KEY (SaleDateKey) REFERENCES ods.Dates (DateKey)


-- Tablas de DW
DROP TABLE IF EXISTS dw.DimMake;

GO

CREATE TABLE dw.DimMake (
    MakeKey INT NOT NULL
        CONSTRAINT [PK_DimMake] PRIMARY KEY
   ,MakeName VARCHAR(100) NOT NULL
)

GO

CREATE UNIQUE NONCLUSTERED INDEX [IUX_DimMake_MakeName]
ON dw.DimMake (
    MakeName ASC
)
GO

DROP TABLE IF EXISTS dw.DimBody;

GO

CREATE TABLE dw.DimBody (
    BodyKey INT NOT NULL
        CONSTRAINT [PK_DimBody] PRIMARY KEY
   ,BodyName VARCHAR(100) NOT NULL
)

GO

CREATE UNIQUE NONCLUSTERED INDEX [IUX_DimBody_BodyName]
ON dw.DimBody (
    BodyName ASC
)

GO

DROP TABLE IF EXISTS dw.DimSeller;

GO

CREATE TABLE dw.DimSeller (
    SellerKey INT NOT NULL
        CONSTRAINT [PK_DimSeller] PRIMARY KEY
   ,SellerName VARCHAR(150)
);

GO

CREATE UNIQUE NONCLUSTERED INDEX [IUX_DimSeller_SellerName]
ON dw.DimSeller (
    SellerName ASC
)

GO

DROP TABLE IF EXISTS dw.DimTransmission;

GO

CREATE TABLE dw.DimTransmission (
    TransmissionKey INT NOT NULL
        CONSTRAINT [PK_DimTransmission] PRIMARY KEY
   ,Transmission VARCHAR(100)
);

GO

CREATE UNIQUE NONCLUSTERED INDEX [IUX_DimTransmission_Transmission]
ON dw.DimTransmission (
    Transmission ASC
)

GO

DROP TABLE IF EXISTS dw.DimDate

GO

CREATE TABLE dw.DimDate (
    DateKey BIGINT NOT NULL
        CONSTRAINT [PK_DimDates] PRIMARY KEY (DateKey)
   , DayDate DATE NOT NULL
   ,[DayOfWeek] TINYINT NOT NULL -- 1=Lunes, 7=Domingo
   ,[DayName] VARCHAR(20) -- Ej: 'Lunes'
   ,IsWorkingDay BIT NOT NULL
   ,CalendarYear SMALLINT NOT NULL
   ,CalendarMonthOfYear TINYINT NOT NULL
   ,CalendarDayOfMonth TINYINT NOT NULL
   ,CalendarMonthName VARCHAR(20) -- Ej: 'Enero'
   ,CalendarWeek INT NOT NULL
   ,CalendarQuarter INT NOT NULL
);


DROP TABLE IF EXISTS dw.FactCarSales;

GO

CREATE TABLE dw.FactCarSales (
    FactCarSalesId BIGINT NOT NULL
        CONSTRAINT [PK_FactCarSales] PRIMARY KEY
    -- Foreign Keys
    ,MakeKey INT NOT NULL
   ,BodyKey INT NOT NULL
   ,TransmissionKey INT NULL
   ,CarKey INT NOT NULL
   ,SellerKey INT NULL
   ,SaleDateKey BIGINT NOT NULL

    -- Measures
   ,Odometer INT NULL
   ,MarketValue DECIMAL(18, 2) NULL
   ,SellingPrice DECIMAL(18, 2) NULL
   ,PriceDelta DECIMAL(18, 2) NULL
   ,CarSalesCount INT NOT NULL
);


   -- Relationships
   ALTER TABLE dw.FactCarSales ADD
       CONSTRAINT FK_FactCarSales_DimMake
       FOREIGN KEY (MakeKey) REFERENCES dw.DimMake (MakeKey),

       CONSTRAINT FK_FactCarSales_DimBody
       FOREIGN KEY (BodyKey) REFERENCES dw.DimBody (BodyKey),

       CONSTRAINT FK_FactCarSales_DimTransmission
       FOREIGN KEY (TransmissionKey) REFERENCES dw.DimTransmission (TransmissionKey),

       CONSTRAINT FK_FactCarSales_DimSeller
       FOREIGN KEY (SellerKey) REFERENCES dw.DimSeller (SellerKey),

       CONSTRAINT FK_FactCarSales_DimDate
       FOREIGN KEY (SaleDateKey) REFERENCES dw.DimDate (DateKey)

