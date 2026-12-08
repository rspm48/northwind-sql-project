# NorthWind: SQL Server Project (OLTP, almacén de datos, ETL y modelo tabular)

Proyecto de base de datos de la tarea **"Diseño e implemento un modelo de base de datos"**.
Se eligió la base **NorthWind** y se implementó en un **SQL Server Project** de Visual Studio, **solo con el esquema de tablas (sin datos)**.

## Contenido

1. [Qué incluye el proyecto](#qué-incluye-el-proyecto)
2. [Estructura del repositorio](#estructura-del-repositorio)
3. [Diagrama entidad-relación](#diagrama-entidad-relación)
4. [Cómo se construyó el proyecto](#cómo-se-construyó-el-proyecto)
5. [Cómo trabajó el equipo](#cómo-trabajó-el-equipo)
6. [Cómo abrir y compilar el proyecto](#cómo-abrir-y-compilar-el-proyecto)
7. [Parte 2: almacén de datos](#parte-2-almacén-de-datos)
8. [Parte 3: ETL del almacén de datos](#parte-3-etl-del-almacén-de-datos)
9. [Parte 4: modelo tabular de Analysis Services](#parte-4-modelo-tabular-de-analysis-services)
10. [Integrantes](#integrantes)

---

## Qué incluye el proyecto

| Elemento | Detalle |
|---|---|
| Base de datos | NorthWind |
| Tipo de proyecto | SQL Server Database Project (`.sqlproj`) |
| Tablas | 13, con clave primaria, claves foráneas, restricciones CHECK, valores por defecto e índices |
| Datos | No incluidos (la consigna no los pide) |
| Vistas y procedimientos almacenados | No incluidos: el trabajo se enfoca en las tablas |

## Estructura del repositorio

La estructura sigue la que mostró el profesor en la sesión sincrónica (`BikeStoresBI`).

```
NorthWindBI
 ├─ NorthWindBI.slnx                  Solución de Visual Studio
 └─ NorthWindOLTP
     ├─ NorthWindOLTP.sqlproj         Proyecto SQL Server
     ├─ Schema
     │   └─ Tables                    Un script .sql por tabla (13)
     └─ Scripts
         └─ NorthWind_Schema.sql      Script de apoyo con el esquema completo (no se compila)
```

Al abrir `NorthWindBI.slnx` en Visual Studio, la solución muestra además las carpetas virtuales `Databases > DataWarehouse / OLTP`, `ETL` y `OLAP`. Solo `OLTP` contiene un proyecto. Las demás quedan preparadas para etapas posteriores de BI.

## Diagrama entidad-relación

El diagrama se genera automáticamente en GitHub a partir del código Mermaid. Por legibilidad se muestran las claves y los campos principales; las tablas completas están en `Schema/Tables`.

```mermaid
erDiagram
    Categories ||--o{ Products : "clasifica"
    Suppliers ||--o{ Products : "provee"
    Customers ||--o{ Orders : "realiza"
    Employees ||--o{ Orders : "atiende"
    Shippers ||--o{ Orders : "envia"
    Orders ||--o{ OrderDetails : "contiene"
    Products ||--o{ OrderDetails : "se vende en"
    Employees ||--o{ Employees : "reporta a"
    Employees ||--o{ EmployeeTerritories : "cubre"
    Territories ||--o{ EmployeeTerritories : "asignado a"
    Region ||--o{ Territories : "agrupa"
    Customers ||--o{ CustomerCustomerDemo : "pertenece a"
    CustomerDemographics ||--o{ CustomerCustomerDemo : "clasifica"

    Categories {
        int CategoryID PK
        nvarchar CategoryName
        nvarchar Description
        image Picture
    }
    Suppliers {
        int SupplierID PK
        nvarchar CompanyName
        nvarchar ContactName
        nvarchar City
        nvarchar Country
        nvarchar Phone
    }
    Products {
        int ProductID PK
        nvarchar ProductName
        int SupplierID FK
        int CategoryID FK
        money UnitPrice
        smallint UnitsInStock
        smallint UnitsOnOrder
        smallint ReorderLevel
        bit Discontinued
    }
    Customers {
        nchar CustomerID PK
        nvarchar CompanyName
        nvarchar ContactName
        nvarchar City
        nvarchar Region
        nvarchar Country
        nvarchar Phone
    }
    Employees {
        int EmployeeID PK
        nvarchar LastName
        nvarchar FirstName
        nvarchar Title
        datetime BirthDate
        datetime HireDate
        int ReportsTo FK
    }
    Shippers {
        int ShipperID PK
        nvarchar CompanyName
        nvarchar Phone
    }
    Orders {
        int OrderID PK
        nchar CustomerID FK
        int EmployeeID FK
        int ShipVia FK
        datetime OrderDate
        datetime RequiredDate
        datetime ShippedDate
        money Freight
        nvarchar ShipCountry
    }
    OrderDetails {
        int OrderID PK, FK
        int ProductID PK, FK
        money UnitPrice
        smallint Quantity
        real Discount
    }
    Region {
        int RegionID PK
        nchar RegionDescription
    }
    Territories {
        nvarchar TerritoryID PK
        nchar TerritoryDescription
        int RegionID FK
    }
    EmployeeTerritories {
        int EmployeeID PK, FK
        nvarchar TerritoryID PK, FK
    }
    CustomerDemographics {
        nchar CustomerTypeID PK
        nvarchar CustomerDesc
    }
    CustomerCustomerDemo {
        nchar CustomerID PK, FK
        nchar CustomerTypeID PK, FK
    }
```

### Cómo leer el diagrama

- **Pedidos:** un cliente realiza varios pedidos (`Orders`); cada pedido lo atiende un empleado, lo envía una empresa de transporte y tiene varias líneas en `OrderDetails`.
- **Productos:** cada producto pertenece a una categoría y lo provee un proveedor. `OrderDetails` es la tabla intermedia entre pedidos y productos.
- **Empleados:** un empleado puede reportar a otro (relación consigo misma) y cubre uno o más territorios; los territorios pertenecen a una región.
- **Clientes:** `CustomerCustomerDemo` es la tabla intermedia entre clientes y sus tipos demográficos.

## Cómo se construyó el proyecto

```mermaid
flowchart LR
    A["Restaurar NorthWind.bak<br/>en SQL Server (SSMS)"] --> B["Crear SQL Server Project<br/>en Visual Studio"]
    B --> C["Importar el esquema<br/>desde la base restaurada"]
    C --> D["Quitar vistas y<br/>procedimientos"]
    D --> E["Ordenar carpetas:<br/>Schema/Tables y Scripts"]
    E --> F["Compilar<br/>0 errores"]
    F --> G["Subir a GitHub"]
```

1. **Restaurar la base:** se restauró `NorthWind.bak` en SQL Server con SSMS.
   
   **Desde SQL Server Management Studio (SSMS):**
   
    - **PASO 1:** Conectarse a la instancia de SQL Server.
    - **PASO 2:** Clic derecho en **Databases** > **Restore Database...**
    - **PASO 3:** Elegir **Device**, pulsar **...** > **Add** y seleccionar el archivo `NorthWind.bak`.
    - **PASO 4:** Verificar que el nombre de destino sea `NorthWind` y pulsar **OK**.
 
3. **Crear el proyecto:** en Visual Studio se creó una solución `NorthWindBI` con un proyecto `NorthWindOLTP` del tipo *SQL Server Database Project*.
4. **Importar el esquema:** clic derecho en el proyecto, *Importar > Base de datos*, con estructura por tipo de objeto.
5. **Depurar:** se eliminaron las vistas y los procedimientos almacenados. Hacían referencia a una tabla llamada `[Order Details]` (con espacio) que en esta base se llama `OrderDetails`, lo que generaba 42 errores de compilación. Como la tarea se centra en las tablas, se descartaron.
6. **Ordenar:** se movieron las tablas a `Schema/Tables` y se creó `Scripts` con el script de apoyo `NorthWind_Schema.sql` (acción de compilación: *Ninguno*). Se crearon las carpetas de solución `Databases/OLTP`, `ETL` y `OLAP` como en el ejemplo del profesor.
7. **Compilar:** el proyecto compila con 0 errores y 0 advertencias.
8. **Publicar:** se subió a este repositorio de GitHub.

## Cómo trabajó el equipo

Se usó un flujo con ramas y Pull Requests para que cada integrante revisara solo sus tablas sin pisar el trabajo de los demás.

```mermaid
flowchart LR
    M["main"] --> R1["rama del integrante"]
    R1 --> T["Revisar tablas<br/>y agregar comentarios"]
    T --> C["Compilar<br/>Ctrl+Shift+B"]
    C --> P["Pull Request"]
    P --> V["Revisión del equipo"]
    V --> M
```

### Reparto de tablas

| Integrante | Tablas | Rama |
|---|---|---|
| 1 | Orders, OrderDetails, Shippers | `tablas-pedidos` |
| 2 | Customers, CustomerCustomerDemo, CustomerDemographics | `tablas-clientes` |
| 3 | Employees, EmployeeTerritories, Territories, Region | `tablas-empleados` |
| 4 | Products, Categories, Suppliers | `tablas-productos` |

### Tareas de cada integrante

1. Clonar el repositorio y crear su rama desde `main`.
2. Abrir su script en `Schema/Tables` y compararlo con el diagrama: clave primaria, claves foráneas, restricciones e índices.
3. Agregar al inicio de cada script un comentario con el propósito de la tabla y sus relaciones.
4. Compilar antes de subir.
5. Hacer `commit`, `push` y abrir un Pull Request hacia `main`.

### Reglas acordadas

- Nadie sube directo a `main`: todo pasa por Pull Request.
- Cada integrante modifica solo los archivos de sus tablas, para evitar conflictos.
- No se cambian los nombres de las tablas (por ejemplo, la tabla de líneas de pedido se llama `OrderDetails`, sin espacio).
- Se hace `git pull origin main` antes de empezar a trabajar.

### Comandos usados

```bash
git clone https://github.com/rspm48/northwind-sql-project.git
cd northwind-sql-project
git checkout -b tablas-clientes        # cada integrante usa su propia rama
# ... revisar y comentar las tablas, compilar ...
git add .
git commit -m "Revisión de tablas de clientes"
git push origin tablas-clientes
# luego, en GitHub: abrir el Pull Request hacia main
```

## Cómo abrir y compilar el proyecto

**Requisitos:** Visual Studio con el componente *SQL Server Data Tools* (carga de trabajo *Almacenamiento y procesamiento de datos*).

1. Clonar el repositorio:
   ```bash
   git clone https://github.com/rspm48/northwind-sql-project.git
   ```
2. Abrir `NorthWindBI/NorthWindBI.slnx` en Visual Studio.
3. Compilar con **Ctrl+Shift+B**. Debe terminar sin errores.

No hace falta tener la base de datos instalada para compilar el proyecto.

## Parte 2: almacén de datos

Segunda tarea del módulo: **diseñar e implementar el almacén de datos (`NorthWindDW`) mediante scripts SQL**. El almacén guarda la información histórica de la empresa con un modelo multidimensional: se desnormaliza el modelo entidad-relación de NorthWind (parte 1) en **una tabla de hechos** y **dimensiones**.

El proyecto se llama `NorthWindDW` y está dentro de la solución `NorthWindBI`, en la carpeta `Databases > DataWarehouse`. Sigue la estructura de `BikeStoresDW` que mostró el profesor.

### Modelo dimensional (esquema en estrella)

```mermaid
erDiagram
    DimDate ||--o{ FactOrders : "fecha de pedido, requerida y de envio"
    DimCustomer ||--o{ FactOrders : "cliente"
    DimEmployee ||--o{ FactOrders : "empleado"
    DimShipper ||--o{ FactOrders : "transportista"
    DimProduct ||--o{ FactOrders : "producto"
    DimEmployee ||--o{ DimEmployeeTerritories : "cubre"
    DimTerritories ||--o{ DimEmployeeTerritories : "asignado a"

    FactOrders {
        int OrderID PK
        int ProductID PK
        int OrderDateKey FK
        int RequiredDateKey FK
        int ShippedDateKey FK
        int CustomerSK FK
        int EmployeeSK FK
        int ShipperSK FK
        int ProductSK FK
        smallint Quantity
        decimal UnitPrice
        decimal Discount
        decimal GrossAmount
        decimal DiscountAmount
        decimal NetAmount
    }
    DimDate {
        int DateKey PK
        date FullDate
        smallint CalendarYear
        tinyint CalendarQuarter
        tinyint MonthNumberOfYear
        nvarchar MonthName
        nvarchar DayNameOfWeek
    }
    DimCustomer {
        int CustomerSK PK
        nchar CustomerID
        nvarchar CompanyName
        nvarchar ContactName
        nvarchar City
        nvarchar Country
    }
    DimEmployee {
        int EmployeeSK PK
        int EmployeeID
        nvarchar LastName
        nvarchar FirstName
        nvarchar Title
        datetime HireDate
        nvarchar City
        nvarchar Country
    }
    DimEmployeeTerritories {
        int EmployeeSK PK, FK
        int TerritorySK PK, FK
    }
    DimTerritories {
        int TerritorySK PK
        nvarchar TerritoryID
        nvarchar TerritoryDescription
        nvarchar RegionDescription
    }
    DimShipper {
        int ShipperSK PK
        int ShipperID
        nvarchar CompanyName
        nvarchar Phone
    }
    DimProduct {
        int ProductSK PK
        int ProductID
        nvarchar ProductName
        nvarchar SupplierName
        nvarchar CategoryName
        decimal ListPrice
        bit Discontinued
    }
```

Por legibilidad el diagrama muestra solo los campos principales; las columnas completas están en `NorthWindDW/Schema/Tables/dbo`. `DimEmployeeTerritories` es una **tabla puente** que resuelve la relación de muchos a muchos entre empleados y territorios, y no se conecta directamente a `FactOrders`.

### Cómo se diseñó

| Elemento | Decisión |
|---|---|
| Granularidad | Una fila de `FactOrders` por **línea de pedido**: clave `(OrderID, ProductID)`. |
| Claves | Cada dimensión tiene una **clave sustituta** `XxxSK` (autonumérica, es la clave primaria) y conserva la clave del origen `XxxID`. |
| Fechas | `DimDate` usa `DateKey` con formato AAAAMMDD. El valor `0` se reserva para fecha desconocida o pedido aún no enviado. La tabla de hechos usa tres fechas: pedido, requerida y envío. |
| Medidas | `Quantity`, `UnitPrice`, `Discount`, `GrossAmount` (cantidad por precio), `DiscountAmount` y `NetAmount` (bruto menos descuento). |
| Territorios | Se modelan aparte (`DimTerritories`, que ya trae la región) y se enlazan con los empleados mediante la tabla puente `DimEmployeeTerritories`, que usa las claves sustitutas. |
| Dimensión de productos | `DimProduct` incluye la categoría y el proveedor ya desnormalizados (desnormaliza `Products`, `Categories` y `Suppliers`). |

**Decisiones del equipo sobre qué dejar fuera:**

- **Territorios y regiones fuera de `DimEmployee`:** un empleado cubre varios territorios, así que `EmployeeID` dejaría de ser único y las ventas se duplicarían en la tabla de hechos. Por eso los territorios se modelaron aparte: `DimTerritories` y la tabla puente `DimEmployeeTerritories`. `FactOrders` solo apunta a `EmployeeSK`, que sigue siendo único.
- **Demografía de clientes en `DimCustomer`:** la relación entre `Customers` y `CustomerDemographics` es de muchos a muchos, y el procedimiento del curso la une de forma que repite filas.
- **`Freight` en los hechos:** es un dato del pedido completo. Al repetirse en cada línea se sumaría varias veces.

### Estructura del proyecto `NorthWindDW`

```
NorthWindBI
 └─ NorthWindDW
     ├─ NorthWindDW.sqlproj
     ├─ Schema
     │   ├─ Security/schemas
     │   │   └─ staging.sql                 Esquema de tablas de paso del ETL
     │   ├─ Tables/dbo
     │   │   ├─ DimDate.sql  DimCustomer.sql  DimEmployee.sql
     │   │   ├─ DimTerritories.sql  DimEmployeeTerritories.sql
     │   │   ├─ DimProduct.sql  DimShipper.sql
     │   │   ├─ FactOrders.sql              Tabla de hechos
     │   │   └─ PackageConfig.sql           Control de cargas incrementales
     │   ├─ Tables/staging                  Una tabla de paso por dimensión y para los hechos
     │   └─ Programmability/Stored Procedures
     │       ├─ DW_Merge...                 Un procedimiento por dimensión y para los hechos
     │       └─ GetLastPackageRowVersion / UpdateLastPackageRowVersion
     └─ Scripts
         ├─ Script.PostDeployment.sql
         └─ PackageConfig.data.sql
```

- **Tablas `staging`:** son tablas de paso. El ETL deja ahí las filas modificadas y los procedimientos `DW_Merge...` las aplican a las dimensiones y a los hechos.
- **`PackageConfig`:** guarda hasta qué versión de fila (`rowversion`) se cargó cada tabla de origen, para cargar solo los cambios nuevos.

### Reparto del trabajo (parte 2)

| Persona | Objetos |
|---|---|
| 1 (Enrique Arce Alejandro) | `DimDate`, `DimShipper` (con su tabla `staging` y su `DW_Merge`) |
| 2 (Telassim Ginnola Gomez Jimenez) | `DimCustomer` (con su tabla `staging` y su `DW_Merge`) |
| 3 (Edgar Polanco Ochoa) | `DimEmployee`, `DimTerritories` y `DimEmployeeTerritories` (con sus tablas `staging` y sus `DW_Merge`) |
| 4 (Rosario Scarlett Prado Mendoza) | Proyecto base, `DimProduct` (con su `staging` y su `DW_Merge`) y `FactOrders` (con su `staging` y su `DW_Merge`) |

Se mantuvo el flujo de la parte 1: una rama por integrante, Pull Request hacia `main` y revisión cruzada antes de unir (nadie une su propio Pull Request). Antes de trabajar, cada uno hace `git pull origin main`.

Cómo abrir y compilar: abrir `NorthWindBI/NorthWindBI.slnx` en Visual Studio y compilar con **Ctrl+Shift+B**. Los dos proyectos (`NorthWindOLTP` y `NorthWindDW`) compilan sin errores.


## Parte 3: ETL del almacén de datos

Tercera tarea del módulo: **implementar el flujo ETL** que llena las tablas del almacén de datos (`NorthWindDW`) a partir de la base operativa (`NorthWind`), de forma periódica. Se hizo con **SQL Server Integration Services (SSIS)**, en el proyecto `NorthWindETL` de la solución `NorthWindBI`, con la misma estructura que `BikeStoresETL` del profesor.

### Visión general

```mermaid
flowchart LR
    A[("NorthWind<br/>base operativa")] -->|"procedimientos<br/>Get...ChangesByRowVersion"| B["Paquetes SSIS<br/>NorthWindETL"]
    B -->|"filas nuevas"| C[("NorthWindDW<br/>dimensiones y hechos")]
    B -->|"filas modificadas"| D["Tablas staging"]
    D -->|"procedimientos<br/>DW_Merge..."| C
    B -.->|"controla la última<br/>versión cargada"| E["PackageConfig"]
```

### Carga incremental con `rowversion`

Las tablas de origen tienen una columna `rowversion` que cambia cada vez que se inserta o modifica una fila. El ETL aprovecha eso para cargar **solo lo que cambió** desde la última ejecución:

1. Se lee la versión actual de la base (`GetDatabaseRowVersion`) y la última versión cargada (`GetLastPackageRowVersion`, guardada en `PackageConfig`).
2. El procedimiento de origen devuelve solo las filas con versión entre esos dos valores.
3. Las filas que no existen en el almacén se insertan; las que ya existen pasan por una tabla `staging` y un procedimiento `DW_Merge...` las actualiza.
4. Al terminar, se guarda la nueva versión (`UpdateLastPackageRowVersion`).

### Flujo de cada paquete

```mermaid
flowchart TD
    T1["1. Get Database RowVersion<br/>EXECUTE dbo.GetDatabaseRowVersion"] --> T2["2. Get Last RowVersion<br/>EXECUTE dbo.GetLastPackageRowVersion"]
    T2 --> T3["3. Initialize Staging<br/>TRUNCATE TABLE staging.xxx"]
    T3 --> T4["4. Data Flow<br/>origen + Lookup contra la dimensión"]
    T4 -->|"sin coincidencia"| N["INSERT en la dimensión o en FactOrders"]
    T4 -->|"con coincidencia"| S["INSERT en staging.xxx"]
    N --> T5["5. Sync Data<br/>EXECUTE dbo.DW_MergeXxx"]
    S --> T5
    T5 --> T6["6. Update LastRowVersion<br/>EXECUTE dbo.UpdateLastPackageRowVersion"]
```

El paquete de hechos (`FactOrders`) agrega cuatro Lookup que traducen las claves de negocio de cliente, empleado, transportista y producto a las claves sustitutas (`CustomerSK`, `EmployeeSK`, `ShipperSK`, `ProductSK`), y un último Lookup contra `FactOrders` por `(OrderID, ProductID)` para decidir entre insertar o actualizar. Las fechas llegan ya convertidas a `DateKey` (AAAAMMDD, `0` si no hay fecha).

### Paquetes

| Paquete | Tabla de `PackageConfig` | Procedimiento de origen | Responsable |
|---|---|---|---|
| `DimShipper.dtsx` | `Shipper` | `GetShipperChangesByRowVersion` | Enrique Arce Alejandro |
| `DimCustomer.dtsx` | `Customer` | `GetCustomerChangesByRowVersion` | Telassim Ginnola Gomez Jimenez |
| `DimTerritories.dtsx` | `Territories` | `GetTerritoriesChangesByRowVersion` | Telassim Ginnola Gomez Jimenez |
| `DimEmployee.dtsx` | `Employee` | `GetEmployeeChangesByRowVersion` | Edgar Polanco Ochoa |
| `DimEmployeeTerritories.dtsx` | `EmployeeTerritories` | `GetEmployeeTerritoriesChangesByRowVersion` | Edgar Polanco Ochoa |
| `DimProduct.dtsx` | `Product` | `GetProductChangesByRowVersion` | Rosario Scarlett Prado Mendoza |
| `FactOrders.dtsx` | `Orders` | `GetOrdersChangesByRowVersion` | Rosario Scarlett Prado Mendoza |

Los procedimientos de origen están en `NorthWindOLTP/Schema/Programmability/Stored Procedures`. Se reescribieron respecto a los del curso para que devuelvan exactamente las columnas de nuestras dimensiones (sin territorios en empleados ni demografía en clientes).

**Orden de ejecución:** primero las dimensiones (`DimShipper`, `DimCustomer`, `DimEmployee`, `DimProduct` y `DimTerritories`), luego `DimEmployeeTerritories` (necesita empleados y territorios ya cargados) y al final `FactOrders` (necesita todas las dimensiones).

### Estructura en el repositorio

```
NorthWindBI
 ├─ NorthWindETL
 │   ├─ NorthWindETL.dtproj
 │   └─ Un .dtsx por cada paquete de la tabla anterior
 ├─ NorthWindOLTP
 │   └─ Schema/Programmability/Stored Procedures   Procedimientos de origen del ETL
 └─ NorthWindDW
     └─ Scripts                                    PackageConfig.data.sql y DimDate.data.sql
Files
 └─ SQL_Scripts/1_OLTP/NorthWind_ETL_Procedures.sql   Los mismos procedimientos, para ejecutar en SSMS
```

### Cómo ejecutar el ETL

**Requisitos:** SQL Server, SQL Server Management Studio y Visual Studio con las extensiones de *SQL Server Data Tools* e *Integration Services Projects*.

1. **Restaurar** el respaldo de `NorthWind` en el servidor local.
2. **Cargar los procedimientos de origen:** en SSMS, abrir `Files/SQL_Scripts/1_OLTP/NorthWind_ETL_Procedures.sql` y ejecutarlo.
3. **Crear el almacén:** en Visual Studio, clic derecho en el proyecto `NorthWindDW` > *Publicar*, con el nombre de base de datos `NorthWindDW`. Esto crea las tablas y carga `PackageConfig` (7 filas) y `DimDate` (1828 filas).
4. **Abrir** `NorthWindBI/NorthWindBI.slnx`. Las conexiones de los paquetes usan el servidor local (`localhost`); si se usa una instancia con nombre, hay que cambiar el servidor en el administrador de conexiones de cada paquete.
5. **Ejecutar los paquetes** en el orden indicado (clic derecho sobre el paquete > *Ejecutar paquete*).

### Cómo comprobar la carga

```sql
SELECT 'Customer' AS tabla, (SELECT COUNT(*) FROM NorthWind.dbo.Customers) AS origen, (SELECT COUNT(*) FROM NorthWindDW.dbo.DimCustomer) AS dw
UNION ALL SELECT 'Product', (SELECT COUNT(*) FROM NorthWind.dbo.Products), (SELECT COUNT(*) FROM NorthWindDW.dbo.DimProduct)
UNION ALL SELECT 'OrderDetails', (SELECT COUNT(*) FROM NorthWind.dbo.OrderDetails), (SELECT COUNT(*) FROM NorthWindDW.dbo.FactOrders);
```

En cada fila, `origen` y `dw` deben coincidir. Una segunda ejecución de los paquetes no debe cargar filas nuevas, y si se modifica un dato en el origen, la siguiente ejecución lo actualiza en el almacén.

### Decisiones y limitaciones

- **Asignaciones empleado-territorio:** el procedimiento devuelve todas las asignaciones de cada empleado que tenga alguna fila nueva o modificada. Una asignación borrada en el origen no cambia ninguna versión de fila, así que no se detecta sola.
- **Fechas:** `DimDate` cubre de 1996 a 2000, el rango de los pedidos de NorthWind. Una fecha fuera de ese rango fallaría por la clave foránea de `FactOrders`.
- **Trabajo en equipo:** se mantuvo el flujo de las partes anteriores: una rama por integrante, Pull Request hacia `main` y revisión cruzada antes de unir (nadie une su propio Pull Request).


## Parte 4: modelo tabular de Analysis Services

Cuarta tarea del módulo: **diseñar e implementar un proyecto de Analysis Services (modelo tabular)** usando como base el almacén de datos `NorthWindDW` de las partes anteriores. Un modelo tabular se ejecuta en memoria con el motor VertiPaq y permite consultar los datos con rapidez desde aplicaciones cliente como Power BI y Excel.

El proyecto se llama `NorthWindOLAP`, está dentro de la solución `NorthWindBI` (carpeta `OLAP`) y sigue la estructura del `BikeStoresOLAP` que mostró el profesor.

### Arquitectura

```mermaid
flowchart LR
    A[("NorthWind<br/>base operativa")] -->|"ETL con SSIS<br/>(parte 3)"| B[("NorthWindDW<br/>almacén de datos")]
    B -->|"importación"| C["Modelo tabular<br/>NorthWindOLAP<br/>Analysis Services"]
    C --> D["Power BI<br/>informe gerencial"]
    C --> E["Excel<br/>tablas dinámicas"]
```

### Tablas del modelo

El modelo importa del almacén la tabla de hechos y las dimensiones del esquema en estrella:

| Tabla del modelo | Rol | Origen en `NorthWindDW` |
|---|---|---|
| `FactOrders` | Tabla de hechos: una fila por línea de pedido | `dbo.FactOrders` |
| `DimDate` | Fechas del pedido, requerida y de envío | `dbo.DimDate` |
| `DimCustomer` | Clientes | `dbo.DimCustomer` |
| `DimEmployee` | Empleados | `dbo.DimEmployee` |
| `DimProduct` | Productos, con su categoría y su proveedor | `dbo.DimProduct` |
| `DimShipper` | Transportistas | `dbo.DimShipper` |

Los territorios (`DimTerritories` y `DimEmployeeTerritories`) no se incluyeron en el modelo: un empleado cubre varios territorios y esa relación de muchos a muchos repetiría las ventas y inflaría los totales. Es la misma decisión de las partes 2 y 3.

```mermaid
erDiagram
    DimDate ||--o{ FactOrders : "fechas"
    DimCustomer ||--o{ FactOrders : "cliente"
    DimEmployee ||--o{ FactOrders : "empleado"
    DimShipper ||--o{ FactOrders : "transportista"
    DimProduct ||--o{ FactOrders : "producto"

    FactOrders {
        int OrderID
        int ProductID
        int OrderDateKey
        int RequiredDateKey
        int ShippedDateKey
        int CustomerSK
        int EmployeeSK
        int ShipperSK
        int ProductSK
        smallint Quantity
        decimal GrossAmount
        decimal DiscountAmount
        decimal NetAmount
    }
    DimDate {
        int DateKey
        date FullDate
        smallint CalendarYear
        tinyint CalendarQuarter
        tinyint MonthNumberOfYear
        nvarchar MonthName
    }
    DimCustomer {
        int CustomerSK
        nvarchar CompanyName
        nvarchar City
        nvarchar Country
    }
    DimEmployee {
        int EmployeeSK
        nvarchar LastName
        nvarchar FirstName
        nvarchar Title
    }
    DimShipper {
        int ShipperSK
        nvarchar CompanyName
    }
    DimProduct {
        int ProductSK
        nvarchar ProductName
        nvarchar CategoryName
        nvarchar SupplierName
    }
```

Cada dimensión se relaciona con `FactOrders` por su clave sustituta (`CustomerSK`, `EmployeeSK`, `ShipperSK` y `ProductSK`). `DimDate` es una dimensión que cumple tres papeles, porque la tabla de hechos guarda tres fechas por línea (`OrderDateKey`, `RequiredDateKey` y `ShippedDateKey`). El diagrama muestra solo los campos principales.

### Medidas

El modelo define medidas de negocio sobre `FactOrders`, entre ellas:

| Medida | Qué calcula |
|---|---|
| `Pedidos a Tiempo` | *(Cuenta los pedidos que se enviaron en la fecha requerida o antes (`ShippedDateKey <= RequiredDateKey`).)* |
| `Estado Cumplimiento` | *( Semáforo a partir del `% Cumplimiento Entregas`: 1 (verde) si es 95% o más, 0 (amarillo) si es 85% o más, y -1 (rojo) si es menor.)* |
| `Crecimiento YoY %` | *(Crecimiento de las ventas netas contra el año anterior: `(Ventas Año Actual - Ventas Año Anterior) / Ventas Año Anterior`.)* |

Las ventas se calculan a partir de `NetAmount` (ventas netas), `GrossAmount` (ventas brutas) y `DiscountAmount` (descuentos), que el ETL deja ya calculados en la tabla de hechos.

### Fuente de datos

El modelo se conecta a la base `NorthWindDW` del servidor local (`localhost`) e importa las tablas en memoria. Para que se pueda procesar, el almacén debe estar publicado y cargado con los paquetes ETL de la parte 3.

### Informe de Power BI

Con el modelo desplegado se construyó un informe gerencial de seis hojas: carátula, resumen ejecutivo, clientes y geografía, productos y categorías, equipo comercial y logística, y tendencia y crecimiento. Tiene filtros por año, categoría y país que se aplican a todo el informe. Los archivos están en la carpeta `Reportes`.

### Cómo abrir y procesar el modelo

1. Publicar `NorthWindDW` y ejecutar los paquetes ETL (parte 3) para que el almacén tenga datos.
2. Abrir `NorthWindBI/NorthWindBI.slnx` en Visual Studio (con la extensión *Analysis Services Projects*).
3. En el proyecto `NorthWindOLAP`, procesar el modelo: **Modelo > Procesar > Procesar todo**.
4. Para consultarlo desde Excel o Power BI, implementarlo en una instancia de Analysis Services en modo tabular.

### Trabajo en equipo

Se mantuvo el flujo de las partes anteriores: una rama por integrante, Pull Request hacia `main` y revisión cruzada antes de unir (nadie une su propio Pull Request).


## Integrantes

| Integrante | Nombre | Usuario de GitHub | Tablas a cargo |
|---|---|---|---|
| Integrante 1 | `Enrique Arce Alejandro` | `ingenriquearce` | Orders, OrderDetails, Shippers |
| Integrante 2 | `Telassim Ginnola Gomez Jimenez` | `Ginnola` | Customers, CustomerCustomerDemo, CustomerDemographics |
| Integrante 3 | `Edgar Polanco Ochoa` | `edgarpolanco17` | Employees, EmployeeTerritories, Territories, Region |
| Integrante 4 | `Rosario Scarlett Prado Mendoza` | `rspm48` | Products, Categories, Suppliers |
