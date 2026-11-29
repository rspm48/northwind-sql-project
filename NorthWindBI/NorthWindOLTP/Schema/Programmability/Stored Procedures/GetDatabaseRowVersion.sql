/* Devuelve la versión de fila más reciente ya confirmada en la base. El ETL la usa como límite superior de cada carga. */
CREATE PROCEDURE [dbo].[GetDatabaseRowVersion]
AS
BEGIN
	SELECT DBTS = (CONVERT(BIGINT, MIN_ACTIVE_ROWVERSION()) - 1);
END
GO
