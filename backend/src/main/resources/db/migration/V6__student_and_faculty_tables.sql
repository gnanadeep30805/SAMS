-- 1. Student profiles
CREATE TABLE students (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL UNIQUE,
    department_id UUID NOT NULL,
    batch_id UUID NOT NULL,

    registration_number VARCHAR(50) NOT NULL UNIQUE,
    roll_number VARCHAR(50),

    admission_date DATE NOT NULL,

    student_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_student_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_student_department
        FOREIGN KEY (department_id)
        REFERENCES departments(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_student_batch_department
        FOREIGN KEY (batch_id, department_id)
        REFERENCES batches(id, department_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_student_batch_identity
        UNIQUE (id, batch_id),

    CONSTRAINT chk_student_registration_number
        CHECK (LENGTH(TRIM(registration_number)) > 0),

    CONSTRAINT chk_student_status
        CHECK (
            student_status IN (
                'ACTIVE',
                'INACTIVE',
                'SUSPENDED',
                'GRADUATED',
                'WITHDRAWN'
            )
        )
);


-- 2. Faculty profiles
CREATE TABLE faculty (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL UNIQUE,
    department_id UUID NOT NULL,

    employee_id VARCHAR(50) NOT NULL UNIQUE,

    designation VARCHAR(100),
    specialization VARCHAR(150),

    joining_date DATE,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_faculty_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_faculty_department
        FOREIGN KEY (department_id)
        REFERENCES departments(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_faculty_employee_id
        CHECK (LENGTH(TRIM(employee_id)) > 0)
);


-- 3. Student academic enrollments
CREATE TABLE student_enrollments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL,
    batch_id UUID NOT NULL,
    semester_id UUID NOT NULL,
    section_id UUID NOT NULL,

    enrollment_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

    enrolled_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_enrollment_student_batch
        FOREIGN KEY (student_id, batch_id)
        REFERENCES students(id, batch_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_enrollment_semester_batch
        FOREIGN KEY (semester_id, batch_id)
        REFERENCES semesters(id, batch_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_enrollment_section_batch
        FOREIGN KEY (section_id, batch_id)
        REFERENCES sections(id, batch_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_student_semester_enrollment
        UNIQUE (student_id, semester_id),

    CONSTRAINT uq_enrollment_semester_identity
        UNIQUE (id, semester_id),

    CONSTRAINT chk_enrollment_status
        CHECK (
            enrollment_status IN (
                'ACTIVE',
                'COMPLETED',
                'SUSPENDED',
                'WITHDRAWN'
            )
        ),

    CONSTRAINT chk_enrollment_completion
        CHECK (
            completed_at IS NULL
            OR completed_at >= enrolled_at
        )
);


-- Allow one active academic enrollment per student
CREATE UNIQUE INDEX uq_student_active_enrollment
    ON student_enrollments(student_id)
    WHERE enrollment_status = 'ACTIVE';


-- 4. Student subject enrollments
CREATE TABLE student_subject_enrollments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    enrollment_id UUID NOT NULL,
    semester_id UUID NOT NULL,
    subject_id UUID NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    enrolled_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_subject_enrollment_academic
        FOREIGN KEY (enrollment_id, semester_id)
        REFERENCES student_enrollments(id, semester_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_subject_enrollment_curriculum
        FOREIGN KEY (semester_id, subject_id)
        REFERENCES semester_subjects(semester_id, subject_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_student_subject_enrollment
        UNIQUE (enrollment_id, subject_id)
);


-- 5. Faculty subject assignments
CREATE TABLE faculty_subject_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    faculty_id UUID NOT NULL,

    batch_id UUID NOT NULL,
    semester_id UUID NOT NULL,
    section_id UUID NOT NULL,
    subject_id UUID NOT NULL,

    assigned_by UUID,

    effective_from DATE NOT NULL,
    effective_until DATE,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_faculty_assignment_faculty
        FOREIGN KEY (faculty_id)
        REFERENCES faculty(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_faculty_assignment_semester
        FOREIGN KEY (semester_id, batch_id)
        REFERENCES semesters(id, batch_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_faculty_assignment_section
        FOREIGN KEY (section_id, batch_id)
        REFERENCES sections(id, batch_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_faculty_assignment_subject
        FOREIGN KEY (semester_id, subject_id)
        REFERENCES semester_subjects(semester_id, subject_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_faculty_assignment_assigned_by
        FOREIGN KEY (assigned_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_faculty_assignment_context
        UNIQUE (
            id,
            batch_id,
            semester_id,
            section_id,
            subject_id
        ),

    CONSTRAINT chk_faculty_assignment_dates
        CHECK (
            effective_until IS NULL
            OR effective_until >= effective_from
        )
);


CREATE UNIQUE INDEX uq_active_faculty_subject_assignment
    ON faculty_subject_assignments(
        faculty_id,
        semester_id,
        section_id,
        subject_id
    )
    WHERE is_active = TRUE;


-- Add composite identity for timetable consistency
ALTER TABLE timetables
    ADD CONSTRAINT uq_timetable_academic_context
    UNIQUE (
        id,
        batch_id,
        semester_id,
        section_id,
        subject_id
    );


-- 6. Faculty timetable assignments
CREATE TABLE faculty_timetable_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    faculty_subject_assignment_id UUID NOT NULL,
    timetable_id UUID NOT NULL,

    batch_id UUID NOT NULL,
    semester_id UUID NOT NULL,
    section_id UUID NOT NULL,
    subject_id UUID NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    assigned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_faculty_timetable_subject_assignment
        FOREIGN KEY (
            faculty_subject_assignment_id,
            batch_id,
            semester_id,
            section_id,
            subject_id
        )
        REFERENCES faculty_subject_assignments(
            id,
            batch_id,
            semester_id,
            section_id,
            subject_id
        )
        ON DELETE RESTRICT,

    CONSTRAINT fk_faculty_timetable_schedule
        FOREIGN KEY (
            timetable_id,
            batch_id,
            semester_id,
            section_id,
            subject_id
        )
        REFERENCES timetables(
            id,
            batch_id,
            semester_id,
            section_id,
            subject_id
        )
        ON DELETE RESTRICT,

    CONSTRAINT uq_faculty_timetable_assignment
        UNIQUE (
            faculty_subject_assignment_id,
            timetable_id
        )
);


-- 7. Encrypted facial embeddings
CREATE TABLE facial_embeddings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL,

    encrypted_embedding BYTEA NOT NULL,
    encryption_nonce BYTEA NOT NULL,
    encryption_key_version INTEGER NOT NULL DEFAULT 1,

    model_name VARCHAR(100) NOT NULL,
    model_version VARCHAR(50) NOT NULL,
    preprocessing_version VARCHAR(50) NOT NULL,

    embedding_dimension INTEGER NOT NULL,
    embedding_format VARCHAR(30) NOT NULL DEFAULT 'FLOAT32_LE',

    template_version INTEGER NOT NULL DEFAULT 1,

    quality_score NUMERIC(5,4),

    enrollment_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',

    is_active BOOLEAN NOT NULL DEFAULT FALSE,

    enrolled_by UUID,

    enrolled_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    verified_at TIMESTAMPTZ,
    revoked_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_facial_embedding_student
        FOREIGN KEY (student_id)
        REFERENCES students(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_facial_embedding_enrolled_by
        FOREIGN KEY (enrolled_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_student_template_version
        UNIQUE (student_id, template_version),

    CONSTRAINT chk_embedding_dimension
        CHECK (embedding_dimension > 0),

    CONSTRAINT chk_embedding_format
        CHECK (embedding_format = 'FLOAT32_LE'),

    CONSTRAINT chk_embedding_nonce_length
        CHECK (OCTET_LENGTH(encryption_nonce) = 12),

    CONSTRAINT chk_embedding_ciphertext_length
        CHECK (
            OCTET_LENGTH(encrypted_embedding)
            = embedding_dimension::BIGINT * 4 + 16
        ),

    CONSTRAINT chk_embedding_key_version
        CHECK (encryption_key_version > 0),

    CONSTRAINT chk_embedding_template_version
        CHECK (template_version > 0),

    CONSTRAINT chk_embedding_quality
        CHECK (
            quality_score IS NULL
            OR quality_score BETWEEN 0 AND 1
        ),

    CONSTRAINT chk_embedding_status
        CHECK (
            enrollment_status IN (
                'PENDING',
                'VERIFIED',
                'REJECTED',
                'REVOKED'
            )
        ),

    CONSTRAINT chk_embedding_active
        CHECK (
            NOT is_active
            OR (
                enrollment_status = 'VERIFIED'
                AND verified_at IS NOT NULL
                AND revoked_at IS NULL
            )
        ),

    CONSTRAINT chk_embedding_verified_at
        CHECK (
            verified_at IS NULL
            OR verified_at >= enrolled_at
        ),

    CONSTRAINT chk_embedding_revoked_at
        CHECK (
            revoked_at IS NULL
            OR revoked_at >= enrolled_at
        )
);


-- One active reference template per student
CREATE UNIQUE INDEX uq_student_active_facial_embedding
    ON facial_embeddings(student_id)
    WHERE is_active = TRUE;


-- 8. Student ID card barcode mapping
CREATE TABLE student_id_cards (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL,

    barcode_value VARCHAR(150) NOT NULL UNIQUE,

    card_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

    issued_by UUID,

    issued_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ,
    revoked_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_student_card_student
        FOREIGN KEY (student_id)
        REFERENCES students(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_student_card_issued_by
        FOREIGN KEY (issued_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_student_card_barcode
        CHECK (LENGTH(TRIM(barcode_value)) > 0),

    CONSTRAINT chk_student_card_status
        CHECK (
            card_status IN (
                'ACTIVE',
                'LOST',
                'DAMAGED',
                'EXPIRED',
                'REVOKED'
            )
        ),

    CONSTRAINT chk_student_card_expiry
        CHECK (
            expires_at IS NULL
            OR expires_at > issued_at
        ),

    CONSTRAINT chk_student_card_revocation
        CHECK (
            revoked_at IS NULL
            OR revoked_at >= issued_at
        ),

    CONSTRAINT chk_active_student_card
        CHECK (
            card_status <> 'ACTIVE'
            OR revoked_at IS NULL
        )
);


-- One active ID card per student
CREATE UNIQUE INDEX uq_student_active_id_card
    ON student_id_cards(student_id)
    WHERE card_status = 'ACTIVE';


-- Indexes

CREATE INDEX idx_students_department
    ON students(department_id);

CREATE INDEX idx_students_batch
    ON students(batch_id);

CREATE INDEX idx_students_status
    ON students(student_status);

CREATE INDEX idx_faculty_department
    ON faculty(department_id);

CREATE INDEX idx_student_enrollments_semester
    ON student_enrollments(semester_id);

CREATE INDEX idx_student_enrollments_section
    ON student_enrollments(section_id);

CREATE INDEX idx_student_enrollments_active_section
    ON student_enrollments(section_id, semester_id)
    WHERE enrollment_status = 'ACTIVE';

CREATE INDEX idx_student_subject_enrollments_subject
    ON student_subject_enrollments(subject_id);

CREATE INDEX idx_faculty_assignments_faculty
    ON faculty_subject_assignments(faculty_id);

CREATE INDEX idx_faculty_assignments_section
    ON faculty_subject_assignments(section_id);

CREATE INDEX idx_faculty_assignments_subject
    ON faculty_subject_assignments(subject_id);

CREATE INDEX idx_faculty_assignments_semester
    ON faculty_subject_assignments(semester_id);

CREATE INDEX idx_faculty_timetable_schedule
    ON faculty_timetable_assignments(timetable_id);

CREATE INDEX idx_facial_embeddings_student
    ON facial_embeddings(student_id);

CREATE INDEX idx_student_id_cards_student
    ON student_id_cards(student_id);