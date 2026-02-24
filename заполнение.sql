BEGIN TRAN;

INSERT INTO dbo.currencies (code, name, is_active)
VALUES
	('RUB', 'Russian Ruble', 1),
	('USD', 'US Dollar', 1),
	('EUR', 'Euro', 1);

INSERT INTO dbo.roles (code, name, is_active)
VALUES
	('MANAGER', 'Branch Manager', 1),
	('CASHIER', 'Cashier', 1),
	('OPERATOR', 'Operator', 1);

INSERT INTO dbo.order_statuses (code, name, is_final, is_active)
VALUES
	('CREATED',            'Order Created',            0, 1),
	('FUNDS_CHECK_FAILED', 'Funds Check Failed',       1, 1),
	('FUNDS_RESERVED',     'Funds Reserved',           0, 1),
	('DELIVERY_REQUESTED', 'Delivery Requested',       0, 1),
	('CASH_DELIVERED',     'Cash Delivered To Branch', 0, 1),
	('READY_FOR_PICKUP',   'Ready For Pickup',         0, 1),
	('COMPLETED',          'Completed',                1, 1),
	('CANCELLED_NO_SHOW',  'Cancelled: No Show',       1, 1),
	('CANCELLED_OTHER',    'Cancelled: Other',         1, 1);

INSERT INTO dbo.cancel_reasons (code, name, is_active)
VALUES
	('NO_SHOW',       'Client did not show up', 1),
	('CLIENT_CANCEL', 'Cancelled by client',    1),
	('OTHER',         'Other reason',           1);

INSERT INTO dbo.delivery_statuses (code, name, is_final, is_active)
VALUES
	('CREATED',     'Delivery Created',     0, 1),
	('IN_PROGRESS', 'Delivery In Progress', 0, 1),
	('DELIVERED',   'Delivered To Branch',  1, 1),
	('CANCELLED',   'Delivery Cancelled',   1, 1);

--отделения 
INSERT INTO dbo.branches (ext_id, code, name, address, phone, cash_service, is_active)
VALUES
	('BR-EXT-001', 'BR001', 'Branch Center', 'Moscow, Lenina 1',    '+74950000001', 1, 1),
	('BR-EXT-002', 'BR002', 'Branch North',  'Moscow, Mira 15',     '+74950000002', 1, 1),
	('BR-EXT-003', 'BR003', 'Branch South',  'Moscow, Tverskaya 7', '+74950000003', 1, 1);

--клиенты 
;WITH n AS (
	SELECT TOP (21) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS num
	FROM sys.all_objects
)
INSERT INTO dbo.clients (ext_id, full_name, phone, email, is_active)
SELECT
	CONCAT('CLI-', RIGHT('000' + CAST(num AS VARCHAR(3)), 3)),
	CONCAT('Client ', num),
	CONCAT('+7900', RIGHT('000000' + CAST(num * 37 AS VARCHAR(6)), 6)),
	CONCAT('client', num, '@mail.test'),
	1
FROM n;

--счета 
DECLARE @rub_id BIGINT = (SELECT currency_id FROM dbo.currencies WHERE code = 'RUB');

INSERT INTO dbo.accounts (client_id, ext_id, account_mask, currency_id, is_active)
SELECT
	c.client_id,
	CONCAT('ACC-', RIGHT('000' + CAST(c.client_id AS VARCHAR(3)), 3)),
	CONCAT('40817********', RIGHT('0000' + CAST(c.client_id AS VARCHAR(4)), 4)),
	@rub_id,
	1
FROM dbo.clients c;

--сотрудники (manager, cashier, operator) 
DECLARE @role_manager BIGINT = (SELECT role_id FROM dbo.roles WHERE code = 'MANAGER');
DECLARE @role_cashier BIGINT = (SELECT role_id FROM dbo.roles WHERE code = 'CASHIER');
DECLARE @role_operator BIGINT = (SELECT role_id FROM dbo.roles WHERE code = 'OPERATOR');

INSERT INTO dbo.employees (branch_id, ext_id, role_id, full_name, work_email, work_phone, is_active)
SELECT
	b.branch_id,
	CONCAT('EMP-M-', b.code),
	@role_manager,
	CONCAT('Manager ', b.code),
	CONCAT('manager_', LOWER(b.code), '@bank.test'),
	CONCAT('+74951', RIGHT('00000' + CAST(b.branch_id AS VARCHAR(5)), 5)),
	1
