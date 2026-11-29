/*
Script de postdespliegue de NorthWindDW.
Carga los registros iniciales de control del ETL (PackageConfig) y las fechas (DimDate).
*/
:r .\PackageConfig.data.sql
:r .\DimDate.data.sql
