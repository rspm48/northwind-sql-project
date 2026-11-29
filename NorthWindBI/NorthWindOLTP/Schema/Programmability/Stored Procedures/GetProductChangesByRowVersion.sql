/* Productos nuevos o modificados entre dos versiones de fila. Alimenta el ETL de DimProduct, con la categoría y el proveedor ya incluidos. */
CREATE PROCEDURE [dbo].[GetProductChangesByRowVersion]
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
