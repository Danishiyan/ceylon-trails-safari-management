#!/bin/bash
# 20 customers book 2 seats each for the same trip at the same moment. The trip has 8 seats.
# Run it after the other files:  bash race_test.sh -u root -p"your password"
set -u
MYSQL=(mysql "$@" -N ceylon_trails_demo)

"${MYSQL[@]}" -e "DELETE FROM bookings WHERE package_id = 2 AND trip_date = '2027-05-01'" || exit 1

for _ in $(seq 20); do
    "${MYSQL[@]}" -e "CALL create_booking(1, 2, '2027-05-01', 2, @ref)" >/dev/null 2>&1 &
done
wait

SEATS=$("${MYSQL[@]}" -e "SELECT COALESCE(SUM(participants), 0) FROM bookings WHERE package_id = 2 AND trip_date = '2027-05-01'")
echo "Seats sold: $SEATS of 8"
[ "$SEATS" = 8 ] && echo PASS || { echo FAIL; exit 1; }
