USE ROLE SYSADMIN;
CREATE WAREHOUSE IF NOT EXISTS tasty_bytes_dbt_wh
  WITH WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE;

DESCRIBE WAREHOUSE tasty_bytes_dbt_wh;

SHOW WAREHOUSES;

CREATE DATABASE tasty_bytes_dbt_db;
CREATE SCHEMA tasty_bytes_dbt_db.dev;
CREATE SCHEMA tasty_bytes_dbt_db.prod;
CREATE SCHEMA tasty_bytes_dbt_db.integrations;

USE tasty_bytes_dbt_db.integrations;
CREATE OR REPLACE SECRET tasty_bytes_dbt_db.integrations.tb_dbt_git_secret
  TYPE = password
  USERNAME = 'LiJY'
  PASSWORD = '<your_github_personal_access_token>';

USE ROLE ACCOUNTADMIN;
CREATE OR REPLACE API INTEGRATION tb_dbt_git_api_integration
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('https://github.com/LiJY')
  -- Comment out the following line if your forked repository is public
--   ALLOWED_AUTHENTICATION_SECRETS = (tasty_bytes_dbt_db.integrations.tb_dbt_git_secret)
  ENABLED = TRUE;

USE ROLE SYSADMIN;


-- Create NETWORK RULE for external access integration

CREATE OR REPLACE NETWORK RULE dbt_network_rule
  MODE = EGRESS
  TYPE = HOST_PORT
  -- Minimal URL allowlist that is required for dbt deps
  VALUE_LIST = (
    'hub.getdbt.com',
    'codeload.github.com'
    );

/*
Trial account does not support EXTERNAL ACCESS INTEGRATION, so the following code is commented out. If you are using a paid account, you can uncomment and run it to create the EXTERNAL ACCESS INTEGRATION for dbt.
-- Create EXTERNAL ACCESS INTEGRATION for dbt access to external dbt package locations
USE ROLE ACCOUNTADMIN;
CREATE OR REPLACE EXTERNAL ACCESS INTEGRATION dbt_ext_access
  ALLOWED_NETWORK_RULES = (dbt_network_rule)
  ENABLED = TRUE;
*/

USE ROLE SYSADMIN;