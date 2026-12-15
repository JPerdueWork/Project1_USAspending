-- ============================================================
-- 1. Create Gold Schema
-- ============================================================
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'gold')
BEGIN
    EXEC('CREATE SCHEMA [gold]');
END
GO

-- ============================================================
-- 2. Lookup Tables (Reference Dimensions for Views)
-- ============================================================

DROP TABLE IF EXISTS gold.dim_naics_sector;
CREATE TABLE gold.dim_naics_sector (
    sector_code VARCHAR(2) PRIMARY KEY,
    sector_name NVARCHAR(150) NOT NULL
);
GO

INSERT INTO gold.dim_naics_sector (sector_code, sector_name) VALUES
('11', N'Agriculture, Forestry, Fishing and Hunting'),
('21', N'Mining, Quarrying, and Oil and Gas Extraction'),
('22', N'Utilities'),
('23', N'Construction'),
('31', N'Manufacturing'),
('32', N'Manufacturing'),
('33', N'Manufacturing'),
('42', N'Wholesale Trade'),
('44', N'Retail Trade'),
('45', N'Retail Trade'),
('48', N'Transportation and Warehousing'),
('49', N'Transportation and Warehousing'),
('51', N'Information'),
('52', N'Finance and Insurance'),
('53', N'Real Estate and Rental and Leasing'),
('54', N'Professional, Scientific, and Technical Services'),
('55', N'Management of Companies and Enterprises'),
('56', N'Administrative and Support and Waste Management'),
('61', N'Educational Services'),
('62', N'Health Care and Social Assistance'),
('71', N'Arts, Entertainment, and Recreation'),
('72', N'Accommodation and Food Services'),
('81', N'Other Services (except Public Administration)'),
('92', N'Public Administration');
GO

DROP TABLE IF EXISTS gold.dim_state_region;
CREATE TABLE gold.dim_state_region (
    state_code VARCHAR(20) PRIMARY KEY,
    state_name NVARCHAR(100) NOT NULL,
    census_region NVARCHAR(50) NOT NULL
);
GO

INSERT INTO gold.dim_state_region (state_code, state_name, census_region) VALUES
('AL', N'Alabama', N'South'), ('AK', N'Alaska', N'West'), ('AZ', N'Arizona', N'West'),
('AR', N'Arkansas', N'South'), ('CA', N'California', N'West'), ('CO', N'Colorado', N'West'),
('CT', N'Connecticut', N'Northeast'), ('DE', N'Delaware', N'South'), ('DC', N'District of Columbia', N'South'),
('FL', N'Florida', N'South'), ('GA', N'Georgia', N'South'), ('HI', N'Hawaii', N'West'),
('ID', N'Idaho', N'West'), ('IL', N'Illinois', N'Midwest'), ('IN', N'Indiana', N'Midwest'),
('IA', N'Iowa', N'Midwest'), ('KS', N'Kansas', N'Midwest'), ('KY', N'Kentucky', N'South'),
('LA', N'Louisiana', N'South'), ('ME', N'Maine', N'Northeast'), ('MD', N'Maryland', N'South'),
('MA', N'Massachusetts', N'Northeast'), ('MI', N'Michigan', N'Midwest'), ('MN', N'Minnesota', N'Midwest'),
('MS', N'Mississippi', N'South'), ('MO', N'Missouri', N'Midwest'), ('MT', N'Montana', N'West'),
('NE', N'Nebraska', N'Midwest'), ('NV', N'Nevada', N'West'), ('NH', N'New Hampshire', N'Northeast'),
('NJ', N'New Jersey', N'Northeast'), ('NM', N'New Mexico', N'West'), ('NY', N'New York', N'Northeast'),
('NC', N'North Carolina', N'South'), ('ND', N'North Dakota', N'Midwest'), ('OH', N'Ohio', N'Midwest'),
('OK', N'Oklahoma', N'South'), ('OR', N'Oregon', N'West'), ('PA', N'Pennsylvania', N'Northeast'),
('RI', N'Rhode Island', N'Northeast'), ('SC', N'South Carolina', N'South'), ('SD', N'South Dakota', N'Midwest'),
('TN', N'Tennessee', N'South'), ('TX', N'Texas', N'South'), ('UT', N'Utah', N'West'),
('VT', N'Vermont', N'Northeast'), ('VA', N'Virginia', N'South'), ('WA', N'Washington', N'West'),
('WV', N'West Virginia', N'South'), ('WI', N'Wisconsin', N'Midwest'), ('WY', N'Wyoming', N'West'),
('PR', N'Puerto Rico', N'Territory'), ('VI', N'U.S. Virgin Islands', N'Territory'),
('GU', N'Guam', N'Territory'), ('AS', N'American Samoa', N'Territory'), ('MP', N'Northern Mariana Islands', N'Territory');
GO

