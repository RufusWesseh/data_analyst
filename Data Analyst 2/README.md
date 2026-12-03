# Health Intelligence Centre (HIC) — Data Analyst Technical Assessment

## Overview
This repository contains my submission for Tasks 1–3 of the National Health Intelligence Center (NHIC) Data Analyst technical assessment using the DHIS2 demo instance (`play.im.dhis2.org/dev`), covering district-level malaria, maternal health, and immunisation data.

## Folder Structure
- `README.md` — Project overview, tools used, workflow notes, and known limitations.
- `task1/raw_data/` — Downloaded DHIS2 CSV exports for malaria, maternal health, immunisation, and organisation units.
- `task1/data_notes.md` — Notes on selected indicators, reporting periods, organisation unit levels, and initial observations.
- `task2/cleaning_and_analysis.sql` — SQL cleaning and analytical queries clearly organised with section comments.
- `task2/outputs/` — CSV exports of each analytical result (district malaria summary, 12-month malaria trend, data completeness check, and combined district summary).
- `task3/screenshots/` — Dashboard screenshots (`01_dashboard_overview.png` and `02_dashboard_filtered.png`).
- `task3/dashboard_notes.md` — Dashboard design decisions, limitations, and planned future improvements.

## Tools, Workflow & Known Limitations
- **DHIS2 & SQL:** Exported aggregate monthly district data from the DHIS2 Data Visualizer / Analytics apps and used SQL to standardise district names, handle missing values, compute malaria case positivity rates, evaluate 12-month reporting completeness, and generate combined district summary tables.
- **Dashboard Fallback (`task3/superset_dashboard.zip` omitted):** Because Apache Superset / Preset setup issues prevented generating an exported Superset `.zip` package, I built the interactive dashboard directly in **DHIS2 Data Visualizer and Dashboard** as permitted under Section 8 of the assignment rules and included browser screenshots (`01_dashboard_overview.png` and `02_dashboard_filtered.png`) in `task3/screenshots/`.
- **Data Completeness Observation:** In December 2026, *Fully Immunized child* had 0% reporting completeness across districts (matching the Task 2 completeness findings), resulting in blank cells for that column in the latest-month summary table.
- **AI Assistance:** Used AI tools during the workflow for step-by-step troubleshooting, SQL and documentation drafting, and verification of deliverables.
