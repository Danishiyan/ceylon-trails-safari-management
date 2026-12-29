# My contribution — Danishiyan G.J

Ceylon Trails was a six-person team project at SLIIT (Year 2). This fork keeps the team's full
history. This page lists the parts I built, so they are easy to find.

## What I built

**Safari package catalogue and the booking backend** (Spring Boot, layered as controller → service →
repository → entity):

| Layer | Files (under `backend/src/main/java/com/safari/tms/`) |
|---|---|
| Entities | `domain/BookingHistory.java` (I first wrote `SafariPackage`, `Booking` and `BookingStatus` too; a teammate later reworked them for the shared data model) |
| Repositories | `repo/SafariPackageRepository.java`, `repo/BookingRepository.java`, `repo/BookingHistoryRepository.java` |
| Services | `service/PackageService.java`, `service/BookingService.java`, `service/BookingHistoryService.java` |
| REST controllers | `controller/PackageController.java`, `controller/BookingController.java` |
| DTOs | `dto/CatalogueDtos.java`, `dto/BookingDtos.java` |

**Observer pattern for booking changes** (`service/booking/`): `BookingService` reports every
booking change (created, updated, cancelled) to `BookingEvents`, the concrete `BookingSubject`,
which passes a `BookingEvent` to each registered `BookingObserver`:

| Observer | What it does |
|---|---|
| `RefundOnCancellation` | When a paid booking is cancelled, raises a refund request from the cancellation policy (runs first) |
| `CustomerBookingNotifier` | E-mails the customer about the change |
| `BookingHistoryRecorder` | Writes the change to the booking's timeline |

A new reaction to a booking change is just another observer class; `BookingService` does not change.

**Booking database in SQL** ([`database/`](database/)): the tables of my module for MySQL 8.0, with procedures and triggers
that stop overbooking, also when many people book at the same moment, plus 15 SQL tests. It started as my individual part of
the database assignment. The live app doesn't run on it: there, `BookingService` checks the seats in Java.

**Deployment (3 Dec 2026, my addition after the module):** packaged the React site and the API in
one Docker image, added a Render Blueprint (`render.yaml`) and PostgreSQL (Neon) support, so the
project runs live at https://ceylon-trails.onrender.com.

## Where to see my commits

My commits use the name "Danishiyan G.J." in this repository's history (14 Sep – 4 Oct 2026 for the module,
3 Dec 2026 for the deployment). The team later moved the code into the `backend/` folder, so
`git log --follow` shows the full history of a file.

## Team

Original repository: [it25103191/Y2-S1-MLB-B11G2-05](https://github.com/it25103191/Y2-S1-MLB-B11G2-05).
Each team member built their own modules; the other modules in this repository are theirs.