-- ============================================================
-- 3. Gold Question Tables (DDL)
-- ============================================================

DROP TABLE IF EXISTS gold.q1_top_recipients;
CREATE TABLE gold.q1_top_recipients (
    fed_fiscal_year INT NOT NULL,
    recipient_id NVARCHAR(100) NULL,
    canonical_recipient_name NVARCHAR(255) NOT NULL,
    obligated_dollars DECIMAL(18, 2) NOT NULL,
    [rank] INT NOT NULL
);
GO

DROP TABLE IF EXISTS gold.q2_bureau_split;
CREATE TABLE gold.q2_bureau_split (
    fed_fiscal_year INT NOT NULL,
    bureau_clean NVARCHAR(255) NOT NULL,
    obligated_dollars DECIMAL(18, 2) NOT NULL,
    pct_share DECIMAL(6, 2) NOT NULL,
    yoy_share_shift_pct_pts DECIMAL(6, 2) NULL
);
GO

DROP TABLE IF EXISTS gold.q3_work_naics;
CREATE TABLE gold.q3_work_naics (
    naics_code VARCHAR(20) PRIMARY KEY,
    obligated_dollars DECIMAL(18, 2) NOT NULL,
    transaction_count INT NOT NULL,
    naics_description NVARCHAR(500) NULL
);
GO

DROP TABLE IF EXISTS gold.q3_work_psc;
CREATE TABLE gold.q3_work_psc (
    psc_code VARCHAR(20) PRIMARY KEY,
    obligated_dollars DECIMAL(18, 2) NOT NULL,
    transaction_count INT NOT NULL,
    psc_description NVARCHAR(500) NULL
);
GO

DROP TABLE IF EXISTS gold.q4_state_spending;
CREATE TABLE gold.q4_state_spending (
    clean_state VARCHAR(50) PRIMARY KEY,
    obligated_dollars DECIMAL(18, 2) NOT NULL,
    transaction_count INT NOT NULL,
    pct_share DECIMAL(6, 2) NOT NULL
);
GO

DROP TABLE IF EXISTS gold.q5_vendor_concentration;
CREATE TABLE gold.q5_vendor_concentration (
    fed_fiscal_year INT NOT NULL,
    vendor_tier VARCHAR(50) NOT NULL,
    vendor_count INT NOT NULL,
    obligated_dollars DECIMAL(18, 2) NOT NULL,
    dollar_share_pct DECIMAL(6, 2) NOT NULL
);
GO

DROP TABLE IF EXISTS gold.q6_duration_by_type;
CREATE TABLE gold.q6_duration_by_type (
    contract_award_type NVARCHAR(100) NULL,
    contract_count INT NOT NULL,
    mean_days DECIMAL(10, 1) NOT NULL,
    median_days DECIMAL(10, 1) NOT NULL,
    max_days INT NOT NULL
);
GO

DROP TABLE IF EXISTS gold.q6_longest_contracts;
CREATE TABLE gold.q6_longest_contracts (
    generated_internal_id NVARCHAR(150) PRIMARY KEY,
    award_id NVARCHAR(100) NULL,
    canonical_recipient_name NVARCHAR(255) NULL,
    contract_award_type NVARCHAR(100) NULL,
    start_date DATE NULL,
    end_date DATE NULL,
    duration_days INT NOT NULL,
    award_amount DECIMAL(18, 2) NULL,
    total_obligated_from_transactions DECIMAL(18, 2) NULL
);
GO

DROP TABLE IF EXISTS gold.q7_outlay_payout_rates;
CREATE TABLE gold.q7_outlay_payout_rates (
    contract_award_type NVARCHAR(100) NULL,
    contract_count INT NOT NULL,
    total_award_value DECIMAL(18, 2) NOT NULL,
    total_outlays DECIMAL(18, 2) NOT NULL,
    median_contract_payout_pct DECIMAL(8, 2) NOT NULL,
    weighted_payout_pct DECIMAL(8, 2) NOT NULL
);
GO

