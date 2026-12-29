-- Booking database for Ceylon Trails, designed for MySQL 8.0.
-- The app creates its own tables with Hibernate. This folder is the same booking idea written directly in SQL.

DROP DATABASE IF EXISTS ceylon_trails_demo;
CREATE DATABASE ceylon_trails_demo CHARACTER SET utf8mb4;
USE ceylon_trails_demo;

-- Two supporting tables, only as large as the foreign keys below need them.

CREATE TABLE parks (
    park_id   BIGINT AUTO_INCREMENT PRIMARY KEY,
    name      VARCHAR(150) NOT NULL,
    location  VARCHAR(150) NOT NULL,
    CONSTRAINT uk_parks_name UNIQUE (name)
);

CREATE TABLE customers (
    customer_id  BIGINT AUTO_INCREMENT PRIMARY KEY,
    first_name   VARCHAR(80)  NOT NULL,
    last_name    VARCHAR(80)  NOT NULL,
    email        VARCHAR(180) NOT NULL,
    CONSTRAINT uk_customers_email UNIQUE (email)
);

-- One park offers many packages, so the foreign key is here, on the "many" side.
CREATE TABLE safari_packages (
    package_id        BIGINT AUTO_INCREMENT PRIMARY KEY,
    park_id           BIGINT        NOT NULL,
    name              VARCHAR(150)  NOT NULL,
    duration_days     INT           NOT NULL,
    price_per_person  DECIMAL(12,2) NOT NULL,
    max_group_size    INT           NOT NULL,
    active            BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_packages_park    FOREIGN KEY (park_id) REFERENCES parks (park_id),
    CONSTRAINT chk_packages_days   CHECK (duration_days >= 1),
    CONSTRAINT chk_packages_price  CHECK (price_per_person > 0),
    CONSTRAINT chk_packages_group  CHECK (max_group_size >= 1)
);

CREATE TABLE bookings (
    booking_id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    booking_reference  VARCHAR(30)   NOT NULL,
    customer_id        BIGINT        NOT NULL,
    package_id         BIGINT        NOT NULL,
    trip_date          DATE          NOT NULL,
    participants       INT           NOT NULL,
    total_price        DECIMAL(12,2) NOT NULL,
    amount_paid        DECIMAL(12,2) NOT NULL DEFAULT 0,
    status             VARCHAR(20)   NOT NULL DEFAULT 'PENDING',
    created_at         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_bookings_reference     UNIQUE (booking_reference),
    CONSTRAINT fk_bookings_customer      FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    CONSTRAINT fk_bookings_package       FOREIGN KEY (package_id)  REFERENCES safari_packages (package_id),
    CONSTRAINT chk_bookings_participants CHECK (participants >= 1),
    CONSTRAINT chk_bookings_paid         CHECK (amount_paid BETWEEN 0 AND total_price),
    CONSTRAINT chk_bookings_status       CHECK (status IN ('PENDING', 'CONFIRMED', 'COMPLETED', 'CANCELLED'))
);

-- The seat check always asks for one package on one date.
CREATE INDEX ix_bookings_package_date ON bookings (package_id, trip_date);
