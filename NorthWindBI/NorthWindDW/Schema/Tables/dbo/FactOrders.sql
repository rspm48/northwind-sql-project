/*
  Tabla: dbo.FactOrders (tabla de hechos de ventas)
  Propósito: una fila por línea de pedido, con las medidas de la venta y las claves
             de las dimensiones de fecha, cliente, empleado, transportista y producto.
  Origen: NorthWindOLTP.dbo.OrderDetails y Orders.
  Clave primaria: (OrderID, ProductID).
  Medidas: GrossAmount = Quantity * UnitPrice; DiscountAmount = GrossAmount * Discount;
           NetAmount = GrossAmount - DiscountAmount.
  Decisiones: Freight no se incluye porque es del pedido completo y se sumaría varias veces
              al repetirse en cada línea. DateKey 0 = fecha desconocida o pedido no enviado.
  Responsable: Rosario Scarlett Prado Mendoza
*/
CREATE TABLE [dbo].[FactOrders]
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
	[NetAmount]       [decimal](12, 2) NOT NULL,
	CONSTRAINT PK_FactOrders PRIMARY KEY ([OrderID], [ProductID]),
	CONSTRAINT FK_FactOrders_DimDate_Order    FOREIGN KEY ([OrderDateKey])    REFERENCES [dbo].[DimDate]([DateKey]),
	CONSTRAINT FK_FactOrders_DimDate_Required FOREIGN KEY ([RequiredDateKey]) REFERENCES [dbo].[DimDate]([DateKey]),
	CONSTRAINT FK_FactOrders_DimDate_Shipped  FOREIGN KEY ([ShippedDateKey])  REFERENCES [dbo].[DimDate]([DateKey]),
	CONSTRAINT FK_FactOrders_DimCustomer      FOREIGN KEY ([CustomerSK])      REFERENCES [dbo].[DimCustomer]([CustomerSK]),
	CONSTRAINT FK_FactOrders_DimEmployee      FOREIGN KEY ([EmployeeSK])      REFERENCES [dbo].[DimEmployee]([EmployeeSK]),
	CONSTRAINT FK_FactOrders_DimShipper       FOREIGN KEY ([ShipperSK])       REFERENCES [dbo].[DimShipper]([ShipperSK]),
	CONSTRAINT FK_FactOrders_DimProduct       FOREIGN KEY ([ProductSK])       REFERENCES [dbo].[DimProduct]([ProductSK])
);
GO
