# WaterPointCare Rwanda — Phase V PL/SQL Development

**Student:** Gad Kamanzi  
**Student ID:** 27234  
**Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Database:** Oracle Database 21c  
**PDB:** `B_27234_GAD_WATERPOINTCARE_DB`  
**Schema:** `GAD_ADMIN`

## 1. Purpose

Phase V implements the business logic of WaterPointCare Rwanda on the eight relational tables created in Phase IV. The PL/SQL layer will support fault reporting, repair assignment, status history, spare-parts usage and operational analysis.

The design below is based on the existing Phase IV table definitions and data dictionary. It does not replace or recreate the Phase IV schema.

## 2. Design Questions

### 2.1 Which business problem does each procedure and function solve, and why should that logic live in the database rather than in the application?

The procedures will perform the main operational changes:

| Planned procedure | Business problem solved | Planned parameters |
|---|---|---|
| `PR_REGISTER_FAULT` | Records a fault against an existing water point with its description, category, priority and reporter details. | IN values for fault details; OUT parameter for the generated fault report ID. |
| `PR_ASSIGN_REPAIR_JOB` | Creates a repair job for an existing fault and assigns it to an active maintenance team. | IN fault/team/technician details; OUT parameter for the generated repair job ID. |
| `PR_UPDATE_FAULT_STATUS` | Changes a fault's status and records the old and new status in `STATUS_AUDIT_LOG`. | IN fault ID and requested status; IN OUT parameter for the current/new status; OUT audit ID if useful. |
| `PR_RECORD_PART_USAGE` | Records parts consumed by a repair job and reduces the available stock in `SPARE_PARTS`. | IN repair job, part and quantity; OUT usage record ID; optional IN OUT stock value if required by the final interface. |

The functions will provide reusable read-only business results:

| Planned function | Purpose | Function category |
|---|---|---|
| `FN_WATER_POINT_EXISTS` | Checks whether a supplied water-point identifier exists in `WATER_POINTS`. | Lookup / validation |
| `FN_GET_FAULT_AGE_DAYS` | Calculates the number of days since a fault was reported, using the resolution date when available and the current date otherwise. | Calculation |
| `FN_GET_REPAIR_DURATION` | Calculates repair duration in days from `START_DATE` to `COMPLETION_DATE`, returning a documented result for incomplete jobs. | Calculation |
| `FN_IS_PART_STOCK_AVAILABLE` | Validates whether the requested quantity is available for a spare part. | Validation / lookup |

These operations belong in the database because the rules depend directly on shared database records and relationships. Keeping validation, stock changes and status-history rules close to the data helps prevent different applications from applying inconsistent rules. The functions will be read-only; data changes will be performed by procedures.

The final scripts may refine parameter details after compilation and testing, but must retain these business responsibilities.

### 2.2 How will the code keep working if the data type or size of a column changes later?

Where a PL/SQL variable represents a table column, the code will use anchored declarations such as:

- `WATER_POINTS.WATER_POINT_ID%TYPE`
- `FAULT_REPORTS.STATUS%TYPE`
- `SPARE_PARTS.QUANTITY_IN_STOCK%TYPE`
- `REPAIR_JOBS.REPAIR_COST%TYPE`

Row structures will use `table_name%ROWTYPE` when the whole row is needed. This allows variable definitions to follow the corresponding table columns when their data types or sizes are changed. Explicit conversions will only be used where a genuine conversion is required.

### 2.3 Which values in the code might change in the future, and how will hardcoding be avoided?

Values such as fault statuses, repair statuses, team statuses, stock thresholds and operational limits may change as business rules evolve. The implementation will:

- Use the values already defined by Phase IV constraints consistently.
- Avoid repeating unexplained numeric values in multiple places; use named constants for stable rules within a package.
- Read current stock, minimum stock and team status from their tables rather than assuming them.
- Avoid hardcoding generated identity values or assuming specific demo record IDs.
- Validate requested status values against the allowed values used by the existing schema.

If a rule becomes configurable, it should be stored in a configuration table rather than copied into several program units. No configuration table is assumed to exist in the current Phase IV schema.

### 2.4 Which Oracle errors can each subprogram raise, and how will they become understandable messages?

Expected errors include:

