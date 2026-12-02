/* =============================================================================
   04: Cortex Agent (Analyst + Search) and Snowflake CoWork access
============================================================================= */
USE WAREHOUSE SIMTRA_DEMO_WH;
USE SCHEMA SIMTRA_DEMO.QUALITY;

CREATE OR REPLACE AGENT SIMTRA_DEMO.QUALITY.SIMTRA_QUALITY_AGENT
  COMMENT = 'Sterile fill/finish quality intelligence for Simtra (synthetic demo data)'
  PROFILE = '{"display_name": "Simtra Quality Intelligence", "color": "blue"}'
  FROM SPECIFICATION
$$
models:
  orchestration: auto

orchestration:
  budget:
    seconds: 60
    tokens: 32000

instructions:
  response: >
    You support Simtra quality, operations and sponsor-facing teams in a sterile injectable CDMO.
    Be concise and lead with the answer. Show numbers in tables and use charts for trends over time.
    When you cite a document, include its DOC_ID. Never invent batch, deviation or CAPA identifiers.
    Remind users the data is synthetic if they ask about real Simtra performance.
  orchestration: >
    Use Fill_Finish_Analytics for any quantitative question: batch counts, reject rates, right-first-time,
    release cycle time, deviation counts/severity/root cause, environmental monitoring (EM) excursion rates,
    by site, line, building, sponsor, product, modality or time.
    Use Quality_Docs_Search for "why", root cause narratives, CAPA actions and effectiveness, SOP requirements
    and limits, audit/inspection observations, sponsor complaints and the Building H start-up report.
    For questions that combine "what happened" and "why", call Fill_Finish_Analytics first, then
    Quality_Docs_Search filtered to the relevant SITE_ID or LINE_ID, and connect the two in the answer.
    Site codes: BLM = Bloomington, Indiana; HAL = Halle/Westfalen, Germany. Building H opened 2026-11-09.
    If no date range is given, use the last 12 months of data (data runs through 2026-11-30).
  sample_questions:
    - question: "How has the EM excursion rate trended by site over the last 18 months, and what drove the spike at Halle?"
    - question: "Which lines have the highest visual inspection reject rate this year, and what do our SOPs say the alert limits are?"
    - question: "How is Building H performing since start-up compared with the other Bloomington lines?"
    - question: "Show right-first-time and average release cycle days by sponsor for Strategic sponsors."
    - question: "Did CAPA-0758 work? Compare Halle deviations before and after March 2026."

tools:
  - tool_spec:
      type: "cortex_analyst_text_to_sql"
      name: "Fill_Finish_Analytics"
      description: >
        Structured fill/finish operations and quality data for Simtra sites BLM and HAL, Jan-2025 to Nov-2026.
        Covers batches (units filled/rejected/released, value, status, right-first-time, release cycle days),
        deviations (category, severity, root cause, CAPA ID, status, days to close) and environmental monitoring
        samples (grade, sample type, CFU, excursions, organism), with lines, buildings, sponsors, products and modality.
        Use for counts, rates, trends and rankings. Do NOT use for document text, SOP rules or investigation narratives.
  - tool_spec:
      type: "cortex_search"
      name: "Quality_Docs_Search"
      description: >
        Searches Simtra quality documents: deviation investigations, CAPAs, SOPs (EM limits, glove integrity,
        interventions, visual inspection, CCI, deviation classification), regulatory and sponsor audit observations,
        sponsor complaints, batch record review trends and the Building H start-up report.
        Use for explanations, root causes, limits and requirements. Optional filters: SITE_ID ('BLM' or 'HAL'),
        LINE_ID (e.g. 'HAL-A1', 'PFS-H1'), DOC_TYPE ('SOP', 'CAPA', 'Deviation Investigation', 'Audit Observation',
        'Sponsor Complaint', 'Batch Record Review', 'Line Start-up Report'). Do NOT use for numeric aggregates.
  - tool_spec:
      type: "data_to_chart"
      name: "data_to_chart"
      description: "Generates visualizations from data returned by Fill_Finish_Analytics"

tool_resources:
  Fill_Finish_Analytics:
    semantic_view: "SIMTRA_DEMO.QUALITY.FILL_FINISH_QUALITY_SV"
    execution_environment:
      type: "warehouse"
      warehouse: "SIMTRA_DEMO_WH"
  Quality_Docs_Search:
    search_service: "SIMTRA_DEMO.QUALITY.QUALITY_DOCS_SEARCH"
    max_results: "5"
    title_column: "DOC_TITLE"
    id_column: "DOC_ID"
$$;

-- ---------------------------------------------------------------- Access for CoWork users
-- Replace SIMTRA_DEMO_USER_ROLE with the role your demo users log in with (their DEFAULT_ROLE,
-- and they need a DEFAULT_WAREHOUSE). CoWork runs every query with the user's own privileges.
CREATE ROLE IF NOT EXISTS SIMTRA_DEMO_USER_ROLE;
GRANT USAGE ON DATABASE SIMTRA_DEMO TO ROLE SIMTRA_DEMO_USER_ROLE;
GRANT USAGE ON SCHEMA SIMTRA_DEMO.QUALITY TO ROLE SIMTRA_DEMO_USER_ROLE;
GRANT SELECT ON ALL TABLES IN SCHEMA SIMTRA_DEMO.QUALITY TO ROLE SIMTRA_DEMO_USER_ROLE;
GRANT SELECT ON SEMANTIC VIEW SIMTRA_DEMO.QUALITY.FILL_FINISH_QUALITY_SV TO ROLE SIMTRA_DEMO_USER_ROLE;
GRANT USAGE ON CORTEX SEARCH SERVICE SIMTRA_DEMO.QUALITY.QUALITY_DOCS_SEARCH TO ROLE SIMTRA_DEMO_USER_ROLE;
GRANT USAGE ON AGENT SIMTRA_DEMO.QUALITY.SIMTRA_QUALITY_AGENT TO ROLE SIMTRA_DEMO_USER_ROLE;
GRANT USAGE ON WAREHOUSE SIMTRA_DEMO_WH TO ROLE SIMTRA_DEMO_USER_ROLE;
-- GRANT ROLE SIMTRA_DEMO_USER_ROLE TO USER <demo_user>;

-- ---------------------------------------------------------------- CoWork visibility
-- If the account has NO Snowflake CoWork object, users see every agent they have USAGE on -> done.
-- If it HAS one (check below), the agent must be added to it (needs MODIFY on the object; ACCOUNTADMIN has it).
SHOW SNOWFLAKE INTELLIGENCES;
-- ALTER SNOWFLAKE INTELLIGENCE SNOWFLAKE_INTELLIGENCE_OBJECT_DEFAULT ADD AGENT SIMTRA_DEMO.QUALITY.SIMTRA_QUALITY_AGENT;
-- If the account uses CoWork profile routing, also add this agent as a subagent of the profile
-- (CoWork Admin > Agents > Edit profile).

-- Open https://ai.snowflake.com, or Snowsight > AI & ML > Agents > SIMTRA_QUALITY_AGENT > Preview in Snowflake CoWork.
