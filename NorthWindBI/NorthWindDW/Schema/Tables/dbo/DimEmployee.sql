/*******************************************************************************
  Tabla       : dbo.DimEmployee
  Origen      : NorthWind.dbo.Employees (+ autorrelación ReportsTo)
  Descripción : Dimensión de empleados. Contiene los datos descriptivos del
                empleado para analizar las ventas por vendedor, cargo, ciudad,
                país y jefe directo.

  ------------------------------------------------------------------------------
  DESNORMALIZACIÓN APLICADA
  ------------------------------------------------------------------------------
  - ReportsTo y ManagerName (nombre del jefe directo) en la misma fila.
  - Se excluyen columnas sin valor analítico: Photo, Notes, PhotoPath y
    rowversion.
*/
CREATE TABLE [dbo].[DimEmployee] (
    [EmployeeSK]      INT            IDENTITY (1, 1) NOT NULL CONSTRAINT PK_DimEmployee PRIMARY KEY,  -- Llave sustituta del DW
    [EmployeeID]      INT            NOT NULL,                  -- Llave de negocio (Employees.EmployeeID)
    [LastName]        NVARCHAR (20)  NOT NULL,
    [FirstName]       NVARCHAR (10)  NOT NULL,
    [Title]           NVARCHAR (30)  NULL,                      -- Cargo
    [TitleOfCourtesy] NVARCHAR (25)  NULL,                      -- Mr., Ms., Dr.
    [BirthDate]       DATETIME       NULL,
    [HireDate]        DATETIME       NULL,
    [Address]         NVARCHAR (60)  NULL,
    [City]            NVARCHAR (15)  NULL,
    [Region]          NVARCHAR (15)  NULL,                      -- Región/estado del domicilio (no es la tabla Region)
    [PostalCode]      NVARCHAR (10)  NULL,
    [Country]         NVARCHAR (15)  NULL,
    [HomePhone]       NVARCHAR (24)  NULL,
    [Extension]       NVARCHAR (4)   NULL,
    [ReportsTo]       INT            NULL,                      -- EmployeeID del jefe (antes ReportsTo)
    [ManagerName]     NVARCHAR (31)  NULL                      -- Nombre del jefe (desnormalizado) 
);
GO


