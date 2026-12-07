/* Insert data from the csv file into the DB. */
/* import workflow : https://github.com/tchapgouv/tchap-infra/blob/master/ansible/roles/matrix-synapse-stats/templates/views/sso_views.sql.j2 */

CREATE TEMPORARY TABLE sso_mas_aggregate_temp (
    total_users INTEGER,
    domain VARCHAR,
    instance VARCHAR,
    with_password_only INTEGER,
    with_password_and_sso INTEGER,
    with_sso_only INTEGER,
    with_proconnect INTEGER,
    with_moncompte INTEGER
);

-- CSV file has fields in this order : total_users,domain,instance,with_password_only,with_password_and_sso,with_sso_only,with_proconnect,with_moncompte
-- If it changes, change this line or it will break.
\copy sso_aggregate_temp(total_users,domain,instance,with_password_only,with_password_and_sso,with_sso_only,with_proconnect,with_moncompte) FROM '/app/sso_mas.csv' DELIMITER ',' CSV HEADER;


-- current date is added automaticaly by table definition
INSERT INTO sso_mas_aggregate
SELECT *
FROM sso_aggregate_temp
ON CONFLICT DO NOTHING;
