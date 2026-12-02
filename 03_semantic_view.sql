/* =============================================================================
   03: Semantic view for Cortex Analyst — Fill/Finish Quality & Operations
============================================================================= */
USE WAREHOUSE SIMTRA_DEMO_WH;
USE SCHEMA SIMTRA_DEMO.QUALITY;

CREATE OR REPLACE SEMANTIC VIEW SIMTRA_DEMO.QUALITY.FILL_FINISH_QUALITY_SV
  TABLES (
    sites AS SIMTRA_DEMO.QUALITY.SITES
      PRIMARY KEY (SITE_ID)
      WITH SYNONYMS = ('plant', 'facility', 'campus')
      COMMENT = 'Manufacturing sites: Bloomington (BLM, US) and Halle/Westfalen (HAL, Germany)',
    fill_lines AS SIMTRA_DEMO.QUALITY.FILL_LINES
      PRIMARY KEY (LINE_ID)
      WITH SYNONYMS = ('line', 'filling line', 'fill line')
      COMMENT = 'Aseptic filling lines, their technology and building',
    sponsors AS SIMTRA_DEMO.QUALITY.SPONSORS
      PRIMARY KEY (SPONSOR_ID)
      WITH SYNONYMS = ('client', 'customer', 'sponsor')
      COMMENT = 'Pharma and biotech clients',
    products AS SIMTRA_DEMO.QUALITY.PRODUCTS
      PRIMARY KEY (PRODUCT_ID)
      WITH SYNONYMS = ('drug product', 'program', 'molecule')
      COMMENT = 'Sponsor drug products filled under contract',
    batches AS SIMTRA_DEMO.QUALITY.BATCHES
      PRIMARY KEY (BATCH_ID)
      WITH SYNONYMS = ('lot', 'batch', 'fill')
      COMMENT = 'One row per filled batch / lot, Jan-2025 to Nov-2026',
    deviations AS SIMTRA_DEMO.QUALITY.DEVIATIONS
      PRIMARY KEY (DEVIATION_ID)
      WITH SYNONYMS = ('deviation', 'nonconformance', 'quality event')
      COMMENT = 'Quality deviations raised against batches',
    env_monitoring AS SIMTRA_DEMO.QUALITY.ENV_MONITORING
      PRIMARY KEY (SAMPLE_ID)
      WITH SYNONYMS = ('EM', 'environmental monitoring', 'micro samples')
      COMMENT = 'Daily environmental monitoring samples in Grade A/B cleanrooms'
  )
  RELATIONSHIPS (
    lines_to_sites       AS fill_lines (SITE_ID)     REFERENCES sites,
    products_to_sponsors AS products (SPONSOR_ID)    REFERENCES sponsors,
    batches_to_lines     AS batches (LINE_ID)        REFERENCES fill_lines,
    batches_to_products  AS batches (PRODUCT_ID)     REFERENCES products,
    deviations_to_batches AS deviations (BATCH_ID)   REFERENCES batches,
    em_to_lines          AS env_monitoring (LINE_ID) REFERENCES fill_lines
  )
  FACTS (
    batches.units_planned     AS PLANNED_UNITS   COMMENT = 'Planned units for the batch',
    batches.units_filled      AS UNITS_FILLED    COMMENT = 'Units actually filled',
    batches.units_rejected    AS UNITS_REJECTED  COMMENT = 'Units rejected at 100% visual inspection',
    batches.units_released    AS UNITS_RELEASED  COMMENT = 'Units released to the sponsor',
    batches.batch_value       AS BATCH_VALUE_USD COMMENT = 'Contract value of released units in USD',
    batches.release_cycle     AS RELEASE_CYCLE_DAYS COMMENT = 'Days from fill to QA release (null if still in review)',
    batches.rft_flag          AS IFF(RIGHT_FIRST_TIME, 1, 0) COMMENT = '1 if released right first time without investigation',
    deviations.days_to_close  AS DAYS_TO_CLOSE   COMMENT = 'Days to close the deviation (null if open)',
    env_monitoring.cfu        AS CFU_COUNT       COMMENT = 'Colony forming units recovered',
    env_monitoring.excursion_flag AS IFF(IS_EXCURSION, 1, 0) COMMENT = '1 if the sample met or exceeded its action limit'
  )
  DIMENSIONS (
    sites.site_id      AS SITE_ID   COMMENT = 'BLM or HAL',
    sites.site_name    AS SITE_NAME WITH SYNONYMS = ('site name', 'location') COMMENT = 'Bloomington, Indiana or Halle/Westfalen',
    sites.country      AS COUNTRY,
    fill_lines.line_id AS LINE_ID   WITH SYNONYMS = ('line code') COMMENT = 'Filling line code, e.g. HAL-A1, PFS-H1',
    fill_lines.building AS BUILDING COMMENT = 'Building; Building H is the new Bloomington expansion opened Nov-2026',
    fill_lines.line_type AS LINE_TYPE COMMENT = 'Liquid Vial, Lyophilized Vial, Prefilled Syringe, Cartridge, High-Potent Vial',
    fill_lines.barrier_technology AS BARRIER_TECHNOLOGY COMMENT = 'Isolator or RABS',
    fill_lines.commissioned_date AS COMMISSIONED_DATE,
    sponsors.sponsor_name AS SPONSOR_NAME WITH SYNONYMS = ('client name', 'customer name'),
    sponsors.sponsor_tier AS SPONSOR_TIER COMMENT = 'Strategic, Core, Emerging Biotech',
    products.product_name AS PRODUCT_NAME,
    products.modality     AS MODALITY WITH SYNONYMS = ('molecule type') COMMENT = 'Monoclonal Antibody, ADC, GLP-1 Peptide, Vaccine, Small Molecule, Biosimilar, Enzyme',
    products.dosage_form  AS DOSAGE_FORM COMMENT = 'Liquid Vial, Lyophilized Vial, Prefilled Syringe, Cartridge, High-Potent Vial',
    products.phase        AS PHASE COMMENT = 'Clinical or Commercial',
    batches.batch_id      AS BATCH_ID,
    batches.fill_date     AS FILL_DATE WITH SYNONYMS = ('manufacture date', 'batch date'),
    batches.fill_month    AS DATE_TRUNC('month', FILL_DATE) COMMENT = 'Month of fill',
    batches.fill_quarter  AS DATE_TRUNC('quarter', FILL_DATE) COMMENT = 'Quarter of fill',
    batches.batch_status  AS BATCH_STATUS COMMENT = 'Released, Released After Investigation, Rejected, In QA Review',
    deviations.deviation_id AS DEVIATION_ID,
    deviations.opened_date  AS OPENED_DATE,
    deviations.opened_month AS DATE_TRUNC('month', OPENED_DATE),
    deviations.category     AS CATEGORY WITH SYNONYMS = ('deviation type') COMMENT = 'Environmental Monitoring, Aseptic Technique / Interventions, Equipment / Qualification, Documentation / GDP, Visual Inspection, Container Closure Integrity, Lyophilization Cycle',
    deviations.severity     AS SEVERITY COMMENT = 'Critical, Major, Minor',
    deviations.root_cause   AS ROOT_CAUSE_CATEGORY COMMENT = 'Personnel / Gowning, Facility / HVAC, Equipment Malfunction, Human Error, Process Parameter Excursion, Component / Supplier',
    deviations.capa_id      AS CAPA_ID,
    deviations.status       AS STATUS COMMENT = 'Open or Closed',
    env_monitoring.sample_id    AS SAMPLE_ID,
    env_monitoring.sample_date  AS SAMPLE_DATE,
    env_monitoring.sample_month AS DATE_TRUNC('month', SAMPLE_DATE),
    env_monitoring.sample_type  AS SAMPLE_TYPE COMMENT = 'Viable Air, Glove Fingertip, Surface Contact, Settle Plate',
    env_monitoring.cleanroom_grade AS CLEANROOM_GRADE COMMENT = 'A or B',
    env_monitoring.organism AS ORGANISM_IDENTIFIED COMMENT = 'Organism identified for excursions'
  )
  METRICS (
    batches.batch_count          AS COUNT(batches.batch_id) COMMENT = 'Number of batches filled',
    batches.total_units_filled   AS SUM(batches.units_filled),
    batches.total_units_released AS SUM(batches.units_released),
    batches.total_released_value AS SUM(batches.batch_value) COMMENT = 'Contract value of released units (USD)',
    batches.reject_rate_pct      AS ROUND(100 * SUM(batches.units_rejected) / NULLIF(SUM(batches.units_filled), 0), 2)
      WITH SYNONYMS = ('visual inspection reject rate', 'VI reject rate') COMMENT = 'Units rejected / units filled, percent',
    batches.right_first_time_pct AS ROUND(100 * AVG(batches.rft_flag), 1)
      WITH SYNONYMS = ('RFT', 'first pass yield') COMMENT = 'Percent of completed batches released without investigation',
    batches.avg_release_cycle_days AS ROUND(AVG(batches.release_cycle), 1)
      WITH SYNONYMS = ('release lead time', 'cycle time') COMMENT = 'Average days from fill to QA release',
    deviations.deviation_count   AS COUNT(deviations.deviation_id),
    deviations.critical_deviation_count AS COUNT_IF(deviations.severity = 'Critical'),
    deviations.open_deviation_count AS COUNT_IF(deviations.status = 'Open'),
    deviations.avg_days_to_close AS ROUND(AVG(deviations.days_to_close), 1),
    env_monitoring.em_sample_count AS COUNT(env_monitoring.sample_id),
    env_monitoring.em_excursion_count AS SUM(env_monitoring.excursion_flag),
    env_monitoring.em_excursion_rate_pct AS ROUND(100 * AVG(env_monitoring.excursion_flag), 2)
      WITH SYNONYMS = ('EM excursion rate', 'contamination rate') COMMENT = 'Percent of EM samples at or above action limit'
  )
  COMMENT = 'Simtra sterile fill/finish quality and operations: batches, deviations, environmental monitoring (synthetic demo data)';

-- Smoke test
SELECT * FROM SEMANTIC_VIEW(
  SIMTRA_DEMO.QUALITY.FILL_FINISH_QUALITY_SV
  DIMENSIONS sites.site_name, env_monitoring.sample_month
  METRICS env_monitoring.em_excursion_rate_pct
) ORDER BY 1, 2;
