# WaterPointCare Rwanda

WaterPointCare is an Oracle Database and PL/SQL project for managing water-point information and related maintenance operations in Rwanda. The project includes database objects, operational data, business rules, auditing, and an Oracle APEX application.

## Project repository

This repository contains the SQL scripts, database implementation materials, performance evidence, and project documentation developed across the project phases.

## Phase VII – Oracle APEX application

The project includes an Oracle APEX 24.2 application named **WaterPointCare Rwanda (Release 1.0)**, Application ID **100**, in the `waterpointcare` workspace. The application is served locally through ORDS.

The application provides pages for:

- Home dashboard and dashboard statistics
- Water Points
- Fault Reports
- Repair Jobs
- Maintenance Teams
- Spare Parts
- Repair Part Usage
- Water Point Assessments
- Status Audit Log
- Holidays
- Phase 6 Audit Log

The dashboard statistics are sourced from the database view `VW_WPC_DASHBOARD_STATS`.

## Phase VII documentation and evidence

- [Phase VII documentation](docs/phase_vii/README.md)
- [Screenshot checklist and filenames](docs/phase_vii/SCREENSHOT_CHECKLIST.md)
- [Implementation notes](docs/phase_vii/IMPLEMENTATION_NOTES.md)
- [Application screenshots folder](evidence/phase_vii/01_application_screenshots/)
- [APEX development screenshots folder](evidence/phase_vii/02_apex_development/)
- [Database and deployment screenshots folder](evidence/phase_vii/03_database_and_deployment/)

## Evidence status

The evidence folders are prepared for screenshots. Screenshots should be uploaded after they are captured. Do not add passwords, connection strings, private keys, or other credentials to this repository.

## Local environment

The documented implementation uses Oracle Database 21c, Oracle APEX 24.2, and Oracle REST Data Services (ORDS) 26.3.2. Local installation paths and configuration details may differ on other computers.
