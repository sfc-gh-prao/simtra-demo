/* =============================================================================
   02: SYNTHETIC unstructured quality documents + Cortex Search service
   Document types: Deviation Investigation, CAPA, SOP, Audit Observation,
                   Sponsor Complaint, Batch Record Review, Line Start-up Report
   All content is fictional and written for demo purposes.
============================================================================= */
USE WAREHOUSE SIMTRA_DEMO_WH;
USE SCHEMA SIMTRA_DEMO.QUALITY;

CREATE OR REPLACE TABLE QUALITY_DOCUMENTS (
  DOC_ID         VARCHAR,
  DOC_TITLE      VARCHAR,
  DOC_TYPE       VARCHAR,
  SITE_ID        VARCHAR,
  LINE_ID        VARCHAR,
  EFFECTIVE_DATE DATE,
  CONTENT        VARCHAR
) COMMENT = 'Quality system documents: investigations, CAPAs, SOPs, audit findings, complaints (synthetic)';

INSERT INTO QUALITY_DOCUMENTS VALUES
('DOC-INV-2025-0412','Investigation: Grade A viable air excursion on HAL-A1 during HLX-ADC1 fill','Deviation Investigation','HAL','HAL-A1','2025-10-14',
'Summary: During the aseptic fill of HLX-ADC1 (high-potent ADC) on isolator line HAL-A1, an active viable air sample at the filling needle location recovered 2 CFU (action limit 1 CFU, Grade A). Organism identified as Staphylococcus epidermidis, a human skin commensal. Investigation: Glove integrity testing on the isolator gloves at port 3 showed a pinhole failure. Glove change history showed the glove exceeded its 30-day replacement interval by 6 days because the change was deferred during a high-utilization campaign. Video review of interventions showed two corrective interventions at the stopper bowl within 10 minutes of the sample. Root cause: Personnel / gowning and glove-management lapse. Impact: The batch was placed on hold. Media fill data for the line remain valid. Following a risk assessment and sterility test (pass), the batch was released after investigation. Corrective actions: CAPA-0731 opened to enforce hard-stop glove change intervals in the MES and add a glove leak test before each campaign.'),

('DOC-INV-2025-0533','Investigation: Recurring EM excursions in Halle Fill 1 Grade B corridor','Deviation Investigation','HAL','HAL-V1','2025-11-20',
'Summary: Trending identified seven Grade B surface and settle plate excursions on RABS line HAL-V1 between 01-Oct and 15-Nov-2025, versus a historical average of one per quarter. Organisms included Micrococcus luteus, Bacillus spp. and one Penicillium spp. mold recovery. Investigation: HVAC differential pressure logs showed intermittent loss of pressure cascade between the Grade B corridor and the Grade C airlock during door interlock faults. The disinfectant rotation had not included a sporicidal agent for 5 weeks due to a supply shortage. Root cause: Facility / HVAC contribution combined with an inadequate sporicidal rotation. Impact assessment: Two batches of MER-Onc were rejected; four batches were released after investigation. Corrective actions: Repair of the door interlock controller, reinstated weekly sporicidal application, enhanced EM trending with alert-level escalation. Linked CAPA-0758 (site-wide Contamination Control Strategy refresh).'),

('DOC-CAPA-0758','CAPA-0758: Halle Contamination Control Strategy (CCS) remediation','CAPA','HAL',NULL,'2026-01-08',
'Problem statement: Elevated environmental monitoring excursions and contamination-related deviations at the Halle site from September 2025 onward, across HAL-V1, HAL-A1 and HAL-A2. A regulatory inspection also cited weaknesses in contamination control. Actions: (1) Rewrite the site Contamination Control Strategy per EU GMP Annex 1 (2022) with a holistic risk assessment of personnel, utilities, materials and process flows. (2) Requalify HVAC with smoke studies under dynamic conditions on all three lines. (3) Retrain all aseptic operators with aseptic behavior assessments and requalify gowning. (4) Add sporicidal agent to the weekly rotation with a safety stock of 12 weeks. (5) Implement real-time EM trending dashboards with automated alert/action escalation to QA. Effectiveness check: EM excursion rate on Grade A/B returns to below 0.5 percent of samples for three consecutive months, and no Critical contamination deviations for 90 days. Status: Actions completed March 2026; effectiveness check passed June 2026.'),

