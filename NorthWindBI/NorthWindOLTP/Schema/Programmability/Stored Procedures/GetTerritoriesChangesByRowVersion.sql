/* Territorios nuevos o modificados entre dos versiones de fila, con la descripción de su región. Alimenta el ETL de DimTerritories. */
CREATE PROCEDURE [dbo].[GetTerritoriesChangesByRowVersion]
(
	@startRow BIGINT
	,@endRow  BIGINT
)
AS
BEGIN
	SELECT t.[TerritoryID]
	      ,RTRIM(t.[TerritoryDescription]) AS [TerritoryDescription]
	      ,RTRIM(r.[RegionDescription])    AS [RegionDescription]
	FROM [dbo].[Territories] t
	INNER JOIN [dbo].[Region] r ON (t.[RegionID] = r.[RegionID])
	WHERE (t.[rowversion] > CONVERT(ROWVERSION, @startRow) AND t.[rowversion] <= CONVERT(ROWVERSION, @endRow))
	   OR (r.[rowversion] > CONVERT(ROWVERSION, @startRow) AND r.[rowversion] <= CONVERT(ROWVERSION, @endRow));
END
GO
