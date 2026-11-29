/* Clientes nuevos o modificados entre dos versiones de fila. Alimenta el ETL de DimCustomer. Solo usa Customers (la demografía queda fuera del almacén). */
CREATE PROCEDURE [dbo].[GetCustomerChangesByRowVersion]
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
