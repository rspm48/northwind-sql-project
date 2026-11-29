/* Asignaciones empleado-territorio. Devuelve todas las asignaciones de cada empleado que tenga alguna fila nueva o modificada, para que el merge pueda sincronizar el conjunto completo. Una asignación borrada en el origen no cambia ninguna versión de fila, así que no se detecta por sí sola. */
CREATE PROCEDURE [dbo].[GetEmployeeTerritoriesChangesByRowVersion]
(
	@startRow BIGINT
	,@endRow  BIGINT
)
AS
BEGIN
	SELECT et.[EmployeeID]
	      ,et.[TerritoryID]
	FROM [dbo].[EmployeeTerritories] et
	WHERE et.[EmployeeID] IN (SELECT x.[EmployeeID]
	                          FROM [dbo].[EmployeeTerritories] x
	                          WHERE x.[rowversion] > CONVERT(ROWVERSION, @startRow) AND x.[rowversion] <= CONVERT(ROWVERSION, @endRow));
END
GO
