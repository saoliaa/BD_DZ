CREATE TABLE dbo.currencies (
    currency_id BIGINT NOT NULL IDENTITY(1,1),
    code VARCHAR(3) NOT NULL,
    name VARCHAR(100) NOT NULL,
    is_active BIT NOT NULL CONSTRAINT df_currencies_is_active DEFAULT (1),
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_currencies_created_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_currencies PRIMARY KEY (currency_id),
    CONSTRAINT uq_currencies_code UNIQUE (code)
);


CREATE TABLE dbo.roles (
    role_id BIGINT NOT NULL IDENTITY(1,1),
    code VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    is_active BIT NOT NULL CONSTRAINT df_roles_is_active DEFAULT (1),
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_roles_created_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_roles PRIMARY KEY (role_id),
    CONSTRAINT uq_roles_code UNIQUE (code)
);

CREATE TABLE dbo.order_statuses (
    status_id BIGINT NOT NULL IDENTITY(1,1),
    code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    is_final BIT NOT NULL CONSTRAINT df_order_statuses_is_final DEFAULT (0),
    is_active BIT NOT NULL CONSTRAINT df_order_statuses_is_active DEFAULT (1),
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_order_statuses_created_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_order_statuses PRIMARY KEY (status_id),
    CONSTRAINT uq_order_statuses_code UNIQUE (code)
);

CREATE TABLE dbo.cancel_reasons (
    reason_id BIGINT NOT NULL IDENTITY(1,1),
    code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    is_active BIT NOT NULL CONSTRAINT df_cancel_reasons_is_active DEFAULT (1),
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_cancel_reasons_created_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_cancel_reasons PRIMARY KEY (reason_id),
    CONSTRAINT uq_cancel_reasons_code UNIQUE (code)
);

CREATE TABLE dbo.delivery_statuses (
    status_id BIGINT NOT NULL IDENTITY(1,1),
    code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    is_final BIT NOT NULL CONSTRAINT df_delivery_statuses_is_final DEFAULT (0),
    is_active BIT NOT NULL CONSTRAINT df_delivery_statuses_is_active DEFAULT (1),
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_delivery_statuses_created_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_delivery_statuses PRIMARY KEY (status_id),
    CONSTRAINT uq_delivery_statuses_code UNIQUE (code)
);

CREATE TABLE dbo.clients (
    client_id BIGINT NOT NULL IDENTITY(1,1),
    ext_id VARCHAR(100) NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(32) NULL,
    email VARCHAR(255) NULL,
    is_active BIT NOT NULL CONSTRAINT df_clients_is_active DEFAULT (1),
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_clients_created_at DEFAULT (SYSDATETIME()),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT df_clients_updated_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_clients PRIMARY KEY (client_id),
    CONSTRAINT uq_clients_ext_id UNIQUE (ext_id)
);

CREATE TABLE dbo.branches (
    branch_id BIGINT NOT NULL IDENTITY(1,1),
    ext_id VARCHAR(100) NOT NULL,
    code VARCHAR(50) NOT NULL,
    name VARCHAR(255) NOT NULL,
    address VARCHAR(500) NOT NULL,
    phone VARCHAR(32) NULL,
    cash_service BIT NOT NULL CONSTRAINT df_branches_cash_service DEFAULT (1),
    is_active BIT NOT NULL CONSTRAINT df_branches_is_active DEFAULT (1),
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_branches_created_at DEFAULT (SYSDATETIME()),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT df_branches_updated_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_branches PRIMARY KEY (branch_id),
    CONSTRAINT uq_branches_ext_id UNIQUE (ext_id),
    CONSTRAINT uq_branches_code UNIQUE (code)
);

CREATE TABLE dbo.accounts (
    account_id BIGINT NOT NULL IDENTITY(1,1),
    client_id BIGINT NOT NULL,
    ext_id VARCHAR(100) NOT NULL,
    account_mask VARCHAR(64) NOT NULL,
    currency_id BIGINT NOT NULL,
    is_active BIT NOT NULL CONSTRAINT df_accounts_is_active DEFAULT (1),
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_accounts_created_at DEFAULT (SYSDATETIME()),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT df_accounts_updated_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_accounts PRIMARY KEY (account_id),
    CONSTRAINT uq_accounts_ext_id UNIQUE (ext_id),
    CONSTRAINT fk_accounts_client
        FOREIGN KEY (client_id) REFERENCES dbo.clients (client_id),
    CONSTRAINT fk_accounts_currency
        FOREIGN KEY (currency_id) REFERENCES dbo.currencies (currency_id)
);

