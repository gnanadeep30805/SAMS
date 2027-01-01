-- Department assignments table
CREATE TABLE department_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL,
    department_id UUID NOT NULL,
    role_id UUID NOT NULL,

    assigned_by UUID,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    assigned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    revoked_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_department_assignment_user_role
        FOREIGN KEY (user_id, role_id)
        REFERENCES user_roles(user_id, role_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_department_assignment_department
        FOREIGN KEY (department_id)
        REFERENCES departments(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_department_assignment_assigned_by
        FOREIGN KEY (assigned_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_department_assignment_revocation
        CHECK (
            (is_active = TRUE AND revoked_at IS NULL)
            OR
            (is_active = FALSE AND revoked_at IS NOT NULL)
        ),

    CONSTRAINT chk_department_assignment_dates
        CHECK (
            revoked_at IS NULL
            OR revoked_at >= assigned_at
        )
);


-- Prevent duplicate active department assignments
CREATE UNIQUE INDEX uq_active_department_assignment
    ON department_assignments (
        user_id,
        department_id,
        role_id
    )
    WHERE is_active = TRUE;


-- Indexes for department-level authorization
CREATE INDEX idx_department_assignments_user
    ON department_assignments(user_id);

CREATE INDEX idx_department_assignments_department
    ON department_assignments(department_id);

CREATE INDEX idx_department_assignments_role
    ON department_assignments(role_id);

CREATE INDEX idx_department_assignments_assigned_by
    ON department_assignments(assigned_by);

CREATE INDEX idx_department_assignments_active
    ON department_assignments(department_id, role_id)
    WHERE is_active = TRUE;