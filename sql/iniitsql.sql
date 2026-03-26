CREATE TABLE users (
    id          BIGSERIAL PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL
);

CREATE TABLE clients (
    id          BIGSERIAL PRIMARY KEY,
    last_name   VARCHAR(50)  NOT NULL,
    first_name  VARCHAR(50)  NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE operations (
    id              BIGSERIAL PRIMARY KEY,
    client_id       BIGINT        NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    operation_type  VARCHAR(20)   NOT NULL,
    amount          DECIMAL(12,2) NOT NULL,
    rate            DECIMAL(5,4)  NOT NULL,
    duration_months INTEGER,
    result          DECIMAL(12,2),
    status          VARCHAR(20)   NOT NULL DEFAULT 'PENDING',
    created_at      TIMESTAMP     NOT NULL DEFAULT NOW()
);
