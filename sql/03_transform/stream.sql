-- ============================================================
-- STREAM
-- CDC Stream on Raw Item Master Table
-- ============================================================
-- Run as: AMERICOLD_TRANSFORM_ROLE

USE ROLE AMERICOLD_TRANSFORM_ROLE;
USE WAREHOUSE AMERICOLD_PIPELINE_WH;
USE SCHEMA AMERICOLD_DB.RAW;

CREATE STREAM IF NOT EXISTS ITEM_MASTER_STREAM
    ON TABLE AMERICOLD_DB.RAW.ITEM_MASTER
    APPEND_ONLY = TRUE  -- Only track inserts (Snowpipe only inserts)
    COMMENT = 'Tracks new rows loaded by Snowpipe for downstream transform';