('DOC-AUD-2026-003','Regulatory inspection observation summary — Halle site','Audit Observation','HAL',NULL,'2026-03-05',
'Observation 1: The firm did not adequately investigate microbial contamination excursions in Grade A areas or extend investigations to other potentially affected batches. Observation 2: Procedures designed to prevent microbiological contamination of sterile drug products were not established or followed, including glove integrity and intervention controls. Observation 3: Trending of environmental monitoring data was not performed with sufficient frequency to detect adverse trends. Response commitments: Link all EM excursions to batch impact assessments, retrospective review of 24 months of EM data, and completion of CAPA-0758. Note: This is a synthetic demo document summarizing typical aseptic-processing observations.'),

('DOC-SOP-EM-001','SOP-EM-001: Environmental Monitoring Program for Aseptic Processing Areas','SOP',NULL,NULL,'2025-02-01',
'Purpose: Define the environmental monitoring program for Grade A and Grade B cleanrooms. Limits: Grade A viable air, settle plates, contact plates and glove fingertips: action limit 1 CFU; any growth requires investigation. Grade B surface contact and settle plates: alert 3 CFU, action 5 CFU. Responsibilities: Microbiology performs identification to species level for all Grade A recoveries and all action-level Grade B recoveries. Escalation: Any Grade A excursion must be reported to QA within 4 hours and the impacted batch placed on hold. Two alert-level results at the same location within 7 days trigger an adverse-trend investigation. Trending: Monthly trend reports by line, location and organism; real-time dashboard review daily by the Microbiology lead.'),

('DOC-SOP-GLV-004','SOP-GLV-004: Isolator Glove and Sleeve Integrity Management','SOP',NULL,NULL,'2026-02-15',
'Purpose: Ensure the integrity of isolator gloves and sleeves. Requirements: Visual inspection before each use; physical leak test (pressure decay) before each campaign and at the end of each batch for high-potent lines; mandatory replacement every 30 days or 200 hours of use, whichever comes first. The MES enforces a hard stop if a glove exceeds its interval; overrides are not permitted. Any failed leak test is treated as a potential breach of the Grade A environment and requires a deviation and batch impact assessment. Revision history: Revision 3 (Feb-2026) added the MES hard stop per CAPA-0731.'),

('DOC-SOP-INT-007','SOP-INT-007: Aseptic Interventions — Inherent and Corrective','SOP',NULL,NULL,'2025-06-10',
'Purpose: Define allowable aseptic interventions. Inherent interventions (e.g., stopper bowl replenishment, weight checks) must be validated in media fills. Corrective interventions (e.g., clearing a fallen vial, needle realignment) must be documented in the batch record with time, operator, and location. Limits: More than 5 corrective interventions per hour, or any non-validated intervention, requires QA notification and a deviation. Operators must use sterile tools and keep first air unobstructed. Video recording of the critical zone is required for all high-potent and ADC fills.'),

('DOC-SOP-VI-010','SOP-VI-010: 100% Visual Inspection and AQL for Parenterals','SOP',NULL,NULL,'2025-04-01',
'Purpose: Define 100% visual inspection (manual and automated) for filled units. Defect classes: Critical (e.g., cracks, particulate matter, missing stopper), Major (e.g., cosmetic defects affecting closure, fill volume), Minor (cosmetic). Reject rate alert limits: Liquid vial 1.0 percent, lyophilized vial 1.5 percent, prefilled syringe 1.0 percent, high-potent ADC vial 2.0 percent. Exceeding the alert limit triggers a deviation. AQL sampling after 100% inspection: critical 0.065, major 0.65. Lyophilized cake appearance defects (collapse, meltback) are evaluated against product-specific defect libraries.'),

