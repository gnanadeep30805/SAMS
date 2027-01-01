-- =====================================================
-- V8: Offline Data Synchronization
-- =====================================================


-- 1. Synchronization batches
CREATE TABLE sync_batches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    client_batch_id UUID NOT NULL,

    user_id UUID NOT NULL,

    protocol_version VARCHAR(20) NOT NULL DEFAULT '1.0',
    app_version VARCHAR(50),

    client_created_at TIMESTAMPTZ NOT NULL,

    server_received_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    processing_started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,

    total_records INTEGER NOT NULL,
    accepted_records INTEGER NOT NULL DEFAULT 0,
    duplicate_records INTEGER NOT NULL DEFAULT 0,
    rejected_records INTEGER NOT NULL DEFAULT 0,
    conflict_records INTEGER NOT NULL DEFAULT 0,

    batch_hash VARCHAR(64) NOT NULL,

    sync_status VARCHAR(30) NOT NULL DEFAULT 'RECEIVED',

    failure_reason TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_sync_batch_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_user_client_batch
        UNIQUE (user_id, client_batch_id),

    CONSTRAINT uq_sync_batch_user_identity
        UNIQUE (id, user_id),

    CONSTRAINT chk_sync_batch_total
        CHECK (total_records > 0),

    CONSTRAINT chk_sync_batch_counts
        CHECK (
            accepted_records >= 0
            AND duplicate_records >= 0
            AND rejected_records >= 0
            AND conflict_records >= 0
        ),

    CONSTRAINT chk_sync_batch_processed_count
        CHECK (
            accepted_records::BIGINT
            + duplicate_records
            + rejected_records
            + conflict_records
            <= total_records
        ),

    CONSTRAINT chk_sync_batch_hash
        CHECK (batch_hash ~ '^[0-9a-f]{64}$'),

    CONSTRAINT chk_sync_batch_status
        CHECK (
            sync_status IN (
                'RECEIVED',
                'PROCESSING',
                'COMPLETED',
                'PARTIALLY_COMPLETED',
                'FAILED'
            )
        ),

    CONSTRAINT chk_sync_batch_completion
        CHECK (
            sync_status NOT IN (
                'COMPLETED',
                'PARTIALLY_COMPLETED'
            )
            OR (
                completed_at IS NOT NULL
                AND accepted_records::BIGINT
                    + duplicate_records
                    + rejected_records
                    + conflict_records
                    = total_records
            )
        ),

    CONSTRAINT chk_sync_batch_processing_time
        CHECK (
            processing_started_at IS NULL
            OR processing_started_at >= server_received_at
        ),

    CONSTRAINT chk_sync_batch_completion_time
        CHECK (
            completed_at IS NULL
            OR (
                processing_started_at IS NOT NULL
                AND completed_at >= processing_started_at
            )
        )
);


