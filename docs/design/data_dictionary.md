# WaterPointCare Rwanda — Data Dictionary

## 1. Introduction

This document describes the physical database structure of WaterPointCare Rwanda, implemented in Oracle Database 21c.

The database contains eight tables that support water-point registration, service assessments, fault reporting, maintenance operations, spare-parts usage and status history.

The database is deployed in the Oracle pluggable database:

`B_27234_GAD_WATERPOINTCARE_DB`

Schema owner: `GAD_ADMIN`

---

## 2. Table Overview and Justification

| No. | Table | Purpose and justification |
|---|---|---|
| 1 | WATER_POINTS | Stores the identity, geographical coordinates and administrative location of each water point. Separates relatively stable location information from repeated assessments. |
| 2 | WATER_POINT_ASSESSMENTS | Stores assessment records, service-level measurements, functionality, water quality and quantity information. Supports multiple assessments for one water point over time. |
| 3 | FAULT_REPORTS | Records faults reported at water points, including descriptions, categories, priorities and statuses. Separates operational fault reporting from the original water-point dataset. |
| 4 | MAINTENANCE_TEAMS | Stores maintenance team details, contacts, service areas and operational status. Allows teams to be assigned to repair jobs without repeating team information. |
| 5 | REPAIR_JOBS | Tracks repair activities associated with fault reports, including assignments, dates, costs and repair status. |
| 6 | SPARE_PARTS | Maintains spare-parts information, prices, stock quantities and availability. Centralizes inventory information. |
| 7 | REPAIR_PART_USAGE | Records the spare parts used in repair jobs, including quantities, usage dates and unit costs. Resolves the many-to-many relationship between repair jobs and spare parts. |
| 8 | STATUS_AUDIT_LOG | Stores historical status changes for fault reports, including previous status, new status, time and person responsible. Provides an audit trail. |

---

## 3. Detailed Column Data Dictionary

**Notation:** PK = Primary Key; FK = Foreign Key; UQ = Unique; NN = Not Null.

### 3.1 WATER_POINTS

**Purpose:** Stores the identity and geographical information of community water points.

| Column | Oracle data type | Null? | Key / constraint | Description |
|---|---|---|---|---|
| WATER_POINT_ID | VARCHAR2(100) | No | PK | Unique identifier from the source dataset. |
| LATITUDE | NUMBER(10,7) | Yes | CHECK | Geographical latitude. |
| LONGITUDE | NUMBER(10,7) | Yes | CHECK | Geographical longitude. |
| ELEVATION | NUMBER(8,2) | Yes | — | Elevation measurement. |
| GEO_LEVEL_1 | VARCHAR2(100) | Yes | — | First geographical administrative level. |
| GEO_LEVEL_2 | VARCHAR2(100) | Yes | — | Second geographical administrative level. |
| GEO_LEVEL_3 | VARCHAR2(100) | Yes | — | Third geographical administrative level. |
| GEO_LEVEL_4 | VARCHAR2(100) | Yes | — | Fourth geographical administrative level. |
| GEO_LEVEL_5 | VARCHAR2(100) | Yes | — | Fifth geographical administrative level. |
| GEO_LEVEL_6 | VARCHAR2(100) | Yes | — | Sixth geographical administrative level. |
| GEO_LEVEL_7 | VARCHAR2(100) | Yes | — | Seventh geographical administrative level. |

### 3.2 WATER_POINT_ASSESSMENTS

**Purpose:** Stores service assessments and operational measurements for water points. A water point can have multiple assessments.

