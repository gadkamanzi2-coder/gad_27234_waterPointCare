# Phase VII Implementation Notes

## Application access

The application was tested locally through ORDS at:

`http://localhost:8080/ords/`

Keep the ORDS process running while using the local APEX application. The local URL is not a public deployment URL.

## Application identity

- Workspace: `waterpointcare`
- Application ID: `100`
- Application name: `WaterPointCare Rwanda (Release 1.0)`
- Database schema: `GAD_ADMIN`

## Dashboard data source

The dashboard statistics are supplied by the database view:

`VW_WPC_DASHBOARD_STATS`

The Home page dashboard cards and Dashboard Statistics page should be checked against this view when validating the displayed totals.

## Holidays data

The `HOLIDAYS` table uses an identity column for `HOLIDAY_ID). During the 2027 data-entry exercise, only `HOLIDAY_DATE`, `HOLIDAY_NAME`, and `DESCRIPTION` were supplied; the identity and default columns were populated by Oracle.

Eighteen entries were verified in SQL Workshop and confirmed visible on the APEX Holidays page. The page currently functions as a report and does not expose Add/Create actions.

## Evidence handling

Upload the screenshots listed in [SCREENSHOT_CHECKLIST.md](SCREENSHOT_CHECKLIST.md) into their matching folders. Keep original screenshots whenever possible. Avoid including credentials, personal account details, or unrelated desktop content.

## Accuracy note

This document records the implementation and checks reported during project testing. It does not claim public internet deployment, complete CRUD functionality on every page, or official confirmation of every 2027 holiday date.
