/* Aplica a DimEmployee los cambios de los empleados que ya existían, tomados de staging.employee. */
CREATE PROCEDURE [dbo].[DW_MergeDimEmployee]
AS
BEGIN

	UPDATE de
	SET [FirstName]       = se.[FirstName]
	   ,[LastName]        = se.[LastName]
	   ,[Title]           = se.[Title]
	   ,[TitleOfCourtesy] = se.[TitleOfCourtesy]
	   ,[BirthDate]       = se.[BirthDate]
	   ,[HireDate]        = se.[HireDate]
	   ,[Address]         = se.[Address]
	   ,[City]            = se.[City]
	   ,[Region]          = se.[Region]
	   ,[PostalCode]      = se.[PostalCode]
	   ,[Country]         = se.[Country]
	   ,[HomePhone]       = se.[HomePhone]
	   ,[Extension]       = se.[Extension]
	   ,[ReportsTo]       = se.[ReportsTo]
	   ,[ManagerName]     = se.[ManagerName]
	FROM [dbo].[DimEmployee]        de
	INNER JOIN [staging].[employee] se ON (de.[EmployeeSK] = se.[EmployeeSK])
END
GO
