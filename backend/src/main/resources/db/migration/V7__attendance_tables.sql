-- =====================================================
-- V7: Attendance Management
-- =====================================================


-- 1. QR signing keys
CREATE TABLE qr_signing_keys (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    key_identifier VARCHAR(100) NOT NULL UNIQUE,

    public_key BYTEA NOT NULL,
    private_key_reference VARCHAR(255),

    algorithm VARCHAR(30) NOT NULL DEFAULT 'ES256',
    key_format VARCHAR(30) NOT NULL DEFAULT 'SPKI_DER',

    key_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

    valid_from TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valid_until TIMESTAMPTZ NOT NULL,

    revoked_at TIMESTAMPTZ,
    revocation_reason VARCHAR(255),

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_qr_key_algorithm
        CHECK (algorithm = 'ES256'),

    CONSTRAINT chk_qr_key_format
        CHECK (key_format = 'SPKI_DER'),

    CONSTRAINT chk_qr_key_status
        CHECK (
            key_status IN (
                'ACTIVE',
                'RETIRED',
                'REVOKED'
            )
        ),

    CONSTRAINT chk_qr_key_validity
        CHECK (valid_until > valid_from),

    CONSTRAINT chk_qr_public_key
        CHECK (OCTET_LENGTH(public_key) > 0),

    CONSTRAINT chk_qr_key_revocation
        CHECK (
            (key_status = 'REVOKED' AND revoked_at IS NOT NULL)
            OR
            (key_status <> 'REVOKED' AND revoked_at IS NULL)
        )
);


