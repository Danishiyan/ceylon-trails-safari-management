-- Invented sample data. The bookings cover all four statuses.

USE ceylon_trails_demo;

INSERT INTO parks (name, location) VALUES
    ('Yala National Park',      'Southern Province'),
    ('Udawalawe National Park', 'Sabaragamuwa and Uva'),
    ('Wilpattu National Park',  'North Western Province');

INSERT INTO customers (first_name, last_name, email) VALUES
    ('Nadia',  'Perera',   'nadia@example.test'),
    ('Marcus', 'Silva',    'marcus@example.test'),
    ('Sofia',  'Fernando', 'sofia@example.test'),
    ('Ruwan',  'Bandara',  'ruwan@example.test');

INSERT INTO safari_packages (park_id, name, duration_days, price_per_person, max_group_size, active) VALUES
    (1, 'Yala Morning Safari',       1,  60.00, 6, TRUE),
    (2, 'Udawalawe Full Day Safari', 1,  85.00, 8, TRUE),
    (3, 'Wilpattu Weekend Trip',     2, 220.00, 6, TRUE),
    (1, 'Yala Night Trail',          1,  95.00, 4, FALSE);

INSERT INTO bookings
    (booking_reference, customer_id, package_id, trip_date, participants, total_price, amount_paid, status) VALUES
    ('CT-DEMO-1', 1, 1, '2027-03-05', 2, 120.00, 120.00, 'CONFIRMED'),
    ('CT-DEMO-2', 2, 2, '2027-03-10', 4, 340.00, 170.00, 'PENDING'),
    ('CT-DEMO-3', 3, 1, '2027-03-05', 3, 180.00,   0.00, 'CANCELLED'),
    ('CT-DEMO-4', 4, 1, '2026-09-15', 3, 180.00, 180.00, 'COMPLETED');