DROP TABLE IF EXISTS gold.q8_first_time_vendors;
CREATE TABLE gold.q8_first_time_vendors (
    fed_fiscal_year INT PRIMARY KEY,
    new_vendor_count INT NOT NULL
);
GO

DROP TABLE IF EXISTS gold.q9_client_fiscal_starts;
CREATE TABLE gold.q9_client_fiscal_starts (
    client_start_fy INT NOT NULL,
    client_start_fq INT NOT NULL,
    client_start_fq_name VARCHAR(20) NOT NULL,
    contracts_started INT NOT NULL
);
GO

-- ============================================================
-- 4. Gold Views (Covering Questions 1 through 9)
-- ============================================================

DROP VIEW IF EXISTS gold.vw_spending_by_naics_sector;
DROP VIEW IF EXISTS gold.vw_state_spending_by_region;
DROP VIEW IF EXISTS gold.vw_client_quarter_rush_summary;
GO

-- Q1 View: Top 20 Recipients per Federal FY
CREATE OR ALTER VIEW gold.vw_q1_top_recipients AS
SELECT
    fed_fiscal_year,
    [rank],
    recipient_id,
    canonical_recipient_name AS vendor_name,
    obligated_dollars,
    CAST(
        obligated_dollars * 100.0 / NULLIF(SUM(obligated_dollars) OVER (PARTITION BY fed_fiscal_year), 0)
        AS DECIMAL(6, 2)
    ) AS pct_of_top20_dollars
FROM gold.q1_top_recipients;
GO

-- Q2 View: Bureau Spending Split & Shift Over Time
CREATE OR ALTER VIEW gold.vw_q2_bureau_split AS
SELECT
    fed_fiscal_year,
    CASE bureau_clean
        WHEN N'Federal Aviation Administration' THEN N'FAA'
        WHEN N'Federal Highway Administration' THEN N'FHWA'
        WHEN N'Federal Transit Administration' THEN N'FTA'
        WHEN N'Maritime Administration' THEN N'MARAD'
        WHEN N'National Highway Traffic Safety Administration' THEN N'NHTSA'
        WHEN N'Federal Railroad Administration' THEN N'FRA'
        WHEN N'Federal Motor Carrier Safety Administration' THEN N'FMCSA'
        WHEN N'Pipeline and Hazardous Materials Safety Administration' THEN N'PHMSA'
        WHEN N'Immediate Office of the Secretary of Transportation' THEN N'OST'
        WHEN N'Saint Lawrence Seaway Development Corporation' THEN N'GLS'
        ELSE bureau_clean
    END AS bureau_abbrev,
    bureau_clean AS bureau_full_name,
    obligated_dollars,
    pct_share,
    yoy_share_shift_pct_pts
FROM gold.q2_bureau_split;
GO

-- Q3a View: Spending Rolled Up to 2-Digit NAICS Economic Sector
CREATE OR ALTER VIEW gold.vw_q3_spending_by_naics_sector AS
SELECT
    LEFT(w.naics_code, 2) AS sector_code,
    COALESCE(s.sector_name, N'Unknown / Missing Sector') AS sector_name,
    SUM(w.obligated_dollars) AS total_obligated_dollars,
    SUM(w.transaction_count) AS total_transactions,
    CAST(
        SUM(w.obligated_dollars) * 100.0 / NULLIF(SUM(SUM(w.obligated_dollars)) OVER (), 0)
        AS DECIMAL(6, 2)
    ) AS pct_of_agency_spend
FROM gold.q3_work_naics w
LEFT JOIN gold.dim_naics_sector s
    ON LEFT(w.naics_code, 2) = s.sector_code
GROUP BY LEFT(w.naics_code, 2), COALESCE(s.sector_name, N'Unknown / Missing Sector');
GO

-- Q3b View: Top Product & Service Codes (PSC) with Share of Agency Spend
CREATE OR ALTER VIEW gold.vw_q3_spending_by_psc AS
SELECT
    psc_code,
    psc_description,
    obligated_dollars,
    transaction_count,
    CAST(
        obligated_dollars * 100.0 / NULLIF(SUM(obligated_dollars) OVER (), 0)
        AS DECIMAL(6, 2)
    ) AS pct_of_agency_spend
FROM gold.q3_work_psc;
GO

