/*******************************************************************************
  Tabla       : dbo.DimTerritories
  Origen      : NorthWind.dbo.Territories + NorthWind.dbo.Region
  Descripción : Dimensión geográfica de territorios de venta. Cada fila es un
                territorio e incluye la región a la que pertenece.

  ------------------------------------------------------------------------------
  DESNORMALIZACIÓN APLICADA
  ------------------------------------------------------------------------------
  - Territories y Region se unen en una sola tabla: RegionDescription se copia
    en cada territorio. Así se evita el JOIN Territories -> Region (que sería
    un modelo copo de nieve).
  - TerritoryDescription y RegionDescription pasan de NCHAR(50) a
    NVARCHAR(50)
*/
CREATE TABLE [dbo].[DimTerritories] (
    [TerritorySK]         INT           IDENTITY (1, 1) NOT NULL CONSTRAINT PK_DimTerritories PRIMARY KEY,  -- Llave sustituta del DW
    [TerritoryID]          NVARCHAR (20) NOT NULL,                  -- Llave de negocio (Territories.TerritoryID)
    [TerritoryDescription] NVARCHAR (50) NOT NULL,                  -- Nombre del territorio (ej. Boston)
    [RegionDescription]    NVARCHAR (50) NOT NULL                   -- Nombre de la región (desnormalizado desde Region)
);
GO