('DOC-INV-2026-0091','Investigation: Elevated visual inspection rejects for HLX-ADC2','Deviation Investigation','HAL','HAL-A2','2026-02-02',
'Summary: Batch reject rate of 3.4 percent exceeded the 2.0 percent alert limit for high-potent ADC vials. The dominant defect was visible particulate (proteinaceous) and glass-adjacent cosmetic defects. Investigation: Particle identification showed proteinaceous aggregates. A hold-time excursion between thaw and filtration of 2.5 hours over the validated limit was documented. Root cause: Process parameter excursion (hold time) during a staffing shortage on night shift. Impact: Batch released after investigation with additional AQL sampling; sponsor Helix Oncology notified per the quality agreement. Corrective action: Electronic hold-time timers with MES alarms; shift staffing model review.'),

('DOC-CMP-2026-014','Sponsor complaint: Late release of NWB-101 batches','Sponsor Complaint','BLM','BLM-V2','2026-04-22',
'Northwind Biologics raised a complaint that three commercial NWB-101 batches were released 9 to 12 days later than the contractual 21-day release target. Analysis: Two batches were delayed by documentation / GDP deviations found during batch record review (missing second-person verification of filter integrity test), one by a delayed sterility test retest. Response: Implemented review-by-exception in the electronic batch record, added a pre-release documentation checklist, and committed to weekly release-status reporting to the sponsor. Commercial impact: Sponsor requested a quarterly business review on release cycle time performance.'),

('DOC-BRR-2026-031','Batch record review trends — Q2 2026 Bloomington','Batch Record Review','BLM',NULL,'2026-07-10',
'Summary of batch record review findings for Bloomington in Q2 2026. The most frequent errors were missing or late signatures, incorrect time entries, and transcription errors in manual weight checks. Documentation / GDP deviations represented about 18 percent of all deviations. Lines BLM-V1 and BLM-L1, which still use partially paper-based records, had three times the GDP error rate of the electronic-batch-record lines. Recommendation: Accelerate electronic batch record rollout to BLM-V1 and BLM-L1 by Q1 2027; targeted GDP retraining for second shift.'),

('DOC-INV-2026-0388','Investigation: Lyophilization cycle shelf-temperature excursion on BLM-L2','Deviation Investigation','BLM','BLM-L2','2026-06-18',
'Summary: During primary drying of CBT-9 (clinical mAb), shelf temperature exceeded the set point by 4 degrees C for 47 minutes due to a failed thermal fluid pump. Investigation: Product temperature probes remained below the collapse temperature. Residual moisture and cake appearance were within specification. Root cause: Equipment malfunction (pump bearing wear); the preventive maintenance interval was not aligned with run hours. Impact: Batch released after investigation. CAPA-0814: Move lyophilizer pump PM to a run-hour basis and add vibration monitoring.'),

('DOC-SUR-2026-H01','Building H start-up report — PFS-H1 and LYO-H2 (first 3 weeks)','Line Start-up Report','BLM','PFS-H1','2026-11-30',
'Building H opened on 09-Nov-2026 with prefilled syringe line PFS-H1 and lyophilized vial line LYO-H2 entering commercial operation after successful process performance qualification and three consecutive media fills. Start-up observations: Equipment / qualification deviations dominate (nest denesting jams on PFS-H1, a lyophilizer loading system alignment fault on LYO-H2). Visual inspection reject rates are running above long-term targets as automated inspection recipes are tuned, especially for KST-GLP1 PFS and NWB-220. EM performance: a small number of Grade B excursions during the first week attributed to construction-related particulates; Grade A performance is within limits. Outlook: Recipe optimization and operator proficiency are expected to bring reject rates to target within 60 days. Capacity: Building H contributes to the plan to grow the filling-line network from 11 to 18 lines by 2027.'),

