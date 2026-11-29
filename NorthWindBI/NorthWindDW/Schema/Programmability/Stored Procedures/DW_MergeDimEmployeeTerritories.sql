/* Sincroniza DimEmployeeTerritories con staging.employeeterritories:
   agrega las asignaciones nuevas y elimina las que ya no existen
   para los empleados que vinieron en la carga. */
CREATE PROCEDURE [dbo].[DW_MergeDimEmployeeTerritories]
AS
BEGIN

	-- Asignaciones nuevas
	INSERT INTO [dbo].[DimEmployeeTerritories] ([EmployeeSK], [TerritorySK])
	SELECT DISTINCT s.[EmployeeSK], s.[TerritorySK]
	FROM [staging].[employeeterritories] s
	WHERE NOT EXISTS (SELECT 1
	                  FROM [dbo].[DimEmployeeTerritories] b
	                  WHERE b.[EmployeeSK]  = s.[EmployeeSK]
	                    AND b.[TerritorySK] = s.[TerritorySK])

	-- Asignaciones que ya no existen en el origen
	DELETE b
	FROM [dbo].[DimEmployeeTerritories] b
	WHERE b.[EmployeeSK] IN (SELECT [EmployeeSK] FROM [staging].[employeeterritories])
	  AND NOT EXISTS (SELECT 1
	                  FROM [staging].[employeeterritories] s
	                  WHERE s.[EmployeeSK]  = b.[EmployeeSK]
	                    AND s.[TerritorySK] = b.[TerritorySK])
END
GO