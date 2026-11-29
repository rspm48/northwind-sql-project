/*******************************************************************************
  Tabla       : staging.territories
  Descripción : Staging de territorios con su region. Alimenta a dbo.DimTerritories.
*******************************************************************************/

CREATE TABLE [staging].[territories] (
    [TerritorySK]          INT           NOT NULL,  -- Llave sustituta del DW
    [TerritoryDescription] NVARCHAR (50) NOT NULL,  -- Nombre del territorio (ej. Boston)
    [RegionDescription]    NVARCHAR (50) NOT NULL   -- Nombre de la región (desnormalizado desde Region)
);
GO