('DOC-SOP-CCI-012','SOP-CCI-012: Container Closure Integrity Testing','SOP',NULL,NULL,'2025-08-01',
'Purpose: Define deterministic container closure integrity (CCI) testing methods (headspace gas analysis, vacuum decay, high-voltage leak detection) for vials, prefilled syringes and cartridges. Prefilled syringes and cartridges require 100% high-voltage leak detection. Any CCI failure above the alert limit requires a deviation and evaluation of component lots (stoppers, plungers, seals) and capping/crimping parameters. Component supplier changes require CCI requalification.'),

('DOC-INV-2026-0455','Investigation: CCI failures on KST-GLP1 Pen cartridges','Deviation Investigation','BLM','BLM-C1','2026-08-05',
'Summary: High-voltage leak detection rejected 0.4 percent of KST-GLP1 Pen cartridges, versus a typical 0.05 percent. Investigation: Failures clustered on one plunger lot from a secondary supplier. Dimensional analysis showed plunger diameter at the low end of specification. Root cause: Component / supplier. Impact: Affected units rejected via 100% inspection; batches released. Actions: Supplier corrective action request issued; incoming inspection tightened; sponsor Kestrel Metabolic informed. Given GLP-1 demand growth, a dual-sourcing qualification for plungers was accelerated.'),

('DOC-SOP-DEV-002','SOP-DEV-002: Deviation Management and Classification','SOP',NULL,NULL,'2025-03-01',
'Purpose: Define how deviations are recorded, classified and closed. Classification: Critical — potential impact on sterility assurance or patient safety; Major — potential impact on product quality requiring investigation; Minor — no impact on product quality. Timelines: Minor deviations closed within 15 days; Major within 30 days; Critical within 45 days with QA head approval. All Major and Critical deviations require root cause analysis and a CAPA. Batches with open Critical deviations cannot be released. Root cause categories: Personnel / Gowning, Facility / HVAC, Equipment Malfunction, Human Error, Process Parameter Excursion, Component / Supplier.'),

('DOC-AUD-2026-011','Sponsor audit summary — Kestrel Metabolic at Bloomington','Audit Observation','BLM',NULL,'2026-09-17',
'Kestrel Metabolic performed a two-day quality audit focused on cartridge and prefilled syringe operations supporting its GLP-1 portfolio, including readiness of Building H. No critical findings. Two minor observations: (1) supplier qualification files for a secondary plunger supplier lacked a completed CCI requalification report at the time of audit; (2) training records for two new Building H operators were pending QA approval. The sponsor commended the isolator technology and real-time EM trending. Follow-up: Both observations closed by 30-Oct-2026.'),

('DOC-CAPA-0731','CAPA-0731: Isolator glove interval enforcement','CAPA','HAL','HAL-A1','2025-10-20',
'Problem statement: Isolator glove changes on HAL-A1 were deferred during a high-utilization campaign, contributing to a Grade A excursion (DOC-INV-2025-0412). Actions: MES hard stop on glove intervals, pre-campaign leak testing, glove change KPI on the daily tier meeting board, and extension to all isolator lines at both sites. Effectiveness: Zero overdue gloves across all isolator lines for six consecutive months; verified May 2026.');

-- Change tracking is required for Cortex Search on a table source
ALTER TABLE QUALITY_DOCUMENTS SET CHANGE_TRACKING = TRUE;

CREATE OR REPLACE CORTEX SEARCH SERVICE QUALITY_DOCS_SEARCH
  ON CONTENT
  ATTRIBUTES DOC_TYPE, SITE_ID, LINE_ID
  WAREHOUSE = SIMTRA_DEMO_WH
  TARGET_LAG = '1 day'
  COMMENT = 'Semantic search over Simtra quality documents (investigations, CAPAs, SOPs, audits, complaints)'
AS (
  SELECT DOC_ID, DOC_TITLE, DOC_TYPE, SITE_ID, LINE_ID, EFFECTIVE_DATE, CONTENT
  FROM QUALITY_DOCUMENTS
);

-- Smoke test
SELECT PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
  'SIMTRA_DEMO.QUALITY.QUALITY_DOCS_SEARCH',
  '{"query": "root cause of Grade A excursions in Halle", "columns": ["DOC_ID","DOC_TITLE"], "limit": 3}'
)) AS results;
