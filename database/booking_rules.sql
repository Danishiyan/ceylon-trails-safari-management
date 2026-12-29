-- The seat rule: a trip never has more travellers than the package allows. Cancelled bookings don't use seats.

USE ceylon_trails_demo;

DELIMITER $$

-- Stops the statement when the seats of this package and date are not enough.
-- p_ignore_booking_id: the booking that is being changed, so that its own seats don't count twice.
CREATE PROCEDURE check_seats (
    IN p_package_id        BIGINT,
    IN p_trip_date         DATE,
    IN p_participants      INT,
    IN p_ignore_booking_id BIGINT
)
BEGIN
    DECLARE v_max   INT;
    DECLARE v_taken INT;
    DECLARE v_text  VARCHAR(128);

    -- Lock the package row first. A second booking for this package waits here until the first one is finished.
    SELECT max_group_size INTO v_max
      FROM safari_packages
     WHERE package_id = p_package_id
       FOR UPDATE;

    SELECT COALESCE(SUM(participants), 0) INTO v_taken
      FROM bookings
     WHERE package_id = p_package_id
       AND trip_date  = p_trip_date
       AND status    <> 'CANCELLED'
       AND booking_id <> COALESCE(p_ignore_booking_id, 0);

    IF v_taken + p_participants > v_max THEN
        SET v_text = CONCAT('Not enough seats: ', v_max - v_taken, ' left');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_text;
    END IF;
END$$

-- The triggers guard the table itself, also when somebody writes to it without the procedure below.
CREATE TRIGGER trg_bookings_before_insert
BEFORE INSERT ON bookings
FOR EACH ROW
BEGIN
    IF NEW.status <> 'CANCELLED' THEN
        CALL check_seats(NEW.package_id, NEW.trip_date, NEW.participants, NULL);
    END IF;
END$$

-- A booking can also grow, move to another date or come back from CANCELLED.
CREATE TRIGGER trg_bookings_before_update
BEFORE UPDATE ON bookings
FOR EACH ROW
BEGIN
    IF NEW.status <> 'CANCELLED'
       AND (NEW.participants > OLD.participants
            OR NEW.trip_date  <> OLD.trip_date
            OR NEW.package_id <> OLD.package_id
            OR OLD.status      = 'CANCELLED') THEN
        CALL check_seats(NEW.package_id, NEW.trip_date, NEW.participants, OLD.booking_id);
    END IF;
END$$

-- Books a trip: takes the price from the package, so that a caller can't send a wrong one.
CREATE PROCEDURE create_booking (
    IN  p_customer_id  BIGINT,
    IN  p_package_id   BIGINT,
    IN  p_trip_date    DATE,
    IN  p_participants INT,
    OUT p_reference    VARCHAR(30)
)
BEGIN
    DECLARE v_price DECIMAL(12,2);

    -- On any error: undo everything, then pass the error on to the caller.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_reference = NULL;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT price_per_person INTO v_price
      FROM safari_packages
     WHERE package_id = p_package_id
       AND active
       FOR UPDATE;

    IF v_price IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This package does not exist or is not active';
    END IF;

    SET p_reference = CONCAT('CT-', UPPER(LEFT(REPLACE(UUID(), '-', ''), 12)));

    -- The insert trigger checks the seats.
    INSERT INTO bookings (booking_reference, customer_id, package_id, trip_date, participants, total_price)
    VALUES (p_reference, p_customer_id, p_package_id, p_trip_date, p_participants, v_price * p_participants);

    COMMIT;
END$$

DELIMITER ;
