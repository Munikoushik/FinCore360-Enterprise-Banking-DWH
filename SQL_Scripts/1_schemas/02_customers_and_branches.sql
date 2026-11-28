-- Source: uploaded SQL, Query 1.
create table banking.customers
( 
   customer_id BIGINT IDENTITY(1,1) PRIMARY KEY,
   customer_number VARCHAR(20) NOT NULL UNIQUE,

   first_name NVARCHAR(50) NOT NULL,
   last_name NVARCHAR(50) NOT NULL,
   date_of_birth DATE NOT NULL,

   email VARCHAR(150),
   phone_number VARCHAR(20),

    address_line NVARCHAR(200),
    city NVARCHAR(50) NOT NULL,
    state NVARCHAR(50) NOT NULL,
    postal_code VARCHAR(10),

    customer_status VARCHAR(20) NOT NULL
        DEFAULT 'ACTIVE',

    created_at DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    updated_at DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT chk_customer_status
        CHECK (customer_status IN
            ('ACTIVE', 'INACTIVE', 'BLOCKED'))
);
   

CREATE TABLE banking.branches
(
    branch_id INT IDENTITY(1,1) PRIMARY KEY,

    branch_code VARCHAR(20) NOT NULL UNIQUE,

    branch_name NVARCHAR(100) NOT NULL,

    ifsc_code VARCHAR(11) NOT NULL UNIQUE,

    address_line NVARCHAR(200),
    city NVARCHAR(50) NOT NULL,
    state NVARCHAR(50) NOT NULL,
    postal_code VARCHAR(10),

    opened_date DATE NOT NULL,

    branch_status VARCHAR(20) NOT NULL
        DEFAULT 'ACTIVE',

    created_at DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    updated_at DATETIME2(3) NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT chk_branch_status
        CHECK (branch_status IN
            ('ACTIVE', 'INACTIVE', 'CLOSED'))
);
