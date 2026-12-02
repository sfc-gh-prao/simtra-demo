/* =============================================================================
   Simtra BioPharma Solutions — Sterile Fill/Finish Quality Intelligence Demo
   01: Database, warehouse, and SYNTHETIC structured data (for Cortex Analyst)

   All sponsors, products, batches and results below are FICTIONAL. Site names
   (Bloomington, IN / Halle-Westfalen, DE) and Building H are used only for
   realism; no numbers reflect real Simtra performance.

   Story baked into the data (for the demo "aha" moments):
     * Halle lines show elevated Grade A/B EM excursions + deviations from
       Sep-2025 to Mar-2026, then improve after a contamination-control CAPA.
     * Building H (Bloomington) lines PFS-H1 / LYO-H2 start filling on
       2026-11-09 and show typical start-up deviations.
     * Lyophilized products have longer release cycle times; ADCs at Halle
       carry higher visual-inspection reject rates.
   Run as a role with CREATE DATABASE + CREATE WAREHOUSE (e.g. SYSADMIN).
============================================================================= */

CREATE DATABASE IF NOT EXISTS SIMTRA_DEMO;
CREATE SCHEMA IF NOT EXISTS SIMTRA_DEMO.QUALITY;
CREATE WAREHOUSE IF NOT EXISTS SIMTRA_DEMO_WH WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 60 AUTO_RESUME = TRUE;
USE WAREHOUSE SIMTRA_DEMO_WH;
USE SCHEMA SIMTRA_DEMO.QUALITY;

-- ---------------------------------------------------------------- SITES
CREATE OR REPLACE TABLE SITES (
  SITE_ID     VARCHAR COMMENT 'Site code: BLM = Bloomington, HAL = Halle',
  SITE_NAME   VARCHAR,
  COUNTRY     VARCHAR,
  REGION      VARCHAR
) COMMENT = 'Simtra manufacturing sites';
INSERT INTO SITES VALUES
  ('BLM','Bloomington, Indiana','United States','North America'),
  ('HAL','Halle/Westfalen','Germany','Europe');

-- ---------------------------------------------------------------- FILL LINES
CREATE OR REPLACE TABLE FILL_LINES (
  LINE_ID            VARCHAR,
  SITE_ID            VARCHAR,
  BUILDING           VARCHAR,
  LINE_TYPE          VARCHAR COMMENT 'Liquid Vial, Lyophilized Vial, Prefilled Syringe, Cartridge, High-Potent Vial',
  BARRIER_TECHNOLOGY VARCHAR COMMENT 'Isolator or RABS',
  COMMISSIONED_DATE  DATE,
  MAX_UNITS_PER_BATCH NUMBER
) COMMENT = 'Aseptic filling lines';
INSERT INTO FILL_LINES VALUES
  ('BLM-V1','BLM','Building A','Liquid Vial','RABS','2010-01-01',120000),
  ('BLM-V2','BLM','Building A','Liquid Vial','Isolator','2016-06-01',150000),
  ('BLM-L1','BLM','Building B','Lyophilized Vial','Isolator','2014-03-01',60000),
  ('BLM-L2','BLM','Building B','Lyophilized Vial','Isolator','2019-09-01',80000),
  ('BLM-S1','BLM','Building C','Prefilled Syringe','Isolator','2018-01-01',200000),
  ('BLM-C1','BLM','Building C','Cartridge','Isolator','2021-05-01',180000),
  ('PFS-H1','BLM','Building H','Prefilled Syringe','Isolator','2026-11-09',250000),
  ('LYO-H2','BLM','Building H','Lyophilized Vial','Isolator','2026-11-09',90000),
  ('HAL-V1','HAL','Halle Fill 1','Liquid Vial','RABS','2008-01-01',100000),
  ('HAL-A1','HAL','Halle Fill 2','High-Potent Vial','Isolator','2017-01-01',40000),
  ('HAL-A2','HAL','Halle Fill 3','High-Potent Vial','Isolator','2024-10-01',50000);

-- ---------------------------------------------------------------- SPONSORS (fictional)
CREATE OR REPLACE TABLE SPONSORS (
  SPONSOR_ID   VARCHAR,
  SPONSOR_NAME VARCHAR,
  SPONSOR_TIER VARCHAR COMMENT 'Strategic, Core, Emerging Biotech',
  HQ_REGION    VARCHAR
) COMMENT = 'Pharma / biotech clients (fictional)';
INSERT INTO SPONSORS VALUES
  ('SP01','Northwind Biologics','Strategic','North America'),
  ('SP02','Helix Oncology','Strategic','North America'),
  ('SP03','Aurelia Therapeutics','Core','Europe'),
  ('SP04','Cobalt Bio','Emerging Biotech','North America'),
  ('SP05','Meridian Pharma','Strategic','Europe'),
  ('SP06','Tidewater Vaccines','Core','North America'),
  ('SP07','Kestrel Metabolic','Strategic','North America'),
  ('SP08','Lumen ADC Sciences','Emerging Biotech','Europe'),
  ('SP09','Granite Biosimilars','Core','Asia Pacific'),
  ('SP10','Polaris Rare Disease','Emerging Biotech','North America');

