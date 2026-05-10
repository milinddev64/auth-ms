CREATE TABLE IF NOT EXISTS user_credentials (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    roles VARCHAR(255) NOT NULL,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_cred_username ON user_credentials (username);

-- Insert a default test user: admin@example.com / password
-- The password is 'password' encoded using BCrypt
INSERT INTO user_credentials (username, password, roles, enabled, created_at)
VALUES ('admin@example.com', '$2a$10$dXJ3SW6G7P50lGmMkkmwe.20cQQubK3.HCGKK25pD5FqQkH.C4iEK', 'ROLE_USER,ROLE_ADMIN', true, CURRENT_TIMESTAMP)
ON CONFLICT (username) DO NOTHING;
