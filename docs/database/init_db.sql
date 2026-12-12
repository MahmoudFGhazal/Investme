CREATE SCHEMA "taxation";

CREATE SCHEMA "catalog";

CREATE SCHEMA "portfolio";

CREATE SCHEMA "integration";

CREATE SCHEMA "market";

CREATE SCHEMA "planning";

CREATE SCHEMA "identity";

CREATE TYPE "taxation"."calculation_basis" AS ENUM (
  'yield',
  'sale_profit',
  'redemption_amount'
);

CREATE TYPE "taxation"."tax_operation_type" AS ENUM (
  'buy',
  'sell',
  'dividend',
  'interest_on_equity',
  'fund_income',
  'amortization',
  'redemption',
  'maturity',
  'withholding'
);

CREATE TYPE "taxation"."assessment_type" AS ENUM (
  'monthly',
  'fund_tax_prepayment',
  'withholding'
);

CREATE TYPE "taxation"."assessment_status" AS ENUM (
  'draft',
  'calculated',
  'confirmed'
);

CREATE TYPE "taxation"."tax_type" AS ENUM (
  'income_tax',
  'financial_operations_tax'
);

CREATE TYPE "catalog"."instrument_type" AS ENUM (
  'stock',
  'reit',
  'etf',
  'bdr',
  'fixed_income',
  'treasury',
  'fund_share',
  'crypto',
  'other'
);

CREATE TYPE "catalog"."return_type" AS ENUM (
  'fixed_rate',
  'floating_rate',
  'hybrid',
  'variable'
);

CREATE TYPE "portfolio"."movement_type" AS ENUM (
  'buy',
  'sell',
  'deposit',
  'withdrawal',
  'dividend',
  'amortization',
  'fund_tax_prepayment',
  'bonus_shares',
  'split',
  'maturity'
);

CREATE TYPE "integration"."event_status" AS ENUM (
  'pending',
  'processing',
  'published',
  'failed'
);

CREATE TYPE "integration"."message_status" AS ENUM (
  'pending',
  'processing',
  'processed',
  'failed'
);

CREATE TYPE "market"."period_type" AS ENUM (
  'YEARLY',
  'MONTHLY'
);

CREATE TABLE "taxation"."tax_regime" (
  "tre_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "tre_code" varchar(50) UNIQUE NOT NULL,
  "tre_name" varchar(100) NOT NULL,
  "tre_description" text,
  "tre_active" boolean NOT NULL DEFAULT true
);

CREATE TABLE "taxation"."tax_rule" (
  "tru_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "tru_tre_id" uuid NOT NULL,
  "tru_tax_type" taxation.tax_type NOT NULL
);

CREATE TABLE "taxation"."tax_rule_version" (
  "trv_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "trv_tru_id" uuid NOT NULL,
  "trv_calculation_basis" taxation.calculation_basis NOT NULL,
  "trv_operation_type" taxation.tax_operation_type,
  "trv_rate" numeric(7,4) NOT NULL,
  "trv_min_days" int,
  "trv_max_days" int,
  "trv_monthly_exemption_amount" numeric(18,2),
  "trv_valid_from" date NOT NULL,
  "trv_valid_until" date,
  "trv_created_at" timestamptz NOT NULL DEFAULT (now()),
  CONSTRAINT "chk_tax_rule_version_day_range" CHECK (trv_min_days IS NULL
    OR trv_max_days IS NULL
    OR trv_min_days <= trv_max_days),
  CONSTRAINT "chk_tax_rule_version_rate_non_negative" CHECK (trv_rate >= 0)
);