FROM dbo.branches b;

INSERT INTO dbo.employees (branch_id, ext_id, role_id, full_name, work_email, work_phone, is_active)
SELECT
	b.branch_id,
	CONCAT('EMP-C-', b.code),
	@role_cashier,
	CONCAT('Cashier ', b.code),
	CONCAT('cashier_', LOWER(b.code), '@bank.test'),
	CONCAT('+74952', RIGHT('00000' + CAST(b.branch_id AS VARCHAR(5)), 5)),
	1
FROM dbo.branches b;

INSERT INTO dbo.employees (branch_id, ext_id, role_id, full_name, work_email, work_phone, is_active)
SELECT
	b.branch_id,
	CONCAT('EMP-O-', b.code),
	@role_operator,
	CONCAT('Operator ', b.code),
	CONCAT('operator_', LOWER(b.code), '@bank.test'),
	CONCAT('+74953', RIGHT('00000' + CAST(b.branch_id AS VARCHAR(5)), 5)),
	1
FROM dbo.branches b;

IF OBJECT_ID('tempdb..#branches_num') IS NOT NULL DROP TABLE #branches_num;
SELECT
	b.branch_id,
	b.code,
	ROW_NUMBER() OVER (ORDER BY b.branch_id) AS branch_num
INTO #branches_num
FROM dbo.branches b;

IF OBJECT_ID('tempdb..#branch_staff') IS NOT NULL DROP TABLE #branch_staff;
SELECT
	b.branch_id,
	MAX(CASE WHEN r.code = 'MANAGER' THEN e.employee_id END) AS manager_id,
	MAX(CASE WHEN r.code = 'CASHIER' THEN e.employee_id END) AS cashier_id
INTO #branch_staff
FROM dbo.branches b
JOIN dbo.employees e ON e.branch_id = b.branch_id
JOIN dbo.roles r ON r.role_id = e.role_id
GROUP BY b.branch_id;

-- id статусов 
DECLARE @os_created BIGINT        = (SELECT status_id FROM dbo.order_statuses WHERE code = 'CREATED');
DECLARE @os_failed BIGINT         = (SELECT status_id FROM dbo.order_statuses WHERE code = 'FUNDS_CHECK_FAILED');
DECLARE @os_reserved BIGINT       = (SELECT status_id FROM dbo.order_statuses WHERE code = 'FUNDS_RESERVED');
DECLARE @os_del_req BIGINT        = (SELECT status_id FROM dbo.order_statuses WHERE code = 'DELIVERY_REQUESTED');
DECLARE @os_cash_del BIGINT       = (SELECT status_id FROM dbo.order_statuses WHERE code = 'CASH_DELIVERED');
DECLARE @os_ready BIGINT          = (SELECT status_id FROM dbo.order_statuses WHERE code = 'READY_FOR_PICKUP');
DECLARE @os_completed BIGINT      = (SELECT status_id FROM dbo.order_statuses WHERE code = 'COMPLETED');
DECLARE @os_cancel_no_show BIGINT = (SELECT status_id FROM dbo.order_statuses WHERE code = 'CANCELLED_NO_SHOW');
DECLARE @os_cancel_other BIGINT   = (SELECT status_id FROM dbo.order_statuses WHERE code = 'CANCELLED_OTHER');

DECLARE @cr_no_show BIGINT        = (SELECT reason_id FROM dbo.cancel_reasons WHERE code = 'NO_SHOW');
DECLARE @cr_client_cancel BIGINT  = (SELECT reason_id FROM dbo.cancel_reasons WHERE code = 'CLIENT_CANCEL');

DECLARE @ds_created BIGINT        = (SELECT status_id FROM dbo.delivery_statuses WHERE code = 'CREATED');
DECLARE @ds_in_progress BIGINT    = (SELECT status_id FROM dbo.delivery_statuses WHERE code = 'IN_PROGRESS');
DECLARE @ds_delivered BIGINT      = (SELECT status_id FROM dbo.delivery_statuses WHERE code = 'DELIVERED');
DECLARE @ds_cancelled BIGINT      = (SELECT status_id FROM dbo.delivery_statuses WHERE code = 'CANCELLED');