| Column | Oracle data type | Null? | Key / constraint | Description |
|---|---|---|---|---|
| ASSESSMENT_ID | NUMBER | No | PK, sequence-generated | Unique assessment identifier. |
| WATER_POINT_ID | VARCHAR2(100) | No | FK | References WATER_POINTS. |
| ASSESSMENT_DATE | DATE | No | NN | Date of assessment. |
| LEVEL_OF_SERVICE_SCORE | NUMBER(5,2) | Yes | CHECK | Numerical service-level score. |
| LEVEL_OF_SERVICE | VARCHAR2(50) | Yes | — | Classified service level. |
| HAS_IMPROVED_WATER_POINT | VARCHAR2(20) | Yes | CHECK | Indicates whether the water point is improved. |
| IMPROVED_TECHNOLOGY | VARCHAR2(150) | Yes | — | Improved water technology description. |
| UNIMPROVED_TECHNOLOGY | VARCHAR2(150) | Yes | — | Unimproved water technology description. |
| IS_FUNCTIONAL | CHAR(1) | Yes | CHECK | Indicates whether the water point is functional. |
| IS_SOURCE_PROTECTED | CHAR(1) | Yes | CHECK | Indicates whether the source is protected. |
| NUMBER_OF_USERS | NUMBER(10,0) | Yes | CHECK | Number of people served. |
| USERS_MEET_STANDARDS | CHAR(1) | Yes | CHECK | Indicates whether user numbers meet standards. |
| IS_OUT_OF_SERVICE_OR_BROKEN | CHAR(1) | Yes | CHECK | Indicates whether the water point is broken or out of service. |
| BREAKAGE_FREQUENCY_MEETS_STANDARD | CHAR(1) | Yes | CHECK | Indicates whether breakage frequency meets standards. |
| BREAKAGE_DAYS_MEETS_STANDARD | CHAR(1) | Yes | CHECK | Indicates whether breakage duration meets standards. |
| MONTHLY_OUTAGE_MEETS_STANDARD | CHAR(1) | Yes | CHECK | Indicates whether monthly outages meet standards. |
| WATER_AVAILABLE_ON_VISIT_DAY | CHAR(1) | Yes | CHECK | Indicates whether water was available during assessment. |
| SECONDS_TO_FILL_20_LITRES | NUMBER(10,2) | Yes | CHECK | Time required to fill 20 litres. |
| PIPED_OR_HANDPUMP | VARCHAR2(30) | Yes | — | Identifies the water supply technology type. |
| HANDPUMP_FLOW_RATE | NUMBER(10,3) | Yes | CHECK | Measured handpump flow rate. |
| PIPED_LITRES_PER_PERSON_PER_DAY | NUMBER(10,2) | Yes | CHECK | Daily piped-water quantity per person. |
| QUANTITY_MEETS_STANDARDS | CHAR(1) | Yes | CHECK | Indicates whether water quantity meets standards. |
| ECOLI_MEETS_STANDARD | CHAR(1) | Yes | CHECK | Indicates whether E. coli results meet standards. |
| RESIDUAL_CHLORINE_MEETS_STANDARD | CHAR(1) | Yes | CHECK | Indicates whether residual chlorine meets standards. |
| BACTERIA_MEETS_STANDARD | CHAR(1) | Yes | CHECK | Indicates whether bacteria results meet standards. |
| OTHER_CONTAMINANT_PRESENT | CHAR(1) | Yes | CHECK | Indicates whether other contaminants are present. |
| OTHER_CONTAMINANT_MEETS_STANDARD | CHAR(1) | Yes | CHECK | Indicates whether other contaminant results meet standards. |
| WATER_QUALITY_MEETS_STANDARDS | CHAR(1) | Yes | CHECK | Indicates whether overall water quality meets standards. |
| OVERALL_CONDITION_IS_GOOD | CHAR(1) | Yes | CHECK | Indicates whether the overall water-point condition is good. |

### 3.3 FAULT_REPORTS

**Purpose:** Stores faults reported at registered water points.

| Column | Oracle data type | Null? | Key / constraint | Description |
|---|---|---|---|---|
| FAULT_REPORT_ID | NUMBER | No | PK, sequence-generated | Unique fault report identifier. |
| WATER_POINT_ID | VARCHAR2(100) | No | FK | References WATER_POINTS. |
| REPORT_DATE | DATE | No | DEFAULT SYSDATE | Date the fault was reported. |
| FAULT_DESCRIPTION | VARCHAR2(1000) | No | NN | Detailed fault description. |
| FAULT_CATEGORY | VARCHAR2(100) | No | NN | Category of fault. |
| PRIORITY | VARCHAR2(20) | No | CHECK | Fault priority. |
| STATUS | VARCHAR2(30) | No | DEFAULT 'OPEN', CHECK | Current fault status. |
| REPORTED_BY | VARCHAR2(150) | Yes | — | Person reporting the fault. |
| CONTACT_INFORMATION | VARCHAR2(100) | Yes | — | Contact details of the reporter. |
| RESOLVED_DATE | DATE | Yes | — | Date the fault was resolved. |