-- 2. Attendance sessions
CREATE TABLE attendance_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    faculty_subject_assignment_id UUID NOT NULL,

    batch_id UUID NOT NULL,
    semester_id UUID NOT NULL,
    section_id UUID NOT NULL,
    subject_id UUID NOT NULL,
    classroom_id UUID NOT NULL,

    timetable_id UUID,
    qr_signing_key_id UUID NOT NULL,

    session_date DATE NOT NULL,
    period_number SMALLINT,

    scheduled_start_at TIMESTAMPTZ NOT NULL,
    scheduled_end_at TIMESTAMPTZ NOT NULL,

    opened_at TIMESTAMPTZ,
    closed_at TIMESTAMPTZ,

    attendance_open_at TIMESTAMPTZ NOT NULL,
    attendance_close_at TIMESTAMPTZ NOT NULL,

    qr_validity_seconds SMALLINT NOT NULL DEFAULT 5,

    facial_similarity_threshold NUMERIC(6,5) NOT NULL,

    verification_policy_version VARCHAR(50) NOT NULL,

    offline_allowed BOOLEAN NOT NULL DEFAULT TRUE,

    session_status VARCHAR(20) NOT NULL DEFAULT 'SCHEDULED',

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_attendance_session_assignment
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

    CONSTRAINT fk_attendance_session_timetable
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

    CONSTRAINT fk_attendance_session_classroom
        FOREIGN KEY (classroom_id)
        REFERENCES classrooms(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_session_qr_key
        FOREIGN KEY (qr_signing_key_id)
        REFERENCES qr_signing_keys(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_attendance_session_context
        UNIQUE (id, semester_id, section_id, subject_id),

    CONSTRAINT uq_attendance_session_qr_key
        UNIQUE (id, qr_signing_key_id),

    CONSTRAINT chk_session_schedule
        CHECK (scheduled_end_at > scheduled_start_at),

    CONSTRAINT chk_session_attendance_window
        CHECK (
            attendance_close_at > attendance_open_at
            AND attendance_open_at >= scheduled_start_at
            AND attendance_close_at <= scheduled_end_at
        ),

    CONSTRAINT chk_session_actual_dates
        CHECK (
            closed_at IS NULL
            OR (
                opened_at IS NOT NULL
                AND closed_at >= opened_at
            )
        ),

    CONSTRAINT chk_session_qr_validity
        CHECK (qr_validity_seconds BETWEEN 3 AND 10),

    CONSTRAINT chk_session_similarity_threshold
        CHECK (
            facial_similarity_threshold BETWEEN -1 AND 1
        ),

    CONSTRAINT chk_session_period
        CHECK (
            period_number IS NULL
            OR period_number > 0
        ),

    CONSTRAINT chk_session_status
        CHECK (
            session_status IN (
                'SCHEDULED',
                'ACTIVE',
                'CLOSED',
                'CANCELLED'
            )
        ),

    CONSTRAINT chk_session_lifecycle
        CHECK (
            (
                session_status = 'SCHEDULED'
                AND opened_at IS NULL
                AND closed_at IS NULL
            )
            OR
            (
                session_status = 'ACTIVE'
                AND opened_at IS NOT NULL
                AND closed_at IS NULL
            )
            OR
            (
                session_status = 'CLOSED'
                AND opened_at IS NOT NULL
                AND closed_at IS NOT NULL
            )
            OR
            session_status = 'CANCELLED'
        )
);


-- Prevent duplicate sessions for a scheduled class
CREATE UNIQUE INDEX uq_scheduled_attendance_session
    ON attendance_sessions(timetable_id, session_date)
    WHERE timetable_id IS NOT NULL
      AND session_status <> 'CANCELLED';


-- Allow only one active session per section
CREATE UNIQUE INDEX uq_active_section_attendance_session
    ON attendance_sessions(section_id)
    WHERE session_status = 'ACTIVE';


-- Allow only one active session per classroom
CREATE UNIQUE INDEX uq_active_classroom_attendance_session
    ON attendance_sessions(classroom_id)
    WHERE session_status = 'ACTIVE';


-- 3. Composite identities for attendance consistency
ALTER TABLE student_enrollments
    ADD CONSTRAINT uq_student_enrollment_context
    UNIQUE (
        id,
        student_id,
        semester_id,
        section_id
    );

ALTER TABLE student_subject_enrollments
    ADD CONSTRAINT uq_student_subject_context
    UNIQUE (
        id,
        enrollment_id,
        semester_id,
        subject_id
    );

ALTER TABLE facial_embeddings
    ADD CONSTRAINT uq_facial_embedding_student_identity
    UNIQUE (id, student_id);


-- 4. Attendance records
CREATE TABLE attendance_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    client_record_id UUID NOT NULL UNIQUE,

    session_id UUID NOT NULL,
    student_id UUID NOT NULL,

    enrollment_id UUID NOT NULL,
    student_subject_enrollment_id UUID NOT NULL,

    semester_id UUID NOT NULL,
    section_id UUID NOT NULL,
    subject_id UUID NOT NULL,

    facial_embedding_id UUID NOT NULL,

    qr_signing_key_id UUID NOT NULL,

    qr_nonce VARCHAR(64) NOT NULL,
    qr_token_hash VARCHAR(64) NOT NULL,

    signed_qr_token TEXT NOT NULL,

    qr_issued_at TIMESTAMPTZ NOT NULL,
    qr_expires_at TIMESTAMPTZ NOT NULL,
    qr_scanned_at TIMESTAMPTZ NOT NULL,

    facial_verified_at TIMESTAMPTZ NOT NULL,

    facial_similarity_score NUMERIC(6,5) NOT NULL,
    facial_similarity_threshold NUMERIC(6,5) NOT NULL,

    liveness_score NUMERIC(6,5),
    liveness_passed BOOLEAN NOT NULL,

    facial_verified BOOLEAN NOT NULL,
    qr_verified BOOLEAN NOT NULL,

    verification_policy_version VARCHAR(50) NOT NULL,

    attendance_mode VARCHAR(10) NOT NULL,

    attendance_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',

    validation_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',

    client_recorded_at TIMESTAMPTZ NOT NULL,

    server_received_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    validated_at TIMESTAMPTZ,
    rejection_reason VARCHAR(255),

    record_hash VARCHAR(64) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_attendance_record_session
        FOREIGN KEY (
            session_id,
            semester_id,
            section_id,
            subject_id
        )
        REFERENCES attendance_sessions(
            id,
            semester_id,
            section_id,
            subject_id
        )
        ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_record_enrollment
        FOREIGN KEY (
            enrollment_id,
            student_id,
            semester_id,
            section_id
        )
        REFERENCES student_enrollments(
            id,
            student_id,
            semester_id,
            section_id
        )
        ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_record_subject_enrollment
        FOREIGN KEY (
            student_subject_enrollment_id,
            enrollment_id,
            semester_id,
            subject_id
        )
        REFERENCES student_subject_enrollments(
            id,
            enrollment_id,
            semester_id,
            subject_id
        )
        ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_record_facial_embedding
        FOREIGN KEY (facial_embedding_id, student_id)
        REFERENCES facial_embeddings(id, student_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_record_qr_key
        FOREIGN KEY (session_id, qr_signing_key_id)
        REFERENCES attendance_sessions(id, qr_signing_key_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_student_session_attendance
        UNIQUE (session_id, student_id),

    CONSTRAINT uq_attendance_record_identity
        UNIQUE (id, session_id, student_id),

    CONSTRAINT chk_attendance_mode
        CHECK (
            attendance_mode IN ('ONLINE', 'OFFLINE')
        ),

    CONSTRAINT chk_attendance_status
        CHECK (
            attendance_status IN (
                'PENDING',
                'PRESENT',
                'LATE',
                'ABSENT',
                'EXCUSED',
                'REJECTED'
            )
        ),

    CONSTRAINT chk_attendance_validation_status
        CHECK (
            validation_status IN (
                'PENDING',
                'VERIFIED',
                'REJECTED',
                'CONFLICT'
            )
        ),

    CONSTRAINT chk_attendance_similarity_score
        CHECK (
            facial_similarity_score BETWEEN -1 AND 1
        ),

    CONSTRAINT chk_attendance_similarity_threshold
        CHECK (
            facial_similarity_threshold BETWEEN -1 AND 1
        ),

    CONSTRAINT chk_attendance_liveness_score
        CHECK (
            liveness_score IS NULL
            OR liveness_score BETWEEN 0 AND 1
        ),

    CONSTRAINT chk_attendance_facial_verification
        CHECK (
            NOT facial_verified
            OR facial_similarity_score
                >= facial_similarity_threshold
        ),

    CONSTRAINT chk_attendance_qr_expiry
        CHECK (
            qr_expires_at > qr_issued_at
            AND qr_expires_at - qr_issued_at
                BETWEEN INTERVAL '3 seconds'
                    AND INTERVAL '10 seconds'
        ),

    CONSTRAINT chk_attendance_qr_scan
        CHECK (
            NOT qr_verified
            OR (
                qr_scanned_at >= qr_issued_at
                AND qr_scanned_at <= qr_expires_at
            )
        ),

    CONSTRAINT chk_attendance_verification_sequence
        CHECK (
            facial_verified_at <= qr_scanned_at
            AND qr_scanned_at <= client_recorded_at
        ),

    CONSTRAINT chk_attendance_verified_result
        CHECK (
            validation_status <> 'VERIFIED'
            OR (
                facial_verified = TRUE
                AND liveness_passed = TRUE
                AND qr_verified = TRUE
                AND validated_at IS NOT NULL
            )
        ),

    CONSTRAINT chk_attendance_accepted_status
        CHECK (
            attendance_status NOT IN ('PRESENT', 'LATE')
            OR validation_status = 'VERIFIED'
        ),

    CONSTRAINT chk_attendance_rejection
        CHECK (
            validation_status <> 'REJECTED'
            OR rejection_reason IS NOT NULL
        ),

    CONSTRAINT chk_attendance_record_hash
        CHECK (record_hash ~ '^[0-9a-f]{64}$'),

    CONSTRAINT chk_attendance_qr_token_hash
        CHECK (qr_token_hash ~ '^[0-9a-f]{64}$')
);


-- 5. Attendance verification attempts
CREATE TABLE attendance_verification_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    client_attempt_id UUID NOT NULL UNIQUE,

    session_id UUID NOT NULL,
    student_id UUID NOT NULL,

    attendance_record_id UUID,

    verification_stage VARCHAR(30) NOT NULL,

    verification_result VARCHAR(20) NOT NULL,

    facial_similarity_score NUMERIC(6,5),
    liveness_score NUMERIC(6,5),

    failure_reason VARCHAR(255),

    attendance_mode VARCHAR(10) NOT NULL,

    attempted_at TIMESTAMPTZ NOT NULL,

    server_received_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_verification_attempt_session
        FOREIGN KEY (session_id)
        REFERENCES attendance_sessions(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_verification_attempt_student
        FOREIGN KEY (student_id)
        REFERENCES students(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_verification_attempt_record
        FOREIGN KEY (
            attendance_record_id,
            session_id,
            student_id
        )
        REFERENCES attendance_records(
            id,
            session_id,
            student_id
        )
        ON DELETE RESTRICT,

    CONSTRAINT chk_verification_stage
        CHECK (
            verification_stage IN (
                'ELIGIBILITY',
                'FACIAL',
                'LIVENESS',
                'QR',
                'CAMPUS_ENTRY',
                'RECORD_VALIDATION'
            )
        ),

    CONSTRAINT chk_verification_result
        CHECK (
            verification_result IN (
                'PASSED',
                'FAILED',
                'ERROR'
            )
        ),

    CONSTRAINT chk_verification_attempt_mode
        CHECK (
            attendance_mode IN ('ONLINE', 'OFFLINE')
        ),

    CONSTRAINT chk_verification_failure_reason
        CHECK (
            (
                verification_result = 'PASSED'
                AND failure_reason IS NULL
            )
            OR
            (
                verification_result <> 'PASSED'
                AND failure_reason IS NOT NULL
            )
        ),

    CONSTRAINT chk_attempt_similarity_score
        CHECK (
            facial_similarity_score IS NULL
            OR facial_similarity_score BETWEEN -1 AND 1
        ),

    CONSTRAINT chk_attempt_liveness_score
        CHECK (
            liveness_score IS NULL
            OR liveness_score BETWEEN 0 AND 1
        )
);


-- 6. Authorized attendance corrections
CREATE TABLE attendance_corrections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    session_id UUID NOT NULL,
    student_id UUID NOT NULL,

    attendance_record_id UUID,

    previous_status VARCHAR(20) NOT NULL,
    corrected_status VARCHAR(20) NOT NULL,

    correction_reason TEXT NOT NULL,

    requested_by UUID NOT NULL,
    approved_by UUID,

    correction_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',

    requested_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMPTZ,
    applied_at TIMESTAMPTZ,

    CONSTRAINT fk_attendance_correction_session
        FOREIGN KEY (session_id)
        REFERENCES attendance_sessions(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_correction_student
        FOREIGN KEY (student_id)
        REFERENCES students(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_correction_record
        FOREIGN KEY (
            attendance_record_id,
            session_id,
            student_id
        )
        REFERENCES attendance_records(
            id,
            session_id,
            student_id
        )
        ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_correction_requested_by
        FOREIGN KEY (requested_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_attendance_correction_approved_by
        FOREIGN KEY (approved_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_correction_previous_status
        CHECK (
            previous_status IN (
                'PENDING',
                'PRESENT',
                'LATE',
                'ABSENT',
                'EXCUSED',
                'REJECTED'
            )
        ),

    CONSTRAINT chk_correction_new_status
        CHECK (
            corrected_status IN (
                'PRESENT',
                'LATE',
                'ABSENT',
                'EXCUSED'
            )
        ),

    CONSTRAINT chk_correction_status_change
        CHECK (previous_status <> corrected_status),

    CONSTRAINT chk_correction_reason
        CHECK (
            LENGTH(TRIM(correction_reason)) > 0
        ),

    CONSTRAINT chk_correction_status
        CHECK (
            correction_status IN (
                'PENDING',
                'APPROVED',
                'REJECTED',
                'APPLIED'
            )
        ),

    CONSTRAINT chk_correction_separation_of_duties
        CHECK (
            approved_by IS NULL
            OR approved_by <> requested_by
        ),

    CONSTRAINT chk_correction_review
        CHECK (
            correction_status = 'PENDING'
            OR (
                approved_by IS NOT NULL
                AND reviewed_at IS NOT NULL
                AND reviewed_at >= requested_at
            )
        ),

    CONSTRAINT chk_correction_application
        CHECK (
            (
                correction_status = 'APPLIED'
                AND applied_at IS NOT NULL
                AND applied_at >= reviewed_at
            )
            OR
            (
                correction_status <> 'APPLIED'
                AND applied_at IS NULL
            )
        )
);


-- Prevent multiple pending corrections for the same attendance
CREATE UNIQUE INDEX uq_pending_attendance_correction
    ON attendance_corrections(session_id, student_id)
    WHERE correction_status IN ('PENDING', 'APPROVED');


-- =====================================================
-- Indexes
-- =====================================================

CREATE INDEX idx_qr_signing_keys_status
    ON qr_signing_keys(key_status, valid_until);

CREATE INDEX idx_attendance_sessions_assignment
    ON attendance_sessions(faculty_subject_assignment_id);

CREATE INDEX idx_attendance_sessions_section_date
    ON attendance_sessions(section_id, session_date);

CREATE INDEX idx_attendance_sessions_subject_date
    ON attendance_sessions(subject_id, session_date);

CREATE INDEX idx_attendance_sessions_semester
    ON attendance_sessions(semester_id);

CREATE INDEX idx_attendance_sessions_classroom
    ON attendance_sessions(classroom_id, session_date);

CREATE INDEX idx_attendance_sessions_qr_key
    ON attendance_sessions(qr_signing_key_id);

CREATE INDEX idx_attendance_sessions_active
    ON attendance_sessions(attendance_close_at)
    WHERE session_status = 'ACTIVE';

CREATE INDEX idx_attendance_records_student
    ON attendance_records(student_id, client_recorded_at DESC);

CREATE INDEX idx_attendance_records_subject
    ON attendance_records(student_id, subject_id);

CREATE INDEX idx_attendance_records_enrollment
    ON attendance_records(enrollment_id);

CREATE INDEX idx_attendance_records_validation
    ON attendance_records(validation_status);

CREATE INDEX idx_attendance_records_offline
    ON attendance_records(server_received_at)
    WHERE attendance_mode = 'OFFLINE';

CREATE INDEX idx_verification_attempts_student
    ON attendance_verification_attempts(
        student_id,
        attempted_at DESC
    );

CREATE INDEX idx_verification_attempts_session
    ON attendance_verification_attempts(session_id);

CREATE INDEX idx_verification_attempts_failed
    ON attendance_verification_attempts(
        student_id,
        attempted_at DESC
    )
    WHERE verification_result = 'FAILED';

CREATE INDEX idx_attendance_corrections_student
    ON attendance_corrections(student_id);

CREATE INDEX idx_attendance_corrections_session
    ON attendance_corrections(session_id);

CREATE INDEX idx_attendance_corrections_status
    ON attendance_corrections(correction_status);