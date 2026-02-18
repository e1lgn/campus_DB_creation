USE CashOrder
GO

--------------------------
-- Заполнение справочников
--------------------------
BEGIN TRAN

-- Справочник статусов списания средств
INSERT INTO [dict].[WriteOffStatus] ([WriteOffStatusID] ,[StatusCode] ,[StatusName] ,[IsActive] ,[CreateDate] ,[EditDate] ,[Description])
VALUES
(1, 'BLOCKED', 'Заблокировано', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(2, 'WRITTEN_OFF', 'Списано', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(3, 'RETURNED', 'Возвращено', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(4, 'BLOCK_ERROR', 'Ошибка блокировки', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(5, 'WRITE_OFF_ERROR', 'Ошибки списания', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(6, 'PENDING', 'В обработке', 0, '2020-01-01 00:00:00.000', '2025-11-11 12:12:00.000', NULL)

-- Справочник типов получателей уведомлений
INSERT INTO [dict].[RecipientType] ([RecipientTypeID] ,[TypeCode] ,[TypeName] ,[IsActive] ,[CreateDate] ,[EditDate] ,[Description])
VALUES
(1, 'CLIENT', 'Клиент', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(2, 'MANAGER', 'Руководитель отделения', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL)

-- Справочник статусов по заявке		   
INSERT INTO [dict].[OrderStatus] ([OrderStatusID] ,[StatusCode] ,[StatusName] ,[IsActive] ,[CreateDate] ,[EditDate] ,[Description])
VALUES
(1, 'CREATED', 'Создана', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(2, 'FUNDS_BLOCKED', 'Средства заблокированы', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(3, 'DELIVERY', 'Передана в доставку', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(4, 'READY_FOR_PICKUP', 'Готова к выдаче в отделении', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(5, 'CLOSING', 'Закрытие', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(6, 'COMPLETED', 'Выдана', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(7, 'CANCELLED', 'Отменена', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL)

-- Справочник типов уведомлений
INSERT INTO [dict].[NotificationType] ([NotificationTypeID] ,[TypeCode] ,[TypeName] ,[IsActive] ,[CreateDate] ,[EditDate] ,[Description])
VALUES
(1, 'ORDER_CREATED', 'Заявка оформлена', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(2, 'ORDER_READY', 'Деньги поступили в отделение', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(3, 'ORDER_CLOSED', 'Заявка закрыта. Деньги выданы', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(4, 'ORDER_CANCELLED', 'Заявка отменена', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL)

-- Справочник причин отмены 
INSERT INTO [dict].[CancellationReason] ([CancellationReasonID] ,[ReasonCode] ,[ReasonName] ,[IsActive] ,[CreateDate] ,[EditDate] ,[Description])
VALUES
(1, 'CLIENT_NO_SHOW', 'Клиент не явился', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(2, 'CANCELLED_BY_CLIENT', 'Отменено клиентом', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(3, 'CANCELLED_BY_MANAGER', 'Отменено сотрудником', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL),
(4, 'TECHNICAL_ERROR', 'Техническая ошибка', 1, '2020-01-01 00:00:00.000', GETDATE(), NULL)


-- Заполнение таблицы с отделениями и сотрудниками
INSERT INTO [dbo].[Branch] ([BranchID] ,[ManagerID] ,[IsActive] ,[CreateDate] ,[EditDate])
VALUES
(101, 90, 1, '2020-01-01 00:00:00.000', GETDATE()),
(103, 54, 1, '2020-01-01 00:00:00.000', GETDATE()),
(104, 32, 1, '2020-01-01 00:00:00.000', GETDATE()),
(202, 81, 1, '2020-01-01 00:00:00.000', GETDATE()),
(203, 134, 1, '2020-01-01 00:00:00.000', GETDATE()),
(204, 49, 1, '2020-01-01 00:00:00.000', GETDATE()),
(308, 123, 1, '2020-01-01 00:00:00.000', GETDATE()),
(205, 49, 0, '2020-01-01 00:00:00.000', '2025-11-11 12:12:00.000')

COMMIT TRAN
GO


--------------------
-- Заполнение таблиц
--------------------

BEGIN TRAN

-- Заказ №1001 | Клиент 5 | Отделение 101 | Январь
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1001, 5, '40817810004990000501', 50000.00, 101, 6, NULL, '2025-01-15 09:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1001, 'ABS-BLK-10001', 50000.00, '2025-01-15 09:02:00', '2025-01-15 15:30:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1001, 'RKO-DLV-20001', '2025-01-15 09:30:00', '2025-01-15 13:00:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1001, 1, '2025-01-15 09:00:00'),
(1001, 2, '2025-01-15 09:02:00'),
(1001, 3, '2025-01-15 09:30:00'),
(1001, 4, '2025-01-15 13:00:00'),
(1001, 5, '2025-01-15 15:00:00'),
(1001, 6, '2025-01-15 15:30:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1001, 5,  1, 1, '2025-01-15 09:00:00'),
(1001, 5,  1, 2, '2025-01-15 13:00:00'),
(1001, 90, 2, 2, '2025-01-15 13:00:00'),
(1001, 5,  1, 3, '2025-01-15 15:30:00')


-- Заказ №1002 | Клиент 12 | Отделение 101 | Январь
-- Клиент не явился
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1002, 12, '40817810004990001201', 75000.00, 101, 7, 1, '2025-01-20 10:15:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1002, 'ABS-BLK-10002', 75000.00, '2025-01-20 10:17:00', '2025-01-21 13:00:00', 3)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1002, 'RKO-DLV-20002', '2025-01-20 10:45:00', '2025-02-10 14:30:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1002, 1, '2025-01-20 10:15:00'),
(1002, 2, '2025-01-20 10:17:00'),
(1002, 3, '2025-01-20 10:45:00'),
(1002, 4, '2025-01-20 14:30:00'),
(1002, 7, '2025-01-21 13:00:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1002, 12, 1, 1, '2025-01-20 10:15:00'),
(1002, 12, 1, 2, '2025-01-20 14:30:00'),
(1002, 90, 2, 2, '2025-01-20 14:30:00'),
(1002, 12, 1, 4, '2025-01-21 13:00:00')


-- Заказ №1003 | Клиент 7 | Отделение 101 | Март
-- Техническая ошибка блокировки
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1003, 7, '40817810004990000701', 30000.00, 101, 7, 4, '2025-03-05 08:45:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1003, 'ABS-BLK-10003', 30000.00, '2025-03-05 08:47:00', NULL, 4)

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1003, 1, '2025-03-05 08:45:00'),
(1003, 7, '2025-03-05 08:50:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1003, 7, 1, 1, '2025-03-05 08:45:00'),
(1003, 7, 1, 4, '2025-03-05 08:50:00')


-- Заказ №1004 | Клиент 5 | Отделение 101 | Апрель
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1004, 5, '40817810004990000501', 120000.00, 101, 6, NULL, '2025-04-20 11:30:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1004, 'ABS-BLK-10004', 120000.00, '2025-04-20 11:32:00', '2025-04-20 16:45:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1004, 'RKO-DLV-20004', '2025-04-20 12:00:00', '2025-04-20 15:00:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1004, 1, '2025-04-20 11:30:00'),
(1004, 2, '2025-04-20 11:32:00'),
(1004, 3, '2025-04-20 12:00:00'),
(1004, 4, '2025-04-20 15:00:00'),
(1004, 5, '2025-04-20 16:15:00'),
(1004, 6, '2025-04-20 16:45:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1004, 5,  1, 1, '2025-04-20 11:30:00'),
(1004, 5,  1, 2, '2025-04-20 15:00:00'),
(1004, 90, 2, 2, '2025-04-20 15:00:00'),
(1004, 5,  1, 3, '2025-04-20 16:45:00')


-- Заказ №1005 | Клиент 20 | Отделение 103 | Май
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1005, 20, '40817810004990002001', 45000.00, 103, 6, NULL, '2025-05-12 09:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1005, 'ABS-BLK-10005', 45000.00, '2025-05-12 09:02:00', '2025-05-12 14:20:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1005, 'RKO-DLV-20005', '2025-05-12 09:30:00', '2025-05-12 12:30:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1005, 1, '2025-05-12 09:00:00'),
(1005, 2, '2025-05-12 09:02:00'),
(1005, 3, '2025-05-12 09:30:00'),
(1005, 4, '2025-05-12 12:30:00'),
(1005, 5, '2025-05-12 14:00:00'),
(1005, 6, '2025-05-12 14:20:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1005, 20, 1, 1, '2025-05-12 09:00:00'),
(1005, 20, 1, 2, '2025-05-12 12:30:00'),
(1005, 54, 2, 2, '2025-05-12 12:30:00'),
(1005, 20, 1, 3, '2025-05-12 14:20:00')



-- Заказ №1006 | Клиент 7 | Отделение 103 | Июнь
-- Отмена клиентом
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1006, 7, '40817810004990000702', 60000.00, 103, 7, 2, '2025-06-03 14:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1006, 'ABS-BLK-10006', 60000.00, '2025-06-03 14:02:00', '2025-06-03 14:30:00', 3)

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1006, 1, '2025-06-03 14:00:00'),
(1006, 2, '2025-06-03 14:02:00'),
(1006, 7, '2025-06-03 14:30:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1006, 7, 1, 1, '2025-06-03 14:00:00'),
(1006, 7, 1, 4, '2025-06-03 14:30:00')


-- Заказ №1007 | Клиент 33 | Отделение 103 | Июль
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1007, 33, '40817810004990003301', 90000.00, 103, 6, NULL, '2025-07-18 10:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1007, 'ABS-BLK-10007', 90000.00, '2025-07-18 10:02:00', '2025-07-18 15:10:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1007, 'RKO-DLV-20007', '2025-07-18 10:30:00', '2025-07-18 13:30:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1007, 1, '2025-07-18 10:00:00'),
(1007, 2, '2025-07-18 10:02:00'),
(1007, 3, '2025-07-18 10:30:00'),
(1007, 4, '2025-07-18 13:30:00'),
(1007, 5, '2025-07-18 14:45:00'),
(1007, 6, '2025-07-18 15:10:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1007, 33, 1, 1, '2025-07-18 10:00:00'),
(1007, 33, 1, 2, '2025-07-18 13:30:00'),
(1007, 54, 2, 2, '2025-07-18 13:30:00'),
(1007, 33, 1, 3, '2025-07-18 15:10:00')


-- Заказ №1008 | Клиент 20 | Отделение 104 | Август
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1008, 20, '40817810004990002001', 200000.00, 104, 6, NULL, '2025-08-07 08:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1008, 'ABS-BLK-10008', 200000.00, '2025-08-07 08:02:00', '2025-08-07 13:50:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1008, 'RKO-DLV-20008', '2025-08-07 08:30:00', '2025-08-07 12:00:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1008, 1, '2025-08-07 08:00:00'),
(1008, 2, '2025-08-07 08:02:00'),
(1008, 3, '2025-08-07 08:30:00'),
(1008, 4, '2025-08-07 12:00:00'),
(1008, 5, '2025-08-07 13:30:00'),
(1008, 6, '2025-08-07 13:50:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1008, 20, 1, 1, '2025-08-07 08:00:00'),
(1008, 20, 1, 2, '2025-08-07 12:00:00'),
(1008, 32, 2, 2, '2025-08-07 12:00:00'),
(1008, 20, 1, 3, '2025-08-07 13:50:00')


-- Заказ №1009 | Клиент 45 | Отделение 104 | Сентябрь
-- Отменён менеджером
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1009, 45, '40817810004990004501', 55000.00, 104, 7, 3, '2025-09-14 09:30:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1009, 'ABS-BLK-10009', 55000.00, '2025-09-14 09:32:00', '2025-09-14 10:00:00', 3)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1009, 'RKO-DLV-20009', '2025-09-14 10:00:00', '2025-09-14 13:00:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1009, 1, '2025-09-14 09:30:00'),
(1009, 2, '2025-09-14 09:32:00'),
(1009, 3, '2025-09-14 10:00:00'),
(1009, 7, '2025-09-14 10:30:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1009, 45, 1, 1, '2025-09-14 09:30:00'),
(1009, 45, 1, 4, '2025-09-14 10:30:00')


-- Заказ №1010 | Клиент 12 | Отделение 104 | Октябрь
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1010, 12, '40817810004990001202', 80000.00, 104, 6, NULL, '2025-10-22 11:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1010, 'ABS-BLK-10010', 80000.00, '2025-10-22 11:02:00', '2025-10-22 16:30:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1010, 'RKO-DLV-20010', '2025-10-22 11:30:00', '2025-10-22 14:45:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1010, 1, '2025-10-22 11:00:00'),
(1010, 2, '2025-10-22 11:02:00'),
(1010, 3, '2025-10-22 11:30:00'),
(1010, 4, '2025-10-22 14:45:00'),
(1010, 5, '2025-10-22 16:00:00'),
(1010, 6, '2025-10-22 16:30:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1010, 12, 1, 1, '2025-10-22 11:00:00'),
(1010, 12, 1, 2, '2025-10-22 14:45:00'),
(1010, 32, 2, 2, '2025-10-22 14:45:00'),
(1010, 12, 1, 3, '2025-10-22 16:30:00')


-- Заказ №1011 | Клиент 60 | Отделение 202 | Ноябрь
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1011, 60, '40817810004990006001', 35000.00, 202, 6, NULL, '2025-11-05 10:30:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1011, 'ABS-BLK-10011', 35000.00, '2025-11-05 10:32:00', '2025-11-05 15:30:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1011, 'RKO-DLV-20011', '2025-11-05 11:00:00', '2025-11-05 14:00:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1011, 1, '2025-11-05 10:30:00'),
(1011, 2, '2025-11-05 10:32:00'),
(1011, 3, '2025-11-05 11:00:00'),
(1011, 4, '2025-11-05 14:00:00'),
(1011, 5, '2025-11-05 15:00:00'),
(1011, 6, '2025-11-05 15:30:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1011, 60, 1, 1, '2025-11-05 10:30:00'),
(1011, 60, 1, 2, '2025-11-05 14:00:00'),
(1011, 81, 2, 2, '2025-11-05 14:00:00'),
(1011, 60, 1, 3, '2025-11-05 15:30:00')


-- Заказ №1012 | Клиент 33 | Отделение 202 | Ноябрь
-- Клиент не явился
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1012, 33, '40817810004990003301', 150000.00, 202, 7, 1, '2025-11-10 09:15:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1012, 'ABS-BLK-10012', 150000.00, '2025-11-10 09:17:00', '2025-11-11 18:00:00', 3)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1012, 'RKO-DLV-20012', '2025-11-10 09:45:00', '2025-11-10 13:15:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1012, 1, '2025-11-10 09:15:00'),
(1012, 2, '2025-11-10 09:17:00'),
(1012, 3, '2025-11-10 09:45:00'),
(1012, 4, '2025-11-10 13:15:00'),
(1012, 7, '2025-11-11 18:00:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1012, 33, 1, 1, '2025-11-10 09:15:00'),
(1012, 33, 1, 2, '2025-11-10 13:15:00'),
(1012, 81, 2, 2, '2025-11-10 13:15:00'),
(1012, 33, 1, 4, '2025-11-11 18:00:00')


-- Заказ №1013 | Клиент 45 | Отделение 202 | Январь
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1013, 45, '40817810004990004502', 65000.00, 202, 6, NULL, '2025-01-28 13:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1013, 'ABS-BLK-10013', 65000.00, '2025-01-28 13:02:00', '2025-01-28 17:00:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1013, 'RKO-DLV-20013', '2025-01-28 13:30:00', '2025-01-28 16:00:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1013, 1, '2025-01-28 13:00:00'),
(1013, 2, '2025-01-28 13:02:00'),
(1013, 3, '2025-01-28 13:30:00'),
(1013, 4, '2025-01-28 16:00:00'),
(1013, 5, '2025-01-28 16:45:00'),
(1013, 6, '2025-01-28 17:00:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate])
VALUES
(1013, 45, 1, 1, '2025-01-28 13:00:00'),
(1013, 45, 1, 2, '2025-01-28 16:00:00'),
(1013, 81, 2, 2, '2025-01-28 16:00:00'),
(1013, 45, 1, 3, '2025-01-28 17:00:00')


-- Заказ №1014 | Клиент 78 | Отделение 204 | Февраль
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1014, 78, '40817810004990007801', 40000.00, 204, 6, NULL, '2025-02-20 09:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1014, 'ABS-BLK-10014', 40000.00, '2025-02-20 09:02:00', '2025-02-20 14:00:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1014, 'RKO-DLV-20014', '2025-02-20 09:30:00', '2025-02-20 12:30:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate])
VALUES
(1014, 1, '2025-02-20 09:00:00'),
(1014, 2, '2025-02-20 09:02:00'),
(1014, 3, '2025-02-20 09:30:00'),
(1014, 4, '2025-02-20 12:30:00'),
(1014, 5, '2025-02-20 13:30:00'),
(1014, 6, '2025-02-20 14:00:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1014, 78, 1, 1, '2025-02-20 09:00:00'),
(1014, 78, 1, 2, '2025-02-20 12:30:00'),
(1014, 49, 2, 2, '2025-02-20 12:30:00'),
(1014, 78, 1, 3, '2025-02-20 14:00:00')


-- Заказ №1015 | Клиент 5 | Отделение 204 | Март
-- Ошибка списания
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1015, 5, '40817810004990000501', 95000.00, 204, 7, 4, '2025-03-15 11:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1015, 'ABS-BLK-10015', 95000.00, '2025-03-15 11:02:00', NULL, 5)

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1015, 1, '2025-03-15 11:00:00'),
(1015, 2, '2025-03-15 11:02:00'),
(1015, 7, '2025-03-15 11:10:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1015, 5, 1, 1, '2025-03-15 11:00:00'),
(1015, 5, 1, 4, '2025-03-15 11:10:00')


-- Заказ №1016 | Клиент 60 | Отделение 204 | Апрель
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1016, 60, '40817810004990006001', 110000.00, 204, 6, NULL, '2025-04-08 08:30:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1016, 'ABS-BLK-10016', 110000.00, '2025-04-08 08:32:00', '2025-04-08 14:15:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1016, 'RKO-DLV-20016', '2025-04-08 09:00:00', '2025-04-08 12:00:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1016, 1, '2025-04-08 08:30:00'),
(1016, 2, '2025-04-08 08:32:00'),
(1016, 3, '2025-04-08 09:00:00'),
(1016, 4, '2025-04-08 12:00:00'),
(1016, 5, '2025-04-08 13:45:00'),
(1016, 6, '2025-04-08 14:15:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1016, 60, 1, 1, '2025-04-08 08:30:00'),
(1016, 60, 1, 2, '2025-04-08 12:00:00'),
(1016, 49, 2, 2, '2025-04-08 12:00:00'),
(1016, 60, 1, 3, '2025-04-08 14:15:00')


-- Заказ №1017 | Клиент 91 | Отделение 308 | Май
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1017, 91, '40817810004990009101', 70000.00, 308, 6, NULL, '2025-05-27 10:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1017, 'ABS-BLK-10017', 70000.00, '2025-05-27 10:02:00', '2025-05-27 15:00:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1017, 'RKO-DLV-20017', '2025-05-27 10:30:00', '2025-05-27 13:30:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1017, 1, '2025-05-27 10:00:00'),
(1017, 2, '2025-05-27 10:02:00'),
(1017, 3, '2025-05-27 10:30:00'),
(1017, 4, '2025-05-27 13:30:00'),
(1017, 5, '2025-05-27 14:30:00'),
(1017, 6, '2025-05-27 15:00:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate]) 
VALUES
(1017, 91,  1, 1, '2025-05-27 10:00:00'),
(1017, 91,  1, 2, '2025-05-27 13:30:00'),
(1017, 123, 2, 2, '2025-05-27 13:30:00'),
(1017, 91,  1, 3, '2025-05-27 15:00:00')


-- Заказ №1018 | Клиент 78 | Отделение 308 | Июнь
-- Клиент не явился
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1018, 78, '40817810004990007801', 25000.00, 308, 7, 1, '2025-06-18 14:30:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1018, 'ABS-BLK-10018', 25000.00, '2025-06-18 14:32:00', '2025-06-19 18:00:00', 3)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1018, 'RKO-DLV-20018', '2025-06-18 15:00:00', '2025-06-18 17:00:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate])
VALUES
(1018, 1, '2025-06-18 14:30:00'),
(1018, 2, '2025-06-18 14:32:00'),
(1018, 3, '2025-06-18 15:00:00'),
(1018, 4, '2025-06-18 17:00:00'),
(1018, 7, '2025-06-19 18:00:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate])
VALUES
(1018, 78,  1, 1, '2025-06-18 14:30:00'),
(1018, 78,  1, 2, '2025-06-18 17:00:00'),
(1018, 123, 2, 2, '2025-06-18 17:00:00'),
(1018, 78,  1, 4, '2025-06-19 18:00:00')


-- Заказ №1019 | Клиент 91 | Отделение 308 | Июнь
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1019, 91, '40817810004990009101', 55000.00, 308, 6, NULL, '2025-06-25 11:30:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1019, 'ABS-BLK-10019', 55000.00, '2025-06-25 11:32:00', '2025-06-25 16:00:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1019, 'RKO-DLV-20019', '2025-06-25 12:00:00', '2025-06-25 15:00:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate])
VALUES
(1019, 1, '2025-06-25 11:30:00'),
(1019, 2, '2025-06-25 11:32:00'),
(1019, 3, '2025-06-25 12:00:00'),
(1019, 4, '2025-06-25 15:00:00'),
(1019, 5, '2025-06-25 15:30:00'),
(1019, 6, '2025-06-25 16:00:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate])
VALUES
(1019, 91,  1, 1, '2025-06-25 11:30:00'),
(1019, 91,  1, 2, '2025-06-25 15:00:00'),
(1019, 123, 2, 2, '2025-06-25 15:00:00'),
(1019, 91,  1, 3, '2025-06-25 16:00:00')


-- Заказ №1020 | Клиент 103 | Отделение 101 | Август
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1020, 103, '40817810004990010301', 85000.00, 101, 6, NULL, '2025-08-22 09:45:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1020, 'ABS-BLK-10020', 85000.00, '2025-08-22 09:47:00', '2025-08-22 15:20:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1020, 'RKO-DLV-20020', '2025-08-22 10:15:00', '2025-08-22 13:30:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate]) 
VALUES
(1020, 1, '2025-08-22 09:45:00'),
(1020, 2, '2025-08-22 09:47:00'),
(1020, 3, '2025-08-22 10:15:00'),
(1020, 4, '2025-08-22 13:30:00'),
(1020, 5, '2025-08-22 14:45:00'),
(1020, 6, '2025-08-22 15:20:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate])
VALUES
(1020, 103, 1, 1, '2025-08-22 09:45:00'),
(1020, 103, 1, 2, '2025-08-22 13:30:00'),
(1020, 90,  2, 2, '2025-08-22 13:30:00'),
(1020, 103, 1, 3, '2025-08-22 15:20:00')


-- Заказ №1021 | Клиент 103 | Отделение 103 | Сентябрь
-- Успешно завершён
INSERT INTO [dbo].[Orders] ([OrderID], [ClientID], [AccountNumber], [Amount], [BranchID], [StatusID], [CancellationReasonID], [CreateDate])
VALUES (1021, 103, '40817810004990010302', 130000.00, 103, 6, NULL, '2025-09-03 10:00:00')

INSERT INTO [dbo].[OrderWriteOff] ([OrderID], [ABSBlockID], [WriteOffAmount], [BlockDate], [CloseDate], [WriteOffStatusID])
VALUES (1021, 'ABS-BLK-10021', 130000.00, '2025-09-03 10:02:00', '2025-09-03 16:10:00', 2)

INSERT INTO [dbo].[OrderDelivery] ([OrderID], [RKODeliveryID], [CreateDate], [DeliveryDate])
VALUES (1021, 'RKO-DLV-20021', '2025-09-03 10:30:00', '2025-09-03 14:00:00')

INSERT INTO [dbo].[OrderHistory] ([OrderID], [StatusID], [CreateDate])
VALUES
(1021, 1, '2025-09-03 10:00:00'),
(1021, 2, '2025-09-03 10:02:00'),
(1021, 3, '2025-09-03 10:30:00'),
(1021, 4, '2025-09-03 14:00:00'),
(1021, 5, '2025-09-03 15:45:00'),
(1021, 6, '2025-09-03 16:10:00')

INSERT INTO [dbo].[OrderNotification] ([OrderID], [RecipientID], [RecipientTypeID], [NotificationTypeID], [SentDate])
VALUES
(1021, 103, 1, 1, '2025-09-03 10:00:00'),
(1021, 103, 1, 2, '2025-09-03 14:00:00'),
(1021, 54,  2, 2, '2025-09-03 14:00:00'),
(1021, 103, 1, 3, '2025-09-03 16:10:00')


COMMIT TRAN