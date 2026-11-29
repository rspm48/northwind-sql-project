/* Tabla de paso del ETL para las líneas de pedido modificadas (misma forma que FactOrders). */
CREATE TABLE [staging].[orders]
(
	[OrderID]         [int] NOT NULL,
	[ProductID]       [int] NOT NULL,
	[OrderDateKey]    [int] NOT NULL,
	[RequiredDateKey] [int] NOT NULL,
	[ShippedDateKey]  [int] NOT NULL,
	[CustomerSK]      [int] NULL,
	[EmployeeSK]      [int] NULL,
	[ShipperSK]       [int] NULL,
	[ProductSK]       [int] NOT NULL,
	[Quantity]        [smallint] NOT NULL,
	[UnitPrice]       [decimal](10, 2) NOT NULL,
	[Discount]        [decimal](4, 2) NOT NULL,
	[GrossAmount]     [decimal](12, 2) NOT NULL,
	[DiscountAmount]  [decimal](12, 2) NOT NULL,
	[NetAmount]       [decimal](12, 2) NOT NULL
);
GO
