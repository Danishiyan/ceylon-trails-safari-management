-- Questions the staff of a safari company ask every day.

USE ceylon_trails_demo;

-- 1. Which trips are booked? (joins)
SELECT b.booking_reference, CONCAT(c.first_name, ' ', c.last_name) AS customer, p.name AS package,
       k.name AS park, b.trip_date, b.participants, b.status
  FROM bookings b
  JOIN customers c       ON c.customer_id = b.customer_id
  JOIN safari_packages p ON p.package_id  = b.package_id
  JOIN parks k           ON k.park_id     = p.park_id
 ORDER BY b.trip_date, b.booking_reference;

-- 2. How much has each package earned? LEFT JOIN keeps the packages without a booking in the list.
SELECT p.name AS package, COALESCE(SUM(b.amount_paid), 0) AS paid
  FROM safari_packages p
  LEFT JOIN bookings b ON b.package_id = p.package_id
 GROUP BY p.package_id, p.name
 ORDER BY paid DESC, p.name;

-- 3. How many seats are left on each booked trip?
SELECT p.name AS package, b.trip_date,
       p.max_group_size - SUM(IF(b.status = 'CANCELLED', 0, b.participants)) AS seats_left
  FROM bookings b
  JOIN safari_packages p ON p.package_id = b.package_id
 GROUP BY p.package_id, p.name, p.max_group_size, b.trip_date
 ORDER BY b.trip_date, p.name;

-- 4. Who still has to pay? (subquery)
SELECT first_name, last_name, email
  FROM customers
 WHERE customer_id IN (SELECT customer_id
                         FROM bookings
                        WHERE amount_paid < total_price
                          AND status <> 'CANCELLED');
