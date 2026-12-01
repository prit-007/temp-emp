-- +migrate Up

CREATE TABLE password_resets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL,
    token VARCHAR(255) UNIQUE NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    used BOOLEAN DEFAULT false,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_password_resets_user_id ON password_resets(user_id);
CREATE INDEX idx_password_resets_token ON password_resets(token);
CREATE INDEX idx_password_resets_expires_at ON password_resets(expires_at);

ALTER TABLE password_resets ADD CONSTRAINT fk_password_resets_user_id
    FOREIGN KEY (user_id) REFERENCES employees(id) ON DELETE CASCADE;

-- +migrate Down

DROP TABLE IF EXISTS password_resets;
