# WaterPointCare Rwanda

**WaterPointCare Rwanda** is an Oracle database project for recording community water points and managing their maintenance activities. It supports fault reporting, repair-team assignment, repair tracking, spare-parts usage, audit history, and reporting.

Developed for **INSY 8311 – Database Development with PL/SQL**.

## Project phases

| Phase | Summary |
|---|---|
| **I – Project planning and research** | Defined the water-point maintenance problem, project objectives, scope, and supporting research. |
| **II – Business process analysis** | Described the workflow for registering water points, reporting faults, assigning teams, carrying out repairs, and tracking maintenance. |
| **III – Database design** | Prepared the entity-relationship design, normalization, and data dictionary for the database. |
| **IV – Database implementation and data management** | Created the Oracle tables, relationships, constraints, indexes, and views. Loaded and validated the Rwanda water-point dataset. |
| **V – PL/SQL programming and analytics** | Implemented procedures, functions, a package, transaction handling, validation, and analytical queries for maintenance reporting. |
| **VI – Advanced controls, auditing, and security** | Added holiday-aware DML restrictions, audit logging, triggers, employee access testing, and SQL-injection protection testing. |
| **VII – Oracle APEX application** | Built the WaterPointCare web application with dashboard statistics and pages for the main operational and audit records. |

## Main implementation

- **Database:** Oracle Database 21c
- **Schema:** `GAD_ADMIN`
- **Application platform:** Oracle APEX 24.2
- **Web access:** Oracle REST Data Services (ORDS) 26.3.2
- **Application:** WaterPointCare Rwanda (Release 1.0), Application ID 100

The database includes eight main operational tables, two staging tables, and two Phase VI support tables. The main tables cover water points, assessments, fault reports, maintenance teams, repair jobs, spare parts, part usage, and status history.

## Data and verification

The project uses the Water For People Rwanda 2021 dataset from the Water Point Data Exchange as its starting source. The data preparation process recorded **2,062 raw rows**, **2,062 cleaned rows**, **2,061 valid rows**, and **1 invalid row**. The final database contains **2,061 water points** and **2,061 assessments**.

Database constraints, relationships, indexes, views, PL/SQL objects, audit controls, and application pages were tested during development. The APEX dashboard reports water-point, assessment, fault, and repair-job totals. The Holidays page was populated with 18 planned 2027 calendar entries and verified in the application.

> **Data note:** The source dataset is historical and based on sampled programme districts. It should not be treated as a complete, current national inventory of all water points in Rwanda. The 2027 holiday entries are planning records and should be checked against official announcements before operational use.

## Repository structure

- `database/` – database setup, table definitions, data loading, PL/SQL, security, and tests
- `plsql/` – procedures, functions, package, analytics, and verification scripts
- `data/` – source dataset and dataset notes
- `docs/` – proposal, research, business process, ERD, normalization, and data dictionary
- `tests/` – PL/SQL test scripts
- `queries/` – project and audit queries
- `trace/` – SQL trace and TKPROF performance outputs
- `Screenshoots/` – earlier database and development evidence
- `evidence/phase_vii/` – Oracle APEX application screenshots

## Documentation and evidence

- [Project proposal](docs/proposal/project_proposal.md)
- [Research log](docs/research/research_log.md)
- [Business process documents](docs/Business-process/)
- [Database design and data dictionary](docs/design/)
- [Phase VII – APEX implementation](docs/phase_vii/README.md)
- [Phase VII screenshot checklist](docs/phase_vii/SCREENSHOT_CHECKLIST.md)
- [Phase VII implementation notes](docs/phase_vii/IMPLEMENTATION_NOTES.md)
- [Phase VII application evidence](evidence/phase_vii/01_application_screenshots/)

## Running environment

The application was developed and tested in a local Oracle environment using APEX and ORDS. Local access was through `http://localhost:8080/ords/`; this is a development address, not a public production deployment.

**Security:** Do not commit database passwords, private keys, or other credentials. Configure local database accounts and file paths securely before running setup scripts.