-- ---------------------------------------------------------------- PRODUCTS (fictional)
CREATE OR REPLACE TABLE PRODUCTS (
  PRODUCT_ID      VARCHAR,
  PRODUCT_NAME    VARCHAR,
  SPONSOR_ID      VARCHAR,
  MODALITY        VARCHAR COMMENT 'Monoclonal Antibody, ADC, GLP-1 Peptide, Vaccine, Small Molecule, Biosimilar, Enzyme',
  DOSAGE_FORM     VARCHAR,
  PHASE           VARCHAR COMMENT 'Clinical or Commercial',
  PRIMARY_LINE_ID VARCHAR,
  BACKUP_LINE_ID  VARCHAR COMMENT 'Used before the primary line was commissioned',
  PRICE_PER_UNIT_USD NUMBER(10,2) COMMENT 'Contract fill/finish price per unit'
) COMMENT = 'Sponsor drug products filled at Simtra (fictional)';
INSERT INTO PRODUCTS VALUES
  ('P001','NWB-101 mAb','SP01','Monoclonal Antibody','Liquid Vial','Commercial','BLM-V2','BLM-V2',4.10),
  ('P002','NWB-220 mAb','SP01','Monoclonal Antibody','Prefilled Syringe','Commercial','PFS-H1','BLM-S1',5.25),
  ('P003','HLX-ADC1','SP02','ADC','High-Potent Vial','Commercial','HAL-A1','HAL-A1',18.50),
  ('P004','HLX-ADC2','SP02','ADC','High-Potent Vial','Clinical','HAL-A2','HAL-A2',22.00),
  ('P005','AUR-55 Lyo','SP03','Enzyme','Lyophilized Vial','Commercial','BLM-L1','BLM-L1',9.80),
  ('P006','AUR-70','SP03','Small Molecule','Liquid Vial','Commercial','HAL-V1','HAL-V1',2.40),
  ('P007','CBT-9','SP04','Monoclonal Antibody','Lyophilized Vial','Clinical','BLM-L2','BLM-L2',12.00),
  ('P008','MER-Onc','SP05','Small Molecule','Liquid Vial','Commercial','HAL-V1','HAL-V1',2.90),
  ('P009','MER-ADC','SP05','ADC','High-Potent Vial','Commercial','HAL-A2','HAL-A1',19.75),
  ('P010','TWV-Flu','SP06','Vaccine','Prefilled Syringe','Commercial','BLM-S1','BLM-S1',1.85),
  ('P011','TWV-RSV','SP06','Vaccine','Liquid Vial','Clinical','BLM-V1','BLM-V1',3.10),
  ('P012','KST-GLP1 Pen','SP07','GLP-1 Peptide','Cartridge','Commercial','BLM-C1','BLM-C1',3.60),
  ('P013','KST-GLP1 PFS','SP07','GLP-1 Peptide','Prefilled Syringe','Commercial','PFS-H1','BLM-S1',3.95),
  ('P014','LUM-ADC7','SP08','ADC','High-Potent Vial','Clinical','HAL-A1','HAL-A1',24.00),
  ('P015','GRB-Ada','SP09','Biosimilar','Prefilled Syringe','Commercial','BLM-S1','BLM-S1',2.75),
  ('P016','GRB-Tras','SP09','Biosimilar','Lyophilized Vial','Commercial','LYO-H2','BLM-L2',6.40),
  ('P017','PLR-ERT','SP10','Enzyme','Lyophilized Vial','Clinical','BLM-L1','BLM-L1',15.00),
  ('P018','NWB-330','SP01','Monoclonal Antibody','Liquid Vial','Clinical','BLM-V1','BLM-V1',4.80),
  ('P019','MER-Gen','SP05','Small Molecule','Liquid Vial','Commercial','HAL-V1','HAL-V1',1.95),
  ('P020','KST-Amylin','SP07','GLP-1 Peptide','Cartridge','Clinical','BLM-C1','BLM-C1',4.20);

