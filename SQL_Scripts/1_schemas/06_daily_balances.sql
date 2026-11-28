-- Source: uploaded SQL, Query 7.
IF OBJECT_ID('banking.account_balance_daily', 'U') IS NULL
BEGIN
    CREATE TABLE banking.account_balance_daily
    (
        balance_id BIGINT IDENTITY(1,1) PRIMARY KEY,

        account_id BIGINT NOT NULL,

        balance_date DATE NOT NULL,

        opening_balance DECIMAL(18,2) NOT NULL,

        total_debit DECIMAL(18,2) NOT NULL
            DEFAULT 0,

        total_credit DECIMAL(18,2) NOT NULL
            DEFAULT 0,

        closing_balance DECIMAL(18,2) NOT NULL,

        entry_count INT NOT NULL
            DEFAULT 0,

        created_at DATETIME2(3) NOT NULL
            DEFAULT SYSUTCDATETIME(),

        updated_at DATETIME2(3) NOT NULL
            DEFAULT SYSUTCDATETIME(),

        CONSTRAINT fk_balance_account
            FOREIGN KEY (account_id)
            REFERENCES banking.accounts(account_id),

        CONSTRAINT uq_account_balance_date
            UNIQUE (account_id, balance_date),

        CONSTRAINT chk_balance_debit
            CHECK (total_debit >= 0),

        CONSTRAINT chk_balance_credit
            CHECK (total_credit >= 0),

        CONSTRAINT chk_balance_entry_count
            CHECK (entry_count >= 0)
    );
END;