CREATE TABLE "taxation"."tax_operation" (
  "top_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "top_usr_id" uuid NOT NULL,
  "top_event_id" uuid UNIQUE NOT NULL,
  "top_mov_id" uuid NOT NULL,
  "top_fin_id" uuid NOT NULL,
  "top_tcl_id" uuid NOT NULL,
  "top_operation_type" taxation.tax_operation_type NOT NULL,
  "top_operation_date" date NOT NULL,
  "top_quantity" numeric(24,8),
  "top_gross_amount" numeric(18,2) NOT NULL,
  "top_fees" numeric(18,2) NOT NULL DEFAULT 0,
  "top_cost_basis" numeric(18,2),
  "top_realized_profit" numeric(18,2),
  "top_withheld_tax" numeric(18,2) NOT NULL DEFAULT 0,
  "top_voided_at" timestamptz,
  "top_void_reason" varchar(150),
  "top_created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "taxation"."tax_assessment" (
  "tas_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "tas_usr_id" uuid NOT NULL,
  "tas_status" taxation.assessment_status NOT NULL DEFAULT 'draft',
  "tas_type" taxation.assessment_type NOT NULL,
  "tas_period" date NOT NULL,
  "tas_total_basis" numeric(18,2) NOT NULL DEFAULT 0,
  "tas_total_tax" numeric(18,2) NOT NULL DEFAULT 0,
  "tas_due_date" date,
  "tas_calculated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "taxation"."tax_assessment_item" (
  "tai_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "tai_tas_id" uuid NOT NULL,
  "tai_top_id" uuid NOT NULL,
  "tai_trv_id" uuid NOT NULL,
  "tai_basis_amount" numeric(18,2) NOT NULL,
  "tai_applied_rate" numeric(7,4) NOT NULL,
  "tai_calculated_tax" numeric(18,2) NOT NULL,
  "tai_offset_loss" numeric(18,2) NOT NULL DEFAULT 0,
  "tai_withheld_tax" numeric(18,2) NOT NULL DEFAULT 0,
  "tai_final_tax" numeric(18,2) NOT NULL
);

CREATE TABLE "catalog"."asset_class" (
  "acl_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "acl_name" varchar(60) UNIQUE NOT NULL
);

CREATE TABLE "catalog"."tax_classification" (
  "tcl_tre_id" uuid PRIMARY KEY,
  "tcl_name" varchar(80) UNIQUE NOT NULL
);

CREATE TABLE "catalog"."benchmark_index" (
  "bin_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "bin_code" varchar(20) UNIQUE NOT NULL,
  "bin_name" varchar(80) NOT NULL
);

CREATE TABLE "catalog"."financial_instrument" (
  "fin_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "fin_acl_id" uuid NOT NULL,
  "fin_tcl_id" uuid NOT NULL,
  "fin_bin_id" uuid,
  "fin_type" catalog.instrument_type NOT NULL,
  "fin_name" varchar(160) NOT NULL,
  "fin_ticker" varchar(20),
  "fin_isin" varchar(12) UNIQUE,
  "fin_issuer" varchar(160),
  "fin_currency" char(3) NOT NULL DEFAULT 'BRL',
  "fin_maturity_date" date,
  "fin_active" boolean NOT NULL DEFAULT true,
  "fin_created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "catalog"."investment_fund" (
  "ifu_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "ifu_fin_id" uuid UNIQUE NOT NULL,
  "ifu_code" varchar(18) UNIQUE NOT NULL,
  "ifu_category" varchar(60),
  "ifu_manager" varchar(120),
  "ifu_management_fee" numeric(7,4),
  "ifu_performance_fee" numeric(7,4),
  "ifu_redemption_days" int,
  "ifu_has_tax_prepayment" boolean NOT NULL DEFAULT false
);

CREATE TABLE "catalog"."broker" (
  "bro_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "bro_name" varchar(120) NOT NULL,
  "bro_code" varchar(18) UNIQUE,
  "bro_active" boolean NOT NULL DEFAULT true
);

