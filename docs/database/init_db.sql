CREATE SCHEMA "taxation";

CREATE SCHEMA "catalog";

CREATE SCHEMA "portfolio";

CREATE SCHEMA "planning";

CREATE SCHEMA "debt";

CREATE SCHEMA "integration";

CREATE SCHEMA "identity";

CREATE SCHEMA "market";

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

CREATE TYPE "planning"."goal_status" AS ENUM (
  'in_progress',
  'completed',
  'paused',
  'canceled'
);

CREATE TYPE "debt"."debt_type" AS ENUM (
  'financing',
  'personal_loan',
  'credit_card',
  'overdraft',
  'student_loan',
  'vehicle_loan',
  'store_credit',
  'informal',
  'other'
);

CREATE TYPE "debt"."interest_type" AS ENUM (
  'compound',
  'simple'
);

CREATE TYPE "debt"."rate_period" AS ENUM (
  'daily',
  'monthly',
  'yearly'
);

CREATE TYPE "debt"."amortization_system" AS ENUM (
  'price',
  'sac',
  'bullet',
  'custom'
);

CREATE TYPE "debt"."debt_status" AS ENUM (
  'active',
  'overdue',
  'renegotiated',
  'paid_off',
  'canceled'
);

CREATE TYPE "debt"."installment_status" AS ENUM (
  'pending',
  'partially_paid',
  'paid',
  'overdue'
);

