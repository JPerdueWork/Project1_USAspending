USE USAspending_Gold;
GO

-- Q1: Top 20 Recipients per Federal FY
SELECT * FROM gold.vw_q1_top_recipients ORDER BY fed_fiscal_year, [rank];

-- Q2: Bureau Spending Split & Shift Over Time
SELECT * FROM gold.vw_q2_bureau_split ORDER BY fed_fiscal_year, obligated_dollars DESC;

-- Q3a: Spending by 2-Digit NAICS Economic Sector
SELECT * FROM gold.vw_q3_spending_by_naics_sector ORDER BY total_obligated_dollars DESC;

-- Q3b: Spending by Product & Service Code (PSC)
SELECT TOP 20 * FROM gold.vw_q3_spending_by_psc ORDER BY obligated_dollars DESC;

-- Q4: State & Regional Spending
SELECT * FROM gold.vw_q4_state_spending_by_region ORDER BY obligated_dollars DESC;

-- Q5: Vendor Concentration (Top 10 vs. All Others)
SELECT * FROM gold.vw_q5_vendor_concentration ORDER BY fed_fiscal_year;

-- Q6: Contract Durations by Contract Type
SELECT * FROM gold.vw_q6_contract_durations ORDER BY median_days DESC;

-- Q7: Outlay Payout Rates by Contract Type
SELECT * FROM gold.vw_q7_outlay_payout_rates ORDER BY total_award_value DESC;

-- Q8: First-Time Vendors per Year
SELECT * FROM gold.vw_q8_first_time_vendors ORDER BY fed_fiscal_year;

-- Q9: Client Fiscal Quarter Summary (September Rush Lift)
SELECT * FROM gold.vw_q9_client_quarter_rush_summary ORDER BY client_start_fq;