### 3.4 MAINTENANCE_TEAMS

**Purpose:** Stores information about teams responsible for water-point maintenance.

| Column | Oracle data type | Null? | Key / constraint | Description |
|---|---|---|---|---|
| TEAM_ID | NUMBER | No | PK, sequence-generated | Unique team identifier. |
| TEAM_NAME | VARCHAR2(150) | No | UQ | Unique maintenance team name. |
| TEAM_LEADER | VARCHAR2(150) | Yes | — | Name of the team leader. |
| CONTACT_PHONE | VARCHAR2(30) | Yes | — | Team contact telephone number. |
| EMAIL | VARCHAR2(150) | Yes | — | Team email address. |
| SERVICE_AREA | VARCHAR2(150) | Yes | — | Area served by the team. |
| TEAM_STATUS | VARCHAR2(20) | No | DEFAULT 'ACTIVE', CHECK | Current operational status of the team. |

### 3.5 REPAIR_JOBS

**Purpose:** Records repair activities performed in response to fault reports.

| Column | Oracle data type | Null? | Key / constraint | Description |
|---|---|---|---|---|
| REPAIR_JOB_ID | NUMBER | No | PK, sequence-generated | Unique repair job identifier. |
| FAULT_REPORT_ID | NUMBER | No | FK | References FAULT_REPORTS. |
| TEAM_ID | NUMBER | Yes | FK, SET NULL | Assigned maintenance team, if any. |
| ASSIGNED_DATE | DATE | Yes | — | Date the repair was assigned. |
| START_DATE | DATE | Yes | — | Date repair work started. |
| COMPLETION_DATE | DATE | Yes | — | Date repair work was completed. |
| REPAIR_DESCRIPTION | VARCHAR2(1000) | Yes | — | Description of repair activities. |
| REPAIR_STATUS | VARCHAR2(30) | No | DEFAULT 'PENDING', CHECK | Current repair status. |
| REPAIR_COST | NUMBER(12,2) | Yes | CHECK | Total repair cost. |
| TECHNICIAN_NAME | VARCHAR2(150) | Yes | — | Technician responsible for the repair. |
| REMARKS | VARCHAR2(1000) | Yes | — | Additional repair notes. |

### 3.6 SPARE_PARTS

**Purpose:** Maintains the inventory of spare parts used in maintenance operations.

| Column | Oracle data type | Null? | Key / constraint | Description |
|---|---|---|---|---|
| PART_ID | NUMBER | No | PK, sequence-generated | Unique spare-part identifier. |
| PART_NAME | VARCHAR2(150) | No | NN | Name of the spare part. |
| PART_DESCRIPTION | VARCHAR2(500) | Yes | — | Description of the spare part. |
| PART_CATEGORY | VARCHAR2(100) | Yes | — | Spare-part category. |
| UNIT_COST | NUMBER(12,2) | Yes | CHECK | Current cost per unit. |
| QUANTITY_IN_STOCK | NUMBER(10,0) | No | DEFAULT 0, CHECK | Available inventory quantity. |
| MINIMUM_STOCK_LEVEL | NUMBER(10,0) | No | DEFAULT 0, CHECK | Minimum inventory threshold. |
| PART_STATUS | VARCHAR2(20) | No | DEFAULT 'AVAILABLE', CHECK | Current spare-part status. |

### 3.7 REPAIR_PART_USAGE

**Purpose:** Records the spare parts consumed during repair jobs. This table resolves the many-to-many relationship between REPAIR_JOBS and SPARE_PARTS.

