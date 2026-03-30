# Enterprise Data Architecture & Supply Chain Analytics Portfolio

Author: Felicia “Mari” Stricklin  
Email: stricklinmari@proto.me  

## Objective

A technical repository demonstrating SQL optimization, Snowflake on AWS integration, and automated reporting logic for high‑scale industrial supply chains (Heavy Equipment / Energy / Power Systems).

---

## 1. Platform & Tooling

This portfolio focuses on a modern, cloud‑native data stack:

- **Cloud Data Platform:** Snowflake on AWS  
- **Development Environment:** VS Code (SQL, Python, YAML) with GitHub for version control  
- **BI & Reporting:** Power BI (SQL‑driven models)  
- **Generative AI:** Cortex Code (Snowflake), Claude, Grok, and GitHub Copilot to accelerate code scaffolding and documentation  

---

## 2. Core Architectural Themes

Across projects in this portfolio, I focus on:

- **SQL Optimization & Data Modeling:**  
  - Efficient, composable SQL for large fact tables (claims, orders, shipments, telemetry).  
  - Dimensional and subject‑area models that support both operational and analytical workloads (supply chain, revenue, risk).  

- **Snowflake Integration Patterns:**  
  - Database/schema design for multi‑partner and joint‑venture environments.  
  - Views and layers that separate raw ingestion, standardized domains, and business‑ready outputs.  

- **Automated Reporting Logic:**  
  - SQL‑driven datasets behind Power BI for supply chain, asset, and revenue integrity.  
  - Parameterizable queries for “what‑if” analysis (rate changes, vendor switches, process changes).  

---

## 3. Example Project: Heavy Equipment / Machine Sales & PINS

**Context:**  
A Snowflake + Power BI engine originally built for a Sr. Business Process Specialist role in Machine Sales & PINS (heavy equipment OEM). The same patterns apply to energy/power systems and large asset fleets.

**Snowflake on AWS – Data & Logic**

- **Database/Schema:** `EQUIPMENT_DB.MACHINE_SALES_PINS`  
- **Tables:**
  - `MACHINES` – machine master data with intentional integrity issues (missing PINS, invalid regions, competitor flags).  
  - `PAYMENTS` – cash flow keyed by `PINS_RAW` to enable revenue reconciliation.  

- **Views (selected):**
  - `V_MACHINES_STD` – normalized regions and brand classes for supply chain / sales analysis.  
  - `V_CAT_SALES_CLEAN` – clean OEM‑only sales (no missing PINS, no invalid regions/models).  
  - `V_DATA_QUALITY_ISSUES` – centralized view of missing PINS, invalid regions, and unknown models.  
  - `V_DUPLICATE_PINS` – detection of duplicate asset identities, a critical risk for both supply chain and revenue recognition.  
  - `V_PAYMENT_CONSISTENCY` – machines without payments and payments without machines (leakage and reconciliation risk).  
  - `V_CAT_SALES_SUMMARY` – aggregate metrics by region and asset class (counts, total sales, distinct PINS).

**VS Code / SQL – Blueprint**

- Key file: `machine_sales_pins_setup.sql`  
- Responsibilities:
  - Creates and configures `EQUIPMENT_DB.MACHINE_SALES_PINS` in Snowflake on AWS.  
  - Loads mock but realistic machine and payment data.  
  - Defines the core views above, including WSA‑style audit queries that can be reused in other industrial contexts (e.g., turbine fleets, power systems, long‑life assets).

**Power BI – Automated Reporting Layer**

- **Page 1 – Clean Revenue & Assets Snapshot**  
  - Clustered column chart: sum of sale/asset value by model or asset class.  
  - Represents the “trusted” state of data after PINS and region/model validation.

- **Page 2 – Integrity & Reconciliation Exceptions**  
  - Issue counts by type (missing ID, invalid region, unknown model).  
  - Duplicate ID counts by PINS/model/region.  
  - Designed to function as a backlog for data and process remediation.

---

## 4. Supply Chain & Operational Analytics Focus

This portfolio is designed to be extensible to:

- **Supply Chain Discrepancies:**  
  - Vendor lead times vs. promised SLAs.  
  - Cost variance across plants, regions, and suppliers.  

- **Asset & Fleet Performance:**  
  - Machine utilization, failure rates, and warranty/claims overlays.  
  - Linking asset IDs (PINS or equivalent) to both physical and financial flows.  

- **Revenue & Rate Modeling:**  
  - Contract‑driven yield analysis (by customer, region, product).  
  - Underpayment/overpayment detection via modelled “should‑have‑paid” logic.

---

## 5. Use of Generative AI

Generative AI is integrated into the way I build these systems, not treated as a separate experiment:

- **In Snowflake (Cortex Code):**  
  - Used to scaffold initial SQL and view definitions, then refined and hardened for real PINS/supply chain logic.  

- **In VS Code (Claude, Grok, GitHub Copilot):**  
  - Used to iterate quickly on complex joins, CTE patterns, and exception logic.  
  - Used to tighten documentation and explanatory text (including this README).  

All AI output is treated as a starting point. Final data models, integrity rules, and reconciliation logic are driven by my experience in risk, claims, vendor governance, and operational analytics.

---

## 6. How to Use This Repository

- Review the SQL scripts (`machine_sales_pins_setup.sql` and related files) to see how I:
  - Model industrial/supply chain entities in Snowflake on AWS.  
  - Separate raw, standardized, and business‑ready layers.  

- Review the README sections per project to understand:  
  - The business question,  
  - The data architecture,  
  - The reporting outputs (Power BI), and  
  - The generative AI contributions.

- Use this as a reference for how I would approach **enterprise data architecture and analytics** in heavy equipment, energy, or power systems supply chains.