-- ---------------------------------------------------------------- BATCHES (~2,600)
CREATE OR REPLACE TABLE BATCHES AS
WITH g AS (
  SELECT SEQ4() AS n,
         DATEADD(day, UNIFORM(0, 698, RANDOM()), '2025-01-01'::DATE) AS fill_date,
         'P' || LPAD(UNIFORM(1, 20, RANDOM())::VARCHAR, 3, '0') AS product_id,
         UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) AS r1,
         UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) AS r2,
         UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) AS r3
  FROM TABLE(GENERATOR(ROWCOUNT => 2600))
), b AS (
  SELECT g.*, p.dosage_form, p.modality, p.price_per_unit_usd,
         IFF(pl.commissioned_date > g.fill_date, p.backup_line_id, p.primary_line_id) AS line_id
  FROM g
  JOIN PRODUCTS p ON p.product_id = g.product_id
  JOIN FILL_LINES pl ON pl.line_id = p.primary_line_id
), c AS (
  SELECT b.*, l.site_id, l.max_units_per_batch,
         -- reject-rate driver: ADCs + Halle problem window + Building H start-up
         0.006
         + IFF(b.modality = 'ADC', 0.010, 0)
         + IFF(b.dosage_form = 'Lyophilized Vial', 0.004, 0)
         + IFF(l.site_id = 'HAL' AND b.fill_date BETWEEN '2025-09-01' AND '2026-03-31', 0.012, 0)
         + IFF(l.building = 'Building H', 0.015, 0) AS base_reject_rate,
         -- probability the batch is rejected / on hold
         0.01
         + IFF(l.site_id = 'HAL' AND b.fill_date BETWEEN '2025-09-01' AND '2026-03-31', 0.06, 0)
         + IFF(l.building = 'Building H', 0.05, 0) AS fail_prob
  FROM b JOIN FILL_LINES l ON l.line_id = b.line_id
)
SELECT
  'B' || TO_CHAR(fill_date, 'YYMM') || '-' || LPAD(n::VARCHAR, 5, '0')       AS BATCH_ID,
  product_id                                                                 AS PRODUCT_ID,
  line_id                                                                    AS LINE_ID,
  site_id                                                                    AS SITE_ID,
  fill_date                                                                  AS FILL_DATE,
  ROUND(max_units_per_batch * (0.70 + 0.30 * r1))                            AS PLANNED_UNITS,
  ROUND(PLANNED_UNITS * (0.95 + 0.05 * r2))                                  AS UNITS_FILLED,
  ROUND(UNITS_FILLED * base_reject_rate * (0.5 + r3))                        AS UNITS_REJECTED,
  UNITS_FILLED - UNITS_REJECTED                                              AS UNITS_RELEASED,
  ROUND(UNITS_RELEASED * price_per_unit_usd, 2)                              AS BATCH_VALUE_USD,
  CASE
    WHEN fill_date > '2026-11-15'                     THEN 'In QA Review'
    WHEN r3 < fail_prob * 0.4                         THEN 'Rejected'
    WHEN r3 < fail_prob                               THEN 'Released After Investigation'
    ELSE 'Released'
  END                                                                        AS BATCH_STATUS,
  IFF(BATCH_STATUS = 'In QA Review', NULL, BATCH_STATUS = 'Released')       AS RIGHT_FIRST_TIME,
  IFF(BATCH_STATUS = 'In QA Review', NULL,
      ROUND(IFF(dosage_form = 'Lyophilized Vial', 24, 14) + 10 * r1
            + IFF(BATCH_STATUS <> 'Released', 18 * r2 + 6, 0)))              AS RELEASE_CYCLE_DAYS
FROM c;

