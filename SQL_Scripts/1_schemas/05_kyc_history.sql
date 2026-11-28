-- Source: uploaded SQL, Query 6.
IF OBJECT_ID('banking.kyc_history', 'U') IS NULL
BEGIN
    CREATE TABLE banking.kyc_history
    (
        kyc_id BIGINT IDENTITY(1,1) PRIMARY KEY,

        customer_id BIGINT NOT NULL,

        kyc_status VARCHAR(20) NOT NULL,

        verification_method VARCHAR(20) NULL,

        verified_at DATETIME2(3) NULL,

        expiry_date DATE NULL,

        effective_from DATETIME2(3) NOT NULL,

        effective_to DATETIME2(3) NULL,

        remarks NVARCHAR(250) NULL,

        created_at DATETIME2(3) NOT NULL
            DEFAULT SYSUTCDATETIME(),

        updated_at DATETIME2(3) NOT NULL
            DEFAULT SYSUTCDATETIME(),

        CONSTRAINT fk_kyc_customer
            FOREIGN KEY (customer_id)
            REFERENCES banking.customers(customer_id),

        CONSTRAINT chk_kyc_status
            CHECK (kyc_status IN
                ('PENDING', 'VERIFIED',
                 'REJECTED', 'EXPIRED')),

        CONSTRAINT chk_verification_method
            CHECK (verification_method IN
                ('DOCUMENT', 'VIDEO', 'IN_PERSON')),

        CONSTRAINT chk_kyc_effective_dates
            CHECK (
                effective_to IS NULL
                OR effective_to > effective_from
            ),

        CONSTRAINT chk_kyc_verified
            CHECK (
                kyc_status <> 'VERIFIED'
                OR (
                    verified_at IS NOT NULL
                    AND verification_method IS NOT NULL
                )
            ),

        CONSTRAINT uq_customer_kyc_period
            UNIQUE (customer_id, effective_from)
    );
END;



IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'ux_current_customer_kyc'
      AND object_id = OBJECT_ID('banking.kyc_history')
)
CREATE UNIQUE INDEX ux_current_customer_kyc
ON banking.kyc_history (customer_id)
WHERE effective_to IS NULL;