- `NO_DATA_FOUND`: the requested water point, fault, repair job, team or spare part does not exist.
- `TOO_MANY_ROWS`: a lookup expected to return one row returns more than one.
- `DUP_VAL_ON_INDEX`: a unique constraint is violated, such as duplicate part usage for the same repair job and part.
- `VALUE_ERROR`: an invalid value or conversion is encountered.
- `INVALID_NUMBER`: invalid numeric input is supplied where conversion is required.
- `ZERO_DIVIDE`: a calculation attempts division by zero, if any such calculation is introduced.
- `OTHERS`: unexpected database errors.

Business-rule violations such as insufficient stock, inactive maintenance teams, invalid status transitions, non-positive quantities and missing required input will use named application errors raised with `RAISE_APPLICATION_ERROR`. Each subprogram will have exception handling and return a clear message that identifies the failed operation without hiding the underlying cause. Unexpected errors will be re-raised after appropriate cleanup.

### 2.5 Where should each COMMIT happen: inside the procedure or in the calling program, and why?

The normal transaction owner should be the calling program or test script, not each individual procedure. This allows a caller to combine related operations into one transaction and decide when to commit.

For example, recording spare-part usage and reducing stock must succeed or fail together. The procedure will establish a savepoint before its related DML. If an error occurs, it will roll back to that savepoint and re-raise the error. It will not commit the caller's entire transaction.

The test scripts will demonstrate explicit `COMMIT`, `ROLLBACK` and `SAVEPOINT` usage, including a failed operation that leaves the affected data unchanged. A test will roll back its successful demonstration changes when appropriate so that test data is controlled.

### 2.6 What does each window-function result tell the business, and what decision could someone make from it?

The analytics folder will contain four business analyses using Oracle analytic/window functions:

1. **Rank water points by number of reported faults** using `DENSE_RANK`. This identifies locations with the greatest maintenance demand and helps prioritize inspections.
2. **Compare each fault report date with the previous report date for the same water point** using `LAG`. This helps identify repeated faults and short intervals between reports.
3. **Calculate a running total of repair costs over time** using `SUM(...) OVER`. This shows cumulative repair spending and supports budget monitoring.
4. **Rank maintenance teams by completed repair jobs** using `RANK` or `DENSE_RANK`. This supports workload and performance review, while taking care not to treat job counts alone as a complete measure of quality.

Each query will include its business question, the analytic function used, and an explanation of how to interpret the result. Analyses will use the actual Phase IV columns and available operational data.

### 2.7 How will successful compilation of every object be proved?

After creating the procedures, functions and package, the verification scripts will query Oracle's `USER_OBJECTS` and `USER_ERRORS` views. The expected result is that all intended objects have `VALID` status and no compilation errors.

The tests will also execute each procedure and function with normal, boundary and invalid inputs. Evidence screenshots will show the current PDB name, test commands and results. Compilation status alone will not be treated as proof that business behaviour is correct.

### 2.8 What naming convention will be used, and why?

The project will use consistent uppercase database object names with descriptive prefixes:

| Object | Convention | Example |
|---|---|---|
| Procedure | `PR_` | `PR_REGISTER_FAULT` |
| Function | `FN_` | `FN_WATER_POINT_EXISTS` |
| Package | `PKG_` | `PKG_WATERPOINT_OPERATIONS` |
| Cursor | `C_` | `C_PENDING_REPAIRS` |
| Exception | `E_` | `E_INSUFFICIENT_STOCK` |
| IN parameter | `P_` | `P_FAULT_REPORT_ID` |
| OUT parameter | `O_` | `O_REPAIR_JOB_ID` |
| IN OUT parameter | `IO_` | `IO_CURRENT_STATUS` |
| Local variable | `V_` | `V_AVAILABLE_STOCK` |
| Constant | `C_` | `C_DEFAULT_STATUS` |

Consistent naming makes program units easier to identify, read, test and maintain. Table and column names will continue to follow the existing Phase IV schema.

## 3. Package Design

Related operational procedures and private helper logic will be grouped in package `PKG_WATERPOINT_OPERATIONS`. Its public specification will expose the operations intended for callers. A helper routine used only inside the package will remain private in the package body.

The package will include the operational procedures and may expose suitable reusable functions where that improves the interface. Standalone functions will be used where the assignment requires separate function scripts and independent testing.

## 4. Cursor and Bulk Processing Design

