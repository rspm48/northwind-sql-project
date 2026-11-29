/* Aplica a FactOrders los cambios de las líneas de pedido que ya existían, tomados de staging.orders. */
CREATE PROCEDURE [dbo].[DW_MergeFactOrders]
AS
BEGIN

	UPDATE fo
	SET [OrderDateKey]    = so.[OrderDateKey]
	   ,[RequiredDateKey] = so.[RequiredDateKey]
	   ,[ShippedDateKey]  = so.[ShippedDateKey]
	   ,[CustomerSK]      = so.[CustomerSK]
	   ,[EmployeeSK]      = so.[EmployeeSK]
	   ,[ShipperSK]       = so.[ShipperSK]
	   ,[ProductSK]       = so.[ProductSK]
	   ,[Quantity]        = so.[Quantity]
	   ,[UnitPrice]       = so.[UnitPrice]
	   ,[Discount]        = so.[Discount]
	   ,[GrossAmount]     = so.[GrossAmount]
	   ,[DiscountAmount]  = so.[DiscountAmount]
	   ,[NetAmount]       = so.[NetAmount]
	FROM [dbo].[FactOrders]       fo
	INNER JOIN [staging].[orders] so ON (fo.[OrderID] = so.[OrderID] AND fo.[ProductID] = so.[ProductID])
END
GO