CREATE TYPE "debt"."payment_type" AS ENUM (
  'regular',
  'partial',
  'early',
  'settlement'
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
  "tru_code" varchar(60) NOT NULL,
  "tru_name" varchar(120) NOT NULL,
  "tru_description" text,
  "tru_tax_type" taxation.tax_type NOT NULL,
  "tru_active" boolean NOT NULL DEFAULT true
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
  "trv_created_at" timestamptz NOT NULL DEFAULT (now())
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

CREATE TABLE "taxation"."tax_loss_balance" (
  "tlb_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "tlb_usr_id" uuid NOT NULL,
  "tlb_tcl_id" uuid NOT NULL,
  "tlb_balance" decimal(15,2) NOT NULL DEFAULT 0,
  "tlb_updated_at" timestamptz NOT NULL DEFAULT (now())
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

CREATE TABLE "taxation"."tax_rule_classification" (
  "trc_tru_id" uuid NOT NULL,
  "trc_tcl_id" uuid NOT NULL,
  PRIMARY KEY ("trc_tru_id", "trc_tcl_id")
);

CREATE TABLE "catalog"."asset_class" (
  "acl_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "acl_name" varchar(60) UNIQUE NOT NULL,
  "acl_description" text
);

CREATE TABLE "catalog"."tax_classification" (
  "tcl_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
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
  "ifu_tax_id" varchar(18) UNIQUE NOT NULL,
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
  "bro_tax_id" varchar(18) UNIQUE,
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
  "ofe_is_default" boolean NOT NULL default false,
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
  "pos_updated_at" timestamptz NOT NULL DEFAULT (now())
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
  "mov_created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "planning"."target_allocation" (
  "tal_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "tal_usr_id" uuid NOT NULL,
  "tal_acl_id" uuid NOT NULL,
  "tal_target_percentage" numeric(5,2) NOT NULL,
  "tal_updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "planning"."goal" (
  "goa_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "goa_usr_id" uuid NOT NULL,
  "goa_name" varchar(120) NOT NULL,
  "goa_target_amount" numeric(18,2) NOT NULL,
  "goa_target_date" date,
  "goa_status" planning.goal_status NOT NULL DEFAULT 'in_progress',
  "goa_created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "planning"."goal_position" (
  "gpo_goa_id" uuid NOT NULL,
  "gpo_pos_id" uuid NOT NULL,
  "gpo_allocated_percentage" numeric(5,2) NOT NULL DEFAULT 100,
  PRIMARY KEY ("gpo_goa_id", "gpo_pos_id")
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

CREATE TABLE "debt"."creditor" (
  "cre_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "cre_usr_id" uuid NOT NULL,
  "cre_name" varchar(120) NOT NULL,
  "cre_tax_id" varchar(18),
  "cre_created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "debt"."debt" (
  "deb_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "deb_usr_id" uuid NOT NULL,
  "deb_cre_id" uuid NOT NULL,
  "deb_goa_id" uuid,
  "deb_bin_id" uuid,
  "deb_name" varchar(120) NOT NULL,
  "deb_type" debt.debt_type NOT NULL,
  "deb_status" debt.debt_status NOT NULL DEFAULT 'active',
  "deb_original_amount" numeric(18,2) NOT NULL,
  "deb_outstanding_balance" numeric(18,2) NOT NULL,
  "deb_interest_rate" numeric(9,6) NOT NULL,
  "deb_rate_period" debt.rate_period NOT NULL DEFAULT 'monthly',
  "deb_interest_type" debt.interest_type NOT NULL DEFAULT 'compound',
  "deb_amortization_system" debt.amortization_system NOT NULL DEFAULT 'price',
  "deb_total_installments" int,
  "deb_start_date" date NOT NULL,
  "deb_first_due_date" date,
  "deb_end_date" date,
  "deb_due_day" smallint,
  "deb_iof_amount" numeric(18,2) NOT NULL DEFAULT 0,
  "deb_insurance_amount" numeric(18,2) NOT NULL DEFAULT 0,
  "deb_late_fee_rate" numeric(7,4) NOT NULL DEFAULT 0,
  "deb_late_interest_rate" numeric(9,6) NOT NULL DEFAULT 0,
  "deb_notes" text,
  "deb_created_at" timestamptz NOT NULL DEFAULT (now()),
  "deb_updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "debt"."rate_history" (
  "rhi_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "rhi_deb_id" uuid NOT NULL,
  "rhi_effective_from" date NOT NULL,
  "rhi_interest_rate" numeric(9,6) NOT NULL,
  "rhi_rate_period" debt.rate_period NOT NULL
);

CREATE TABLE "debt"."installment" (
  "inl_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "inl_deb_id" uuid NOT NULL,
  "inl_number" int NOT NULL,
  "inl_due_date" date NOT NULL,
  "inl_principal_amount" numeric(18,2) NOT NULL,
  "inl_interest_amount" numeric(18,2) NOT NULL,
  "inl_fees_amount" numeric(18,2) NOT NULL DEFAULT 0,
  "inl_total_amount" numeric(18,2) NOT NULL,
  "inl_paid_amount" numeric(18,2) NOT NULL DEFAULT 0,
  "inl_late_fee_amount" numeric(18,2) NOT NULL DEFAULT 0,
  "inl_late_interest_amount" numeric(18,2) NOT NULL DEFAULT 0,
  "inl_status" debt.installment_status NOT NULL DEFAULT 'pending',
  "inl_paid_at" date
);

CREATE TABLE "debt"."payment" (
  "pay_id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "pay_deb_id" uuid NOT NULL,
  "pay_inl_id" uuid,
  "pay_type" debt.payment_type NOT NULL DEFAULT 'regular',
  "pay_payment_date" date NOT NULL,
  "pay_amount" numeric(18,2) NOT NULL,
  "pay_principal_part" numeric(18,2) NOT NULL DEFAULT 0,
  "pay_interest_part" numeric(18,2) NOT NULL DEFAULT 0,
  "pay_fees_part" numeric(18,2) NOT NULL DEFAULT 0,
  "pay_discount_amount" numeric(18,2) NOT NULL DEFAULT 0,
  "pay_note" varchar(255),
  "pay_created_at" timestamptz NOT NULL DEFAULT (now())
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
  "uss_locked_until" timestamptz,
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
  "ira_dpr_id" uuid NOT NULL,
  "ira_reference_date" date NOT NULL,
  "ira_value" numeric(12,6) NOT NULL,
  "ira_collected_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE UNIQUE INDEX uq_tax_rule_regime_code
ON taxation.tax_rule (tru_tre_id, tru_code);

CREATE INDEX idx_tax_rule_version_rule_validity
ON taxation.tax_rule_version (trv_tru_id, trv_valid_from);

CREATE INDEX idx_tax_rule_classification_classification
ON taxation.tax_rule_classification (trc_tcl_id);

CREATE INDEX ON "taxation"."tax_rule_version" ("trv_tru_id", "trv_valid_from");

CREATE UNIQUE INDEX ON "taxation"."tax_operation" ("top_mov_id");

CREATE INDEX ON "taxation"."tax_operation" ("top_usr_id", "top_operation_date");

CREATE INDEX ON "taxation"."tax_operation" ("top_fin_id", "top_operation_date");

CREATE UNIQUE INDEX ON "taxation"."tax_assessment" ("tas_usr_id", "tas_type", "tas_period");

CREATE UNIQUE INDEX ON "taxation"."tax_loss_balance" ("tlb_usr_id", "tlb_tcl_id");

CREATE INDEX ON "catalog"."financial_instrument" ("fin_acl_id");

CREATE INDEX ON "catalog"."financial_instrument" ("fin_type");

CREATE INDEX ON "catalog"."offer" ("ofe_fin_id", "ofe_bro_id");

CREATE UNIQUE INDEX uq_offer_default
ON "catalog"."offer" ("ofe_fin_id", "ofe_bro_id")
WHERE "ofe_is_default" = true;

CREATE UNIQUE INDEX ON "portfolio"."portfolio" ("por_usr_id", "por_name");

CREATE UNIQUE INDEX ON "portfolio"."custody_account" ("cac_por_id", "cac_bro_id", "cac_nickname");

CREATE UNIQUE INDEX ON "portfolio"."position" ("pos_cac_id", "pos_ofe_id");

CREATE INDEX ON "portfolio"."position" ("pos_ofe_id");

CREATE INDEX ON "portfolio"."movement" ("mov_pos_id", "mov_operation_date");

CREATE INDEX ON "portfolio"."movement" ("mov_type");

CREATE UNIQUE INDEX ON "planning"."target_allocation" ("tal_usr_id", "tal_acl_id");

CREATE INDEX ON "planning"."goal" ("goa_usr_id");

CREATE INDEX ON "planning"."goal_position" ("gpo_pos_id");

CREATE UNIQUE INDEX ON "planning"."portfolio_snapshot" ("psn_por_id", "psn_reference_date");

CREATE UNIQUE INDEX ON "planning"."portfolio_snapshot_class" ("psc_psn_id", "psc_acl_id");

CREATE UNIQUE INDEX ON "debt"."creditor" ("cre_usr_id", "cre_name");

CREATE INDEX ON "debt"."debt" ("deb_usr_id", "deb_status");

CREATE INDEX ON "debt"."debt" ("deb_due_day");

CREATE UNIQUE INDEX ON "debt"."rate_history" ("rhi_deb_id", "rhi_effective_from");

CREATE UNIQUE INDEX ON "debt"."installment" ("inl_id", "inl_deb_id");

CREATE INDEX ON "integration"."outbox_event" ("ove_status", "ove_created_at");

CREATE INDEX ON "integration"."outbox_event" ("ove_source_context", "ove_aggregate_id");

CREATE INDEX ON "integration"."outbox_event" ("ove_event_type", "ove_occurred_at");

CREATE UNIQUE INDEX ON "integration"."inbox_message" ("inm_event_id", "inm_consumer");

CREATE INDEX ON "integration"."inbox_message" ("inm_consumer", "inm_status", "inm_received_at");

CREATE INDEX ON "identity"."user_session" ("ses_usr_id");

CREATE INDEX ON "identity"."login_attempt" ("lat_usr_id", "lat_created_at");

CREATE INDEX ON "identity"."login_attempt" ("lat_identifier", "lat_created_at");

CREATE UNIQUE INDEX ON "market"."quote" ("quo_fin_id", "quo_dpr_id", "quo_reference_date");

CREATE INDEX ON "market"."quote" ("quo_fin_id", "quo_reference_date");

CREATE UNIQUE INDEX ON "market"."index_rate" ("ira_bin_id", "ira_dpr_id", "ira_reference_date");

CREATE UNIQUE INDEX uq_installment_debt_number
ON debt.installment (inl_deb_id, inl_number);

COMMENT ON TABLE "taxation"."tax_rule_version" IS 'Não permitir sobreposição de períodos de vigência
para a mesma regra e combinação de condições.

Restrição implementada diretamente no PostgreSQL
por meio de EXCLUDE CONSTRAINT.
';

COMMENT ON COLUMN "taxation"."tax_assessment"."tas_period" IS 'First day of the assessed month';

COMMENT ON COLUMN "catalog"."asset_class"."acl_name" IS 'e.g. Fixed income, Stocks, REITs, Funds, Crypto, International';

COMMENT ON COLUMN "catalog"."tax_classification"."tcl_name" IS 'e.g. CDB, tax-exempt bonds, Swing-trade stock, Long-term fund';

COMMENT ON COLUMN "catalog"."benchmark_index"."bin_code" IS 'CDI, SELIC, IPCA, IGPM...';

COMMENT ON COLUMN "catalog"."financial_instrument"."fin_bin_id" IS 'Set on floating/hybrid instruments; the index follows the instrument';

COMMENT ON COLUMN "catalog"."financial_instrument"."fin_ticker" IS 'Traded code (PETR4, HGLG11, BTC...)';

COMMENT ON COLUMN "catalog"."investment_fund"."ifu_fin_id" IS 'The share is the instrument; the fund is 1:1 with it';

COMMENT ON COLUMN "catalog"."investment_fund"."ifu_tax_id" IS 'Fund CNPJ';

COMMENT ON COLUMN "catalog"."investment_fund"."ifu_category" IS 'Fixed income, multimarket, equity, pension...';

COMMENT ON TABLE "catalog"."offer" IS 'Represents an investment offer from a broker for a financial instrument.
Commercial conditions should be preserved once created.
Changes in availability and validity period must be controlled.
Create a new offer when commercial conditions change.';

COMMENT ON COLUMN "catalog"."offer"."ofe_index_percentage" IS 'e.g. 107.000 = 107% of CDI';

COMMENT ON COLUMN "catalog"."offer"."ofe_fixed_rate_yearly" IS 'Yearly rate (fixed, or fixed part of a hybrid)';

COMMENT ON TABLE "portfolio"."movement" IS 'Investment events only (buy, sell, dividends...). Not an income/expense cash flow.';

COMMENT ON COLUMN "planning"."target_allocation"."tal_target_percentage" IS 'Sum per user must equal 100';

COMMENT ON COLUMN "planning"."goal"."goa_name" IS 'e.g. House down payment';

COMMENT ON COLUMN "planning"."goal_position"."gpo_allocated_percentage" IS 'Share of the position assigned to the goal';

COMMENT ON COLUMN "planning"."projection"."pro_assumptions" IS 'Monthly contribution, expected rate, horizon, scenario';

COMMENT ON COLUMN "planning"."projection"."pro_result" IS 'Projected value series';

COMMENT ON TABLE "planning"."portfolio_snapshot" IS 'Portfolio history; can be recalculated from position + quote.';

COMMENT ON COLUMN "planning"."portfolio_snapshot_class"."psc_target_percentage" IS 'Copy of the target allocation on that date (current x target table)';

COMMENT ON COLUMN "debt"."creditor"."cre_name" IS 'Bank, card issuer, store, person...';

COMMENT ON COLUMN "debt"."debt"."deb_goa_id" IS 'Optional: debt tied to a goal (e.g. house financing)';

COMMENT ON COLUMN "debt"."debt"."deb_bin_id" IS 'Set when the rate is floating (e.g. IPCA + spread)';

COMMENT ON COLUMN "debt"."debt"."deb_original_amount" IS 'Amount borrowed';

COMMENT ON COLUMN "debt"."debt"."deb_outstanding_balance" IS 'Current principal still owed';

COMMENT ON COLUMN "debt"."debt"."deb_interest_rate" IS 'Percentage per rate_period (spread if floating)';

COMMENT ON COLUMN "debt"."debt"."deb_total_installments" IS 'Null for revolving debts (e.g. credit card)';

COMMENT ON COLUMN "debt"."debt"."deb_due_day" IS 'Day of the month the installment is due (1-31)';

COMMENT ON COLUMN "debt"."debt"."deb_late_fee_rate" IS 'One-time penalty on late payment (%)';

COMMENT ON COLUMN "debt"."debt"."deb_late_interest_rate" IS 'Late interest (% per month)';

COMMENT ON TABLE "debt"."rate_history" IS 'Rate changes over time (floating or renegotiated rates).';

COMMENT ON COLUMN "debt"."payment"."pay_discount_amount" IS 'Discount from early payment / settlement';

COMMENT ON COLUMN "market"."data_provider"."dpr_name" IS 'e.g. BRAPI';

COMMENT ON COLUMN "market"."index_rate"."ira_value" IS 'Rate in % for the period';

ALTER TABLE "identity"."user_session" ADD FOREIGN KEY ("ses_usr_id") REFERENCES "identity"."app_user" ("usr_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "identity"."user_security_state"
ADD CONSTRAINT fk_user_security_state_user
FOREIGN KEY ("uss_usr_id")
REFERENCES "identity"."app_user" ("usr_id")
ON DELETE CASCADE;

ALTER TABLE "identity"."login_attempt" ADD FOREIGN KEY ("lat_usr_id") REFERENCES "identity"."app_user" ("usr_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_rule" ADD FOREIGN KEY ("tru_tre_id") REFERENCES "taxation"."tax_regime" ("tre_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_rule_version" ADD FOREIGN KEY ("trv_tru_id") REFERENCES "taxation"."tax_rule" ("tru_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_assessment_item" ADD FOREIGN KEY ("tai_tas_id") REFERENCES "taxation"."tax_assessment" ("tas_id") ON DELETE CASCADE DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_assessment_item" ADD FOREIGN KEY ("tai_top_id") REFERENCES "taxation"."tax_operation" ("top_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_assessment_item" ADD FOREIGN KEY ("tai_trv_id") REFERENCES "taxation"."tax_rule_version" ("trv_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "taxation"."tax_rule_classification" ADD FOREIGN KEY ("trc_tru_id") REFERENCES "taxation"."tax_rule" ("tru_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "catalog"."financial_instrument" ADD FOREIGN KEY ("fin_acl_id") REFERENCES "catalog"."asset_class" ("acl_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "catalog"."financial_instrument" ADD FOREIGN KEY ("fin_tcl_id") REFERENCES "catalog"."tax_classification" ("tcl_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "catalog"."financial_instrument" ADD FOREIGN KEY ("fin_bin_id") REFERENCES "catalog"."benchmark_index" ("bin_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "catalog"."investment_fund"
ADD CONSTRAINT fk_investment_fund_instrument
FOREIGN KEY ("ifu_fin_id")
REFERENCES "catalog"."financial_instrument" ("fin_id")
ON DELETE CASCADE;

ALTER TABLE "catalog"."offer" ADD FOREIGN KEY ("ofe_fin_id") REFERENCES "catalog"."financial_instrument" ("fin_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "catalog"."offer" ADD FOREIGN KEY ("ofe_bro_id") REFERENCES "catalog"."broker" ("bro_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "market"."quote" ADD FOREIGN KEY ("quo_dpr_id") REFERENCES "market"."data_provider" ("dpr_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "market"."index_rate" ADD FOREIGN KEY ("ira_dpr_id") REFERENCES "market"."data_provider" ("dpr_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "portfolio"."custody_account" ADD FOREIGN KEY ("cac_por_id") REFERENCES "portfolio"."portfolio" ("por_id") ON DELETE CASCADE DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "portfolio"."position" ADD FOREIGN KEY ("pos_cac_id") REFERENCES "portfolio"."custody_account" ("cac_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "portfolio"."movement" ADD FOREIGN KEY ("mov_pos_id") REFERENCES "portfolio"."position" ("pos_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "planning"."goal_position" ADD FOREIGN KEY ("gpo_goa_id") REFERENCES "planning"."goal" ("goa_id") ON DELETE CASCADE DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "planning"."projection" ADD FOREIGN KEY ("pro_goa_id") REFERENCES "planning"."goal" ("goa_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "planning"."portfolio_snapshot_class" ADD FOREIGN KEY ("psc_psn_id") REFERENCES "planning"."portfolio_snapshot" ("psn_id") ON DELETE CASCADE DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "debt"."debt" ADD FOREIGN KEY ("deb_cre_id") REFERENCES "debt"."creditor" ("cre_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "debt"."rate_history"
DROP CONSTRAINT IF EXISTS rate_history_rhi_deb_id_fkey;

ALTER TABLE "debt"."rate_history"
ADD CONSTRAINT fk_rate_history_debt
FOREIGN KEY ("rhi_deb_id")
REFERENCES "debt"."debt" ("deb_id")
ON DELETE RESTRICT;
ALTER TABLE "debt"."installment" ADD FOREIGN KEY ("inl_deb_id") REFERENCES "debt"."debt" ("deb_id") ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "debt"."payment" ADD FOREIGN KEY ("pay_deb_id") REFERENCES "debt"."debt" ("deb_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE taxation.tax_loss_balance
ADD CONSTRAINT chk_tax_loss_balance_nonnegative
CHECK (tlb_balance >= 0);

ALTER TABLE taxation.tax_rule_version
ADD CONSTRAINT chk_tax_rule_version_day_range
CHECK (
    trv_min_days IS NULL
    OR trv_max_days IS NULL
    OR trv_min_days <= trv_max_days
);

ALTER TABLE debt.installment
ADD CONSTRAINT chk_installment_amounts_non_negative
CHECK (
    inl_principal_amount >= 0
    AND inl_interest_amount >= 0
    AND inl_fees_amount >= 0
    AND inl_total_amount >= 0
    AND inl_paid_amount >= 0
    AND inl_late_fees >= 0
    AND inl_late_interest >= 0
);

ALTER TABLE debt.payment
ADD CONSTRAINT chk_payment_amount_positive
CHECK (pay_amount > 0);

ALTER TABLE debt.payment
ADD CONSTRAINT chk_payment_parts_non_negative
CHECK (
    pay_principal >= 0
    AND pay_interest >= 0
    AND pay_fees >= 0
    AND pay_discount >= 0
);

ALTER TABLE portfolio.position
ADD CONSTRAINT chk_position_quantity_non_negative
CHECK (pos_quantity >= 0);

ALTER TABLE portfolio.movement
ADD CONSTRAINT chk_movement_gross_amount_non_negative
CHECK (mov_gross_amount >= 0);

ALTER TABLE planning.target_allocation
ADD CONSTRAINT chk_target_allocation_percentage
CHECK (tga_percentage >= 0 AND tga_percentage <= 100);

ALTER TABLE taxation.tax_rule_version
ADD CONSTRAINT chk_tax_rule_version_rate_non_negative
CHECK (trv_rate >= 0);

ALTER TABLE taxation.tax_loss_balance
ADD CONSTRAINT chk_tax_loss_balance_non_negative
CHECK (tlb_balance >= 0);