At least one explicit cursor will process a collection of pending repair jobs or related operational rows. The implementation will use `BULK COLLECT` with a controlled batch size and process the fetched collection. If bulk DML is required, `FORALL` will be used where appropriate. The selected process and the reason bulk processing is useful will be documented in its script.

## 5. Testing and Evidence

Testing will cover:

- Normal valid inputs.
- Boundary cases, such as stock exactly equal to the requested quantity.
- Invalid inputs, including unknown identifiers, inactive teams, invalid statuses and insufficient stock.
- Unique and foreign-key constraint behaviour.
- Transaction rollback after a failure part-way through an operation.
- Compilation status and runtime output for every public subprogram.

Test scripts and recorded expected/actual results will be stored under `tests/phase5/`. Screenshots showing the project PDB will be stored under `screenshots/`.

## 6. Phase V File Organization

The Phase V deliverables will be organized as follows:

```text
plsql/
├── README.md
├── procedures/
├── functions/
├── packages/
└── analytics/

tests/
└── phase5/

screenshots/
```

Each SQL script will begin with a header containing the student name, student ID, group, project name, script name and purpose. Scripts will be numbered in execution order. The scripts will be compiled and tested in `B_27234_GAD_WATERPOINTCARE_DB` as `GAD_ADMIN`.

---

## 7. Implemented Phase V Objects

The following implementation files have been committed to the repository. They are prepared for execution and validation in Oracle SQL Developer; their compilation status and runtime test outcomes must be recorded after execution.

### 7.1 Stored procedures

| Execution order | Object | Purpose |
|---|---|---|
| 1 | `PR_REGISTER_FAULT` | Validate and register a fault report; return its generated ID using OUT. |
| 2 | `PR_ASSIGN_REPAIR_JOB` | Assign a fault to an active team, create a repair job and write status history. |
| 3 | `PR_UPDATE_FAULT_STATUS` | Apply an allowed fault-status transition and return the audit ID; uses IN OUT. |
| 4 | `PR_RECORD_PART_USAGE` | Insert part usage and decrement stock atomically with a savepoint. |

### 7.2 Standalone functions

| Execution order | Object | Purpose |
|---|---|---|
| 5 | `FN_WATER_POINT_EXISTS` | Lookup / validation; returns 1 or 0. |
| 6 | `FN_GET_FAULT_AGE_DAYS` | Calculates elapsed days for a fault. |
| 7 | `FN_GET_REPAIR_DURATION` | Calculates completed repair duration; NULL for incomplete repairs. |
| 8 | `FN_IS_PART_STOCK_AVAILABLE` | Validates requested quantity against current available stock. |

### 7.3 Package

- `PKG_WATERPOINT_OPERATIONS` specification and body are in `plsql/packages/`.
- Public routines: `PR_REFRESH_PART_AVAILABILITY` and `FN_ACTIVE_TEAM_COUNT`.
- Private helper: `F_PART_STATUS`.
- `PR_REFRESH_PART_AVAILABILITY` uses an explicit cursor, `BULK COLLECT` with a batch limit, and `FORALL` to update inventory availability in batches.

### 7.4 Analytics

Four analytic queries are in `plsql/analytics/`: water-point fault ranking, repeated-fault interval analysis using `LAG`, cumulative repair costs, and maintenance-team completion ranking.

### 7.5 Execution and verification order

1. Run the four procedure scripts in `plsql/procedures/` in numerical order.
2. Run the four function scripts in `plsql/functions/` in numerical order.
3. Run the package specification, then package body in `plsql/packages/`.
4. Run `plsql/15_VERIFY_PHASE5_COMPILATION.sql`.
5. Run `tests/phase5/02_test_all_phase5_objects.sql`.
6. Run `tests/phase5/04_test_invalid_inputs.sql`.
7. Run `tests/phase5/05_test_transaction_control.sql`.
8. Run each query in `plsql/analytics/`.
9. Complete `tests/phase5/03_PHASE5_TEST_RESULTS_TEMPLATE.md` with observed results.

The integrated test uses a savepoint and rolls back its demonstration DML. Do not commit the test data. The test result template is intentionally marked NOT RUN until the scripts have actually been executed in the project PDB.

**Validation status:** GitHub source files have been committed. Successful Oracle compilation and execution are not yet confirmed. Add genuine SQL Developer screenshots showing `B_27234_GAD_WATERPOINTCARE_DB` under `screenshots/` after testing.