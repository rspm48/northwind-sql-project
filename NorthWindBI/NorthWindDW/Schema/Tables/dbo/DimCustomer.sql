/*
  Tabla: dbo.DimCustomer (dimensión de clientes)
  Propósito: describe los datos de contacto y ubicación de cada cliente,
             para analizar las ventas por cliente, ciudad o país sin hacer uniones.
  Responsable: Persona 2
  Origen: NorthWindOLTP.dbo.Customers
  Claves: CustomerSK es la clave sustituta (autonumérica) y CustomerID es la clave del origen.
  Decisión: CustomerCustomerDemo y CustomerDemographics se dejan fuera, porque un cliente
            puede tener varias demografías (relación muchos a muchos) y CustomerSK dejaría
            de ser único por fila, duplicando las ventas en la tabla.
*/
CREATE TABLE [dbo].[DimCustomer]
(
	[CustomerSK]   [int] IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimCustomer PRIMARY KEY,
	[CustomerID]   [nchar](5) NOT NULL,
	[CompanyName]  [nvarchar](40) NOT NULL,
	[ContactName]  [nvarchar](30) NULL,
	[ContactTitle] [nvarchar](30) NULL,
	[Address]      [nvarchar](60) NULL,
	[City]         [nvarchar](15) NULL,
	[Region]       [nvarchar](15) NULL,
	[PostalCode]   [nvarchar](10) NULL,
	[Country]      [nvarchar](15) NULL,
	[Phone]        [nvarchar](24) NULL,
	[Fax]           [nvarchar](24) NULL
);
GO
