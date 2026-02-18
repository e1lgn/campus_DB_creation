USE CashOrder
GO

CREATE VIEW vFundsPerMonth
AS
SELECT 
	o.BranchID,
	YEAR(oh.CreateDate) AS [Year],
	MONTH(oh.CreateDate) AS [Month],
	DATENAME(MONTH, oh.CreateDate) AS [MonthName],
	SUM(o.Amount) as FundsReceived,
	COUNT(o.Amount) as CountDeliveries
FROM [dbo].[Orders] o WITH (NOLOCK)
INNER JOIN [dbo].[OrderHistory] oh WITH (NOLOCK) ON oh.OrderID = o.OrderID 
AND oh.StatusID = (SELECT OrderStatusID FROM [dict].[OrderStatus] WHERE StatusCode = 'READY_FOR_PICKUP') -- ќтбираем заказы по которым были успешные доставки
--WHERE MONTH(oh.CreateDate) = MONTH(GETDATE()) AND YEAR(oh.CreateDate) = YEAR(GETDATE())  -- ”словие чтобы отображать только текущий мес€ц
GROUP BY 
	o.BranchID,
	YEAR(oh.CreateDate),
	MONTH(oh.CreateDate),
	DATENAME(MONTH, oh.CreateDate)




