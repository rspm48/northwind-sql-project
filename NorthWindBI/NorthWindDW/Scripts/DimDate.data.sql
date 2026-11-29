/*
  Llena DimDate con las fechas de 1996 a 2000 (NorthWind tiene pedidos de 1996 a 1998).
  Incluye la fila DateKey = 0 para fecha desconocida o pedido no enviado.
  Se puede ejecutar varias veces: solo inserta las fechas que faltan.
*/
IF NOT EXISTS (SELECT 1 FROM [dbo].[DimDate] WHERE [DateKey] = 0)
BEGIN
	INSERT [dbo].[DimDate]
	([DateKey], [FullDate], [DayNumberOfWeek], [DayNameOfWeek], [DayNumberOfMonth], [DayNumberOfYear],
	 [WeekNumberOfYear], [MonthName], [MonthNumberOfYear], [CalendarQuarter], [CalendarYear], [CalendarSemester])
	VALUES (0, '19000101', 0, N'Unknown', 0, 0, 0, N'Unknown', 0, 0, 0, 0)
END
GO

WITH d AS
(
	SELECT CAST('19960101' AS DATE) AS [dt]
	UNION ALL
	SELECT DATEADD(DAY, 1, [dt]) FROM d WHERE [dt] < '20001231'
)
INSERT [dbo].[DimDate]
([DateKey], [FullDate], [DayNumberOfWeek], [DayNameOfWeek], [DayNumberOfMonth], [DayNumberOfYear],
 [WeekNumberOfYear], [MonthName], [MonthNumberOfYear], [CalendarQuarter], [CalendarYear], [CalendarSemester])
SELECT YEAR([dt]) * 10000 + MONTH([dt]) * 100 + DAY([dt])
      ,[dt]
      ,(DATEDIFF(DAY, '19000101', [dt]) % 7) + 1
      ,CHOOSE((DATEDIFF(DAY, '19000101', [dt]) % 7) + 1, N'Monday', N'Tuesday', N'Wednesday', N'Thursday', N'Friday', N'Saturday', N'Sunday')
      ,DAY([dt])
      ,DATEPART(DAYOFYEAR, [dt])
      ,DATEPART(ISO_WEEK, [dt])
      ,CHOOSE(MONTH([dt]), N'January', N'February', N'March', N'April', N'May', N'June', N'July', N'August', N'September', N'October', N'November', N'December')
      ,MONTH([dt])
      ,DATEPART(QUARTER, [dt])
      ,YEAR([dt])
      ,CASE WHEN MONTH([dt]) <= 6 THEN 1 ELSE 2 END
FROM d
WHERE NOT EXISTS (SELECT 1 FROM [dbo].[DimDate] x WHERE x.[DateKey] = YEAR([dt]) * 10000 + MONTH([dt]) * 100 + DAY([dt]))
OPTION (MAXRECURSION 0);
GO
