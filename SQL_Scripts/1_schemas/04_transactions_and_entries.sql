-- Source: uploaded SQL, Query 3.
CREATE TABLE banking.transactions
(
    transaction_id BIGINT IDENTITY(1,1) PRIMARY KEY,

    transaction_number VARCHAR(30) NOT NULL UNIQUE,

    transaction_type VARCHAR(20) NOT NULL,

    transaction_status VARCHAR(20) NOT NULL
        DEFAULT 'PENDING',

    transaction_amount DECIMAL(18,2) NOT NULL,

    currency_code CHAR(3) NOT NULL
        DEFAULT 'INR',

    transaction_timestamp DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    channel VARCHAR(20) NOT NULL,

    original_transaction_id BIGINT NULL,

    failure_reason NVARCHAR(200) NULL,

    description NVARCHAR(250) NULL,

    created_at DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    updated_at DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT fk_original_transaction
        FOREIGN KEY (original_transaction_id)
        REFERENCES banking.transactions(transaction_id),

    CONSTRAINT chk_transaction_type
        CHECK (transaction_type IN
            ('DEPOSIT', 'WITHDRAWAL',
             'TRANSFER', 'REVERSAL')),

    CONSTRAINT chk_transaction_status
        CHECK (transaction_status IN
            ('PENDING', 'POSTED', 'FAILED')),

    CONSTRAINT chk_transaction_amount
        CHECK (transaction_amount > 0),

    CONSTRAINT chk_transaction_currency
        CHECK (currency_code = 'INR'),

    CONSTRAINT chk_transaction_channel
        CHECK (channel IN
            ('ATM', 'BRANCH', 'MOBILE',
             'INTERNET', 'SYSTEM')),

    CONSTRAINT chk_reversal_reference
        CHECK (
            (transaction_type = 'REVERSAL'
             AND original_transaction_id IS NOT NULL)
            OR
            (transaction_type <> 'REVERSAL'
             AND original_transaction_id IS NULL)
        ),

    CONSTRAINT chk_failure_reason
        CHECK (
            (transaction_status = 'FAILED'
             AND failure_reason IS NOT NULL)
            OR
            (transaction_status <> 'FAILED'
             AND failure_reason IS NULL)
        ),

    CONSTRAINT chk_no_self_reversal
        CHECK (
            original_transaction_id IS NULL
            OR original_transaction_id <> transaction_id
        )
);


CREATE TABLE banking.transaction_entries
(
    entry_id BIGINT IDENTITY(1,1) PRIMARY KEY,

    transaction_id BIGINT NOT NULL,

    entry_sequence SMALLINT NOT NULL,

    account_id BIGINT NOT NULL,

    entry_direction VARCHAR(6) NOT NULL,

    amount DECIMAL(18,2) NOT NULL,

    posting_timestamp DATETIME2(3) NOT NULL,

    created_at DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    updated_at DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT fk_entries_transaction
        FOREIGN KEY (transaction_id)
        REFERENCES banking.transactions(transaction_id),

    CONSTRAINT fk_entries_account
        FOREIGN KEY (account_id)
        REFERENCES banking.accounts(account_id),

    CONSTRAINT uq_transaction_entry
        UNIQUE (transaction_id, entry_sequence),

    CONSTRAINT chk_entry_sequence
        CHECK (entry_sequence > 0),

    CONSTRAINT chk_entry_direction
        CHECK (entry_direction IN ('DEBIT', 'CREDIT')),

    CONSTRAINT chk_entry_amount
        CHECK (amount > 0)
);