-- Q4 View: State Spending Enriched with Full State Names & Census Regions
CREATE OR ALTER VIEW gold.vw_q4_state_spending_by_region AS
SELECT
    st.clean_state AS state_code,
    COALESCE(r.state_name, st.clean_state) AS location_name,
    COALESCE(r.census_region, N'Foreign / Unknown') AS census_region,
    st.obligated_dollars,
    st.transaction_count,
    st.pct_share
FROM gold.q4_state_spending st
LEFT JOIN gold.dim_state_region r
    ON st.clean_state = r.state_code;
GO

-- Q5 View: Vendor Concentration Pivoted Side-by-Side (Top 10 vs. All Others per Year)
CREATE OR ALTER VIEW gold.vw_q5_vendor_concentration AS
SELECT
    fed_fiscal_year,
    MAX(CASE WHEN vendor_tier = 'Top 10 Vendors' THEN vendor_count END) AS top_10_vendor_count,
    MAX(CASE WHEN vendor_tier = 'Top 10 Vendors' THEN obligated_dollars END) AS top_10_dollars,
    MAX(CASE WHEN vendor_tier = 'Top 10 Vendors' THEN dollar_share_pct END) AS top_10_share_pct,
    MAX(CASE WHEN vendor_tier = 'All Other Vendors' THEN vendor_count END) AS other_vendor_count,
    MAX(CASE WHEN vendor_tier = 'All Other Vendors' THEN obligated_dollars END) AS other_dollars,
    MAX(CASE WHEN vendor_tier = 'All Other Vendors' THEN dollar_share_pct END) AS other_share_pct
FROM gold.q5_vendor_concentration
GROUP BY fed_fiscal_year;
GO

-- Q6 View: Contract Duration Summary by Award Type (in Days, Months, and Years)
CREATE OR ALTER VIEW gold.vw_q6_contract_durations AS
SELECT
    COALESCE(contract_award_type, N'Unknown') AS contract_award_type,
    contract_count,
    mean_days,
    CAST(mean_days / 30.44 AS DECIMAL(8, 1)) AS mean_months,
    median_days,
    CAST(median_days / 365.25 AS DECIMAL(8, 2)) AS median_years,
    max_days,
    CAST(max_days / 365.25 AS DECIMAL(8, 2)) AS max_years
FROM gold.q6_duration_by_type;
GO

-- Q7 View: Outlay Payout Rates by Contract Type (with Remaining Unpaid Balance)
CREATE OR ALTER VIEW gold.vw_q7_outlay_payout_rates AS
SELECT
    COALESCE(contract_award_type, N'Unknown') AS contract_award_type,
    contract_count,
    total_award_value,
    total_outlays,
    (total_award_value - total_outlays) AS remaining_unpaid_balance,
    median_contract_payout_pct,
    weighted_payout_pct
FROM gold.q7_outlay_payout_rates;
GO

-- Q8 View: New First-Time Vendors per Year (with YoY Change & Running Total)
CREATE OR ALTER VIEW gold.vw_q8_first_time_vendors AS
SELECT
    fed_fiscal_year,
    new_vendor_count,
    new_vendor_count - LAG(new_vendor_count) OVER (ORDER BY fed_fiscal_year) AS yoy_vendor_change,
    SUM(new_vendor_count) OVER (ORDER BY fed_fiscal_year ROWS UNBOUNDED PRECEDING) AS cumulative_unique_vendors
FROM gold.q8_first_time_vendors;
GO

-- Q9 View: Client Fiscal Quarter Summary Showing September Rush Lift
CREATE OR ALTER VIEW gold.vw_q9_client_quarter_rush_summary AS
SELECT
    client_start_fq,
    CASE client_start_fq
        WHEN 1 THEN N'Q1 (Jul-Sep: Contains Federal Sept Rush)'
        WHEN 2 THEN N'Q2 (Oct-Dec)'
        WHEN 3 THEN N'Q3 (Jan-Mar)'
        WHEN 4 THEN N'Q4 (Apr-Jun)'
    END AS quarter_label,
    COUNT(DISTINCT client_start_fy) AS years_observed,
    SUM(contracts_started) AS total_contracts_started,
    CAST(AVG(CAST(contracts_started AS DECIMAL(10, 2))) AS DECIMAL(10, 1)) AS avg_contracts_per_quarter
FROM gold.q9_client_fiscal_starts
GROUP BY client_start_fq;
GO
