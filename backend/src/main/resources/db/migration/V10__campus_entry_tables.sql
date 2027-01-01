-- =====================================================
-- V10: IoT Campus Entry Management
-- =====================================================


-- 1. Campus gates
CREATE TABLE campus_gates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    gate_code VARCHAR(30) NOT NULL UNIQUE,
    gate_name VARCHAR(100) NOT NULL,

    location_description TEXT,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_campus_gate_code
        CHECK (LENGTH(TRIM(gate_code)) > 0),

    CONSTRAINT chk_campus_gate_name
        CHECK (LENGTH(TRIM(gate_name)) > 0)
);


-- 2. IoT devices
CREATE TABLE iot_devices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    gate_id UUID NOT NULL,

    device_identifier VARCHAR(100) NOT NULL UNIQUE,
    device_name VARCHAR(100) NOT NULL,

    device_type VARCHAR(40) NOT NULL
        DEFAULT 'BARCODE_SCANNER',

    hardware_version VARCHAR(50),
    firmware_version VARCHAR(50),

    serial_number VARCHAR(100) UNIQUE,

    device_status VARCHAR(20) NOT NULL
        DEFAULT 'PENDING',

    registered_by UUID NOT NULL,

    registered_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    activated_at TIMESTAMPTZ,
    last_seen_at TIMESTAMPTZ,
    disabled_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_iot_device_gate
        FOREIGN KEY (gate_id)
        REFERENCES campus_gates(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_iot_device_registered_by
        FOREIGN KEY (registered_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_iot_device_gate_identity
        UNIQUE (id, gate_id),

    CONSTRAINT chk_iot_device_type
        CHECK (
            device_type IN (
                'BARCODE_SCANNER',
                'GATEWAY'
            )
        ),

    CONSTRAINT chk_iot_device_status
        CHECK (
            device_status IN (
                'PENDING',
                'ACTIVE',
                'DISABLED',
                'REVOKED',
                'MAINTENANCE'
            )
        ),

    CONSTRAINT chk_iot_device_identifier
        CHECK (
            LENGTH(TRIM(device_identifier)) > 0
        ),

    CONSTRAINT chk_iot_device_activation
        CHECK (
            device_status <> 'ACTIVE'
            OR (
                activated_at IS NOT NULL
                AND disabled_at IS NULL
            )
        ),

    CONSTRAINT chk_iot_device_activation_date
        CHECK (
            activated_at IS NULL
            OR activated_at >= registered_at
        ),

    CONSTRAINT chk_iot_device_disabled_date
        CHECK (
            disabled_at IS NULL
            OR disabled_at >= registered_at
        )
);


-- 3. IoT device credentials
CREATE TABLE iot_device_credentials (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    device_id UUID NOT NULL,

    credential_identifier VARCHAR(100)
        NOT NULL UNIQUE,

    credential_version INTEGER NOT NULL DEFAULT 1,

    credential_hash VARCHAR(64) NOT NULL UNIQUE,

    credential_status VARCHAR(20) NOT NULL
        DEFAULT 'ACTIVE',

    issued_by UUID NOT NULL,

    issued_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    expires_at TIMESTAMPTZ NOT NULL,

    last_used_at TIMESTAMPTZ,

    revoked_at TIMESTAMPTZ,
    revocation_reason VARCHAR(255),

    CONSTRAINT fk_iot_credential_device
        FOREIGN KEY (device_id)
        REFERENCES iot_devices(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_iot_credential_issued_by
        FOREIGN KEY (issued_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_iot_credential_version
        UNIQUE (device_id, credential_version),

    CONSTRAINT uq_iot_credential_device_identity
        UNIQUE (id, device_id),

    CONSTRAINT chk_iot_credential_hash
        CHECK (
            credential_hash ~ '^[0-9a-f]{64}$'
        ),

    CONSTRAINT chk_iot_credential_version
        CHECK (credential_version > 0),

    CONSTRAINT chk_iot_credential_status
        CHECK (
            credential_status IN (
                'ACTIVE',
                'EXPIRED',
                'REVOKED'
            )
        ),

    CONSTRAINT chk_iot_credential_expiry
        CHECK (expires_at > issued_at),

    CONSTRAINT chk_iot_credential_revocation
        CHECK (
            (
                credential_status = 'REVOKED'
                AND revoked_at IS NOT NULL
                AND revoked_at >= issued_at
            )
            OR
            (
                credential_status <> 'REVOKED'
                AND revoked_at IS NULL
            )
        )
);


-- 4. IoT device heartbeats
CREATE TABLE iot_device_heartbeats (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    device_id UUID NOT NULL,

    credential_id UUID NOT NULL,

    client_heartbeat_id UUID NOT NULL,

    firmware_version VARCHAR(50),

    uptime_seconds BIGINT,

    queued_scan_count INTEGER NOT NULL DEFAULT 0,

    device_health VARCHAR(20) NOT NULL
        DEFAULT 'HEALTHY',

    health_metadata JSONB NOT NULL
        DEFAULT '{}'::JSONB,

    device_reported_at TIMESTAMPTZ,

    server_received_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_iot_heartbeat_device
        FOREIGN KEY (device_id)
        REFERENCES iot_devices(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_iot_heartbeat_credential
        FOREIGN KEY (credential_id, device_id)
        REFERENCES iot_device_credentials(id, device_id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_iot_device_heartbeat
        UNIQUE (device_id, client_heartbeat_id),

    CONSTRAINT chk_iot_heartbeat_uptime
        CHECK (
            uptime_seconds IS NULL
            OR uptime_seconds >= 0
        ),

    CONSTRAINT chk_iot_heartbeat_queue
        CHECK (queued_scan_count >= 0),

    CONSTRAINT chk_iot_heartbeat_health
        CHECK (
            device_health IN (
                'HEALTHY',
                'DEGRADED',
                'ERROR'
            )
        ),

    CONSTRAINT chk_iot_heartbeat_metadata
        CHECK (
            JSONB_TYPEOF(health_metadata) = 'object'
        )
);


-- 5. Campus entry logs
CREATE TABLE campus_entry_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    device_id UUID NOT NULL,
    gate_id UUID NOT NULL,
    credential_id UUID NOT NULL,

    client_scan_id UUID NOT NULL,

    student_id UUID,
    student_id_card_id UUID,

    barcode_hash VARCHAR(64) NOT NULL,

    entry_date DATE NOT NULL,

    scan_mode VARCHAR(10) NOT NULL
        DEFAULT 'ONLINE',

    scan_status VARCHAR(20) NOT NULL
        DEFAULT 'PENDING',

    failure_reason VARCHAR(255),

    scanned_at TIMESTAMPTZ NOT NULL,

    server_received_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    validated_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_campus_entry_device_gate
        FOREIGN KEY (device_id, gate_id)
        REFERENCES iot_devices(id, gate_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_campus_entry_credential
        FOREIGN KEY (credential_id, device_id)
        REFERENCES iot_device_credentials(id, device_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_campus_entry_student
        FOREIGN KEY (student_id)
        REFERENCES students(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_iot_client_scan
        UNIQUE (device_id, client_scan_id),

    CONSTRAINT uq_campus_entry_identity
        UNIQUE (id, student_id, entry_date),

    CONSTRAINT chk_campus_entry_barcode_hash
        CHECK (
            barcode_hash ~ '^[0-9a-f]{64}$'
        ),

    CONSTRAINT chk_campus_entry_scan_mode
        CHECK (
            scan_mode IN ('ONLINE', 'OFFLINE')
        ),

    CONSTRAINT chk_campus_entry_scan_status
        CHECK (
            scan_status IN (
                'PENDING',
                'ACCEPTED',
                'DUPLICATE',
                'REJECTED'
            )
        ),

    CONSTRAINT chk_campus_entry_card_identity
        CHECK (
            student_id_card_id IS NULL
            OR student_id IS NOT NULL
        ),

    CONSTRAINT chk_campus_entry_accepted
        CHECK (
            scan_status NOT IN ('ACCEPTED', 'DUPLICATE')
            OR (
                student_id IS NOT NULL
                AND student_id_card_id IS NOT NULL
                AND validated_at IS NOT NULL
                AND failure_reason IS NULL
            )
        ),

    CONSTRAINT chk_campus_entry_rejected
        CHECK (
            scan_status <> 'REJECTED'
            OR (
                failure_reason IS NOT NULL
                AND validated_at IS NOT NULL
            )
        ),

    CONSTRAINT chk_campus_entry_validation_time
        CHECK (
            validated_at IS NULL
            OR validated_at >= server_received_at
        )
);


-- Ensure that the scanned card belongs to the student
ALTER TABLE student_id_cards
    ADD CONSTRAINT uq_student_card_identity
    UNIQUE (id, student_id);


ALTER TABLE campus_entry_logs
    ADD CONSTRAINT fk_campus_entry_student_card
    FOREIGN KEY (student_id_card_id, student_id)
    REFERENCES student_id_cards(id, student_id)
    ON DELETE RESTRICT;


-- Allow only one accepted entry per student per day
CREATE UNIQUE INDEX uq_daily_accepted_campus_entry
    ON campus_entry_logs(student_id, entry_date)
    WHERE scan_status = 'ACCEPTED';


-- 6. Daily campus presence
CREATE TABLE campus_presence (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL,

    presence_date DATE NOT NULL,

    first_entry_log_id UUID NOT NULL,

    first_entry_at TIMESTAMPTZ NOT NULL,

    last_scan_at TIMESTAMPTZ NOT NULL,

    successful_scan_count INTEGER NOT NULL DEFAULT 1,

    presence_status VARCHAR(20) NOT NULL
        DEFAULT 'ENTERED',

    invalidated_by UUID,
    invalidated_at TIMESTAMPTZ,

    invalidation_reason TEXT,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_campus_presence_student
        FOREIGN KEY (student_id)
        REFERENCES students(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_campus_presence_entry
        FOREIGN KEY (
            first_entry_log_id,
            student_id,
            presence_date
        )
        REFERENCES campus_entry_logs(
            id,
            student_id,
            entry_date
        )
        ON DELETE RESTRICT,

    CONSTRAINT fk_campus_presence_invalidated_by
        FOREIGN KEY (invalidated_by)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_student_daily_campus_presence
        UNIQUE (student_id, presence_date),

    CONSTRAINT chk_campus_presence_scan_count
        CHECK (successful_scan_count > 0),

    CONSTRAINT chk_campus_presence_scan_dates
        CHECK (last_scan_at >= first_entry_at),

    CONSTRAINT chk_campus_presence_status
        CHECK (
            presence_status IN (
                'ENTERED',
                'INVALIDATED'
            )
        ),

    CONSTRAINT chk_campus_presence_invalidation
        CHECK (
            (
                presence_status = 'INVALIDATED'
                AND invalidated_by IS NOT NULL
                AND invalidated_at IS NOT NULL
                AND invalidation_reason IS NOT NULL
            )
            OR
            (
                presence_status = 'ENTERED'
                AND invalidated_by IS NULL
                AND invalidated_at IS NULL
                AND invalidation_reason IS NULL
            )
        )
);


-- =====================================================
-- V7 integration: attendance and campus presence
-- =====================================================

ALTER TABLE campus_presence
    ADD CONSTRAINT uq_campus_presence_student_identity
    UNIQUE (id, student_id);


ALTER TABLE attendance_records
    ADD COLUMN campus_presence_id UUID;


ALTER TABLE attendance_records
    ADD CONSTRAINT fk_attendance_campus_presence
    FOREIGN KEY (campus_presence_id, student_id)
    REFERENCES campus_presence(id, student_id)
    ON DELETE RESTRICT;


-- =====================================================
-- Indexes
-- =====================================================

CREATE INDEX idx_iot_devices_gate
    ON iot_devices(gate_id);

CREATE INDEX idx_iot_devices_status
    ON iot_devices(device_status);

CREATE INDEX idx_iot_devices_last_seen
    ON iot_devices(last_seen_at);


CREATE INDEX idx_iot_credentials_device
    ON iot_device_credentials(device_id);

CREATE INDEX idx_iot_credentials_expiry
    ON iot_device_credentials(expires_at);

CREATE INDEX idx_iot_credentials_active
    ON iot_device_credentials(device_id, expires_at)
    WHERE credential_status = 'ACTIVE';


CREATE INDEX idx_iot_heartbeats_device
    ON iot_device_heartbeats(
        device_id,
        server_received_at DESC
    );


CREATE INDEX idx_campus_entry_student_date
    ON campus_entry_logs(student_id, entry_date);

CREATE INDEX idx_campus_entry_device_date
    ON campus_entry_logs(device_id, entry_date);

CREATE INDEX idx_campus_entry_gate_date
    ON campus_entry_logs(gate_id, entry_date);

CREATE INDEX idx_campus_entry_card
    ON campus_entry_logs(student_id_card_id);

CREATE INDEX idx_campus_entry_status
    ON campus_entry_logs(scan_status);

CREATE INDEX idx_campus_entry_scanned
    ON campus_entry_logs(scanned_at DESC);

CREATE INDEX idx_campus_entry_rejected
    ON campus_entry_logs(server_received_at DESC)
    WHERE scan_status = 'REJECTED';


CREATE INDEX idx_campus_presence_date
    ON campus_presence(presence_date);

CREATE INDEX idx_campus_presence_status
    ON campus_presence(presence_date, presence_status);

CREATE INDEX idx_campus_presence_first_entry
    ON campus_presence(first_entry_log_id);

CREATE INDEX idx_attendance_campus_presence
    ON attendance_records(campus_presence_id);