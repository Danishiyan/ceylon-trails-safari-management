# Booking database

The booking rules of Ceylon Trails, written directly in SQL for MySQL 8.0. I designed it as my individual part of the
database assignment that belongs to this project, and later added the update trigger, the error handling and the tests.

**The live app does not run on these files.** It creates its tables with Hibernate and checks the seats in Java
(`BookingService`). This folder shows how the database itself can guard the same rule.

## The rule

A trip never has more travellers than its package allows. Cancelled bookings don't use seats.

## Tables

```mermaid
erDiagram
    parks ||--o{ safari_packages : offers
    safari_packages ||--o{ bookings : "is booked in"
    customers ||--o{ bookings : makes

    parks {
        bigint park_id PK
        varchar name UK
        varchar location
    }
    customers {
        bigint customer_id PK
        varchar first_name
        varchar last_name
        varchar email UK
    }
    safari_packages {
        bigint package_id PK
        bigint park_id FK
        varchar name
        int duration_days
        decimal price_per_person
        int max_group_size
        boolean active
    }
    bookings {
        bigint booking_id PK
        varchar booking_reference UK
        bigint customer_id FK
        bigint package_id FK
        date trip_date
        int participants
        decimal total_price
        decimal amount_paid
        varchar status
        datetime created_at
    }
```

`safari_packages` and `bookings` are my tables. `parks` and `customers` are small versions of my teammates' tables, so that
the foreign keys work.

## Files

| File | What it does |
|---|---|
| `schema.sql` | tables, keys, constraints and the index for the seat check |
| `booking_rules.sql` | two procedures and two triggers |
| `sample_data.sql` | invented data with all four booking statuses |
| `queries.sql` | four everyday questions: trips, income, free seats, open payments |
| `tests.sql` | 15 checks of the rules, each one says PASS or FAIL |
| `race_test.sh` | 20 bookings at the same moment for a trip with 8 seats |

## How a booking works

```mermaid
flowchart TD
    A["create_booking"] --> B["Lock the package row<br>and read its price"]
    B --> C{"Package found<br>and active?"}
    C -- no --> X["Undo everything,<br>return the error"]
    C -- yes --> D["INSERT the booking"]
    D --> E["Trigger: count the seats<br>that are taken"]
    E --> F{"Enough seats?"}
    F -- no --> X
    F -- yes --> G["COMMIT, return the reference"]
```

## Decisions

| Decision | Reason |
|---|---|
| The triggers check the seats, not only the procedure | The rule also holds when someone writes to the table directly |
| `SELECT ... FOR UPDATE` on the package row | Two people can't both take the last seat: the second one waits until the first is finished. In a test without this lock, 10 of 8 seats were sold |
| A trigger for updates too | A booking can grow, move to another date or come back from cancelled |
| The price is read from the package | A caller can't send a wrong price |
| `total_price` is stored in the booking | The customer keeps the agreed price when the package gets more expensive |

## Run it

It deletes and creates the database `ceylon_trails_demo`, nothing else.

```bash
cd database
cat schema.sql booking_rules.sql sample_data.sql queries.sql | mysql -u root -p --table
mysql -u root -p --table < tests.sql
bash race_test.sh -u root -p"your password"
```

Run the first line again before you repeat the tests, because the tests add bookings.

Tested with MySQL 8.0.46: 15 of 15 checks pass, and the race test sells exactly 8 of 8 seats.

## Limits

- The lock is on the whole package, so bookings for different dates of one package also wait for each other. That is fine
  for a small operator. A busy one would need a table with one row per trip date.
- Payments and refunds are not part of it. `amount_paid` is only one number here.
