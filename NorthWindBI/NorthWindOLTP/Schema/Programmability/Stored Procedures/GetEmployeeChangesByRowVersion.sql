/* Empleados nuevos o modificados entre dos versiones de fila. Alimenta el ETL de DimEmployee. Trae el nombre del jefe (ManagerName); los territorios van en su propia dimensión. */
CREATE PROCEDURE [dbo].[GetEmployeeChangesByRowVersion]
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
