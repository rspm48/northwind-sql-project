/* Líneas de pedido nuevas o modificadas entre dos versiones de fila. Alimenta el ETL de FactOrders. Las fechas salen como DateKey (AAAAMMDD, 0 si no hay fecha) y los importes ya calculados. */
CREATE PROCEDURE [dbo].[GetOrdersChangesByRowVersion]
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