CREATE TABLE "catalog"."offer" (
  "ofe_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "ofe_fin_id" uuid NOT NULL,
  "ofe_bro_id" uuid NOT NULL,
  "ofe_return_type" catalog.return_type,
  "ofe_index_percentage" numeric(7,3),
  "ofe_fixed_rate_yearly" numeric(7,4),
  "ofe_maturity_date" date,
  "ofe_grace_period_days" int,
  "ofe_min_amount" numeric(18,2),
  "ofe_is_default" boolean NOT NULL DEFAULT false,
  "ofe_valid_from" timestamptz NOT NULL,
  "ofe_valid_until" timestamptz,
  "ofe_created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "portfolio"."portfolio" (
  "por_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "por_usr_id" uuid NOT NULL,
  "por_name" varchar(80) NOT NULL,
  "por_is_default" boolean NOT NULL DEFAULT false,
  "por_created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "portfolio"."custody_account" (
  "cac_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "cac_por_id" uuid NOT NULL,
  "cac_bro_id" uuid NOT NULL,
  "cac_nickname" varchar(80),
  "cac_active" boolean NOT NULL DEFAULT true
);

CREATE TABLE "portfolio"."position" (
  "pos_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "pos_cac_id" uuid NOT NULL,
  "pos_ofe_id" uuid NOT NULL,
  "pos_quantity" numeric(24,8) NOT NULL DEFAULT 0,
  "pos_average_price" numeric(20,8) NOT NULL DEFAULT 0,
  "pos_invested_amount" numeric(18,2) NOT NULL DEFAULT 0,
  "pos_first_investment_date" date,
  "pos_updated_at" timestamptz NOT NULL DEFAULT (now()),
  CONSTRAINT "chk_position_quantity_non_negative" CHECK (pos_quantity >= 0)
);

CREATE TABLE "portfolio"."movement" (
  "mov_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "mov_pos_id" uuid NOT NULL,
  "mov_type" portfolio.movement_type NOT NULL,
  "mov_operation_date" date NOT NULL,
  "mov_quantity" numeric(24,8),
  "mov_unit_price" numeric(20,8),
  "mov_gross_amount" numeric(18,2) NOT NULL,
  "mov_fees" numeric(18,2) NOT NULL DEFAULT 0,
  "mov_withheld_tax" numeric(18,2) NOT NULL DEFAULT 0,
  "mov_note" varchar(255),
  "mov_created_at" timestamptz NOT NULL DEFAULT (now()),
  CONSTRAINT "chk_movement_gross_amount_non_negative" CHECK (mov_gross_amount >= 0)
);

CREATE TABLE "integration"."outbox_event" (
  "ove_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "ove_source_context" varchar(50) NOT NULL,
  "ove_aggregate_type" varchar(100) NOT NULL,
  "ove_aggregate_id" uuid NOT NULL,
  "ove_event_type" varchar(150) NOT NULL,
  "ove_event_version" int NOT NULL DEFAULT 1,
  "ove_payload" jsonb NOT NULL,
  "ove_status" integration.event_status NOT NULL DEFAULT 'pending',
  "ove_occurred_at" timestamptz NOT NULL,
  "ove_created_at" timestamptz NOT NULL DEFAULT (now()),
  "ove_published_at" timestamptz,
  "ove_retry_count" int NOT NULL DEFAULT 0,
  "ove_last_error" text,
  "ove_locked_at" timestamptz,
  "ove_locked_by" varchar(100)
);

CREATE TABLE "integration"."inbox_message" (
  "inm_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "inm_event_id" uuid NOT NULL,
  "inm_consumer" varchar(50) NOT NULL,
  "inm_payload" jsonb,
  "inm_status" integration.message_status NOT NULL DEFAULT 'pending',
  "inm_received_at" timestamptz NOT NULL DEFAULT (now()),
  "inm_processed_at" timestamptz,
  "inm_retry_count" int NOT NULL DEFAULT 0,
  "inm_last_error" text
);

CREATE TABLE "market"."data_provider" (
  "dpr_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "dpr_name" varchar(60) UNIQUE NOT NULL,
  "dpr_base_url" varchar(255),
  "dpr_active" boolean NOT NULL DEFAULT true
);