| Column | Oracle data type | Null? | Key / constraint | Description |
|---|---|---|---|---|
| REPAIR_PART_USAGE_ID | NUMBER | No | PK, sequence-generated | Unique usage record identifier. |
| REPAIR_JOB_ID | NUMBER | No | FK, CASCADE | References REPAIR_JOBS. |
| PART_ID | NUMBER | No | FK | References SPARE_PARTS. |
| QUANTITY_USED | NUMBER(10,0) | No | CHECK | Quantity of the part used. |
| UNIT_COST_AT_USE | NUMBER(12,2) | Yes | CHECK | Unit cost recorded when the part was used. |
| USAGE_DATE | DATE | No | DEFAULT SYSDATE | Date the part was used. |
| REMARKS | VARCHAR2(500) | Yes | — | Additional usage information. |

### 3.8 STATUS_AUDIT_LOG

**Purpose:** Maintains a historical record of changes to fault-report statuses.

| Column | Oracle data type | Null? | Key / constraint | Description |
|---|---|---|---|---|
| AUDIT_ID | NUMBER | No | PK, sequence-generated | Unique audit record identifier. |
| FAULT_REPORT_ID | NUMBER | No | FK | References FAULT_REPORTS. |
| OLD_STATUS | VARCHAR2(30) | Yes | CHECK | Previous fault status. |
| NEW_STATUS | VARCHAR2(30) | No | CHECK | New fault status. |
| CHANGED_AT | TIMESTAMP(6) | No | DEFAULT SYSTIMESTAMP | Date and time of the change. |
| CHANGED_BY | VARCHAR2(150) | Yes | — | User who made the change. |
| CHANGE_REMARKS | VARCHAR2(500) | Yes | — | Explanation of the status change. |

---

## 4. Foreign-Key Decision Table

The following table documents the foreign-key relationships, cardinalities and deletion decisions implemented in Oracle.

| Child table | Foreign-key column | Parent table | Parent key | Relationship | ON DELETE rule | Justification |
|---|---|---|---|---|---|---|
| WATER_POINT_ASSESSMENTS | WATER_POINT_ID | WATER_POINTS | WATER_POINT_ID | 1:M | NO ACTION | Preserve assessment history; a water point cannot be deleted while assessments reference it. |
| FAULT_REPORTS | WATER_POINT_ID | WATER_POINTS | WATER_POINT_ID | 1:M | NO ACTION | Preserve fault reports associated with registered water points. |
| REPAIR_JOBS | FAULT_REPORT_ID | FAULT_REPORTS | FAULT_REPORT_ID | 1:M | NO ACTION | Prevent deletion of a fault report while repair jobs reference it. |
| REPAIR_JOBS | TEAM_ID | MAINTENANCE_TEAMS | TEAM_ID | 1:M, optional | SET NULL | Preserve repair history when a maintenance team is deleted; remove only the team assignment. |
| REPAIR_PART_USAGE | REPAIR_JOB_ID | REPAIR_JOBS | REPAIR_JOB_ID | 1:M | CASCADE | Usage records belong to a repair job and should be deleted with that job. |
| REPAIR_PART_USAGE | PART_ID | SPARE_PARTS | PART_ID | 1:M | NO ACTION | Prevent deletion of spare parts referenced by usage history. |
| STATUS_AUDIT_LOG | FAULT_REPORT_ID | FAULT_REPORTS | FAULT_REPORT_ID | 1:M | NO ACTION | Preserve audit history and prevent deletion of referenced fault reports. |

### Oracle deletion-rule explanation

- **NO ACTION:** Oracle rejects deletion of a parent record when dependent child records exist.
- **SET NULL:** Oracle sets the child foreign-key value to NULL when the parent is deleted. The foreign-key column must allow NULL.
- **CASCADE:** Oracle automatically deletes dependent child records when the parent record is deleted.

**ON UPDATE CASCADE:** Oracle Database does not support the standard `ON UPDATE CASCADE` foreign-key clause. Primary-key updates are therefore not automatically cascaded to child tables. The project uses stable identifiers and foreign-key constraints to preserve referential integrity.