CREATE TABLE dbo.employees (
    employee_id BIGINT NOT NULL IDENTITY(1,1),
    branch_id BIGINT NOT NULL,
    ext_id VARCHAR(100) NOT NULL,
    role_id BIGINT NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    work_email VARCHAR(255) NULL,
    work_phone VARCHAR(32) NULL,
    is_active BIT NOT NULL CONSTRAINT df_employees_is_active DEFAULT (1),
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_employees_created_at DEFAULT (SYSDATETIME()),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT df_employees_updated_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_employees PRIMARY KEY (employee_id),
    CONSTRAINT uq_employees_ext_id UNIQUE (ext_id),
    CONSTRAINT fk_employees_branch
        FOREIGN KEY (branch_id) REFERENCES dbo.branches (branch_id),
    CONSTRAINT fk_employees_role
        FOREIGN KEY (role_id) REFERENCES dbo.roles (role_id)
);

CREATE TABLE dbo.cash_orders (
    order_id BIGINT NOT NULL IDENTITY(1,1),
    order_no VARCHAR(50) NOT NULL,
    client_id BIGINT NOT NULL,
    account_id BIGINT NOT NULL,
    branch_id BIGINT NOT NULL,
    currency_id BIGINT NOT NULL,
    amount DECIMAL(18,2) NOT NULL,
    pickup_date DATE NOT NULL,
    deadline_at DATETIME2(0) NULL,
    status_id BIGINT NOT NULL,
    manager_id BIGINT NULL,
    employee_id BIGINT NULL,
    assigned_at DATETIME2(0) NULL,
    cancel_reason_id BIGINT NULL,
    cancel_note VARCHAR(500) NULL,
    from_mobile BIT NOT NULL CONSTRAINT df_cash_orders_from_mobile DEFAULT (1),
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_cash_orders_created_at DEFAULT (SYSDATETIME()),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT df_cash_orders_updated_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_cash_orders PRIMARY KEY (order_id),
    CONSTRAINT uq_cash_orders_order_no UNIQUE (order_no),
    CONSTRAINT fk_cash_orders_client
        FOREIGN KEY (client_id) REFERENCES dbo.clients (client_id),
    CONSTRAINT fk_cash_orders_account
        FOREIGN KEY (account_id) REFERENCES dbo.accounts (account_id),
    CONSTRAINT fk_cash_orders_branch
        FOREIGN KEY (branch_id) REFERENCES dbo.branches (branch_id),
    CONSTRAINT fk_cash_orders_currency
        FOREIGN KEY (currency_id) REFERENCES dbo.currencies (currency_id),
    CONSTRAINT fk_cash_orders_status
        FOREIGN KEY (status_id) REFERENCES dbo.order_statuses (status_id),
    CONSTRAINT fk_cash_orders_manager
        FOREIGN KEY (manager_id) REFERENCES dbo.employees (employee_id),
    CONSTRAINT fk_cash_orders_employee
        FOREIGN KEY (employee_id) REFERENCES dbo.employees (employee_id),
    CONSTRAINT fk_cash_orders_cancel_reason
        FOREIGN KEY (cancel_reason_id) REFERENCES dbo.cancel_reasons (reason_id)
);

CREATE TABLE dbo.order_status_log (
    log_id BIGINT NOT NULL IDENTITY(1,1),
    order_id BIGINT NOT NULL,
    from_status_id BIGINT NULL,
    to_status_id BIGINT NOT NULL,
    changed_at DATETIME2(0) NOT NULL CONSTRAINT df_order_status_log_changed_at DEFAULT (SYSDATETIME()),
    changed_by VARCHAR(50) NOT NULL,      -- SYSTEM / EMPLOYEE / INTEGRATION
    changed_ref VARCHAR(100) NULL,
    note VARCHAR(500) NULL,
    CONSTRAINT pk_order_status_log PRIMARY KEY (log_id),
    CONSTRAINT fk_order_status_log_order
        FOREIGN KEY (order_id) REFERENCES dbo.cash_orders (order_id),
    CONSTRAINT fk_order_status_log_from_status
        FOREIGN KEY (from_status_id) REFERENCES dbo.order_statuses (status_id),
    CONSTRAINT fk_order_status_log_to_status
        FOREIGN KEY (to_status_id) REFERENCES dbo.order_statuses (status_id)
);

