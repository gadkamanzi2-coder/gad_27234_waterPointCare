# Phase VII – Oracle APEX Implementation

## 1. Objective

Phase VII presents the WaterPointCare database through a web-based application built with Oracle APEX. The application provides a navigable interface for viewing operational records and dashboard statistics.

## 2. Environment

| Component | Implementation |
|---|---|
| Database | Oracle Database 21c Enterprise Edition |
| Application framework | Oracle APEX 24.2 |
| Web listener | Oracle REST Data Services (ORDS) 26.3.2 |
| Workspace | `waterpointcare` |
| Application | WaterPointCare Rwanda (Release 1.0) |
| Application ID | `100` |
| Database schema | `GAD_ADMIN` |

## 3. Application modules

The application navigation includes:

1. Home
2. Water Points
3. Fault Reports
4. Repair Jobs
5. Maintenance Teams
6. Spare Parts
7. Repair Part Usage
8. Water Point Assessments
9. Status Audit Log
10. Holidays
11. Phase 6 Audit Log
12. Dashboard Statistics

The Home page includes a dashboard region. Dashboard statistics are read from `VW_WPC_DASHBOARD_STATS`.

## 4. Verification performed

During the application review, the pages were opened and checked for expected data display. The Dashboard Statistics page displayed the following values at the time of testing:

| Statistic | Value observed |
|---|---:|
| Water Points | 2,061 |
| Water Point Assessments | 2,061 |
| Fault Reports | 5 |
| Repair Jobs | 4 |

The Holidays table was initially empty. Eighteen 2027 calendar entries were inserted and verified in SQL Workshop, and all 18 entries were then confirmed visible on the APEX Holidays page.

**Calendar note:** The inserted 2027 holiday entries are planning records. Dates for movable holidays such as Eid and any official changes to compensatory days should be checked against the relevant official announcements before operational use.

## 5. Evidence

Screenshots are organized under `evidence/phase_vii/`. Use the exact filenames in [SCREENSHOT_CHECKLIST.md](SCREENSHOT_CHECKLIST.md).

## 6. Scope and limitations

The current review verified that the application pages open and display their expected data. The Holidays page is currently used as a read-only report; add, edit, and delete actions were not enabled as part of this review. Do not describe untested CRUD actions as implemented.

## 7. Why Oracle APEX

Oracle APEX was selected because it is an Oracle-native low-code application development platform. It can work directly with the Oracle Database schema, SQL queries, views, and PL/SQL logic. This makes it suitable for presenting the WaterPointCare database through browser-based pages while keeping application data and business logic in the Oracle environment.