--заказы
;WITH months AS (
	SELECT 1 AS mon_no UNION ALL
	SELECT 2 UNION ALL
	SELECT 3 UNION ALL
	SELECT 4 UNION ALL
	SELECT 5 UNION ALL
	SELECT 6 UNION ALL
	SELECT 7
),
src AS (
	SELECT
		bn.branch_id,
		bn.code AS branch_code,
		bn.branch_num,
		m.mon_no,
		((bn.branch_num - 1) * 7 + m.mon_no) AS client_num,
		CASE m.mon_no
			WHEN 1 THEN 'COMPLETED'
			WHEN 2 THEN 'READY_FOR_PICKUP'
			WHEN 3 THEN 'CANCELLED_NO_SHOW'
			WHEN 4 THEN 'CANCELLED_OTHER'
			WHEN 5 THEN 'FUNDS_CHECK_FAILED'
			WHEN 6 THEN 'COMPLETED'
			WHEN 7 THEN 'READY_FOR_PICKUP'
		END AS final_status_code
	FROM #branches_num bn
	CROSS JOIN months m
)
INSERT INTO dbo.cash_orders (
	order_no,
	client_id,
	account_id,
	branch_id,
	currency_id,
	amount,
	pickup_date,
	deadline_at,
	status_id,
	manager_id,
	employee_id,
	assigned_at,
	cancel_reason_id,
	cancel_note,
	from_mobile,
	created_at,
	updated_at
)
SELECT
	CONCAT('ORD-', s.branch_code, '-', RIGHT('00' + CAST(s.mon_no AS VARCHAR(2)), 2)) AS order_no,
	c.client_id,
	a.account_id,
	s.branch_id,
	@rub_id,
	CAST(5000 + ABS(CHECKSUM(NEWID())) % 90001 AS DECIMAL(18,2)) AS amount,
	DATEFROMPARTS(2026, s.mon_no, 10 + s.branch_num) AS pickup_date,
	DATEADD(DAY, 3, CAST(DATEFROMPARTS(2026, s.mon_no, 10 + s.branch_num) AS DATETIME2(0))) AS deadline_at,
	CASE s.final_status_code
		WHEN 'COMPLETED' THEN @os_completed
		WHEN 'READY_FOR_PICKUP' THEN @os_ready
		WHEN 'CANCELLED_NO_SHOW' THEN @os_cancel_no_show
		WHEN 'CANCELLED_OTHER' THEN @os_cancel_other
		WHEN 'FUNDS_CHECK_FAILED' THEN @os_failed
	END AS status_id,
	st.manager_id,
	CASE WHEN s.final_status_code = 'FUNDS_CHECK_FAILED' THEN NULL ELSE st.cashier_id END AS employee_id,
	CASE
		WHEN s.final_status_code = 'FUNDS_CHECK_FAILED' THEN NULL
		ELSE DATETIMEFROMPARTS(2026, s.mon_no, 5 + s.branch_num, 10, 30, 0, 0)
	END AS assigned_at,
	CASE
		WHEN s.final_status_code = 'CANCELLED_NO_SHOW' THEN @cr_no_show
		WHEN s.final_status_code = 'CANCELLED_OTHER' THEN @cr_client_cancel
		ELSE NULL
	END AS cancel_reason_id,
	CASE
		WHEN s.final_status_code = 'CANCELLED_NO_SHOW' THEN 'Client did not come'
		WHEN s.final_status_code = 'CANCELLED_OTHER' THEN 'Cancelled by client'
		ELSE NULL
	END AS cancel_note,
	CASE WHEN s.mon_no % 2 = 0 THEN 1 ELSE 0 END AS from_mobile,
	DATETIMEFROMPARTS(2026, s.mon_no, 5 + s.branch_num, 9, 0, 0, 0) AS created_at,
	DATETIMEFROMPARTS(2026, s.mon_no, 5 + s.branch_num, 9, 0, 0, 0) AS updated_at
FROM src s
JOIN dbo.clients c ON c.client_id = s.client_num
JOIN dbo.accounts a ON a.client_id = c.client_id
JOIN #branch_staff st ON st.branch_id = s.branch_id;



--order_status_log, создание заказа
INSERT INTO dbo.order_status_log (
	order_id, from_status_id, to_status_id, changed_at, changed_by, changed_ref, note
)
SELECT
	o.order_id,
	NULL,
	@os_created,
	o.created_at,
	'SYSTEM',
	'SEED',
	'Order created'
FROM dbo.cash_orders o;

