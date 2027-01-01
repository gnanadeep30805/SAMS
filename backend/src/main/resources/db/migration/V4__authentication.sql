-- Refresh tokens table
CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL,
    token_hash VARCHAR(64) NOT NULL UNIQUE,
    token_family_id UUID NOT NULL,

    issued_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ NOT NULL,

    revoked_at TIMESTAMPTZ,
    revocation_reason VARCHAR(100),

    replaced_by_token_id UUID,

    ip_address INET,
    user_agent TEXT,

    CONSTRAINT fk_refresh_token_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_refresh_token_replacement
        FOREIGN KEY (replaced_by_token_id)
        REFERENCES refresh_tokens(id)
        ON DELETE SET NULL,

    CONSTRAINT chk_refresh_token_expiry
        CHECK (expires_at > issued_at),

    CONSTRAINT chk_refresh_token_revocation
        CHECK (
            revoked_at IS NULL
            OR revoked_at >= issued_at
        ),

    CONSTRAINT chk_refresh_token_hash
        CHECK (token_hash ~ '^[0-9a-f]{64}$'),

    CONSTRAINT chk_refresh_token_replacement
        CHECK (
            replaced_by_token_id IS NULL
            OR replaced_by_token_id <> id
        )
);


-- Login attempts table
CREATE TABLE login_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID,

    login_identifier VARCHAR(255) NOT NULL,

    ip_address INET,
    user_agent TEXT,

    is_successful BOOLEAN NOT NULL DEFAULT FALSE,
    failure_reason VARCHAR(100),

    attempted_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_login_attempt_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE SET NULL,

    CONSTRAINT chk_login_attempt_result
        CHECK (
            (is_successful = TRUE AND failure_reason IS NULL)
            OR
            (is_successful = FALSE AND failure_reason IS NOT NULL)
        )
);


-- Multi-factor authentication table
CREATE TABLE user_mfa (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL UNIQUE,

    encrypted_secret BYTEA NOT NULL,
    encryption_nonce BYTEA NOT NULL,
    encryption_key_version INTEGER NOT NULL DEFAULT 1,

    mfa_method VARCHAR(20) NOT NULL DEFAULT 'TOTP',

    is_enabled BOOLEAN NOT NULL DEFAULT FALSE,

    verified_at TIMESTAMPTZ,
    last_used_at TIMESTAMPTZ,
    last_accepted_time_step BIGINT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_user_mfa_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,

    CONSTRAINT chk_mfa_method
        CHECK (mfa_method IN ('TOTP')),

    CONSTRAINT chk_mfa_nonce_length
        CHECK (OCTET_LENGTH(encryption_nonce) = 12),

    CONSTRAINT chk_mfa_ciphertext_length
        CHECK (OCTET_LENGTH(encrypted_secret) > 16),

    CONSTRAINT chk_mfa_key_version
        CHECK (encryption_key_version > 0),

    CONSTRAINT chk_mfa_verification
        CHECK (
            is_enabled = FALSE
            OR verified_at IS NOT NULL
        ),

    CONSTRAINT chk_mfa_time_step
        CHECK (
            last_accepted_time_step IS NULL
            OR last_accepted_time_step >= 0
        )
);


-- MFA recovery codes table
CREATE TABLE mfa_recovery_codes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL,

    code_hash VARCHAR(255) NOT NULL,

    used_at TIMESTAMPTZ,
    revoked_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_recovery_code_user
        FOREIGN KEY (user_id)
        REFERENCES user_mfa(user_id)
        ON DELETE CASCADE,

    CONSTRAINT uq_user_recovery_code
        UNIQUE (user_id, code_hash),

    CONSTRAINT chk_recovery_code_used_at
        CHECK (
            used_at IS NULL
            OR used_at >= created_at
        ),

    CONSTRAINT chk_recovery_code_revoked_at
        CHECK (
            revoked_at IS NULL
            OR revoked_at >= created_at
        )
);


-- =====================================================
-- Indexes
-- =====================================================

CREATE INDEX idx_refresh_tokens_user
    ON refresh_tokens(user_id);

CREATE INDEX idx_refresh_tokens_family
    ON refresh_tokens(token_family_id);

CREATE INDEX idx_refresh_tokens_expiry
    ON refresh_tokens(expires_at);

CREATE INDEX idx_refresh_tokens_active
    ON refresh_tokens(user_id, expires_at)
    WHERE revoked_at IS NULL;

CREATE INDEX idx_refresh_tokens_replacement
    ON refresh_tokens(replaced_by_token_id);


CREATE INDEX idx_login_attempts_user
    ON login_attempts(user_id, attempted_at DESC);

CREATE INDEX idx_login_attempts_identifier
    ON login_attempts(
        LOWER(login_identifier),
        attempted_at DESC
    );

CREATE INDEX idx_login_attempts_ip
    ON login_attempts(ip_address, attempted_at DESC);

CREATE INDEX idx_login_attempts_failed
    ON login_attempts(
        LOWER(login_identifier),
        attempted_at DESC
    )
    WHERE is_successful = FALSE;


CREATE INDEX idx_mfa_recovery_codes_available
    ON mfa_recovery_codes(user_id)
    WHERE used_at IS NULL
      AND revoked_at IS NULL; 