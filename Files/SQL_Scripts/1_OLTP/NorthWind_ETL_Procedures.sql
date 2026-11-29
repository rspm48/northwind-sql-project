/* Procedimientos de origen del ETL de NorthWind. Ejecutar en la base NorthWind (OLTP). Es seguro repetirlo. */
USE [NorthWind]
GO

/* Devuelve la versión de fila más reciente ya confirmada en la base. El ETL la usa como límite superior de cada carga. */
CREATE OR ALTER PROCEDURE [dbo].[GetDatabaseRowVersion]
AS
BEGIN
	SELECT DBTS = (CONVERT(BIGINT, MIN_ACTIVE_ROWVERSION()) - 1);
END
GO

/* Clientes nuevos o modificados entre dos versiones de fila. Alimenta el ETL de DimCustomer. Solo usa Customers (la demografía queda fuera del almacén). */
CREATE OR ALTER PROCEDURE [dbo].[GetCustomerChangesByRowVersion]
(
	@startRow BIGINT
	,@endRow  BIGINT
)
AS
BEGIN
	SELECT c.[CustomerID]
	      ,c.[CompanyName]
	      ,c.[ContactName]
	      ,c.[ContactTitle]
	      ,c.[Address]
	      ,c.[City]
	      ,c.[Region]
	      ,c.[PostalCode]
	      ,c.[Country]
	      ,c.[Phone]
	      ,c.[Fax]
	FROM [dbo].[Customers] c
	WHERE c.[rowversion] > CONVERT(ROWVERSION, @startRow) AND c.[rowversion] <= CONVERT(ROWVERSION, @endRow);
END
GO

/* Empleados nuevos o modificados entre dos versiones de fila. Alimenta el ETL de DimEmployee. Trae el nombre del jefe (ManagerName); los territorios van en su propia dimensión. */
CREATE OR ALTER PROCEDURE [dbo].[GetEmployeeChangesByRowVersion]
(
	@startRow BIGINT
	,@endRow  BIGINT
)
AS
BEGIN
	SELECT e.[EmployeeID]
	      ,e.[LastName]
	      ,e.[FirstName]
	      ,e.[Title]
	      ,e.[TitleOfCourtesy]
	      ,e.[BirthDate]
	      ,e.[HireDate]
	      ,e.[Address]
	      ,e.[City]
	      ,e.[Region]
	      ,e.[PostalCode]
	      ,e.[Country]
	      ,e.[HomePhone]
	      ,e.[Extension]
	      ,e.[ReportsTo]
	      ,CONVERT(NVARCHAR(31), m.[FirstName] + N' ' + m.[LastName]) AS [ManagerName]
	FROM [dbo].[Employees] e
	LEFT JOIN [dbo].[Employees] m ON (e.[ReportsTo] = m.[EmployeeID])
	WHERE (e.[rowversion] > CONVERT(ROWVERSION, @startRow) AND e.[rowversion] <= CONVERT(ROWVERSION, @endRow))
	   OR (m.[rowversion] > CONVERT(ROWVERSION, @startRow) AND m.[rowversion] <= CONVERT(ROWVERSION, @endRow));
END
GO

/* Productos nuevos o modificados entre dos versiones de fila. Alimenta el ETL de DimProduct, con la categoría y el proveedor ya incluidos. */
CREATE OR ALTER PROCEDURE [dbo].[GetProductChangesByRowVersion]
(
	@startRow BIGINT
	,@endRow  BIGINT
)
AS
BEGIN
	SELECT p.[ProductID]
	      ,p.[ProductName]
	      ,s.[CompanyName] AS [SupplierName]
	      ,c.[CategoryName]
	      ,p.[QuantityPerUnit]
	      ,CONVERT(DECIMAL(10, 2), p.[UnitPrice]) AS [ListPrice]
	      ,p.[UnitsInStock]
	      ,p.[UnitsOnOrder]
	      ,p.[ReorderLevel]
	      ,p.[Discontinued]
	FROM [dbo].[Products] p
	INNER JOIN [dbo].[Suppliers]  s ON (p.[SupplierID] = s.[SupplierID])
	INNER JOIN [dbo].[Categories] c ON (p.[CategoryID] = c.[CategoryID])
	WHERE (p.[rowversion] > CONVERT(ROWVERSION, @startRow) AND p.[rowversion] <= CONVERT(ROWVERSION, @endRow))
	   OR (s.[rowversion] > CONVERT(ROWVERSION, @startRow) AND s.[rowversion] <= CONVERT(ROWVERSION, @endRow))
	   OR (c.[rowversion] > CONVERT(ROWVERSION, @startRow) AND c.[rowversion] <= CONVERT(ROWVERSION, @endRow));
END
GO

