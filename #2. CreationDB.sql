-- Создаем БД
USE master
CREATE DATABASE CashOrder
GO

USE CashOrder
GO
----------------------------------
-- Таблицы с основными сущностями 
----------------------------------

BEGIN TRAN
-- Основная информация по заказам
CREATE TABLE [dbo].[Orders](
	[OrderID] [int] NOT NULL, -- убрал IDENTITY для упрощения вставки данных
	[ClientID] [int] NOT NULL,
	[AccountNumber] [char](20) NOT NULL,
	[Amount] [decimal](18, 2) NOT NULL,
	[BranchID] [int] NOT NULL,
	[StatusID] [tinyint] NOT NULL,
	[CancellationReasonID] [tinyint] NULL,
	[CreateDate] [datetime2](7) NOT NULL,
 CONSTRAINT [PK_Order] PRIMARY KEY ([OrderID])
) 

-- Информация о доставке ДС в отделение от РКО
CREATE TABLE [dbo].[OrderDelivery](
	[OrderID] [int] NOT NULL,
	[RKODeliveryID] [varchar](50) NOT NULL,
	[CreateDate] [datetime2](7) NOT NULL,
	[DeliveryDate] [datetime2](7) NULL,
 CONSTRAINT [PK_OrderDelivery] PRIMARY KEY ([OrderID])
)

-- Хранение истории статусов заказа
CREATE TABLE [dbo].[OrderHistory](
	[HistoryID] [bigint] IDENTITY(1,1) NOT NULL,
	[OrderID] [int] NOT NULL,
	[StatusID] [tinyint] NOT NULL,
	[CreateDate] [datetime2](7) NOT NULL,
 CONSTRAINT [PK_OrderStatusHistory] PRIMARY KEY ([HistoryID])
)

-- Информация о списаниях/блокировках ДС на счёте
CREATE TABLE [dbo].[OrderWriteOff](
	[OrderID] [int] NOT NULL,
	[ABSBlockID] [varchar](50) NOT NULL,
	[WriteOffAmount] [decimal](18, 2) NOT NULL,
	[BlockDate] [datetime2](7) NOT NULL,
	[CloseDate] [datetime2](7) NULL,
	[WriteOffStatusID] [tinyint] NOT NULL,
 CONSTRAINT [PK_OrderWriteOff] PRIMARY KEY ([OrderID])
)

-- Информация об отправке уведомлений
CREATE TABLE [dbo].[OrderNotification](
	[NotificationID] [int] IDENTITY(1,1) NOT NULL,
	[OrderID] [int] NOT NULL,
	[RecipientID] [int] NOT NULL,
	[RecipientTypeID] [tinyint] NOT NULL,
	[NotificationTypeID] [tinyint] NOT NULL,
	[SentDate] [datetime2](7) NOT NULL,
 CONSTRAINT [PK_OrderNotification] PRIMARY KEY ([NotificationID])
) 

-- Информация об активных отделениях и руководителях (По сути кэш для хранения ID менеджера)
CREATE TABLE [dbo].[Branch](
	[BranchID] [int] NOT NULL,
	[ManagerID] [int] NOT NULL,
	[IsActive] [bit] NOT NULL,
	[CreateDate] [datetime2](7) NOT NULL,
	[EditDate] [datetime2](7) NOT NULL,
 CONSTRAINT [PK_Branch] PRIMARY KEY ([BranchID])
)
COMMIT TRAN
GO
--------------
-- Справочники
--------------

-- Создаем отдельную схему для справочников чтоб нагляднее было
CREATE SCHEMA dict
GO

BEGIN TRAN
-- Статусы заказа (Используем в таблицах Orders и OrderHistory)
CREATE TABLE [dict].[OrderStatus](
	[OrderStatusID] [tinyint] NOT NULL,
	[StatusCode] [varchar](20) NOT NULL,
	[StatusName] [nvarchar](50) NOT NULL,
	[IsActive] [bit] NOT NULL,
	[CreateDate] [datetime2](7) NOT NULL,
	[EditDate] [datetime2](7) NOT NULL,
	[Description] [nvarchar](max) NULL,
 CONSTRAINT [PK_drOrderStatus] PRIMARY KEY ([OrderStatusID])
) 

-- Статусы списания средств со счёта (используется в OrderWriteOff)
CREATE TABLE [dict].[WriteOffStatus](
	[WriteOffStatusID] [tinyint] NOT NULL,
	[StatusCode] [varchar](20) NOT NULL,
	[StatusName] [nvarchar](50) NOT NULL,
	[IsActive] [bit] NOT NULL,
	[CreateDate] [datetime2](7) NOT NULL,
	[EditDate] [datetime2](7) NOT NULL,
	[Description] [nvarchar](max) NULL,
 CONSTRAINT [PK_drWriteOffStatus] PRIMARY KEY ([WriteOffStatusID])
) 