-- ---------------------------------------------------------------- DEVIATIONS
CREATE OR REPLACE TABLE DEVIATIONS AS
WITH x AS (
  SELECT b.*, l.building, k.k,
         UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) AS p,
         UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) AS c1,
         UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) AS c2,
         UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) AS c3
  FROM BATCHES b
  JOIN FILL_LINES l ON l.line_id = b.line_id
  CROSS JOIN (SELECT SEQ4() AS k FROM TABLE(GENERATOR(ROWCOUNT => 3))) k
), y AS (
  SELECT x.*,
         0.10
         + IFF(batch_status <> 'Released', 0.55, 0)
         + IFF(site_id = 'HAL' AND fill_date BETWEEN '2025-09-01' AND '2026-03-31', 0.15, 0)
         + IFF(building = 'Building H', 0.20, 0) AS dev_prob
  FROM x
)
SELECT
  'DEV-' || TO_CHAR(fill_date, 'YYYY') || '-' || LPAD(ROW_NUMBER() OVER (ORDER BY fill_date, batch_id, k)::VARCHAR, 5, '0') AS DEVIATION_ID,
  batch_id AS BATCH_ID,
  line_id  AS LINE_ID,
  site_id  AS SITE_ID,
  DATEADD(day, ROUND(c3 * 3), fill_date) AS OPENED_DATE,
  CASE
    WHEN site_id = 'HAL' AND fill_date BETWEEN '2025-09-01' AND '2026-03-31' AND c1 < 0.45 THEN 'Environmental Monitoring'
    WHEN building = 'Building H' AND c1 < 0.40 THEN 'Equipment / Qualification'
    WHEN c1 < 0.18 THEN 'Environmental Monitoring'
    WHEN c1 < 0.32 THEN 'Aseptic Technique / Interventions'
    WHEN c1 < 0.50 THEN 'Equipment / Qualification'
    WHEN c1 < 0.66 THEN 'Documentation / GDP'
    WHEN c1 < 0.78 THEN 'Visual Inspection'
    WHEN c1 < 0.88 THEN 'Container Closure Integrity'
    ELSE 'Lyophilization Cycle'
  END AS CATEGORY,
  CASE WHEN c2 < IFF(batch_status = 'Rejected', 0.35, 0.03) THEN 'Critical'
       WHEN c2 < 0.30 THEN 'Major' ELSE 'Minor' END AS SEVERITY,
  CASE
    WHEN CATEGORY = 'Environmental Monitoring' THEN IFF(c3 < 0.5, 'Personnel / Gowning', 'Facility / HVAC')
    WHEN CATEGORY = 'Aseptic Technique / Interventions' THEN 'Personnel / Gowning'
    WHEN CATEGORY = 'Equipment / Qualification' THEN 'Equipment Malfunction'
    WHEN CATEGORY = 'Documentation / GDP' THEN 'Human Error'
    WHEN CATEGORY = 'Lyophilization Cycle' THEN 'Process Parameter Excursion'
    ELSE IFF(c3 < 0.5, 'Component / Supplier', 'Process Parameter Excursion')
  END AS ROOT_CAUSE_CATEGORY,
  IFF(SEVERITY <> 'Minor', 'CAPA-' || LPAD(UNIFORM(100, 999, RANDOM())::VARCHAR, 4, '0'), NULL) AS CAPA_ID,
  CASE WHEN OPENED_DATE > '2026-10-15' AND c3 < 0.7 THEN 'Open'
       ELSE 'Closed' END AS STATUS,
  IFF(STATUS = 'Closed',
      ROUND(IFF(SEVERITY = 'Minor', 8, IFF(SEVERITY = 'Major', 22, 38)) * (0.6 + c2)), NULL) AS DAYS_TO_CLOSE
FROM y
WHERE p < dev_prob / 3;

-- ---------------------------------------------------------------- ENVIRONMENTAL MONITORING (~30k samples)
CREATE OR REPLACE TABLE ENV_MONITORING AS
WITH d AS (
  SELECT DATEADD(day, SEQ4(), '2025-01-01'::DATE) AS sample_date
  FROM TABLE(GENERATOR(ROWCOUNT => 699))
), t AS (
  SELECT column1 AS sample_type, column2 AS grade, column3 AS action_limit
  FROM VALUES ('Viable Air','A',1), ('Glove Fingertip','A',1), ('Surface Contact','B',5), ('Settle Plate','B',5)
), s AS (
  SELECT l.line_id, l.site_id, l.building, d.sample_date, t.*,
         UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) AS r,
         UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) AS o,
         0.004
         + IFF(l.barrier_technology = 'RABS', 0.006, 0)
         + IFF(l.site_id = 'HAL' AND d.sample_date BETWEEN '2025-09-01' AND '2026-03-31', 0.035, 0)
         + IFF(l.building = 'Building H', 0.020, 0) AS exc_prob
  FROM FILL_LINES l
  JOIN d ON d.sample_date >= l.commissioned_date
  CROSS JOIN t
)
SELECT
  'EM-' || line_id || '-' || TO_CHAR(sample_date, 'YYYYMMDD') || '-' || LEFT(sample_type, 2) AS SAMPLE_ID,
  line_id AS LINE_ID, site_id AS SITE_ID, sample_date AS SAMPLE_DATE,
  sample_type AS SAMPLE_TYPE, grade AS CLEANROOM_GRADE, action_limit AS ACTION_LIMIT_CFU,
  IFF(r < exc_prob, action_limit + UNIFORM(0, 4, RANDOM()), IFF(r < 0.15 AND grade = 'B', UNIFORM(1, 4, RANDOM()), 0)) AS CFU_COUNT,
  CFU_COUNT >= action_limit AS IS_EXCURSION,
  IFF(IS_EXCURSION,
      CASE WHEN o < 0.40 THEN 'Staphylococcus epidermidis'
           WHEN o < 0.60 THEN 'Micrococcus luteus'
           WHEN o < 0.75 THEN 'Bacillus spp.'
           WHEN o < 0.88 THEN 'Cutibacterium acnes'
           ELSE 'Penicillium spp. (mold)' END, NULL) AS ORGANISM_IDENTIFIED
FROM s;

-- Quick sanity checks
SELECT site_id, DATE_TRUNC('quarter', fill_date) q, COUNT(*) batches,
       ROUND(AVG(right_first_time::INT)*100,1) rft_pct
FROM BATCHES GROUP BY 1,2 ORDER BY 1,2;
