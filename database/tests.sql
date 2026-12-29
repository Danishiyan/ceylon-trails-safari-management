-- Checks the rules on the sample data. Every line of the result has to say PASS.
-- Each forbidden change runs inside try_sql, which returns the error text, or "accepted" when nothing stopped it.

USE ceylon_trails_demo;

DROP TABLE IF EXISTS test_results;
CREATE TABLE test_results (
    id      INT AUTO_INCREMENT PRIMARY KEY,
    test    VARCHAR(80),
    answer  VARCHAR(255),
    result  VARCHAR(4)
);

DROP PROCEDURE IF EXISTS try_sql;
DELIMITER $$
CREATE PROCEDURE try_sql (IN p_test VARCHAR(80), IN p_sql VARCHAR(1000), IN p_expected VARCHAR(80))
BEGIN
    DECLARE v_answer VARCHAR(255) DEFAULT 'accepted';
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
            GET DIAGNOSTICS CONDITION 1 v_answer = MESSAGE_TEXT;
        SET @statement = p_sql;
        PREPARE s FROM @statement;
        EXECUTE s;
        DEALLOCATE PREPARE s;
    END;
    INSERT INTO test_results (test, answer, result)
    VALUES (p_test, v_answer, IF(v_answer LIKE CONCAT('%', p_expected, '%'), 'PASS', 'FAIL'));
END$$
DELIMITER ;

-- Yala Morning Safari takes 6 travellers. On 5 March 2027 two seats are taken; the cancelled booking doesn't count.
CALL try_sql('Procedure: 4 travellers fill the trip',
             'CALL create_booking(2, 1, ''2027-03-05'', 4, @ref)', 'accepted');
INSERT INTO test_results (test, answer, result)
SELECT 'Procedure: price comes from the package', total_price, IF(total_price = 240.00, 'PASS', 'FAIL')
  FROM bookings WHERE booking_reference = @ref;
CALL try_sql('Procedure: 1 more is refused',
             'CALL create_booking(3, 1, ''2027-03-05'', 1, @ref)', 'Not enough seats: 0 left');
CALL try_sql('Procedure: the next day is free',
             'CALL create_booking(3, 1, ''2027-03-06'', 1, @ref)', 'accepted');
CALL try_sql('Procedure: unknown package',
             'CALL create_booking(3, 99, ''2027-03-05'', 1, @ref)', 'does not exist or is not active');
CALL try_sql('Procedure: inactive package',
             'CALL create_booking(3, 4, ''2027-03-05'', 1, @ref)', 'does not exist or is not active');
CALL try_sql('Procedure: unknown customer',
             'CALL create_booking(99, 2, ''2027-03-05'', 1, @ref)', 'foreign key constraint fails');
CALL try_sql('Procedure: 0 travellers',
             'CALL create_booking(3, 2, ''2027-03-05'', 0, @ref)', 'chk_bookings_participants');

CALL try_sql('Trigger: direct INSERT into a full trip',
             'INSERT INTO bookings (booking_reference, customer_id, package_id, trip_date, participants, total_price)
              VALUES (''T-1'', 3, 1, ''2027-03-05'', 1, 60)', 'Not enough seats');
CALL try_sql('Trigger: a booking can not grow over the limit',
             'UPDATE bookings SET participants = 3, total_price = 180 WHERE booking_reference = ''CT-DEMO-1''',
             'Not enough seats: 2 left');
CALL try_sql('Trigger: a cancelled booking can not return to a full trip',
             'UPDATE bookings SET status = ''PENDING'' WHERE booking_reference = ''CT-DEMO-3''', 'Not enough seats: 0 left');
CALL try_sql('Trigger: a payment on a full trip still works',
             'UPDATE bookings SET amount_paid = 100 WHERE booking_reference = ''CT-DEMO-1''', 'accepted');

CALL try_sql('Constraint: paid more than the price',
             'UPDATE bookings SET amount_paid = 999 WHERE booking_reference = ''CT-DEMO-2''', 'chk_bookings_paid');
CALL try_sql('Constraint: unknown status',
             'UPDATE bookings SET status = ''BOOKED'' WHERE booking_reference = ''CT-DEMO-2''', 'chk_bookings_status');
CALL try_sql('Constraint: a package with bookings can not be deleted',
             'DELETE FROM safari_packages WHERE package_id = 1', 'foreign key constraint fails');

SELECT test, answer, result FROM test_results ORDER BY id;
SELECT SUM(result = 'PASS') AS passed, SUM(result <> 'PASS') AS failed FROM test_results;