-- 2. Synchronization records
CREATE TABLE sync_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    sync_batch_id UUID NOT NULL,
    user_id UUID NOT NULL,

    client_record_id UUID NOT NULL,

    record_type VARCHAR(40) NOT NULL DEFAULT 'ATTENDANCE',

    payload_version VARCHAR(20) NOT NULL DEFAULT '1.0',

    payload_hash VARCHAR(64) NOT NULL,

    encrypted_payload BYTEA NOT NULL,
    encryption_nonce BYTEA NOT NULL,
    encryption_key_version INTEGER NOT NULL DEFAULT 1,

    client_recorded_at TIMESTAMPTZ NOT NULL,

    attendance_record_id UUID,

    sync_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',

    error_code VARCHAR(100),
    error_message TEXT,

    retry_count INTEGER NOT NULL DEFAULT 0,

    next_retry_at TIMESTAMPTZ,
    processed_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_sync_record_batch_user
        FOREIGN KEY (sync_batch_id, user_id)
        REFERENCES sync_batches(id, user_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_sync_record_attendance
        FOREIGN KEY (attendance_record_id)
        REFERENCES attendance_records(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_batch_client_record
        UNIQUE (sync_batch_id, client_record_id),

    CONSTRAINT chk_sync_record_type
        CHECK (
            record_type IN (
                'ATTENDANCE',
                'VERIFICATION_ATTEMPT'
            )
        ),

    CONSTRAINT chk_sync_record_payload_hash
        CHECK (payload_hash ~ '^[0-9a-f]{64}$'),

    CONSTRAINT chk_sync_record_nonce
        CHECK (OCTET_LENGTH(encryption_nonce) = 12),

    CONSTRAINT chk_sync_record_ciphertext
        CHECK (OCTET_LENGTH(encrypted_payload) > 16),

    CONSTRAINT chk_sync_record_key_version
        CHECK (encryption_key_version > 0),

    CONSTRAINT chk_sync_record_status
        CHECK (
            sync_status IN (
                'PENDING',
                'PROCESSING',
                'ACCEPTED',
                'DUPLICATE',
                'REJECTED',
                'CONFLICT',
                'RETRY_PENDING'
            )
        ),

    CONSTRAINT chk_sync_record_retry_count
        CHECK (retry_count >= 0),

    CONSTRAINT chk_sync_record_retry_schedule
        CHECK (
            sync_status <> 'RETRY_PENDING'
            OR next_retry_at IS NOT NULL
        ),

    CONSTRAINT chk_sync_record_processing
        CHECK (
            sync_status NOT IN (
                'ACCEPTED',
                'DUPLICATE',
                'REJECTED',
                'CONFLICT'
            )
            OR processed_at IS NOT NULL
        ),

    CONSTRAINT chk_sync_record_attendance_result
        CHECK (
            record_type <> 'ATTENDANCE'
            OR sync_status NOT IN ('ACCEPTED', 'DUPLICATE')
            OR attendance_record_id IS NOT NULL
        ),

    CONSTRAINT chk_sync_record_error
        CHECK (
            sync_status NOT IN (
                'REJECTED',
                'CONFLICT',
                'RETRY_PENDING'
            )
            OR error_code IS NOT NULL
        )
);


-- 3. Synchronization attempts
CREATE TABLE sync_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    sync_batch_id UUID NOT NULL,

    attempt_number INTEGER NOT NULL,

    attempt_status VARCHAR(20) NOT NULL DEFAULT 'STARTED',

    started_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    completed_at TIMESTAMPTZ,

    error_code VARCHAR(100),
    error_message TEXT,

    CONSTRAINT fk_sync_attempt_batch
        FOREIGN KEY (sync_batch_id)
        REFERENCES sync_batches(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_sync_batch_attempt
        UNIQUE (sync_batch_id, attempt_number),

    CONSTRAINT chk_sync_attempt_number
        CHECK (attempt_number > 0),

    CONSTRAINT chk_sync_attempt_status
        CHECK (
            attempt_status IN (
                'STARTED',
                'SUCCESS',
                'PARTIAL',
                'FAILED'
            )
        ),

    CONSTRAINT chk_sync_attempt_completion
        CHECK (
            (
                attempt_status = 'STARTED'
                AND completed_at IS NULL
            )
            OR
            (
                attempt_status <> 'STARTED'
                AND completed_at IS NOT NULL
                AND completed_at >= started_at
            )
        )
);


-- 4. Synchronization conflicts
CREATE TABLE sync_conflicts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    sync_record_id UUID NOT NULL,

    existing_attendance_record_id UUID,

    conflict_type VARCHAR(50) NOT NULL,

    incoming_record_hash VARCHAR(64) NOT NULL,
    existing_record_hash VARCHAR(64),

    conflict_description TEXT NOT NULL,

    resolution_status VARCHAR(30) NOT NULL DEFAULT 'OPEN',

    resolution_action VARCHAR(40),

    resolved_by UUID,
    resolution_notes TEXT,

    detected_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMPTZ,

    CONSTRAINT fk_sync_conflict_record
        FOREIGN KEY (sync_record_id)
        REFERENCES sync_records(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_sync_conflict_attendance
        FOREIGN KEY (existing_attendance_record_id)
        REFERENCES attendance_records(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_sync_conflict_resolved_by
        FOREIGN KEY (resolved_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_sync_conflict_type
        CHECK (
            conflict_type IN (
                'CLIENT_ID_MISMATCH',
                'DUPLICATE_ATTENDANCE',
                'PAYLOAD_MISMATCH',
                'SESSION_STATE_MISMATCH',
                'ACADEMIC_CONTEXT_MISMATCH',
                'TIMESTAMP_MISMATCH',
                'BIOMETRIC_VERSION_MISMATCH',
                'INTEGRITY_FAILURE',
                'OTHER'
            )
        ),

    CONSTRAINT chk_sync_conflict_incoming_hash
        CHECK (
            incoming_record_hash ~ '^[0-9a-f]{64}$'
        ),

    CONSTRAINT chk_sync_conflict_existing_hash
        CHECK (
            existing_record_hash IS NULL
            OR existing_record_hash ~ '^[0-9a-f]{64}$'
        ),

    CONSTRAINT chk_sync_conflict_resolution_status
        CHECK (
            resolution_status IN (
                'OPEN',
                'UNDER_REVIEW',
                'RESOLVED'
            )
        ),

    CONSTRAINT chk_sync_conflict_resolution_action
        CHECK (
            resolution_action IS NULL
            OR resolution_action IN (
                'KEEP_EXISTING',
                'ACCEPT_INCOMING',
                'REJECT_INCOMING',
                'REQUIRE_MANUAL_CORRECTION'
            )
        ),

    CONSTRAINT chk_sync_conflict_resolution
        CHECK (
            (
                resolution_status = 'RESOLVED'
                AND resolved_at IS NOT NULL
                AND resolution_action IS NOT NULL
                AND resolved_at >= detected_at
            )
            OR
            (
                resolution_status <> 'RESOLVED'
                AND resolved_at IS NULL
                AND resolution_action IS NULL
            )
        )
);


-- Prevent duplicate unresolved conflicts
CREATE UNIQUE INDEX uq_open_sync_conflict
    ON sync_conflicts(sync_record_id, conflict_type)
    WHERE resolution_status IN ('OPEN', 'UNDER_REVIEW');


-- 5. Synchronization acknowledgements
CREATE TABLE sync_acknowledgements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    sync_record_id UUID NOT NULL,

    acknowledgement_version INTEGER NOT NULL DEFAULT 1,

    acknowledgement_status VARCHAR(20) NOT NULL,

    acknowledgement_hash VARCHAR(64) NOT NULL,

    acknowledgement_payload JSONB NOT NULL,

    issued_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    client_confirmed_at TIMESTAMPTZ,

    CONSTRAINT fk_sync_acknowledgement_record
        FOREIGN KEY (sync_record_id)
        REFERENCES sync_records(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_sync_acknowledgement_version
        UNIQUE (
            sync_record_id,
            acknowledgement_version
        ),

    CONSTRAINT chk_sync_acknowledgement_version
        CHECK (acknowledgement_version > 0),

    CONSTRAINT chk_sync_acknowledgement_status
        CHECK (
            acknowledgement_status IN (
                'ACCEPTED',
                'DUPLICATE',
                'REJECTED',
                'CONFLICT'
            )
        ),

    CONSTRAINT chk_sync_acknowledgement_hash
        CHECK (
            acknowledgement_hash ~ '^[0-9a-f]{64}$'
        ),

    CONSTRAINT chk_sync_acknowledgement_payload
        CHECK (
            JSONB_TYPEOF(acknowledgement_payload) = 'object'
        ),

    CONSTRAINT chk_sync_acknowledgement_confirmation
        CHECK (
            client_confirmed_at IS NULL
            OR client_confirmed_at >= issued_at
        )
);


-- =====================================================
-- Indexes
-- =====================================================

CREATE INDEX idx_sync_batches_user
    ON sync_batches(user_id, server_received_at DESC);

CREATE INDEX idx_sync_batches_status
    ON sync_batches(sync_status);

CREATE INDEX idx_sync_batches_pending
    ON sync_batches(server_received_at)
    WHERE sync_status IN ('RECEIVED', 'PROCESSING');


CREATE INDEX idx_sync_records_batch
    ON sync_records(sync_batch_id);

CREATE INDEX idx_sync_records_client_identity
    ON sync_records(user_id, record_type, client_record_id);

CREATE INDEX idx_sync_records_attendance
    ON sync_records(attendance_record_id);

CREATE INDEX idx_sync_records_status
    ON sync_records(sync_status);

CREATE INDEX idx_sync_records_pending
    ON sync_records(created_at)
    WHERE sync_status = 'PENDING';

CREATE INDEX idx_sync_records_retry
    ON sync_records(next_retry_at)
    WHERE sync_status = 'RETRY_PENDING';


CREATE INDEX idx_sync_conflicts_attendance
    ON sync_conflicts(existing_attendance_record_id);

CREATE INDEX idx_sync_conflicts_status
    ON sync_conflicts(resolution_status);

CREATE INDEX idx_sync_conflicts_detected
    ON sync_conflicts(detected_at DESC);

CREATE INDEX idx_sync_conflicts_resolved_by
    ON sync_conflicts(resolved_by);


CREATE INDEX idx_sync_acknowledgements_unconfirmed
    ON sync_acknowledgements(issued_at)
    WHERE client_confirmed_at IS NULL;