CREATE TABLE "market"."quote" (
  "quo_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "quo_fin_id" uuid NOT NULL,
  "quo_dpr_id" uuid NOT NULL,
  "quo_reference_date" date NOT NULL,
  "quo_close_price" numeric(20,8) NOT NULL,
  "quo_open_price" numeric(20,8),
  "quo_high_price" numeric(20,8),
  "quo_low_price" numeric(20,8),
  "quo_volume" numeric(24,2),
  "quo_collected_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "market"."index_rate" (
  "ira_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "ira_bin_id" uuid NOT NULL,
  "ira_bin_code" varchar(20) NOT NULL,
  "ira_dpr_id" uuid NOT NULL,
  "ira_reference_date" date NOT NULL,
  "ira_period" market.period_type NOT NULL,
  "ira_value" numeric(12,6) NOT NULL,
  "ira_collected_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "planning"."target_allocation" (
  "tal_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "tal_usr_id" uuid NOT NULL,
  "tal_acl_id" uuid NOT NULL,
  "tal_target_percentage" numeric(5,2) NOT NULL,
  "tal_updated_at" timestamptz NOT NULL DEFAULT (now()),
  CONSTRAINT "chk_target_allocation_percentage" CHECK (tga_percentage >= 0 AND tga_percentage <= 100)
);

CREATE TABLE "planning"."projection" (
  "pro_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "pro_por_id" uuid NOT NULL,
  "pro_goa_id" uuid,
  "pro_assumptions" jsonb NOT NULL,
  "pro_result" jsonb NOT NULL,
  "pro_generated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "planning"."portfolio_snapshot" (
  "psn_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "psn_por_id" uuid NOT NULL,
  "psn_reference_date" date NOT NULL,
  "psn_total_amount" numeric(18,2) NOT NULL,
  "psn_generated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "planning"."portfolio_snapshot_class" (
  "psc_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "psc_psn_id" uuid NOT NULL,
  "psc_acl_id" uuid NOT NULL,
  "psc_current_amount" numeric(18,2) NOT NULL,
  "psc_current_percentage" numeric(5,2) NOT NULL,
  "psc_target_percentage" numeric(5,2)
);

CREATE TABLE "identity"."app_user" (
  "usr_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "usr_name" varchar(120) NOT NULL,
  "usr_email" varchar(160) UNIQUE NOT NULL,
  "usr_password_hash" varchar(255) NOT NULL,
  "usr_active" boolean NOT NULL DEFAULT true,
  "usr_created_at" timestamptz NOT NULL DEFAULT (now()),
  "usr_updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "identity"."user_session" (
  "ses_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "ses_usr_id" uuid NOT NULL,
  "ses_token_hash" varchar(255) UNIQUE NOT NULL,
  "ses_device_name" varchar(150),
  "ses_ip_address" inet,
  "ses_user_agent" text,
  "ses_created_at" timestamptz NOT NULL DEFAULT (now()),
  "ses_last_activity_at" timestamptz,
  "ses_expires_at" timestamptz NOT NULL,
  "ses_revoked_at" timestamptz,
  "ses_revocation_reason" varchar(50)
);