-- order_status_log, в тек статус 
INSERT INTO dbo.order_status_log (
	order_id, from_status_id, to_status_id, changed_at, changed_by, changed_ref, note
)
SELECT
	o.order_id,
	@os_created,
	o.status_id,
	COALESCE(o.assigned_at, DATEADD(MINUTE, 5, o.created_at), o.created_at) AS changed_at,
	CASE
		WHEN o.status_id = @os_completed THEN 'EMPLOYEE'
		WHEN o.status_id = @os_failed THEN 'INTEGRATION'
		ELSE 'SYSTEM'
	END AS changed_by,
	CASE
		WHEN o.status_id = @os_completed THEN CAST(o.employee_id AS VARCHAR(100))
		ELSE 'SEED'
	END AS changed_ref,
	CASE
		WHEN o.status_id = @os_completed THEN 'Completed'
		WHEN o.status_id = @os_ready THEN 'Ready for pickup'
		WHEN o.status_id = @os_cancel_no_show THEN 'Cancelled: no show'
		WHEN o.status_id = @os_cancel_other THEN 'Cancelled by client'
		WHEN o.status_id = @os_failed THEN 'Funds check failed'
		ELSE 'Status changed'
	END AS note
FROM dbo.cash_orders o
WHERE o.status_id <> @os_created;

--money_holds
INSERT INTO dbo.money_holds (
	order_id,
	hold_amount,
	hold_status,
	hold_op_id,
	hold_at,
	debit_op_id,
	debit_at,
	release_op_id,
	release_at,
	error_text
)
SELECT
	o.order_id,
	o.amount,
	CASE
		WHEN o.status_id = @os_completed THEN 'DEBITED'
		WHEN o.status_id = @os_ready THEN 'ACTIVE'
		WHEN o.status_id IN (@os_cancel_no_show, @os_cancel_other) THEN 'RELEASED'
		ELSE 'FAILED'
	END AS hold_status,
	CONCAT('HOLD-', o.order_no),
	DATEADD(MINUTE, 5, o.created_at),

	CASE WHEN o.status_id = @os_completed THEN CONCAT('DEBIT-', o.order_no) ELSE NULL END,
	CASE WHEN o.status_id = @os_completed
		THEN DATETIMEFROMPARTS(YEAR(o.pickup_date), MONTH(o.pickup_date), DAY(o.pickup_date), 14, 15, 0, 0)
		ELSE NULL
	END,

	CASE WHEN o.status_id IN (@os_cancel_no_show, @os_cancel_other) THEN CONCAT('REL-', o.order_no) ELSE NULL END,
	CASE
		WHEN o.status_id = @os_cancel_no_show THEN DATEADD(HOUR, 2, o.deadline_at)
		WHEN o.status_id = @os_cancel_other THEN DATEADD(HOUR, 3, o.created_at)
		ELSE NULL
	END,

	NULL
FROM dbo.cash_orders o
WHERE o.status_id <> @os_failed;

-- сash_deliveries 
INSERT INTO dbo.cash_deliveries (
	order_id,
	ext_id,
	amount,
	currency_id,
	branch_id,
	status_id,
	plan_date,
	delivered_at
)
SELECT
	o.order_id,
	CONCAT('DEL-', o.order_no),
	o.amount,
	o.currency_id,
	o.branch_id,
	CASE
		WHEN o.status_id IN (@os_completed, @os_ready, @os_cancel_no_show) THEN @ds_delivered
		WHEN o.status_id = @os_cancel_other THEN @ds_cancelled
		ELSE @ds_created
	END AS delivery_status_id,
	DATEADD(DAY, -1, o.pickup_date) AS plan_date,
	CASE
		WHEN o.status_id IN (@os_completed, @os_ready, @os_cancel_no_show)
			THEN DATETIMEFROMPARTS(YEAR(o.pickup_date), MONTH(o.pickup_date), DAY(o.pickup_date), 8, 30, 0, 0)
		ELSE NULL
	END AS delivered_at
FROM dbo.cash_orders o
WHERE o.status_id <> @os_failed;

--delivery_events 

INSERT INTO dbo.delivery_events (delivery_id, status_id, event_at, ext_event_id, event_text, note)
SELECT
	d.delivery_id,
	@ds_created,
	DATEADD(MINUTE, 1, d.created_at),
	CONCAT('EV-', d.delivery_id, '-01'),
	'Delivery created',
	'SEED'