CREATE TABLE dbo.money_holds (
    hold_id BIGINT NOT NULL IDENTITY(1,1),
    order_id BIGINT NOT NULL,
    hold_amount DECIMAL(18,2) NOT NULL,
    hold_status VARCHAR(50) NOT NULL,     -- ACTIVE / DEBITED / RELEASED / FAILED
    hold_op_id VARCHAR(100) NULL,
    hold_at DATETIME2(0) NULL,
    debit_op_id VARCHAR(100) NULL,
    debit_at DATETIME2(0) NULL,
    release_op_id VARCHAR(100) NULL,
    release_at DATETIME2(0) NULL,
    error_text VARCHAR(1000) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_money_holds_created_at DEFAULT (SYSDATETIME()),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT df_money_holds_updated_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_money_holds PRIMARY KEY (hold_id),
    CONSTRAINT uq_money_holds_order_id UNIQUE (order_id),
    CONSTRAINT fk_money_holds_order
        FOREIGN KEY (order_id) REFERENCES dbo.cash_orders (order_id)
);

CREATE TABLE dbo.cash_deliveries (
    delivery_id BIGINT NOT NULL IDENTITY(1,1),
    order_id BIGINT NOT NULL,
    ext_id VARCHAR(100) NULL,
    amount DECIMAL(18,2) NOT NULL,
    currency_id BIGINT NOT NULL,
    branch_id BIGINT NOT NULL,
    status_id BIGINT NOT NULL,
    plan_date DATE NULL,
    delivered_at DATETIME2(0) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_cash_deliveries_created_at DEFAULT (SYSDATETIME()),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT df_cash_deliveries_updated_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_cash_deliveries PRIMARY KEY (delivery_id),
    CONSTRAINT uq_cash_deliveries_order_id UNIQUE (order_id),
    CONSTRAINT fk_cash_deliveries_order
        FOREIGN KEY (order_id) REFERENCES dbo.cash_orders (order_id),
    CONSTRAINT fk_cash_deliveries_currency
        FOREIGN KEY (currency_id) REFERENCES dbo.currencies (currency_id),
    CONSTRAINT fk_cash_deliveries_branch
        FOREIGN KEY (branch_id) REFERENCES dbo.branches (branch_id),
    CONSTRAINT fk_cash_deliveries_status
        FOREIGN KEY (status_id) REFERENCES dbo.delivery_statuses (status_id)
);

CREATE TABLE dbo.delivery_events (
    event_id BIGINT NOT NULL IDENTITY(1,1),
    delivery_id BIGINT NOT NULL,
    status_id BIGINT NOT NULL,
    event_at DATETIME2(0) NOT NULL CONSTRAINT df_delivery_events_event_at DEFAULT (SYSDATETIME()),
    ext_event_id VARCHAR(100) NULL,
    event_text VARCHAR(1000) NULL,
    note VARCHAR(500) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_delivery_events_created_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_delivery_events PRIMARY KEY (event_id),
    CONSTRAINT fk_delivery_events_delivery
        FOREIGN KEY (delivery_id) REFERENCES dbo.cash_deliveries (delivery_id),
    CONSTRAINT fk_delivery_events_status
        FOREIGN KEY (status_id) REFERENCES dbo.delivery_statuses (status_id)
);

