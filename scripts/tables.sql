/** Subscription **/
CREATE TABLE IF NOT EXISTS subscriptions_aggregate (
  subscriptions INTEGER NOT NULL,
  domain VARCHAR NOT NULL,
  hour timestamp with time zone NOT NULL,
  instance VARCHAR NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS unique_subscriptions_idx ON subscriptions_aggregate (domain, hour, instance);

/** Events **/
CREATE TABLE IF NOT EXISTS events_aggregate (
  events INTEGER NOT NULL,
  domain VARCHAR NOT NULL,
  hour timestamp with time zone NOT NULL,
  instance VARCHAR NOT NULL,
  type VARCHAR NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS unique_events_idx ON events_aggregate (domain, hour, instance, type);

-- Index on event datetime, increasing select performance
CREATE INDEX IF NOT EXISTS events_aggregate_hour_to_week ON events_aggregate (hour);

/** User Daily Visits 
* in fact it is more device daily visits as one line links to a device_id
**/
CREATE TABLE IF NOT EXISTS user_daily_visits (
  user_id VARCHAR NOT NULL,
  device_id VARCHAR NOT NULL,
  visit_ts timestamp with time zone NOT NULL,
  user_agent VARCHAR NOT NULL,
  instance VARCHAR NOT NULL,
  domain VARCHAR NOT NULL,
  platform VARCHAR, /* can be null */
  device_type VARCHAR, /* can be null */
  visit_date DATE /* can be null */
);

/* tables have been altered */ 
/* 

ALTER TABLE user_daily_visits
ADD COLUMN platform VARCHAR;

ALTER TABLE user_daily_visits
ADD COLUMN device_type VARCHAR;

ALTER TABLE user_daily_visits
ADD COLUMN visit_date DATE;

*/




CREATE UNIQUE INDEX IF NOT EXISTS unique_user_daily_idx ON user_daily_visits (user_id, device_id, visit_ts);
CREATE INDEX IF NOT EXISTS user_daily_visits_visit_ts_desc_idx ON user_daily_visits (visit_ts DESC);
CREATE INDEX IF NOT EXISTS user_daily_visits_visit_date_desc_idx ON user_daily_visits (visit_date DESC);

/* test index to speed up invalid data retrieval */ 
CREATE INDEX IF NOT EXISTS user_daily_visits_platform_null_idx ON user_daily_visits (platform) WHERE platform IS NULL;




/** Accounts data aggregate data 
user_id	account_data_type	content	instance domain
**/
CREATE TABLE IF NOT EXISTS account_data_aggregate (
  user_id VARCHAR NOT NULL,
  account_data_type VARCHAR NOT NULL,
  content VARCHAR,
  instance VARCHAR NOT NULL,
  domain VARCHAR NOT NULL
);

/* create a unique index to avoid duplicates when importing data */
CREATE UNIQUE INDEX IF NOT EXISTS account_data_aggregate_pk ON account_data_aggregate (user_id, account_data_type);
CREATE INDEX IF NOT EXISTS account_data_aggregate_domain_idx ON account_data_aggregate (domain);
CREATE INDEX IF NOT EXISTS account_data_aggregate_type_idx ON account_data_aggregate (account_data_type);
CREATE INDEX IF NOT EXISTS account_data_aggregate_instance_idx ON account_data_aggregate (instance);

/** SSO aggregate data
**/
/* deprecated in favor of sso_mas_aggregate
CREATE TABLE IF NOT EXISTS sso_aggregate (
  total_users INTEGER NOT NULL,
  domain VARCHAR NOT NULL,
  instance VARCHAR NOT NULL,
  only_pwd INTEGER NOT NULL,
  pwd_and_prococonnect INTEGER NOT NULL,
  only_proconnect INTEGER NOT NULL,
  added_date DATE NOT NULL DEFAULT current_date   -- new column to store added date
);

/* create a unique index to avoid duplicates when importing data */
CREATE INDEX IF NOT EXISTS unique_sso_aggregate_domain_idx ON sso_aggregate (added_date, domain, instance);
CREATE INDEX IF NOT EXISTS sso_aggregate_domain_idx ON sso_aggregate (domain);
CREATE INDEX IF NOT EXISTS sso_aggregate_instance_idx ON sso_aggregate (instance);
CREATE INDEX IF NOT EXISTS sso_aggregate_added_date_idx ON sso_aggregate (added_date);
*/


/** SSO MAS aggregate data**/
CREATE TABLE IF NOT EXISTS sso_mas_aggregate (
  total_users INTEGER NOT NULL,
  domain VARCHAR NOT NULL,
  instance VARCHAR NOT NULL,
  with_password_only INTEGER NOT NULL,
  with_password_and_sso INTEGER NOT NULL,
  with_sso_only INTEGER NOT NULL,
  with_proconnect INTEGER NOT NULL,
  with_moncompte INTEGER NOT NULL,
  added_date DATE NOT NULL DEFAULT current_date   -- new column to store added date
);

/* create a unique index to avoid duplicates when importing data */
CREATE UNIQUE INDEX IF NOT EXISTS unique_sso_mas_aggregate_domain_idx ON sso_mas_aggregate (added_date, domain, instance);
CREATE INDEX IF NOT EXISTS sso_mas_aggregate_domain_idx ON sso_mas_aggregate (domain);
CREATE INDEX IF NOT EXISTS sso_mas_aggregate_instance_idx ON sso_mas_aggregate (instance);
CREATE INDEX IF NOT EXISTS sso_mas_aggregate_added_date_idx ON sso_mas_aggregate (added_date);