
#!/usr/bin/env bash
set -Eeuo pipefail

: "${AWS_REGION:?AWS_REGION is required}"
: "${MASTER_SECRET_ARN:?MASTER_SECRET_ARN is required}"
: "${DB_HOST:?DB_HOST is required}"
: "${DB_NAME:?DB_NAME is required}"
: "${APP_SECRET_NAME:?APP_SECRET_NAME is required}"

APP_DB_USER="shackpulse_app"
DB_PORT="${DB_PORT:-5432}"

MASTER_SECRET="$(aws secretsmanager get-secret-value \
  --region "$AWS_REGION" \
  --secret-id "$MASTER_SECRET_ARN" \
  --query SecretString \
  --output text)"

MASTER_USER="$(jq -r '.username' <<< "$MASTER_SECRET")"
MASTER_PASSWORD="$(jq -r '.password' <<< "$MASTER_SECRET")"

APP_PASSWORD="$(openssl rand -hex 32)"

JWT_SECRET="$(openssl rand -hex 64)"

export PGPASSWORD="$MASTER_PASSWORD"

psql \
  --host="$DB_HOST" \
  --port="$DB_PORT" \
  --username="$MASTER_USER" \
  --dbname="$DB_NAME" \
  --set=ON_ERROR_STOP=1 \
  --set=app_user="$APP_DB_USER" \
  --set=app_password="$APP_PASSWORD" <<'SQL'
SELECT format('CREATE ROLE %I LOGIN PASSWORD %L', :'app_user', :'app_password')
WHERE NOT EXISTS (
  SELECT 1 FROM pg_roles WHERE rolname = :'app_user'
)
\gexec

SELECT format('ALTER ROLE %I WITH LOGIN PASSWORD %L', :'app_user', :'app_password')
\gexec

GRANT CONNECT ON DATABASE shackpulse TO shackpulse_app;
GRANT USAGE, CREATE ON SCHEMA public TO shackpulse_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO shackpulse_app;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA public TO shackpulse_app;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO shackpulse_app;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO shackpulse_app;
SQL

unset PGPASSWORD MASTER_PASSWORD MASTER_SECRET

SECRET_JSON="$(jq -n \
  --arg username "$APP_DB_USER" \
  --arg password "$APP_PASSWORD" \
  --arg host "$DB_HOST" \
  --arg port "$DB_PORT" \
  --arg database "$DB_NAME" \
  --arg jwt "$JWT_SECRET" \
  '{
    DB_USER: $username,
    DB_PASSWORD: $password,
    DB_HOST: $host,
    DB_PORT: $port,
    DB_NAME: $database,
    DB_SSL: "true",
    JWT_SECRET: $jwt,
  }')"

if aws secretsmanager describe-secret \
  --region "$AWS_REGION" \
  --secret-id "$APP_SECRET_NAME" >/dev/null 2>&1; then

  aws secretsmanager put-secret-value \
    --region "$AWS_REGION" \
    --secret-id "$APP_SECRET_NAME" \
    --secret-string "$SECRET_JSON" >/dev/null
else
  aws secretsmanager create-secret \
    --region "$AWS_REGION" \
    --name "$APP_SECRET_NAME" \
    --secret-string "$SECRET_JSON" >/dev/null
fi

unset APP_PASSWORD JWT_SECRET SECRET_JSON

echo "Application database user provisioned successfully."