CREATE TABLE dbo.cash_issues (
    issue_id BIGINT NOT NULL IDENTITY(1,1),
    order_id BIGINT NOT NULL,
    employee_id BIGINT NOT NULL,
    amount DECIMAL(18,2) NOT NULL,
    issue_at DATETIME2(0) NOT NULL,
    doc_no VARCHAR(100) NULL,
    close_op_id VARCHAR(100) NULL,
    close_ok BIT NOT NULL CONSTRAINT df_cash_issues_close_ok DEFAULT (0),
    close_at DATETIME2(0) NULL,
    note VARCHAR(500) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT df_cash_issues_created_at DEFAULT (SYSDATETIME()),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT df_cash_issues_updated_at DEFAULT (SYSDATETIME()),
    CONSTRAINT pk_cash_issues PRIMARY KEY (issue_id),
    CONSTRAINT uq_cash_issues_order_id UNIQUE (order_id),
    CONSTRAINT fk_cash_issues_order
        FOREIGN KEY (order_id) REFERENCES dbo.cash_orders (order_id),
    CONSTRAINT fk_cash_issues_employee
        FOREIGN KEY (employee_id) REFERENCES dbo.employees (employee_id)
);

-- clients
CREATE INDEX ix_clients_phone ON dbo.clients (phone);
CREATE INDEX ix_clients_email ON dbo.clients (email);

-- branches
CREATE INDEX ix_branches_service_active ON dbo.branches (cash_service, is_active);

-- accounts
CREATE INDEX ix_accounts_client_id ON dbo.accounts (client_id);
CREATE INDEX ix_accounts_currency_id ON dbo.accounts (currency_id);
CREATE INDEX ix_accounts_is_active ON dbo.accounts (is_active);

-- employees
CREATE INDEX ix_employees_branch_id ON dbo.employees (branch_id);
CREATE INDEX ix_employees_role_id ON dbo.employees (role_id);
CREATE INDEX ix_employees_is_active ON dbo.employees (is_active);

-- cash_orders
CREATE INDEX ix_cash_orders_client_id ON dbo.cash_orders (client_id);
CREATE INDEX ix_cash_orders_account_id ON dbo.cash_orders (account_id);
CREATE INDEX ix_cash_orders_branch_id ON dbo.cash_orders (branch_id);
CREATE INDEX ix_cash_orders_currency_id ON dbo.cash_orders (currency_id);
CREATE INDEX ix_cash_orders_status_id ON dbo.cash_orders (status_id);
CREATE INDEX ix_cash_orders_pickup_date ON dbo.cash_orders (pickup_date);
CREATE INDEX ix_cash_orders_branch_status_date ON dbo.cash_orders (branch_id, status_id, pickup_date);
CREATE INDEX ix_cash_orders_created_at ON dbo.cash_orders (created_at);

-- order_status_log
CREATE INDEX ix_order_status_log_order_id ON dbo.order_status_log (order_id);
CREATE INDEX ix_order_status_log_changed_at ON dbo.order_status_log (changed_at);
CREATE INDEX ix_order_status_log_to_status ON dbo.order_status_log (to_status_id);

-- money_holds
CREATE INDEX ix_money_holds_hold_status ON dbo.money_holds (hold_status);
CREATE INDEX ix_money_holds_hold_at ON dbo.money_holds (hold_at);

-- cash_deliveries
CREATE INDEX ix_cash_deliveries_status_id ON dbo.cash_deliveries (status_id);
CREATE INDEX ix_cash_deliveries_branch_id ON dbo.cash_deliveries (branch_id);
CREATE INDEX ix_cash_deliveries_plan_date ON dbo.cash_deliveries (plan_date);

-- delivery_events
CREATE INDEX ix_delivery_events_delivery_id ON dbo.delivery_events (delivery_id);
CREATE INDEX ix_delivery_events_status_id ON dbo.delivery_events (status_id);
CREATE INDEX ix_delivery_events_event_at ON dbo.delivery_events (event_at);

-- cash_issues
CREATE INDEX ix_cash_issues_employee_id ON dbo.cash_issues (employee_id);
CREATE INDEX ix_cash_issues_issue_at ON dbo.cash_issues (issue_at);


CREATE UNIQUE INDEX uq_cash_deliveries_ext_id
    ON dbo.cash_deliveries (ext_id)
    WHERE ext_id IS NOT NULL;


CREATE UNIQUE INDEX uq_delivery_events_ext_event_id
    ON dbo.delivery_events (ext_event_id)
    WHERE ext_event_id IS NOT NULL;


CREATE UNIQUE INDEX uq_cash_issues_close_op_id
    ON dbo.cash_issues (close_op_id)
    WHERE close_op_id IS NOT NULL;