---

## 5. Integrity Constraints

The database uses named constraints to protect data quality and referential integrity.

### Primary-key constraints

Each of the eight tables has a primary key that uniquely identifies its records.

### Foreign-key constraints

Seven foreign-key relationships connect the eight tables and enforce valid parent-child relationships.

### Unique constraints

- `UQ_MAINTENANCE_TEAMS_TEAM_NAME` ensures maintenance team names are unique.
- `UQ_REPAIR_PART_USAGE_JOB_PART` prevents the same spare part from being recorded more than once for the same repair job.

### Check constraints

Check constraints enforce valid values and ranges, including:

- Latitude and longitude ranges.
- Assessment measurement and indicator rules.
- Fault priority and status values.
- Maintenance team status values.
- Repair status and non-negative repair cost.
- Spare-part stock, minimum stock and cost rules.
- Repair-part quantities and unit-cost rules.
- Audit status values.

### NOT NULL constraints

Required identifiers, descriptions, dates, statuses and relationship columns are protected with NOT NULL constraints according to the physical schema.

All 84 constraints were verified in Oracle as `ENABLED` and `VALIDATED`.

---

## 6. Indexing Strategy

Indexes support primary keys, unique constraints, foreign-key relationships and frequently used query conditions.

All project indexes are stored in the `WATERPOINTCARE_IDX` tablespace.

The implementation includes:

- Primary-key indexes on all eight tables.
- Indexes supporting foreign-key columns.
- Composite index `IDX_FAULT_STATUS_DATE` on FAULT_REPORTS (`STATUS`, `REPORT_DATE`).
- Composite unique index `UQ_REPAIR_PART_USAGE_JOB_PART` on REPAIR_PART_USAGE (`REPAIR_JOB_ID`, `PART_ID`).
- Function-based unique index `UX_TEAM_NAME_UPPER` for case-insensitive team-name uniqueness.

The project verified 19 indexes, all with `VALID` status.

Execution plans were also compared using a full table scan and an index range scan on `FAULT_REPORTS.WATER_POINT_ID`.

---

## 7. Database Views

Three views support reporting and controlled access.

| View | Purpose |
|---|---|
| VW_FAULT_REPAIR_REPORT | Combines water-point, fault, repair and maintenance-team information for operational reporting. |
| VW_FAULT_STATUS_SUMMARY | Groups fault reports by status and priority for summary reporting. |
| VW_WATER_POINT_DIRECTORY | Provides a read-only geographical directory of water points. |

The read-only behaviour of `VW_WATER_POINT_DIRECTORY` was tested. An attempted UPDATE was rejected with Oracle error `ORA-42399`, confirming that DML operations are prohibited on the view.

---

## 8. Data Loading and Validation Summary

The source dataset was imported into a staging table before transformation and loading.

| Validation item | Result |
|---|---:|
| Raw staging records | 2,062 |
| Cleaned staging records | 2,062 |
| Valid staging records | 2,061 |
| Invalid staging records | 1 |
| WATER_POINTS records loaded | 2,061 |
| WATER_POINT_ASSESSMENTS records loaded | 2,061 |
| Missing assessment-to-water-point relationships | 0 |
| Duplicate water-point identifiers | 0 |
| Valid staging records not loaded | 0 |
| Orphan records across seven foreign-key relationships | 0 |
| Constraints enabled and validated | 84 |

The invalid source record was retained in staging and excluded from the final tables because it lacked a valid unique water-point identifier.

Operational records in the fault, repair, maintenance, inventory, usage and audit tables were inserted as clearly identified demonstration data for testing the database functionality. They are not represented as records from the original source dataset.

---

## 9. Conclusion

The WaterPointCare Rwanda database implements an eight-table relational design in Oracle Database 21c.

The design separates water-point information, assessment history and maintenance operations into related tables. Primary keys, foreign keys, unique constraints, check constraints, indexes and views support data integrity, reporting and operational management.

Database validation confirmed that the imported source records were loaded successfully, foreign-key relationships had no orphan records, and all 84 constraints were enabled and validated.
