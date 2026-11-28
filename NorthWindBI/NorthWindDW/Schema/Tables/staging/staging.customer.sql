/* Tabla de paso del ETL para cambios de clientes (misma forma que DimCustomer, con la clave sustituta ya resuelta). */

CREATE TABLE [staging].[customer]
(
	[CustomerSK]   [int] NOT NULL,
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
