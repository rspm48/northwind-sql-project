/* Aplica a DimTerritories los cambios de los territorios que ya existían, tomados de staging.territories. */
CREATE PROCEDURE [dbo].[DW_MergeDimTerritories]
AS
BEGIN

	UPDATE dt
	SET [TerritoryDescription] = RTRIM(st.[TerritoryDescription])
	   ,[RegionDescription]    = RTRIM(st.[RegionDescription])
	FROM [dbo].[DimTerritories]        dt
	INNER JOIN [staging].[territories] st ON (dt.[TerritorySK] = st.[TerritorySK])
END
GO