# Ceylon Trails — Wild-Life Safari Trip Management System

A full-stack wildlife safari operator platform for Sri Lanka: a Spring Boot REST API backed by
Microsoft SQL Server, and a React single-page front end. It covers the whole operating cycle —
a public website and catalogue, bookings, crew and fleet assignment, customer relations, park
permits, payments and refunds in rupees or dollars, and an analytics dashboard.

Anyone can browse the site; an account is only needed at the moment a traveller reserves seats.

---

## Host Ceylon Trails on Render

The root Dockerfile packages the React site and the Spring Boot API together. Browser requests use
the same site's `/api` path. The Render Blueprint selects a free web service in Singapore and
generates the signing secret. The database is external and must persist independently of the web service.

1. Prepare a fresh Microsoft SQL Server database, such as Azure SQL Database. Give the application's
   database user permission to create and update the application's tables and read and write its data.
2. In Render, create a Blueprint from this repository and select the branch containing `render.yaml`.
   Enter the following values in the Blueprint's secret fields.

   | Setting | Value |
   | --- | --- |
   | `SAFARI_DB_URL` | JDBC URL, e.g. `jdbc:sqlserver://YOUR-SERVER.database.windows.net:1433;databaseName=ceylon_trails;encrypt=true;trustServerCertificate=false` |
   | `SAFARI_DB_USER` | Application database username |
   | `SAFARI_DB_PASSWORD` | Application database password |

3. Allow the service's **Connect → Outbound** IP ranges through the database firewall and deploy
   or retry the service. Keep the generated `SAFARI_JWT_SECRET` in Render across restarts.
4. Open the assigned HTTPS address. Check that `/api/health` returns `UP`, `/api/packages`
   lists the catalogue, and a direct visit to `/safaris` displays it.

The hosted configuration initializes parks, packages and the starting exchange rate on a fresh
database. Public registration creates customer accounts. To set up the first staff manager,
register your own account, confirm its ID in the database, and have the database administrator
assign it the `OPERATIONS_MANAGER` role. The full local demo seeder creates accounts with shared
passwords and is disabled on Render. Payments use the project's simulator.
