-- 1 способ
CREATE OR ALTER VIEW dbo.vw_month
AS
SELECT
	CAST(DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1) AS DATE) AS report_month,
	b.branch_id,
	b.code AS branch_code,
	b.name AS branch_name,
	c.code AS currency_code,
	COUNT(d.delivery_id) AS delivery_count,
	CAST(SUM(d.amount) AS DECIMAL(18,2)) AS delivered_amount
FROM dbo.cash_deliveries d
JOIN dbo.branches b
	ON b.branch_id = d.branch_id
JOIN dbo.currencies c
	ON c.currency_id = d.currency_id
JOIN dbo.delivery_statuses ds
	ON ds.status_id = d.status_id
WHERE
	ds.code = 'DELIVERED'
	AND d.delivered_at IS NOT NULL
	AND YEAR(d.delivered_at) = YEAR(GETDATE())
	AND MONTH(d.delivered_at) = MONTH(GETDATE())
GROUP BY
	b.branch_id,
	b.code,
	b.name,
	c.code;
-- проверка
SELECT *
FROM dbo.vw_month
ORDER BY branch_code, currency_code;

--2 способ
CREATE OR ALTER VIEW dbo.vw_monthh
AS
WITH m AS (
	SELECT
		CAST(DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1) AS DATETIME2(0)) AS dt_from,
		CAST(DATEADD(MONTH, 1, DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)) AS DATETIME2(0)) AS dt_to
)
SELECT
	d.delivery_id,
	d.branch_id,
	b.code AS branch_code,
	b.name AS branch_name,
	d.currency_id,
	c.code AS currency_code,
	d.amount,
	d.delivered_at
FROM dbo.cash_deliveries d
JOIN dbo.branches b
	ON b.branch_id = d.branch_id
JOIN dbo.currencies c
	ON c.currency_id = d.currency_id
JOIN dbo.delivery_statuses ds
	ON ds.status_id = d.status_id
CROSS JOIN m
WHERE
	ds.code = 'DELIVERED'
	AND d.delivered_at IS NOT NULL
	AND d.delivered_at >= m.dt_from
	AND d.delivered_at < m.dt_to;

CREATE OR ALTER VIEW dbo.vw_monthh_sum
AS
SELECT
	CAST(DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1) AS DATE) AS report_month,
	r.branch_id,
	r.branch_code,
	r.branch_name,
	r.currency_code,
	COUNT(*) AS delivery_count,
	CAST(SUM(r.amount) AS DECIMAL(18,2)) AS delivered_amount
FROM dbo.vw_monthh r
GROUP BY
	r.branch_id,
	r.branch_code,
	r.branch_name,
	r.currency_code;
--проверка
SELECT *
FROM dbo.vw_monthh_sum
ORDER BY branch_code, currency_code;

--3 способ с нулл
CREATE OR ALTER VIEW dbo.vw_monthhh_all
AS
WITH m AS (
	SELECT
		CAST(DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1) AS DATETIME2(0)) AS dt_from,
		CAST(DATEADD(MONTH, 1, DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)) AS DATETIME2(0)) AS dt_to
)
SELECT
	CAST(DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1) AS DATE) AS report_month,
	b.branch_id,
	b.code AS branch_code,
	b.name AS branch_name,
	c.code AS currency_code,
	COUNT(d.delivery_id) AS delivery_count,
	CAST(COALESCE(SUM(d.amount), 0) AS DECIMAL(18,2)) AS delivered_amount
FROM dbo.branches b
CROSS JOIN dbo.currencies c
CROSS JOIN m
LEFT JOIN dbo.cash_deliveries d
	ON d.branch_id = b.branch_id
	AND d.currency_id = c.currency_id
	AND d.delivered_at IS NOT NULL
	AND d.delivered_at >= m.dt_from
	AND d.delivered_at < m.dt_to
LEFT JOIN dbo.delivery_statuses ds
	ON ds.status_id = d.status_id
	AND ds.code = 'DELIVERED'
WHERE
	b.is_active = 1
	AND b.cash_service = 1
	AND c.is_active = 1
	AND (d.delivery_id IS NULL OR ds.status_id IS NOT NULL)
GROUP BY
	b.branch_id,
	b.code,
	b.name,
	c.code;

--проверка
SELECT *
FROM dbo.vw_monthhh_all
ORDER BY branch_code, currency_code;