FROM dbo.cash_deliveries d;

INSERT INTO dbo.delivery_events (delivery_id, status_id, event_at, ext_event_id, event_text, note)
SELECT
	d.delivery_id,
	@ds_in_progress,
	DATEADD(HOUR, 1, d.created_at),
	CONCAT('EV-', d.delivery_id, '-02'),
	'Delivery in progress',
	'SEED'
FROM dbo.cash_deliveries d;

INSERT INTO dbo.delivery_events (delivery_id, status_id, event_at, ext_event_id, event_text, note)
SELECT
	d.delivery_id,
	d.status_id,
	COALESCE(d.delivered_at, DATEADD(HOUR, 3, d.created_at)),
	CONCAT('EV-', d.delivery_id, '-03'),
	CASE
		WHEN d.status_id = @ds_delivered THEN 'Delivered to branch'
		WHEN d.status_id = @ds_cancelled THEN 'Delivery cancelled'
		ELSE 'Final delivery event'
	END,
	'SEED'
FROM dbo.cash_deliveries d;

--cash_issues 
INSERT INTO dbo.cash_issues (
	order_id,
	employee_id,
	amount,
	issue_at,
	doc_no,
	close_op_id,
	close_ok,
	close_at,
	note
)
SELECT
	o.order_id,
	o.employee_id,
	o.amount,
	DATETIMEFROMPARTS(YEAR(o.pickup_date), MONTH(o.pickup_date), DAY(o.pickup_date), 14, 10, 0, 0),
	CONCAT('DOC-', o.order_no),
	CONCAT('CLOSE-', o.order_no),
	1,
	DATETIMEFROMPARTS(YEAR(o.pickup_date), MONTH(o.pickup_date), DAY(o.pickup_date), 14, 15, 0, 0),
	'Cash issued to client'
FROM dbo.cash_orders o
WHERE o.status_id = @os_completed;

COMMIT TRAN;
--проверка на колво строк
SELECT 'currencies' AS table_name, COUNT(*) AS cnt FROM dbo.currencies
UNION ALL SELECT 'roles', COUNT(*) FROM dbo.roles
UNION ALL SELECT 'order_statuses', COUNT(*) FROM dbo.order_statuses
UNION ALL SELECT 'cancel_reasons', COUNT(*) FROM dbo.cancel_reasons
UNION ALL SELECT 'delivery_statuses', COUNT(*) FROM dbo.delivery_statuses
UNION ALL SELECT 'branches', COUNT(*) FROM dbo.branches
UNION ALL SELECT 'clients', COUNT(*) FROM dbo.clients
UNION ALL SELECT 'accounts', COUNT(*) FROM dbo.accounts
UNION ALL SELECT 'employees', COUNT(*) FROM dbo.employees
UNION ALL SELECT 'cash_orders', COUNT(*) FROM dbo.cash_orders
UNION ALL SELECT 'order_status_log', COUNT(*) FROM dbo.order_status_log
UNION ALL SELECT 'money_holds', COUNT(*) FROM dbo.money_holds
UNION ALL SELECT 'cash_deliveries', COUNT(*) FROM dbo.cash_deliveries
UNION ALL SELECT 'delivery_events', COUNT(*) FROM dbo.delivery_events
UNION ALL SELECT 'cash_issues', COUNT(*) FROM dbo.cash_issues
ORDER BY table_name;

--проверка на заполнение
SELECT TOP (10) * FROM dbo.branches;
SELECT TOP (10) * FROM dbo.clients;
SELECT TOP (10) * FROM dbo.accounts;
SELECT TOP (10) * FROM dbo.employees;
SELECT TOP (10) * FROM dbo.cash_orders ORDER BY order_id;
SELECT TOP (10) * FROM dbo.order_status_log ORDER BY log_id;
SELECT TOP (10) * FROM dbo.money_holds ORDER BY hold_id;
SELECT TOP (10) * FROM dbo.cash_deliveries ORDER BY delivery_id;
SELECT TOP (10) * FROM dbo.delivery_events ORDER BY event_id;
SELECT TOP (10) * FROM dbo.cash_issues ORDER BY issue_id;

-- проверка на условие
SELECT
	b.code AS branch_code,
	COUNT(*) AS orders_count
FROM dbo.cash_orders o
JOIN dbo.branches b ON b.branch_id = o.branch_id
GROUP BY b.code
ORDER BY b.code;