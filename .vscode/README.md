Sr. Business Process Specialist – Machine Sales & PINS  
Requisition ID: R0000358567  
Candidate: Felicia “Mari” Stricklin  
Global PINS Integrity & Revenue Reconciliation Engine  
(VS Code, Snowflake & Power BI)  
Email: stricklinmari@proto.me  

# Global PINS Integrity & Revenue Reconciliation Engine

Author: Felicia “Mari” Stricklin  
Target role: Sr. Business Process Specialist – Machine Sales & PINS (Caterpillar)

## Overview

This project is a Snowflake + VS Code + Power BI demo showing how I would:

- Model machine master data (PINS) and payments.
- Surface PINS/data quality issues (missing PINS, invalid regions, unknown models, duplicate PINS).
- Reconcile machine PINS to payment streams.
- Provide clean CAT-only views for reporting.

It has three layers.

---

## 1. Snowflake (Data & Logic)

- **Database/schema:** `EQUIPMENT_DB.MACHINE_SALES_PINS`

- **Tables:**
  - `MACHINES` – mock fleet & PINS data with intentional issues.
  - `PAYMENTS` – mock payment data keyed by `PINS_RAW`.

- **Views:**
  - `V_MACHINES_STD` – normalized regions, CAT vs NON_CAT.
  - `V_CAT_SALES_CLEAN` – clean CAT-only sales (no missing PINS, no `MARS`, no `UNKNOWN` model, no competitor).
  - `V_DATA_QUALITY_ISSUES` – rows with missing PINS, invalid region (`MARS`), unknown model.
  - `V_DUPLICATE_PINS` – duplicate PINS and counts.
  - `V_PAYMENT_CONSISTENCY` – machines without payments and payments without machines.
  - `V_CAT_SALES_SUMMARY` – machine count, total sales, distinct PINS by Sales Region.

---

## 2. VS Code / SQL (Blueprint)

- **File:** `machine_sales_pins_setup.sql`

This script:

- Creates `EQUIPMENT_DB.MACHINE_SALES_PINS`.
- Loads the `MACHINES` and `PAYMENTS` sample data.
- Creates all of the views listed above.
- Includes a final audit query that joins machines and payments by PINS for WSA-style checks.

---

## 3. Power BI (Layer 3 – What People See)

Connected to my Snowflake trial using the Snowflake connector, pointing at `EQUIPMENT_DB.MACHINE_SALES_PINS`.

- **Page 1: “Clean CAT PINS & Revenue – Machine Sales Snapshot”**
  - Clustered column chart: Sum of Sale Amount by Machine Model from `V_CAT_SALES_CLEAN`.
  - Shows what CAT revenue looks like when PINS/regions/models are valid and competitor data is removed.

- **Page 2: “PINS Integrity & Revenue Reconciliation – Issues & Exceptions”**
  - Column chart: Count of `PRIMARY_ISSUE` by `PRIMARY_ISSUE` from `V_DATA_QUALITY_ISSUES`
    (`MISSING_PIN`, `INVALID_REGION`, `UNKNOWN_MODEL`).
  - Bar chart: Sum of `DUP_COUNT` by PINS/MODEL/REGION from `V_DUPLICATE_PINS`
    (for example, `CAT320X101` with `DUP_COUNT = 4`).
  - Highlights “grief”: broken PINS and identity issues that need resolution.

---

## How It Fits Together

- Snowflake holds the **engine** (tables + views for PINS and payments).
- `machine_sales_pins_setup.sql` in this repo is the **source of truth** for that engine.
- Power BI sits on top of the Snowflake views to show:
  - The clean CAT-only view leadership would see.
  - The PINS/data issues and duplicate PINS that must be fixed to trust the numbers.

---

## Live Power BI Report

> Access note: This report is hosted in my Power BI Service tenant. Because it uses organizational authentication, you’ll need a compatible corporate or business Microsoft account and access to my workspace to view the interactive data.

If you have access, you can open the report here:  
[Asset Reconciliation Master – Power BI Report](https://app.powerbi.com/reportEmbed?reportId=c9b817bd-ce59-4e3f-9b03-2a780d658fe7&autoAuth=true&ctid=2fe795af-fdcd-4f83-832e-1d3de92955b8&actionBarEnabled=true&reportCopilotInEmbed=true)
