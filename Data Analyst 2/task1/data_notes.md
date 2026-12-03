# Task 1: DHIS2 Data Extraction Notes

## 1. Data Source & Extraction Method
* **Source Instance:** DHIS2 Demo Server (`play.im.dhis2.org/dev/`) — Sierra Leone Demo Database.
* **Extraction Tool:** DHIS2 **Data Visualizer** app (`Download -> Plain data source -> CSV -> Name`). Using the *Plain data source (Name)* option exported human-readable labels in a normalized, long tabular format (`Data`, `Period`, `Organisation unit`, `Value`) ready for relational database ingestion.
* **Geographic Granularity:** District level (all 13 districts in Sierra Leone).
* **Temporal Granularity:** Monthly, covering the most recent 12-month reporting window with available data (**`[e.g., October 2025 – September 2026]`**).

---

## 2. Selected Indicators by Programme Area

| Programme Area | Raw File | Exact DHIS2 Indicator(s) Selected | Selection Rationale |
| :--- | :--- | :--- | :--- |
| **Malaria** | `malaria.csv` | **`[e.g., Confirmed malaria cases / RDT positive]`** & **`[e.g., Malaria tests conducted / RDT positive + negative]`** | Provides both numerator (confirmed cases) and denominator (total tests) needed to calculate district malaria positivity rates and flag anomalies (>100%). |
| **Maternal Health** | `maternal_health.csv` | **`[e.g., ANC 1st visit]`** | Core routine indicator tracking early maternal healthcare access and antenatal service utilization across districts. |
| **Immunisation** | `immunisation.csv` | **`[e.g., Penta 3 / DPT-HepB-Hib 3rd dose]`** | Standard benchmark indicator for routine childhood immunisation coverage and health system follow-up. |
| **Organisation Units** | `organisation_units.csv` | District & Parent Hierarchy (`Organisation unit`, `Parent`) | Master reference table used in Task 2 to standardize district names, attach parent regions, and identify districts with 0% reporting completeness. |

---

## 3. Extraction Challenges & Workarounds
* **Organisation Unit CSV Export Limitation:** In DHIS2 version 2.44, the **Import/Export -> Metadata Export** module restricts exports to `.json` and `.xml` formats (CSV export is disabled on both the UI and API endpoints). To preserve a reproducible workflow, the full organisation unit hierarchy was exported as `metadata.json` and converted to `organisation_units.csv` via script to extract district names and parent mappings.

---

## 4. Initial Data Quality Observations (Raw Data)
* **Missing Reports vs. Zero Values:** Several district-month combinations had blank/unreported entries rather than explicit `0` values. These were preserved as `NULL` rather than imputed as `0` so non-reporting is clearly distinguished from zero clinical activity.
* **Text Formatting & Period Labels:** Month periods exported as text strings (`Month YYYY`, e.g., `September 2026`) rather than ISO `YYYYMM` codes, requiring explicit sorting logic during SQL analysis and dashboarding.
* **Positivity Rate Anomalies:** **`[Note whether any district showed confirmed cases > tests conducted, or state: "No districts exceeded a 100% malaria positivity rate in the most recent reporting month."]`**