/* Transportistas nuevos o modificados entre dos versiones de fila. Alimenta el ETL de DimShipper. */
CREATE OR ALTER PROCEDURE [dbo].[GetShipperChangesByRowVersion]
(
	@startRow BIGINT
	,@endRow  BIGINT
)
AS
BEGIN
	SELECT sh.[ShipperID]
	      ,sh.[CompanyName]
	      ,sh.[Phone]
	FROM [dbo].[Shippers] sh
	WHERE sh.[rowversion] > CONVERT(ROWVERSION, @startRow) AND sh.[rowversion] <= CONVERT(ROWVERSION, @endRow);
END
GO

/* Territorios nuevos o modificados entre dos versiones de fila, con la descripción de su región. Alimenta el ETL de DimTerritories. */
CREATE OR ALTER PROCEDURE [dbo].[GetTerritoriesChangesByRowVersion]
(
	@startRow BIGINT
	,@endRow  BIGINT
)
AS
BEGIN
	SELECT t.[TerritoryID]
	      ,RTRIM(t.[TerritoryDescription]) AS [TerritoryDescription]
	      ,RTRIM(r.[RegionDescription])    AS [RegionDescription]
	FROM [dbo].[Territories] t
	INNER JOIN [dbo].[Region] r ON (t.[RegionID] = r.[RegionID])
	WHERE (t.[rowversion] > CONVERT(ROWVERSION, @startRow) AND t.[rowversion] <= CONVERT(ROWVERSION, @endRow))
	   OR (r.[rowversion] > CONVERT(ROWVERSION, @startRow) AND r.[rowversion] <= CONVERT(ROWVERSION, @endRow));
END
GO

/* Asignaciones empleado-territorio. Devuelve todas las asignaciones de cada empleado que tenga alguna fila nueva o modificada, para que el merge pueda sincronizar el conjunto completo. Una asignación borrada en el origen no cambia ninguna versión de fila, así que no se detecta por sí sola. */
CREATE OR ALTER PROCEDURE [dbo].[GetEmployeeTerritoriesChangesByRowVersion]
(
	@startRow BIGINT
	,@endRow  BIGINT
)
AS
BEGIN
	SELECT et.[EmployeeID]
	      ,et.[TerritoryID]
	FROM [dbo].[EmployeeTerritories] et
	WHERE et.[EmployeeID] IN (SELECT x.[EmployeeID]
	                          FROM [dbo].[EmployeeTerritories] x
	                          WHERE x.[rowversion] > CONVERT(ROWVERSION, @startRow) AND x.[rowversion] <= CONVERT(ROWVERSION, @endRow));
END
GO

/* Líneas de pedido nuevas o modificadas entre dos versiones de fila. Alimenta el ETL de FactOrders. Las fechas salen como DateKey (AAAAMMDD, 0 si no hay fecha) y los importes ya calculados. */
CREATE OR ALTER PROCEDURE [dbo].[GetOrdersChangesByRowVersion]
(
	@startRow BIGINT
	,@endRow  BIGINT
)
AS
BEGIN
	SELECT od.[OrderID]
	      ,od.[ProductID]
	      ,o.[CustomerID]
	      ,o.[EmployeeID]
	      ,o.[ShipVia] AS [ShipperID]
	      ,ISNULL(YEAR(o.[OrderDate]) * 10000 + MONTH(o.[OrderDate]) * 100 + DAY(o.[OrderDate]), 0) AS [OrderDateKey]
	      ,ISNULL(YEAR(o.[RequiredDate]) * 10000 + MONTH(o.[RequiredDate]) * 100 + DAY(o.[RequiredDate]), 0) AS [RequiredDateKey]
	      ,ISNULL(YEAR(o.[ShippedDate]) * 10000 + MONTH(o.[ShippedDate]) * 100 + DAY(o.[ShippedDate]), 0) AS [ShippedDateKey]
	      ,od.[Quantity]
	      ,CONVERT(DECIMAL(10, 2), od.[UnitPrice]) AS [UnitPrice]
	      ,CONVERT(DECIMAL(4, 2),  od.[Discount])  AS [Discount]
	      ,CONVERT(DECIMAL(12, 2), od.[Quantity] * od.[UnitPrice])                         AS [GrossAmount]
	      ,CONVERT(DECIMAL(12, 2), od.[Quantity] * od.[UnitPrice] * od.[Discount])         AS [DiscountAmount]
	      ,CONVERT(DECIMAL(12, 2), od.[Quantity] * od.[UnitPrice] * (1 - od.[Discount]))   AS [NetAmount]
	FROM [dbo].[OrderDetails] od
	INNER JOIN [dbo].[Orders] o ON (od.[OrderID] = o.[OrderID])
	WHERE (od.[rowversion] > CONVERT(ROWVERSION, @startRow) AND od.[rowversion] <= CONVERT(ROWVERSION, @endRow))
	   OR (o.[rowversion] > CONVERT(ROWVERSION, @startRow) AND o.[rowversion] <= CONVERT(ROWVERSION, @endRow));
END
GO
