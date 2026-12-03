# Task 3 — Dashboard Notes (`District Health Intelligence Dashboard`)

## Design Decisions
- **DHIS2 Fallback Platform:** Built directly in the DHIS2 Data Visualizer and Dashboard apps as permitted under the assignment guidance after Apache Superset / Preset setup issues prevented generating a Superset `.zip` export.
- **Plain-Language Titles & Officer Guidance:** Used clear, non-technical titles (*Malaria Burden by District (December 2026)*, *12-Month National Malaria Trend*, and *Combined District Health Summary (December 2026)*) and added an on-dashboard text note explaining how to read test counts, interpret reporting gaps, and filter by district.
- **Visual Hierarchy & Sorting:** Ordered the district malaria bar chart from highest to lowest burden while hiding empty districts so district officers can immediately identify priority hotspots alongside the 12-month national trend and multi-programme district summary table.

## Limitations
- **Reporting Completeness Gap:** For December 2026, *Fully Immunized child* had 0% reporting completeness across districts (consistent with the completeness check in Task 2), leaving that column blank for the latest reporting month.
- **Raw Counts vs. Derived Rates:** Because DHIS2 Data Visualizer plots aggregate indicator counts directly, the dashboard displays positive and negative RDT counts rather than pre-computed SQL malaria positivity rates (%).

## Future Improvement
- With more time, I would add a dedicated **malaria test positivity rate (%)** indicator alongside raw test counts and a **reporting completeness (%)** banner so district officers can immediately distinguish low transmission from missing facility submissions.
