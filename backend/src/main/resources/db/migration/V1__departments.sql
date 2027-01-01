CREATE TABLE departments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    department_code VARCHAR(20) NOT NULL UNIQUE,
    department_name VARCHAR(150) NOT NULL UNIQUE,

    description TEXT,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_department_code
        CHECK (LENGTH(TRIM(department_code)) > 0),

    CONSTRAINT chk_department_name
        CHECK (LENGTH(TRIM(department_name)) > 0)
);