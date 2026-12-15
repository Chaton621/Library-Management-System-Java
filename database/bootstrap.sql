\set ON_ERROR_STOP on

BEGIN;
\ir schema.sql
\ir add_fine_support.sql
\ir add_chat_support.sql
\ir add_fine_rate_config.sql
COMMIT;
