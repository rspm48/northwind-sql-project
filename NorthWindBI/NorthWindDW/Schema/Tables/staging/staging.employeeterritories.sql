/*******************************************************************************
  Tabla       : staging.employeeterritories
  Descripción : Staging de la relacion empleado-territorio. Alimenta a dbo.DimEmployeeTerritories.
*******************************************************************************/

CREATE TABLE [staging].[employeeterritories]
(
	[EmployeeSK]  INT           NOT NULL,
    [TerritorySK] INT			NOT NULL
)