CREATE TABLE "identity"."user_security_state" (
  "uss_usr_id" uuid PRIMARY KEY,
  "uss_failed_attempts" int NOT NULL DEFAULT 0,
  "uss_unlocked_at" timestamptz,
  "uss_last_failed_at" timestamptz,
  "uss_updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "identity"."login_attempt" (
  "lat_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "lat_usr_id" uuid,
  "lat_identifier" varchar(255),
  "lat_ip_address" inet,
  "lat_user_agent" text,
  "lat_success" boolean NOT NULL,
  "lat_failure_reason" varchar(50),
  "lat_created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE INDEX "idx_tax_rule_version_rule_validity" ON "taxation"."tax_rule_version" ("trv_tru_id", "trv_valid_from");

CREATE INDEX ON "taxation"."tax_rule_version" ("trv_tru_id", "trv_valid_from");

CREATE UNIQUE INDEX ON "taxation"."tax_operation" ("top_mov_id");

CREATE INDEX ON "taxation"."tax_operation" ("top_usr_id", "top_operation_date");

CREATE INDEX ON "taxation"."tax_operation" ("top_fin_id", "top_operation_date");

CREATE UNIQUE INDEX ON "taxation"."tax_assessment" ("tas_usr_id", "tas_type", "tas_period");

CREATE INDEX ON "catalog"."financial_instrument" ("fin_acl_id");

CREATE INDEX ON "catalog"."financial_instrument" ("fin_type");

CREATE INDEX ON "catalog"."offer" ("ofe_fin_id", "ofe_bro_id");

CREATE UNIQUE INDEX "uq_offer_default" ON "catalog"."offer" ("ofe_fin_id", "ofe_bro_id");

CREATE UNIQUE INDEX ON "portfolio"."portfolio" ("por_usr_id", "por_name");

CREATE UNIQUE INDEX ON "portfolio"."custody_account" ("cac_bro_id", "cac_nickname");

CREATE UNIQUE INDEX ON "portfolio"."position" ("pos_cac_id", "pos_ofe_id");

CREATE INDEX ON "portfolio"."position" ("pos_ofe_id");

CREATE INDEX ON "portfolio"."movement" ("mov_pos_id", "mov_operation_date");

CREATE INDEX ON "portfolio"."movement" ("mov_type");

CREATE INDEX ON "integration"."outbox_event" ("ove_status", "ove_created_at");

CREATE INDEX ON "integration"."outbox_event" ("ove_source_context", "ove_aggregate_id");

CREATE INDEX ON "integration"."outbox_event" ("ove_event_type", "ove_occurred_at");

CREATE UNIQUE INDEX ON "integration"."inbox_message" ("inm_event_id", "inm_consumer");

CREATE INDEX ON "integration"."inbox_message" ("inm_consumer", "inm_status", "inm_received_at");

CREATE UNIQUE INDEX ON "market"."quote" ("quo_fin_id", "quo_dpr_id", "quo_reference_date");

CREATE INDEX ON "market"."quote" ("quo_fin_id", "quo_reference_date");

CREATE UNIQUE INDEX ON "market"."index_rate" ("ira_bin_id", "ira_dpr_id", "ira_reference_date");

CREATE UNIQUE INDEX ON "planning"."target_allocation" ("tal_usr_id", "tal_acl_id");

CREATE UNIQUE INDEX ON "planning"."portfolio_snapshot" ("psn_por_id", "psn_reference_date");

CREATE UNIQUE INDEX ON "planning"."portfolio_snapshot_class" ("psc_psn_id", "psc_acl_id");

CREATE INDEX ON "identity"."user_session" ("ses_usr_id");

CREATE INDEX ON "identity"."login_attempt" ("lat_usr_id", "lat_created_at");

CREATE INDEX ON "identity"."login_attempt" ("lat_identifier", "lat_created_at");

COMMENT ON TABLE "taxation"."tax_rule_version" IS 'Não permitir sobreposição de períodos de vigência
para a mesma regra e combinação de condições.

Restrição implementada diretamente no PostgreSQL
por meio de EXCLUDE CONSTRAINT.
';

COMMENT ON COLUMN "taxation"."tax_assessment"."tas_period" IS 'First day of the assessed month';

COMMENT ON COLUMN "catalog"."asset_class"."acl_name" IS 'e.g. Fixed income, Stocks, REITs, Funds, Crypto, International';

COMMENT ON COLUMN "catalog"."investment_fund"."ifu_code" IS 'Fund CNPJ';

COMMENT ON COLUMN "catalog"."investment_fund"."ifu_category" IS 'Fixed income, multimarket, equity, pension...';

COMMENT ON TABLE "catalog"."offer" IS 'Represents an investment offer from a broker for a financial instrument.
Commercial conditions should be preserved once created.
Changes in availability and validity period must be controlled.
Create a new offer when commercial conditions change.';

COMMENT ON COLUMN "catalog"."offer"."ofe_index_percentage" IS 'e.g. 107.000 = 107% of CDI';

COMMENT ON COLUMN "catalog"."offer"."ofe_fixed_rate_yearly" IS 'Yearly rate (fixed, or fixed part of a hybrid)';

COMMENT ON TABLE "portfolio"."movement" IS 'Investment events only (buy, sell, dividends...). Not an income/expense cash flow.';

COMMENT ON COLUMN "market"."data_provider"."dpr_name" IS 'e.g. BRAPI';

COMMENT ON COLUMN "market"."index_rate"."ira_value" IS 'Rate in % for the period';

COMMENT ON COLUMN "planning"."target_allocation"."tal_target_percentage" IS 'Sum per user must equal 100';

COMMENT ON COLUMN "planning"."projection"."pro_assumptions" IS 'Monthly contribution, expected rate, horizon, scenario';

COMMENT ON COLUMN "planning"."projection"."pro_result" IS 'Projected value series';

COMMENT ON TABLE "planning"."portfolio_snapshot" IS 'Portfolio history; can be recalculated from position + quote.';

COMMENT ON COLUMN "planning"."portfolio_snapshot_class"."psc_target_percentage" IS 'Copy of the target allocation on that date (current x target table)';

ALTER TABLE "identity"."user_session" ADD FOREIGN KEY ("ses_usr_id") REFERENCES "identity"."app_user" ("usr_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "identity"."user_security_state" ADD CONSTRAINT "fk_user_security_state_user" FOREIGN KEY ("uss_usr_id") REFERENCES "identity"."app_user" ("usr_id") ON DELETE CASCADE DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "identity"."login_attempt" ADD FOREIGN KEY ("lat_usr_id") REFERENCES "identity"."app_user" ("usr_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_rule" ADD FOREIGN KEY ("tru_tre_id") REFERENCES "taxation"."tax_regime" ("tre_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_rule_version" ADD FOREIGN KEY ("trv_tru_id") REFERENCES "taxation"."tax_rule" ("tru_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_assessment_item" ADD FOREIGN KEY ("tai_tas_id") REFERENCES "taxation"."tax_assessment" ("tas_id") ON DELETE CASCADE DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_assessment_item" ADD FOREIGN KEY ("tai_top_id") REFERENCES "taxation"."tax_operation" ("top_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_assessment_item" ADD FOREIGN KEY ("tai_trv_id") REFERENCES "taxation"."tax_rule_version" ("trv_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "catalog"."financial_instrument" ADD FOREIGN KEY ("fin_acl_id") REFERENCES "catalog"."asset_class" ("acl_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "catalog"."financial_instrument" ADD FOREIGN KEY ("fin_bin_id") REFERENCES "catalog"."benchmark_index" ("bin_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "catalog"."investment_fund" ADD CONSTRAINT "fk_investment_fund_instrument" FOREIGN KEY ("ifu_fin_id") REFERENCES "catalog"."financial_instrument" ("fin_id") ON DELETE CASCADE DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "catalog"."offer" ADD FOREIGN KEY ("ofe_fin_id") REFERENCES "catalog"."financial_instrument" ("fin_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "catalog"."offer" ADD FOREIGN KEY ("ofe_bro_id") REFERENCES "catalog"."broker" ("bro_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "market"."quote" ADD FOREIGN KEY ("quo_dpr_id") REFERENCES "market"."data_provider" ("dpr_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "market"."index_rate" ADD FOREIGN KEY ("ira_dpr_id") REFERENCES "market"."data_provider" ("dpr_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "portfolio"."position" ADD FOREIGN KEY ("pos_cac_id") REFERENCES "portfolio"."custody_account" ("cac_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "portfolio"."movement" ADD FOREIGN KEY ("mov_pos_id") REFERENCES "portfolio"."position" ("pos_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "portfolio"."custody_account" ADD FOREIGN KEY ("cac_por_id") REFERENCES "portfolio"."portfolio" ("por_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "planning"."portfolio_snapshot_class" ADD FOREIGN KEY ("psc_psn_id") REFERENCES "planning"."portfolio_snapshot" ("psn_id") ON DELETE CASCADE DEFERRABLE INITIALLY IMMEDIATE;