-- Причины отмены заказов (используется в Orders)
CREATE TABLE [dict].[CancellationReason](
	[CancellationReasonID] [tinyint] NOT NULL,
	[ReasonCode] [varchar](20) NOT NULL,
	[ReasonName] [nvarchar](50) NOT NULL,
	[IsActive] [bit] NOT NULL,
	[CreateDate] [datetime2](7) NOT NULL,
	[EditDate] [datetime2](7) NOT NULL,
	[Description] [nvarchar](max) NULL,
 CONSTRAINT [PK_drCancellationReason] PRIMARY KEY ([CancellationReasonID])
) 

-- Типы уведомлений (используется в OrderNotification)
CREATE TABLE [dict].[NotificationType](
	[NotificationTypeID] [tinyint] NOT NULL,
	[TypeCode] [varchar](20) NOT NULL,
	[TypeName] [nvarchar](50) NOT NULL,
	[IsActive] [bit] NOT NULL,
	[CreateDate] [datetime2](7) NOT NULL,
	[EditDate] [datetime2](7) NOT NULL,
	[Description] [nvarchar](max) NULL,
 CONSTRAINT [PK_drNotificationType] PRIMARY KEY ([NotificationTypeID])
) 

-- Типы получателей уведомлений (используется в OrderNotification)
CREATE TABLE [dict].[RecipientType](
	[RecipientTypeID] [tinyint] NOT NULL,
	[TypeCode] [varchar](20) NOT NULL,
	[TypeName] [nvarchar](50) NOT NULL,
	[IsActive] [bit] NOT NULL,
	[CreateDate] [datetime2](7) NOT NULL,
	[EditDate] [datetime2](7) NOT NULL,
	[Description] [nvarchar](max) NULL,
 CONSTRAINT [PK_drRecipientType] PRIMARY KEY ([RecipientTypeID])
)
COMMIT TRAN
GO
-----------------------------------------
-- Создаем ключевые связи между таблицами
-----------------------------------------

BEGIN TRAN
-- Связь Orders - Branch
ALTER TABLE dbo.[Orders]
    ADD CONSTRAINT FK_Order_Branch
    FOREIGN KEY (BranchID) REFERENCES dbo.Branch(BranchID);

-- Связь Orders - dict.OrderStatus
ALTER TABLE dbo.[Orders]
    ADD CONSTRAINT FK_Order_OrderStatus
    FOREIGN KEY (StatusID) REFERENCES dict.OrderStatus(OrderStatusID);

-- Связь Orders - dict.CancellationReason
ALTER TABLE dbo.[Orders]
    ADD CONSTRAINT FK_Order_CancellationReason
    FOREIGN KEY (CancellationReasonID) REFERENCES dict.CancellationReason(CancellationReasonID);

-- Связь OrderHistory - Orders
ALTER TABLE dbo.OrderHistory
    ADD CONSTRAINT FK_OrderHistory_Order
    FOREIGN KEY (OrderID) REFERENCES dbo.[Orders](OrderID);

-- Связь OrderHistory - dict.OrderStatus
ALTER TABLE dbo.OrderHistory
    ADD CONSTRAINT FK_OrderHistory_OrderStatus
    FOREIGN KEY (StatusID) REFERENCES dict.OrderStatus(OrderStatusID);

-- Связь OrderWriteOff - Orders
ALTER TABLE dbo.OrderWriteOff
    ADD CONSTRAINT FK_OrderWriteOff_Order
    FOREIGN KEY (OrderID) REFERENCES dbo.[Orders](OrderID);

-- Связь OrderWriteOff - dict.WriteOffStatus
ALTER TABLE dbo.OrderWriteOff
    ADD CONSTRAINT FK_OrderWriteOff_WriteOffStatus
    FOREIGN KEY (WriteOffStatusID) REFERENCES dict.WriteOffStatus(WriteOffStatusID);

-- Связь OrderDelivery - Orders
ALTER TABLE dbo.OrderDelivery
    ADD CONSTRAINT FK_OrderDelivery_Order
    FOREIGN KEY (OrderID) REFERENCES dbo.[Orders](OrderID);

-- Связь OrderNotification - Orders
ALTER TABLE dbo.OrderNotification
    ADD CONSTRAINT FK_OrderNotification_Order
    FOREIGN KEY (OrderID) REFERENCES dbo.[Orders](OrderID);

-- Связь OrderNotification - dict.RecipientType
ALTER TABLE dbo.OrderNotification
    ADD CONSTRAINT FK_OrderNotification_RecipientType
    FOREIGN KEY (RecipientTypeID) REFERENCES dict.RecipientType(RecipientTypeID);

-- Связь OrderNotification - dict.NotificationType
ALTER TABLE dbo.OrderNotification
    ADD CONSTRAINT FK_OrderNotification_NotificationType
    FOREIGN KEY (NotificationTypeID) REFERENCES dict.NotificationType(NotificationTypeID);

COMMIT TRAN


-- DROP DATABASE CashOrderTmp







