/*******************************************************************************
  Tabla       : dbo.DimEmployeeTerritories
  Origen      : NorthWind.dbo.EmployeeTerritories
  Descripción : Tabla puente que resuelve la relación MUCHOS A MUCHOS entre
                empleados y territorios. No se puede desnormalizar dentro de
                DimEmployee porque un empleado atiende varios territorios.

  ------------------------------------------------------------------------------
  CAMBIOS RESPECTO AL OLTP
  ------------------------------------------------------------------------------
  - Usa llaves sustitutas (EmployeeSK, TerritorySK) en lugar de las llaves de
    negocio (EmployeeID, TerritoryID).
  - El PK es CLUSTERED (en el OLTP era NONCLUSTERED / HEAP).
  - Se excluye rowversion.

  ------------------------------------------------------------------------------
  RELACIONES
  ------------------------------------------------------------------------------
  - EmployeeSK  -> DimEmployee.EmployeeSK
  - TerritorySK -> DimTerritories.TerritorySK
*******************************************************************************/
CREATE TABLE [dbo].[DimEmployeeTerritories] (
    [EmployeeSK]  INT NOT NULL,   -- Empleado (FK a DimEmployee)
    [TerritorySK] INT NOT NULL,   -- Territorio (FK a DimTerritories)
    CONSTRAINT [PK_DimEmployeeTerritories] PRIMARY KEY CLUSTERED ([EmployeeSK] ASC, [TerritorySK] ASC),
    CONSTRAINT [FK_DimEmployeeTerritories_DimEmployee]  FOREIGN KEY ([EmployeeSK])  REFERENCES [dbo].[DimEmployee] ([EmployeeSK]),
    CONSTRAINT [FK_DimEmployeeTerritories_DimTerritories] FOREIGN KEY ([TerritorySK]) REFERENCES [dbo].[DimTerritories] ([TerritorySK])
);
GO

