# WaterPointCare Rwanda — Phase V Test Results

**Student:** Gad Kamanzi  
**Student ID:** 27234  
**Group:** B  
**PDB:** `B_27234_GAD_WATERPOINTCARE_DB`  
**Schema:** `GAD_ADMIN`

> Complete the Actual Result and Status columns after running the SQL scripts in Oracle SQL Developer. Do not mark a test PASS until its output has been observed.

## 1. Compilation verification

| Test | Expected result | Actual result | Status |
|---|---|---|---|
| Run `plsql/15_VERIFY_PHASE5_COMPILATION.sql` | All four procedures, four functions, package specification and package body are VALID; USER_ERRORS returns no rows | Pending Oracle execution | NOT RUN |

## 2. Procedure and function tests

| Object | Test case | Expected result | Actual result | Status |
|---|---|---|---|---|
| PR_REGISTER_FAULT | Existing water point and valid details | New fault ID returned; status OPEN | Pending | NOT RUN |
| PR_REGISTER_FAULT | Unknown water point | Clear application error; no row inserted | Pending | NOT RUN |
| PR_ASSIGN_REPAIR_JOB | Existing OPEN fault and ACTIVE team | Repair job ID returned; fault becomes ASSIGNED; audit row written | Pending | NOT RUN |
| PR_ASSIGN_REPAIR_JOB | Missing fault/team or inactive team | Clear application error | Pending | NOT RUN |
| PR_UPDATE_FAULT_STATUS | ASSIGNED to IN_PROGRESS | Status updated; audit ID returned | Pending | NOT RUN |
| PR_UPDATE_FAULT_STATUS | Invalid status transition | Clear application error; no status change | Pending | NOT RUN |
| PR_RECORD_PART_USAGE | Valid repair, available part and quantity | Usage row inserted; stock reduced | Pending | NOT RUN |
| PR_RECORD_PART_USAGE | Duplicate job/part or insufficient stock | Clear application error; stock and usage unchanged | Pending | NOT RUN |
| FN_WATER_POINT_EXISTS | Existing and unknown water point IDs | Returns 1 and 0 respectively | Pending | NOT RUN |
| FN_GET_FAULT_AGE_DAYS | Existing fault | Non-negative elapsed day count | Pending | NOT RUN |
| FN_GET_REPAIR_DURATION | Completed and incomplete repair | Duration in days; NULL if dates incomplete | Pending | NOT RUN |
| FN_IS_PART_STOCK_AVAILABLE | Enough stock and invalid quantity | Returns 1/0; rejects non-positive quantity | Pending | NOT RUN |

## 3. Package and bulk processing

| Test | Expected result | Actual result | Status |
|---|---|---|---|
| `PKG_WATERPOINT_OPERATIONS.FN_ACTIVE_TEAM_COUNT` | Count of active maintenance teams | Pending | NOT RUN |
| `PKG_WATERPOINT_OPERATIONS.PR_REFRESH_PART_AVAILABILITY` | Explicit cursor uses BULK COLLECT; FORALL updates part availability; processed row count displayed | Pending | NOT RUN |

## 4. Window-function analyses

| Script | Business meaning | Actual result | Status |
|---|---|---|---|
| 11_rank_water_points_by_faults.sql | Rank water points by fault count | Pending | NOT RUN |
| 12_compare_faults_using_lag.sql | Days between successive fault reports at each water point | Pending | NOT RUN |
| 13_running_repair_cost.sql | Cumulative repair costs | Pending | NOT RUN |
| 14_rank_maintenance_teams.sql | Rank teams by completed repair jobs | Pending | NOT RUN |

## 5. Transaction test

The integrated test creates a fault, repair job, part usage and status audit entry, then rolls back to its savepoint. Verify that the inserted test rows are absent and the original stock quantity is restored.

| Script | Expected result | Actual result | Status |
|---|---|---|---|
| `05_test_transaction_control.sql` | SAVEPOINT rollback restores stock; COMMIT completes without net data change; full ROLLBACK restores stock | Pending | NOT RUN |

**Evidence screenshots:** Add screenshots to the repository's `Screenshoots/` directory after execution. Each screenshot should show the project PDB name and the relevant SQL Developer output.
