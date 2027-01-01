-- =====================================================
-- V9: Audit Logging and Security Events
-- =====================================================


-- 1. Audit chain heads
CREATE TABLE audit_chain_heads (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    chain_name VARCHAR(100) NOT NULL UNIQUE,

    last_sequence_number BIGINT NOT NULL DEFAULT 0,

    last_entry_hash VARCHAR(64) NOT NULL
        DEFAULT REPEAT('0', 64),

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_audit_chain_sequence
        CHECK (last_sequence_number >= 0),

    CONSTRAINT chk_audit_chain_hash
        CHECK (last_entry_hash ~ '^[0-9a-f]{64}$'),

    CONSTRAINT chk_audit_chain_genesis
        CHECK (
            last_sequence_number <> 0
            OR last_entry_hash = REPEAT('0', 64)
        )
);


-- 2. Tamper-evident audit logs
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    chain_id UUID NOT NULL,
    sequence_number BIGINT NOT NULL,

    actor_user_id UUID,
    department_id UUID,

    actor_type VARCHAR(20) NOT NULL,

    actor_role VARCHAR(50),

    event_category VARCHAR(40) NOT NULL,
    event_action VARCHAR(100) NOT NULL,

    resource_type VARCHAR(100),
    resource_id UUID,

    event_outcome VARCHAR(20) NOT NULL,

    event_description TEXT NOT NULL,

    event_metadata JSONB NOT NULL DEFAULT '{}'::JSONB,

    ip_address INET,
    user_agent TEXT,

    request_id UUID,
    correlation_id UUID,

    previous_hash VARCHAR(64) NOT NULL,
    entry_hash VARCHAR(64) NOT NULL,

    hash_algorithm VARCHAR(30) NOT NULL
        DEFAULT 'HMAC-SHA-256',

    hash_key_version INTEGER NOT NULL DEFAULT 1,

    canonicalization_version INTEGER NOT NULL DEFAULT 1,

    occurred_at TIMESTAMPTZ NOT NULL,

    recorded_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_audit_log_chain
        FOREIGN KEY (chain_id)
        REFERENCES audit_chain_heads(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_audit_log_actor
        FOREIGN KEY (actor_user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_audit_log_department
        FOREIGN KEY (department_id)
        REFERENCES departments(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_audit_chain_sequence
        UNIQUE (chain_id, sequence_number),

    CONSTRAINT uq_audit_chain_entry_hash
        UNIQUE (chain_id, entry_hash),

    CONSTRAINT uq_audit_checkpoint_identity
        UNIQUE (
            chain_id,
            sequence_number,
            entry_hash
        ),

    CONSTRAINT chk_audit_sequence
        CHECK (sequence_number > 0),

    CONSTRAINT chk_audit_actor_type
        CHECK (
            actor_type IN (
                'USER',
                'SYSTEM',
                'IOT_DEVICE',
                'ANONYMOUS'
            )
        ),

    CONSTRAINT chk_audit_actor_identity
        CHECK (
            actor_type <> 'USER'
            OR actor_user_id IS NOT NULL
        ),

    CONSTRAINT chk_audit_event_category
        CHECK (
            event_category IN (
                'AUTHENTICATION',
                'AUTHORIZATION',
                'USER_MANAGEMENT',
                'ROLE_MANAGEMENT',
                'DEPARTMENT_MANAGEMENT',
                'ACADEMIC_MANAGEMENT',
                'BIOMETRIC_MANAGEMENT',
                'ATTENDANCE',
                'SYNCHRONIZATION',
                'IOT',
                'SECURITY',
                'CONFIGURATION',
                'DATA_ACCESS',
                'SYSTEM'
            )
        ),

    CONSTRAINT chk_audit_event_outcome
        CHECK (
            event_outcome IN (
                'SUCCESS',
                'FAILURE',
                'DENIED',
                'ERROR'
            )
        ),

    CONSTRAINT chk_audit_previous_hash
        CHECK (previous_hash ~ '^[0-9a-f]{64}$'),

    CONSTRAINT chk_audit_entry_hash
        CHECK (entry_hash ~ '^[0-9a-f]{64}$'),

    CONSTRAINT chk_audit_hash_algorithm
        CHECK (hash_algorithm = 'HMAC-SHA-256'),

    CONSTRAINT chk_audit_hash_key_version
        CHECK (hash_key_version > 0),

    CONSTRAINT chk_audit_canonicalization_version
        CHECK (canonicalization_version > 0),

    CONSTRAINT chk_audit_metadata
        CHECK (JSONB_TYPEOF(event_metadata) = 'object'),

    CONSTRAINT chk_audit_genesis_entry
        CHECK (
            sequence_number <> 1
            OR previous_hash = REPEAT('0', 64)
        ),

    CONSTRAINT chk_audit_event_action
        CHECK (LENGTH(TRIM(event_action)) > 0)
);


-- 3. Audit chain checkpoints
CREATE TABLE audit_checkpoints (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    chain_id UUID NOT NULL,

    sequence_number BIGINT NOT NULL,

    checkpoint_hash VARCHAR(64) NOT NULL,

    checkpoint_signature BYTEA NOT NULL,

    signature_algorithm VARCHAR(30) NOT NULL
        DEFAULT 'ES256',

    signing_key_identifier VARCHAR(100) NOT NULL,

    external_reference TEXT,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_checkpoint_audit_entry
        FOREIGN KEY (
            chain_id,
            sequence_number,
            checkpoint_hash
        )
        REFERENCES audit_logs(
            chain_id,
            sequence_number,
            entry_hash
        )
        ON DELETE RESTRICT,

    CONSTRAINT uq_audit_checkpoint_sequence
        UNIQUE (chain_id, sequence_number),

    CONSTRAINT chk_checkpoint_sequence
        CHECK (sequence_number > 0),

    CONSTRAINT chk_checkpoint_hash
        CHECK (checkpoint_hash ~ '^[0-9a-f]{64}$'),

    CONSTRAINT chk_checkpoint_signature
        CHECK (OCTET_LENGTH(checkpoint_signature) = 64),

    CONSTRAINT chk_checkpoint_algorithm
        CHECK (signature_algorithm = 'ES256')
);


-- 4. Security events
CREATE TABLE security_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    audit_log_id UUID,

    user_id UUID,
    department_id UUID,

    event_type VARCHAR(60) NOT NULL,

    severity VARCHAR(20) NOT NULL DEFAULT 'MEDIUM',

    event_title VARCHAR(200) NOT NULL,
    event_description TEXT NOT NULL,

    event_metadata JSONB NOT NULL DEFAULT '{}'::JSONB,

    ip_address INET,
    user_agent TEXT,

    resource_type VARCHAR(100),
    resource_id UUID,

    incident_status VARCHAR(30) NOT NULL DEFAULT 'OPEN',

    assigned_to UUID,
    resolved_by UUID,

    resolution_notes TEXT,

    detected_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    acknowledged_at TIMESTAMPTZ,
    resolved_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_security_event_audit
        FOREIGN KEY (audit_log_id)
        REFERENCES audit_logs(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_security_event_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_security_event_department
        FOREIGN KEY (department_id)
        REFERENCES departments(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_security_event_assignee
        FOREIGN KEY (assigned_to)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_security_event_resolver
        FOREIGN KEY (resolved_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_security_event_type
        CHECK (
            event_type IN (
                'FAILED_LOGIN_THRESHOLD',
                'BRUTE_FORCE_ATTEMPT',
                'UNAUTHORIZED_ACCESS',
                'PRIVILEGE_ESCALATION',
                'CROSS_DEPARTMENT_ACCESS',
                'TOKEN_REUSE',
                'INVALID_TOKEN',
                'MFA_FAILURE',
                'MFA_REPLAY',
                'FACIAL_VERIFICATION_FAILURE',
                'LIVENESS_FAILURE',
                'INVALID_QR_SIGNATURE',
                'EXPIRED_QR_TOKEN',
                'QR_SESSION_MISMATCH',
                'SUSPECTED_QR_REPLAY',
                'DUPLICATE_ATTENDANCE',
                'ATTENDANCE_INTEGRITY_FAILURE',
                'OFFLINE_RECORD_TAMPERING',
                'SYNC_CONFLICT',
                'CLOCK_MANIPULATION',
                'UNAUTHORIZED_IOT_DEVICE',
                'INVALID_BARCODE',
                'AUDIT_INTEGRITY_FAILURE',
                'SUSPICIOUS_ACTIVITY',
                'OTHER'
            )
        ),

    CONSTRAINT chk_security_event_severity
        CHECK (
            severity IN (
                'INFO',
                'LOW',
                'MEDIUM',
                'HIGH',
                'CRITICAL'
            )
        ),

    CONSTRAINT chk_security_event_status
        CHECK (
            incident_status IN (
                'OPEN',
                'ACKNOWLEDGED',
                'INVESTIGATING',
                'RESOLVED',
                'FALSE_POSITIVE'
            )
        ),

    CONSTRAINT chk_security_event_metadata
        CHECK (JSONB_TYPEOF(event_metadata) = 'object'),

    CONSTRAINT chk_security_event_acknowledgement
        CHECK (
            acknowledged_at IS NULL
            OR acknowledged_at >= detected_at
        ),

    CONSTRAINT chk_security_event_resolution
        CHECK (
            (
                incident_status IN (
                    'RESOLVED',
                    'FALSE_POSITIVE'
                )
                AND resolved_at IS NOT NULL
                AND resolved_at >= detected_at
                AND resolved_by IS NOT NULL
                AND resolution_notes IS NOT NULL
            )
            OR
            (
                incident_status NOT IN (
                    'RESOLVED',
                    'FALSE_POSITIVE'
                )
                AND resolved_at IS NULL
                AND resolved_by IS NULL
            )
        )
);


-- 5. Security incident action history
CREATE TABLE security_event_actions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    security_event_id UUID NOT NULL,

    performed_by UUID,

    audit_log_id UUID,

    action_type VARCHAR(40) NOT NULL,

    action_description TEXT NOT NULL,

    action_metadata JSONB NOT NULL DEFAULT '{}'::JSONB,

    performed_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_security_action_event
        FOREIGN KEY (security_event_id)
        REFERENCES security_events(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_security_action_user
        FOREIGN KEY (performed_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_security_action_audit
        FOREIGN KEY (audit_log_id)
        REFERENCES audit_logs(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_security_action_type
        CHECK (
            action_type IN (
                'ACKNOWLEDGED',
                'ASSIGNED',
                'INVESTIGATION_STARTED',
                'ACCOUNT_LOCKED',
                'ACCOUNT_UNLOCKED',
                'SESSION_REVOKED',
                'TOKEN_FAMILY_REVOKED',
                'ACCESS_RESTRICTED',
                'ATTENDANCE_REVIEWED',
                'IOT_DEVICE_DISABLED',
                'NOTE_ADDED',
                'RESOLVED',
                'FALSE_POSITIVE',
                'ESCALATED'
            )
        ),

    CONSTRAINT chk_security_action_metadata
        CHECK (JSONB_TYPEOF(action_metadata) = 'object')
);


-- =====================================================
-- Append-only audit protection
-- =====================================================

CREATE FUNCTION prevent_audit_mutation()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION
        'Modification of append-only audit data is prohibited';

    RETURN NULL;
END;
$$;


CREATE TRIGGER trg_prevent_audit_log_mutation
    BEFORE UPDATE OR DELETE ON audit_logs
    FOR EACH ROW
    EXECUTE FUNCTION prevent_audit_mutation();

CREATE TRIGGER trg_prevent_audit_log_truncate
    BEFORE TRUNCATE ON audit_logs
    FOR EACH STATEMENT
    EXECUTE FUNCTION prevent_audit_mutation();


CREATE TRIGGER trg_prevent_checkpoint_mutation
    BEFORE UPDATE OR DELETE ON audit_checkpoints
    FOR EACH ROW
    EXECUTE FUNCTION prevent_audit_mutation();

CREATE TRIGGER trg_prevent_checkpoint_truncate
    BEFORE TRUNCATE ON audit_checkpoints
    FOR EACH STATEMENT
    EXECUTE FUNCTION prevent_audit_mutation();


CREATE TRIGGER trg_prevent_security_action_mutation
    BEFORE UPDATE OR DELETE ON security_event_actions
    FOR EACH ROW
    EXECUTE FUNCTION prevent_audit_mutation();

CREATE TRIGGER trg_prevent_security_action_truncate
    BEFORE TRUNCATE ON security_event_actions
    FOR EACH STATEMENT
    EXECUTE FUNCTION prevent_audit_mutation();


-- =====================================================
-- Initial audit chain
-- =====================================================

INSERT INTO audit_chain_heads (chain_name)
VALUES ('SAMS_GLOBAL_AUDIT');


-- =====================================================
-- Indexes
-- =====================================================

CREATE INDEX idx_audit_logs_actor
    ON audit_logs(actor_user_id, recorded_at DESC);

CREATE INDEX idx_audit_logs_department
    ON audit_logs(department_id, recorded_at DESC);

CREATE INDEX idx_audit_logs_category
    ON audit_logs(event_category, recorded_at DESC);

CREATE INDEX idx_audit_logs_action
    ON audit_logs(event_action, recorded_at DESC);

CREATE INDEX idx_audit_logs_resource
    ON audit_logs(resource_type, resource_id);

CREATE INDEX idx_audit_logs_request
    ON audit_logs(request_id);

CREATE INDEX idx_audit_logs_correlation
    ON audit_logs(correlation_id);

CREATE INDEX idx_audit_logs_recorded
    ON audit_logs(recorded_at DESC);

CREATE INDEX idx_audit_logs_failures
    ON audit_logs(recorded_at DESC)
    WHERE event_outcome IN ('FAILURE', 'DENIED', 'ERROR');


CREATE INDEX idx_security_events_audit
    ON security_events(audit_log_id);

CREATE INDEX idx_security_events_user
    ON security_events(user_id, detected_at DESC);

CREATE INDEX idx_security_events_department
    ON security_events(department_id, detected_at DESC);

CREATE INDEX idx_security_events_type
    ON security_events(event_type, detected_at DESC);

CREATE INDEX idx_security_events_severity
    ON security_events(severity, detected_at DESC);

CREATE INDEX idx_security_events_status
    ON security_events(incident_status);

CREATE INDEX idx_security_events_assigned
    ON security_events(assigned_to);

CREATE INDEX idx_security_events_unresolved
    ON security_events(severity, detected_at DESC)
    WHERE incident_status IN (
        'OPEN',
        'ACKNOWLEDGED',
        'INVESTIGATING'
    );


CREATE INDEX idx_security_event_actions_event
    ON security_event_actions(
        security_event_id,
        performed_at
    );

CREATE INDEX idx_security_event_actions_user
    ON security_event_actions(performed_by);

CREATE INDEX idx_security_event_actions_audit
    ON security_event_actions(audit_log_id);