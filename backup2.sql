--
-- PostgreSQL database dump
--

\restrict FmqqdanVmJu1A8sO6PNqxzIWuWIcauog3jWqdDl7zsCsCPxN9DIjCi0Hmn4ZpRm

-- Dumped from database version 16.10 (Debian 16.10-1.pgdg12+1)
-- Dumped by pg_dump version 18.1

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: db
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO db;

--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: db
--

COMMENT ON SCHEMA public IS '';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: agencies; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.agencies (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    city_id bigint,
    state_id smallint,
    company_email character varying(255) NOT NULL,
    owner_id bigint,
    tax_number character varying(255),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    alfa_module_id bigint,
    neighborhood_id bigint,
    address character varying(255)
);


ALTER TABLE public.agencies OWNER TO db;

--
-- Name: agencies_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.agencies_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.agencies_id_seq OWNER TO db;

--
-- Name: agencies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.agencies_id_seq OWNED BY public.agencies.id;


--
-- Name: agreements; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.agreements (
    id bigint NOT NULL,
    business_id bigint,
    agency_id bigint NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    profit boolean NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    token character varying(64),
    host_email character varying(255),
    accepted boolean DEFAULT false NOT NULL
);


ALTER TABLE public.agreements OWNER TO db;

--
-- Name: agreements_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.agreements_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.agreements_id_seq OWNER TO db;

--
-- Name: agreements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.agreements_id_seq OWNED BY public.agreements.id;


--
-- Name: alfa_modules; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.alfa_modules (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    client_price numeric(8,2) DEFAULT 29.99 NOT NULL,
    first_market_markup numeric(5,2) DEFAULT '50'::numeric NOT NULL,
    minimum_discount_threshold numeric(10,2) DEFAULT '20000'::numeric NOT NULL,
    second_market_markup numeric(8,2),
    agent_price numeric(8,2),
    plan_duration integer
);


ALTER TABLE public.alfa_modules OWNER TO db;

--
-- Name: COLUMN alfa_modules.client_price; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.alfa_modules.client_price IS 'Plan price for this module';


--
-- Name: COLUMN alfa_modules.first_market_markup; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.alfa_modules.first_market_markup IS 'Percentage markup applied to marketplace products (e.g., 50.00 means platform takes 50% of original discount)';


--
-- Name: COLUMN alfa_modules.minimum_discount_threshold; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.alfa_modules.minimum_discount_threshold IS 'Minimum total discount amount required for business to publish products';


--
-- Name: alfa_modules_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.alfa_modules_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.alfa_modules_id_seq OWNER TO db;

--
-- Name: alfa_modules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.alfa_modules_id_seq OWNED BY public.alfa_modules.id;


--
-- Name: modulables; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.modulables (
    id bigint NOT NULL,
    alfa_module_id bigint NOT NULL,
    modulable_type character varying(255) NOT NULL,
    modulable_id bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.modulables OWNER TO db;

--
-- Name: alfa_zone_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.alfa_zone_assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.alfa_zone_assignments_id_seq OWNER TO db;

--
-- Name: alfa_zone_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.alfa_zone_assignments_id_seq OWNED BY public.modulables.id;


--
-- Name: businesses; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.businesses (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    tax_number character varying(255),
    city_id bigint,
    state_id smallint,
    logo_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    alfa_module_id bigint,
    neighborhood_id bigint,
    address character varying(255)
);


ALTER TABLE public.businesses OWNER TO db;

--
-- Name: businesses_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.businesses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.businesses_id_seq OWNER TO db;

--
-- Name: businesses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.businesses_id_seq OWNED BY public.businesses.id;


--
-- Name: categories; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.categories (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    description text,
    color character varying(255),
    icon character varying(255),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.categories OWNER TO db;

--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categories_id_seq OWNER TO db;

--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: category_product; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.category_product (
    id bigint NOT NULL,
    category_id bigint NOT NULL,
    product_id bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.category_product OWNER TO db;

--
-- Name: category_product_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.category_product_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.category_product_id_seq OWNER TO db;

--
-- Name: category_product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.category_product_id_seq OWNED BY public.category_product.id;


--
-- Name: cities; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.cities (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    state_id smallint NOT NULL,
    postal_code smallint NOT NULL,
    alfa_zone boolean DEFAULT false NOT NULL,
    nomenclature integer DEFAULT 1 NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.cities OWNER TO db;

--
-- Name: cities_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.cities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cities_id_seq OWNER TO db;

--
-- Name: cities_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.cities_id_seq OWNED BY public.cities.id;


--
-- Name: failed_jobs; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection text NOT NULL,
    queue text NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.failed_jobs OWNER TO db;

--
-- Name: failed_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.failed_jobs_id_seq OWNER TO db;

--
-- Name: failed_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.failed_jobs_id_seq OWNED BY public.failed_jobs.id;


--
-- Name: files; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.files (
    id bigint NOT NULL,
    file_path character varying(255) NOT NULL,
    file_name character varying(255) NOT NULL,
    mime_type character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.files OWNER TO db;

--
-- Name: files_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.files_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.files_id_seq OWNER TO db;

--
-- Name: files_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.files_id_seq OWNED BY public.files.id;


--
-- Name: invitations; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.invitations (
    id bigint NOT NULL,
    email character varying(255) NOT NULL,
    role character varying(255) NOT NULL,
    token character varying(64) NOT NULL,
    used boolean DEFAULT false NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    alfa_module_id bigint
);


ALTER TABLE public.invitations OWNER TO db;

--
-- Name: invitations_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.invitations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.invitations_id_seq OWNER TO db;

--
-- Name: invitations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.invitations_id_seq OWNED BY public.invitations.id;


--
-- Name: invoices; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.invoices (
    id bigint NOT NULL,
    total_price numeric(10,2) NOT NULL,
    invoice_id character varying(255) NOT NULL,
    buyer_person_id bigint,
    seller_person_id bigint,
    invoice_type character varying(255) DEFAULT 'direct_plan_purchase'::character varying NOT NULL,
    total_paid numeric(10,2),
    original_price numeric(10,2),
    business_discount_rate numeric(5,2),
    business_discount_amount numeric(10,2),
    business_expected_price numeric(10,2),
    platform_markup_rate numeric(5,2),
    platform_markup_amount numeric(10,2),
    marketplace_discount_rate numeric(5,2),
    marketplace_discount_amount numeric(10,2),
    business_net_amount numeric(10,2),
    platform_fee_amount numeric(10,2),
    status character varying(255) DEFAULT 'pending'::character varying NOT NULL,
    payment_status character varying(255) DEFAULT 'pending'::character varying NOT NULL,
    issue_date date,
    due_date date,
    paid_at timestamp(0) without time zone,
    cancelled_at timestamp(0) without time zone,
    refunded_at timestamp(0) without time zone,
    refund_reason text,
    external_reference character varying(255),
    description text,
    service_period_start date,
    service_period_end date,
    business_id bigint,
    agency_id bigint,
    plan_id bigint,
    currency character varying(3) DEFAULT 'ARS'::character varying NOT NULL,
    subtotal numeric(10,2),
    tax_rate numeric(5,2),
    tax_amount numeric(10,2),
    billing_city_id bigint,
    service_city_id bigint,
    tax_compliant boolean DEFAULT false NOT NULL,
    invoice_number character varying(255),
    fiscal_document_type character varying(255),
    sent_at timestamp(0) without time zone,
    viewed_at timestamp(0) without time zone,
    reminder_count integer DEFAULT 0 NOT NULL,
    last_reminder_at timestamp(0) without time zone,
    payment_reminder_enabled boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT invoices_fiscal_document_type_check CHECK (((fiscal_document_type)::text = ANY (ARRAY[('A'::character varying)::text, ('B'::character varying)::text, ('C'::character varying)::text, ('international'::character varying)::text]))),
    CONSTRAINT invoices_invoice_type_check CHECK (((invoice_type)::text = ANY (ARRAY[('direct_plan_purchase'::character varying)::text, ('local_product_purchase'::character varying)::text, ('agency_plan_sale'::character varying)::text, ('marketplace_product_purchase'::character varying)::text, ('host_plan_invitation'::character varying)::text, ('platform_marketplace_sale'::character varying)::text]))),
    CONSTRAINT invoices_payment_status_check CHECK (((payment_status)::text = ANY (ARRAY[('pending'::character varying)::text, ('partial'::character varying)::text, ('completed'::character varying)::text, ('failed'::character varying)::text]))),
    CONSTRAINT invoices_status_check CHECK (((status)::text = ANY (ARRAY[('draft'::character varying)::text, ('pending'::character varying)::text, ('paid'::character varying)::text, ('overdue'::character varying)::text, ('cancelled'::character varying)::text, ('refunded'::character varying)::text])))
);


ALTER TABLE public.invoices OWNER TO db;

--
-- Name: COLUMN invoices.total_paid; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.total_paid IS 'Final amount client paid';


--
-- Name: COLUMN invoices.original_price; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.original_price IS 'Business original list price';


--
-- Name: COLUMN invoices.business_discount_rate; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.business_discount_rate IS 'Business discount percentage';


--
-- Name: COLUMN invoices.business_discount_amount; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.business_discount_amount IS 'Money amount of business discount';


--
-- Name: COLUMN invoices.business_expected_price; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.business_expected_price IS 'Price after business discount (what business expects)';


--
-- Name: COLUMN invoices.platform_markup_rate; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.platform_markup_rate IS 'Platform markup percentage on business discount';


--
-- Name: COLUMN invoices.platform_markup_amount; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.platform_markup_amount IS 'Money amount platform adds back';


--
-- Name: COLUMN invoices.marketplace_discount_rate; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.marketplace_discount_rate IS 'Final effective discount percentage to client';


--
-- Name: COLUMN invoices.marketplace_discount_amount; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.marketplace_discount_amount IS 'Total discount amount client received';


--
-- Name: COLUMN invoices.business_net_amount; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.business_net_amount IS 'Net amount business should receive';


--
-- Name: COLUMN invoices.platform_fee_amount; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.platform_fee_amount IS 'Platform total fee amount';


--
-- Name: COLUMN invoices.status; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.status IS 'Invoice status';


--
-- Name: COLUMN invoices.payment_status; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.payment_status IS 'Payment status';


--
-- Name: COLUMN invoices.issue_date; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.issue_date IS 'Invoice issue date';


--
-- Name: COLUMN invoices.due_date; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.due_date IS 'Payment due date';


--
-- Name: COLUMN invoices.paid_at; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.paid_at IS 'When payment was completed';


--
-- Name: COLUMN invoices.cancelled_at; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.cancelled_at IS 'When invoice was cancelled';


--
-- Name: COLUMN invoices.refunded_at; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.refunded_at IS 'When refund was processed';


--
-- Name: COLUMN invoices.refund_reason; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.refund_reason IS 'Reason for refund';


--
-- Name: COLUMN invoices.external_reference; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.external_reference IS 'Client PO number, booking reference, etc.';


--
-- Name: COLUMN invoices.description; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.description IS 'Invoice description/notes';


--
-- Name: COLUMN invoices.service_period_start; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.service_period_start IS 'When service/plan starts';


--
-- Name: COLUMN invoices.service_period_end; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.service_period_end IS 'When service/plan ends';


--
-- Name: COLUMN invoices.business_id; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.business_id IS 'Direct reference to business for quick lookups';


--
-- Name: COLUMN invoices.agency_id; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.agency_id IS 'Direct reference to agency for quick lookups';


--
-- Name: COLUMN invoices.plan_id; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.plan_id IS 'Direct reference to plan for quick lookups';


--
-- Name: COLUMN invoices.currency; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.currency IS 'Currency code (USD, ARS, etc.)';


--
-- Name: COLUMN invoices.subtotal; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.subtotal IS 'Amount before tax';


--
-- Name: COLUMN invoices.tax_rate; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.tax_rate IS 'Tax percentage (e.g., 21.00 for Argentina IVA)';


--
-- Name: COLUMN invoices.tax_amount; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.tax_amount IS 'Calculated tax amount';


--
-- Name: COLUMN invoices.billing_city_id; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.billing_city_id IS 'Billing address city';


--
-- Name: COLUMN invoices.service_city_id; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.service_city_id IS 'Where service is provided';


--
-- Name: COLUMN invoices.tax_compliant; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.tax_compliant IS 'Meets tax requirements';


--
-- Name: COLUMN invoices.invoice_number; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.invoice_number IS 'Sequential legal invoice number';


--
-- Name: COLUMN invoices.fiscal_document_type; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.fiscal_document_type IS 'Fiscal document type (A, B, C for Argentina)';


--
-- Name: COLUMN invoices.sent_at; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.sent_at IS 'When invoice was sent to customer';


--
-- Name: COLUMN invoices.viewed_at; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.viewed_at IS 'When customer viewed invoice';


--
-- Name: COLUMN invoices.reminder_count; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.reminder_count IS 'How many reminders sent';


--
-- Name: COLUMN invoices.last_reminder_at; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.last_reminder_at IS 'When last reminder was sent';


--
-- Name: COLUMN invoices.payment_reminder_enabled; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.invoices.payment_reminder_enabled IS 'Whether to send payment reminders';


--
-- Name: invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.invoices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.invoices_id_seq OWNER TO db;

--
-- Name: invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.invoices_id_seq OWNED BY public.invoices.id;


--
-- Name: market_products; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.market_products (
    id bigint NOT NULL,
    product_id bigint NOT NULL,
    user_id bigint NOT NULL,
    price numeric(10,2) NOT NULL,
    status character varying(255) DEFAULT 'available'::character varying NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    seller_type character varying(255) DEFAULT 'client'::character varying NOT NULL,
    CONSTRAINT market_products_seller_type_check CHECK (((seller_type)::text = ANY (ARRAY[('client'::character varying)::text, ('platform'::character varying)::text]))),
    CONSTRAINT market_products_status_check CHECK (((status)::text = ANY (ARRAY[('available'::character varying)::text, ('sold'::character varying)::text])))
);


ALTER TABLE public.market_products OWNER TO db;

--
-- Name: market_products_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.market_products_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.market_products_id_seq OWNER TO db;

--
-- Name: market_products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.market_products_id_seq OWNED BY public.market_products.id;


--
-- Name: mercado_pago_invoices; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.mercado_pago_invoices (
    id bigint NOT NULL,
    invoice_id bigint NOT NULL,
    payment_id character varying(255) NOT NULL,
    status character varying(255),
    status_detail character varying(255),
    payment_type_id character varying(255),
    payment_method_id character varying(255),
    preference_id character varying(255),
    external_reference character varying(255),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.mercado_pago_invoices OWNER TO db;

--
-- Name: mercado_pago_invoices_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.mercado_pago_invoices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.mercado_pago_invoices_id_seq OWNER TO db;

--
-- Name: mercado_pago_invoices_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.mercado_pago_invoices_id_seq OWNED BY public.mercado_pago_invoices.id;


--
-- Name: migrations; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);


ALTER TABLE public.migrations OWNER TO db;

--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.migrations_id_seq OWNER TO db;

--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- Name: neighborhoods; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.neighborhoods (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    postal_code character varying(255),
    city_id bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    district character varying(255)
);


ALTER TABLE public.neighborhoods OWNER TO db;

--
-- Name: neighborhoods_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.neighborhoods_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.neighborhoods_id_seq OWNER TO db;

--
-- Name: neighborhoods_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.neighborhoods_id_seq OWNED BY public.neighborhoods.id;


--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone
);


ALTER TABLE public.password_reset_tokens OWNER TO db;

--
-- Name: people; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.people (
    id bigint NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255) NOT NULL,
    city_id bigint,
    state_id smallint,
    business_id bigint,
    agency_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    neighborhood_id bigint
);


ALTER TABLE public.people OWNER TO db;

--
-- Name: people_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.people_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.people_id_seq OWNER TO db;

--
-- Name: people_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.people_id_seq OWNED BY public.people.id;


--
-- Name: personal_access_tokens; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.personal_access_tokens (
    id bigint NOT NULL,
    tokenable_type character varying(255) NOT NULL,
    tokenable_id bigint NOT NULL,
    name character varying(255) NOT NULL,
    token character varying(64) NOT NULL,
    abilities text,
    last_used_at timestamp(0) without time zone,
    expires_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.personal_access_tokens OWNER TO db;

--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.personal_access_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.personal_access_tokens_id_seq OWNER TO db;

--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.personal_access_tokens_id_seq OWNED BY public.personal_access_tokens.id;


--
-- Name: plans; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.plans (
    id bigint NOT NULL,
    user_email character varying(255) NOT NULL,
    invoice_id bigint,
    file_id bigint,
    city_id bigint,
    token character varying(64) NOT NULL,
    active boolean DEFAULT false NOT NULL,
    starting_date date NOT NULL,
    ending_date date NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    acquisition_method character varying(255) DEFAULT 'invitation'::character varying NOT NULL,
    alfa_module_id bigint,
    temp_state_id smallint,
    temp_city_id bigint,
    temp_neighborhood_id bigint,
    neighborhood_id bigint,
    CONSTRAINT plans_acquisition_method_check CHECK (((acquisition_method)::text = ANY (ARRAY[('purchase'::character varying)::text, ('invitation'::character varying)::text, ('admin_invitation'::character varying)::text])))
);


ALTER TABLE public.plans OWNER TO db;

--
-- Name: plans_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.plans_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.plans_id_seq OWNER TO db;

--
-- Name: plans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.plans_id_seq OWNED BY public.plans.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.products (
    id bigint NOT NULL,
    business_id bigint NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    price numeric(10,2) NOT NULL,
    discount numeric(5,2) NOT NULL,
    file_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    alfa_module_id bigint
);


ALTER TABLE public.products OWNER TO db;

--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.products_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.products_id_seq OWNER TO db;

--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: purchases; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.purchases (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    product_id bigint NOT NULL,
    invoice_id bigint,
    quantity integer NOT NULL,
    total_price numeric(10,2) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.purchases OWNER TO db;

--
-- Name: purchases_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.purchases_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.purchases_id_seq OWNER TO db;

--
-- Name: purchases_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.purchases_id_seq OWNED BY public.purchases.id;


--
-- Name: revenue_distribution_rules; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.revenue_distribution_rules (
    id bigint NOT NULL,
    invoice_type character varying(255) NOT NULL,
    alfa_module_id bigint,
    receiver_role character varying(255) NOT NULL,
    percentage numeric(5,2) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    location_context character varying(255),
    geographic_scope character varying(255),
    amount_source character varying(255) DEFAULT 'total_paid'::character varying NOT NULL,
    CONSTRAINT revenue_distribution_rules_amount_source_check CHECK (((amount_source)::text = ANY (ARRAY[('total_paid'::character varying)::text, ('business_expected_price'::character varying)::text, ('platform_markup_amount'::character varying)::text, ('subtotal'::character varying)::text, ('tax_amount'::character varying)::text, ('business_discount_amount'::character varying)::text, ('original_price'::character varying)::text])))
);


ALTER TABLE public.revenue_distribution_rules OWNER TO db;

--
-- Name: COLUMN revenue_distribution_rules.amount_source; Type: COMMENT; Schema: public; Owner: db
--

COMMENT ON COLUMN public.revenue_distribution_rules.amount_source IS 'Which invoice amount to apply percentage to';


--
-- Name: revenue_distribution_rules_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.revenue_distribution_rules_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.revenue_distribution_rules_id_seq OWNER TO db;

--
-- Name: revenue_distribution_rules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.revenue_distribution_rules_id_seq OWNED BY public.revenue_distribution_rules.id;


--
-- Name: revenue_distributions; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.revenue_distributions (
    id bigint NOT NULL,
    invoice_id bigint NOT NULL,
    revenue_distribution_rule_id bigint NOT NULL,
    receiver_person_id bigint,
    receiver_role character varying(255) NOT NULL,
    percentage numeric(5,2) NOT NULL,
    amount numeric(10,2) NOT NULL,
    status character varying(255) DEFAULT 'pending'::character varying NOT NULL,
    processed_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    withdrawn_at timestamp(0) without time zone
);


ALTER TABLE public.revenue_distributions OWNER TO db;

--
-- Name: revenue_distributions_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.revenue_distributions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.revenue_distributions_id_seq OWNER TO db;

--
-- Name: revenue_distributions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.revenue_distributions_id_seq OWNED BY public.revenue_distributions.id;


--
-- Name: states; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.states (
    id smallint NOT NULL,
    name character varying(50) NOT NULL,
    iso31662_code character(4) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.states OWNER TO db;

--
-- Name: states_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.states_id_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.states_id_seq OWNER TO db;

--
-- Name: states_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.states_id_seq OWNED BY public.states.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: db
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    username character varying(255) NOT NULL,
    person_id bigint NOT NULL,
    email character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    is_new boolean DEFAULT false NOT NULL,
    email_verified_at timestamp(0) without time zone,
    role character varying(255) NOT NULL,
    remember_token character varying(100),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    alfa_module_id bigint,
    CONSTRAINT users_role_check CHECK (((role)::text = ANY (ARRAY[('admin'::character varying)::text, ('tourist'::character varying)::text, ('agency_user'::character varying)::text, ('host_user'::character varying)::text, ('business_user'::character varying)::text, ('external_user'::character varying)::text, ('client'::character varying)::text])))
);


ALTER TABLE public.users OWNER TO db;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: db
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO db;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: db
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: agencies id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agencies ALTER COLUMN id SET DEFAULT nextval('public.agencies_id_seq'::regclass);


--
-- Name: agreements id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agreements ALTER COLUMN id SET DEFAULT nextval('public.agreements_id_seq'::regclass);


--
-- Name: alfa_modules id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.alfa_modules ALTER COLUMN id SET DEFAULT nextval('public.alfa_modules_id_seq'::regclass);


--
-- Name: businesses id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.businesses ALTER COLUMN id SET DEFAULT nextval('public.businesses_id_seq'::regclass);


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: category_product id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.category_product ALTER COLUMN id SET DEFAULT nextval('public.category_product_id_seq'::regclass);


--
-- Name: cities id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.cities ALTER COLUMN id SET DEFAULT nextval('public.cities_id_seq'::regclass);


--
-- Name: failed_jobs id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.failed_jobs ALTER COLUMN id SET DEFAULT nextval('public.failed_jobs_id_seq'::regclass);


--
-- Name: files id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.files ALTER COLUMN id SET DEFAULT nextval('public.files_id_seq'::regclass);


--
-- Name: invitations id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invitations ALTER COLUMN id SET DEFAULT nextval('public.invitations_id_seq'::regclass);


--
-- Name: invoices id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invoices ALTER COLUMN id SET DEFAULT nextval('public.invoices_id_seq'::regclass);


--
-- Name: market_products id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.market_products ALTER COLUMN id SET DEFAULT nextval('public.market_products_id_seq'::regclass);


--
-- Name: mercado_pago_invoices id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.mercado_pago_invoices ALTER COLUMN id SET DEFAULT nextval('public.mercado_pago_invoices_id_seq'::regclass);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Name: modulables id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.modulables ALTER COLUMN id SET DEFAULT nextval('public.alfa_zone_assignments_id_seq'::regclass);


--
-- Name: neighborhoods id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.neighborhoods ALTER COLUMN id SET DEFAULT nextval('public.neighborhoods_id_seq'::regclass);


--
-- Name: people id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.people ALTER COLUMN id SET DEFAULT nextval('public.people_id_seq'::regclass);


--
-- Name: personal_access_tokens id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.personal_access_tokens ALTER COLUMN id SET DEFAULT nextval('public.personal_access_tokens_id_seq'::regclass);


--
-- Name: plans id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans ALTER COLUMN id SET DEFAULT nextval('public.plans_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: purchases id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.purchases ALTER COLUMN id SET DEFAULT nextval('public.purchases_id_seq'::regclass);


--
-- Name: revenue_distribution_rules id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.revenue_distribution_rules ALTER COLUMN id SET DEFAULT nextval('public.revenue_distribution_rules_id_seq'::regclass);


--
-- Name: revenue_distributions id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.revenue_distributions ALTER COLUMN id SET DEFAULT nextval('public.revenue_distributions_id_seq'::regclass);


--
-- Name: states id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.states ALTER COLUMN id SET DEFAULT nextval('public.states_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: agencies; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.agencies (id, name, city_id, state_id, company_email, owner_id, tax_number, created_at, updated_at, alfa_module_id, neighborhood_id, address) FROM stdin;
1	Viajes Neuquén Travel	4634	20	agency_1@alfas.com.ar	1	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
2	Patagonia Tours Neuquén	4634	20	agency_2@alfas.com.ar	2	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
3	Neuquén Adventure Agency	4634	20	agency_3@alfas.com.ar	3	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
4	Travel Experts Neuquén	4634	20	agency_4@alfas.com.ar	4	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
5	Tourism Neuquén Agency	4634	20	agency_5@alfas.com.ar	5	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
6	Bariloche Travel Experts	12451	22	agency_6@alfas.com.ar	6	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
7	Lakes & Mountains Tours	12451	22	agency_7@alfas.com.ar	7	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
8	Bariloche Adventure Co	12451	22	agency_8@alfas.com.ar	8	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
9	Patagonia Tourism Bariloche	12451	22	agency_9@alfas.com.ar	9	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
10	Travel Solutions Bariloche	12451	22	agency_10@alfas.com.ar	10	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
1000	Viajes Palermo Travel	2755	1	contacto@palermotravel.com.ar	\N	30-11111111-1	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Av. Santa Fe 3500, Palermo
1001	Turismo Palermo Soho	2755	1	info@turismopalermosoho.com	\N	30-22222222-2	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Honduras 4600, Palermo
1002	Agencia Palermo Tours	2755	1	ventas@palermotours.com.ar	\N	30-33333333-3	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Gorriti 5000, Palermo
1003	Palermo Hollywood Viajes	2755	1	reservas@palmohollywoodviajes.com	\N	30-44444444-4	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Fitz Roy 2100, Palermo
1004	Destino Palermo Agency	2755	1	contacto@destinopalermo.com.ar	\N	30-55555555-5	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Av. Córdoba 5500, Palermo
1005	Viajes Cosmos Palermo	2755	1	info@cosmospalermo.com	\N	30-66666666-6	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Cabrera 4800, Palermo
1006	Turismo Express Palermo	2755	1	ventas@turismoexpress-palermo.com.ar	\N	30-77777777-7	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Thames 2000, Palermo
1007	Agencia Mundial Palermo	2755	1	reservas@mundialpalermo.com	\N	30-88888888-8	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Scalabrini Ortiz 1500, Palermo
1008	Palermo Chico Travel	2755	1	info@palermochico.travel	\N	30-99999999-9	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Av. Las Heras 3800, Palermo
1009	Viajeros Palermo	2755	1	contacto@viajerospalermo.com.ar	\N	30-10101010-1	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Charcas 4900, Palermo
1010	Viajes Belgrano Premier	2755	1	contacto@belgranopremier.com.ar	\N	30-20202020-2	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Av. Cabildo 1800, Belgrano
1011	Turismo Belgrano Elite	2755	1	info@belgranoeite.com	\N	30-30303030-3	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Juramento 2200, Belgrano
1012	Agencia Belgrano Travels	2755	1	ventas@belgranotravels.com.ar	\N	30-40404040-4	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Av. Cabildo 2200, Belgrano
1013	Belgrano Mundo Viajes	2755	1	reservas@belgranomundo.com	\N	30-50505050-5	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Av. del Libertador 5500, Belgrano
1014	Destino Belgrano Agency	2755	1	contacto@destinobelgrano.com.ar	\N	30-60606060-6	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Cuba 2100, Belgrano
1015	Viajes Pacífico Belgrano	2755	1	info@pacificobelgrano.com	\N	30-70707070-7	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Virrey del Pino 2200, Belgrano
1016	Turismo Global Belgrano	2755	1	ventas@globalbelgrano.com.ar	\N	30-80808080-8	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Av. Cabildo 2800, Belgrano
1017	Agencia Sur Travel Belgrano	2755	1	reservas@surtravelbelgrano.com	\N	30-90909090-9	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Mendoza 2000, Belgrano
1018	Belgrano VIP Viajes	2755	1	info@belgrano-vip.travel	\N	30-12121212-1	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Av. Cabildo 1600, Belgrano
1019	Viajeros del Norte Belgrano	2755	1	contacto@viajeroscnorte-belgrano.com.ar	\N	30-23232323-2	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Olleros 1900, Belgrano
\.


--
-- Data for Name: agreements; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.agreements (id, business_id, agency_id, start_date, end_date, profit, created_at, updated_at, token, host_email, accepted) FROM stdin;
\.


--
-- Data for Name: alfa_modules; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.alfa_modules (id, name, created_at, updated_at, client_price, first_market_markup, minimum_discount_threshold, second_market_markup, agent_price, plan_duration) FROM stdin;
5	Turismo	2025-11-24 22:09:08	2025-11-24 22:09:08	1500.00	50.00	30000.00	60.00	15000.00	7
2	Cosmética	2025-11-24 22:09:08	2025-11-24 22:09:08	3500.00	50.00	30000.00	0.00	2500.00	30
3	Nutrición	2025-11-24 22:09:08	2025-11-24 22:09:08	3500.00	50.00	30000.00	0.00	2500.00	30
4	Hogar	2025-11-24 22:09:08	2025-11-24 22:09:08	3500.00	50.00	30000.00	0.00	2500.00	30
\.


--
-- Data for Name: businesses; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.businesses (id, name, tax_number, city_id, state_id, logo_id, created_at, updated_at, alfa_module_id, neighborhood_id, address) FROM stdin;
1	Hotel Neuquén Plaza	\N	4634	20	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
2	Restaurante Patagonia	\N	4634	20	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
3	Tours Neuquén Adventure	\N	4634	20	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
4	Hostería Neuquén	\N	4634	20	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
5	Rent a Car Neuquén	\N	4634	20	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
6	Hotel Llao Llao Bariloche	\N	12451	22	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
7	Chocolates Bariloche	\N	12451	22	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
8	Ski Rental Cerro Catedral	\N	12451	22	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
9	Patagonia Excursions	\N	12451	22	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
10	Mountain Gear Shop	\N	12451	22	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5	\N	\N
1000	Hotel Palermo Soho Boutique	30-12345678-9	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Honduras 4500, Palermo
1001	Restaurante La Cabrera Palermo	30-23456789-0	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Cabrera 5127, Palermo
1002	Café Tortoni Palermo	30-34567890-1	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Av. Santa Fe 3200, Palermo
1003	Tour Buenos Aires Experience Palermo	30-45678901-2	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Gorriti 4800, Palermo
1004	Hotel Fierro Palermo Hollywood	30-56789012-3	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Soler 5862, Palermo
1005	Parrilla Don Julio Palermo	30-67890123-4	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Guatemala 4699, Palermo
1006	Cervecería Palermo Beer Garden	30-78901234-5	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Thames 1885, Palermo
1007	Spa & Wellness Palermo Zen	30-89012345-6	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Scalabrini Ortiz 1750, Palermo
1008	Galería de Arte Palermo Chico	30-90123456-7	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Av. Figueroa Alcorta 3300, Palermo
1009	Hostel Palermo Vibes	30-01234567-8	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	22	Charcas 4752, Palermo
1010	Hotel Belgrano Plaza	30-11223344-5	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Av. Cabildo 2000, Belgrano
1011	Restaurante Belgrano Gourmet	30-22334455-6	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Juramento 2100, Belgrano
1012	Café Martínez Belgrano	30-33445566-7	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Av. Cabildo 1500, Belgrano
1013	Tour Río de la Plata Belgrano	30-44556677-8	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Av. del Libertador 6000, Belgrano
1014	Hotel Boutique Belgrano Residence	30-55667788-9	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Virrey del Pino 2400, Belgrano
1015	Parrilla El Mirasol Belgrano	30-66778899-0	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Av. del Libertador 4300, Belgrano
1016	Cervecería Antares Belgrano	30-77889900-1	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Av. Cabildo 2500, Belgrano
1017	Spa Belgrano Relax Center	30-88990011-2	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Cuba 2300, Belgrano
1018	Museo Larreta Belgrano	30-99001122-3	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Juramento 2291, Belgrano
1019	Hostel Belgrano Backpackers	30-00112233-4	2755	1	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5	5	Mendoza 1900, Belgrano
\.


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.categories (id, name, slug, description, color, icon, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: category_product; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.category_product (id, category_id, product_id, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: cities; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.cities (id, name, state_id, postal_code, alfa_zone, nomenclature, created_at, updated_at) FROM stdin;
1	CABEZA DE CHANCHO	13	3061	f	1	\N	\N
2	CAMPO GARAY	13	3066	f	1	\N	\N
3	CAMPO SAN JOSE	13	3060	f	1	\N	\N
4	COLONIA INDEPENDENCIA	13	3066	f	1	\N	\N
5	COLONIA MONTEFIORE	13	2341	f	1	\N	\N
6	EL AMARGO	13	3060	f	1	\N	\N
7	EL MARIANO	13	3060	f	1	\N	\N
8	EL NOCHERO	13	3061	f	1	\N	\N
9	ESTANCIA LA CIGUE	13	3060	f	1	\N	\N
10	ESTEBAN RAMS	13	3066	f	1	\N	\N
11	FORTIN ALERTA	13	3066	f	1	\N	\N
12	FORTIN ARGENTINA	13	3060	f	1	\N	\N
13	FORTIN ATAHUALPA	13	3061	f	1	\N	\N
14	FORTIN CACIQUE	13	3060	f	1	\N	\N
15	FORTIN SEIS DE CABALLERIA	13	3061	f	1	\N	\N
16	FORTIN TOSTADO	13	3060	f	1	\N	\N
17	GATO COLORADO	13	3541	f	1	\N	\N
18	GREGORIA PEREZ DE DENIS	13	3061	f	1	\N	\N
19	INDEPENDENCIA	13	3060	f	1	\N	\N
20	KILOMETRO 293	13	3066	f	1	\N	\N
21	KILOMETRO 389	13	3061	f	1	\N	\N
22	KILOMETRO 421	13	3061	f	1	\N	\N
23	KILOMETRO 468	13	3061	f	1	\N	\N
24	LA BOMBILLA	13	3060	f	1	\N	\N
25	LA ELSA	13	2341	f	1	\N	\N
26	LA MARINA	13	2341	f	1	\N	\N
27	LAS CHU	13	3061	f	1	\N	\N
28	LOGRO	13	3066	f	1	\N	\N
29	LOS CHARABONES	13	3060	f	1	\N	\N
30	NUEVA ITALIA	13	3074	f	1	\N	\N
31	PADRE PEDRO ITURRALDE	13	3061	f	1	\N	\N
32	PORTALIS	13	3066	f	1	\N	\N
33	POZO BORRADO	13	3061	f	1	\N	\N
34	PUEBLO NUEVO	13	2124	f	1	\N	\N
35	SANTA MARGARITA	13	3061	f	1	\N	\N
36	TOSTADO	13	3060	f	1	\N	\N
37	TRES POZOS	13	3061	f	1	\N	\N
38	VILLA MINETTI	13	3061	f	1	\N	\N
39	ANTONIO PINI	13	3061	f	1	\N	\N
40	ARMSTRONG	13	2508	f	1	\N	\N
41	BOUQUET	13	2523	f	1	\N	\N
42	CAMPO CHARO	13	2512	f	1	\N	\N
43	CAMPO GIMBATTI	13	2508	f	1	\N	\N
44	CAMPO LA AMISTAD	13	2508	f	1	\N	\N
45	CAMPO LA PAZ	13	2512	f	1	\N	\N
46	CAMPO LA RIVIERE	13	2505	f	1	\N	\N
47	CAMPO SANTA ISABEL	13	2505	f	1	\N	\N
48	ITURRASPE	13	2521	f	1	\N	\N
49	LA CALIFORNIA	13	2520	f	1	\N	\N
50	LAS PAREJAS	13	2505	f	1	\N	\N
51	LAS ROSAS	13	2520	f	1	\N	\N
52	MONTES DE OCA	13	2521	f	1	\N	\N
53	SAN GUILLERMO	13	2512	f	1	\N	\N
54	TORTUGAS	13	2512	f	1	\N	\N
55	ARTEAGA	13	2187	f	1	\N	\N
56	BERABEVU	13	2639	f	1	\N	\N
57	BIGAND	13	2177	f	1	\N	\N
58	CAMPO CRENNA	13	2185	f	1	\N	\N
59	CAMPO NUEVO	13	2639	f	1	\N	\N
60	CAMPO PESOA	13	2173	f	1	\N	\N
61	CANDELARIA SUD	13	2170	f	1	\N	\N
62	CASILDA	13	2170	f	1	\N	\N
63	CHABAS	13	2173	f	1	\N	\N
64	CHA	13	2643	f	1	\N	\N
65	COLONIA CANDELARIA	13	2170	f	1	\N	\N
66	COLONIA FERNANDEZ	13	2639	f	1	\N	\N
67	COLONIA GOMEZ	13	2639	f	1	\N	\N
68	COLONIA HANSEN	13	2637	f	1	\N	\N
69	COLONIA LA CATALANA	13	2637	f	1	\N	\N
70	COLONIA LA PALENCIA	13	2639	f	1	\N	\N
71	COLONIA LA PELLEGRINI	13	2639	f	1	\N	\N
72	COLONIA LA COSTA	13	2170	f	1	\N	\N
73	COLONIA LAGO DI COMO	13	2187	f	1	\N	\N
74	COLONIA PIAMONTESA	13	2639	f	1	\N	\N
75	COLONIA SANTA NATALIA	13	2639	f	1	\N	\N
76	COLONIA TOSCANA PRIMERA	13	2185	f	1	\N	\N
77	COLONIA TOSCANA SEGUNDA	13	2185	f	1	\N	\N
78	COLONIA VALENCIA	13	2639	f	1	\N	\N
79	CUATRO ESQUINAS	13	2639	f	1	\N	\N
80	GODEKEN	13	2639	f	1	\N	\N
81	LA MERCED	13	2173	f	1	\N	\N
82	LA VIUDA	13	2183	f	1	\N	\N
83	LOS MOLINOS	13	2181	f	1	\N	\N
84	LOS NOGALES	13	2183	f	1	\N	\N
85	LOS QUIRQUINCHOS	13	2637	f	1	\N	\N
86	PUEBLO AREQUITO	13	2183	f	1	\N	\N
87	SAN JOSE DE LA ESQUINA	13	2185	f	1	\N	\N
88	SANFORD	13	2173	f	1	\N	\N
89	SANTA NATALIA	13	2639	f	1	\N	\N
90	VILLADA	13	2173	f	1	\N	\N
91	ADOLFO ALSINA	13	2311	f	1	\N	\N
92	ANGELICA	13	2303	f	1	\N	\N
93	ATALIVA	13	2307	f	1	\N	\N
94	AURELIA	13	2318	f	1	\N	\N
95	BAUER Y SIGEL	13	2403	f	1	\N	\N
96	BELLA ITALIA	13	2301	f	1	\N	\N
97	CABA	13	2322	f	1	\N	\N
98	CAMPO CLUCELLAS	13	2407	f	1	\N	\N
99	CAMPO DARATTI	13	2307	f	1	\N	\N
100	CAMPO ROMERO	13	2407	f	1	\N	\N
101	CAMPO TORQUINSTON	13	2403	f	1	\N	\N
102	CAMPO ZURBRIGGEN	13	2407	f	1	\N	\N
103	CAPILLA SAN JOSE	13	2301	f	1	\N	\N
104	CASABLANCA	13	2317	f	1	\N	\N
105	PLAZA CLUCELLAS	13	2407	f	1	\N	\N
106	COLONIA ALDAO	13	2317	f	1	\N	\N
107	COLONIA BELLA ITALIA	13	2300	f	1	\N	\N
108	COLONIA BICHA	13	2317	f	1	\N	\N
109	COLONIA BIGAND	13	2317	f	1	\N	\N
110	BOSSI	13	2326	f	1	\N	\N
111	COLONIA CASTELLANOS	13	2301	f	1	\N	\N
112	COLONIA CELLO	13	2405	f	1	\N	\N
113	FIDELA	13	2301	f	1	\N	\N
114	COLONIA JOSEFINA	13	2403	f	1	\N	\N
115	COLONIA MARGARITA	13	2443	f	1	\N	\N
116	COLONIA MAUA	13	2311	f	1	\N	\N
117	COLONIA REINA MARGARITA	13	2309	f	1	\N	\N
118	COLONIA SAN ANTONIO	13	2301	f	1	\N	\N
119	COLONIA TACURALES	13	2324	f	1	\N	\N
120	CONSTANZA	13	2311	f	1	\N	\N
121	CORONEL FRAGA	13	2301	f	1	\N	\N
122	CRISTOLIA	13	2445	f	1	\N	\N
123	DESVIO BOERO	13	2415	f	1	\N	\N
124	EGUSQUIZA	13	2301	f	1	\N	\N
125	ESMERALDA	13	2456	f	1	\N	\N
126	ESTACION CLUCELLAS	13	2407	f	1	\N	\N
127	ESTACION JOSEFINA	13	2403	f	1	\N	\N
128	ESTACION SAGUIER	13	2315	f	1	\N	\N
129	ESTRADA	13	2409	f	1	\N	\N
130	SANTA EUSEBIA	13	2317	f	1	\N	\N
131	EUSTOLIA	13	2407	f	1	\N	\N
132	FRONTERA	13	2438	f	1	\N	\N
133	GALISTEO	13	2307	f	1	\N	\N
134	GARIBALDI	13	2443	f	1	\N	\N
135	HUMBERTO PRIMERO	13	2309	f	1	\N	\N
136	JOSE MANUEL ESTRADA	13	2403	f	1	\N	\N
137	KILOMETRO 113	13	2407	f	1	\N	\N
138	KILOMETRO 483	13	2456	f	1	\N	\N
139	KILOMETRO 501	13	2438	f	1	\N	\N
140	KILOMETRO 85	13	2303	f	1	\N	\N
141	LEHMANN	13	2305	f	1	\N	\N
142	LOS SEMBRADOS	13	2447	f	1	\N	\N
143	MANGORE	13	2445	f	1	\N	\N
144	MARIA JUANA	13	2445	f	1	\N	\N
145	MONIGOTES	13	2342	f	1	\N	\N
146	PALACIOS	13	2326	f	1	\N	\N
147	PRESIDENTE ROCA	13	2301	f	1	\N	\N
148	PUEBLO MARIA JUANA	13	2445	f	1	\N	\N
149	MARINI	13	2301	f	1	\N	\N
150	RAMONA	13	2301	f	1	\N	\N
151	PUEBLO SAN ANTONIO	13	2301	f	1	\N	\N
152	RAFAELA	13	2300	f	1	\N	\N
153	RAQUEL	13	2322	f	1	\N	\N
154	REINA MARGARITA	13	2309	f	1	\N	\N
155	RINCON DE TACURALES	13	2317	f	1	\N	\N
156	SAGUIER	13	2301	f	1	\N	\N
157	SAN MIGUEL	13	2309	f	1	\N	\N
158	SAN VICENTE	13	2447	f	1	\N	\N
159	SANTA CLARA DE SAGUIER	13	2405	f	1	\N	\N
160	SUNCHALES	13	2322	f	1	\N	\N
161	SUSANA	13	2301	f	1	\N	\N
162	TACURAL	13	2324	f	1	\N	\N
163	VILA	13	2301	f	1	\N	\N
164	VILLA SAN JOSE	13	2301	f	1	\N	\N
165	VILLANI	13	2400	f	1	\N	\N
166	VIRGINIA	13	2311	f	1	\N	\N
167	ZANETTI	13	2301	f	1	\N	\N
168	ZENON PEREYRA	13	2409	f	1	\N	\N
169	CAMPO MAGNIN	13	3011	f	1	\N	\N
170	CAMPO QUI	13	2258	f	1	\N	\N
171	CAMPO RODRIGUEZ	13	2255	f	1	\N	\N
172	CAVOUR	13	3081	f	1	\N	\N
173	COLONIA ADOLFO ALSINA	13	3029	f	1	\N	\N
174	COLONIA LA NUEVA	13	3081	f	1	\N	\N
175	COLONIA MATILDE	13	3013	f	1	\N	\N
176	COLONIA PUJOL	13	3080	f	1	\N	\N
177	CORONEL RODRIGUEZ	13	3013	f	1	\N	\N
178	CULULU	13	3023	f	1	\N	\N
179	JACINTO L ARAUZ	13	3029	f	1	\N	\N
180	EL TROPEZON	13	3009	f	1	\N	\N
181	ELISA	13	3029	f	1	\N	\N
182	EMPALME SAN CARLOS	13	3007	f	1	\N	\N
183	ESPERANZA	13	3080	f	1	\N	\N
184	ESTACION MATILDE	13	3013	f	1	\N	\N
185	FELICIA	13	3087	f	1	\N	\N
186	FRANCK	13	3009	f	1	\N	\N
187	GRUTLY	13	3083	f	1	\N	\N
188	GRUTLY NORTE	13	3083	f	1	\N	\N
189	HIPATIA	13	3023	f	1	\N	\N
190	HUMBOLDT	13	3081	f	1	\N	\N
191	HUMBOLDT CHICO	13	3081	f	1	\N	\N
192	ITUZAINGO	13	2311	f	1	\N	\N
193	LA ORILLA	13	3080	f	1	\N	\N
194	LA PELADA	13	3027	f	1	\N	\N
195	LARRECHEA	13	3080	f	1	\N	\N
196	LAS HIGUERITAS	13	3013	f	1	\N	\N
197	LAS TUNAS	13	3009	f	1	\N	\N
198	MARIA LUISA	13	3025	f	1	\N	\N
199	MARIANO SAAVEDRA	13	3011	f	1	\N	\N
200	NUEVO TORINO	13	3087	f	1	\N	\N
201	PERICOTA	13	3025	f	1	\N	\N
202	PILAR	13	3085	f	1	\N	\N
203	PROGRESO	13	3023	f	1	\N	\N
204	PROVIDENCIA	13	3025	f	1	\N	\N
205	PUEBLO ABC	13	3080	f	1	\N	\N
206	PUJATO NORTE	13	3080	f	1	\N	\N
207	RINCON DEL PINTADO	13	3080	f	1	\N	\N
208	RIVADAVIA	13	3081	f	1	\N	\N
209	SA PEREYRA	13	3011	f	1	\N	\N
210	SAN AGUSTIN	13	3017	f	1	\N	\N
211	SAN CARLOS CENTRO	13	3013	f	1	\N	\N
212	SAN CARLOS NORTE	13	3009	f	1	\N	\N
213	SAN CARLOS SUD	13	3013	f	1	\N	\N
214	SAN JERONIMO DEL SAUCE	13	3009	f	1	\N	\N
215	SAN JERONIMO NORTE	13	3011	f	1	\N	\N
216	SAN MARIANO	13	3011	f	1	\N	\N
217	SANTA CLARA DE BUENA VISTA	13	2258	f	1	\N	\N
218	SANTA MARIA CENTRO	13	3011	f	1	\N	\N
219	SANTO DOMINGO	13	3025	f	1	\N	\N
220	SARMIENTO	13	3023	f	1	\N	\N
221	TOMAS ALVA EDISON	13	3023	f	1	\N	\N
222	BOMBAL	13	2179	f	1	\N	\N
223	CAMPO RUEDA	13	2109	f	1	\N	\N
224	CA	13	2105	f	1	\N	\N
225	CEPEDA	13	2105	f	1	\N	\N
226	COLONIA VALDEZ	13	2115	f	1	\N	\N
227	EL BAGUAL	13	2723	f	1	\N	\N
228	EMPALME VILLA CONSTITUCION	13	2918	f	1	\N	\N
229	ESTACION VILLA CONSTITUCION	13	2919	f	1	\N	\N
230	FRANCISCO PAZ	13	2111	f	1	\N	\N
231	GENERAL GELLY	13	2701	f	1	\N	\N
232	GODOY	13	2921	f	1	\N	\N
233	JUAN B MOLINA	13	2103	f	1	\N	\N
234	JUNCAL	13	2723	f	1	\N	\N
235	LA OTHILA	13	2115	f	1	\N	\N
236	LA VANGUARDIA	13	2105	f	1	\N	\N
237	LOMA VERDE	13	2117	f	1	\N	\N
238	MAXIMO PAZ	13	2115	f	1	\N	\N
239	ORATORIO MORANTE	13	2921	f	1	\N	\N
240	PAVON	13	2918	f	1	\N	\N
241	PAVON ARRIBA	13	2109	f	1	\N	\N
242	PEYRANO	13	2113	f	1	\N	\N
243	ALCORTA	13	2117	f	1	\N	\N
244	RODOLFO ALCORTA	13	2115	f	1	\N	\N
245	RUEDA	13	2921	f	1	\N	\N
246	SANTA TERESA	13	2111	f	1	\N	\N
247	SARGENTO CABRAL	13	2105	f	1	\N	\N
248	STEPHENSON	13	2103	f	1	\N	\N
249	THEOBALD	13	2918	f	1	\N	\N
250	TRES ESQUINAS	13	2921	f	1	\N	\N
251	VILLA CONSTITUCION	13	2919	f	1	\N	\N
252	LA CELIA	13	2115	f	1	\N	\N
253	AGUARA GRANDE	13	3071	f	1	\N	\N
254	AMBROSETTI	13	2352	f	1	\N	\N
255	BEALISTOCK	13	2326	f	1	\N	\N
256	CAMPO BOTTO	13	2345	f	1	\N	\N
257	CAMPO EL MATACO	13	2342	f	1	\N	\N
258	CAPIVARA	13	2311	f	1	\N	\N
259	CERES	13	2340	f	1	\N	\N
260	COLONIA ANA	13	2345	f	1	\N	\N
261	COLONIA BERLIN	13	2313	f	1	\N	\N
262	COLONIA CLARA	13	3025	f	1	\N	\N
263	COLONIA EL SIMBOL	13	3074	f	1	\N	\N
264	COLONIA MACKINLAY	13	2347	f	1	\N	\N
265	COLONIA MALHMAN SUD	13	2347	f	1	\N	\N
266	COLONIA ORTIZ	13	2313	f	1	\N	\N
267	COLONIA RIPAMONTI	13	2349	f	1	\N	\N
268	COLONIA ROSA	13	2347	f	1	\N	\N
269	CUATRO CASAS	13	2313	f	1	\N	\N
270	CURUPAYTI	13	2342	f	1	\N	\N
271	DOCE CASAS	13	2313	f	1	\N	\N
272	EL AGUARA	13	3070	f	1	\N	\N
273	HERSILIA	13	2352	f	1	\N	\N
274	HUANQUEROS	13	3076	f	1	\N	\N
275	HUGENTOBLER	13	2344	f	1	\N	\N
276	KILOMETRO 235	13	3076	f	1	\N	\N
277	LA CABRAL	13	3074	f	1	\N	\N
278	LA CLARA	13	3025	f	1	\N	\N
279	LA LUCILA	13	3072	f	1	\N	\N
280	LA POLVAREDA	13	3074	f	1	\N	\N
281	LA RUBIA	13	2342	f	1	\N	\N
282	LA VERDE	13	3076	f	1	\N	\N
283	LAGUNA VERDE	13	3076	f	1	\N	\N
284	LAS AVISPAS	13	3074	f	1	\N	\N
285	LAS PALMERAS	13	2326	f	1	\N	\N
286	LOS MOLLES	13	3070	f	1	\N	\N
287	MARIA EUGENIA	13	3072	f	1	\N	\N
288	MOISES VILLE	13	2313	f	1	\N	\N
289	MONTE OSCURIDAD	13	2349	f	1	\N	\N
290	MUTCHNIK	13	2313	f	1	\N	\N
291	PETRONILA	13	3046	f	1	\N	\N
292	PORTUGALETE	13	3071	f	1	\N	\N
293	RINCON DE SAN ANTONIO	13	3046	f	1	\N	\N
294	RINCON DEL QUEBRACHO	13	3025	f	1	\N	\N
295	SAN CRISTOBAL	13	3070	f	1	\N	\N
296	SAN GUILLERMO	13	2347	f	1	\N	\N
297	SANTURCE	13	3074	f	1	\N	\N
298	SUARDI	13	2349	f	1	\N	\N
299	VEINTICUATRO CASAS	13	2313	f	1	\N	\N
300	VILLA SARALEGUI	13	3046	f	1	\N	\N
301	VILLA TRINIDAD	13	2345	f	1	\N	\N
302	WALVELBERG	13	2313	f	1	\N	\N
303	ZADOCKHAN	13	2326	f	1	\N	\N
304	CALCHINES	13	3001	f	1	\N	\N
305	CAMPO DEL MEDIO	13	3001	f	1	\N	\N
306	CAMPO ITURRASPE	13	3001	f	1	\N	\N
307	CAYASTA	13	3001	f	1	\N	\N
308	COLONIA CALIFORNIA	13	3005	f	1	\N	\N
309	COLONIA NUEVA NARCISO	13	3001	f	1	\N	\N
310	COLONIA SAN JOAQUIN	13	3001	f	1	\N	\N
311	EL LAUREL	13	3001	f	1	\N	\N
312	EL POZO	13	3001	f	1	\N	\N
313	HELVECIA	13	3003	f	1	\N	\N
314	JOSE MACIAS	13	3041	f	1	\N	\N
315	LA NORIA	13	3001	f	1	\N	\N
316	LAS CA	13	3046	f	1	\N	\N
317	LAS TRES MARIAS	13	3046	f	1	\N	\N
318	LOS CERRILLOS	13	3001	f	1	\N	\N
319	RECREO SUR	13	3001	f	1	\N	\N
320	RUINAS SANTA FE LA VIEJA	13	3001	f	1	\N	\N
321	SALADERO M CABAL	13	3001	f	1	\N	\N
322	SAN JOAQUIN	13	3001	f	1	\N	\N
323	SANTA ROSA DE CALCHINES	13	3001	f	1	\N	\N
324	VUELTA DEL PIRATA	13	3001	f	1	\N	\N
325	ANDINO	13	2214	f	1	\N	\N
326	BERRETTA	13	2501	f	1	\N	\N
327	BUSTINZA	13	2501	f	1	\N	\N
328	CAMPO HORQUESCO	13	2144	f	1	\N	\N
329	CAMPO MEDINA	13	2142	f	1	\N	\N
330	CAMPO PALETTA	13	2206	f	1	\N	\N
331	CAMPO RAFFO	13	2216	f	1	\N	\N
332	CA	13	2500	f	1	\N	\N
333	CARRIZALES	13	2218	f	1	\N	\N
334	CLARKE	13	2218	f	1	\N	\N
335	CLASON	13	2146	f	1	\N	\N
336	COLONIA MEDICI	13	2144	f	1	\N	\N
337	COLONIA TRES MARIAS	13	2216	f	1	\N	\N
338	CORREA	13	2506	f	1	\N	\N
339	GRANJA SAN MANUEL	13	2501	f	1	\N	\N
340	KILOMETRO 323	13	2142	f	1	\N	\N
341	KILOMETRO 49	13	2506	f	1	\N	\N
342	LARGUIA	13	2144	f	1	\N	\N
343	LOS LEONES	13	2146	f	1	\N	\N
344	LUCIO V LOPEZ	13	2142	f	1	\N	\N
345	MARIA LUISA CORREA	13	2501	f	1	\N	\N
346	OLIVEROS	13	2206	f	1	\N	\N
347	RINCON DE GRONDONA	13	2206	f	1	\N	\N
348	SALTO GRANDE	13	2142	f	1	\N	\N
349	SAN ESTANISLAO	13	2501	f	1	\N	\N
350	SAN RICARDO	13	2501	f	1	\N	\N
351	SERODINO	13	2216	f	1	\N	\N
352	TOTORAS	13	2144	f	1	\N	\N
353	VILLA ELOISA	13	2503	f	1	\N	\N
354	CAMPO HUBER	13	3555	f	1	\N	\N
355	CAMPO ZAVALLA	13	3045	f	1	\N	\N
356	ARIJON	13	2242	f	1	\N	\N
357	AROCENA	13	2242	f	1	\N	\N
358	BARRANCAS	13	2246	f	1	\N	\N
359	BARRIO CAIMA	13	2242	f	1	\N	\N
360	BERNARDO DE IRIGOYEN	13	2248	f	1	\N	\N
361	CAMPO BRARDA	13	2248	f	1	\N	\N
362	CAMPO CARIGNANO	13	2248	f	1	\N	\N
363	CAMPO GALLOSO	13	2212	f	1	\N	\N
364	CAMPO GARCIA	13	2240	f	1	\N	\N
365	CAMPO GENERO	13	2248	f	1	\N	\N
366	CAMPO GIMENEZ	13	2253	f	1	\N	\N
367	CAMPO MOURE	13	2240	f	1	\N	\N
368	CARCEL MODELO CORONDA	13	2240	f	1	\N	\N
369	CENTENO	13	2148	f	1	\N	\N
370	COLONIA CORONDINA	13	2240	f	1	\N	\N
371	COLONIA CAMPO PIAGGIO	13	2252	f	1	\N	\N
372	CORONDA	13	2240	f	1	\N	\N
373	DESVIO ARIJON	13	2242	f	1	\N	\N
374	DIAZ	13	2222	f	1	\N	\N
375	GABOTO	13	2208	f	1	\N	\N
376	GESSLER	13	2253	f	1	\N	\N
377	IRIGOYEN	13	2248	f	1	\N	\N
378	LARRECHEA	13	2241	f	1	\N	\N
379	LOMA ALTA	13	2253	f	1	\N	\N
380	LOPEZ	13	2255	f	1	\N	\N
381	MACIEL	13	2208	f	1	\N	\N
382	MONJE	13	2212	f	1	\N	\N
383	ORO	13	2253	f	1	\N	\N
384	PUENTE COLASTINE	13	2242	f	1	\N	\N
385	PUERTO ARAGON	13	2246	f	1	\N	\N
386	PUERTO GABOTO	13	2208	f	1	\N	\N
387	RIGBY	13	2255	f	1	\N	\N
388	SAN FABIAN	13	2242	f	1	\N	\N
389	SAN GENARO	13	2146	f	1	\N	\N
390	SAN GENARO NORTE	13	2147	f	1	\N	\N
391	VILLA BIOTA	13	2147	f	1	\N	\N
392	VILLA GUASTALLA	13	2148	f	1	\N	\N
393	FORTIN ALMAGRO	13	3046	f	1	\N	\N
394	ALTO VERDE	13	3001	f	1	\N	\N
395	ANGEL GALLARDO	13	3014	f	1	\N	\N
396	AROMOS	13	3036	f	1	\N	\N
397	ARROYO AGUIAR	13	3014	f	1	\N	\N
398	ARROYO LEYES	13	3001	f	1	\N	\N
399	ASCOCHINGAS	13	3014	f	1	\N	\N
400	BAJO LAS TUNAS	13	3017	f	1	\N	\N
401	BARRANQUITAS	13	3000	f	1	\N	\N
402	CABAL	13	3036	f	1	\N	\N
403	CAMPO ANDINO	13	3021	f	1	\N	\N
404	CAMPO CRESPO	13	3001	f	1	\N	\N
405	CAMPO LEHMAN	13	3014	f	1	\N	\N
406	CAMPO SANTO DOMINGO	13	3020	f	1	\N	\N
407	CANDIOTI	13	3018	f	1	\N	\N
408	COLASTINE	13	3001	f	1	\N	\N
409	COLASTINE NORTE	13	3001	f	1	\N	\N
410	COLONIA CAMPO BOTTO	13	3036	f	1	\N	\N
411	CONSTITUYENTES	13	3014	f	1	\N	\N
412	EL GALPON	13	3021	f	1	\N	\N
413	EMILIA	13	3036	f	1	\N	\N
414	IRIONDO	13	3018	f	1	\N	\N
415	ISLA DEL PORTE	13	3001	f	1	\N	\N
416	KILOMETRO 28	13	3014	f	1	\N	\N
417	KILOMETRO 35	13	3014	f	1	\N	\N
418	KILOMETRO 41	13	3020	f	1	\N	\N
419	KILOMETRO 49	13	3023	f	1	\N	\N
420	KILOMETRO 9	13	3000	f	1	\N	\N
421	LA GUARDIA	13	3001	f	1	\N	\N
422	LAGUNA PAIVA	13	3020	f	1	\N	\N
423	LASSAGA	13	3036	f	1	\N	\N
424	LLAMBI CAMPBELL	13	3036	f	1	\N	\N
425	LOS HORNOS	13	3021	f	1	\N	\N
426	MANUCHO	13	3023	f	1	\N	\N
427	MONTE VERA	13	3014	f	1	\N	\N
428	NELSON	13	3032	f	1	\N	\N
429	NUEVA POMPEYA	13	3014	f	1	\N	\N
430	PASO VINAL	13	3080	f	1	\N	\N
431	PIQUETE	13	3000	f	1	\N	\N
432	POMPEYA	13	3014	f	1	\N	\N
433	PUEBLO CANDIOTI	13	3000	f	1	\N	\N
434	RECREO	13	3018	f	1	\N	\N
435	REYNALDO CULLEN	13	3020	f	1	\N	\N
436	RINCON NORTE	13	3001	f	1	\N	\N
437	RINCON POTREROS	13	3001	f	1	\N	\N
438	RINLON DE AVILA	13	3023	f	1	\N	\N
439	RIO SALADO	13	3036	f	1	\N	\N
440	SAN GUILLERMO	13	3020	f	1	\N	\N
441	SAN JOSE DEL RINCON	13	3001	f	1	\N	\N
442	SAN PEDRO	13	3021	f	1	\N	\N
443	SAN PEDRO NORTE	13	3021	f	1	\N	\N
444	SAN PEDRO SUR	13	3014	f	1	\N	\N
445	SANTO TOME	13	3016	f	1	\N	\N
446	SAUCE VIEJO	13	3017	f	1	\N	\N
447	SETUBAL	13	3014	f	1	\N	\N
448	VILLA DON BOSCO	13	3000	f	1	\N	\N
449	VILLA LUJAN	13	3016	f	1	\N	\N
450	VILLA MARIA SELVA	13	3000	f	1	\N	\N
451	VILLA VIVEROS	13	3001	f	1	\N	\N
452	VILLA YAPEYU	13	3000	f	1	\N	\N
453	YAMANDU	13	3014	f	1	\N	\N
454	INGENIERO BOASI	13	3023	f	1	\N	\N
455	SANTA CLARA	13	2258	f	1	\N	\N
456	AARON CASTELLANOS	13	6106	f	1	\N	\N
457	AMENABAR	13	6103	f	1	\N	\N
458	CAFFERATA	13	2643	f	1	\N	\N
459	CAMINERA GENERAL LOPEZ	13	2720	f	1	\N	\N
460	CAMPO QUIRNO	13	2607	f	1	\N	\N
461	CA	13	2635	f	1	\N	\N
462	CARLOS DOSE	13	2635	f	1	\N	\N
463	CARMEN	13	2618	f	1	\N	\N
464	CARRERAS	13	2729	f	1	\N	\N
465	CHAPUY	13	2603	f	1	\N	\N
466	CHOVET	13	2633	f	1	\N	\N
467	CORONEL ROSETI	13	6106	f	1	\N	\N
468	COLONIA MORGAN	13	2609	f	1	\N	\N
469	COLONIA SANTA LUCIA	13	2609	f	1	\N	\N
470	CORA	13	2631	f	1	\N	\N
471	4 DE FEBRERO	13	2732	f	1	\N	\N
472	DIEGO DE ALVEAR	13	6036	f	1	\N	\N
473	DURHAM	13	2631	f	1	\N	\N
474	EL ALBERDON	13	6106	f	1	\N	\N
475	EL CANTOR	13	2643	f	1	\N	\N
476	EL JARDIN	13	2732	f	1	\N	\N
477	EL REFUGIO	13	6103	f	1	\N	\N
478	ELORTONDO	13	2732	f	1	\N	\N
479	ENCADENADAS	13	2607	f	1	\N	\N
480	ESTACION CHRISTOPHERSEN	13	2611	f	1	\N	\N
481	FIRMAT	13	2630	f	1	\N	\N
482	HUGHES	13	2725	f	1	\N	\N
483	KILOMETRO 396	13	6106	f	1	\N	\N
484	LA ADELAIDA	13	6103	f	1	\N	\N
485	LA ASTURIANA	13	6106	f	1	\N	\N
486	LA CALMA	13	6106	f	1	\N	\N
487	LA CHISPA	13	2601	f	1	\N	\N
488	LA CONSTANCIA	13	6103	f	1	\N	\N
489	LA GAMA	13	2615	f	1	\N	\N
490	LA INES	13	6100	f	1	\N	\N
491	LA INGLESITA	13	2601	f	1	\N	\N
492	LA MOROCHA	13	2613	f	1	\N	\N
493	LA PICASA	13	6036	f	1	\N	\N
494	LABORDEBOY	13	2726	f	1	\N	\N
495	LAS DOS ANGELITAS	13	6106	f	1	\N	\N
496	LAS ENCADENADAS	13	2607	f	1	\N	\N
497	LAZZARINO	13	6103	f	1	\N	\N
498	LOS ARCOS	13	2720	f	1	\N	\N
499	MAGGIOLO	13	2622	f	1	\N	\N
500	MARIA TERESA	13	2609	f	1	\N	\N
501	MELINCUE	13	2728	f	1	\N	\N
502	MERCEDITAS	13	2725	f	1	\N	\N
503	MIRAMAR	13	6106	f	1	\N	\N
504	MURPHY	13	2601	f	1	\N	\N
505	OTTO BEMBERG	13	2605	f	1	\N	\N
506	MIGUEL TORRES	13	2631	f	1	\N	\N
507	RASTREADOR FOURNIER	13	2605	f	1	\N	\N
508	RUFINO	13	6100	f	1	\N	\N
509	RUNCIMAN	13	2611	f	1	\N	\N
510	SAN CARLOS	13	6106	f	1	\N	\N
511	SAN EDUARDO	13	2615	f	1	\N	\N
512	SAN FRANCISCO DE SANTA FE	13	2601	f	1	\N	\N
513	SAN GREGORIO	13	2613	f	1	\N	\N
514	SAN MARCELO	13	6009	f	1	\N	\N
515	SAN MARCOS DE VENADO TUERTO	13	2600	f	1	\N	\N
516	SAN URBANO	13	2728	f	1	\N	\N
517	SANCTI SPIRITU	13	2617	f	1	\N	\N
518	SANTA EMILIA	13	2725	f	1	\N	\N
519	SANTA ISABEL	13	2605	f	1	\N	\N
520	SANTA PAULA	13	6106	f	1	\N	\N
521	TARRAGONA	13	6103	f	1	\N	\N
522	TEODELINA	13	6009	f	1	\N	\N
523	VENADO TUERTO	13	2600	f	1	\N	\N
524	VILLA CA	13	2607	f	1	\N	\N
525	VILLA DIVISA DE MAYO	13	2631	f	1	\N	\N
526	VILLA FREDICKSON	13	2630	f	1	\N	\N
527	VILLA REGULES	13	2630	f	1	\N	\N
528	VILLA ROSELLO	13	6100	f	1	\N	\N
529	WHEELWRIGHT	13	2722	f	1	\N	\N
530	ARROYO CEIBAL	13	3575	f	1	\N	\N
531	ARROYO DEL REY	13	3565	f	1	\N	\N
532	AVELLANEDA	13	3561	f	1	\N	\N
533	BERNA	13	3569	f	1	\N	\N
534	CAMPO EL ARAZA	13	3569	f	1	\N	\N
535	CAMPO FURRER	13	3569	f	1	\N	\N
536	CAMPO GARABATO	13	3572	f	1	\N	\N
537	CAMPO GOLA	13	3516	f	1	\N	\N
538	CAMPO GRANDE	13	3575	f	1	\N	\N
539	COLONIA HARDY	13	3592	f	1	\N	\N
540	CAMPO RAMSEYER	13	3572	f	1	\N	\N
541	CAMPO REDONDO	13	3581	f	1	\N	\N
542	CAMPO SIETE provincia	13	3575	f	1	\N	\N
543	COLONIA URDANIZ	13	3516	f	1	\N	\N
544	CAMPO VERGE	13	3516	f	1	\N	\N
545	CAMPO YAGUARETE	13	3586	f	1	\N	\N
546	CAPILLA GUADALUPE NORTE	13	3574	f	1	\N	\N
547	COLONIA ALTHUAUS	13	3572	f	1	\N	\N
548	COLONIA ELLA	13	3572	f	1	\N	\N
549	COLONIA SAN MANUEL	13	3563	f	1	\N	\N
550	COLONIA SANTA CATALINA	13	3572	f	1	\N	\N
551	BARROS PAZOS	13	3569	f	1	\N	\N
552	DESVIO KILOMETRO 392	13	3551	f	1	\N	\N
553	DISTRITO 3 ISLETAS	13	3575	f	1	\N	\N
554	EL ARAZA	13	3563	f	1	\N	\N
555	EL CARMEN DE AVELLANEDA	13	3561	f	1	\N	\N
556	EL CEIBALITO	13	3575	f	1	\N	\N
557	EL RABON	13	3592	f	1	\N	\N
558	EL RICARDITO	13	3572	f	1	\N	\N
559	EL SOMBRERITO	13	3585	f	1	\N	\N
560	EL TAPIALITO	13	3575	f	1	\N	\N
561	EL TIMBO	13	3561	f	1	\N	\N
562	EWALD	13	3561	f	1	\N	\N
563	FLOR DE ORO	13	3575	f	1	\N	\N
564	FLORENCIA	13	3516	f	1	\N	\N
565	FLORIDA	13	3565	f	1	\N	\N
566	FORTIN CHARRUA	13	3060	f	1	\N	\N
567	GOLONDRINA	13	3551	f	1	\N	\N
568	GUADALUPE NORTE	13	3574	f	1	\N	\N
569	GUASUNCHO	13	3581	f	1	\N	\N
570	INGENIERO CHANOURDIE	13	3575	f	1	\N	\N
571	INGENIERO GARMENDIA	13	3586	f	1	\N	\N
572	INGENIERO GERMANIA	13	3586	f	1	\N	\N
573	ISLA TIGRE	13	3583	f	1	\N	\N
574	ISLETA	13	3581	f	1	\N	\N
575	KILOMETRO 17	13	3565	f	1	\N	\N
576	KILOMETRO 23	13	3589	f	1	\N	\N
577	KILOMETRO 30	13	3565	f	1	\N	\N
578	KILOMETRO 320	13	3551	f	1	\N	\N
579	KILOMETRO 392	13	3551	f	1	\N	\N
580	KILOMETRO 403	13	3585	f	1	\N	\N
581	KILOMETRO 408	13	3580	f	1	\N	\N
582	KILOMETRO 41	13	3581	f	1	\N	\N
583	KILOMETRO 421	13	3585	f	1	\N	\N
584	KILOMETRO 67	13	3581	f	1	\N	\N
585	LA BLANCA	13	3551	f	1	\N	\N
586	LA CELIA	13	3569	f	1	\N	\N
587	LA CLARITA	13	3585	f	1	\N	\N
588	LA DIAMELA	13	3569	f	1	\N	\N
589	LA ESMERALDA	13	3560	f	1	\N	\N
590	LA JOSEFINA	13	3565	f	1	\N	\N
591	LA LOLA	13	3567	f	1	\N	\N
592	LA POTASA	13	3563	f	1	\N	\N
593	LA RESERVA	13	3581	f	1	\N	\N
594	LA SARITA	13	3563	f	1	\N	\N
595	LA SELVA	13	3551	f	1	\N	\N
596	LA VANGUARDIA	13	3561	f	1	\N	\N
597	LA ZULEMA	13	3551	f	1	\N	\N
598	LANTERI	13	3575	f	1	\N	\N
599	LAS DELICIAS	13	3551	f	1	\N	\N
600	LAS GARZAS	13	3574	f	1	\N	\N
601	LAS MERCEDES	13	3516	f	1	\N	\N
602	LAS PALMAS	13	3555	f	1	\N	\N
603	LAS SIETE provincia	13	3575	f	1	\N	\N
604	LAS TOSCAS	13	3586	f	1	\N	\N
605	LOS CLAROS	13	3551	f	1	\N	\N
606	LOS LAPACHOS	13	3575	f	1	\N	\N
607	LOS LAURELES	13	3567	f	1	\N	\N
608	LOS LEONES	13	3551	f	1	\N	\N
609	MALABRIGO	13	3572	f	1	\N	\N
610	MOCOVI	13	3581	f	1	\N	\N
611	MOUSSY	13	3561	f	1	\N	\N
612	NICANOR E MOLINAS	13	3563	f	1	\N	\N
613	OBRAJE INDIO MUERTO	13	3589	f	1	\N	\N
614	OBRAJE SAN JUAN	13	3589	f	1	\N	\N
615	PAUL GROUSSAC	13	3585	f	1	\N	\N
616	POTRERO GUASUNCHO	13	3589	f	1	\N	\N
617	PUERTO OCAMPO	13	3580	f	1	\N	\N
618	PUERTO PIRACUA	13	3516	f	1	\N	\N
619	PUERTO PIRACUACITO	13	3592	f	1	\N	\N
620	PUERTO RECONQUISTA	13	3567	f	1	\N	\N
621	RECONQUISTA	13	3560	f	1	\N	\N
622	DEST AERONAUTICO MILIT RECONQU	13	3567	f	1	\N	\N
623	SAN ALBERTO	13	3565	f	1	\N	\N
624	SAN ANTONIO DE OBLIGADO	13	3587	f	1	\N	\N
625	SAN ROQUE	13	3553	f	1	\N	\N
626	SAN VICENTE	13	3580	f	1	\N	\N
627	SANTA ANA	13	3575	f	1	\N	\N
628	TACUARENDI	13	3587	f	1	\N	\N
629	VICTOR MANUEL SEGUNDO	13	3563	f	1	\N	\N
630	VILLA ADELA	13	3581	f	1	\N	\N
631	VILLA ANA	13	3583	f	1	\N	\N
632	VILLA GUILLERMINA	13	3589	f	1	\N	\N
633	VILLA OCAMPO	13	3580	f	1	\N	\N
634	YAGUARETE	13	3586	f	1	\N	\N
635	ACEBAL	13	2109	f	1	\N	\N
636	AERO CLUB ROSARIO	13	2132	f	1	\N	\N
637	ALBARELLOS	13	2101	f	1	\N	\N
638	ALVAREZ	13	2107	f	1	\N	\N
639	ALVEAR	13	2126	f	1	\N	\N
640	ARMINDA	13	2119	f	1	\N	\N
641	ARROYO SECO	13	2128	f	1	\N	\N
642	BERNARD	13	2119	f	1	\N	\N
643	CAMINO MONTE FLORES	13	2126	f	1	\N	\N
644	CAMPO CALVO	13	2123	f	1	\N	\N
645	CARMEN DEL SAUCE	13	2109	f	1	\N	\N
646	COLONIA ESCRIBANO	13	2103	f	1	\N	\N
647	CORONEL AGUIRRE	13	2124	f	1	\N	\N
648	CORONEL BOGADO	13	2103	f	1	\N	\N
649	CORONEL DOMINGUEZ	13	2105	f	1	\N	\N
650	CRESTA	13	2126	f	1	\N	\N
651	EL CARAMELO	13	2105	f	1	\N	\N
652	ESTACION ERASTO	13	2119	f	1	\N	\N
653	ESTANCIA LA MARIA	13	2105	f	1	\N	\N
654	ESTANCIA SAN ANTONIO	13	2107	f	1	\N	\N
655	FIGHIERA	13	2126	f	1	\N	\N
656	FUNES	13	2132	f	1	\N	\N
657	GENERAL LAGOS	13	2126	f	1	\N	\N
658	GRANADERO B BARGAS	13	2132	f	1	\N	\N
659	GRANADERO BAIGORRIA	13	2152	f	1	\N	\N
660	IBARLUCEA	13	2142	f	1	\N	\N
661	LA CAROLINA	13	2105	f	1	\N	\N
662	LA CERAMICA Y CUYO	13	2000	f	1	\N	\N
663	LA LATA	13	2126	f	1	\N	\N
664	LICEO AERONAUTICO MILITAR	13	2132	f	1	\N	\N
665	LINKS	13	2132	f	1	\N	\N
666	LOS MUCHACHOS	13	2105	f	1	\N	\N
667	MONTE FLORES	13	2101	f	1	\N	\N
668	PAGANINI	13	2152	f	1	\N	\N
669	PEREYRA LUCENA	13	2105	f	1	\N	\N
670	PEREZ	13	2121	f	1	\N	\N
671	PUEBLO ESTHER	13	2126	f	1	\N	\N
672	PUEBLO MU	13	2119	f	1	\N	\N
673	SAN SEBASTIAN	13	2121	f	1	\N	\N
674	SOLDINI	13	2107	f	1	\N	\N
675	TALLERES	13	2121	f	1	\N	\N
676	URANGA	13	2105	f	1	\N	\N
677	22 DE MAYO	13	2124	f	1	\N	\N
678	VILLA AMELIA	13	2101	f	1	\N	\N
679	VILLA AMERICA	13	2121	f	1	\N	\N
680	VILLA GOBERNADOR GALVEZ	13	2124	f	1	\N	\N
681	VILLA LYLY TALLERES	13	2121	f	1	\N	\N
682	VILLA SAN DIEGO	13	2124	f	1	\N	\N
683	ZAMPONI	13	2105	f	1	\N	\N
684	ZAVALLA	13	2123	f	1	\N	\N
685	ARRUFO	13	2344	f	1	\N	\N
686	DHO	13	3070	f	1	\N	\N
687		13	3072	f	1	\N	\N
688	ALEJANDRA	13	3051	f	1	\N	\N
689	CAMPO COUBERT	13	3056	f	1	\N	\N
690	CA	13	3052	f	1	\N	\N
691	COLONIA DURAN	13	3553	f	1	\N	\N
692	COLONIA EL TOBA	13	3553	f	1	\N	\N
693	COLONIA FRANCESA	13	3005	f	1	\N	\N
694	COLONIA LA MORA	13	3045	f	1	\N	\N
695	COLONIA LA NICOLASA	13	3056	f	1	\N	\N
696	COLONIA MASCIAS	13	3001	f	1	\N	\N
697	COLONIA SAGER	13	3553	f	1	\N	\N
698	COLONIA TERESA	13	3005	f	1	\N	\N
699	EL PAJARO BLANCO	13	3051	f	1	\N	\N
700	LA BRAVA	13	3045	f	1	\N	\N
701	LA CATALINA	13	3572	f	1	\N	\N
702	LA LOMA	13	3555	f	1	\N	\N
703	LOS CARDENALES	13	3005	f	1	\N	\N
704	LOS CORRALITOS	13	3051	f	1	\N	\N
705	LOS CUERVOS	13	3555	f	1	\N	\N
706	LOS OSOS	13	3051	f	1	\N	\N
707	ROMANG	13	3555	f	1	\N	\N
708	SAN JAVIER	13	3005	f	1	\N	\N
709	CASALEGNO	13	2248	f	1	\N	\N
710	GALVEZ	13	2252	f	1	\N	\N
711	LAS BANDURRIAS	13	2148	f	1	\N	\N
712	SAN MARTIN DE TOURS	13	2255	f	1	\N	\N
713	ABIPONES	13	3042	f	1	\N	\N
714	ARRASCAETA	13	3046	f	1	\N	\N
715	AVICHUNCHO	13	3040	f	1	\N	\N
716	CACIQUE ARIACAIQUIN	13	3041	f	1	\N	\N
717	CAMPO BERRAZ	13	3046	f	1	\N	\N
718	CAYASTACITO	13	3038	f	1	\N	\N
719	ANGELONI	13	3048	f	1	\N	\N
720	COLONIA DOLORES	13	3045	f	1	\N	\N
721	COLONIA EL OCHENTA	13	3042	f	1	\N	\N
722	COLONIA LA BLANCA	13	3052	f	1	\N	\N
723	COLONIA LA PENCA	13	3045	f	1	\N	\N
724	COLONIA MANUEL MENCHACA	13	3046	f	1	\N	\N
725	COLONIA SILVA	13	3042	f	1	\N	\N
726	SOL DE MAYO	13	3048	f	1	\N	\N
727	COLONIA TRES REYES	13	3048	f	1	\N	\N
728	ESQUINA GRANDE	13	3040	f	1	\N	\N
729	ESTHER	13	3036	f	1	\N	\N
730	FIVES LILLE	13	3054	f	1	\N	\N
731	GOBERNADOR CRESPO	13	3044	f	1	\N	\N
732	GUARANIES	13	3054	f	1	\N	\N
733	KILOMETRO 95	13	3046	f	1	\N	\N
734	LA CAMILA	13	3054	f	1	\N	\N
735	LA CLORINDA	13	3021	f	1	\N	\N
736	LA CRIOLLA	13	3052	f	1	\N	\N
737	LA JULIA	13	3046	f	1	\N	\N
738	LA ROSA	13	3042	f	1	\N	\N
739	LA SEMENTERA	13	3038	f	1	\N	\N
740	LOS OLIVOS	13	3046	f	1	\N	\N
741	LOS SALADILLOS	13	3041	f	1	\N	\N
742	LUCIANO LEIVA	13	3048	f	1	\N	\N
743	MARCELINO ESCALADA	13	3042	f	1	\N	\N
744	MIGUEL ESCALADA	13	3046	f	1	\N	\N
745		13	3041	f	1	\N	\N
746	NARE	13	3046	f	1	\N	\N
747	NUEVA UKRANIA	13	3046	f	1	\N	\N
748	PAIKIN	13	3046	f	1	\N	\N
749	PEDRO GOMEZ CELLO	13	3054	f	1	\N	\N
750	SAN BERNARDO	13	3048	f	1	\N	\N
751	RAMAYON	13	3042	f	1	\N	\N
752	SAN JUSTO	13	3040	f	1	\N	\N
753	SAN MARTIN NORTE	13	3045	f	1	\N	\N
754	SOLEDAD	13	3025	f	1	\N	\N
755	SOUTOMAYOR	13	3025	f	1	\N	\N
756	VERA MUJICA	13	3040	f	1	\N	\N
757	VERA Y PINTADO	13	3054	f	1	\N	\N
758	VIDELA	13	3048	f	1	\N	\N
759	VILLA LASTENIA	13	3042	f	1	\N	\N
760	ALDAO	13	2214	f	1	\N	\N
761	ARSENAL DE GUERRA SAN LORENZO	13	2156	f	1	\N	\N
762	BARLETT	13	2175	f	1	\N	\N
763	BORGHI	13	2156	f	1	\N	\N
764	CAPITAN BERMUDEZ	13	2154	f	1	\N	\N
765	CARCARA	13	2138	f	1	\N	\N
766	CERANA	13	2202	f	1	\N	\N
767	COLONIA CLODOMIRA	13	2123	f	1	\N	\N
768	COLONIA EL CARMEN	13	2138	f	1	\N	\N
769	CORONEL ARNOLD	13	2123	f	1	\N	\N
770	CULLEN	13	2202	f	1	\N	\N
771	EL TRANSITO	13	2202	f	1	\N	\N
772	FABRICA MILITAR SAN LORENZO	13	2156	f	1	\N	\N
773	FRAY LUIS BELTRAN	13	2156	f	1	\N	\N
774	FUENTES	13	2123	f	1	\N	\N
775	GRANADEROS	13	2156	f	1	\N	\N
776	JESUS MARIA	13	2204	f	1	\N	\N
777	JUAN ORTIZ	13	2154	f	1	\N	\N
778	KILOMETRO 319	13	2154	f	1	\N	\N
779	LA SALADA	13	2142	f	1	\N	\N
780	LAS QUINTAS	13	2200	f	1	\N	\N
781	LUIS PALACIOS	13	2142	f	1	\N	\N
782	MAIZALES	13	2119	f	1	\N	\N
783	PINO DE SAN LORENZO	13	2200	f	1	\N	\N
784	PUEBLO KIRSTON	13	2202	f	1	\N	\N
785	PUERTO DE SAN LORENZO	13	2200	f	1	\N	\N
786	PUERTO GRAL SAN MARTIN	13	2202	f	1	\N	\N
787	PUJATO	13	2123	f	1	\N	\N
788	RICARDONE	13	2201	f	1	\N	\N
789	ROLDAN	13	2134	f	1	\N	\N
790	SAN GERONIMO	13	2136	f	1	\N	\N
791	SAN JERONIMO SUR	13	2136	f	1	\N	\N
792	SAN LORENZO	13	2200	f	1	\N	\N
793	SEMINO	13	2138	f	1	\N	\N
794	TIMBUES	13	2204	f	1	\N	\N
795	TTE HIPOLITO BOUCHARD	13	2156	f	1	\N	\N
796	VICENTE ECHEVARRIA	13	2142	f	1	\N	\N
797	VILLA CASSINI	13	2154	f	1	\N	\N
798	VILLA GARIBALDI	13	2156	f	1	\N	\N
799	VILLA MARGARITA	13	2156	f	1	\N	\N
800	VILLA MUGUETA	13	2175	f	1	\N	\N
801	VILLA PORUCCI	13	2123	f	1	\N	\N
802	AVENA	13	2449	f	1	\N	\N
803	BARRIO BELGRANO ORTIZ	13	2440	f	1	\N	\N
804	CAMPO CASTRO	13	2148	f	1	\N	\N
805	CAMPO FAGGIANO	13	2440	f	1	\N	\N
806	CA	13	2454	f	1	\N	\N
807	CARLOS PELLEGRINI	13	2453	f	1	\N	\N
808	CASAS	13	2148	f	1	\N	\N
809	COLONIA BELGRANO	13	2257	f	1	\N	\N
810	CASTELAR	13	2401	f	1	\N	\N
811	COLONIA LA YERBA	13	2451	f	1	\N	\N
812	COLONIA SAN FRANCISCO	13	2527	f	1	\N	\N
813	COLONIA SANTA ANITA	13	2451	f	1	\N	\N
814	CRISPI	13	2441	f	1	\N	\N
815	EL TREBOL	13	2535	f	1	\N	\N
816	ESMERALDITA	13	2401	f	1	\N	\N
817	GRANADERO BRASILIO BUSTOS	13	2257	f	1	\N	\N
818	KILOMETRO 443	13	2454	f	1	\N	\N
819	KILOMETRO 465	13	2456	f	1	\N	\N
820	LANDETA	13	2531	f	1	\N	\N
821	LAS PETACAS	13	2451	f	1	\N	\N
822	LOS CARDOS	13	2533	f	1	\N	\N
823	MARIA SUSANA	13	2527	f	1	\N	\N
824	PIAMONTE	13	2529	f	1	\N	\N
825	SAN JORGE	13	2451	f	1	\N	\N
826	SAN JOSE FRONTERA	13	2401	f	1	\N	\N
827	SAN MARTIN DE LAS ESCOBAS	13	2449	f	1	\N	\N
828	SASTRE	13	2440	f	1	\N	\N
829	TAIS	13	2535	f	1	\N	\N
830	TRAILL	13	2456	f	1	\N	\N
831	WILDERMUTH	13	2257	f	1	\N	\N
832	CALCHAQUI	13	3050	f	1	\N	\N
833	CAMPO MONTE LA VIRUELA	13	3551	f	1	\N	\N
834	CA	13	3551	f	1	\N	\N
835	CARAGUATAY	13	3557	f	1	\N	\N
836	COLMENA	13	3551	f	1	\N	\N
837	COLONIA LA MARIA	13	3056	f	1	\N	\N
838	COLONIA LA NEGRA	13	3054	f	1	\N	\N
839	DESVIO KILOMETRO 282	13	3551	f	1	\N	\N
840	EL DIECISIETE	13	3553	f	1	\N	\N
841	EL TAJAMAR	13	3565	f	1	\N	\N
842	ESPIN	13	3056	f	1	\N	\N
843	ESTANCIA LAS GAMAS	13	3057	f	1	\N	\N
844	ESTANCIA LOS PALMARES	13	3057	f	1	\N	\N
845	ESTANCIA PAVENHAN	13	3057	f	1	\N	\N
846	FORTIN CHILCAS	13	3553	f	1	\N	\N
847	FORTIN OLMOS	13	3553	f	1	\N	\N
848	GARABATO	13	3551	f	1	\N	\N
849	GUAYCURU	13	3551	f	1	\N	\N
850	INTIYACO	13	3551	f	1	\N	\N
851	KILOMETRO 213	13	3050	f	1	\N	\N
852	KILOMETRO 302	13	3551	f	1	\N	\N
853	KILOMETRO 49	13	3589	f	1	\N	\N
854	KILOMETRO 54	13	3589	f	1	\N	\N
855	LA CIGUE	13	3057	f	1	\N	\N
856	LA GALLARETA	13	3057	f	1	\N	\N
857	LA GUAMPITA	13	3056	f	1	\N	\N
858	LA HOSCA	13	3050	f	1	\N	\N
859	LA ORIENTAL	13	3054	f	1	\N	\N
860	LA SARNOSA	13	3057	f	1	\N	\N
861	LOS AMORES	13	3551	f	1	\N	\N
862	LOS GALPONES	13	3050	f	1	\N	\N
863	LOS PALMARES	13	3057	f	1	\N	\N
864	LOS TABANOS DESVIO KM 366	13	3551	f	1	\N	\N
865	MARGARITA	13	3056	f	1	\N	\N
866		13	3553	f	1	\N	\N
867	OGILVIE	13	3551	f	1	\N	\N
868	PARAJE 29	13	3553	f	1	\N	\N
869	PARAJE TRAGNAGHI	13	3551	f	1	\N	\N
870	PAVENHAN	13	3057	f	1	\N	\N
871	POZO DE LOS INDIOS	13	3551	f	1	\N	\N
872	SANTA FELICIA	13	3551	f	1	\N	\N
873	SANTA LUCIA	13	3553	f	1	\N	\N
874	TARTAGAL	13	3565	f	1	\N	\N
875	TOBA	13	3551	f	1	\N	\N
876	VELAZQUEZ	13	3550	f	1	\N	\N
877	VERA	13	3550	f	1	\N	\N
878	AVELLANEDA	2	1870	f	1	\N	\N
879	CRUCESITA	2	1870	f	1	\N	\N
880	DOCK SUD	2	1871	f	1	\N	\N
881	SARANDI	2	1872	f	1	\N	\N
882	VILLA DOMINICO	2	1874	f	1	\N	\N
883	WILDE	2	1875	f	1	\N	\N
884	25 DE MAYO	2	6660	f	1	\N	\N
885	AGUSTIN MOSCONI	2	6667	f	1	\N	\N
886	ARAUJO	2	6643	f	1	\N	\N
887	BLAS DURA	2	6661	f	1	\N	\N
888	COLONIA INCHAUSTI	2	6667	f	1	\N	\N
889	DEL VALLE	2	6509	f	1	\N	\N
890	DESVIO GARBARINI	2	6509	f	1	\N	\N
891	ERNESTINA	2	6665	f	1	\N	\N
892	ESCUELA AGRICOLA SALESIANA	2	6509	f	1	\N	\N
893	GOBERNADOR UGARTE	2	6621	f	1	\N	\N
894	HUETEL	2	6511	f	1	\N	\N
895	ISLAS	2	6667	f	1	\N	\N
896	JUAN VELA	2	6663	f	1	\N	\N
897	LA GLORIA	2	6665	f	1	\N	\N
898	LA RABIA	2	6667	f	1	\N	\N
899	LA RUBIA	2	6667	f	1	\N	\N
900	LA TRIBU	2	6660	f	1	\N	\N
901	LAGUNA LAS MULITAS	2	6660	f	1	\N	\N
902	LUCAS MONTEVERDE	2	6661	f	1	\N	\N
903	MAMAGUITA	2	6661	f	1	\N	\N
904	MARTIN BERRAONDO	2	6667	f	1	\N	\N
905	NORBERTO DE LA RIESTRA	2	6663	f	1	\N	\N
906	ORTIZ DE ROSAS	2	6660	f	1	\N	\N
907	PEDERNALES	2	6665	f	1	\N	\N
908	PUEBLITOS	2	6661	f	1	\N	\N
909	SAN ENRIQUE	2	6661	f	1	\N	\N
910	SAN JOSE	2	6665	f	1	\N	\N
911	SANTIAGO GARBARINI	2	6660	f	1	\N	\N
912	VALDEZ	2	6667	f	1	\N	\N
913	12 DE OCTUBRE	2	6501	f	1	\N	\N
914	9 DE JULIO	2	6500	f	1	\N	\N
915	ALFREDO DEMARCHI	2	6533	f	1	\N	\N
916	AMALIA	2	6516	f	1	\N	\N
917	BACACAY	2	6516	f	1	\N	\N
918	BARRIO JULIO DE VEDIA	2	6500	f	1	\N	\N
919	CAMBACERES	2	6516	f	1	\N	\N
920	CARLOS MARIA NAON	2	6515	f	1	\N	\N
921	COLONIA LAS YESCAS	2	6513	f	1	\N	\N
922	CORBETT	2	6507	f	1	\N	\N
923	DENNEHY	2	6516	f	1	\N	\N
924	DESVIO KILOMETRO 234	2	6503	f	1	\N	\N
925	DUDIGNAC	2	6505	f	1	\N	\N
926	EL JABALI	2	6531	f	1	\N	\N
927	EL TEJAR	2	6515	f	1	\N	\N
928	ESTACION PROVINCIAL	2	6501	f	1	\N	\N
929	FAUZON	2	6500	f	1	\N	\N
930	FRENCH	2	6516	f	1	\N	\N
931	GALO LLORENTE	2	6513	f	1	\N	\N
932	GERENTE CILLEY	2	6507	f	1	\N	\N
933	INGENIERO DE MADRID	2	6651	f	1	\N	\N
934	LA ADELA	2	6533	f	1	\N	\N
935	LA AURORA	2	6513	f	1	\N	\N
936	LA NI	2	6513	f	1	\N	\N
937	LA YESCA	2	6513	f	1	\N	\N
938	LAGUNA DEL CURA	2	6501	f	1	\N	\N
939	LAS NEGRAS	2	6507	f	1	\N	\N
940	LAS ROSAS	2	6533	f	1	\N	\N
941	MOREA	2	6507	f	1	\N	\N
942	MULCAHY	2	6501	f	1	\N	\N
943	NORUMBEGA	2	6501	f	1	\N	\N
944	PATRICIOS	2	6503	f	1	\N	\N
945	QUIROGA	2	6533	f	1	\N	\N
946	RAMON J NEILD	2	6533	f	1	\N	\N
947	REGINALDO J NEILD	2	6533	f	1	\N	\N
948	SAN JUAN	2	6500	f	1	\N	\N
949	SANTOS UNZUE	2	6507	f	1	\N	\N
950	TROPEZON	2	6501	f	1	\N	\N
951	VILLA DIAMANTINA	2	6500	f	1	\N	\N
952	ADOLFO ALSINA	2	6430	f	1	\N	\N
953	ARANO	2	6443	f	1	\N	\N
954	ARTURO VATTEONE	2	6433	f	1	\N	\N
955	AVESTRUZ	2	8183	f	1	\N	\N
956	CAMPO DEL NORTE AMERICANO	2	8185	f	1	\N	\N
957	CAMPO LA ZULEMA	2	8185	f	1	\N	\N
958	CAMPO LOS AROMOS	2	8185	f	1	\N	\N
959	CAMPO SAN JUAN	2	8185	f	1	\N	\N
960	CA	2	8183	f	1	\N	\N
961	CANONIGO GORRITI	2	8185	f	1	\N	\N
962	CARHUE	2	6430	f	1	\N	\N
963	CHAPI TALO	2	6341	f	1	\N	\N
964	COLONIA BARON HIRSCH	2	6441	f	1	\N	\N
965	COLONIA LA ESTRELLA	2	8185	f	1	\N	\N
966	COLONIA LAPIN	2	8185	f	1	\N	\N
967	COLONIA LEVEN	2	8185	f	1	\N	\N
968	COLONIA MURATURE	2	6341	f	1	\N	\N
969	COLONIA NAVIERA	2	6341	f	1	\N	\N
970	COLONIA PHILLIPSON N 1	2	8185	f	1	\N	\N
971	COLONIA SANTA MARIANA	2	8185	f	1	\N	\N
972	DELFIN HUERGO	2	8185	f	1	\N	\N
973	EL PARQUE	2	6341	f	1	\N	\N
974	EPUMER	2	6443	f	1	\N	\N
975	ESTACION LAGO EPECUEN	2	6431	f	1	\N	\N
976	ESTEBAN A GASCON	2	8185	f	1	\N	\N
977	FATRALO	2	6430	f	1	\N	\N
978	FRANCISCO MURATURE	2	6341	f	1	\N	\N
979	JUAN V CILLEY	2	6430	f	1	\N	\N
980	LA FLORIDA	2	8185	f	1	\N	\N
981	LA PALA	2	6341	f	1	\N	\N
982	LAGO EPECUEN	2	6431	f	1	\N	\N
983	LEUBUCO	2	6338	f	1	\N	\N
984	LOS GAUCHOS	2	6343	f	1	\N	\N
985	MALABIA	2	6443	f	1	\N	\N
986	MAZA	2	6343	f	1	\N	\N
987	MONTE FIORE	2	8185	f	1	\N	\N
988	POCITO	2	6430	f	1	\N	\N
989	RIVERA	2	6441	f	1	\N	\N
990	SAN ANTONIO	2	8185	f	1	\N	\N
991	SAN MIGUEL ARCANGEL	2	8185	f	1	\N	\N
992	THAMES	2	6343	f	1	\N	\N
993	TRES LAGUNAS	2	6443	f	1	\N	\N
994	VILLA CASTELAR EST ERIZE	2	6430	f	1	\N	\N
995	VILLA MARGARITA	2	8185	f	1	\N	\N
996	VILLA MAZA	2	6343	f	1	\N	\N
997	VILLA SAURI	2	6430	f	1	\N	\N
998	YUTUYACO	2	6443	f	1	\N	\N
999	ADOLFO GONZALES CHAVES	2	7513	f	1	\N	\N
1000	ALZAGA	2	7021	f	1	\N	\N
1001	DE LA GARMA	2	7515	f	1	\N	\N
1002	JUAN E BARRA	2	7517	f	1	\N	\N
1003	PEDRO LASALLE	2	7515	f	1	\N	\N
1004	VASQUEZ	2	7519	f	1	\N	\N
1005	ALBERTI	2	6634	f	1	\N	\N
1006	ANDRES VACCAREZZA	2	6634	f	1	\N	\N
1007	BAUDRIX	2	6643	f	1	\N	\N
1008	COLONIA PALANTELEN	2	6643	f	1	\N	\N
1009	COLONIA ZAMBUNGO	2	6628	f	1	\N	\N
1010	CORONEL MON	2	6628	f	1	\N	\N
1011	CORONEL SEGUI	2	6628	f	1	\N	\N
1012	EMITA	2	6634	f	1	\N	\N
1013	GRISOLIA	2	6627	f	1	\N	\N
1014	LARREA	2	6634	f	1	\N	\N
1015	PALANTELEN	2	6434	f	1	\N	\N
1016	PLA	2	6634	f	1	\N	\N
1017	PRESIDENTE QUINTANA	2	6621	f	1	\N	\N
1018	SAN JOSE	2	6643	f	1	\N	\N
1019	VILLA MARIA	2	6628	f	1	\N	\N
1020	VILLA ORTIZ	2	6628	f	1	\N	\N
1021	BALNEARIO ATLANTIDA	2	7607	f	1	\N	\N
1022	BALNEARIO CAMET NORTE	2	7607	f	1	\N	\N
1023	BALNEARIO FRENTE MAR	2	7607	f	1	\N	\N
1024	BALNEARIO LA BALIZA	2	7607	f	1	\N	\N
1025	BALNEARIO LA CALETA	2	7609	f	1	\N	\N
1026	BALNEARIO MAR DE COBO	2	7609	f	1	\N	\N
1027	BALNEARIO PLAYA DORADA	2	7607	f	1	\N	\N
1028	BARRIO OESTE	2	7607	f	1	\N	\N
1029	BARRIO PARQUE BRISTOL	2	7607	f	1	\N	\N
1030	COMANDANTE NICANOR OTAMENDI	2	7603	f	1	\N	\N
1031	DIONISIA	2	7603	f	1	\N	\N
1032	EL CENTINELA	2	7607	f	1	\N	\N
1033	EL MARQUESADO	2	7607	f	1	\N	\N
1034	EL PITO	2	7607	f	1	\N	\N
1035	GENERAL ALVARADO	2	7607	f	1	\N	\N
1036	LA BALLENERA	2	7605	f	1	\N	\N
1037	LA COLMENA	2	7603	f	1	\N	\N
1038	LA ELMA	2	7603	f	1	\N	\N
1039	LA LUCIA	2	7603	f	1	\N	\N
1040	LA MADRECITA	2	7603	f	1	\N	\N
1041	LA REFORMA	2	7603	f	1	\N	\N
1042	LAS LOMAS	2	7603	f	1	\N	\N
1043	LAS PIEDRITAS	2	7605	f	1	\N	\N
1044	LOS PATOS	2	7603	f	1	\N	\N
1045	MAR DEL SUD	2	7607	f	1	\N	\N
1046	MECHONGUE	2	7605	f	1	\N	\N
1047	MIRAMAR	2	7607	t	1	\N	\N
1048	PLA Y RAGNONI	2	7607	f	1	\N	\N
1049	SAN CORNELIO	2	7603	f	1	\N	\N
1050	SAN EDUARDO DEL MAR	2	7607	f	1	\N	\N
1051	SAN FELIPE	2	7603	f	1	\N	\N
1052	SAN JOSE DE OTAMENDI	2	7601	f	1	\N	\N
1053	SANTA IRENE	2	7607	f	1	\N	\N
1054	VILLA COPACABANA	2	7607	f	1	\N	\N
1055	YRAIZOS	2	7605	f	1	\N	\N
1056	EL CHUMBIAO	2	7263	f	1	\N	\N
1057	EL PARCHE	2	7263	f	1	\N	\N
1058	EMMA	2	7263	f	1	\N	\N
1059	GENERAL ALVEAR	2	7263	f	1	\N	\N
1060	HARAS R DE LA PARVA	2	7263	f	1	\N	\N
1061	JOSE M MICHEO	2	7263	f	1	\N	\N
1062	LA PAMPA	2	7263	f	1	\N	\N
1063	LOS CUATRO CAMINOS	2	7263	f	1	\N	\N
1064	SANTA ISABEL	2	6550	f	1	\N	\N
1065	FLORENTINO AMEGHINO	2	6064	f	1	\N	\N
1066	BLAQUIER	2	6065	f	1	\N	\N
1067	EDUARDO COSTA	2	6064	f	1	\N	\N
1068	NUEVA SUIZA	2	6077	f	1	\N	\N
1069	PORVENIR	2	6063	f	1	\N	\N
1070	PI	2	1870	f	1	\N	\N
1071	AYACUCHO	2	7150	f	1	\N	\N
1072	CANGALLO	2	7153	f	1	\N	\N
1073	FAIR	2	7153	f	1	\N	\N
1074	LA CONSTANCIA	2	7153	f	1	\N	\N
1075	LANGUEYU	2	7151	f	1	\N	\N
1076	LAS SULTANAS	2	7151	f	1	\N	\N
1077	SAN IGNACIO	2	7151	f	1	\N	\N
1078	SAN LAUREANO	2	7150	f	1	\N	\N
1079	SOLANET	2	7151	f	1	\N	\N
1080	UDAQUIOLA	2	7151	f	1	\N	\N
1081	16 DE JULIO	2	7313	f	1	\N	\N
1082	ARROYO LOS HUESOS	2	7301	f	1	\N	\N
1083	ANTONIO DE LOS HEROS	2	7305	f	1	\N	\N
1084	ARIEL	2	7301	f	1	\N	\N
1085	AZUL	2	7300	f	1	\N	\N
1086	BASE NAVAL AZOPARDO	2	7301	f	1	\N	\N
1087	BERNARDO VERA Y PINTADO	2	7313	f	1	\N	\N
1088	CACHARI	2	7214	f	1	\N	\N
1089	CAMINERA AZUL	2	7300	f	1	\N	\N
1090	CAMPODONICO	2	7305	f	1	\N	\N
1091	CERRO AGUILA	2	7403	f	1	\N	\N
1092	CHILLAR	2	7311	f	1	\N	\N
1093	COVELLO	2	7305	f	1	\N	\N
1094	ESTACION LAZZARINO	2	7300	f	1	\N	\N
1095	FORTIN IRENE	2	7316	f	1	\N	\N
1096	FRANCISCO J MEEKS	2	7301	f	1	\N	\N
1097	KILOMETRO 433	2	7313	f	1	\N	\N
1098	LA CHUMBEADA	2	7316	f	1	\N	\N
1099	LA COLORADA	2	7300	f	1	\N	\N
1100	LA MANTEQUERIA	2	7300	f	1	\N	\N
1101	LA PROTEGIDA	2	7311	f	1	\N	\N
1102	LAGUNA MEDINA	2	7214	f	1	\N	\N
1103	LAS CORTADERAS	2	7300	f	1	\N	\N
1104	LAS NIEVES	2	7316	f	1	\N	\N
1105	LAZZARINO	2	7300	f	1	\N	\N
1106	MARTIN FIERRO	2	7311	f	1	\N	\N
1107	MIRAMONTE	2	7214	f	1	\N	\N
1108	NIEVES	2	7316	f	1	\N	\N
1109	PABLO ACOSTA	2	7301	f	1	\N	\N
1110	PARISH	2	7316	f	1	\N	\N
1111	SAN GERVACIO	2	7305	f	1	\N	\N
1112	SAN RAMON DE ANCHORENA	2	7311	f	1	\N	\N
1113	SHAW	2	7316	f	1	\N	\N
1114	VA	2	7301	f	1	\N	\N
1115	VICENTE PEREDA	2	7300	f	1	\N	\N
1116	ADELA CORTI	2	8000	f	1	\N	\N
1117	AGUARA	2	8105	f	1	\N	\N
1118	ALFEREZ SAN MARTIN	2	8117	f	1	\N	\N
1119	CABILDO	2	8118	f	1	\N	\N
1120	GRAL DANIEL CERRI	2	8105	f	1	\N	\N
1121	CHOIQUE	2	8000	f	1	\N	\N
1122	COCHRANE	2	8118	f	1	\N	\N
1123	CORTI	2	8118	f	1	\N	\N
1124	ESPORA	2	8107	f	1	\N	\N
1125	GARRO	2	8103	f	1	\N	\N
1126	GRUMBEIN	2	8101	f	1	\N	\N
1127	KILOMETRO 11	2	8101	f	1	\N	\N
1128	KILOMETRO 652	2	8109	f	1	\N	\N
1129	KILOMETRO 666	2	8105	f	1	\N	\N
1130	KILOMETRO 9 SUD	2	8101	f	1	\N	\N
1131	LA VITICOLA	2	8122	f	1	\N	\N
1132	PUERTO GALVAN	2	8000	f	1	\N	\N
1133	SAUCE CHICO	2	8105	f	1	\N	\N
1134	SPURR	2	8103	f	1	\N	\N
1135	VENANCIO	2	8117	f	1	\N	\N
1136	VILLA BUENOS AIRES	2	8000	f	1	\N	\N
1137	VILLA CERRITO	2	8000	f	1	\N	\N
1138	VILLA DOMINGO PRONSATO	2	8000	f	1	\N	\N
1139	VILLA FLORESTA	2	8000	f	1	\N	\N
1140	VILLA HARDING GREEN	2	8101	f	1	\N	\N
1141	VILLA HERMINIA	2	8101	f	1	\N	\N
1142	VILLA ITALIA	2	8000	f	1	\N	\N
1143	VILLA LIBRE	2	8000	f	1	\N	\N
1144	VILLA LORETO	2	8000	f	1	\N	\N
1145	VILLA MITRE	2	8000	f	1	\N	\N
1146	VILLA NOCITO	2	8000	f	1	\N	\N
1147	VILLA OBRERA	2	8000	f	1	\N	\N
1148	VILLA OLGA GRUMBEIN	2	8000	f	1	\N	\N
1149	VILLA ROSAS	2	8103	f	1	\N	\N
1150	VILLA SANCHEZ ELIA	2	8000	f	1	\N	\N
1151	VILLA SERRA	2	8103	f	1	\N	\N
1152	BALCARCE	2	7620	f	1	\N	\N
1153	BOSCH	2	7620	f	1	\N	\N
1154	CAMINERA NAPALEOFU	2	7007	f	1	\N	\N
1155	CAMPO LA PLATA	2	7623	f	1	\N	\N
1156	CAMPO LEITE	2	7623	f	1	\N	\N
1157	EL HERVIDERO	2	7007	f	1	\N	\N
1158	EL JUNCO	2	7620	f	1	\N	\N
1159	EL VERANO	2	7620	f	1	\N	\N
1160	EL VOLANTE	2	7620	f	1	\N	\N
1161	HARAS OJO DEL AGUA	2	7620	f	1	\N	\N
1162	LA BRAVA	2	7620	f	1	\N	\N
1163	LA ESPERANZA	2	7007	f	1	\N	\N
1164	LA PARA	2	7620	f	1	\N	\N
1165	LA SARA	2	7621	f	1	\N	\N
1166	LAGUNA BRAVA	2	7620	f	1	\N	\N
1167	LAS SUIZAS	2	7007	f	1	\N	\N
1168	LOS CARDOS	2	7620	f	1	\N	\N
1169	LOS PINOS	2	7623	f	1	\N	\N
1170	NAPALEOFU	2	7007	f	1	\N	\N
1171	RAMOS OTERO	2	7621	f	1	\N	\N
1172	RINCON DE BAUDRIX	2	7621	f	1	\N	\N
1173	SAN AGUSTIN	2	7623	f	1	\N	\N
1174	SAN SIMON	2	7621	f	1	\N	\N
1175	ALSINA	2	2938	f	1	\N	\N
1176	BARADERO	2	2942	f	1	\N	\N
1177	EL SILENCIO	2	2752	f	1	\N	\N
1178	ESTACION BARADERO	2	2942	f	1	\N	\N
1179	ESTANCIA SANTA CATALINA	2	2761	f	1	\N	\N
1180	IRENEO PORTELA	2	2943	f	1	\N	\N
1181	ISLA LOS LAURELES	2	2931	f	1	\N	\N
1182	PANAME	2	2931	f	1	\N	\N
1183	SANTA COLOMA	2	2761	f	1	\N	\N
1184	ALMACEN LA COLINA	2	2740	f	1	\N	\N
1185	ARRECIFES	2	2740	f	1	\N	\N
1186	CAMPO CRISOL	2	2754	f	1	\N	\N
1187	CA	2	2740	f	1	\N	\N
1188	EL NACIONAL	2	2740	f	1	\N	\N
1189	LA DELIA	2	2740	f	1	\N	\N
1190	LA NELIDA	2	2740	f	1	\N	\N
1191	PUENTE CA	2	2740	f	1	\N	\N
1192	TODD	2	2754	f	1	\N	\N
1193	VILLA SANGUINETTI	2	2740	f	1	\N	\N
1194	VI	2	2754	f	1	\N	\N
1195	BARKER	2	7005	f	1	\N	\N
1196	VILLA JUAREZ	2	7020	f	1	\N	\N
1197	BENITO JUAREZ	2	7020	f	1	\N	\N
1198	CAMINERA JUAREZ	2	7020	f	1	\N	\N
1199	CHAPAR	2	7020	f	1	\N	\N
1200	CORONEL RODOLFO BUNGE	2	7313	f	1	\N	\N
1201	EL LUCHADOR	2	7313	f	1	\N	\N
1202	ESTANCIA CHAPAR	2	7020	f	1	\N	\N
1203	HARAS EL CISNE	2	7020	f	1	\N	\N
1204	KILOMETRO 404	2	7005	f	1	\N	\N
1205	LA CALERA	2	7020	f	1	\N	\N
1206	LA NUTRIA	2	7313	f	1	\N	\N
1207	LOPEZ	2	7021	f	1	\N	\N
1208	MARIANO ROLDAN	2	7517	f	1	\N	\N
1209	MOLINO GALILEO	2	7020	f	1	\N	\N
1210	MONTE CRESPO	2	7020	f	1	\N	\N
1211	PACHAN	2	7020	f	1	\N	\N
1212	PARQUE MU	2	7020	f	1	\N	\N
1213	RICARDO GAVI	2	7313	f	1	\N	\N
1214	TEDIN URIBURU	2	7021	f	1	\N	\N
1215	VILLA CACIQUE	2	7005	f	1	\N	\N
1216	ARROYO DEL PESCADO	2	1923	f	1	\N	\N
1217	ARROYO LA MAZA	2	1923	f	1	\N	\N
1218	BERISSO	2	1923	f	1	\N	\N
1219	FRIGORIFICO ARMOUR	2	1923	f	1	\N	\N
1220	ISLA PAULINO	2	1929	f	1	\N	\N
1221	LA BALANDRA	2	1923	f	1	\N	\N
1222	LOS TALAS	2	1923	f	1	\N	\N
1223	PALO BLANCO	2	1923	f	1	\N	\N
1224	BOLIVAR	2	6550	f	1	\N	\N
1225	EL PORVENIR	2	6550	f	1	\N	\N
1226	HALE	2	6511	f	1	\N	\N
1227	JUAN F IBARRA	2	6551	f	1	\N	\N
1228	LA PERLA	2	6550	f	1	\N	\N
1229	LA TORRECITA	2	6553	f	1	\N	\N
1230	PARAJE MIRAMAR	2	6550	f	1	\N	\N
1231	NUEVA ESPA	2	6553	f	1	\N	\N
1232	PAULA	2	6557	f	1	\N	\N
1233	PIROVANO	2	6551	f	1	\N	\N
1234	MARIANO UNZUE	2	6551	f	1	\N	\N
1235	URDAMPILLETA	2	6553	f	1	\N	\N
1236	VALLIMANCA	2	6557	f	1	\N	\N
1237	VILLA LYNCH PUEYRREDON	2	6553	f	1	\N	\N
1238	VILLA SANZ	2	6511	f	1	\N	\N
1239	ASAMBLEA	2	6640	f	1	\N	\N
1240	BRAGADO	2	6640	f	1	\N	\N
1241	COLONIA SAN EDUARDO	2	6646	f	1	\N	\N
1242	COMODORO PY	2	6641	f	1	\N	\N
1243	GENERAL O BRIEN	2	6646	f	1	\N	\N
1244	IRALA	2	6013	f	1	\N	\N
1245	LA LIMPIA	2	6645	f	1	\N	\N
1246	LA MARIA	2	6640	f	1	\N	\N
1247	MAXIMO FERNANDEZ	2	6645	f	1	\N	\N
1248	MECHA	2	6648	f	1	\N	\N
1249	MECHITA	2	6648	f	1	\N	\N
1250	OLASCOAGA	2	6652	f	1	\N	\N
1251	WARNES	2	6646	f	1	\N	\N
1252	ALTAMIRANO	2	1986	f	1	\N	\N
1253	BARRIO LA DOLLY	2	1980	f	1	\N	\N
1254	BARRIO LAS MANDARINAS	2	1980	f	1	\N	\N
1255	CAMINERA SAMBOROMBON	2	7130	f	1	\N	\N
1256	CAMPO LOPE SECO	2	1980	f	1	\N	\N
1257	CORONEL BRANDSEN	2	1980	f	1	\N	\N
1258	DESVIO KILOMETRO 55	2	1981	f	1	\N	\N
1259	DOYHENARD	2	1980	f	1	\N	\N
1260	GOBERNADOR OBLIGADO	2	1981	f	1	\N	\N
1261	GOMEZ	2	1983	f	1	\N	\N
1262	GOMEZ DE LA VEGA	2	1983	f	1	\N	\N
1263	JEPPENER	2	1986	f	1	\N	\N
1264	KILOMETRO 44	2	1980	f	1	\N	\N
1265	KILOMETRO 58	2	1981	f	1	\N	\N
1266	KILOMETRO 82	2	1980	f	1	\N	\N
1267	LA POSADA	2	1980	f	1	\N	\N
1268	OLIDEN	2	1981	f	1	\N	\N
1269	SAMBOROMBON	2	1980	f	1	\N	\N
1270	ARROYO ALELI	2	2805	f	1	\N	\N
1271	ARROYO CARABELITAS	2	2805	f	1	\N	\N
1272	ARROYO EL AHOGADO	2	2805	f	1	\N	\N
1273	ARROYO LAS CRUCES	2	2805	f	1	\N	\N
1274	ARROYO LAS ROSAS	2	2805	f	1	\N	\N
1275	ARROYO LOS TIGRES	2	2805	f	1	\N	\N
1276	ARROYO 	2	2805	f	1	\N	\N
1277	ARROYO PESQUERIA	2	2805	f	1	\N	\N
1278	ARROYO TAJIBER	2	2805	f	1	\N	\N
1279	ARROYO ZANJON	2	2805	f	1	\N	\N
1280	BLONDEAU	2	2805	f	1	\N	\N
1281	CAMPANA	2	2804	f	1	\N	\N
1282	CANAL N ALEM 1A SEC	2	2805	f	1	\N	\N
1283	CANAL N ALEM 2A SEC	2	2805	f	1	\N	\N
1284	EL FENIX	2	2804	f	1	\N	\N
1285	KILOMETRO 88	2	2804	f	1	\N	\N
1286	LA HORQUETA	2	2805	f	1	\N	\N
1287	OTAMENDI	2	2802	f	1	\N	\N
1288	LOMAS DEL RIO LUJAN	2	2802	f	1	\N	\N
1289	ALEJANDRO PETION	2	1808	f	1	\N	\N
1290	BARRIO 1 DE MAYO	2	1814	f	1	\N	\N
1291	CA	2	1814	f	1	\N	\N
1292	COLONIA SANTA ROSA	2	1816	f	1	\N	\N
1293	ESCUELA AGRICOLA DON BOSCO	2	1815	f	1	\N	\N
1294	FRANCISCO CASAL	2	1808	f	1	\N	\N
1295	GOBERNADOR UDAONDO	2	7221	f	1	\N	\N
1296	INDIA MUERTA	2	7114	f	1	\N	\N
1297	KILOMETRO 59	2	1814	f	1	\N	\N
1298	KILOMETRO 88	2	7221	f	1	\N	\N
1299	LA COSTA	2	1814	f	1	\N	\N
1300	LA GARITA	2	1814	f	1	\N	\N
1301	LA NORIA	2	1814	f	1	\N	\N
1302	LOS AROMOS	2	1816	f	1	\N	\N
1303	MAXIMO PAZ	2	1812	f	1	\N	\N
1304	PALMITAS	2	7221	f	1	\N	\N
1305	RUTA 205 KILOMETRO 57	2	1816	f	1	\N	\N
1306	RUTA 3 KILOMETRO 75 700	2	1816	f	1	\N	\N
1307	SANTA ROSA	2	1739	f	1	\N	\N
1308	URIBELARREA	2	1815	f	1	\N	\N
1309	VICENTE CASARES	2	1808	f	1	\N	\N
1310	VILLA ADRIANA	2	1816	f	1	\N	\N
1311	ALMACEN EL DESCANSO	2	2752	f	1	\N	\N
1312	ARROYO DE LUNA	2	2752	f	1	\N	\N
1313	CAMPO LA ELISA	2	2752	f	1	\N	\N
1314	CAPITAN SARMIENTO	2	2752	f	1	\N	\N
1315	COLEGIO SAN PABLO	2	2752	f	1	\N	\N
1316	LA LUISA	2	2752	f	1	\N	\N
1317	ALGARROBO	2	6531	f	1	\N	\N
1318	BELLOCQ	2	6535	f	1	\N	\N
1319	CADRET	2	6535	f	1	\N	\N
1320	EL CAMOATI	2	6537	f	1	\N	\N
1321	CARLOS CASARES	2	6530	f	1	\N	\N
1322	CENTENARIO	2	6535	f	1	\N	\N
1323	COLONIA LA ESPERANZA	2	6531	f	1	\N	\N
1324	COLONIA MAURICIO	2	6531	f	1	\N	\N
1325	COLONIA SANTA MARIA	2	6535	f	1	\N	\N
1326	EL CARPINCHO	2	6537	f	1	\N	\N
1327	ESTANCIA SAN CLAUDIO	2	6537	f	1	\N	\N
1328	GOBERNADOR ARIAS	2	6531	f	1	\N	\N
1329	HORTENSIA	2	6537	f	1	\N	\N
1330	LA DORITA	2	6538	f	1	\N	\N
1331	LA SOFIA	2	6535	f	1	\N	\N
1332	MAURICIO HIRSCH	2	6531	f	1	\N	\N
1333	MOCTEZUMA	2	6531	f	1	\N	\N
1334	ODORQUI	2	6537	f	1	\N	\N
1335	SAN JUAN DE NELSON	2	6530	f	1	\N	\N
1336	SANTA MARIA BELLOQ	2	6535	f	1	\N	\N
1337	SANTO TOMAS	2	6530	f	1	\N	\N
1338	SANTO TOMAS CHICO	2	6538	f	1	\N	\N
1339	SMITH	2	6531	f	1	\N	\N
1340	CARLOS TEJEDOR	2	6455	f	1	\N	\N
1341	COLONIA SERE	2	6459	f	1	\N	\N
1342	CUENCA	2	6231	f	1	\N	\N
1343	CURARU	2	6451	f	1	\N	\N
1344	DRYSDALE	2	6455	f	1	\N	\N
1345	ENCINA	2	6077	f	1	\N	\N
1346	ESTEBAN DE LUCA	2	6475	f	1	\N	\N
1347	HEREFORD	2	6233	f	1	\N	\N
1348	HUSARES	2	6455	f	1	\N	\N
1349	INGENIERO BEAUGEY	2	6457	f	1	\N	\N
1350	KILOMETRO 386	2	6457	f	1	\N	\N
1351	KILOMETRO 393	2	6467	f	1	\N	\N
1352	LA HIGUERA	2	6475	f	1	\N	\N
1353	LOS CHA	2	6475	f	1	\N	\N
1354	LOS INDIOS	2	6451	f	1	\N	\N
1355	MARUCHA	2	6451	f	1	\N	\N
1356	NECOL ESTACION FCGM	2	6077	f	1	\N	\N
1357	SAN CARLOS	2	6451	f	1	\N	\N
1358	SANTA INES	2	6459	f	1	\N	\N
1359	TIMOTE	2	6457	f	1	\N	\N
1360	TRES ALGARROBOS	2	6231	f	1	\N	\N
1361	CARMEN DE ARECO	2	6725	f	1	\N	\N
1362	ESTRELLA NACIENTE	2	6725	f	1	\N	\N
1363	GOUIN	2	6727	f	1	\N	\N
1364	HARAS LOS CARDALES	2	2752	f	1	\N	\N
1365	KENNY	2	2745	f	1	\N	\N
1366	LA CENTRAL	2	6725	f	1	\N	\N
1367	PARADA TATAY	2	6725	f	1	\N	\N
1368	RETIRO SAN PABLO	2	2752	f	1	\N	\N
1369	SAN ERNESTO	2	6725	f	1	\N	\N
1370	TATAY	2	6721	f	1	\N	\N
1371	TRES SARGENTOS	2	6727	f	1	\N	\N
1372	AMBROSIO P LEZICA	2	8508	f	1	\N	\N
1373	BAHIA SAN BLAS	2	8506	f	1	\N	\N
1374	CANTERA VILLALONGA	2	8504	f	1	\N	\N
1375	CARDENAL CAGLIERO	2	8506	f	1	\N	\N
1376	CARMEN DE PATAGONES	2	8504	f	1	\N	\N
1377	COLONIA MIGUEL ESTEVERENA	2	8508	f	1	\N	\N
1378	COLONIA EL GUANACO	2	8142	f	1	\N	\N
1379	COLONIA BARGA	2	8142	f	1	\N	\N
1380	COLONIA LA CELINA	2	8508	f	1	\N	\N
1381	COLONIA LA GRACIELA	2	8142	f	1	\N	\N
1382	COLONIA LOS ALAMOS	2	8142	f	1	\N	\N
1383	COLONIA SAN FRANCISCO	2	8142	f	1	\N	\N
1384	COLONIA TAPATTA	2	8142	f	1	\N	\N
1385	EL BAGUAL	2	8504	f	1	\N	\N
1386	EMILIO LAMARCA	2	8505	f	1	\N	\N
1387	FARO SEGUNDA BARRANCOSA	2	8504	f	1	\N	\N
1388	FORTIN VIEJO	2	8148	f	1	\N	\N
1389	IGARZABAL	2	8512	f	1	\N	\N
1390	JARRILLA	2	8508	f	1	\N	\N
1391	JOSE B CASAS	2	8506	f	1	\N	\N
1392	JUAN A PRADERE	2	8142	f	1	\N	\N
1393	LAS CORTADERAS	2	8504	f	1	\N	\N
1394	LOS POZOS	2	8512	f	1	\N	\N
1395	PASO ALSINA	2	8142	f	1	\N	\N
1396	PUERTO TRES BONETES	2	8508	f	1	\N	\N
1397	PUERTO WASSERMANN	2	8506	f	1	\N	\N
1398	SALINA DE PIEDRA	2	8506	f	1	\N	\N
1399	STROEDER	2	8508	f	1	\N	\N
1400	TERMAS LOS GAUCHOS	2	8504	f	1	\N	\N
1401	VILLA ELENA	2	8512	f	1	\N	\N
1402	VILLALONGA	2	8512	f	1	\N	\N
1403	CANAL 15 CERRO DE LA GLORIA	2	7114	f	1	\N	\N
1404	CASTELLI	2	7114	f	1	\N	\N
1405	CENTRO GUERRERO	2	7114	f	1	\N	\N
1406	GUERRERO	2	7116	f	1	\N	\N
1407	LA CORINCO	2	7114	f	1	\N	\N
1408	LA COSTA	2	7114	f	1	\N	\N
1409	PARQUE TAILLADE	2	7114	f	1	\N	\N
1410	SAN JOSE DE GALI	2	7114	f	1	\N	\N
1411	CASTILLA	2	6616	f	1	\N	\N
1412	CHACABUCO	2	6740	f	1	\N	\N
1413	COLIQUEO	2	6743	f	1	\N	\N
1414	CUCHA CUCHA	2	6746	f	1	\N	\N
1415	GREGORIO VILLAFA	2	6740	f	1	\N	\N
1416	INGENIERO SILVEYRA	2	6743	f	1	\N	\N
1417	LA CALIFORNIA ARGENTINA	2	6616	f	1	\N	\N
1418	LOS ANGELES	2	2743	f	1	\N	\N
1419	MEMBRILLAR	2	6748	f	1	\N	\N
1420	O HIGGINS	2	6748	f	1	\N	\N
1421	PALEMON HUERGO	2	6628	f	1	\N	\N
1422	RAWSON	2	6734	f	1	\N	\N
1423	SAN PATRICIO	2	6734	f	1	\N	\N
1424	VILLAFA	2	6740	f	1	\N	\N
1425	ADELA	2	7136	f	1	\N	\N
1426	CHASCOMUS	2	7130	f	1	\N	\N
1427	COLONIA ESCUELA ARGENTINA	2	7136	f	1	\N	\N
1428	COMANDANTE GIRIBONE	2	7135	f	1	\N	\N
1429	CUARTEL 6	2	7136	f	1	\N	\N
1430	CUARTEL 8	2	7135	f	1	\N	\N
1431	DON CIPRIANO	2	7135	f	1	\N	\N
1432	EL CARBON	2	7135	f	1	\N	\N
1433	EL DESTINO	2	7116	f	1	\N	\N
1434	EL EUCALIPTUS	2	7130	f	1	\N	\N
1435	EL RINCON	2	7130	f	1	\N	\N
1436	ESTANCIA SAN RAFAEL	2	7130	f	1	\N	\N
1437	GANDARA	2	7136	f	1	\N	\N
1438	HARAS SAN IGNACIO	2	7136	f	1	\N	\N
1439	LA ALAMEDA	2	7130	f	1	\N	\N
1440	LA AMALIA	2	7130	f	1	\N	\N
1441	LA AMISTAD	2	7130	f	1	\N	\N
1442	LA AZOTEA GRANDE	2	7130	f	1	\N	\N
1443	LA HORQUETA	2	7130	f	1	\N	\N
1444	LA REFORMA	2	7130	f	1	\N	\N
1445	LAS BRUSCAS	2	7130	f	1	\N	\N
1446	LAS MULAS	2	7130	f	1	\N	\N
1447	LEGARISTI	2	7130	f	1	\N	\N
1448	LEZAMA	2	7116	f	1	\N	\N
1449	LIBRES DEL SUD	2	7135	f	1	\N	\N
1450	MONASTERIO	2	7136	f	1	\N	\N
1451	PEDRO NICOLAS ESCRIBANO	2	7135	f	1	\N	\N
1452	PESSAGNO	2	7135	f	1	\N	\N
1453	VISTA ALEGRE	2	7130	f	1	\N	\N
1454	VITEL	2	7130	f	1	\N	\N
1455	BENITEZ	2	6632	f	1	\N	\N
1456	CA	2	6625	f	1	\N	\N
1457	GOROSTIAGA	2	6632	f	1	\N	\N
1458	HARAS EL CARMEN	2	6627	f	1	\N	\N
1459	HENRY BELL	2	6621	f	1	\N	\N
1460	INDACOCHEA	2	6623	f	1	\N	\N
1461	LA CARLOTA	2	6628	f	1	\N	\N
1462	LA DORMILONA	2	6628	f	1	\N	\N
1463	LA RICA	2	6623	f	1	\N	\N
1464	PUENTE BATALLA	2	6620	f	1	\N	\N
1465	RAMON BIAUS	2	6627	f	1	\N	\N
1466	SAN SEBASTIAN	2	6623	f	1	\N	\N
1467	VILLA MOQUEHUA	2	6625	f	1	\N	\N
1468	COLON	2	2720	f	1	\N	\N
1469	EL ARBOLITO	2	2721	f	1	\N	\N
1470	EL PELADO	2	2720	f	1	\N	\N
1471	ESTANCIA LAS GAMAS	2	2723	f	1	\N	\N
1472	PEARSON	2	2711	f	1	\N	\N
1473	SARASA	2	2721	f	1	\N	\N
1474	ALMIRANTE SOLIER	2	8109	f	1	\N	\N
1475	ARROYO PAREJA	2	8111	f	1	\N	\N
1476	BAJO HONDO	2	8115	f	1	\N	\N
1477	BALNEARIO PARADA	2	8109	f	1	\N	\N
1478	BATERIAS	2	8113	f	1	\N	\N
1479	CALDERON	2	8101	f	1	\N	\N
1480	DESVIO SANDRINI	2	8109	f	1	\N	\N
1481	ISLA CATARELLI	2	8111	f	1	\N	\N
1482	LA MARTINA	2	8109	f	1	\N	\N
1483	LA VIRGINIA	2	8115	f	1	\N	\N
1484	PASO MAYOR	2	8115	f	1	\N	\N
1485	PEHUEN CO	2	8109	f	1	\N	\N
1486	PUERTO BELGRANO	2	8111	f	1	\N	\N
1487	PUERTO ROSALES	2	8111	f	1	\N	\N
1488	PUNTA ALTA	2	8109	f	1	\N	\N
1489	VILLA DEL MAR	2	8109	f	1	\N	\N
1490	VILLA GENERAL ARIAS	2	8101	f	1	\N	\N
1491	VILLA LAURA	2	8109	f	1	\N	\N
1492	VILLA MAIO	2	8109	f	1	\N	\N
1493	FARO	2	8150	f	1	\N	\N
1494	APARICIO	2	8158	f	1	\N	\N
1495	CALVO	2	8154	f	1	\N	\N
1496	CAMPO LA LIMA	2	8150	f	1	\N	\N
1497	CORONEL DORREGO	2	8150	f	1	\N	\N
1498	EL ZORRO	2	8151	f	1	\N	\N
1499	GIL	2	8151	f	1	\N	\N
1500	IRENE	2	7507	f	1	\N	\N
1501	JOSE A GUISASOLA	2	8156	f	1	\N	\N
1502	KILOMETRO 563	2	8151	f	1	\N	\N
1503	LA AURORA	2	8151	f	1	\N	\N
1504	LA LUNA	2	8150	f	1	\N	\N
1505	LA SIRENA	2	8150	f	1	\N	\N
1506	LA SOBERANA	2	8154	f	1	\N	\N
1507	LAS OSCURAS	2	8115	f	1	\N	\N
1508	NICOLAS DESCALZI	2	8151	f	1	\N	\N
1509	ORIENTE	2	7509	f	1	\N	\N
1510	PARAJE LA AURORA	2	8158	f	1	\N	\N
1511	SAN RAMON	2	8150	f	1	\N	\N
1512	SAN ROMAN	2	8154	f	1	\N	\N
1513	SAUCE GRANDE	2	8150	f	1	\N	\N
1514	CORONEL FALCON	2	8118	f	1	\N	\N
1515	CORONEL PRINGLES	2	7530	f	1	\N	\N
1516	DESPE	2	7531	f	1	\N	\N
1517	EL DIVISORIO	2	7531	f	1	\N	\N
1518	EL PENSAMIENTO	2	7531	f	1	\N	\N
1519	ESTACION CORONEL PRINGLES	2	7536	f	1	\N	\N
1520	INDIO RICO	2	7501	f	1	\N	\N
1521	KRABBE	2	7530	f	1	\N	\N
1522	LA RESERVA	2	7536	f	1	\N	\N
1523	LARTIGAU	2	7531	f	1	\N	\N
1524	LAS MOSTAZAS	2	7530	f	1	\N	\N
1525	PILLAHUINCO	2	7530	f	1	\N	\N
1526	STEGMANN	2	7536	f	1	\N	\N
1527	TEJO GALETA	2	7530	f	1	\N	\N
1528	BATHURST ESTACION	2	7540	f	1	\N	\N
1529	CASCADA	2	7547	f	1	\N	\N
1530	CORONEL SUAREZ	2	7540	f	1	\N	\N
1531	CURA MALAL	2	7548	f	1	\N	\N
1532	D ORBIGNY	2	7541	f	1	\N	\N
1533	HUANGUELEN	2	7545	f	1	\N	\N
1534	LA PRIMAVERA	2	7543	f	1	\N	\N
1535	OMBU	2	7545	f	1	\N	\N
1536	OTO	2	7545	f	1	\N	\N
1537	PASMAN	2	7547	f	1	\N	\N
1538	PI	2	7540	f	1	\N	\N
1539	PUEBLO SAN JOSE	2	7541	f	1	\N	\N
1540	PUEBLO SANTA MARIA	2	7541	f	1	\N	\N
1541	QUI	2	7533	f	1	\N	\N
1542	SANTA TRINIDAD	2	7541	f	1	\N	\N
1543	VILLA ARCADIA	2	7540	f	1	\N	\N
1544	ZENTENA	2	7545	f	1	\N	\N
1545	ZOILO PERALTA	2	7530	f	1	\N	\N
1546	ALFALAD	2	6555	f	1	\N	\N
1547	ANDANT	2	6555	f	1	\N	\N
1548	ARBOLEDA	2	6557	f	1	\N	\N
1549	ATAHUALPA	2	6471	f	1	\N	\N
1550	CORONEL MARCELINO FREYRE	2	6555	f	1	\N	\N
1551	DAIREAUX	2	6555	f	1	\N	\N
1552	ENRIQUE LAVALLE	2	6467	f	1	\N	\N
1553	LA ARMONIA	2	6555	f	1	\N	\N
1554	LA COPETA	2	7545	f	1	\N	\N
1555	LA LARGA	2	6555	f	1	\N	\N
1556	LA MANUELA	2	6439	f	1	\N	\N
1557	LOS COLONIALES	2	6555	f	1	\N	\N
1558	LOUGE	2	7545	f	1	\N	\N
1559	LURO	2	6439	f	1	\N	\N
1560	MASUREL	2	6438	f	1	\N	\N
1561	MAURAS	2	6555	f	1	\N	\N
1562	MOURAS	2	6471	f	1	\N	\N
1563	SALAZAR	2	6471	f	1	\N	\N
1564	VILLA ALDEANITA	2	6471	f	1	\N	\N
1565	VILLA CAROLA	2	6555	f	1	\N	\N
1566	DOLORES	2	7100	f	1	\N	\N
1567	EL 60	2	7100	f	1	\N	\N
1568	KILOMETRO 212	2	7100	f	1	\N	\N
1569	LA ESTRELLA	2	7100	f	1	\N	\N
1570	LA POSTA	2	7112	f	1	\N	\N
1571	LA PROTECCION	2	7112	f	1	\N	\N
1572	LAS VIBORAS	2	7100	f	1	\N	\N
1573	LOMA DE SALOMON	2	7100	f	1	\N	\N
1574	PARAJE LA VASCA	2	7100	f	1	\N	\N
1575	PARRAVICHINI	2	7100	f	1	\N	\N
1576	SEVIGNE	2	7101	f	1	\N	\N
1577	TRES LEGUAS	2	7100	f	1	\N	\N
1578	VECINO	2	7118	f	1	\N	\N
1579	BASE NAVAL RIO SANTIAGO	2	1929	f	1	\N	\N
1580	DESTILERIA FISCAL	2	1925	f	1	\N	\N
1581	DOCK CENTRAL	2	1925	f	1	\N	\N
1582	ENSENADA	2	1925	f	1	\N	\N
1583	ESC NAV MILITAR RIO SANT	2	1927	f	1	\N	\N
1584	FUERTE BARRAGAN	2	1925	f	1	\N	\N
1585	GRAND DOCK	2	1925	f	1	\N	\N
1586	ISLA SANTIAGO	2	1929	f	1	\N	\N
1587	PUERTO LA PLATA	2	1925	f	1	\N	\N
1588	PUNTA LARA	2	1931	f	1	\N	\N
1589	ARROYO CANELON	2	1625	f	1	\N	\N
1590	ARROYO LAS ROSAS	2	1625	f	1	\N	\N
1591	BARRIO GARIN NORTE	2	1623	f	1	\N	\N
1592	BARRIO PARQUE LAMBARE	2	1623	f	1	\N	\N
1593	BELEN DE ESCOBAR	2	1625	f	1	\N	\N
1594	GARIN	2	1619	f	1	\N	\N
1595	INGENIERO MASCHWITZ	2	1623	f	1	\N	\N
1596	LA GRACIELITA	2	1623	f	1	\N	\N
1597	LOMA VERDE	2	1625	f	1	\N	\N
1598	MAQUINISTA F SAVIO	2	1619	f	1	\N	\N
1599	MATHEU	2	1627	f	1	\N	\N
1600	PUERTO DE ESCOBAR	2	1625	f	1	\N	\N
1601	PUNTA DE CANAL	2	1623	f	1	\N	\N
1602	BARRIO EL CAZADOR	2	1625	f	1	\N	\N
1603	VILLA LA CHECHELA	2	1625	f	1	\N	\N
1604	VILLA VALLIER	2	1625	f	1	\N	\N
1605	ARROYO DE LA CRUZ	2	2813	f	1	\N	\N
1606	CAMPO LA NENA	2	2764	f	1	\N	\N
1607	CAPILLA DEL SE	2	2812	f	1	\N	\N
1608	CHENAUT	2	2764	f	1	\N	\N
1609	DIEGO GAYNOR	2	2812	f	1	\N	\N
1610	ETCHEGOYEN	2	6703	f	1	\N	\N
1611	EXALTACION DE LA CRUZ	2	2812	f	1	\N	\N
1612	GOBERNADOR ANDONAEGHI	2	2764	f	1	\N	\N
1613	KILOMETRO 102	2	2763	f	1	\N	\N
1614	LA LATA	2	2812	f	1	\N	\N
1615	LA ROSADA	2	2812	f	1	\N	\N
1616	LOS CARDALES	2	2814	f	1	\N	\N
1617	ORLANDO	2	2812	f	1	\N	\N
1618	PARADA ROBLES	2	6703	f	1	\N	\N
1619	PAVON	2	2812	f	1	\N	\N
1620	VILLA PRECEPTOR M ROBLES	2	2812	f	1	\N	\N
1621	VILLA PRECEPTOR MANUEL CRUZ	2	6703	f	1	\N	\N
1622	ARENALES	2	6005	f	1	\N	\N
1623	ARRIBE	2	6007	f	1	\N	\N
1624	ASCENCION	2	6003	f	1	\N	\N
1625	COLONIA LOS HORNOS	2	6007	f	1	\N	\N
1626	DELGADO	2	6007	f	1	\N	\N
1627	DESVIO EL CHINGOLO	2	6031	f	1	\N	\N
1628	DESVIO KILOMETRO 95	2	6007	f	1	\N	\N
1629	ESCUELA AGRICOLA SALESIANA	2	6003	f	1	\N	\N
1630	ESTACION ASCENSION	2	6003	f	1	\N	\N
1631	ESTACION GENERAL ARENALES	2	6005	f	1	\N	\N
1632	FERRE	2	6003	f	1	\N	\N
1633	GENERAL ARENALES	2	6005	f	1	\N	\N
1634	HAM	2	6005	f	1	\N	\N
1635	KILOMETRO 95	2	6031	f	1	\N	\N
1636	LA ANGELITA	2	6003	f	1	\N	\N
1637	LA HUAYQUERIA	2	6005	f	1	\N	\N
1638	LA PINTA	2	6007	f	1	\N	\N
1639	LA TRINIDAD	2	6003	f	1	\N	\N
1640	ABBOTT	2	7228	f	1	\N	\N
1641	BONNEMENT	2	7223	f	1	\N	\N
1642	CHAS	2	7223	f	1	\N	\N
1643	EL SIASGO	2	7223	f	1	\N	\N
1644	GENERAL BELGRANO	2	7223	f	1	\N	\N
1645	GORCHS	2	7226	f	1	\N	\N
1646	HARAS CHACABUCO	2	7223	f	1	\N	\N
1647	IBA	2	7223	f	1	\N	\N
1648	KILOMETRO 146	2	7226	f	1	\N	\N
1649	LA CHUMBEADA	2	7223	f	1	\N	\N
1650	LA ESPERANZA	2	7223	f	1	\N	\N
1651	LA VERDE	2	7223	f	1	\N	\N
1652	NEWTON	2	7223	f	1	\N	\N
1653	GENERAL GUIDO	2	7118	f	1	\N	\N
1654	LABARDEN	2	7161	f	1	\N	\N
1655	SAN JUSTO	2	7118	f	1	\N	\N
1656	AGUAS VERDES	2	7112	f	1	\N	\N
1657	BARRIO PEDRO ROCCO	2	7109	f	1	\N	\N
1658	COSTA AZUL	2	7112	f	1	\N	\N
1659	FARO SAN ANTONIO	2	7103	f	1	\N	\N
1660	GENERAL LAVALLE	2	7103	f	1	\N	\N
1661	LA LUCILA DEL MAR	2	7113	f	1	\N	\N
1662	LA MASCOTA	2	7119	f	1	\N	\N
1663	LA TABLADA	2	7163	f	1	\N	\N
1664	LA VICTORIA	2	7109	f	1	\N	\N
1665	LAS TONINAS	2	7106	f	1	\N	\N
1666	MAR DE AJO	2	7109	f	1	\N	\N
1667	MAR DEL TUYU	2	7108	f	1	\N	\N
1668	NUEVA ATLANTIS	2	7113	f	1	\N	\N
1669	PLAYA LAS MARGARITAS	2	7109	f	1	\N	\N
1670	PUNTA MEDANOS	2	7109	f	1	\N	\N
1671	SALADA CHICA	2	7163	f	1	\N	\N
1672	SALADA GRANDE	2	7163	f	1	\N	\N
1673	SAN BERNARDO DEL TUYU	2	7111	f	1	\N	\N
1674	SAN CLEMENTE DEL TUYU	2	7105	t	1	\N	\N
1675	SAN JOSE DE LOS QUINTEROS	2	7109	f	1	\N	\N
1676	SANTA TERESA	2	7163	f	1	\N	\N
1677	SANTA TERESITA	2	7107	f	1	\N	\N
1678	VILLA CLELIA	2	7109	f	1	\N	\N
1679	CARILO	2	7167	f	1	\N	\N
1680	CLAVERIE	2	7163	f	1	\N	\N
1681	EL CHAJA	2	7163	f	1	\N	\N
1682	ESPADA	2	7163	f	1	\N	\N
1683	FARO QUERANDI	2	7165	f	1	\N	\N
1684	GENERAL MADARIAGA	2	7163	f	1	\N	\N
1685	GOBOS	2	7163	f	1	\N	\N
1686	GO	2	7163	f	1	\N	\N
1687	GOROSO	2	7163	f	1	\N	\N
1688	HINOJALES	2	7163	f	1	\N	\N
1689	INVERNADAS	2	7163	f	1	\N	\N
1690	ISONDU	2	7163	f	1	\N	\N
1691	JUANCHO	2	7169	f	1	\N	\N
1692	LA ESPERANZA GRAL MADARIAGA	2	7163	f	1	\N	\N
1693	MACEDO	2	7169	f	1	\N	\N
1694	MAR AZUL	2	7165	f	1	\N	\N
1695	MAR DE LAS PAMPAS	2	7165	f	1	\N	\N
1696	MEDALAND	2	7169	f	1	\N	\N
1697	MONTECARLO	2	7167	f	1	\N	\N
1698	OSTENDE	2	7167	f	1	\N	\N
1699	PARQUE CARILO	2	7167	f	1	\N	\N
1700	PASOS	2	7163	f	1	\N	\N
1701	PINAMAR	2	7167	f	1	\N	\N
1702	SPERONI	2	7163	f	1	\N	\N
1703	TIO DOMINGO	2	7163	f	1	\N	\N
1704	VALERIA DEL MAR	2	7167	f	1	\N	\N
1705	VILLA GESELL	2	7165	t	1	\N	\N
1706	ALEGRE	2	1987	f	1	\N	\N
1707	CANCHA DEL POLLO	2	1987	f	1	\N	\N
1708	CUARTEL 2	2	1987	f	1	\N	\N
1709	ESPARTILLAR	2	1987	f	1	\N	\N
1710	ESTANCIA VIEJA	2	7225	f	1	\N	\N
1711	KILOMETRO 70	2	1981	f	1	\N	\N
1712	LOMA VERDE	2	1981	f	1	\N	\N
1713	LOS MERINOS	2	1980	f	1	\N	\N
1714	RANCHOS	2	1987	f	1	\N	\N
1715	RINCON DE VIVOT	2	7225	f	1	\N	\N
1716	VILLANUEVA	2	7225	f	1	\N	\N
1717	CORONEL GRANADA	2	6062	f	1	\N	\N
1718	DOS HERMANOS	2	6042	f	1	\N	\N
1719	DUSSAUD	2	6050	f	1	\N	\N
1720	EL PEREGRINO	2	6053	f	1	\N	\N
1721	GENERAL PINTO	2	6050	f	1	\N	\N
1722	GERMANIA	2	6053	f	1	\N	\N
1723	GUNTHER	2	6053	f	1	\N	\N
1724	HALCEY	2	6064	f	1	\N	\N
1725	HARAS EL CATORCE	2	6050	f	1	\N	\N
1726	INGENIERO BALBIN	2	6051	f	1	\N	\N
1727	IRIARTE	2	6042	f	1	\N	\N
1728	LA SUIZA	2	6050	f	1	\N	\N
1729	LOS CALLEJONES	2	6062	f	1	\N	\N
1730	MAYOR JOSE ORELLANO	2	6053	f	1	\N	\N
1731	PAZOS KANKI	2	6058	f	1	\N	\N
1732	SOLALE	2	6064	f	1	\N	\N
1733	VILLA FRANCIA	2	6058	f	1	\N	\N
1734	VOLTA	2	6064	f	1	\N	\N
1735	BANDERALO	2	6244	f	1	\N	\N
1736	CA	2	6105	f	1	\N	\N
1737	CORONEL CHARLONE	2	6223	f	1	\N	\N
1738	DRABBLE	2	6242	f	1	\N	\N
1739	EL DIA	2	6241	f	1	\N	\N
1740	ELORDI	2	6242	f	1	\N	\N
1741	EMILIO BUNGE	2	6241	f	1	\N	\N
1742	GENERAL VILLEGAS	2	6230	f	1	\N	\N
1743	GONDRA	2	6241	f	1	\N	\N
1744	LOS CALDENES	2	6242	f	1	\N	\N
1745	LOS LAURELES	2	6230	f	1	\N	\N
1746	MOORES	2	6230	f	1	\N	\N
1747	PICHINCHA	2	6051	f	1	\N	\N
1748	PIEDRITAS	2	6241	f	1	\N	\N
1749	PRADERE JUAN A	2	6231	f	1	\N	\N
1750	SANTA ELEODORA	2	6241	f	1	\N	\N
1751	SANTA REGINA	2	6105	f	1	\N	\N
1752	VILLA SABOYA	2	6101	f	1	\N	\N
1753	VILLA SAUCE	2	6235	f	1	\N	\N
1754	ALAMOS	2	6437	f	1	\N	\N
1755	ALFA	2	6437	f	1	\N	\N
1756	ARROYO EL CHINGOLO	2	6437	f	1	\N	\N
1757	ARROYO VENADO	2	6437	f	1	\N	\N
1758	BONIFACIO	2	6439	f	1	\N	\N
1759	BRAVO DEL DOS	2	6411	f	1	\N	\N
1760	CASBAS	2	6417	f	1	\N	\N
1761	CASEY	2	6417	f	1	\N	\N
1762	COLONIA SAN RAMON	2	6437	f	1	\N	\N
1763	EL NILO	2	6437	f	1	\N	\N
1764	EL TREBA	2	6437	f	1	\N	\N
1765	FORTIN PAUNERO	2	6417	f	1	\N	\N
1766	GARRE	2	6411	f	1	\N	\N
1767	GUAMINI	2	6435	f	1	\N	\N
1768	LA GREGORIA	2	6437	f	1	\N	\N
1769	LA HERMINIA	2	6437	f	1	\N	\N
1770	LA NEVADA	2	7545	f	1	\N	\N
1771	LAGUNA ALSINA	2	6439	f	1	\N	\N
1772	LAGUNA DEL MONTE	2	6435	f	1	\N	\N
1773	LAS CUATRO HERMANAS	2	6437	f	1	\N	\N
1774	LAS MERCEDES	2	6437	f	1	\N	\N
1775	LAS TRES FLORES	2	6437	f	1	\N	\N
1776	PAPIN	2	6411	f	1	\N	\N
1777	ROLITO ESTACION FCGB	2	6430	f	1	\N	\N
1778	SAN FERMIN	2	6417	f	1	\N	\N
1779	SANTA RITA PDO GUAMINI	2	6437	f	1	\N	\N
1780	SATURNO	2	6417	f	1	\N	\N
1781	VICTORINO DE LA PLAZA	2	6411	f	1	\N	\N
1782	VUELTA DE ZAPATA	2	6435	f	1	\N	\N
1783	AGUSTIN ROCA	2	6001	f	1	\N	\N
1784	AGUSTINA	2	6001	f	1	\N	\N
1785	BARRIO CAROSIO	2	6000	f	1	\N	\N
1786	BARRIO VILLA ORTEGA	2	6000	f	1	\N	\N
1787	BLANDENGUES	2	6032	f	1	\N	\N
1788	FORTIN TIBURCIO	2	6001	f	1	\N	\N
1789	LA ORIENTAL	2	6022	f	1	\N	\N
1790	LAGUNA DE GOMEZ	2	6001	f	1	\N	\N
1791	LAPLACETTE	2	6013	f	1	\N	\N
1792	LAS PARVAS	2	6022	f	1	\N	\N
1793	MORSE	2	6013	f	1	\N	\N
1794	PUEBLO NUEVO	2	6000	f	1	\N	\N
1795	SAFORCADA	2	6022	f	1	\N	\N
1796	VILLA BELGRANO	2	6000	f	1	\N	\N
1797	VILLA MAYOR	2	6000	f	1	\N	\N
1798	VILLA ORTEGA	2	6000	f	1	\N	\N
1799	VILLA PENOTTI	2	6000	f	1	\N	\N
1800	VILLA TALLERES	2	6000	f	1	\N	\N
1801	VILLA TRIANGULO	2	6000	f	1	\N	\N
1802	VILLA YORK	2	6000	f	1	\N	\N
1803	ABASTO	2	1903	f	1	\N	\N
1804	ARTURO SEGUI	2	1895	f	1	\N	\N
1805	CITY BELL	2	1896	f	1	\N	\N
1806	JOAQUIN GORINA	2	1896	f	1	\N	\N
1807	ARANA	2	1909	f	1	\N	\N
1808	ESTACION GOMEZ	2	1903	f	1	\N	\N
1809	ESTACION MORENO	2	1901	f	1	\N	\N
1810	LISANDRO OLMOS ETCHEVERRY	2	1901	f	1	\N	\N
1811	LOS EUCALIPTUS CASCO URBANO	2	1895	f	1	\N	\N
1812	MANUEL B GONNET	2	1897	f	1	\N	\N
1813	MELCHOR ROMERO	2	1903	f	1	\N	\N
1814	NUEVA HERMOSURA	2	1907	f	1	\N	\N
1815	PEREYRA IRAOLA PARQUE	2	1894	f	1	\N	\N
1816	POBLET	2	1905	f	1	\N	\N
1817	VILLA ELISA	2	1894	f	1	\N	\N
1818	ALDECON	2	7406	f	1	\N	\N
1819	CHALA QUILCA	2	7406	f	1	\N	\N
1820	FORTIN NECOCHEA	2	7406	f	1	\N	\N
1821	GENERAL LAMADRID	2	7406	f	1	\N	\N
1822	LA COLINA	2	7408	f	1	\N	\N
1823	LAS BANDURRIAS	2	7406	f	1	\N	\N
1824	LAS MARTINETAS	2	7406	f	1	\N	\N
1825	LASTRA	2	7406	f	1	\N	\N
1826	LIBANO	2	7407	f	1	\N	\N
1827	PONTAUT	2	7535	f	1	\N	\N
1828	QUILCO	2	7406	f	1	\N	\N
1829	RAULET	2	7530	f	1	\N	\N
1830	SAN QUILCO	2	7406	f	1	\N	\N
1831	SANTA CLEMENTINA	2	7406	f	1	\N	\N
1832	MONTE CHINGOLO	2	1825	f	1	\N	\N
1833	REMEDIOS DE ESCALADA	2	1826	f	1	\N	\N
1834	VALENTIN ALSINA	2	1822	f	1	\N	\N
1835	LAPRIDA	2	7414	f	1	\N	\N
1836	LAS HERMANAS	2	7412	f	1	\N	\N
1837	LOS PINOS	2	7412	f	1	\N	\N
1838	PARAG	2	7412	f	1	\N	\N
1839	SAN JORGE	2	7404	f	1	\N	\N
1840	SANTA ELENA	2	7414	f	1	\N	\N
1841	VILLA PUEBLO NUEVO	2	7414	f	1	\N	\N
1842	VOLUNTAD	2	7412	f	1	\N	\N
1843	CORONEL BOERR	2	7208	f	1	\N	\N
1844	DOCTOR DOMINGO HAROSTEGUY	2	7212	f	1	\N	\N
1845	EL GUALICHO	2	7200	f	1	\N	\N
1846	EL TRIGO	2	7207	f	1	\N	\N
1847	ESTRUGAMOU	2	7207	f	1	\N	\N
1848	LA ESPERANZA ROSAS LAS FLORES	2	7205	f	1	\N	\N
1849	LA PORTE	2	7207	f	1	\N	\N
1850	LAS FLORES	2	7200	f	1	\N	\N
1851	PARDO	2	7212	f	1	\N	\N
1852	PLAZA MONTERO	2	7201	f	1	\N	\N
1853	ROSAS	2	7205	f	1	\N	\N
1854	SANTA ROSA DE MINELLONO	2	7212	f	1	\N	\N
1855	VILELA	2	7208	f	1	\N	\N
1856	EL DURAZNO	2	1735	f	1	\N	\N
1857	ENRIQUE FYNN	2	1741	f	1	\N	\N
1858	GENERAL HORNOS	2	1739	f	1	\N	\N
1859	KILOMETRO 77	2	1737	f	1	\N	\N
1860	KILOMETRO 79	2	1741	f	1	\N	\N
1861	LA CHOZA	2	1737	f	1	\N	\N
1862	GENERAL LAS HERAS	2	1741	f	1	\N	\N
1863	LOZANO	2	1741	f	1	\N	\N
1864	PARADA KILOMETRO 76	2	1739	f	1	\N	\N
1865	PLOMER	2	1733	f	1	\N	\N
1866	SPERATTI	2	1741	f	1	\N	\N
1867	VILLARS	2	1731	f	1	\N	\N
1868	ALBERDI	2	6034	f	1	\N	\N
1869	COLONIA ALBERDI	2	6034	f	1	\N	\N
1870	DE BRUYN	2	6031	f	1	\N	\N
1871	EDMUNDO PERKINS	2	6030	f	1	\N	\N
1872	EL DORADO	2	6031	f	1	\N	\N
1873	FORTIN ACHA	2	6031	f	1	\N	\N
1874	JUAN BAUTISTA ALBERDI	2	6034	f	1	\N	\N
1875	LEANDRO N ALEM	2	6032	f	1	\N	\N
1876	SAUZALES	2	6030	f	1	\N	\N
1877	TRIGALES	2	6053	f	1	\N	\N
1878	VEDIA	2	6030	f	1	\N	\N
1879	ARENAZA	2	6075	f	1	\N	\N
1880	BALSA	2	6070	f	1	\N	\N
1881	BAYAUCA	2	6078	f	1	\N	\N
1882	BERMUDEZ	2	6071	f	1	\N	\N
1883	CARLOS SALAS	2	6453	f	1	\N	\N
1884	EL TRIUNFO	2	6073	f	1	\N	\N
1885	ESTACION LINCOLN	2	6070	f	1	\N	\N
1886	ESTANCIA MITIKILI	2	6075	f	1	\N	\N
1887	ESTANCIA SAN ANTONIO	2	6075	f	1	\N	\N
1888	FORTIN VIGILANCIA	2	6073	f	1	\N	\N
1889	HARAS TRUJUI	2	6075	f	1	\N	\N
1890	KILOMETRO 321	2	6070	f	1	\N	\N
1891	KILOMETRO 322	2	6533	f	1	\N	\N
1892	KILOMETRO 352	2	6075	f	1	\N	\N
1893	KILOMETRO 356	2	6075	f	1	\N	\N
1894	LA PRADERA	2	6453	f	1	\N	\N
1895	LA ZARATE	2	6077	f	1	\N	\N
1896	LAS TOSCAS	2	6453	f	1	\N	\N
1897	LINCOLN	2	6070	f	1	\N	\N
1898	LOS ALTOS	2	6075	f	1	\N	\N
1899	PASTEUR	2	6077	f	1	\N	\N
1900	PUEBLO MARTINEZ DE HOZ	2	6533	f	1	\N	\N
1901	ROBERTS	2	6075	f	1	\N	\N
1902	SANTA MARIA	2	6071	f	1	\N	\N
1903	TRIUNVIRATO	2	6071	f	1	\N	\N
1904	VIGELENCIA	2	6070	f	1	\N	\N
1905	CAMPO PELAEZ	2	7623	f	1	\N	\N
1906	COSTA BONITA BALNEARIO	2	7631	f	1	\N	\N
1907	DOS NACIONES	2	7007	f	1	\N	\N
1908	EL CHEIQUE	2	7007	f	1	\N	\N
1909	EL LENGUARAZ	2	7635	f	1	\N	\N
1910	EL MORO	2	7623	f	1	\N	\N
1911	HARAS EL MORO	2	7631	f	1	\N	\N
1912	HARAS NACIONAL	2	7631	f	1	\N	\N
1913	KILOMETRO 440	2	7635	f	1	\N	\N
1914	LA PALMA	2	7007	f	1	\N	\N
1915	LA PLAYA	2	7631	f	1	\N	\N
1916	LAS NUTRIAS	2	7623	f	1	\N	\N
1917	LICENCIADO MATIENZO	2	7007	f	1	\N	\N
1918	LOBERIA	2	7635	f	1	\N	\N
1919	LOS CERROS	2	7635	f	1	\N	\N
1920	MALECON GARDELLA	2	7631	f	1	\N	\N
1921	MAORI	2	7633	f	1	\N	\N
1922	PIERES	2	7633	f	1	\N	\N
1923	QUEQUEN	2	7631	f	1	\N	\N
1924	SAN MANUEL	2	7007	f	1	\N	\N
1925	SAN MIGUEL DEL MORO	2	7631	f	1	\N	\N
1926	TAMANGUEYU	2	7633	f	1	\N	\N
1927	VILLA PUERTO QUEQUEN	2	7631	f	1	\N	\N
1928	ANTONIO CARBONI	2	7243	f	1	\N	\N
1929	AREVALO	2	7243	f	1	\N	\N
1930	EL ARAZA	2	7249	f	1	\N	\N
1931	ELVIRA	2	7243	f	1	\N	\N
1932	EMPALME LOBOS	2	7249	f	1	\N	\N
1933	KILOMETRO 112	2	7240	f	1	\N	\N
1934	KILOMETRO 88	2	1815	f	1	\N	\N
1935	LA ADELAIDA	2	7243	f	1	\N	\N
1936	LA PORTE	2	7241	f	1	\N	\N
1937	LAGUNA DE LOBOS	2	7240	f	1	\N	\N
1938	LAS CHACRAS	2	7241	f	1	\N	\N
1939	LOBOS	2	7240	f	1	\N	\N
1940	SALVADOR MARIA	2	7241	f	1	\N	\N
1941	SANTA ALICIA	2	7243	f	1	\N	\N
1942	SANTA FELICIA	2	7243	f	1	\N	\N
1943	ZAPIOLA	2	7249	f	1	\N	\N
1944	ALASTUEY	2	6703	f	1	\N	\N
1945	CAMINERA LUJAN	2	6700	f	1	\N	\N
1946	CA	2	6700	f	1	\N	\N
1947	CARLOS KEEN	2	6701	f	1	\N	\N
1948	COLONIA NAC DE ALIENADOS	2	6708	f	1	\N	\N
1949	CORTINES	2	6712	f	1	\N	\N
1950	CUARTEL CUATRO	2	6700	f	1	\N	\N
1951	DOCTOR DOMINGO CABRED	2	6708	f	1	\N	\N
1952	EST JAUREGUI VA FLANDRIA	2	6706	f	1	\N	\N
1953	LA LOMA	2	6700	f	1	\N	\N
1954	LEZICA Y TORREZURI	2	6700	f	1	\N	\N
1955	MARISCAL SUCRE	2	6708	f	1	\N	\N
1956	OLIVERA	2	6608	f	1	\N	\N
1957	OPEN DOOR	2	6708	f	1	\N	\N
1958	PUEBLO NUEVO	2	6700	f	1	\N	\N
1959	RUTA 8 KILOMETRO 77	2	6703	f	1	\N	\N
1960	SAN ELADIO	2	6601	f	1	\N	\N
1961	SANTA ELENA	2	6700	f	1	\N	\N
1962	SUCRE	2	6708	f	1	\N	\N
1963	TORRES	2	6703	f	1	\N	\N
1964	JAUREGUI JOSE MARIA	2	6706	f	1	\N	\N
1965	VILLA FRANCIA	2	6706	f	1	\N	\N
1966	ARBUCO	2	1915	f	1	\N	\N
1967	ATALAYA	2	1913	f	1	\N	\N
1968	BARRIO EL PORTE	2	1915	f	1	\N	\N
1969	BME BAVIO GRAL MANSILLA	2	1911	f	1	\N	\N
1970	BASE AERONAVAL PUNTA INDIO	2	1919	f	1	\N	\N
1971	COLONIA BEETHOVEN	2	1921	f	1	\N	\N
1972	CRISTINO BENAVIDEZ	2	1913	f	1	\N	\N
1973	EL PINO	2	1907	f	1	\N	\N
1974	EL ROSARIO	2	1921	f	1	\N	\N
1975	EMPALME MAGDALENA	2	1913	f	1	\N	\N
1976	JOSE FERRARI	2	1905	f	1	\N	\N
1977	JULIO ARDITI	2	1913	f	1	\N	\N
1978	KILOMETRO 103	2	1915	f	1	\N	\N
1979	KILOMETRO 92	2	1911	f	1	\N	\N
1980	LA PRIMAVERA	2	1921	f	1	\N	\N
1981	LA TALINA	2	1921	f	1	\N	\N
1982	LOS SANTOS VIEJOS	2	1921	f	1	\N	\N
1983	MAGDALENA	2	1913	f	1	\N	\N
1984	MONTE VELOZ	2	1917	f	1	\N	\N
1985	PARAJE STARACHE	2	1915	f	1	\N	\N
1986	PAYRO R	2	1913	f	1	\N	\N
1987	PI	2	1921	f	1	\N	\N
1988	PIPINAS	2	1921	f	1	\N	\N
1989	PUNTA INDIO	2	1917	f	1	\N	\N
1990	RINCON DE NOARIO	2	1921	f	1	\N	\N
1991	RUTA 11 KILOMETRO 23	2	1907	f	1	\N	\N
1992	VERGARA	2	7135	f	1	\N	\N
1993	VERONICA	2	1917	f	1	\N	\N
1994	VIEYTES	2	1915	f	1	\N	\N
1995	CARI LARQUEA	2	7119	f	1	\N	\N
1996	COLONIA FERRARI	2	7172	f	1	\N	\N
1997	HOGAR MARIANO ORTIZ BASUALDO	2	7172	f	1	\N	\N
1998	LA AMORILLA	2	7119	f	1	\N	\N
1999	LA COLORADA	2	7119	f	1	\N	\N
2000	LAS ARMAS	2	7172	f	1	\N	\N
2001	MAIPU	2	7160	f	1	\N	\N
2002	MONSALVO	2	7119	f	1	\N	\N
2003	SANTO DOMINGO	2	7119	f	1	\N	\N
2004	SEGUROLA	2	7119	f	1	\N	\N
2005	ARROYO GRANDE	2	7174	f	1	\N	\N
2006	BALNEARIO SANTA ELENA	2	7609	f	1	\N	\N
2007	CALFUCURA	2	7613	f	1	\N	\N
2008	CAMPAMENTO	2	7613	f	1	\N	\N
2009	COBO	2	7612	f	1	\N	\N
2010	CORONEL VIDAL	2	7174	f	1	\N	\N
2011	EL REFUGIO	2	7612	f	1	\N	\N
2012	EL VIGILANTE	2	7174	f	1	\N	\N
2013	ESCUELA AGRICOLA RURAL	2	7174	f	1	\N	\N
2014	GENERAL PIRAN	2	7172	f	1	\N	\N
2015	HARAS 1 DE MAYO	2	7174	f	1	\N	\N
2016	LA TOBIANA	2	7174	f	1	\N	\N
2017	LAS CHILCAS	2	7174	f	1	\N	\N
2018	MAR CHIQUITA	2	7174	f	1	\N	\N
2019	NAHUEL RUCA	2	7613	f	1	\N	\N
2020	SAN JULIAN	2	7613	f	1	\N	\N
2021	SAN VALENTIN	2	7613	f	1	\N	\N
2022	SANTA CLARA DEL MAR	2	7609	f	1	\N	\N
2023	SIEMPRE VERDE	2	7609	f	1	\N	\N
2024	UNIDAD TURISTICA CHAPADMALAL	2	7609	f	1	\N	\N
2025	VIVORATA	2	7612	f	1	\N	\N
2026	B LOS AROMOS SAN PATRICIO	2	1727	f	1	\N	\N
2027	B NUESTRA SE	2	1727	f	1	\N	\N
2028	B STA CATALINA HORNERO LA LOMA	2	1727	f	1	\N	\N
2029	B SARMIENTO DON ROLANDO	2	1727	f	1	\N	\N
2030	COLONIA HOGAR R GUTIERREZ	2	1727	f	1	\N	\N
2031	COLONIA NACIONAL DE MENORES	2	1727	f	1	\N	\N
2032	ELIAS ROMERO	2	1727	f	1	\N	\N
2033	KILOMETRO 45	2	1727	f	1	\N	\N
2034	KILOMETRO 53	2	1727	f	1	\N	\N
2035	MARCOS PAZ B BERNASCONI	2	1727	f	1	\N	\N
2036	MARCOS PAZ B EL MARTILLO	2	1727	f	1	\N	\N
2037	MARCOS PAZ B EL MORO	2	1727	f	1	\N	\N
2038	MARCOS PAZ B EL ZORZAL	2	1727	f	1	\N	\N
2039	MARCOS PAZ B LA LONJA	2	1727	f	1	\N	\N
2040	MARCOS PAZ B LA MILAGROSA	2	1727	f	1	\N	\N
2041	MARCOS PAZ B MARTIN FIERRO	2	1727	f	1	\N	\N
2042	MARCOS PAZ B URIOSTE	2	1727	f	1	\N	\N
2043	ZAMUDIO	2	1727	f	1	\N	\N
2044	AGOTE	2	6608	f	1	\N	\N
2045	ALTAMIRA	2	6601	f	1	\N	\N
2046	BARRIO GENERAL SAN MARTIN	2	6000	f	1	\N	\N
2047	COMAHUE OESTE	2	6601	f	1	\N	\N
2048	GOLDNEY	2	6614	f	1	\N	\N
2049	GOWLAND	2	6608	f	1	\N	\N
2050	LA VALEROSA	2	6601	f	1	\N	\N
2051	LA VERDE	2	6601	f	1	\N	\N
2052	MANUEL JOSE GARCIA	2	6608	f	1	\N	\N
2053	SAN JACINTO	2	6600	f	1	\N	\N
2054	SEMINARIO PIO XII	2	6600	f	1	\N	\N
2055	TOMAS JOFRE	2	6601	f	1	\N	\N
2056	BALNEARIO ORIENTE	2	8153	f	1	\N	\N
2057	BALNEARIO SAUCE GRANDE	2	8153	f	1	\N	\N
2058	MONTE HERMOSO	2	8153	f	1	\N	\N
2059	ZUBIAURRE	2	8151	f	1	\N	\N
2060	ACHUPALLAS	2	6627	f	1	\N	\N
2061	ANASAGASTI	2	6607	f	1	\N	\N
2062	CAMPO PE	2	6605	f	1	\N	\N
2063	ESTEBAN DIAZ	2	6607	f	1	\N	\N
2064	GONZALEZ RISOS	2	6605	f	1	\N	\N
2065	JUAN JOSE ALMEYRA	2	6603	f	1	\N	\N
2066	KILOMETRO 116	2	6605	f	1	\N	\N
2067	KILOMETRO 117	2	6603	f	1	\N	\N
2068	KILOMETRO 83	2	6605	f	1	\N	\N
2069	KILOMETRO 90	2	6605	f	1	\N	\N
2070	LA BLANQUEADA	2	7243	f	1	\N	\N
2071	LA VICTORIA DESVIO	2	6627	f	1	\N	\N
2072	LAS MARIANAS	2	6607	f	1	\N	\N
2073	MOLL	2	6627	f	1	\N	\N
2074	NAVARRO	2	6605	f	1	\N	\N
2075	RINCON NORTE	2	6605	f	1	\N	\N
2076	SOL DE MAYO	2	7243	f	1	\N	\N
2077	INGENIERO WILLIAMS	2	6603	f	1	\N	\N
2078	ANEQUE GRANDE	2	7011	f	1	\N	\N
2079	ARROYO CHICO	2	7011	f	1	\N	\N
2080	BALNEARIO LOS ANGELES	2	7641	f	1	\N	\N
2081	CLARAZ	2	7005	f	1	\N	\N
2082	EL PITO	2	7641	f	1	\N	\N
2083	ENERGIA	2	7641	f	1	\N	\N
2084	HARAS LA LULA	2	7011	f	1	\N	\N
2085	HOSPITAL NECOCHEA	2	7630	f	1	\N	\N
2086	JUAN N FERNANDEZ	2	7011	f	1	\N	\N
2087	LA DULCE	2	7637	f	1	\N	\N
2088	LA NEGRA	2	7005	f	1	\N	\N
2089	LA PRIMITIVA	2	7630	f	1	\N	\N
2090	LUMB	2	7639	f	1	\N	\N
2091	MEDANO BLANCO	2	7630	f	1	\N	\N
2092	NICANOR OLIVERA	2	7637	f	1	\N	\N
2093	PUERTO NECOCHEA	2	7641	f	1	\N	\N
2094	RAMON SANTAMARINA	2	7641	f	1	\N	\N
2095	SAN CALA	2	7011	f	1	\N	\N
2096	SAN JOSE	2	7635	f	1	\N	\N
2097	VALENZUELA ANTON	2	7630	f	1	\N	\N
2098	VILLA DIAZ VELEZ	2	7630	f	1	\N	\N
2099	ALVARO BARROS	2	7403	f	1	\N	\N
2100	BARRIO LA LUISA	2	7400	f	1	\N	\N
2101	BLANCA GRANDE	2	6561	f	1	\N	\N
2102	CALERA AVELLANEDA	2	7400	f	1	\N	\N
2103	CANTERAS DE GREGORINI	2	7401	f	1	\N	\N
2104	CERRO NEGRO	2	7403	f	1	\N	\N
2105	CERRO SOTUYO	2	7403	f	1	\N	\N
2106	COLONIA HINOJO	2	7318	f	1	\N	\N
2107	COLONIA NIEVES	2	7318	f	1	\N	\N
2108	COLONIA RUSA	2	7318	f	1	\N	\N
2109	COLONIA SAN MIGUEL	2	7403	f	1	\N	\N
2110	DURA	2	7401	f	1	\N	\N
2111	EMPALME QUERANDIES	2	7401	f	1	\N	\N
2112	ESPIGAS	2	6561	f	1	\N	\N
2113	FORTIN LAVALLE	2	7404	f	1	\N	\N
2114	HINOJO	2	7318	f	1	\N	\N
2115	ITURREGUI	2	6557	f	1	\N	\N
2116	KILOMETRO 333	2	7400	f	1	\N	\N
2117	LA ESTRELLA	2	7403	f	1	\N	\N
2118	LA NARCISA	2	7403	f	1	\N	\N
2119	LA NAVARRA	2	7400	f	1	\N	\N
2120	LA PALMIRA	2	7403	f	1	\N	\N
2121	LA PROTEGIDA	2	6561	f	1	\N	\N
2122	LA PROVIDENCIA	2	7403	f	1	\N	\N
2123	LA TOMASA	2	7403	f	1	\N	\N
2124	LAS PIEDRITAS	2	7400	f	1	\N	\N
2125	LOMA NEGRA	2	7403	f	1	\N	\N
2126	MAPIS	2	6557	f	1	\N	\N
2127	MU	2	7404	f	1	\N	\N
2128	OLAVARRIA	2	7400	f	1	\N	\N
2129	POURTALE	2	7404	f	1	\N	\N
2130	PUEBLO NUEVO	2	7400	f	1	\N	\N
2131	RECALDE	2	6559	f	1	\N	\N
2132	ROCHA	2	7404	f	1	\N	\N
2133	SAN JACINTO	2	7400	f	1	\N	\N
2134	SAN JUAN	2	7401	f	1	\N	\N
2135	SANTA LUISA	2	7401	f	1	\N	\N
2136	SIERRA CHICA	2	7401	f	1	\N	\N
2137	SIERRAS BAYAS	2	7403	f	1	\N	\N
2138	TENIENTE CORONEL MI	2	7401	f	1	\N	\N
2139	VILLA MONICA	2	7318	f	1	\N	\N
2140	ABEL	2	6450	f	1	\N	\N
2141	ALAGON	2	6463	f	1	\N	\N
2142	ALBARI	2	6405	f	1	\N	\N
2143	ANCON	2	6451	f	1	\N	\N
2144	ASTURIAS	2	6469	f	1	\N	\N
2145	BARRIO OBRERO	2	6450	f	1	\N	\N
2146	CAMPO ARISTIMU	2	6474	f	1	\N	\N
2147	CAPITAN CASTRO	2	6461	f	1	\N	\N
2148	CHICLANA	2	6476	f	1	\N	\N
2149	EL RECADO	2	6474	f	1	\N	\N
2150	EL SANTIAGO	2	6463	f	1	\N	\N
2151	FRANCISCO MADERO	2	6472	f	1	\N	\N
2152	GNECCO	2	6451	f	1	\N	\N
2153	GUANACO	2	6476	f	1	\N	\N
2154	GIRONDO	2	6451	f	1	\N	\N
2155	INOCENCIO SOSA	2	6451	f	1	\N	\N
2156	JUAN JOSE PASO	2	6474	f	1	\N	\N
2157	LA COTORRA	2	6461	f	1	\N	\N
2158	LARRAMENDY	2	6451	f	1	\N	\N
2159	LAS JUANITAS	2	6476	f	1	\N	\N
2160	MAGDALA	2	6451	f	1	\N	\N
2161	MONES CAZON	2	6469	f	1	\N	\N
2162	NUEVA PLATA	2	6451	f	1	\N	\N
2163	PEDRO GAMEN	2	6451	f	1	\N	\N
2164	PEHUAJO	2	6450	f	1	\N	\N
2165	PUEBLO SAN ESTEBAN	2	6450	f	1	\N	\N
2166	ROVIRA	2	6450	f	1	\N	\N
2167	SAN BERNARDO	2	6476	f	1	\N	\N
2168	SANTA CECILIA CENTRO	2	6463	f	1	\N	\N
2169	SANTA CECILIA NORTE	2	6472	f	1	\N	\N
2170	SANTA CECILIA SUD	2	6450	f	1	\N	\N
2171	BOCAYUBA	2	6348	f	1	\N	\N
2172	DE BARY	2	6348	f	1	\N	\N
2173	INGENIERO THOMPSON	2	6337	f	1	\N	\N
2174	JOSE MARIA BLANCO	2	6409	f	1	\N	\N
2175	MARIA P MORENO	2	6337	f	1	\N	\N
2176	PEHUELCHES	2	6409	f	1	\N	\N
2177	PELLEGRINI	2	6346	f	1	\N	\N
2178	ACEVEDO	2	2717	f	1	\N	\N
2179	AGUAS CORRIENTES	2	2701	f	1	\N	\N
2180	ALMACEN CASTRO	2	2751	f	1	\N	\N
2181	ALMACEN PIATTI	2	2711	f	1	\N	\N
2182	BARRIO TROCHA	2	2700	f	1	\N	\N
2183	CABO SAN FERMIN	2	2703	f	1	\N	\N
2184	CAMPO BUENA VISTA	2	2700	f	1	\N	\N
2185	CHACRA EXPERIMENTAL INTA	2	2700	f	1	\N	\N
2186	COLONIA LA NENA	2	2751	f	1	\N	\N
2187	COLONIA LA VANGUARDIA	2	2711	f	1	\N	\N
2188	COLONIA LABORDEROY	2	2751	f	1	\N	\N
2189	COLONIA LOS TOLDOS	2	2751	f	1	\N	\N
2190	EL CARMEN	2	2754	f	1	\N	\N
2191	EL QUEMADO	2	2751	f	1	\N	\N
2192	EL SOCORRO	2	2715	f	1	\N	\N
2193	ESTANCIAS	2	2909	f	1	\N	\N
2194	FONTEZUELA	2	2700	f	1	\N	\N
2195	FRANCISCO AYERZA	2	2700	f	1	\N	\N
2196	GORNATTI	2	2717	f	1	\N	\N
2197	GUERRICO	2	2717	f	1	\N	\N
2198	HARAS EL CENTINELA	2	2701	f	1	\N	\N
2199	HOSPITAL SAN ANTONIO DE LA LLA	2	2700	f	1	\N	\N
2200	JUAN G PUJOL	2	2909	f	1	\N	\N
2201	JUANA A DE LA PE	2	2717	f	1	\N	\N
2202	LA CORA	2	2700	f	1	\N	\N
2203	LA MARGARITA	2	2715	f	1	\N	\N
2204	LA SARITA	2	2751	f	1	\N	\N
2205	LA VANGUARDIA	2	2715	f	1	\N	\N
2206	LA VIOLETA	2	2751	f	1	\N	\N
2207	LIERRA ADJEMIRO	2	2718	f	1	\N	\N
2208	LOPEZ MOLINARI	2	2718	f	1	\N	\N
2209	MAGUIRRE	2	2718	f	1	\N	\N
2210	MANANTIALES	2	2717	f	1	\N	\N
2211	MANANTIALES GRANDES	2	2700	f	1	\N	\N
2212	MANUEL OCAMPO	2	2713	f	1	\N	\N
2213	MANZO Y NI	2	2718	f	1	\N	\N
2214	MARIANO H ALFONZO	2	2718	f	1	\N	\N
2215	MARIANO BENITEZ	2	2701	f	1	\N	\N
2216	MUTTI	2	2909	f	1	\N	\N
2217	ORTIZ BASUALDO	2	2703	f	1	\N	\N
2218	PARAJE SANTA ROSA	2	2711	f	1	\N	\N
2219	PINZON	2	2703	f	1	\N	\N
2220	PUEBLO OTERO	2	2700	f	1	\N	\N
2221	PUJOL	2	2907	f	1	\N	\N
2222	RANCAGUA	2	2701	f	1	\N	\N
2223	SAN FEDERICO	2	2711	f	1	\N	\N
2224	SAN JUAN	2	2754	f	1	\N	\N
2225	SAN RAMON	2	2754	f	1	\N	\N
2226	SANTA RITA	2	2700	f	1	\N	\N
2227	SANTA TERESITA PERGAMINO	2	2701	f	1	\N	\N
2228	TAMBO NUEVO	2	2700	f	1	\N	\N
2229	URQUIZA	2	2718	f	1	\N	\N
2230	VILLA CENTENARIO	2	2700	f	1	\N	\N
2231	VILLA DA FONTE	2	2718	f	1	\N	\N
2232	VILLA GODOY	2	2700	f	1	\N	\N
2233	VILLA PROGRESO	2	2700	f	1	\N	\N
2234	CAMARON CHICO	2	7116	f	1	\N	\N
2235	CASALINS	2	7225	f	1	\N	\N
2236	DON VICENTE	2	7116	f	1	\N	\N
2237	EL ALBA	2	7225	f	1	\N	\N
2238	EL VENCE	2	7116	f	1	\N	\N
2239	LA ALCIRA	2	7116	f	1	\N	\N
2240	LA DESPIERTA	2	7116	f	1	\N	\N
2241	LA FLORIDA	2	7116	f	1	\N	\N
2242	LA LARGA NUEVA	2	7116	f	1	\N	\N
2243	LA LUZ	2	7225	f	1	\N	\N
2244	LA MASCOTA	2	7225	f	1	\N	\N
2245	LA PIEDRA	2	7116	f	1	\N	\N
2246	LA REFORMA	2	7110	f	1	\N	\N
2247	LA VICTORIA	2	7225	f	1	\N	\N
2248	LAS ACHIRAS	2	7116	f	1	\N	\N
2249	LAS CHILCAS	2	7116	f	1	\N	\N
2250	LAS TORTUGAS	2	7116	f	1	\N	\N
2251	PILA	2	7116	f	1	\N	\N
2252	PUENTE EL OCHENTA	2	7225	f	1	\N	\N
2253	REAL AUDIENCIA	2	7225	f	1	\N	\N
2254	SAN ANTONIO	2	7116	f	1	\N	\N
2255	SAN DANIEL	2	7116	f	1	\N	\N
2256	SAN ENRIQUE	2	7116	f	1	\N	\N
2257	ALMIRANTE IRIZAR	2	1629	f	1	\N	\N
2258	BARRIO SAN ALEJO	2	1629	f	1	\N	\N
2259	CARLOS LEMEE	2	2812	f	1	\N	\N
2260	DEL VISO	2	1669	f	1	\N	\N
2261	EMPALME	2	1633	f	1	\N	\N
2262	ESTABLECIMIENTO SAN MIGUEL	2	1629	f	1	\N	\N
2263	FATIMA ESTACION EMPALME	2	1633	f	1	\N	\N
2264	KILOMETRO 45	2	1635	f	1	\N	\N
2265	KILOMETRO 61	2	1629	f	1	\N	\N
2266	MANUEL ALBERTI	2	1667	f	1	\N	\N
2267	MANZANARES	2	1629	f	1	\N	\N
2268	MANZONE	2	1633	f	1	\N	\N
2269	PRESIDENTE DERQUI	2	1635	f	1	\N	\N
2270	TORO	2	1635	f	1	\N	\N
2271	VILLA AGUEDA	2	1629	f	1	\N	\N
2272	VILLA ASTOLFI	2	1633	f	1	\N	\N
2273	VILLA BUIDE	2	1629	f	1	\N	\N
2274	VILLA ROSA	2	1631	f	1	\N	\N
2275	VILLA SANTA MARIA	2	1629	f	1	\N	\N
2276	VILLA VERDE	2	1629	f	1	\N	\N
2277	ZELAYA	2	1627	f	1	\N	\N
2278	17 DE AGOSTO	2	8129	f	1	\N	\N
2279	ADELA SAENZ	2	8129	f	1	\N	\N
2280	ALDEA SAN ANDRES	2	8126	f	1	\N	\N
2281	AZOPARDO	2	8181	f	1	\N	\N
2282	BORDENAVE	2	8187	f	1	\N	\N
2283	COLONIA DR GDOR UDAONDO	2	8180	f	1	\N	\N
2284	COLONIA EL PINCEN	2	8181	f	1	\N	\N
2285	COLONIA HIPOLITO YRIGOYEN	2	8181	f	1	\N	\N
2286	COLONIA LA CATALINA	2	8136	f	1	\N	\N
2287	COLONIA LA VASCONGADA	2	8183	f	1	\N	\N
2288	COLONIA SANTA ROSA	2	8181	f	1	\N	\N
2289	DARREGUEIRA	2	8183	f	1	\N	\N
2290	DESVIO SAN ALEJO	2	8180	f	1	\N	\N
2291	EMPALME PIEDRA ECHADA	2	8117	f	1	\N	\N
2292	ERIZE	2	8181	f	1	\N	\N
2293	ESTELA	2	8127	f	1	\N	\N
2294	FELIPE SOLA	2	8129	f	1	\N	\N
2295	GENERAL RONDEAU	2	8124	f	1	\N	\N
2296	LA CELINA	2	8136	f	1	\N	\N
2297	LA COLORADA CHICA	2	8126	f	1	\N	\N
2298	LA EVA	2	8136	f	1	\N	\N
2299	LA POCHOLA	2	8124	f	1	\N	\N
2300	LA ROSALIA	2	8187	f	1	\N	\N
2301	LA SOMBRA	2	8136	f	1	\N	\N
2302	LA VASCONGADA	2	8181	f	1	\N	\N
2303	LOPEZ LECUBE	2	8117	f	1	\N	\N
2304	PIEDRA ANCHA	2	8117	f	1	\N	\N
2305	PUAN	2	8180	f	1	\N	\N
2306	RIVADEO	2	8127	f	1	\N	\N
2307	SAN ANDRES	2	8180	f	1	\N	\N
2308	SAN EMILIO	2	8136	f	1	\N	\N
2309	SAN GERMAN	2	8124	f	1	\N	\N
2310	SAN JOSE	2	8136	f	1	\N	\N
2311	TRES CUERVOS	2	8183	f	1	\N	\N
2312	VIBORAS	2	8180	f	1	\N	\N
2313	VILLA IRIS	2	8126	f	1	\N	\N
2314	BALNEARIO MAR CHIQUITA	2	7609	f	1	\N	\N
2315	BARRIO BATAN	2	7601	f	1	\N	\N
2316	BARRIO CHAPADMALAL	2	7605	f	1	\N	\N
2317	BARRIO EMIR RAMON JUAREZ	2	7600	f	1	\N	\N
2318	BARRIO GASTRONOMICO	2	7600	f	1	\N	\N
2319	BARRIO PUEBLO NUEVO	2	7600	f	1	\N	\N
2320	BARRIO TIERRA DE ORO	2	7600	f	1	\N	\N
2321	BARRIO TIRO FEDERAL	2	7600	f	1	\N	\N
2322	CAMET	2	7612	f	1	\N	\N
2323	COLONIA DE VAC CHAPADMALAL	2	7609	f	1	\N	\N
2324	EL BOQUERON	2	7601	f	1	\N	\N
2325	EL SOLDADO	2	7600	f	1	\N	\N
2326	HARAS CHAPADMALAL	2	7605	f	1	\N	\N
2327	LA PEREGRINA	2	7601	f	1	\N	\N
2328	LAGUNA DE LOS PADRES	2	7601	f	1	\N	\N
2329	LAGUNA DEL SOLDADO	2	7600	f	1	\N	\N
2330	LOS ORTIZ	2	7601	f	1	\N	\N
2331	PLAYA CHAPADMALAL	2	7609	f	1	\N	\N
2332	SIERRA DE LOS PADRES	2	7601	f	1	\N	\N
2333	VILLA VIGNOLO	2	7600	f	1	\N	\N
2334	AGUIRREZABALA	2	2915	f	1	\N	\N
2335	ALMACEN EL CRUCE	2	2751	f	1	\N	\N
2336	COLONIA LA INVERNADA	2	2751	f	1	\N	\N
2337	COLONIA LA NORIA	2	2751	f	1	\N	\N
2338	COLONIA LA REINA	2	2751	f	1	\N	\N
2339	COLONIA STEGMAN	2	2751	f	1	\N	\N
2340	COSTA BRAVA	2	2914	f	1	\N	\N
2341	EL JUPITER	2	2916	f	1	\N	\N
2342	EL PARAISO	2	2916	f	1	\N	\N
2343	HARAS EL OMBU	2	2916	f	1	\N	\N
2344	LA ESPERANZA	2	2915	f	1	\N	\N
2345	LA QUERENCIA	2	2912	f	1	\N	\N
2346	LAS BAHAMAS	2	2916	f	1	\N	\N
2347	PEREZ MILLAN	2	2933	f	1	\N	\N
2348	RAMALLO	2	2915	f	1	\N	\N
2349	SANTA TERESA	2	2912	f	1	\N	\N
2350	VILLA GRAL SAVIO EX SANCHEZ	2	2912	f	1	\N	\N
2351	VILLA RAMALLO EST FFCC	2	2914	f	1	\N	\N
2352	VILLA RAMALLO	2	2914	f	1	\N	\N
2353	CHAPALEUFU	2	7203	f	1	\N	\N
2354	COLMAN	2	7201	f	1	\N	\N
2355	EGA	2	7013	f	1	\N	\N
2356	EL CARMEN DE LANGUEYU	2	7203	f	1	\N	\N
2357	EL CHALAR	2	7201	f	1	\N	\N
2358	GALERA DE TORRES	2	7203	f	1	\N	\N
2359	LOMA NEGRA	2	7203	f	1	\N	\N
2360	LOMA PARTIDA	2	7203	f	1	\N	\N
2361	MAGALLANES	2	7151	f	1	\N	\N
2362	MIRANDA	2	7201	f	1	\N	\N
2363	PE	2	7225	f	1	\N	\N
2364	RAUCH	2	7203	f	1	\N	\N
2365	SAN JOSE	2	7203	f	1	\N	\N
2366	VILLA BURGOS	2	7203	f	1	\N	\N
2367	VILLA LOMA	2	7203	f	1	\N	\N
2368	VILLA SAN PEDRO	2	7203	f	1	\N	\N
2369	AMERICA	2	6237	f	1	\N	\N
2370	BADANO	2	6403	f	1	\N	\N
2371	CERRITO	2	6237	f	1	\N	\N
2372	COLONIA EL BALDE	2	6403	f	1	\N	\N
2373	CONDARCO	2	6233	f	1	\N	\N
2374	FORTIN OLAVARRIA	2	6403	f	1	\N	\N
2375	GONZALEZ MORENO	2	6239	f	1	\N	\N
2376	LA CAUTIVA	2	6403	f	1	\N	\N
2377	MERIDIANO VO	2	6239	f	1	\N	\N
2378	MIRA PAMPA	2	6403	f	1	\N	\N
2379	RIVADAVIA	2	6237	f	1	\N	\N
2380	ROOSEVELT	2	6403	f	1	\N	\N
2381	SAN MAURICIO	2	6239	f	1	\N	\N
2382	SANSINENA	2	6233	f	1	\N	\N
2383	SUNalphas_db_8j69LAD	2	6401	f	1	\N	\N
2384	VALENTIN GOMEZ	2	6401	f	1	\N	\N
2385	VILLA SENA	2	6403	f	1	\N	\N
2386	CARABELAS	2	2703	f	1	\N	\N
2387	COLONIA LA BEBA	2	6003	f	1	\N	\N
2388	4 DE NOVIEMBRE	2	2707	f	1	\N	\N
2389	EL JAGUEL	2	2707	f	1	\N	\N
2390	GUIDO SPANO	2	2707	f	1	\N	\N
2391	HARAS SAN JACINTO	2	2705	f	1	\N	\N
2392	HUNTER	2	2707	f	1	\N	\N
2393	KILOMETRO 36	2	2705	f	1	\N	\N
2394	LA BEBA	2	6003	f	1	\N	\N
2395	LA NACION	2	2707	f	1	\N	\N
2396	LAS SALADAS	2	2707	f	1	\N	\N
2397	LOS INDIOS	2	2709	f	1	\N	\N
2398	PIRUCO	2	2705	f	1	\N	\N
2399	PLUMACHO	2	2703	f	1	\N	\N
2400	RAFAEL OBLIGADO	2	6001	f	1	\N	\N
2401	ROBERTO CANO	2	2703	f	1	\N	\N
2402	ROJAS	2	2705	f	1	\N	\N
2403	SOL DE MAYO	2	2709	f	1	\N	\N
2404	VILLA PROGRESO	2	2705	f	1	\N	\N
2405	BARRIENTOS	2	7247	f	1	\N	\N
2406	CAMPO SABATE	2	7245	f	1	\N	\N
2407	CARLOS BEGUERIE	2	7247	f	1	\N	\N
2408	HARAS EL SALASO	2	7245	f	1	\N	\N
2409	JUAN ATUCHA	2	7245	f	1	\N	\N
2410	JUAN TRONCONI	2	7247	f	1	\N	\N
2411	LA PAZ	2	7245	f	1	\N	\N
2412	LA PAZ CHICA	2	7247	f	1	\N	\N
2413	LA REFORMA	2	7245	f	1	\N	\N
2414	LA RINCONADA	2	7245	f	1	\N	\N
2415	ROQUE PEREZ	2	7245	f	1	\N	\N
2416	SANTIAGO LARRE	2	7245	f	1	\N	\N
2417	ABRA DE HINOJO	2	8170	f	1	\N	\N
2418	ALTA VISTA	2	8170	f	1	\N	\N
2419	ARQUEDAS	2	8164	f	1	\N	\N
2420	ARROYO AGUAS BLANCAS	2	8174	f	1	\N	\N
2421	ARROYO CORTO	2	8172	f	1	\N	\N
2422	COLONIA SAN MARTIN	2	8164	f	1	\N	\N
2423	COLONIA SAN PEDRO	2	8164	f	1	\N	\N
2424	DUCOS	2	8170	f	1	\N	\N
2425	DUFAUR	2	8164	f	1	\N	\N
2426	ESPARTILLAR	2	8171	f	1	\N	\N
2427	GOYENA	2	8175	f	1	\N	\N
2428	LA SAUDADE	2	8174	f	1	\N	\N
2429	PIGUE	2	8170	f	1	\N	\N
2430	SAAVEDRA	2	8174	f	1	\N	\N
2431	SAN MARTIN DE TOURS	2	8164	f	1	\N	\N
2432	ALVAREZ DE TOLEDO	2	7267	f	1	\N	\N
2433	BARRIO VILLA SALADILLO	2	7260	f	1	\N	\N
2434	CAZON	2	7265	f	1	\N	\N
2435	DEL CARRIL	2	7265	f	1	\N	\N
2436	EL MANGRULLO	2	7260	f	1	\N	\N
2437	EMILIANO REYNOSO	2	7260	f	1	\N	\N
2438	ESTHER	2	7260	f	1	\N	\N
2439	GOBERNADOR ORTIZ DE ROSAS	2	7260	f	1	\N	\N
2440	JOSE SOJO	2	7260	f	1	\N	\N
2441	JUAN BLAQUIER	2	7267	f	1	\N	\N
2442	LA BARRANCOSA	2	7260	f	1	\N	\N
2443	LA CAMPANA	2	7260	f	1	\N	\N
2444	LA MARGARITA	2	7260	f	1	\N	\N
2445	LA RAZON	2	7260	f	1	\N	\N
2446	POLVAREDAS	2	7267	f	1	\N	\N
2447	SALADILLO	2	7260	f	1	\N	\N
2448	SALADILLO NORTE	2	7261	f	1	\N	\N
2449	SAN BENITO	2	7261	f	1	\N	\N
2450	TOLDOS VIEJOS	2	7267	f	1	\N	\N
2451	CAILOMUTA	2	6339	f	1	\N	\N
2452	ESTACION CAIOMUTA	2	6339	f	1	\N	\N
2453	GRACIARENA	2	6335	f	1	\N	\N
2454	QUENUMA	2	6335	f	1	\N	\N
2455	SALLIQUELO	2	6339	f	1	\N	\N
2456	ARROYO DULCE	2	2743	f	1	\N	\N
2457	BERDIER	2	2743	f	1	\N	\N
2458	CORONEL ISLE	2	2747	f	1	\N	\N
2459	EL RETIRO	2	2741	f	1	\N	\N
2460	GAHAN	2	2745	f	1	\N	\N
2461	INES INDART	2	2747	f	1	\N	\N
2462	KILOMETRO 187	2	2741	f	1	\N	\N
2463	LA INVENCIBLE	2	2745	f	1	\N	\N
2464	LAS CUATRO PUERTAS	2	2741	f	1	\N	\N
2465	MARCELINO UGARTE	2	2741	f	1	\N	\N
2466	MONROE	2	2743	f	1	\N	\N
2467	SALTO	2	2741	f	1	\N	\N
2468	TACUARI	2	2743	f	1	\N	\N
2469	VILLA SAN JOSE	2	2743	f	1	\N	\N
2470	AZCUENAGA	2	6721	f	1	\N	\N
2471	CUCULLU	2	6723	f	1	\N	\N
2472	ESPORA	2	6601	f	1	\N	\N
2473	FRANKLIN	2	6614	f	1	\N	\N
2474	HEAVY	2	6723	f	1	\N	\N
2475	KILOMETRO 108	2	6723	f	1	\N	\N
2476	KILOMETRO 125	2	6720	f	1	\N	\N
2477	LA FLORIDA	2	6720	f	1	\N	\N
2478	RUIZ SOLIS	2	6720	f	1	\N	\N
2479	SAN ANDRES DE GILES	2	6720	f	1	\N	\N
2480	SOLIS	2	2764	f	1	\N	\N
2481	TUYUTI	2	6721	f	1	\N	\N
2482	VILLA ESPIL	2	6712	f	1	\N	\N
2483	VILLA RUIZ	2	6705	f	1	\N	\N
2484	VILLA SAN ALBERTO	2	6720	f	1	\N	\N
2485	COLONIA LOS TRES USARIS	2	2760	f	1	\N	\N
2486	DUGGAN	2	2764	f	1	\N	\N
2487	FLAMENCO	2	2763	f	1	\N	\N
2488	PUENTE CASTEX	2	2760	f	1	\N	\N
2489	PUESTO DEL MEDIO	2	2763	f	1	\N	\N
2490	SAN ANTONIO DE ARECO	2	2760	f	1	\N	\N
2491	VAGUES	2	2764	f	1	\N	\N
2492	VILLA LIA	2	2761	f	1	\N	\N
2493	BALNEARIO CLAROMECO	2	7505	f	1	\N	\N
2494	COOPER	2	7639	f	1	\N	\N
2495	CRISTIANO MUERTO	2	7503	f	1	\N	\N
2496	DEFERRARI	2	7521	f	1	\N	\N
2497	EL CRISTIANO	2	7503	f	1	\N	\N
2498	LA BALLENA	2	7521	f	1	\N	\N
2499	LA FELICIANA	2	7503	f	1	\N	\N
2500	LA GAVIOTA	2	7521	f	1	\N	\N
2501	LOMA DEL INDIO	2	7521	f	1	\N	\N
2502	LOS MOLLES	2	7503	f	1	\N	\N
2503	OCHANDIO	2	7521	f	1	\N	\N
2504	SAN CAYETANO	2	7521	f	1	\N	\N
2505	SAN SEVERO	2	7521	f	1	\N	\N
2506	SANTA CATALINA	2	7503	f	1	\N	\N
2507	ACASSUSO	2	1640	f	1	\N	\N
2508	BECCAR	2	1643	f	1	\N	\N
2509	BOULOGNE	2	1609	f	1	\N	\N
2510	MARTINEZ	2	1640	f	1	\N	\N
2511	SAN ISIDRO	2	1642	f	1	\N	\N
2512	VILLA ADELINA	2	1607	f	1	\N	\N
2513	CAMPO FUNKE	2	7247	f	1	\N	\N
2514	FRANCISCO BERRA	2	7221	f	1	\N	\N
2515	FUNKE	2	7220	f	1	\N	\N
2516	GOYENECHE	2	7220	f	1	\N	\N
2517	GUARDIA DEL MONTE	2	7220	f	1	\N	\N
2518	KILOMETRO 128	2	7221	f	1	\N	\N
2519	KILOMETRO 88	2	7220	f	1	\N	\N
2520	LOS CERRILLOS	2	7226	f	1	\N	\N
2521	LOS EUCALIPTOS	2	7220	f	1	\N	\N
2522	SAN MIGUEL DEL MONTE	2	7220	f	1	\N	\N
2523	ZENON VIDELA DORNA	2	7226	f	1	\N	\N
2524	ALGARROBO	2	2935	f	1	\N	\N
2525	ARROYO BURGOS	2	2935	f	1	\N	\N
2526	COLONIA VELEZ	2	2933	f	1	\N	\N
2527	DOYLE	2	2935	f	1	\N	\N
2528	EL DESCANSO	2	2935	f	1	\N	\N
2529	EL ESPINILLO	2	2946	f	1	\N	\N
2530	GOBERNADOR CASTRO	2	2946	f	1	\N	\N
2531	INGENIERO MONETA	2	2935	f	1	\N	\N
2532	KILOMETRO 172	2	2935	f	1	\N	\N
2533	KILOMETRO 184	2	2946	f	1	\N	\N
2534	LA BOLSA	2	2933	f	1	\N	\N
2535	LA BUANA MOZA	2	2930	f	1	\N	\N
2536	LA MATILDE	2	2931	f	1	\N	\N
2537	LAS FLORES	2	2930	f	1	\N	\N
2538	OLIVEIRA CESAR	2	2931	f	1	\N	\N
2539	PARADA KILOMETRO 158	2	2935	f	1	\N	\N
2540	RIO TALA	2	2944	f	1	\N	\N
2541	RUTA 9 KILOMETRO 169 5	2	2930	f	1	\N	\N
2542	SAN PEDRO	2	2930	f	1	\N	\N
2543	SANTA LUCIA	2	2935	f	1	\N	\N
2544	VILLA DEPIETRI	2	2930	f	1	\N	\N
2545	VILLA LEANDRA	2	2946	f	1	\N	\N
2546	VILLA SARITA	2	2930	f	1	\N	\N
2547	VILLA TERESA	2	2944	f	1	\N	\N
2548	VILLAIGRILLO	2	2930	f	1	\N	\N
2549	VUELTA DE OBLIGADO	2	2931	f	1	\N	\N
2550	ALEJANDRO KORN	2	1864	f	1	\N	\N
2551	BARRIO SAN PABLO	2	1862	f	1	\N	\N
2552	BARRIO SANTA MAGDALENA	2	1862	f	1	\N	\N
2553	DOMSELAAR	2	1984	f	1	\N	\N
2554	EL PAMPERO	2	1865	f	1	\N	\N
2555	LA ARGENTINA	2	1865	f	1	\N	\N
2556	SAN VICENTE	2	1865	f	1	\N	\N
2557	CAPDEPONT	2	6612	f	1	\N	\N
2558	GENERAL RIVAS	2	6614	f	1	\N	\N
2559	HARAS LA ELVIRA	2	6612	f	1	\N	\N
2560	LA SARA	2	6612	f	1	\N	\N
2561	ROMAN BAEZ	2	6612	f	1	\N	\N
2562	SUIPACHA	2	6612	f	1	\N	\N
2563	ACEILAN	2	7003	f	1	\N	\N
2564	CANTERA AGUIRRE	2	7000	f	1	\N	\N
2565	CANTERA ALBION	2	7000	f	1	\N	\N
2566	CANTERA LA AURORA	2	7000	f	1	\N	\N
2567	CANTERA LA FEDERACION	2	7000	f	1	\N	\N
2568	CANTERA LA MOVEDIZA	2	7000	f	1	\N	\N
2569	CANTERA MONTE CRISTO	2	7000	f	1	\N	\N
2570	CANTERA SAN LUIS	2	7000	f	1	\N	\N
2571	CERRO DE LOS LEONES	2	7000	f	1	\N	\N
2572	DE LA CANAL	2	7013	f	1	\N	\N
2573	DESVIO AGUIRRE	2	7000	f	1	\N	\N
2574	EL GALLO	2	7000	f	1	\N	\N
2575	EMPALME CERRO CHATO	2	7000	f	1	\N	\N
2576	FULTON	2	7007	f	1	\N	\N
2577	GARDEY	2	7003	f	1	\N	\N
2578	IRAOLA	2	7009	f	1	\N	\N
2579	LA AURORA	2	7009	f	1	\N	\N
2580	LA AZOTEA	2	7007	f	1	\N	\N
2581	LA AZUCENA	2	7005	f	1	\N	\N
2582	LA NUMANCIA	2	7000	f	1	\N	\N
2583	LA PASTORA	2	7001	f	1	\N	\N
2584	LOS LEONES	2	7000	f	1	\N	\N
2585	MARIA IGNACIA	2	7003	f	1	\N	\N
2586	SAN PASCUAL	2	7007	f	1	\N	\N
2587	VELA	2	7003	f	1	\N	\N
2588	VILLA DAZA	2	7000	f	1	\N	\N
2589	VILLA DUFAU	2	7000	f	1	\N	\N
2590	VILLA GALICIA	2	7000	f	1	\N	\N
2591	VILLA ITALIA	2	7000	f	1	\N	\N
2592	ALTONA	2	7303	f	1	\N	\N
2593	CAMPO ROJAS	2	7303	f	1	\N	\N
2594	CROTTO	2	7307	f	1	\N	\N
2595	EL MIRADOR	2	7305	f	1	\N	\N
2596	EL SAUCE	2	7303	f	1	\N	\N
2597	LA ISABEL	2	7112	f	1	\N	\N
2598	LA PROTEGIDA	2	7311	f	1	\N	\N
2599	REQUENA	2	7307	f	1	\N	\N
2600	SAN ANDRES DE TAPALQUE	2	7305	f	1	\N	\N
2601	SAN BERNARDO	2	6561	f	1	\N	\N
2602	SANTA ROSA	2	7303	f	1	\N	\N
2603	TAPALQUE	2	7303	f	1	\N	\N
2604	UBALLES	2	7301	f	1	\N	\N
2605	VELLOSO	2	7305	f	1	\N	\N
2606	YERBAS	2	7303	f	1	\N	\N
2607	ESQUINA DE CROTTO	2	7100	f	1	\N	\N
2608	GENERAL CONESA	2	7101	f	1	\N	\N
2609	TORDILLO	2	7101	f	1	\N	\N
2610	BERRAONDO	2	8124	f	1	\N	\N
2611	CHASICO	2	8117	f	1	\N	\N
2612	EL CORTAPIE	2	8117	f	1	\N	\N
2613	ESTOMBA	2	8118	f	1	\N	\N
2614	FORTIN CHACO	2	8160	f	1	\N	\N
2615	FUERTE ARGENTINO	2	8160	f	1	\N	\N
2616	GARCIA DEL RIO	2	8162	f	1	\N	\N
2617	GLORIALDO	2	8129	f	1	\N	\N
2618	NUEVA ROMA	2	8117	f	1	\N	\N
2619	PELICURA	2	8117	f	1	\N	\N
2620	SALDUNGARAY	2	8166	f	1	\N	\N
2621	SIERRA DE LA VENTANA	2	8168	f	1	\N	\N
2622	TORNQUIST	2	8160	f	1	\N	\N
2623	TRES PICOS	2	8162	f	1	\N	\N
2624	30 DE AGOSTO	2	6405	f	1	\N	\N
2625	BARRIO INDIO TROMPA	2	6400	f	1	\N	\N
2626	BERUTI	2	6424	f	1	\N	\N
2627	CORAZZI	2	6405	f	1	\N	\N
2628	DUHAU	2	6405	f	1	\N	\N
2629	FRANCISCO DE VITORIA	2	6403	f	1	\N	\N
2630	FRANCISCO MAGNANO	2	6475	f	1	\N	\N
2631	GIRODIAS	2	6407	f	1	\N	\N
2632	LA CARRETA	2	6471	f	1	\N	\N
2633	LA MARGARITA	2	6471	f	1	\N	\N
2634	LA PORTE	2	6407	f	1	\N	\N
2635	LA ZANJA	2	6400	f	1	\N	\N
2636	LAGUNA REDONDA	2	6400	f	1	\N	\N
2637	LAS GUASQUITAS	2	6400	f	1	\N	\N
2638	LERTORA	2	6400	f	1	\N	\N
2639	MARI LAUQUEN	2	6400	f	1	\N	\N
2640	MARTIN FIERRO	2	6400	f	1	\N	\N
2641	PRIMERA JUNTA	2	6422	f	1	\N	\N
2642	SAN RAMON	2	6424	f	1	\N	\N
2643	SANTA INES	2	6471	f	1	\N	\N
2644	TRENQUE LAUQUEN	2	6400	f	1	\N	\N
2645	TRONGE	2	6407	f	1	\N	\N
2646	VILLA BRANDA	2	6471	f	1	\N	\N
2647	BALNEARIO OCEANO	2	7511	f	1	\N	\N
2648	BALNEARIO ORENSE	2	7511	f	1	\N	\N
2649	CLAUDIO C MOLINA	2	7515	f	1	\N	\N
2650	COPETONAS	2	7511	f	1	\N	\N
2651	EL BOMBERO	2	7507	f	1	\N	\N
2652	EL CARRETERO	2	7500	f	1	\N	\N
2653	EL TRIANGULO	2	7500	f	1	\N	\N
2654	ESTACION BARROW	2	7500	f	1	\N	\N
2655	EST SAN FRANCISCO BELLOQ	2	7505	f	1	\N	\N
2656	GENERAL VALDEZ	2	7503	f	1	\N	\N
2657	HUESO CLAVADO	2	7500	f	1	\N	\N
2658	LA HORQUETA	2	7500	f	1	\N	\N
2659	LA SORTIJA	2	7517	f	1	\N	\N
2660	LA TIGRA	2	7500	f	1	\N	\N
2661	LAS VAQUERIAS	2	7500	f	1	\N	\N
2662	LIN CALEL	2	7505	f	1	\N	\N
2663	MICAELA CASCALLARES	2	7507	f	1	\N	\N
2664	ORENSE	2	7503	f	1	\N	\N
2665	PASO DEL MEDANO	2	7511	f	1	\N	\N
2666	PIERINI	2	7517	f	1	\N	\N
2667	RETA	2	7511	f	1	\N	\N
2668	SAN FRANCISCO DE BELLOCQ	2	7505	f	1	\N	\N
2669	SAN MAYOL	2	7519	f	1	\N	\N
2670	TRES ARROYOS	2	7500	f	1	\N	\N
2671	VILLA CARUCHA	2	7505	f	1	\N	\N
2672	BAIGORRITA	2	6013	f	1	\N	\N
2673	CAMPO COLIQUEO	2	6015	f	1	\N	\N
2674	CAMPO LA TRIBU	2	6015	f	1	\N	\N
2675	CHANCAY	2	6017	f	1	\N	\N
2676	COLONIA LOS BOSQUES	2	6018	f	1	\N	\N
2677	COLONIA LOS HUESOS	2	6018	f	1	\N	\N
2678	COLONIA SAN FRANCISCO	2	6017	f	1	\N	\N
2679	EL RETIRO	2	6017	f	1	\N	\N
2680	GENERAL VIAMONTE	2	6015	f	1	\N	\N
2681	KILOMETRO 282	2	6017	f	1	\N	\N
2682	LA DELFINA	2	6017	f	1	\N	\N
2683	LA TRIBU	2	6015	f	1	\N	\N
2684	LOS BOSQUES	2	6018	f	1	\N	\N
2685	LOS HUESOS	2	6015	f	1	\N	\N
2686	LOS TOLDOS	2	6015	f	1	\N	\N
2687	QUIRNO COSTA	2	6018	f	1	\N	\N
2688	SAN EMILIO	2	6017	f	1	\N	\N
2689	SAN ROQUE	2	6017	f	1	\N	\N
2690	VILLA DELFINA	2	8000	f	1	\N	\N
2691	ZAVALIA	2	6018	f	1	\N	\N
2692	ALGARROBO	2	8136	f	1	\N	\N
2693	ARGERICH	2	8134	f	1	\N	\N
2694	BALNEARIO CHAPALCO	2	8132	f	1	\N	\N
2695	BALNEARIO SAN ANTONIO	2	8132	f	1	\N	\N
2696	CABEZA DE BUEY	2	8134	f	1	\N	\N
2697	COLONIA CUARENTA Y TRES	2	8136	f	1	\N	\N
2698	COLONIA LA MERCED	2	8105	f	1	\N	\N
2699	COLONIA MONTE LA PLATA	2	8144	f	1	\N	\N
2700	COLONIA LOS ALFALFARES	2	8132	f	1	\N	\N
2701	COLONIA OCAMPO	2	8134	f	1	\N	\N
2702	COLONIA PUEBLO RUSO	2	8144	f	1	\N	\N
2703	COLONIA SAN ENRIQUE	2	8132	f	1	\N	\N
2704	EL PARAISO	2	8144	f	1	\N	\N
2705	EL RINCON	2	8146	f	1	\N	\N
2706	FORTIN MERCEDES	2	8148	f	1	\N	\N
2707	HILARIO ASCASUBI	2	8142	f	1	\N	\N
2708	ISLA VERDE	2	8146	f	1	\N	\N
2709	JUAN COUSTE	2	8136	f	1	\N	\N
2710	KILOMETRO 697	2	8144	f	1	\N	\N
2711	LA BLANCA	2	8136	f	1	\N	\N
2712	LA CELIA	2	8144	f	1	\N	\N
2713	LA GLEVA	2	8134	f	1	\N	\N
2714	LA MASCOTA	2	8134	f	1	\N	\N
2715	LAGUNA CHASICO	2	8134	f	1	\N	\N
2716	LAS ESCOBAS	2	8134	f	1	\N	\N
2717	LAS ISLETAS	2	8148	f	1	\N	\N
2718	MAYOR BURATOVICH	2	8146	f	1	\N	\N
2719	MEDANOS	2	8132	f	1	\N	\N
2720	MONTES DE OCA	2	8136	f	1	\N	\N
2721	NICOLAS LEVALLE	2	8134	f	1	\N	\N
2722	OMBUCTA	2	8142	f	1	\N	\N
2723	PASO CRAMER	2	8134	f	1	\N	\N
2724	PEDRO LURO	2	8148	f	1	\N	\N
2725	PUERTO COLOMA	2	8142	f	1	\N	\N
2726	SALINAS CHICAS	2	8134	f	1	\N	\N
2727	SAN ADOLFO	2	8142	f	1	\N	\N
2728	TENIENTE ORIGONE	2	8144	f	1	\N	\N
2729	VILLA RIO CHICO	2	8146	f	1	\N	\N
2730	CORACEROS	2	6465	f	1	\N	\N
2731	EL TRIO	2	6467	f	1	\N	\N
2732	HENDERSON	2	6465	f	1	\N	\N
2733	HERRERA VEGAS	2	6557	f	1	\N	\N
2734	MARIA LUCILA	2	6467	f	1	\N	\N
2735	ALTO VERDE	2	2801	f	1	\N	\N
2736	ARROYO AGUILA NEGRA	2	2800	f	1	\N	\N
2737	ARROYO BOTIJA FALSA	2	2800	f	1	\N	\N
2738	ARROYO 	2	2800	f	1	\N	\N
2739	ARROYO NEGRO	2	2800	f	1	\N	\N
2740	ATUCHA	2	2808	f	1	\N	\N
2741	CANAL MARTIN IRIGOYEN	2	2800	f	1	\N	\N
2742	EL TATU	2	2801	f	1	\N	\N
2743	ESCALADA	2	2801	f	1	\N	\N
2744	FRIGORIFICO LAS PALMAS	2	2800	f	1	\N	\N
2745	LA PESQUERIA	2	2800	f	1	\N	\N
2746	LAS PALMAS	2	2806	f	1	\N	\N
2747	LIMA	2	2806	f	1	\N	\N
2748	VILLA ANGUS	2	2800	f	1	\N	\N
2749	VILLA CAPDEPONT	2	2800	f	1	\N	\N
2750	VILLA FLORIDA	2	2800	f	1	\N	\N
2751	VILLA FOX	2	2800	f	1	\N	\N
2752	VILLA MASSONI	2	2800	f	1	\N	\N
2753	VILLA MOSCONI	2	2800	f	1	\N	\N
2754	ZARATE	2	2800	f	1	\N	\N
2755	C.A.B.A.	1	0	t	1	\N	\N
2756	BASE AEREA TENIENTE MATIENZO	24	9411	f	1	\N	\N
2757	BASE AEREA VICECOMOD MARAMBIO	24	9411	f	1	\N	\N
2758	BASE EJERCITO ESPERANZA	24	9411	f	1	\N	\N
2759	BASE BELGRANO	24	9411	f	1	\N	\N
2760	BASE BELGRANO 3	24	9411	f	1	\N	\N
2761	BASE EJERCITO GRAL SAN MARTIN	24	9411	f	1	\N	\N
2762	BASE EJERCITO PRIMAVERA	24	9411	f	1	\N	\N
2763	BASE EJERCITO SOBRAL	24	9411	f	1	\N	\N
2764	DESTACAMENTO MELCHIOR	24	9411	f	1	\N	\N
2765	ESTACION CIENTIFICA ALTE BROWN	24	9411	f	1	\N	\N
2766	ISLA JOINVILLE	24	9411	f	1	\N	\N
2767	ISLA SHETLAND DEL SUR	24	9411	f	1	\N	\N
2768	ISLAS GEORGIAS DEL SUR	24	9411	f	1	\N	\N
2769	ISLAS ORCADAS DEL SUR	24	9411	f	1	\N	\N
2770	ISLA GRAN MALVINA	24	9409	f	1	\N	\N
2771	ISLA SOLEDAD	24	9409	f	1	\N	\N
2772	EL PARAMO	24	9420	f	1	\N	\N
2773	RIO GRANDE	24	9420	f	1	\N	\N
2774	SAN SEBASTIAN	24	9420	f	1	\N	\N
2775	SANTA INES	24	9420	f	1	\N	\N
2776	TOLHUIN	24	9420	f	1	\N	\N
2777	ISLA DE LOS ESTADOS	24	9410	f	1	\N	\N
2778	USHUAIA	24	9410	t	1	\N	\N
2779	9 DE ABRIL	2	1776	f	1	\N	\N
2780	EL JAGUEL	2	1842	f	1	\N	\N
2781	LUIS GUILLON	2	1838	f	1	\N	\N
2782	AGUADA DE GUERRA	22	8424	f	1	\N	\N
2783	AGUADA DE PIEDRA	22	8422	f	1	\N	\N
2784	ANECON CHICO	22	8418	f	1	\N	\N
2785	ANECON GRANDE	22	8416	f	1	\N	\N
2786	ATRAICO	22	8418	f	1	\N	\N
2787	BARRIL NIYEO	22	8422	f	1	\N	\N
2788	CALTRAUNA	22	8424	f	1	\N	\N
2789	CARRILAUQUEN	22	8418	f	1	\N	\N
2790	CERRO ABANICO	22	8424	f	1	\N	\N
2791	CHAIFUL	22	8418	f	1	\N	\N
2792	CHICHIHUAO	22	8422	f	1	\N	\N
2793	CLEMENTE ONELLI	22	8416	f	1	\N	\N
2794	COLI TORO	22	8418	f	1	\N	\N
2795	EL CAIN	22	8422	f	1	\N	\N
2796	EL CHEIFUL	22	8418	f	1	\N	\N
2797	EL MOLIGUE	22	8418	f	1	\N	\N
2798	EMPALME KILOMETRO 648	22	8418	f	1	\N	\N
2799	FITA RUIN	22	8418	f	1	\N	\N
2800	HUAN LUAN	22	8418	f	1	\N	\N
2801	INGENIERO JACOBACCI	22	8418	f	1	\N	\N
2802	INGENIERO ZIMMERMANN RESTA	22	8416	f	1	\N	\N
2803	LA ESPERANZA	22	8534	f	1	\N	\N
2804	LA RINCONADA	22	8424	f	1	\N	\N
2805	LAGUNITA	22	8424	f	1	\N	\N
2806	LENZANIYEN	22	8424	f	1	\N	\N
2807	LOMA BLANCA	22	8424	f	1	\N	\N
2808	LOS JUNCOS	22	8422	f	1	\N	\N
2809	LOS MANANTIALES	22	8422	f	1	\N	\N
2810	LOS MENUCOS	22	8424	f	1	\N	\N
2811	MANCULLIQUE	22	8422	f	1	\N	\N
2812	MAQUINCHAO	22	8422	f	1	\N	\N
2813	NILUAN	22	8422	f	1	\N	\N
2814	OJOS DE AGUA EMBARCADERO FCGB	22	8418	f	1	\N	\N
2815	PRAHUANIYEU	22	8424	f	1	\N	\N
2816	QUETREQUILE	22	8418	f	1	\N	\N
2817	RUCU LUAN	22	8422	f	1	\N	\N
2818	TROMENIYEU	22	8422	f	1	\N	\N
2819	VACA LAUQUEN	22	8422	f	1	\N	\N
2820	YUQUINCHE	22	8418	f	1	\N	\N
2821	COMI CO	22	8424	f	1	\N	\N
2822	CONA NIYEU	22	8521	f	1	\N	\N
2823	FALCKNER	22	8534	f	1	\N	\N
2824	GANZU LAUQUEN	22	8424	f	1	\N	\N
2825	YAMINUE	22	8534	f	1	\N	\N
2826	MINISTRO RAMOS MEXIA	22	8534	f	1	\N	\N
2827	SIERRA COLORADA	22	8534	f	1	\N	\N
2828	TRENETA	22	8534	f	1	\N	\N
2829	AGUADA DEL LORO	22	8520	f	1	\N	\N
2830	BALNEARIO EL CONDOR	22	8501	f	1	\N	\N
2831	CHINA MUERTA	22	8504	f	1	\N	\N
2832	EL DIQUE	22	8500	f	1	\N	\N
2833	GENERAL LIBORIO BERNAL	22	8500	f	1	\N	\N
2834	GUARDIA MITRE	22	8505	f	1	\N	\N
2835	LA LOBERIA	22	8501	f	1	\N	\N
2836	LA MESETA	22	8500	f	1	\N	\N
2837	LA PRIMAVERA	22	8520	f	1	\N	\N
2838	LAGUNA DEL BARRO	22	8514	f	1	\N	\N
2839	MATA NEGRA	22	8500	f	1	\N	\N
2840	NUEVO LEON	22	8514	f	1	\N	\N
2841	PLAYA BONITA	22	8400	f	1	\N	\N
2842	PRIMERA ANGOSTURA	22	8505	f	1	\N	\N
2843	SAN JAVIER	22	8501	f	1	\N	\N
2844	SAUCE BLANCO	22	8505	f	1	\N	\N
2845	VIEDMA	22	8500	f	1	\N	\N
2846	BAJO RICO	22	8360	f	1	\N	\N
2847	BENJAMIN ZORRILLA	22	8360	f	1	\N	\N
2848	CHELFORO	22	8366	f	1	\N	\N
2849	CHIMPAY	22	8364	f	1	\N	\N
2850	CHOELE CHOEL	22	8360	f	1	\N	\N
2851	COLONIA JOSEFA	22	8363	f	1	\N	\N
2852	CORONEL BELISLE	22	8364	f	1	\N	\N
2853	DARWIN	22	8364	f	1	\N	\N
2854	ESTANCIA LAS JULIAS	22	8363	f	1	\N	\N
2855	FORTIN UNO	22	8360	f	1	\N	\N
2856	ISLA CHICA	22	8363	f	1	\N	\N
2857	ISLA GRANDE	22	8361	f	1	\N	\N
2858	JAG	22	8520	f	1	\N	\N
2859	LA ELVIRA	22	8360	f	1	\N	\N
2860	LA JULIA	22	8363	f	1	\N	\N
2861	LA SARA	22	8360	f	1	\N	\N
2862	LAGUNA DE LA PRUEBA	22	8520	f	1	\N	\N
2863	LAMARQUE	22	8363	f	1	\N	\N
2864	LOS MOLINOS	22	8360	f	1	\N	\N
2865	LUIS BELTRAN	22	8361	f	1	\N	\N
2866	MARIA CRISTINA	22	8360	f	1	\N	\N
2867	NEGRO MUERTO	22	8360	f	1	\N	\N
2868	PASO LEZCANO	22	8361	f	1	\N	\N
2869	PASO PIEDRA	22	8360	f	1	\N	\N
2870	POMONA	22	8363	f	1	\N	\N
2871	PUESTO FARIA	22	8360	f	1	\N	\N
2872	RINCONADA	22	8360	f	1	\N	\N
2873	SALITRAL NEGRO	22	8363	f	1	\N	\N
2874	SANTA GENOVEVA	22	8363	f	1	\N	\N
2875	SANTA GREGORIA	22	8364	f	1	\N	\N
2876	SANTA NICOLASA	22	8364	f	1	\N	\N
2877	SAUCE BLANCO	22	8360	f	1	\N	\N
2878	6 DE OCTUBRE	22	8134	f	1	\N	\N
2879	COSTA DEL RIO AZUL	22	8430	f	1	\N	\N
2880	EL BOLSON	22	8430	f	1	\N	\N
2881	EL CONDOR ESTANCIA	22	8400	f	1	\N	\N
2882	EL FOYEL	22	8401	f	1	\N	\N
2883	EL MANSO	22	8430	f	1	\N	\N
2884	LAGUNA FRIAS	22	8411	f	1	\N	\N
2885	CASCADA LOS CANTAROS	22	8411	f	1	\N	\N
2886	LAGUNA LOS JUNCOS	22	8400	f	1	\N	\N
2887	LOS REPOLLOS	22	8430	f	1	\N	\N
2888	MALLIN AHOGADO	22	8430	f	1	\N	\N
2889	PUERTO BLEST	22	8411	f	1	\N	\N
2890	PUERTO OJO DE AGUA	22	8409	f	1	\N	\N
2891	PUERTO TIGRE ISLA VICTORIA	22	8400	f	1	\N	\N
2892	RIO VILLEGAS	22	8401	f	1	\N	\N
2893	SAN RAMON	22	8416	f	1	\N	\N
2894	VILLA MASCARDI	22	8401	f	1	\N	\N
2895	VILLA TURISMO	22	8430	f	1	\N	\N
2896	BOCA DE LA TRAVESIA	22	8505	f	1	\N	\N
2897	CHOCORI	22	8503	f	1	\N	\N
2898	COLONIA GENERAL FRIAS	22	8501	f	1	\N	\N
2899	COLONIA LA LUISA	22	8503	f	1	\N	\N
2900	COLONIA SAN JUAN	22	8503	f	1	\N	\N
2901	CORONEL FRANCISCO SOSA	22	8503	f	1	\N	\N
2902	EL PORVENIR	22	8503	f	1	\N	\N
2903	GENERAL CONESA	22	8503	f	1	\N	\N
2904	INGENIO SAN LORENZO	22	8503	f	1	\N	\N
2905	LA CAROLINA	22	8503	f	1	\N	\N
2906	LA FLECHA	22	8503	f	1	\N	\N
2907	LAGUNA CORTES	22	8520	f	1	\N	\N
2908	LUIS M ZAGAGLIA	22	8503	f	1	\N	\N
2909	NUEVA CAROLINA	22	8503	f	1	\N	\N
2910	PUESTO GAVI	22	8503	f	1	\N	\N
2911	RINCON DE GASTRE	22	8503	f	1	\N	\N
2912	SAN JUAN	22	8503	f	1	\N	\N
2913	SAN LORENZO	22	8503	f	1	\N	\N
2914	SAN SIMON	22	8503	f	1	\N	\N
2915	SEGUNDA ANGOSTURA	22	8501	f	1	\N	\N
2916	TRAVESIA CASTRO	22	8503	f	1	\N	\N
2917	TTE GRAL EUSTAQUIO FRIAS	22	8501	f	1	\N	\N
2918	AGUADA GUZMAN	22	8333	f	1	\N	\N
2919	ALANITOS	22	8333	f	1	\N	\N
2920	BARDA COLORADA	22	8333	f	1	\N	\N
2921	CANLLEQUIN	22	8417	f	1	\N	\N
2922	CARRI YEGUA	22	8417	f	1	\N	\N
2923	CERRO POLICIA	22	8333	f	1	\N	\N
2924	CHASICO	22	8417	f	1	\N	\N
2925	CURA LAUQUEN	22	8417	f	1	\N	\N
2926	EL CACIQUE	22	8417	f	1	\N	\N
2927	EL CAMARURO	22	8417	f	1	\N	\N
2928	EL GAUCHO POBRE	22	8417	f	1	\N	\N
2929	EL JARDINERO	22	8417	f	1	\N	\N
2930	HUA MICHE	22	8417	f	1	\N	\N
2931	JITA RUSIA	22	8417	f	1	\N	\N
2932	KILI MALAL	22	8417	f	1	\N	\N
2933	LA ANGOSTURA	22	8417	f	1	\N	\N
2934	LA CHILENA	22	8417	f	1	\N	\N
2935	LA CRIOLLITA	22	8417	f	1	\N	\N
2936	LA ESTRELLA	22	8417	f	1	\N	\N
2937	LA EXCURRA	22	8417	f	1	\N	\N
2938	LA MIMOSA	22	8417	f	1	\N	\N
2939	LA PORTE	22	8417	f	1	\N	\N
2940	LA RUBIA	22	8417	f	1	\N	\N
2941	LA VENCEDORA	22	8417	f	1	\N	\N
2942	LANQUI	22	8417	f	1	\N	\N
2943	LAS MELLIZAS	22	8417	f	1	\N	\N
2944	LONCO VACA	22	8417	f	1	\N	\N
2945	LOS COSTEROS	22	8417	f	1	\N	\N
2946	LOS PIRINEOS	22	8417	f	1	\N	\N
2947	LOS QUEBRACHOS	22	8417	f	1	\N	\N
2948	MENCUE	22	8417	f	1	\N	\N
2949	MICHIHUAO	22	8417	f	1	\N	\N
2950	MULANILLO	22	8417	f	1	\N	\N
2951	NAUPA HUEN	22	8313	f	1	\N	\N
2952	PALENQUE NIYEU	22	8417	f	1	\N	\N
2953	PILAHUE	22	8417	f	1	\N	\N
2954	PLANICIE DE JAGUELITO	22	8333	f	1	\N	\N
2955	QUEMPU NIYEU	22	8332	f	1	\N	\N
2956	SANTA ELENA	22	8417	f	1	\N	\N
2957	TRICACO	22	8332	f	1	\N	\N
2958	VALLE AZUL	22	8336	f	1	\N	\N
2959	AGUADA DE LOS PAJARITOS	22	8301	f	1	\N	\N
2960	AGUARA	22	8307	f	1	\N	\N
2961	ALLEN	22	8328	f	1	\N	\N
2962	BARDA DEL MEDIO	22	8305	f	1	\N	\N
2963	BARRIO NORTE	22	8328	f	1	\N	\N
2964	CATRIEL	22	8307	f	1	\N	\N
2965	CERVANTES	22	8326	f	1	\N	\N
2966	CHICHINALES	22	8326	f	1	\N	\N
2967	CINCO SALTOS	22	8303	f	1	\N	\N
2968	CIPOLLETTI	22	8324	f	1	\N	\N
2969	COLONIA ALTE GUERRICO	22	8307	f	1	\N	\N
2970	COLONIA EL MANZANO	22	8305	f	1	\N	\N
2971	COLONIA REGINA	22	8336	f	1	\N	\N
2972	COLONIA RUSA	22	8332	f	1	\N	\N
2973	CONTRALMIRANTE CORDERO	22	8301	f	1	\N	\N
2974	CONTRALMIRANTE M GUERRICO	22	8328	f	1	\N	\N
2975	CORONEL JUAN JOSE GOMEZ	22	8333	f	1	\N	\N
2976	CORONEL VIDAL	22	8305	f	1	\N	\N
2977	COS ZAURES	22	8307	f	1	\N	\N
2978	CUATRO ESQUINAS	22	8324	f	1	\N	\N
2979	CUENCA VIDAL	22	8301	f	1	\N	\N
2980	EL CUY	22	8333	f	1	\N	\N
2981	EL MANZANO	22	8328	f	1	\N	\N
2982	FERRI	22	8301	f	1	\N	\N
2983	GENERAL ENRIQUE GODOY	22	8336	f	1	\N	\N
2984	GENERAL FERNANDEZ ORO	22	8324	f	1	\N	\N
2985	GENERAL ROCA	22	8332	f	1	\N	\N
2986	INGENIERO HUERGO	22	8334	f	1	\N	\N
2987	IRIS	22	8324	f	1	\N	\N
2988	KILOMETRO 1218	22	8305	f	1	\N	\N
2989	LA ALIANZA	22	8324	f	1	\N	\N
2990	LA EMILIA	22	8324	f	1	\N	\N
2991	LA ESMERALDA	22	8324	f	1	\N	\N
2992	LA ESTANCIA VIEJA	22	8324	f	1	\N	\N
2993	LA LUCINDA	22	8324	f	1	\N	\N
2994	LAGO PELLEGRINI	22	8305	f	1	\N	\N
2995	LOS SAUCES	22	8307	f	1	\N	\N
2996	MAINQUE	22	8326	f	1	\N	\N
2997	PADRE ALEJANDRO STEFANELLI	22	8332	f	1	\N	\N
2998	PASO CORDOVA	22	8333	f	1	\N	\N
2999	PE	22	8307	f	1	\N	\N
3000	SAN JORGE	22	8324	f	1	\N	\N
3001	SARGENTO VIDAL	22	8305	f	1	\N	\N
3002	TERCERA ZONA	22	8336	f	1	\N	\N
3003	VALLE DE LOS ALAMOS	22	8307	f	1	\N	\N
3004	VILLA ALBERDI	22	8336	f	1	\N	\N
3005	VILLA REGINA	22	8336	f	1	\N	\N
3006	ARROYO LAS MINAS	22	8415	f	1	\N	\N
3007	CERRO MESA	22	8415	f	1	\N	\N
3008	CHACALHUA RUCA	22	8415	f	1	\N	\N
3009	CHACAY HUARRUCA	22	8415	f	1	\N	\N
3010	CHENQUENIYEU	22	8412	f	1	\N	\N
3011	CHURQUI	22	8412	f	1	\N	\N
3012	CORRAL DE LOS PINOS	22	8412	f	1	\N	\N
3013	EL PANTANOSO	22	8412	f	1	\N	\N
3014	FITALANCAO	22	8415	f	1	\N	\N
3015	FITAMICHE	22	8415	f	1	\N	\N
3016	FITATIMEN	22	8415	f	1	\N	\N
3017	LAS BAYAS	22	8412	f	1	\N	\N
3018	MAMUEL CHOIQUE	22	8415	f	1	\N	\N
3019		22	8415	f	1	\N	\N
3020	PORTEZUELO	22	8415	f	1	\N	\N
3021	REPOLLOS	22	8415	f	1	\N	\N
3022	RIO CHICO	22	8415	f	1	\N	\N
3023	CORONEL EUGENIO DEL BUSTO	22	8138	f	1	\N	\N
3024	JUAN DE GARAY	22	8138	f	1	\N	\N
3025	LA ADELA	22	8138	f	1	\N	\N
3026	LA MARIA INES	22	8138	f	1	\N	\N
3027	PICHI MAHUIDA	22	8138	f	1	\N	\N
3028	RIO COLORADO	22	8138	f	1	\N	\N
3029	SAN LEON	22	8138	f	1	\N	\N
3030	ARROYO BLANCO	22	8403	f	1	\N	\N
3031	ARROYO CHACAY	22	8401	f	1	\N	\N
3032	CA	22	8416	f	1	\N	\N
3033	CA	22	8417	f	1	\N	\N
3034	CA	22	8412	f	1	\N	\N
3035	CARHUE	22	8412	f	1	\N	\N
3036	CASA QUEMADA	22	8412	f	1	\N	\N
3037	CERRO ALTO	22	8403	f	1	\N	\N
3038	COMALLO	22	8416	f	1	\N	\N
3039	COMALLO ABAJO	22	8416	f	1	\N	\N
3040	COQUELEN	22	8416	f	1	\N	\N
3041	CORRALITO	22	8403	f	1	\N	\N
3042	COSTAS DEL PICHI LEUFU	22	8412	f	1	\N	\N
3043	DINA HUAPI	22	8402	f	1	\N	\N
3044	LA QUEBRADA	22	8412	f	1	\N	\N
3045	MENUCO VACA MUERTA	22	8412	f	1	\N	\N
3046	NENEO RUCA	22	8416	f	1	\N	\N
3047		22	8400	f	1	\N	\N
3048	PANQUEHUAO	22	8412	f	1	\N	\N
3049	PASO CHACABUCO	22	8401	f	1	\N	\N
3050	PASO DE LOS MOLLES	22	8412	f	1	\N	\N
3051	PASO DEL LIMAY	22	8403	f	1	\N	\N
3052	PASO FLORES	22	8403	f	1	\N	\N
3053	PASO MIRANDA	22	8403	f	1	\N	\N
3054	PERITO MORENO	22	8416	f	1	\N	\N
3055	PERITO MORENO ESTACION FCGR	22	8400	f	1	\N	\N
3056	PICHI LEUFU	22	8412	f	1	\N	\N
3057	PICHI LEUFU ABAJO	22	8412	f	1	\N	\N
3058	PICHI LEUFU ARRIBA	22	8412	f	1	\N	\N
3059	PILCANIYEU	22	8412	f	1	\N	\N
3060	PILQUINIYEU DEL LIMAY	22	8412	f	1	\N	\N
3061	PILQUINIYEU	22	8416	f	1	\N	\N
3062	QUINTA PANAL	22	8416	f	1	\N	\N
3063	RAYHUAO	22	8412	f	1	\N	\N
3064	SAN PEDRO	22	8412	f	1	\N	\N
3065	TRES OJOS DE AGUAS	22	8416	f	1	\N	\N
3066	VILLA LLANQUIN	22	8401	f	1	\N	\N
3067	ARROYO SALADO	22	8532	f	1	\N	\N
3068	ARROYO VERDE	22	8521	f	1	\N	\N
3069	BAJO DEL GUALICHO	22	8520	f	1	\N	\N
3070	BALNEARIO LAS GRUTAS	22	8521	t	1	\N	\N
3071	CINCO CHA	22	8520	f	1	\N	\N
3072	LA BOMBILLA	22	8520	f	1	\N	\N
3073	LAGUNA DEL MONTE	22	8514	f	1	\N	\N
3074	PERCY H SCOTT	22	8520	f	1	\N	\N
3075	POZO SALADO	22	8514	f	1	\N	\N
3076	PUERTO SAN ANTONIO ESTE	22	8521	f	1	\N	\N
3077	SACO VIEJO	22	8514	f	1	\N	\N
3078	SAN ANTONIO OESTE	22	8520	f	1	\N	\N
3079	SIERRA GRANDE	22	8532	f	1	\N	\N
3080	AGUADA CECILIO	22	8534	f	1	\N	\N
3081	ARROYO DE LA VENTANA	22	8521	f	1	\N	\N
3082	ARROYO LOS BERROS	22	8521	f	1	\N	\N
3083	ARROYO TEMBRADO	22	8521	f	1	\N	\N
3084	CAMPANA MAHUIDA	22	8532	f	1	\N	\N
3085	CHIPAUQUIL	22	8536	f	1	\N	\N
3086	EL SALADO	22	8536	f	1	\N	\N
3087	MUSTERS	22	8536	f	1	\N	\N
3088	NAHUEL NIYEU	22	8536	f	1	\N	\N
3089	PAJA ALTA	22	8536	f	1	\N	\N
3090	PUNTA DE AGUA	22	8536	f	1	\N	\N
3091	SIERRA DE LA VENTANA	22	8521	f	1	\N	\N
3092	SIERRA PAILEMAN	22	8521	f	1	\N	\N
3093	TENIENTE MAZA ESTACION FCGR	22	8534	f	1	\N	\N
3094	VALCHETA	22	8536	f	1	\N	\N
3095	VILLA MANZANO	22	8308	f	1	\N	\N
3096	MENDOZA	8	5500	t	1	\N	\N
3097	GODOY CRUZ	8	5501	f	1	\N	\N
3098	SAN FRANCISCO DEL MONTE	8	5503	f	1	\N	\N
3099	CANALEJAS	8	5636	f	1	\N	\N
3100	BOWEN	8	5634	f	1	\N	\N
3101	CARMENSA	8	5621	f	1	\N	\N
3102	CERRO NEVADO	8	5621	f	1	\N	\N
3103	COCHICO	8	5621	f	1	\N	\N
3104	COLONIA ALVEAR	8	5632	f	1	\N	\N
3105	COLONIA ALVEAR OESTE	8	5632	f	1	\N	\N
3106	COLONIA BOUQUET	8	5632	f	1	\N	\N
3107	COSTA DEL DIAMANTE	8	5637	f	1	\N	\N
3108	EL ARBOLITO	8	5636	f	1	\N	\N
3109	EL BANDERON	8	5634	f	1	\N	\N
3110	EL CEIBO	8	5621	f	1	\N	\N
3111	EL JUNCALITO	8	5620	f	1	\N	\N
3112	EL NEVADO	8	5620	f	1	\N	\N
3113	EL RETIRO	8	5632	f	1	\N	\N
3114	GASPAR CAMPOS	8	5609	f	1	\N	\N
3115	GENERAL ALVEAR	8	5620	f	1	\N	\N
3116	GOICO	8	5609	f	1	\N	\N
3117	JAIME PRATS	8	5623	f	1	\N	\N
3118	KILOMETRO 56	8	5620	f	1	\N	\N
3119	KILOMETRO 882	8	5620	f	1	\N	\N
3120	KILOMETRO 884	8	5634	f	1	\N	\N
3121	LA ADELINA	8	5634	f	1	\N	\N
3122	LA ESCANDINAVA	8	5634	f	1	\N	\N
3123	LA MARZOLINA	8	5632	f	1	\N	\N
3124	LA MONTILLA	8	5634	f	1	\N	\N
3125	LA MORA	8	5636	f	1	\N	\N
3126	LA POMONA	8	5620	f	1	\N	\N
3127	LA VARITA	8	5634	f	1	\N	\N
3128	LOS ANGELES	8	5634	f	1	\N	\N
3129	LOS CAMPAMENTOS	8	5634	f	1	\N	\N
3130	LOS COMPARTOS	8	5621	f	1	\N	\N
3131	MEDIA LUNA	8	6279	f	1	\N	\N
3132	OVEJERIA	8	5637	f	1	\N	\N
3133	PAMPA DEL TIGRE	8	5637	f	1	\N	\N
3134	POSTE DE FIERRO	8	5621	f	1	\N	\N
3135	PUEBLO LUNA	8	5632	f	1	\N	\N
3136	SAN PEDRO DEL ATUEL	8	5621	f	1	\N	\N
3137	TAMBITO	8	5621	f	1	\N	\N
3138	VILLA COMPARTO	8	5620	f	1	\N	\N
3139	ALTO DEL SALVADOR	8	5570	f	1	\N	\N
3140	BARRIO VILLA ADELA	8	5584	f	1	\N	\N
3141	BUEN ORDEN	8	5570	f	1	\N	\N
3142	CARRIL NORTE	8	5582	f	1	\N	\N
3143	CHAPANAY	8	5589	f	1	\N	\N
3144	CHIVILCOY	8	5571	f	1	\N	\N
3145	COLONIA LAMBARE	8	5571	f	1	\N	\N
3146	COLONIA REINA	8	5584	f	1	\N	\N
3147	EL ALTO SALVADOR	8	5571	f	1	\N	\N
3148	EL CENTRAL	8	5589	f	1	\N	\N
3149	EL DIVISADERO	8	5589	f	1	\N	\N
3150	EL 	8	5589	f	1	\N	\N
3151	ESPINO	8	5571	f	1	\N	\N
3152	GURRUCHAGA	8	5584	f	1	\N	\N
3153	LA CHIMBA	8	5589	f	1	\N	\N
3154	LA PASTORAL	8	5582	f	1	\N	\N
3155	LAS COLONIAS	8	5571	f	1	\N	\N
3156	LOS OLMOS	8	5571	f	1	\N	\N
3157	MONTE CASEROS	8	5571	f	1	\N	\N
3158	PALMIRA	8	5584	f	1	\N	\N
3159	REINA	8	5584	f	1	\N	\N
3160	REYES	8	5589	f	1	\N	\N
3161	TRES PORTE	8	5589	f	1	\N	\N
3162	VILLA CENTENARIO	8	5570	f	1	\N	\N
3163	VILLA DEL CARMEN	8	5570	f	1	\N	\N
3164	COMPUERTAS NEGRAS	8	5632	f	1	\N	\N
3165	CORRAL DE LORCA	8	5637	f	1	\N	\N
3166	CHIMBA	8	5584	f	1	\N	\N
3167	LOS EUCALIPTOS	8	5582	f	1	\N	\N
3168	BERMEJO	8	5533	f	1	\N	\N
3169	BUENA NUEVA	8	5523	f	1	\N	\N
3170	BUENA VISTA	8	5525	f	1	\N	\N
3171	CA	8	5519	f	1	\N	\N
3172	CANAL PESCARA	8	5525	f	1	\N	\N
3173	CAPILLA DEL ROSARIO	8	5523	f	1	\N	\N
3174	DORREGO	8	5519	f	1	\N	\N
3175	EL SAUCE	8	5533	f	1	\N	\N
3176	JESUS NAZARENO	8	5523	f	1	\N	\N
3177	PRIMAVERA	8	5525	f	1	\N	\N
3178	RODEO DE LA CRUZ	8	5525	f	1	\N	\N
3179	VILLA LOS CORRALITOS	8	5527	f	1	\N	\N
3180	VILLA NUEVA DE GUAYMALLEN	8	5521	f	1	\N	\N
3181	COLONIA SANTA TERESA	8	5527	f	1	\N	\N
3182	COLONIA SEGOVIA	8	5525	f	1	\N	\N
3183	LA PRIMAVERA	8	5527	f	1	\N	\N
3184	LIMON	8	5533	f	1	\N	\N
3185	LOS CORREDORES	8	5521	f	1	\N	\N
3186	NUEVA CIUDAD	8	5519	f	1	\N	\N
3187	PARADERO LA SUPERIORA	8	5525	f	1	\N	\N
3188	VERGEL	8	5527	f	1	\N	\N
3189	VILLA SUAVA	8	5523	f	1	\N	\N
3190	VILLAS UNIDAS 25 DE MAYO	8	5519	f	1	\N	\N
3191	ALGARROBO GRANDE	8	5582	f	1	\N	\N
3192	ALTO GRANDE	8	5572	f	1	\N	\N
3193	ALTO VERDE	8	5582	f	1	\N	\N
3194	JUNIN	8	5573	f	1	\N	\N
3195	COLONIA DELFINO	8	5573	f	1	\N	\N
3196	EL CIPRES	8	5585	f	1	\N	\N
3197	EL MOYANO	8	5573	f	1	\N	\N
3198	INGENIERO GIAGNONI	8	5582	f	1	\N	\N
3199	JORGE NEWBERY	8	5585	f	1	\N	\N
3200	LA COLONIA	8	5570	f	1	\N	\N
3201	LA ISLA	8	5585	f	1	\N	\N
3202	LA ISLA CHICA	8	5585	f	1	\N	\N
3203	LA ISLA GRANDE	8	5585	f	1	\N	\N
3204	LOS BARRIALES	8	5585	f	1	\N	\N
3205	LOS OTOYANES	8	5579	f	1	\N	\N
3206	PUESTO LA COSTA	8	5582	f	1	\N	\N
3207	RAMBLON	8	5582	f	1	\N	\N
3208	RETAMO	8	5582	f	1	\N	\N
3209	RICARDO VIDELA	8	5582	f	1	\N	\N
3210	ROBERTS	8	5582	f	1	\N	\N
3211	RODRIGUEZ PE	8	5585	f	1	\N	\N
3212	TRES ACEQUIAS	8	5585	f	1	\N	\N
3213	VILLA MOLINO ORFILA	8	5571	f	1	\N	\N
3214	ALPATACAL	8	5591	f	1	\N	\N
3215	CADETES DE CHILE	8	5590	f	1	\N	\N
3216	CIRCUNVALACION	8	5591	f	1	\N	\N
3217	CORRAL DEL MOLLE	8	5590	f	1	\N	\N
3218	DELGADILLO	8	5590	f	1	\N	\N
3219	DESAGUADERO	8	5598	f	1	\N	\N
3220	EL CONSUELO	8	5590	f	1	\N	\N
3221	KILOMETRO 935 DESVIO FCGSM	8	5590	f	1	\N	\N
3222	LA CORTADERA	8	5590	f	1	\N	\N
3223	LA PAZ	8	5590	f	1	\N	\N
3224	LA PRIMAVERA	8	5590	f	1	\N	\N
3225	LAS VISCACHERAS	8	5590	f	1	\N	\N
3226	LOS ALGARROBOS	8	5590	f	1	\N	\N
3227	MAQUINISTA LEVET	8	5590	f	1	\N	\N
3228	PAMPITA EMBARCADERO FCGSM	8	5598	f	1	\N	\N
3229	PIRQUITA EMBARCADERO FCGSM	8	5590	f	1	\N	\N
3230	PUERTA DE LA ISLA	8	5590	f	1	\N	\N
3231	RETAMO	8	5590	f	1	\N	\N
3232	SOPANTA	8	5591	f	1	\N	\N
3233	TAPON	8	5598	f	1	\N	\N
3234	VILLA ANTIGUA	8	5590	f	1	\N	\N
3235	VILLA LA PAZ	8	5591	f	1	\N	\N
3236	VILLA VIEJA	8	5590	f	1	\N	\N
3237	ALGARROBAL ABAJO	8	5541	f	1	\N	\N
3238	ALGARROBAL ARRIBA	8	5541	f	1	\N	\N
3239	CAPDEVILLE	8	5543	f	1	\N	\N
3240	COLONIA ALEMANA	8	5543	f	1	\N	\N
3241	COLONIA 3 DE MAYO	8	5543	f	1	\N	\N
3242	CRISTO REDENTOR	8	5557	f	1	\N	\N
3243	EL CA	8	5543	f	1	\N	\N
3244	EL CHALLAO	8	5539	f	1	\N	\N
3245	EL PASTAL	8	5541	f	1	\N	\N
3246	EL PLUMERILLO	8	5541	f	1	\N	\N
3247	EL RESGUARDO	8	5543	f	1	\N	\N
3248	EMPALME FRONTERA	8	5553	f	1	\N	\N
3249	EMPALME RESGUARDO	8	5539	f	1	\N	\N
3250	ESPEJO	8	5539	f	1	\N	\N
3251	ESPEJO RESGUARDADO	8	5539	f	1	\N	\N
3252	ESTACION USPALLATA	8	5551	f	1	\N	\N
3253	GOBERNADOR BENEGAS	8	5544	f	1	\N	\N
3254	GUIDO	8	5549	f	1	\N	\N
3255	HORNITO DEL GRINGO	8	5543	f	1	\N	\N
3256	HORNOS DE MOYANO	8	5543	f	1	\N	\N
3257	JOCOLI	8	5543	f	1	\N	\N
3258	LA PIRATA	8	5553	f	1	\N	\N
3259	LAS CUEVAS	8	5557	f	1	\N	\N
3260	LAS HERAS	8	5539	f	1	\N	\N
3261	LOS PENITENTES	8	5553	f	1	\N	\N
3262	LOS TAMARINDOS	8	5539	f	1	\N	\N
3263	MATHEU NORTE	8	5543	f	1	\N	\N
3264	PANQUEHUA	8	5539	f	1	\N	\N
3265	PASO HONDO	8	5541	f	1	\N	\N
3266	PORTILLO AGUA DE TORO	8	5545	f	1	\N	\N
3267	PUENTE DEL INCA	8	5555	f	1	\N	\N
3268	PUESTO ISLA CHA	8	5435	f	1	\N	\N
3269	PUESTO LOS CHA	8	5435	f	1	\N	\N
3270	PUNTA DE VACAS	8	5553	f	1	\N	\N
3271	RIO BLANCO	8	5553	f	1	\N	\N
3272	SAN ALBERTO	8	5545	f	1	\N	\N
3273	SANCHEZ DE BUSTAMANTE	8	5539	f	1	\N	\N
3274	TERMAS VILLAVICENCIO	8	5545	f	1	\N	\N
3275	TROPERO SOSA	8	5539	f	1	\N	\N
3276	TTE BENJAMIN MATIENZO	8	5539	f	1	\N	\N
3277	USPALLATA	8	5545	f	1	\N	\N
3278	VILLA HIPODROMO	8	5547	f	1	\N	\N
3279	ZANJON AMARILLO	8	5553	f	1	\N	\N
3280	9 DE JULIO	8	5533	f	1	\N	\N
3281	ALTO DEL OLVIDO	8	5533	f	1	\N	\N
3282	ARROYITO	8	5537	f	1	\N	\N
3283	ASUNCION	8	5535	f	1	\N	\N
3284	BAJADA ARAUJO	8	5535	f	1	\N	\N
3285	COLONIA ANDRE	8	5535	f	1	\N	\N
3286	COLONIA DEL CARMEN	8	5535	f	1	\N	\N
3287	COLONIA ITALIANA	8	5533	f	1	\N	\N
3288	COSTA DE ARAUJO	8	5535	f	1	\N	\N
3289	EL ALPERO	8	5535	f	1	\N	\N
3290	EL CHIRCAL	8	5533	f	1	\N	\N
3291	EL GUANACO	8	5537	f	1	\N	\N
3292	EL RETAMO	8	5537	f	1	\N	\N
3293	EL RETIRO	8	5533	f	1	\N	\N
3294	EL ROSARIO	8	5535	f	1	\N	\N
3295	EL VERGEL	8	5533	f	1	\N	\N
3296	GENERAL ACHA	8	5533	f	1	\N	\N
3297	GOBERNADOR LUIS MOLINA	8	5533	f	1	\N	\N
3298	INGENIERO GUSTAVO ANDRE	8	5535	f	1	\N	\N
3299	JOCOLI VIEJO	8	5533	f	1	\N	\N
3300	KILOMETRO 1013	8	5535	f	1	\N	\N
3301	KILOMETRO 1032	8	5535	f	1	\N	\N
3302	KILOMETRO 43	8	5535	f	1	\N	\N
3303	LA BAJADA	8	5535	f	1	\N	\N
3304	LA CELIA	8	5535	f	1	\N	\N
3305	LA PALMERA	8	5533	f	1	\N	\N
3306	LA PEGA	8	5533	f	1	\N	\N
3307	LAGUNA DEL ROSARIO	8	5535	f	1	\N	\N
3308	LAS DELICIAS	8	5533	f	1	\N	\N
3309	LAVALLE VILLA TULUMAYA	8	5533	f	1	\N	\N
3310	LOS BALDES	8	5537	f	1	\N	\N
3311	LOS BLANCOS	8	5537	f	1	\N	\N
3312	LOS RALOS	8	5537	f	1	\N	\N
3313	MOLUCHES	8	5535	f	1	\N	\N
3314	PARAMILLO	8	5533	f	1	\N	\N
3315	PROGRESO	8	5535	f	1	\N	\N
3316	RESURRECCION	8	5535	f	1	\N	\N
3317	SAN JOSE	8	5535	f	1	\N	\N
3318	SAN MIGUEL	8	5537	f	1	\N	\N
3319	SANTA MARTA	8	5533	f	1	\N	\N
3320	3 DE MAYO	8	5543	f	1	\N	\N
3321	CARBOMETAL	8	5505	f	1	\N	\N
3322	CARRODILLA LA PUNTILLA	8	5505	f	1	\N	\N
3323	CHACRAS DE CORIA	8	5505	f	1	\N	\N
3324	EL REFUGIO	8	5634	f	1	\N	\N
3325	AGRELO	8	5509	f	1	\N	\N
3326	AGUA DE LOS MANANTIALES	8	5549	f	1	\N	\N
3327	ALTO DE LOS MANANTIALES	8	5549	f	1	\N	\N
3328	ALVAREZ CONDARCO	8	5549	f	1	\N	\N
3329	BA	8	5507	f	1	\N	\N
3330	BLANCO ENCALADA	8	5549	f	1	\N	\N
3331	CACHEUTA	8	5549	f	1	\N	\N
3332	CALLE TERRADA	8	5507	f	1	\N	\N
3333	CAMPAMENTO CACHEUTA YPF	8	5549	f	1	\N	\N
3334	CARLOS SUBERCASEUX	8	5549	f	1	\N	\N
3335	CARRIZAL DE ARRIBA	8	5509	f	1	\N	\N
3336	CARRIZAL DE ABAJO	8	5509	f	1	\N	\N
3337	CASA DE PIEDRA	8	5549	f	1	\N	\N
3338	CERRILLOS	8	5509	f	1	\N	\N
3339	CERRILLOS AL NORTE	8	5509	f	1	\N	\N
3340	COLONIA BARRAQUERO	8	5509	f	1	\N	\N
3341	COLONIA CANO	8	5507	f	1	\N	\N
3342	CONCHA SUBERCASEAUX	8	5549	f	1	\N	\N
3343	DISTRITO COMPUERTA	8	5507	f	1	\N	\N
3344	EL ALTILLO	8	5549	f	1	\N	\N
3345	EL CARRIZAL	8	5509	f	1	\N	\N
3346	KILOMETRO 1085	8	5549	f	1	\N	\N
3347	KILOMETRO 55	8	5549	f	1	\N	\N
3348	LAS CHACRITAS	8	5549	f	1	\N	\N
3349	LAS COMPUERTAS	8	5549	f	1	\N	\N
3350	LAS VEGAS	8	5613	f	1	\N	\N
3351	LOS PAPAGAYOS	8	5549	f	1	\N	\N
3352	LOTES DE GAVIOLA	8	5507	f	1	\N	\N
3353	LUJAN DE CUYO	8	5507	f	1	\N	\N
3354	MAYOR DRUMMOND	8	5507	f	1	\N	\N
3355	MINAS DE PETROLEO	8	5509	f	1	\N	\N
3356	PASO DE LOS ANDES	8	5503	f	1	\N	\N
3357	PERDRIEL	8	5509	f	1	\N	\N
3358	PETROLEO	8	5549	f	1	\N	\N
3359	POTRERILLOS	8	5549	f	1	\N	\N
3360	SAN IGNACIO	8	5549	f	1	\N	\N
3361	UGARTECHE	8	5509	f	1	\N	\N
3362	VILLA GAVIOLA	8	5507	f	1	\N	\N
3363	VISTALBA	8	5509	f	1	\N	\N
3364	BARRIO JARDIN LUZURIAGA	8	5513	f	1	\N	\N
3365	BARCALA	8	5587	f	1	\N	\N
3366	LAS BARRANCAS	8	5517	f	1	\N	\N
3367	BARRIO FERRI	8	5531	f	1	\N	\N
3368	BARRIO SAN EDUARDO	8	5513	f	1	\N	\N
3369	CARTELLONE	8	5531	f	1	\N	\N
3370	CESPEDES	8	5517	f	1	\N	\N
3371	CHACHINGO	8	5517	f	1	\N	\N
3372	COLONIA BOMBAL	8	5529	f	1	\N	\N
3373	COLONIA JARA	8	5529	f	1	\N	\N
3374	COQUIMBITO	8	5513	f	1	\N	\N
3375	CRUZ DE PIEDRA	8	5517	f	1	\N	\N
3376	EL ALTILLO	8	5531	f	1	\N	\N
3377	EL PARAISO	8	5531	f	1	\N	\N
3378	FINCA EL ARROZ	8	5531	f	1	\N	\N
3379	FRAY LUIS BELTRAN	8	5531	f	1	\N	\N
3380	GENERAL GUTIERREZ	8	5511	f	1	\N	\N
3381	GENERAL ORTEGA	8	5517	f	1	\N	\N
3382	ISLA CHICA	8	5587	f	1	\N	\N
3383	ISLA GRANDE	8	5587	f	1	\N	\N
3384	LA JAULA	8	5517	f	1	\N	\N
3385	LOS ALAMOS	8	5531	f	1	\N	\N
3386	LUNLUNTA	8	5517	f	1	\N	\N
3387	LUZURIAGA	8	5513	f	1	\N	\N
3388	MAIPU	8	5515	f	1	\N	\N
3389	MARQUEZ ESCUELA117	8	5517	f	1	\N	\N
3390	MAZA	8	5517	f	1	\N	\N
3391	PEDREGAL	8	5529	f	1	\N	\N
3392	RODEO DEL MEDIO	8	5529	f	1	\N	\N
3393	RUSSELL	8	5517	f	1	\N	\N
3394	SAN ROQUE	8	5587	f	1	\N	\N
3395	SANTA BLANCA	8	5531	f	1	\N	\N
3396	SARMIENTO	8	5513	f	1	\N	\N
3397	TERESA B DE TITTARELLI	8	5589	f	1	\N	\N
3398	VALLE HERMOSO	8	5587	f	1	\N	\N
3399	VILLA SECA	8	5517	f	1	\N	\N
3400	AGUA AMARGA	8	5563	f	1	\N	\N
3401	AGUA ESCONDIDA	8	5621	f	1	\N	\N
3402	AGUA DEL TORO	8	5621	f	1	\N	\N
3403	BARDAS BLANCAS	8	5611	f	1	\N	\N
3404	BELTRAN	8	5613	f	1	\N	\N
3405	CAJON GRANDE	8	5613	f	1	\N	\N
3406	CALMUCO	8	5611	f	1	\N	\N
3407	CAMPAMENTO RANQUILCO	8	5613	f	1	\N	\N
3408	CA	8	5613	f	1	\N	\N
3409	CA	8	5613	f	1	\N	\N
3410	COIHUECO	8	5611	f	1	\N	\N
3411	CORONEL BELTRAN	8	5613	f	1	\N	\N
3412	EL ALAMBRADO	8	5611	f	1	\N	\N
3413	EL AZUFRE	8	5621	f	1	\N	\N
3414	EL CHACAY	8	5613	f	1	\N	\N
3415	EL CHOIQUE	8	5613	f	1	\N	\N
3416	EL MANZANO	8	5611	f	1	\N	\N
3417	EL SOSNEADO	8	5611	f	1	\N	\N
3418	LA BATRA	8	5613	f	1	\N	\N
3419	LAS CHACRAS	8	5613	f	1	\N	\N
3420	LAS JUNTAS	8	5613	f	1	\N	\N
3421	LOS MOLLES	8	5611	f	1	\N	\N
3422	MALARGUE	8	5613	f	1	\N	\N
3423	MECHENGUIL	8	5613	f	1	\N	\N
3424	MINACAR	8	5613	f	1	\N	\N
3425	PAMPA AMARILLA	8	5613	f	1	\N	\N
3426	PATIMALAL	8	5613	f	1	\N	\N
3427	RANCHITOS	8	5613	f	1	\N	\N
3428	RANQUIL NORTE	8	5611	f	1	\N	\N
3429	RANQUILCO POZOS PETROLIFEROS	8	5613	f	1	\N	\N
3430	RIO BARRANCAS	8	5613	f	1	\N	\N
3431	RIO CHICO	8	5613	f	1	\N	\N
3432	RIO GRANDE	8	5613	f	1	\N	\N
3433	ANDRADE	8	5575	f	1	\N	\N
3434	BARRIO LENCINA	8	5579	f	1	\N	\N
3435	BARRIO RIVADAVIA	8	5579	f	1	\N	\N
3436	LOS CAMPAMENTOS	8	5579	f	1	\N	\N
3437	EL ALTO	8	5577	f	1	\N	\N
3438	EL MIRADOR	8	5579	f	1	\N	\N
3439	EL RETIRO	8	5579	f	1	\N	\N
3440	LA CENTRAL RIVADAVIA	8	5579	f	1	\N	\N
3441	LA FLORIDA	8	5579	f	1	\N	\N
3442	LA LIBERTAD	8	5579	f	1	\N	\N
3443	LA SIRENA	8	5579	f	1	\N	\N
3444	LA VERDE	8	5577	f	1	\N	\N
3445	LOS ARBOLES	8	5575	f	1	\N	\N
3446	MEDRANO	8	5585	f	1	\N	\N
3447	MINELLI	8	5579	f	1	\N	\N
3448	MUNDO NUEVO	8	5579	f	1	\N	\N
3449	PACHANGO	8	5579	f	1	\N	\N
3450	PHILLIPS	8	5579	f	1	\N	\N
3451	REDUCCION	8	5579	f	1	\N	\N
3452	RIVADAVIA	8	5577	f	1	\N	\N
3453	SANTA MARIA DE ORO	8	5579	f	1	\N	\N
3454	VILLA RIVADAVIA	8	5577	f	1	\N	\N
3455	VILLA SAN ISIDRO	8	5577	f	1	\N	\N
3456	AGUADA	8	5569	f	1	\N	\N
3457	CAPIZ	8	5560	f	1	\N	\N
3458	CHILECITO	8	5569	f	1	\N	\N
3459	EL CAPACHO	8	5569	f	1	\N	\N
3460	EUGENIO BUSTOS	8	5569	f	1	\N	\N
3461	LA CA	8	5567	f	1	\N	\N
3462	LA CONSULTA	8	5567	f	1	\N	\N
3463	LA FLORIDA	8	5569	f	1	\N	\N
3464	LAS VIOLETAS	8	5569	f	1	\N	\N
3465	PAPAGAYO	8	5569	f	1	\N	\N
3466	PAREDITAS	8	5569	f	1	\N	\N
3467	PIEDRAS BLANCAS	8	5569	f	1	\N	\N
3468	PUESTO QUEMADO	8	5435	f	1	\N	\N
3469	SAN CARLOS	8	5569	f	1	\N	\N
3470	TIERRAS BLANCAS	8	5569	f	1	\N	\N
3471	TRES BANDERAS	8	5517	f	1	\N	\N
3472	TRES ESQUINAS	8	5569	f	1	\N	\N
3473	ALTO VERDE	8	5582	f	1	\N	\N
3474	SAN MARTIN	8	5570	f	1	\N	\N
3475	NUEVA CALIFORNIA	8	5535	f	1	\N	\N
3476	RUTA 7 KILOMETRO 1014	8	5582	f	1	\N	\N
3477	ARISTIDES VILLANUEVA	8	5609	f	1	\N	\N
3478	ATUEL SUD	8	5623	f	1	\N	\N
3479	BALDE EL SOSNEADO	8	5611	f	1	\N	\N
3480	CALLE LARGA VIEJA	8	5605	f	1	\N	\N
3481	CA	8	5611	f	1	\N	\N
3482	CA	8	5603	f	1	\N	\N
3483	CAPITAN MONTOYA	8	5601	f	1	\N	\N
3484	CERRO ALQUITRAN	8	5611	f	1	\N	\N
3485	COLONIA ATUEL NORTE	8	5605	f	1	\N	\N
3486	COLONIA BOMBAL Y TABANERA	8	5607	f	1	\N	\N
3487	COLONIA COLOMER	8	5603	f	1	\N	\N
3488	COLONIA ELENA	8	5603	f	1	\N	\N
3489	COLONIA ESPA	8	5607	f	1	\N	\N
3490	COLONIA JAUREGUI	8	5622	f	1	\N	\N
3491	COLONIA LOPEZ	8	5622	f	1	\N	\N
3492	COLONIA PASCUAL IACARINI	8	5615	f	1	\N	\N
3493	COLONIA RUSA	8	5603	f	1	\N	\N
3494	CUADRO BENEGAS	8	5603	f	1	\N	\N
3495	CUADRO BOMBAL	8	5607	f	1	\N	\N
3496	CUADRO NACIONAL	8	5607	f	1	\N	\N
3497	EL ALGARROBAL	8	5541	f	1	\N	\N
3498	EL ALGARROBAL	8	5607	f	1	\N	\N
3499	EL BORBOLLON	8	5541	f	1	\N	\N
3500	EL CAMPAMENTO	8	5609	f	1	\N	\N
3501	EL CERRITO	8	5600	f	1	\N	\N
3502	EL NIHUIL	8	5605	f	1	\N	\N
3503	EL PORVENIR	8	5603	f	1	\N	\N
3504	EL TROPEZON	8	5603	f	1	\N	\N
3505	EL USILLAL	8	5601	f	1	\N	\N
3506	FINCA LOPEZ	8	5622	f	1	\N	\N
3507	GOUDGE	8	5603	f	1	\N	\N
3508	GUADALES	8	5609	f	1	\N	\N
3509	IGUAZU	8	5601	f	1	\N	\N
3510	INGENIERO BALLOFFET	8	5603	f	1	\N	\N
3511	KILOMETRO 47	8	5624	f	1	\N	\N
3512	LA CHILCA	8	5595	f	1	\N	\N
3513	LA GUEVARINA	8	5622	f	1	\N	\N
3514	LA LLAVE	8	5603	f	1	\N	\N
3515	LA LLAVE VIEJA	8	5603	f	1	\N	\N
3516	LA PICHANA	8	5600	f	1	\N	\N
3517	LA QUEBRADA	8	5622	f	1	\N	\N
3518	LA VASCONIA	8	5623	f	1	\N	\N
3519	LAS MALVINAS	8	5605	f	1	\N	\N
3520	LAS PAREDES	8	5601	f	1	\N	\N
3521	LOS BRITOS	8	5611	f	1	\N	\N
3522	LOS EMBARQUES	8	5595	f	1	\N	\N
3523	LOS HUARPES	8	5636	f	1	\N	\N
3524	LOS PARLAMENTOS	8	5611	f	1	\N	\N
3525	LOS PEJES	8	5603	f	1	\N	\N
3526	LOS REYUNOS	8	5615	f	1	\N	\N
3527	LOS TERNEROS	8	5600	f	1	\N	\N
3528	MINAS DEL NEVADO	8	5605	f	1	\N	\N
3529	MONTE COMAN	8	5609	f	1	\N	\N
3530		8	5595	f	1	\N	\N
3531	PALERMO CHICO	8	5624	f	1	\N	\N
3532	PEDRO VARGAS	8	5603	f	1	\N	\N
3533	PIEDRA DE AFILAR	8	5615	f	1	\N	\N
3534	PUEBLO DIAMANTE	8	5600	f	1	\N	\N
3535	PUEBLO ECHEVARRIETA	8	5603	f	1	\N	\N
3536	PUEBLO SOTO	8	5600	f	1	\N	\N
3537	PUNTA DEL AGUA	8	5621	f	1	\N	\N
3538	RAMA CAIDA	8	5603	f	1	\N	\N
3539	REAL DEL PADRE	8	5624	f	1	\N	\N
3540	RESOLANA	8	5601	f	1	\N	\N
3541	RINCON DEL ATUEL	8	5603	f	1	\N	\N
3542	RODOLFO ISELIN	8	5603	f	1	\N	\N
3543	SALINAS EL DIAMANTE	8	5605	f	1	\N	\N
3544	SALTO DE LAS ROSAS	8	5603	f	1	\N	\N
3545	SAN RAFAEL	8	5600	f	1	\N	\N
3546	SANTA TERESA	8	5605	f	1	\N	\N
3547	SOITUE	8	5632	f	1	\N	\N
3548	TABANERA	8	5607	f	1	\N	\N
3549	25 DE MAYO	8	5615	f	1	\N	\N
3550	VILLA ATUEL	8	5622	f	1	\N	\N
3551	12 DE OCTUBRE	8	5596	f	1	\N	\N
3552	BALDE DE PIEDRA	8	5596	f	1	\N	\N
3553	CATITAS VIEJAS	8	5594	f	1	\N	\N
3554	COMANDANTE SALAS	8	5594	f	1	\N	\N
3555	EL COLORADO	8	5592	f	1	\N	\N
3556	EL RETIRO	8	5594	f	1	\N	\N
3557	EL VILLEGUINO	8	5594	f	1	\N	\N
3558	GOBERNADOR CIVIT	8	5594	f	1	\N	\N
3559	LA COLONIA SUD	8	5594	f	1	\N	\N
3560	LA COSTA	8	5596	f	1	\N	\N
3561	LA DORMIDA	8	5592	f	1	\N	\N
3562	LAS CATITAS	8	5594	f	1	\N	\N
3563	PICHI CIEGO ESTACION FCGSM	8	5594	f	1	\N	\N
3564	RECOARO	8	5596	f	1	\N	\N
3565	SANTA ROSA	8	5596	f	1	\N	\N
3566	VILLA CATALA	8	5596	f	1	\N	\N
3567	ARROYO CLARO	8	5560	f	1	\N	\N
3568	ARROYO LOS SAUCES	8	5563	f	1	\N	\N
3569	CAMPO DE LOS ANDES	8	5565	f	1	\N	\N
3570	COLONIA LAS ROSAS	8	5565	f	1	\N	\N
3571	COLONIA TABANERA	8	5560	f	1	\N	\N
3572	ESTANCIA LA PAMPA	8	5563	f	1	\N	\N
3573	LA ESTACADA	8	5560	f	1	\N	\N
3574	LA PRIMAVERA	8	5565	f	1	\N	\N
3575	LAS ROSAS	8	5560	f	1	\N	\N
3576	LAS TORRECITAS	8	5560	f	1	\N	\N
3577	LOS ARBOLES	8	5563	f	1	\N	\N
3578	LOS SAUCES	8	5563	f	1	\N	\N
3579	LOS SAUCES LAVALLE	8	5560	f	1	\N	\N
3580	MELOCOTON	8	5565	f	1	\N	\N
3581	RUIZ HUIDOBRO	8	5560	f	1	\N	\N
3582	SAN PABLO	8	5563	f	1	\N	\N
3583	TOTORAL	8	5560	f	1	\N	\N
3584	TUNUYAN	8	5560	f	1	\N	\N
3585	VILLA SECA DE TUNUYAN	8	5563	f	1	\N	\N
3586	VISTA FLORES	8	5565	f	1	\N	\N
3587	ANCHORIS	8	5509	f	1	\N	\N
3588	ANCON	8	5561	f	1	\N	\N
3589	ARBOLEDA	8	5561	f	1	\N	\N
3590	CORDON DEL PLATA	8	5561	f	1	\N	\N
3591	EL PERAL	8	5561	f	1	\N	\N
3592	LA CARRERA	8	5561	f	1	\N	\N
3593	SAN JOSE DE GUAYMALLEN	8	5519	f	1	\N	\N
3594	SAN JOSE DE TUPUNGATO	8	5561	f	1	\N	\N
3595	TUPUNGATO	8	5561	f	1	\N	\N
3596	VILLA BASTIAS	8	5561	f	1	\N	\N
3597	ZAPATA	8	5560	f	1	\N	\N
3598	ATREUCO	21	6305	f	1	\N	\N
3599	BELLA VISTA	21	6305	f	1	\N	\N
3600	CEREALES	21	6301	f	1	\N	\N
3601	COLONIA AGUIRRE	21	6301	f	1	\N	\N
3602	COLONIA GUIBURG N 2	21	6305	f	1	\N	\N
3603	COLONIA LA ORACION	21	6307	f	1	\N	\N
3604	COLONIA MARIA LUISA	21	6301	f	1	\N	\N
3605	COLONIA SAN VICTORIO	21	6301	f	1	\N	\N
3606	COLONIA SOBADELL	21	6301	f	1	\N	\N
3607	DOBLAS	21	6305	f	1	\N	\N
3608	EL CENTENARIO	21	6307	f	1	\N	\N
3609	EL DESLINDE	21	6305	f	1	\N	\N
3610	EL DESTINO ROLON	21	6305	f	1	\N	\N
3611	EL PALOMAR	21	6305	f	1	\N	\N
3612	HIDALGO	21	6307	f	1	\N	\N
3613	HIPOLITO YRIGOYEN	21	6305	f	1	\N	\N
3614	LA ANTONIA	21	6307	f	1	\N	\N
3615	LA ARA	21	6301	f	1	\N	\N
3616	LA BILBAINA	21	6345	f	1	\N	\N
3617	LA CATALINITA	21	6305	f	1	\N	\N
3618	LA DOLORES	21	6301	f	1	\N	\N
3619	LA ESMERALDA MACACHIN	21	6307	f	1	\N	\N
3620	LA ESPERANZA HIDALGO	21	6305	f	1	\N	\N
3621	LA ESPERANZA MACACHIN	21	6307	f	1	\N	\N
3622	LA JOSEFINA	21	6307	f	1	\N	\N
3623	LA MANUELITA	21	6305	f	1	\N	\N
3624	LA NUEVA PROVINCIA	21	6305	f	1	\N	\N
3625	LA ORACION	21	6307	f	1	\N	\N
3626	LA PAMPITA HIDALGO	21	6305	f	1	\N	\N
3627	LA PRIMAVERA MIGUEL RIGLOS	21	6301	f	1	\N	\N
3628	LA SARITA	21	6305	f	1	\N	\N
3629	LAS FELICITAS	21	6305	f	1	\N	\N
3630	LOS DOS HERMANOS	21	6305	f	1	\N	\N
3631	LOS QUINIENTOS	21	6301	f	1	\N	\N
3632	MACACHIN	21	6307	f	1	\N	\N
3633	MIGUEL RIGLOS	21	6301	f	1	\N	\N
3634	OJO DE AGUA	21	6305	f	1	\N	\N
3635	ROLON	21	6305	f	1	\N	\N
3636	SALINAS GRANDES HIDALGO	21	6305	f	1	\N	\N
3637	SAN FELIPE	21	6305	f	1	\N	\N
3638	SAN PEDRO ROLON	21	6305	f	1	\N	\N
3639	SANTO TOMAS	21	6307	f	1	\N	\N
3640	TOMAS M DE ANCHORENA	21	6301	f	1	\N	\N
3641	TRES HERMANOS MACACHIN	21	6307	f	1	\N	\N
3642	VALLE ARGENTINO	21	6307	f	1	\N	\N
3643	ANZOATEGUI	21	8138	f	1	\N	\N
3644	BALO LOS MORROS	21	8138	f	1	\N	\N
3645	CALEU CALEU	21	8138	f	1	\N	\N
3646	COLONIA SAN ROSARIO	21	8208	f	1	\N	\N
3647	EL AGUILA	21	8138	f	1	\N	\N
3648	GAVIOTAS	21	8138	f	1	\N	\N
3649	LA ADELA	21	8138	f	1	\N	\N
3650	SALINAS GRANDES ANZOATEGUI	21	8138	f	1	\N	\N
3651	ANGUIL	21	6326	f	1	\N	\N
3652	BARRANCAS COLORADAS	21	6300	f	1	\N	\N
3653	COLONIA ECHETA	21	6301	f	1	\N	\N
3654	COLONIA LAGOS	21	6300	f	1	\N	\N
3655	COLONIA TORELLO	21	6326	f	1	\N	\N
3656	EL GUANACO	21	6313	f	1	\N	\N
3657	EL MIRADOR DE JUAREZ	21	6300	f	1	\N	\N
3658	EL OASIS	21	6300	f	1	\N	\N
3659	INES Y CARLOTA	21	6315	f	1	\N	\N
3660	LA CAROLA	21	6326	f	1	\N	\N
3661	LA CONSTANCIA ANGUIL	21	6326	f	1	\N	\N
3662	LA ELVIRA	21	6326	f	1	\N	\N
3663	LA ESPERANZA ANGUIL	21	6326	f	1	\N	\N
3664	LA FLORIDA	21	6326	f	1	\N	\N
3665	LA JUANITA	21	6300	f	1	\N	\N
3666	LA PRIMAVERA SANTA ROSA	21	6300	f	1	\N	\N
3667	LA RESERVA ANGUIL	21	6326	f	1	\N	\N
3668	LA VERDE ANGUIL	21	6326	f	1	\N	\N
3669	LAS MALVINAS	21	6300	f	1	\N	\N
3670	LOS NOGALES	21	6300	f	1	\N	\N
3671	MEDANO BLANCO	21	6300	f	1	\N	\N
3672	SAN CARLOS	21	6326	f	1	\N	\N
3673	SAN JOSE ANGUIL	21	6326	f	1	\N	\N
3674	SANTA ROSA	21	6300	f	1	\N	\N
3675	CAMPO LUDUE	21	6330	f	1	\N	\N
3676	CATRILO	21	6330	f	1	\N	\N
3677	CAYUPAN	21	6330	f	1	\N	\N
3678	COLONIA LA INDIA	21	6352	f	1	\N	\N
3679	COLONIA SAN MIGUEL	21	6352	f	1	\N	\N
3680	EL BRILLANTE	21	6352	f	1	\N	\N
3681	EL DESCANSO LONQUIMAY	21	6352	f	1	\N	\N
3682	EL GUAICURU	21	6352	f	1	\N	\N
3683	EL MALACATE	21	6341	f	1	\N	\N
3684	EL RUBI	21	6352	f	1	\N	\N
3685	EL SALITRAL	21	6352	f	1	\N	\N
3686	EL TRIUNFO	21	6352	f	1	\N	\N
3687	IVANOWSKY	21	6330	f	1	\N	\N
3688	LA ATALAYA	21	6352	f	1	\N	\N
3689	LA BLANCA	21	6330	f	1	\N	\N
3690	LA CARMEN	21	6354	f	1	\N	\N
3691	LA CATALINA	21	6354	f	1	\N	\N
3692	LA CELIA	21	6352	f	1	\N	\N
3693	LA CUMBRE	21	6354	f	1	\N	\N
3694	LA ESMERALDA	21	6352	f	1	\N	\N
3695	LA GAVIOTA	21	6354	f	1	\N	\N
3696	LA GLORIA	21	6348	f	1	\N	\N
3697	LA LE	21	6330	f	1	\N	\N
3698	LA LUISA	21	6354	f	1	\N	\N
3699	LA MARIANITA	21	6354	f	1	\N	\N
3700	LA MATILDE	21	6341	f	1	\N	\N
3701	LA PAZ	21	6352	f	1	\N	\N
3702	LA PERLA	21	6352	f	1	\N	\N
3703	LA PERLITA	21	6352	f	1	\N	\N
3704	LA PUNA	21	6330	f	1	\N	\N
3705	LA REBECA	21	6330	f	1	\N	\N
3706	LA RESERVA IVANOWSKY	21	6341	f	1	\N	\N
3707	LA SEGUNDA	21	6352	f	1	\N	\N
3708	LA SUERTE	21	6354	f	1	\N	\N
3709	LA TRINIDAD	21	6354	f	1	\N	\N
3710	LA UNIDA	21	6330	f	1	\N	\N
3711	LA VICTORIA	21	6354	f	1	\N	\N
3712	LA VIOLETA	21	6352	f	1	\N	\N
3713	LAS GAVIOTAS	21	6354	f	1	\N	\N
3714	LONQUIMAY	21	6352	f	1	\N	\N
3715	PUEBLO QUINTANA	21	6352	f	1	\N	\N
3716	QUINTANA	21	6352	f	1	\N	\N
3717	SAN ANDRES	21	6354	f	1	\N	\N
3718	SAN EDUARDO	21	6330	f	1	\N	\N
3719	SAN JOSE	21	6354	f	1	\N	\N
3720	SAN JUAN	21	6354	f	1	\N	\N
3721	SAN JUSTO	21	6330	f	1	\N	\N
3722	SAN MANUEL	21	6352	f	1	\N	\N
3723	SAN PEDRO	21	6330	f	1	\N	\N
3724	URIBURU	21	6354	f	1	\N	\N
3725	ARBOL DE LA ESPERANZA	21	6323	f	1	\N	\N
3726	CHICALCO	21	6323	f	1	\N	\N
3727	COLONIA LA PASTORIL	21	6323	f	1	\N	\N
3728	CURRU MAHUIDA	21	6323	f	1	\N	\N
3729	EL CENTINELA	21	6323	f	1	\N	\N
3730	EMILIO MITRE	21	6323	f	1	\N	\N
3731	LA PRIMAVERA	21	6323	f	1	\N	\N
3732	LA RAZON SANTA ISABEL	21	6323	f	1	\N	\N
3733	LA SOLEDAD	21	6323	f	1	\N	\N
3734	LOS TAJAMARES	21	6323	f	1	\N	\N
3735	PASO DE LOS ALGARROBOS	21	6323	f	1	\N	\N
3736	PASO DE LOS PUNTANOS	21	6323	f	1	\N	\N
3737	PASO LA RAZON	21	6323	f	1	\N	\N
3738	SANTA ISABEL	21	6323	f	1	\N	\N
3739	VISTA ALEGRE	21	6323	f	1	\N	\N
3740	AGUAS BUENAS	21	6228	f	1	\N	\N
3741	BERNARDO LARROUDE	21	6220	f	1	\N	\N
3742	CEBALLOS	21	6221	f	1	\N	\N
3743	COLONIA DENEVI	21	6228	f	1	\N	\N
3744	COLONIA LAS MERCEDES	21	6221	f	1	\N	\N
3745	COLONIA TRENQUENDA	21	6220	f	1	\N	\N
3746	CORONEL HILARIO LAGOS	21	6228	f	1	\N	\N
3747	EL ANTOJO	21	6220	f	1	\N	\N
3748	EL PORVENIR	21	6228	f	1	\N	\N
3749	EL RECREO	21	6220	f	1	\N	\N
3750	GALLINAO	21	6228	f	1	\N	\N
3751	INTENDENTE ALVEAR	21	6221	f	1	\N	\N
3752	LA CASILDA	21	6228	f	1	\N	\N
3753	LA ENERGIA	21	6228	f	1	\N	\N
3754	LA ESPERANZA VERTIZ	21	6365	f	1	\N	\N
3755	LA INVERNADA	21	6228	f	1	\N	\N
3756	LA LUCHA	21	6228	f	1	\N	\N
3757	LA MAGDALENA	21	6228	f	1	\N	\N
3758	LA MARIA VERTIZ	21	6365	f	1	\N	\N
3759	LA PAMPEANA	21	6228	f	1	\N	\N
3760	LA PAULINA	21	6221	f	1	\N	\N
3761	LA PRADERA	21	6228	f	1	\N	\N
3762	LA VICTORIA	21	6221	f	1	\N	\N
3763	LAS DELICIAS	21	6221	f	1	\N	\N
3764	MARIANO MIRO	21	6228	f	1	\N	\N
3765	RAMON SEGUNDO	21	6228	f	1	\N	\N
3766	SAN JOSE	21	6228	f	1	\N	\N
3767	SAN URBANO	21	6228	f	1	\N	\N
3768	SANTA AURELIA	21	6239	f	1	\N	\N
3769	SANTA FELICITAS	21	6220	f	1	\N	\N
3770	SARAH	21	6228	f	1	\N	\N
3771	TRES LAGUNAS	21	6228	f	1	\N	\N
3772	VERTIZ	21	6365	f	1	\N	\N
3773	ZONA RURAL DE VERTIZ	21	6365	f	1	\N	\N
3774	AGUA DE TORRE	21	5621	f	1	\N	\N
3775	ALGARROBO DEL AGUILA	21	6323	f	1	\N	\N
3776	ESTABLECIMIENTO EL CENTINELA	21	6323	f	1	\N	\N
3777	LA HUMADA	21	6323	f	1	\N	\N
3778	LA IMARRA	21	6323	f	1	\N	\N
3779	LA VEINTITRES	21	6323	f	1	\N	\N
3780	COLONIA SAN JUAN	21	6326	f	1	\N	\N
3781	BOEUF	21	6380	f	1	\N	\N
3782	CAMPO CARETTO	21	6381	f	1	\N	\N
3783	CAMPO MOISES SECCION 1A	21	6383	f	1	\N	\N
3784	CAMPO PICO	21	6381	f	1	\N	\N
3785	CHACRA 16	21	6380	f	1	\N	\N
3786	COLONIA ESPIGA DE ORO	21	6313	f	1	\N	\N
3787	COLONIA LA PAZ	21	6313	f	1	\N	\N
3788	COLONIA SAN FELIPE	21	6313	f	1	\N	\N
3789	COLONIA SAN LORENZO	21	6380	f	1	\N	\N
3790	COLONIA SANTA ELENA	21	6313	f	1	\N	\N
3791	COLONIAS DRYSDALE	21	6381	f	1	\N	\N
3792	COLONIAS MURRAY	21	6381	f	1	\N	\N
3793	CONHELO	21	6381	f	1	\N	\N
3794	EDUARDO CASTEX	21	6380	f	1	\N	\N
3795	EL DESTINO	21	6381	f	1	\N	\N
3796	EL DESTINO	21	6313	f	1	\N	\N
3797	EL FURLONG	21	6313	f	1	\N	\N
3798	EL PELUDO	21	6381	f	1	\N	\N
3799	KILOMETRO 619	21	6381	f	1	\N	\N
3800	LA DELFINA	21	6313	f	1	\N	\N
3801	LAS CHACRAS	21	6381	f	1	\N	\N
3802	LOO CO	21	6381	f	1	\N	\N
3803	LOTE 12	21	6313	f	1	\N	\N
3804	LOTE 13 ESCUELA 173	21	6313	f	1	\N	\N
3805	LOTE 17 ESCUELA 95	21	6380	f	1	\N	\N
3806	LOTE 2 ESCUELA 185	21	6380	f	1	\N	\N
3807	LOTE 20 LA CARLOTA	21	6380	f	1	\N	\N
3808	LOTE 21 COLONIA SANTA ELENA	21	6313	f	1	\N	\N
3809	LOTE 23 ESCUELA 221	21	6313	f	1	\N	\N
3810	LOTE 24 SECCION 1A	21	6383	f	1	\N	\N
3811	LOTE 8 ESCUELA 184	21	6380	f	1	\N	\N
3812	MAURICIO MAYER	21	6315	f	1	\N	\N
3813	MONTE NIEVAS	21	6383	f	1	\N	\N
3814	NICOLAS VERA	21	6380	f	1	\N	\N
3815	RUCANELO	21	6381	f	1	\N	\N
3816	SAN JOSE	21	6313	f	1	\N	\N
3817	SAN RAMON	21	6383	f	1	\N	\N
3818	SECCION PRIMERA CONHELLO	21	6383	f	1	\N	\N
3819	WINIFREDA	21	6313	f	1	\N	\N
3820	ZONA RURAL METILEO	21	6367	f	1	\N	\N
3821	ZONA URBANA NORTE	21	6380	f	1	\N	\N
3822	CERRO DEL AIGRE	21	8201	f	1	\N	\N
3823	EL DIEZ	21	8201	f	1	\N	\N
3824	EL DIEZ Y SIETE	21	8201	f	1	\N	\N
3825	EL NUEVE	21	8201	f	1	\N	\N
3826	EL TARTAGAL	21	8201	f	1	\N	\N
3827	EL TRECE	21	8201	f	1	\N	\N
3828	EL UNO	21	8201	f	1	\N	\N
3829	EUSKADI	21	8201	f	1	\N	\N
3830	GOBERNADOR DUVAL	21	8336	f	1	\N	\N
3831	LA CHITA PUELCHES	21	8201	f	1	\N	\N
3832	LA CLELIA	21	8201	f	1	\N	\N
3833	LA JAPONESA	21	8336	f	1	\N	\N
3834	LA LIMPIA	21	8201	f	1	\N	\N
3835	LA REFORMA VIEJA	21	8201	f	1	\N	\N
3836	LEGASA	21	8201	f	1	\N	\N
3837	MINERALES DE LA PAMPA	21	8201	f	1	\N	\N
3838	PUELCHES	21	8201	f	1	\N	\N
3839	SAN ROBERTO	21	8201	f	1	\N	\N
3840	ALPACHIRI	21	6309	f	1	\N	\N
3841	CAMPO LA FLORIDA	21	6311	f	1	\N	\N
3842	CAMPO URDANIZ	21	6309	f	1	\N	\N
3843	COLONIA ANASAGASTI	21	6309	f	1	\N	\N
3844	COLONIA LA ESPERANZA	21	6311	f	1	\N	\N
3845	COLONIA LUNA	21	6311	f	1	\N	\N
3846	COLONIA SANTA TERESA	21	6311	f	1	\N	\N
3847	CONA LAUQUEN	21	8212	f	1	\N	\N
3848	EL PUMA	21	8214	f	1	\N	\N
3849	GRAL MANUEL CAMPOS	21	6309	f	1	\N	\N
3850	GUATRACHE	21	6311	f	1	\N	\N
3851	LA ELVA	21	8212	f	1	\N	\N
3852	LA MARIA ELENA	21	8212	f	1	\N	\N
3853	LA MARIA ROSA	21	6309	f	1	\N	\N
3854	LA NUEVA	21	6311	f	1	\N	\N
3855	LA PIEDAD	21	6311	f	1	\N	\N
3856	LA TORERA	21	8214	f	1	\N	\N
3857	LAS QUINTAS	21	6311	f	1	\N	\N
3858	LOS TOROS	21	6311	f	1	\N	\N
3859	LUNA	21	8212	f	1	\N	\N
3860	MONTE RALO	21	6309	f	1	\N	\N
3861	PERU	21	8212	f	1	\N	\N
3862	PICHE CONA LAUQUEN	21	8212	f	1	\N	\N
3863	REMECO	21	6311	f	1	\N	\N
3864	SALINAS MARI MANUEL	21	6309	f	1	\N	\N
3865	SAN MIGUEL	21	8212	f	1	\N	\N
3866	SANTA ANA	21	6309	f	1	\N	\N
3867	ABRAMO	21	8212	f	1	\N	\N
3868	BERNASCONI	21	8204	f	1	\N	\N
3869	CAMPO CICARE	21	8208	f	1	\N	\N
3870	CAMPO DE SALAS	21	8208	f	1	\N	\N
3871	CAMPO NICHOLSON	21	8208	f	1	\N	\N
3872	COLONIA BEATRIZ	21	8208	f	1	\N	\N
3873	COLONIA ESPA	21	8206	f	1	\N	\N
3874	COLONIA HELVECIA	21	8206	f	1	\N	\N
3875	COLONIA VASCONGADA	21	8208	f	1	\N	\N
3876	COLONIA VILLA ALBA	21	8206	f	1	\N	\N
3877	COTITA	21	8212	f	1	\N	\N
3878	DOS AMIGOS	21	8212	f	1	\N	\N
3879	DOS DE IPI	21	8212	f	1	\N	\N
3880	DOS VIOLETAS	21	8212	f	1	\N	\N
3881	EL LUCERO	21	8212	f	1	\N	\N
3882	EL MIRADOR	21	8212	f	1	\N	\N
3883	EL TRIGO	21	8206	f	1	\N	\N
3884	EL VASQUITO	21	8206	f	1	\N	\N
3885	GENERAL SAN MARTIN	21	8206	f	1	\N	\N
3886	HUCAL	21	8212	f	1	\N	\N
3887	IPI	21	8212	f	1	\N	\N
3888	JACINTO ARAUZ	21	8208	f	1	\N	\N
3889	LA ADMINISTRACION	21	8212	f	1	\N	\N
3890	LA CATITA	21	8212	f	1	\N	\N
3891	LA COLORADA CHICA	21	8206	f	1	\N	\N
3892	LA COLORADA GRANDE	21	8206	f	1	\N	\N
3893	LA CONSTANCIA	21	8212	f	1	\N	\N
3894	LA ESTRELLA DEL SUD	21	8212	f	1	\N	\N
3895	LA ISABEL	21	8212	f	1	\N	\N
3896	LA JUANITA	21	8206	f	1	\N	\N
3897	LA MARIA	21	8212	f	1	\N	\N
3898	LA MARIA ELISA	21	8212	f	1	\N	\N
3899	LA PORTE	21	8206	f	1	\N	\N
3900	LA PRIMERA	21	8206	f	1	\N	\N
3901	LA PUMA	21	8206	f	1	\N	\N
3902	LA UNION	21	8212	f	1	\N	\N
3903	LA VICTORIA	21	8212	f	1	\N	\N
3904	LOTE 17 ESCUELA 121	21	8206	f	1	\N	\N
3905	LOTE 18 ESCUELA 158	21	8206	f	1	\N	\N
3906	LOTE 20	21	8204	f	1	\N	\N
3907	LOTE 22 IPI	21	8212	f	1	\N	\N
3908	LOTE 23 ESCUELA 264	21	8206	f	1	\N	\N
3909	LOTE 7 ESCUELA 270	21	8206	f	1	\N	\N
3910	LOTE 8 ESCUELA 179	21	6319	f	1	\N	\N
3911	LOTE 8	21	8212	f	1	\N	\N
3912	MINAS DE SAL	21	8206	f	1	\N	\N
3913	REMECO	21	8212	f	1	\N	\N
3914	SAN AQUILINO	21	8212	f	1	\N	\N
3915	SAN DIEGO	21	8212	f	1	\N	\N
3916	SAN JUAN	21	8212	f	1	\N	\N
3917	TRAICO	21	8206	f	1	\N	\N
3918	TRAICO GRANDE	21	8208	f	1	\N	\N
3919	TRES BOTONES	21	8212	f	1	\N	\N
3920	TRES NACIONES	21	8212	f	1	\N	\N
3921	TRIBULUCI	21	8212	f	1	\N	\N
3922	TRUBULUCO	21	8212	f	1	\N	\N
3923	VILLA ALBA	21	8206	f	1	\N	\N
3924	VILLA MENCUELLE	21	8208	f	1	\N	\N
3925	EL BOQUERON	21	8200	f	1	\N	\N
3926	LA ASTURIANA	21	8201	f	1	\N	\N
3927	LAS DOS NACIONES	21	8200	f	1	\N	\N
3928	LIHUE CALEL	21	8201	f	1	\N	\N
3929	LIMAY MAHUIDA	21	8201	f	1	\N	\N
3930	SIERRAS DE LIHUEL CALEL	21	8200	f	1	\N	\N
3931	CUCHILLO CO	21	8214	f	1	\N	\N
3932	EL PORVENIR	21	8214	f	1	\N	\N
3933	JULIAN A MANSILLA	21	8201	f	1	\N	\N
3934	CAICHUE	21	6321	f	1	\N	\N
3935	CARRO QUEMADO	21	6319	f	1	\N	\N
3936	CHACRAS DE VICTORICA	21	6319	f	1	\N	\N
3937	COLONIA EL PORVENIR	21	6321	f	1	\N	\N
3938	COSTA DEL SALADO	21	6321	f	1	\N	\N
3939	DOS AMIGOS	21	6321	f	1	\N	\N
3940	EL DESTINO	21	6321	f	1	\N	\N
3941	EL DURAZNO	21	6319	f	1	\N	\N
3942	EL MATE	21	6321	f	1	\N	\N
3943	EL ODRE	21	6321	f	1	\N	\N
3944	EL REFUGIO	21	6321	f	1	\N	\N
3945	EL RETIRO	21	6321	f	1	\N	\N
3946	EL SILENCIO	21	6321	f	1	\N	\N
3947	GUADALOZA	21	6319	f	1	\N	\N
3948	JAGUEL DEL ESQUINERO	21	6321	f	1	\N	\N
3949	JAGUEL DEL MONTE	21	6321	f	1	\N	\N
3950	JUZGADO VIEJO	21	6321	f	1	\N	\N
3951	LA CATALINA	21	6321	f	1	\N	\N
3952	LA CIENAGA	21	6321	f	1	\N	\N
3953	LA CONSTANCIA	21	6321	f	1	\N	\N
3954	LA ELENITA	21	6321	f	1	\N	\N
3955	LA ELIA	21	6321	f	1	\N	\N
3956	LA ELINA	21	6321	f	1	\N	\N
3957	LA ESMERALDA	21	6321	f	1	\N	\N
3958	LA ESTRELLA	21	6321	f	1	\N	\N
3959	LA EULOGIA	21	6321	f	1	\N	\N
3960	LA FE	21	6321	f	1	\N	\N
3961	LA FLORENCIA	21	6317	f	1	\N	\N
3962	LA GUADALOSA	21	6321	f	1	\N	\N
3963	LA ISABEL	21	6321	f	1	\N	\N
3964	LA LAURENTINA	21	6321	f	1	\N	\N
3965	LA LUZ	21	6321	f	1	\N	\N
3966	LA MARCELA	21	6321	f	1	\N	\N
3967	LA MOROCHA	21	6319	f	1	\N	\N
3968	LA PENCOSA	21	6321	f	1	\N	\N
3969	LA RAZON	21	6321	f	1	\N	\N
3970	LA TINAJERA	21	6321	f	1	\N	\N
3971	LA UNION	21	6321	f	1	\N	\N
3972	LA VERDE	21	6321	f	1	\N	\N
3973	LA ZOTA	21	6321	f	1	\N	\N
3974	LABAL	21	6319	f	1	\N	\N
3975	LEONA REDONDA	21	6321	f	1	\N	\N
3976	LOMA REDONDA	21	6321	f	1	\N	\N
3977	LOMAS DE GATICA	21	6321	f	1	\N	\N
3978	LOMAS OMBU	21	6321	f	1	\N	\N
3979	LOS MANANTIALES	21	6321	f	1	\N	\N
3980	LOS TRES POZOS	21	6321	f	1	\N	\N
3981	LOTE 5 LUAN TORO	21	6317	f	1	\N	\N
3982	LOVENTUEL	21	6317	f	1	\N	\N
3983	LUAN TORO	21	6317	f	1	\N	\N
3984	MANANTIALES	21	6321	f	1	\N	\N
3985	MAYACO	21	6321	f	1	\N	\N
3986	NAHUEL NAPA	21	6321	f	1	\N	\N
3987	NANQUEL HUITRE	21	6321	f	1	\N	\N
3988	POITAGUE	21	6319	f	1	\N	\N
3989	SAN EMILIO	21	6321	f	1	\N	\N
3990	SAN FRANCISCO	21	6319	f	1	\N	\N
3991	SAN JOSE	21	6321	f	1	\N	\N
3992	TELEN	21	6321	f	1	\N	\N
3993	VICTORICA	21	6319	f	1	\N	\N
3994	ARGENTINA BELVEDERE	21	6367	f	1	\N	\N
3995	AZTEAZU	21	6365	f	1	\N	\N
3996	BARRIO EL MOLINO	21	6360	f	1	\N	\N
3997	CAIMI	21	6361	f	1	\N	\N
3998	CARLOS BERG	21	6360	f	1	\N	\N
3999	COLONIA LA CARLOTA	21	6315	f	1	\N	\N
4000	EL BELGICA	21	6331	f	1	\N	\N
4001	EL PARQUE	21	6331	f	1	\N	\N
4002	GENERAL PICO	21	6360	f	1	\N	\N
4003	LA BARRANCOSA	21	6365	f	1	\N	\N
4004	LA CHAPELLE	21	6360	f	1	\N	\N
4005	LA GAVENITA	21	6361	f	1	\N	\N
4006	LA GUE	21	6360	f	1	\N	\N
4007	LA TERESITA	21	6361	f	1	\N	\N
4008	LAS TRES HERMANAS	21	6331	f	1	\N	\N
4009	MOCOVI	21	6360	f	1	\N	\N
4010	PAVON	21	6331	f	1	\N	\N
4011	RUCAHUE	21	6331	f	1	\N	\N
4012	SAN ALBERTO	21	6331	f	1	\N	\N
4013	SAN BENITO	21	6331	f	1	\N	\N
4014	SAN IGNACIO	21	6360	f	1	\N	\N
4015	SAN ILDEFONSO	21	6365	f	1	\N	\N
4016	SAN JOAQUIN	21	6360	f	1	\N	\N
4017	SAN JOSE	21	6360	f	1	\N	\N
4018	SANTA CATALINA	21	6365	f	1	\N	\N
4019	SANTA ELENA	21	6360	f	1	\N	\N
4020	SANTA INES	21	6360	f	1	\N	\N
4021	SPELUZZI	21	6365	f	1	\N	\N
4022	ZONA RURAL DORILA	21	6365	f	1	\N	\N
4023	25 DE MAYO	21	8201	f	1	\N	\N
4024	COLONIA GOBERNADOR AYALA	21	8307	f	1	\N	\N
4025	EL ESCABEL	21	8201	f	1	\N	\N
4026	GOBERNADOR AYALA	21	8201	f	1	\N	\N
4027	LA BOTA	21	8307	f	1	\N	\N
4028	LA COPELINA	21	8307	f	1	\N	\N
4029	PASO LA BALSA	21	8307	f	1	\N	\N
4030	PUELEN	21	8307	f	1	\N	\N
4031	SAN SALVADOR	21	8201	f	1	\N	\N
4032	ALFREDO PE	21	6333	f	1	\N	\N
4033	COLONIA BARON	21	6315	f	1	\N	\N
4034	COLONIA BEAUFORT	21	6331	f	1	\N	\N
4035	COLONIA GIUSTI	21	6331	f	1	\N	\N
4036	COLONIA LA ABUNDANCIA	21	6333	f	1	\N	\N
4037	COLONIA LA SARA	21	6333	f	1	\N	\N
4038	COLONIA SAN JOSE	21	6315	f	1	\N	\N
4039	COLONIA SANTA CECILIA	21	6333	f	1	\N	\N
4040	CURILCO	21	6331	f	1	\N	\N
4041	HUELEN	21	6333	f	1	\N	\N
4042	LA CAUTIVA	21	6333	f	1	\N	\N
4043	LA CELINA	21	6333	f	1	\N	\N
4044	LA DELICIA	21	6333	f	1	\N	\N
4045	LA ENRIQUETA	21	6333	f	1	\N	\N
4046	LA OLLA	21	6333	f	1	\N	\N
4047	LA PUMA	21	6360	f	1	\N	\N
4048	LOS PIRINEOS	21	6315	f	1	\N	\N
4049	LOTE 25 ESCUELA 178	21	6315	f	1	\N	\N
4050	LOTE 6 ESCUELA 171	21	6315	f	1	\N	\N
4051	MARI MARI	21	6333	f	1	\N	\N
4052	MIGUEL CANE	21	6331	f	1	\N	\N
4053	QUEMU QUEMU	21	6333	f	1	\N	\N
4054	RELMO	21	6331	f	1	\N	\N
4055	SAN MIGUEL	21	6331	f	1	\N	\N
4056	SANTA ELVIRA	21	6333	f	1	\N	\N
4057	SOL DE MAYO	21	6333	f	1	\N	\N
4058	TRILI	21	6365	f	1	\N	\N
4059	VILLA MIRASOL	21	6315	f	1	\N	\N
4060	VILLA SAN JOSE	21	6315	f	1	\N	\N
4061	ZONA RURAL	21	6331	f	1	\N	\N
4062	ZONA RURAL DE MIRASOL	21	6315	f	1	\N	\N
4063	CALEUFU	21	6387	f	1	\N	\N
4064	CARAMAN	21	6387	f	1	\N	\N
4065	CHAMAICO	21	6214	f	1	\N	\N
4066	COLONIA EL TIGRE	21	6385	f	1	\N	\N
4067	COLONIA LA MARGARITA	21	6214	f	1	\N	\N
4068	COLONIA LAS PIEDRITAS	21	6385	f	1	\N	\N
4069	COLONIA SAN BASILIO	21	6214	f	1	\N	\N
4070	EL GUANACO	21	6205	f	1	\N	\N
4071	EL TAJAMAR	21	6205	f	1	\N	\N
4072	INGENIERO FOSTER	21	6385	f	1	\N	\N
4073	JARDON	21	6214	f	1	\N	\N
4074	LA MARGARITA	21	6214	f	1	\N	\N
4075	LA MARUJA	21	6385	f	1	\N	\N
4076	LAS DELICIAS	21	6214	f	1	\N	\N
4077	LAS PIEDRITAS	21	6387	f	1	\N	\N
4078	LOTE 11 ESCUELA 107	21	6213	f	1	\N	\N
4079	LOTE 15 ESCUELA 18	21	6387	f	1	\N	\N
4080	LOTE 15	21	6213	f	1	\N	\N
4081	LOTE 4	21	6387	f	1	\N	\N
4082	LOTE 5 CALEUFU ESC 120	21	6205	f	1	\N	\N
4083	PARERA	21	6213	f	1	\N	\N
4084	PICHI HUINCA	21	6385	f	1	\N	\N
4085	QUETREQUEN	21	6212	f	1	\N	\N
4086	RANCUL	21	6214	f	1	\N	\N
4087	SAN BASILIO	21	6214	f	1	\N	\N
4088	SAN MARCELO	21	6214	f	1	\N	\N
4089	ADOLFO VAN PRAET	21	6212	f	1	\N	\N
4090	ALTA ITALIA	21	6207	f	1	\N	\N
4091	CHANILAO	21	6201	f	1	\N	\N
4092	EL OLIVO	21	6203	f	1	\N	\N
4093	EL TIGRE	21	6203	f	1	\N	\N
4094	EL TORDILLO	21	6212	f	1	\N	\N
4095	EMBAJADOR MARTINI	21	6203	f	1	\N	\N
4096	FALUCHO	21	6212	f	1	\N	\N
4097	INGENIERO LUIGGI	21	6205	f	1	\N	\N
4098	LA ELINA	21	6203	f	1	\N	\N
4099	LA VOLUNTAD	21	6228	f	1	\N	\N
4100	LOTE 2 LA ELINA	21	6203	f	1	\N	\N
4101	MAISONNAVE	21	6212	f	1	\N	\N
4102	OJEDA	21	6207	f	1	\N	\N
4103	REALICO	21	6200	f	1	\N	\N
4104	SAN JUAN SIMSON	21	6212	f	1	\N	\N
4105	SANTA GRACIA	21	6212	f	1	\N	\N
4106	TRES HERMANOS QUETREQUEN	21	6212	f	1	\N	\N
4107	BAJO DE LAS PALOMAS	21	6313	f	1	\N	\N
4108	BOLICHE LA ARA	21	6301	f	1	\N	\N
4109	CACHIRULO	21	6303	f	1	\N	\N
4110	CALCHAHUE	21	6303	f	1	\N	\N
4111	CHACU	21	6303	f	1	\N	\N
4112	CHAPALCO	21	6303	f	1	\N	\N
4113	COLONIA FERRARO	21	6303	f	1	\N	\N
4114	COLONIA RAMON QUINTAS	21	6303	f	1	\N	\N
4115	COLONIA ROCA	21	6303	f	1	\N	\N
4116	EL EUCALIPTO CARRO QUEMADO	21	6319	f	1	\N	\N
4117	EL VOLANTE	21	6303	f	1	\N	\N
4118	LA AVANZADA	21	6325	f	1	\N	\N
4119	LA BAYA	21	6303	f	1	\N	\N
4120	LA BAYA MUERTA	21	6303	f	1	\N	\N
4121	LA CELINA	21	6303	f	1	\N	\N
4122	LA CELMIRA	21	6303	f	1	\N	\N
4123	LA ESTHER	21	6325	f	1	\N	\N
4124	LA VANGUARDIA	21	6303	f	1	\N	\N
4125	LINDO VER	21	6303	f	1	\N	\N
4126	LOS ALAMOS	21	6325	f	1	\N	\N
4127	LOS ALGARROBOS	21	6303	f	1	\N	\N
4128	NAICO	21	6325	f	1	\N	\N
4129	NERRE CO	21	6303	f	1	\N	\N
4130	OFICIAL E SEGURA	21	6303	f	1	\N	\N
4131	PARQUE LURO	21	6325	f	1	\N	\N
4132	PICHI HUILCO	21	6303	f	1	\N	\N
4133	RAMON QUINTAS	21	6303	f	1	\N	\N
4134	SAN HUMBERTO	21	6325	f	1	\N	\N
4135	SANTIAGO ORELLANO	21	6325	f	1	\N	\N
4136	TA HUILCO	21	6303	f	1	\N	\N
4137	TOAY	21	6303	f	1	\N	\N
4138	ARATA	21	6385	f	1	\N	\N
4139	CAMPO SALUSSO	21	6369	f	1	\N	\N
4140	COLONIA MIGLIORI	21	6367	f	1	\N	\N
4141	METILEO	21	6367	f	1	\N	\N
4142	MINISTRO ORLANDO	21	6367	f	1	\N	\N
4143	SAN JOAQUIN METILEO	21	6367	f	1	\N	\N
4144	TRENEL	21	6369	f	1	\N	\N
4145	ZONA RURAL	21	6369	f	1	\N	\N
4146	ATALIVA ROCA	21	6301	f	1	\N	\N
4147	BARRANCAS COLORADAS	21	8201	f	1	\N	\N
4148	CERRO AZUL	21	8201	f	1	\N	\N
4149	CERRO BAYO	21	8201	f	1	\N	\N
4150	CERRO LA BOTA	21	8201	f	1	\N	\N
4151	CHACHARRAMENDI	21	8201	f	1	\N	\N
4152	COLONIA CAZAUX	21	8214	f	1	\N	\N
4153	COLONIA DEVOTO	21	6325	f	1	\N	\N
4154	COLONIA LA AMARGA	21	6325	f	1	\N	\N
4155	COLONIA LA MUTUA	21	8214	f	1	\N	\N
4156	COLONIA LIA Y ALLENDE	21	8200	f	1	\N	\N
4157	COLONIA MEDANO COLORADO	21	8214	f	1	\N	\N
4158	COLONIA MINISTRO LOBOS	21	6325	f	1	\N	\N
4159	COLONIA SANTA CLARA	21	8214	f	1	\N	\N
4160	COLONIA SANTA MARIA	21	8214	f	1	\N	\N
4161	EL CARANCHO	21	8200	f	1	\N	\N
4162	EL CHILLEN	21	6325	f	1	\N	\N
4163	EL DESCANSO	21	8214	f	1	\N	\N
4164	EL MADRIGAL	21	8200	f	1	\N	\N
4165	EL PIMIA	21	8214	f	1	\N	\N
4166	EL VERANEO	21	8200	f	1	\N	\N
4167	EPU PEL	21	8214	f	1	\N	\N
4168	GENERAL ACHA	21	8200	f	1	\N	\N
4169	LA AURORA	21	8200	f	1	\N	\N
4170	LA CHITA	21	8200	f	1	\N	\N
4171	LA ESCONDIDA	21	8200	f	1	\N	\N
4172	LA LONJA	21	8200	f	1	\N	\N
4173	LA LUCHA LA REFORMA	21	8201	f	1	\N	\N
4174	LA MAGDALENA	21	8200	f	1	\N	\N
4175	LA MODERNA	21	8200	f	1	\N	\N
4176	LA NILDA	21	8200	f	1	\N	\N
4177	LA PALOMA	21	8200	f	1	\N	\N
4178	LA PAMPITA	21	8200	f	1	\N	\N
4179	LA SORPRESA	21	8200	f	1	\N	\N
4180	LAS ACACIAS	21	8200	f	1	\N	\N
4181	LOTE 10	21	8200	f	1	\N	\N
4182	LOTE 11	21	8200	f	1	\N	\N
4183	LOTE 12	21	8200	f	1	\N	\N
4184	LOTE 13	21	8200	f	1	\N	\N
4185	LOTE 18	21	8200	f	1	\N	\N
4186	LOTE 19	21	8200	f	1	\N	\N
4187	LOTE 21	21	8200	f	1	\N	\N
4188	LOTE 22	21	8200	f	1	\N	\N
4189	LOTE 3	21	8200	f	1	\N	\N
4190	MARACO	21	8200	f	1	\N	\N
4191	MARACO CHICO	21	8200	f	1	\N	\N
4192	MEDANO COLORADO	21	8200	f	1	\N	\N
4193	QUEHUE	21	8203	f	1	\N	\N
4194	QUI	21	8200	f	1	\N	\N
4195	SANTA CLARA	21	8214	f	1	\N	\N
4196	SANTA MARIA	21	8214	f	1	\N	\N
4197	UNANUE	21	8214	f	1	\N	\N
4198	UTRACAN	21	8203	f	1	\N	\N
4199	VALLE ARGENTINO	21	8200	f	1	\N	\N
4200	VALLE DAZA	21	8200	f	1	\N	\N
4201	ARROYO VERDE	17	8532	f	1	\N	\N
4202	BAHIA CRACHER	17	9120	f	1	\N	\N
4203	BAJO DEL GUALICHO	17	9121	f	1	\N	\N
4204	BAJO BARTOLO	17	9121	f	1	\N	\N
4205	BAJO LAS DAMAJUANAS	17	9121	f	1	\N	\N
4206	CALETA VALDEZ	17	9121	f	1	\N	\N
4207	EL DESEMPE	17	9120	f	1	\N	\N
4208	EL PASTIZAL	17	9121	f	1	\N	\N
4209	EL PIQUILLIN	17	9121	f	1	\N	\N
4210	EL QUILIMUAY	17	9121	f	1	\N	\N
4211	EL RUANO	17	9121	f	1	\N	\N
4212	EL SALITRAL	17	9121	f	1	\N	\N
4213	EMPALME PUERTO LOBOS	17	8532	f	1	\N	\N
4214	LA CORONA	17	9121	f	1	\N	\N
4215	LA ROSILLA	17	9121	f	1	\N	\N
4216	LARRALDE	17	9121	f	1	\N	\N
4217	LORETO	17	9121	f	1	\N	\N
4218	MEDANOS	17	9121	f	1	\N	\N
4219	PUERTO LOBOS	17	8532	f	1	\N	\N
4220	PUERTO MADRYN	17	9120	t	1	\N	\N
4221	PUERTO PIRAMIDES	17	9121	f	1	\N	\N
4222	PUERTO SAN ROMAN	17	9121	f	1	\N	\N
4223	PUNTA BAJOS	17	9121	f	1	\N	\N
4224	PUNTA DELGADA	17	9121	f	1	\N	\N
4225	PUNTA NORTE	17	9121	f	1	\N	\N
4226	PUNTA QUIROGA	17	9120	f	1	\N	\N
4227	SALINAS CHICAS	17	9121	f	1	\N	\N
4228	SALINAS GRANDES	17	9121	f	1	\N	\N
4229	SAN JOSE	17	9121	f	1	\N	\N
4230	BUENOS AIRES CHICO	17	9210	f	1	\N	\N
4231	CA	17	9213	f	1	\N	\N
4232	CA	17	9213	f	1	\N	\N
4233	CERRO RADAL	17	8430	f	1	\N	\N
4234	CHOLILA	17	9217	f	1	\N	\N
4235	COLONIA CUSHAMEN	17	9213	f	1	\N	\N
4236	COSTA CHUBUT	17	9210	f	1	\N	\N
4237	COSTA DEL LEPA	17	9201	f	1	\N	\N
4238	CUSHAMEN	17	9211	f	1	\N	\N
4239	EL CAJON	17	9217	f	1	\N	\N
4240	EL COIHUE	17	9211	f	1	\N	\N
4241	EL HOYO	17	8431	f	1	\N	\N
4242	EL MAITEN	17	9210	f	1	\N	\N
4243	EL MIRADOR	17	9201	f	1	\N	\N
4244	EPUYEN	17	9211	f	1	\N	\N
4245	FITHEN VERIN	17	9210	f	1	\N	\N
4246	FITIRHUIN	17	9210	f	1	\N	\N
4247	GUALJAINA	17	9201	f	1	\N	\N
4248	ING BRUNO J THOMAE	17	9210	f	1	\N	\N
4249	LA CASTELLANA	17	9007	f	1	\N	\N
4250	LAGO LEZAMA	17	9217	f	1	\N	\N
4251	LAGO PUELO	17	8431	f	1	\N	\N
4252	LAS GOLONDRINAS	17	8430	f	1	\N	\N
4253	LELEQUE	17	9213	f	1	\N	\N
4254		17	8415	f	1	\N	\N
4255	RANQUIL HUAO	17	9213	f	1	\N	\N
4256	SIEMPRE VIVA	17	9213	f	1	\N	\N
4257	CERRO FOFOCAHUEL	17	9213	f	1	\N	\N
4258	FOFO CAHUEL	17	9213	f	1	\N	\N
4259	BAHIA BUSTAMANTE	17	9111	f	1	\N	\N
4260	BAHIA SOLANO	17	9003	f	1	\N	\N
4261	CA	17	9001	f	1	\N	\N
4262	CA	17	9009	f	1	\N	\N
4263	CA	17	9009	f	1	\N	\N
4264	CA	17	9009	f	1	\N	\N
4265	COMODORO RIVADAVIA	17	9000	f	1	\N	\N
4266	EMPALME A ASTRA	17	9003	f	1	\N	\N
4267	HOLDICH	17	9009	f	1	\N	\N
4268	LA SALAMANCA	17	9007	f	1	\N	\N
4269	PAMPA DEL CASTILLO	17	9000	f	1	\N	\N
4270	PAMPA PELADA	17	9007	f	1	\N	\N
4271	PAMPA SALAMANCA	17	9007	f	1	\N	\N
4272	PICO SALAMANCA	17	9000	f	1	\N	\N
4273	RADA TILLY	17	9001	f	1	\N	\N
4274	RIO CHICO	17	9007	f	1	\N	\N
4275	SIERRA CUADRADA	17	9007	f	1	\N	\N
4276	SIERRA OVERA CHICAS Y GRANDES	17	9007	f	1	\N	\N
4277	CABO RASO	17	9111	f	1	\N	\N
4278	CAMARONES	17	9111	f	1	\N	\N
4279	DOS POZOS	17	9100	f	1	\N	\N
4280	EL JAGUEL	17	9007	f	1	\N	\N
4281	FLORENTINO AMEGHINO	17	9113	f	1	\N	\N
4282	GARAYALDE	17	9007	f	1	\N	\N
4283	MALASPINA	17	9007	f	1	\N	\N
4284	RUTA 3 KILOMETRO 1711	17	9007	f	1	\N	\N
4285	RUTA 3 KILOMETRO 1646	17	9111	f	1	\N	\N
4286	SIERRA COLORADA	17	9007	f	1	\N	\N
4287	UZCUDUN	17	9007	f	1	\N	\N
4288	ALDEA ESCOLAR	17	9203	f	1	\N	\N
4289	ARROYO PERCY	17	9203	f	1	\N	\N
4290	ARROYO PESCADO	17	9200	f	1	\N	\N
4291	CERRO CENTINELA	17	9203	f	1	\N	\N
4292	CERRO MALLACO	17	9200	f	1	\N	\N
4293	CHACRA DE AUSTIN	17	9200	f	1	\N	\N
4294	COLONIA 16 DE OCTUBRE	17	9200	f	1	\N	\N
4295	CORCOVADO	17	9201	f	1	\N	\N
4296	EL BOQUETE	17	9210	f	1	\N	\N
4297	ESQUEL	17	9200	t	1	\N	\N
4298	FUTALEUFU	17	9203	f	1	\N	\N
4299	LAGO RIVADAVIA	17	9217	f	1	\N	\N
4300	LAGO ROSARIO	17	9203	f	1	\N	\N
4301	LAGO VERDE	17	9225	f	1	\N	\N
4302	LAGUNA TERRAPLEN	17	9200	f	1	\N	\N
4303	LEGUA 24	17	9203	f	1	\N	\N
4304	LOS CIPRESES	17	9203	f	1	\N	\N
4305	MALLIN GRANDE CORCOVADO	17	9121	f	1	\N	\N
4306	MATUCANA	17	9200	f	1	\N	\N
4307	MAYOCO	17	9200	f	1	\N	\N
4308	NAHUEL PAN ESTACION FCGR	17	9200	f	1	\N	\N
4309	PARQUE NACIONAL LOS ALERCES	17	9201	f	1	\N	\N
4310	RIO CORINTO	17	9203	f	1	\N	\N
4311	SIERRA DE TECKA	17	9200	f	1	\N	\N
4312	SUNICA	17	9200	f	1	\N	\N
4313	TREVELIN	17	9203	t	1	\N	\N
4314	VALLE FRIO	17	9203	f	1	\N	\N
4315	VILLA FUTALAUFQUEN	17	9200	f	1	\N	\N
4316	ANGOSTURA	17	9105	f	1	\N	\N
4317	ANGOSTURA SEGUNDA	17	9105	f	1	\N	\N
4318	BETESTA	17	9105	f	1	\N	\N
4319	BOCA DE LA ZANJA	17	9107	f	1	\N	\N
4320	BOCA ZANJA SUD	17	9107	f	1	\N	\N
4321	BRYN BROWN	17	9105	f	1	\N	\N
4322	BRYN GWYN	17	9105	f	1	\N	\N
4323	CABA	17	9105	f	1	\N	\N
4324	CAMPAMENTO VILLEGAS	17	9107	f	1	\N	\N
4325	DIQUE FLORENTINO AMEGHINO	17	9101	f	1	\N	\N
4326	DOLAVON	17	9107	f	1	\N	\N
4327	EBENECER	17	9107	f	1	\N	\N
4328	EL ARGENTINO	17	9105	f	1	\N	\N
4329	GAIMAN	17	9105	f	1	\N	\N
4330	GLASFRYN	17	9105	f	1	\N	\N
4331	LOMA REDONDA	17	9105	f	1	\N	\N
4332	MAESTEG	17	9105	f	1	\N	\N
4333	TOMA DE LOS CANALES	17	9107	f	1	\N	\N
4334	TREORKI	17	9105	f	1	\N	\N
4335	VALLE LOS MARTIRES	17	9105	f	1	\N	\N
4336	VALLE DEL RIO CHUBUT	17	9121	f	1	\N	\N
4337	28 DE JULIO	17	9107	f	1	\N	\N
4338	VILLA INES	17	9105	f	1	\N	\N
4339	AGUADA DEL PITO	17	9121	f	1	\N	\N
4340	BAJADA MORENO	17	9121	f	1	\N	\N
4341	CARHUE NIYEO	17	9121	f	1	\N	\N
4342	CERRO SANTA ANA	17	9100	f	1	\N	\N
4343	COLELACHE	17	9121	f	1	\N	\N
4344	EL CHACAY DPTO GASTRE	17	9121	f	1	\N	\N
4345	EL ESCORIAL	17	9121	f	1	\N	\N
4346	GASTRE	17	9121	f	1	\N	\N
4347	LAGUNITA SALADA	17	9121	f	1	\N	\N
4348	PIRRE MAHUIDA	17	9121	f	1	\N	\N
4349	PLANCUNTRE	17	9121	f	1	\N	\N
4350	SACANANA	17	9121	f	1	\N	\N
4351	TAQUETREN	17	9201	f	1	\N	\N
4352	CARRENLEUFU	17	9201	f	1	\N	\N
4353	COLAN CONHUE	17	9201	f	1	\N	\N
4354	COLONIA EPULEF	17	9201	f	1	\N	\N
4355	EL CRONOMETRO	17	9201	f	1	\N	\N
4356	EL CUCHE	17	9201	f	1	\N	\N
4357	EL KAQUEL	17	9201	f	1	\N	\N
4358	EL MOLLE	17	9220	f	1	\N	\N
4359	EL POYO	17	9201	f	1	\N	\N
4360	ESTANCIA LA MIMOSA	17	9201	f	1	\N	\N
4361	ESTANCIA PAMPA CHICA	17	9201	f	1	\N	\N
4362	LANGUI	17	9201	f	1	\N	\N
4363	LAS SALINAS	17	9201	f	1	\N	\N
4364	MALLIN BLANCO	17	9201	f	1	\N	\N
4365	PAMPA DE AGNIA	17	9201	f	1	\N	\N
4366	PAMPA TEPUEL	17	9201	f	1	\N	\N
4367	PASO DEL SAPO	17	9201	f	1	\N	\N
4368	PIEDRA PARADA	17	9201	f	1	\N	\N
4369	POCITOS DE QUICHAURA	17	9201	f	1	\N	\N
4370	TECKA	17	9201	f	1	\N	\N
4371	VALLE DEL TECKA	17	9201	f	1	\N	\N
4372	VALLE GARIN	17	9201	f	1	\N	\N
4373	VALLE HONDO	17	9221	f	1	\N	\N
4374	ALTO DE LAS PLUMAS	17	9101	f	1	\N	\N
4375	CABEZA DE BUEY	17	9101	f	1	\N	\N
4376	EL MIRASOL	17	9101	f	1	\N	\N
4377	LAGUNA GRANDE	17	9107	f	1	\N	\N
4378	LAS CHAPAS	17	9107	f	1	\N	\N
4379	LAS PLUMAS	17	9101	f	1	\N	\N
4380	ARROYO GUILAIA	17	9207	f	1	\N	\N
4381	CAJON DE GINEBRA CHICO	17	9201	f	1	\N	\N
4382	CAJON DE GINEBRA GRANDE	17	9201	f	1	\N	\N
4383	CA	17	9207	f	1	\N	\N
4384	CERRO CONDOR	17	9207	f	1	\N	\N
4385	CERRO LONCO TRAPIAL	17	9201	f	1	\N	\N
4386	EL CALAFATE	17	9201	t	1	\N	\N
4387	EL CANQUEL	17	9207	f	1	\N	\N
4388	EL PAJARITO	17	9201	f	1	\N	\N
4389	EL SOMBRERO	17	9207	f	1	\N	\N
4390	LA BOMBILLA	17	9207	f	1	\N	\N
4391	LA PRIMAVERA	17	9201	f	1	\N	\N
4392	LAS CORTADERAS	17	9207	f	1	\N	\N
4393	LAS HORQUETAS	17	9207	f	1	\N	\N
4394	LOS ALTARES	17	9207	f	1	\N	\N
4395	LOS MANANTIALES	17	9207	f	1	\N	\N
4396	PASO DE INDIOS	17	9207	f	1	\N	\N
4397	SIERRA NEVADA PASO DE INDIOS	17	9207	f	1	\N	\N
4398	TORO HOSCO	17	9207	f	1	\N	\N
4399	BAJO DE LOS HUESOS	17	9103	f	1	\N	\N
4400	BASE AERONAVAL ALMIRANTE IRIZA	17	9101	f	1	\N	\N
4401	CASA BLANCA	17	9103	f	1	\N	\N
4402	CHARQUE CHICO	17	9103	f	1	\N	\N
4403	PLAYA UNION	17	9103	f	1	\N	\N
4404	PUENTE HENDRE	17	9101	f	1	\N	\N
4405	PUNTA NINFAS	17	9120	f	1	\N	\N
4406	RAWSON	17	9103	f	1	\N	\N
4407	SOL DE MAYO	17	9103	f	1	\N	\N
4408	ALDEA APELEG	17	9033	f	1	\N	\N
4409	ALDEA BELEIRO	17	9037	f	1	\N	\N
4410	ALTO RIO MAYO	17	9037	f	1	\N	\N
4411	ALTO RIO SENGUER	17	9033	f	1	\N	\N
4412	ARROYO CHALIA	17	9035	f	1	\N	\N
4413	ARROYO GATO	17	9033	f	1	\N	\N
4414	BAJO LA CANCHA	17	9031	f	1	\N	\N
4415	DOCTOR RICARDO ROJAS	17	9035	f	1	\N	\N
4416	EL COITE	17	9033	f	1	\N	\N
4417	EL PORVENIR	17	9227	f	1	\N	\N
4418	EL TRIANA	17	9037	f	1	\N	\N
4419	FACUNDO	17	9031	f	1	\N	\N
4420	HITO 45	17	9039	f	1	\N	\N
4421	HITO 50	17	9039	f	1	\N	\N
4422	LA CANCHA	17	9039	f	1	\N	\N
4423	LA LAURITA	17	9227	f	1	\N	\N
4424	LA NICOLASA	17	9039	f	1	\N	\N
4425	LA PEPITA	17	9033	f	1	\N	\N
4426	LA SIBERIA	17	9039	f	1	\N	\N
4427	LAGO BLANCO	17	9039	f	1	\N	\N
4428	LAGO FONTANA	17	9033	f	1	\N	\N
4429	LOS TAMARISCOS	17	9031	f	1	\N	\N
4430	PASO MORENO	17	9227	f	1	\N	\N
4431	PASTOS BLANCOS	17	9033	f	1	\N	\N
4432	RIO FRIAS	17	9227	f	1	\N	\N
4433	RIO MAYO	17	9030	f	1	\N	\N
4434	SIERRA NEVADA BUEN PASTO	17	9023	f	1	\N	\N
4435	VALLE HUEMULES	17	9039	f	1	\N	\N
4436	ARROYO QUILLA	17	9020	f	1	\N	\N
4437	BUEN PASTO	17	9023	f	1	\N	\N
4438	CA	17	9020	f	1	\N	\N
4439	CA	17	9020	f	1	\N	\N
4440	COLHUE HUAPI	17	9021	f	1	\N	\N
4441	COLONIA GERMANIA	17	9020	f	1	\N	\N
4442	COSTA RIO CHICO	17	9020	f	1	\N	\N
4443	ENRIQUE HERMITTE	17	9020	f	1	\N	\N
4444	KILOMETRO 191	17	9020	f	1	\N	\N
4445	LAGO MUSTERS	17	9023	f	1	\N	\N
4446	LAGUNA DEL MATE	17	9020	f	1	\N	\N
4447	LAGUNA PALACIO	17	9020	f	1	\N	\N
4448	LAS PULGAS	17	9020	f	1	\N	\N
4449	MANANTIAL GRANDE	17	9020	f	1	\N	\N
4450	PASO DE TORRES	17	9020	f	1	\N	\N
4451	SARMIENTO	17	9020	f	1	\N	\N
4452	SIERRA CORRIENTES	17	9020	f	1	\N	\N
4453	SIERRA VICTORIA	17	9020	f	1	\N	\N
4454	VALLE HERMOSO	17	9020	f	1	\N	\N
4455	ALTO RIO PICO	17	9223	f	1	\N	\N
4456	ARENOSO	17	9225	f	1	\N	\N
4457	CA	17	9223	f	1	\N	\N
4458	CA	17	9220	f	1	\N	\N
4459	CASA BLANCA	17	9220	f	1	\N	\N
4460	CERRO NEGRO	17	9223	f	1	\N	\N
4461	CORRALITOS	17	9220	f	1	\N	\N
4462	EL CHERQUE	17	9223	f	1	\N	\N
4463	EL SHAMAN	17	9223	f	1	\N	\N
4464	EL TROPEZON	17	9223	f	1	\N	\N
4465	GOBERNADOR COSTA	17	9223	f	1	\N	\N
4466	HITO 43	17	9225	f	1	\N	\N
4467	JOSE DE SAN MARTIN	17	9220	f	1	\N	\N
4468	LAGO VINTTER	17	9225	f	1	\N	\N
4469	LAGUNA BLANCA	17	9220	f	1	\N	\N
4470	LAGUNA DE VACAS	17	9121	f	1	\N	\N
4471	LAGUNA VERDE	17	9220	f	1	\N	\N
4472	LAS MULAS	17	9223	f	1	\N	\N
4473	LAS PAMPAS	17	9225	f	1	\N	\N
4474	LENZANILLEO	17	9223	f	1	\N	\N
4475	LOS CORRALITOS	17	9223	f	1	\N	\N
4476	MATA GRANDE	17	9220	f	1	\N	\N
4477	NIRIGUAO	17	9223	f	1	\N	\N
4478	NIRIGUCE PAMPA	17	9223	f	1	\N	\N
4479	ESTANCIA NUEVA LUBECKA	17	9227	f	1	\N	\N
4480	PIEDRA SHOTEL	17	9227	f	1	\N	\N
4481	PUTRACHOIQUE	17	9223	f	1	\N	\N
4482	RIO PICO	17	9225	f	1	\N	\N
4483	TRES PICOS	17	9223	f	1	\N	\N
4484	AGUADA DE LAS TEJAS	17	9121	f	1	\N	\N
4485	BAJADA DEL DIABLO	17	9101	f	1	\N	\N
4486	CA	17	9121	f	1	\N	\N
4487	CA	17	9121	f	1	\N	\N
4488	CA	17	9121	f	1	\N	\N
4489	CATAYCO	17	9120	f	1	\N	\N
4490	CERRO PICHALAO	17	9120	f	1	\N	\N
4491	CHACAY ESTE	17	9121	f	1	\N	\N
4492	CHACAY OESTE	17	9121	f	1	\N	\N
4493	CHASICO	17	9121	f	1	\N	\N
4494	EL ALAMO	17	9121	f	1	\N	\N
4495	ESTANCIA EL MORO	17	9121	f	1	\N	\N
4496	GAN GAN	17	9121	f	1	\N	\N
4497	LAGUNA FRIA	17	9121	f	1	\N	\N
4498	MALLIN GRANDE	17	9121	f	1	\N	\N
4499	PAINALUF	17	9121	f	1	\N	\N
4500	SEPRUCAL	17	9121	f	1	\N	\N
4501	SIERRA CHATA	17	9121	f	1	\N	\N
4502	SIERRA ROSADA	17	9121	f	1	\N	\N
4503	TALAGAPA	17	9121	f	1	\N	\N
4504	TATUEN	17	9121	f	1	\N	\N
4505	TELSEN	17	9121	f	1	\N	\N
4506	ALUMINE	20	8345	f	1	\N	\N
4507	ARROYO QUILLEN	20	8341	f	1	\N	\N
4508	CARRI LIL	20	8345	f	1	\N	\N
4509	EL DORMIDO	20	8341	f	1	\N	\N
4510	EL GATO	20	8341	f	1	\N	\N
4511	HARAS PATRIA	20	8345	f	1	\N	\N
4512	KILCA CASA	20	8345	f	1	\N	\N
4513	LA ANGOSTURA DE ICALMA	20	8345	f	1	\N	\N
4514	LA ARBOLEDA	20	8341	f	1	\N	\N
4515	LA OFELIA	20	8341	f	1	\N	\N
4516	LAGOTERA	20	8345	f	1	\N	\N
4517	LITRAN	20	8345	f	1	\N	\N
4518	LONCO LUAN	20	8345	f	1	\N	\N
4519	LONCO MULA	20	8345	f	1	\N	\N
4520	MALALCO	20	8341	f	1	\N	\N
4521	MOQUEHUE	20	8345	f	1	\N	\N
4522	PAMPA DE LONCO LUAN	20	8345	f	1	\N	\N
4523	CHANQUIL QUILLA	20	8345	f	1	\N	\N
4524	QUILCA	20	8345	f	1	\N	\N
4525	QUILLEN	20	8341	f	1	\N	\N
4526	RAHUE	20	8341	f	1	\N	\N
4527	RUCA CHOROY ARRIBA	20	8345	f	1	\N	\N
4528	SAINUCO	20	8345	f	1	\N	\N
4529	SAN JUAN RAHUE	20	8341	f	1	\N	\N
4530	VILLA PEHUENIA	20	8345	f	1	\N	\N
4531	A	20	8305	f	1	\N	\N
4532	AUCA MAHUIDA	20	8305	f	1	\N	\N
4533	LOS CHIHUIDOS	20	8305	f	1	\N	\N
4534	LOS CHINITOS	20	8305	f	1	\N	\N
4535	PUNTA DE SIERRA	20	8305	f	1	\N	\N
4536	SAN PATRICIO DEL CHA	20	8305	f	1	\N	\N
4537	TRATAYEN	20	8305	f	1	\N	\N
4538	AGUADA FLORENCIO	20	8340	f	1	\N	\N
4539	BAJADA DEL MARUCHO	20	8340	f	1	\N	\N
4540	CA	20	8375	f	1	\N	\N
4541	CATAN LIL	20	8341	f	1	\N	\N
4542	CERRO GATO	20	8375	f	1	\N	\N
4543	CHACAYCO	20	8340	f	1	\N	\N
4544	CHARAHUILLA	20	8341	f	1	\N	\N
4545	EL OVERO	20	8340	f	1	\N	\N
4546	ESPINAZO DEL ZORRO	20	8341	f	1	\N	\N
4547	FORTIN 1 DE MAYO	20	8341	f	1	\N	\N
4548	LA NEGRA	20	8375	f	1	\N	\N
4549	LAJA	20	8341	f	1	\N	\N
4550	LAPA	20	8341	f	1	\N	\N
4551	LAPACHAL	20	8341	f	1	\N	\N
4552	LAS COLORADAS	20	8341	f	1	\N	\N
4553	LOS RODILLOS	20	8341	f	1	\N	\N
4554	MALLIN DE LAS YEGUAS	20	8375	f	1	\N	\N
4555	OJO DE AGUA	20	8341	f	1	\N	\N
4556	PASO CATA TUN	20	8341	f	1	\N	\N
4557	PILO LIL	20	8373	f	1	\N	\N
4558	SANTA ISABEL	20	8375	f	1	\N	\N
4559	ZINGONE Y CIA M	20	8375	f	1	\N	\N
4560	ZULEMITA	20	8375	f	1	\N	\N
4561	CAVIAHUE	20	8349	f	1	\N	\N
4562	AGUADA CHACAY CO	20	8353	f	1	\N	\N
4563	ANQUINCO	20	8353	f	1	\N	\N
4564	ARROYO BLANCO	20	8353	f	1	\N	\N
4565	BATRE LAUQUEN	20	8353	f	1	\N	\N
4566	CAEPE MALAL	20	8353	f	1	\N	\N
4567	VILLA CURI LEUVU	20	8353	f	1	\N	\N
4568	CAJON GRANDE	20	8353	f	1	\N	\N
4569	CA	20	8353	f	1	\N	\N
4570	CANCHA HUINGANCO	20	8353	f	1	\N	\N
4571	CASA DE PIEDRA	20	8353	f	1	\N	\N
4572	CERRO NEGRO CHAPUA	20	8353	f	1	\N	\N
4573	CERRO NEGRO TRICAO	20	8353	f	1	\N	\N
4574	CHACAY CO	20	8353	f	1	\N	\N
4575	CHACAY MELEHUE	20	8353	f	1	\N	\N
4576	CHAPUA	20	8353	f	1	\N	\N
4577	CHAPUA ABAJO	20	8353	f	1	\N	\N
4578	CHOS MALAL	20	8353	f	1	\N	\N
4579	COYUCO COCHICO	20	8353	f	1	\N	\N
4580	CURU LEUVU	20	8353	f	1	\N	\N
4581	EL ALAMITO	20	8353	f	1	\N	\N
4582	EL CURILEO	20	8353	f	1	\N	\N
4583	LA CIENAGA	20	8353	f	1	\N	\N
4584	LA CIENEGUITA	20	8353	f	1	\N	\N
4585	LA SALADA	20	8353	f	1	\N	\N
4586	LAS ABEJAS	20	8353	f	1	\N	\N
4587	LAS CORTADERAS	20	8353	f	1	\N	\N
4588	LAS SALADAS	20	8353	f	1	\N	\N
4589	LEUTO CABALLO	20	8353	f	1	\N	\N
4590	LOS ENTIERROS	20	8353	f	1	\N	\N
4591	LOS MENUCOS	20	8353	f	1	\N	\N
4592	LOS MOLLES	20	8353	f	1	\N	\N
4593	LOS TRES CHORROS	20	8353	f	1	\N	\N
4594	LUICOCO	20	8353	f	1	\N	\N
4595	MAYAN MAHUIDA	20	8353	f	1	\N	\N
4596	PAMPA FERREIRA	20	8353	f	1	\N	\N
4597	QUEMPU LEUFU	20	8353	f	1	\N	\N
4598	TIHUE	20	8353	f	1	\N	\N
4599	TRICAO MALAL	20	8353	f	1	\N	\N
4600	ACHICO	20	8315	f	1	\N	\N
4601	ALIANZA	20	8373	f	1	\N	\N
4602	ALICURA	20	8403	f	1	\N	\N
4603	BAJADA COLORADA	20	8315	f	1	\N	\N
4604	CARRAN CURA	20	8315	f	1	\N	\N
4605	CARRI LAUQUEN	20	8315	f	1	\N	\N
4606	CHICHIGUAY	20	8373	f	1	\N	\N
4607	CHINCHINA	20	8373	f	1	\N	\N
4608	COSTA LIMAY	20	8315	f	1	\N	\N
4609	EL SALITRAL	20	8375	f	1	\N	\N
4610	LA PINTADA	20	8315	f	1	\N	\N
4611	LA TERESA	20	8315	f	1	\N	\N
4612	LAS MERCEDES	20	8373	f	1	\N	\N
4613	PAMPA COLLON CURA	20	8375	f	1	\N	\N
4614	PE	20	8373	f	1	\N	\N
4615	PIEDRA DEL AGUILA	20	8315	f	1	\N	\N
4616	PIEDRA PINTADA	20	8315	f	1	\N	\N
4617	SAN BERNARDO	20	8315	f	1	\N	\N
4618	SAN IGNACIO	20	8375	f	1	\N	\N
4619	SA	20	8315	f	1	\N	\N
4620	SANTA ISABEL	20	8315	f	1	\N	\N
4621	SANTO TOMAS	20	8315	f	1	\N	\N
4622	ZAINA YEGUA	20	8315	f	1	\N	\N
4623	ARROYITO	20	8313	f	1	\N	\N
4624	ARROYITO CHALLACO	20	8313	f	1	\N	\N
4625	BALSA SENILLOSA	20	8316	f	1	\N	\N
4626	CAMPAMENTO SOL	20	8319	f	1	\N	\N
4627	CENTENARIO	20	8309	f	1	\N	\N
4628	CHALLACO	20	8318	f	1	\N	\N
4629	CHINA MUERTA	20	8316	f	1	\N	\N
4630	CUTRAL CO	20	8322	f	1	\N	\N
4631	LAS PERLAS	20	8300	f	1	\N	\N
4632	LOMA DE LA LATA	20	8300	f	1	\N	\N
4633	MARI MENUCO	20	8300	f	1	\N	\N
4634	NEUQUEN	20	8300	f	1	\N	\N
4635	PLANICIE BANDERITA	20	8301	f	1	\N	\N
4636	PLAZA HUINCUL	20	8318	f	1	\N	\N
4637	PLOTTIER	20	8316	f	1	\N	\N
4638	PORTEZUELO GRANDE	20	8300	f	1	\N	\N
4639	PUEBLO NUEVO	20	8322	f	1	\N	\N
4640	RINCON DE EMILIO	20	8300	f	1	\N	\N
4641	SAUZAL BONITO	20	8319	f	1	\N	\N
4642	SENILLOSA	20	8316	f	1	\N	\N
4643	VILLA EL CHOCON	20	8311	f	1	\N	\N
4644	VISTA ALEGRE NORTE	20	8309	f	1	\N	\N
4645	VISTA ALEGRE SUR	20	8309	f	1	\N	\N
4646	AUCA PAN	20	8373	f	1	\N	\N
4647	CERRO DE LOS PINOS	20	8373	f	1	\N	\N
4648	CHACOYAL	20	8373	f	1	\N	\N
4649	CHIUQUILLIHUIN	20	8371	f	1	\N	\N
4650	COLLUN CO	20	8371	f	1	\N	\N
4651	EL TROMEN	20	8353	f	1	\N	\N
4652	HUECHULAFQUEN	20	8371	f	1	\N	\N
4653	JUNIN DE LOS ANDES	20	8371	f	1	\N	\N
4654	LA ATALAYA	20	8371	f	1	\N	\N
4655	LA RINCONADA	20	8375	f	1	\N	\N
4656	LA UNION	20	8371	f	1	\N	\N
4657	LUBECA	20	8371	f	1	\N	\N
4658	MAMUL MALAL	20	8371	f	1	\N	\N
4659	NAHUEL MAPE	20	8371	f	1	\N	\N
4660	PALITUE	20	8371	f	1	\N	\N
4661	PAMPA DEL MALLEO	20	8373	f	1	\N	\N
4662	PASO DE SAN IGNACIO	20	8375	f	1	\N	\N
4663	PIEDRA MALA	20	8371	f	1	\N	\N
4664	QUILA QUEHUE	20	8371	f	1	\N	\N
4665	QUILQUIHUE	20	8371	f	1	\N	\N
4666	SAN JUAN JUNIN DE LOS ANDES	20	8371	f	1	\N	\N
4667	TRES PICOS	20	8371	f	1	\N	\N
4668	TROMEN	20	8371	f	1	\N	\N
4669	TRILI	20	8353	f	1	\N	\N
4670	BUENA ESPERANZA	20	8360	f	1	\N	\N
4671	CALEUFU	20	8373	f	1	\N	\N
4672	CAMINERA	20	8370	f	1	\N	\N
4673	CHACABUCO	20	8373	f	1	\N	\N
4674	CHAPELCO	20	8370	f	1	\N	\N
4675	CHIMEHUIN	20	8373	f	1	\N	\N
4676	EL CERRITO	20	8370	f	1	\N	\N
4677	EL OASIS	20	8370	f	1	\N	\N
4678	EL PORVENIR	20	8370	f	1	\N	\N
4679	FILO HUA HUM	20	8370	f	1	\N	\N
4680	GENTE GRANDE	20	8379	f	1	\N	\N
4681	HUA HUM	20	8370	f	1	\N	\N
4682	LA FORTUNA	20	8370	f	1	\N	\N
4683	LAGO LOLOG	20	8370	f	1	\N	\N
4684	LAS BANDURRIAS	20	8370	f	1	\N	\N
4685	LASCAR	20	8370	f	1	\N	\N
4686	LOLOG	20	8370	f	1	\N	\N
4687	VILLA LAGO MELIQUINA	20	8370	f	1	\N	\N
4688	QUENTRENQUEN	20	8373	f	1	\N	\N
4689	QUILA QUINA	20	8370	f	1	\N	\N
4690	QUINQUIMITREO	20	8373	f	1	\N	\N
4691	SAN MARTIN DE LOS ANDES	20	8370	t	1	\N	\N
4692	TIPILIUKE	20	8373	f	1	\N	\N
4693	TROMPUL	20	8370	f	1	\N	\N
4694	VILLA RAUR	20	8370	f	1	\N	\N
4695	AGUAS DE LAS MULAS	20	8349	f	1	\N	\N
4696	CAJON DE ALMAZA	20	8349	f	1	\N	\N
4697	CAJON DE MANZANO	20	8349	f	1	\N	\N
4698	CERRO DE LA PARVA	20	8349	f	1	\N	\N
4699	CHORRIACA	20	8351	f	1	\N	\N
4700	COIHUECO	20	8351	f	1	\N	\N
4701	COSTA DEL ARROYO SALADO	20	8351	f	1	\N	\N
4702	EL PERALITO	20	8351	f	1	\N	\N
4703	EL PINO ANDINO	20	8349	f	1	\N	\N
4704	EL SALADO	20	8351	f	1	\N	\N
4705	FRANHUCURA	20	8351	f	1	\N	\N
4706	HUALCUPEN	20	8349	f	1	\N	\N
4707	HUNCAL	20	8351	f	1	\N	\N
4708	LA ARGENTINA	20	8349	f	1	\N	\N
4709	LONCOPUE	20	8349	f	1	\N	\N
4710	MALLIN DEL TORO	20	8349	f	1	\N	\N
4711	MULICHINCO	20	8349	f	1	\N	\N
4712	PAMPA DEL SALADO	20	8351	f	1	\N	\N
4713	QUINTUCO	20	8351	f	1	\N	\N
4714	SANTA ISABEL	20	8349	f	1	\N	\N
4715	TRAHUNCURA	20	8351	f	1	\N	\N
4716	CAMINERA TRAFUL	20	8403	f	1	\N	\N
4717	CORRENTOSO	20	8407	f	1	\N	\N
4718	CULLIN MANZANO	20	8401	f	1	\N	\N
4719	EL ARBOLITO	20	8407	f	1	\N	\N
4720	EL MACHETE	20	8407	f	1	\N	\N
4721	EL MANZANO	20	8403	f	1	\N	\N
4722	ESTANCIA LA PRIMAVERA	20	8403	f	1	\N	\N
4723	ESTANCIA NEWBERY	20	8401	f	1	\N	\N
4724	ESTANCIA TEQUEL MALAL	20	8401	f	1	\N	\N
4725	HUINCA LU	20	8403	f	1	\N	\N
4726	ISLA VICTORIA	20	8400	f	1	\N	\N
4727	LA ARAUCARIA	20	8401	f	1	\N	\N
4728	LA ESTACADA	20	8401	f	1	\N	\N
4729	LA LIPELA	20	8401	f	1	\N	\N
4730	NAHUEL HUAPI	20	8401	f	1	\N	\N
4731	PASO COIHUE	20	8401	f	1	\N	\N
4732	PENINSULA HUEMUL	20	8400	f	1	\N	\N
4733	PUERTO ANCHORENA	20	8400	f	1	\N	\N
4734	PUERTO MANZANO	20	8407	f	1	\N	\N
4735	RINCON GRANDE	20	8401	f	1	\N	\N
4736	VILLA LA ANGOSTURA	20	8407	t	1	\N	\N
4737	VILLA TRAFUL	20	8403	f	1	\N	\N
4738	ANDACOLLO	20	8353	f	1	\N	\N
4739	BELLA VISTA	20	8353	f	1	\N	\N
4740	CAMALEONES	20	8353	f	1	\N	\N
4741	CAYANTA	20	8353	f	1	\N	\N
4742	EL CHINGUE	20	8353	f	1	\N	\N
4743	EL DURAZNO	20	8353	f	1	\N	\N
4744	FILMATUE	20	8353	f	1	\N	\N
4745	FLORES	20	8353	f	1	\N	\N
4746	GUA	20	8353	f	1	\N	\N
4747	HUINGANCO	20	8353	f	1	\N	\N
4748	HUMIGAMIO	20	8353	f	1	\N	\N
4749	INVERNADA VIEJA	20	8353	f	1	\N	\N
4750	JECANASCO	20	8353	f	1	\N	\N
4751	JUARANCO	20	8353	f	1	\N	\N
4752	LA PRIMAVERA	20	8353	f	1	\N	\N
4753	LAS LAGUNAS	20	8353	f	1	\N	\N
4754	LAS OVEJAS	20	8353	f	1	\N	\N
4755	LILEO	20	8353	f	1	\N	\N
4756	LOS CARRIZOS	20	8353	f	1	\N	\N
4757	LOS CISNES	20	8353	f	1	\N	\N
4758	LOS MICHES	20	8353	f	1	\N	\N
4759	MACHICO	20	8353	f	1	\N	\N
4760	MILLA	20	8353	f	1	\N	\N
4761	MINA LILEO	20	8353	f	1	\N	\N
4762	NAHUEVE	20	8353	f	1	\N	\N
4763	NERECO NORTE	20	8353	f	1	\N	\N
4764	NIRECO	20	8353	f	1	\N	\N
4765	RE	20	8353	f	1	\N	\N
4766	TIERRAS BLANCAS	20	8353	f	1	\N	\N
4767	VARVARCO	20	8353	f	1	\N	\N
4768	BUTA MALLIN	20	8353	f	1	\N	\N
4769	CAJON DE LOS PATOS	20	8349	f	1	\N	\N
4770	CHENQUECURA	20	8349	f	1	\N	\N
4771	CHOCHOY MALLIN	20	8349	f	1	\N	\N
4772	COLIPILI	20	8349	f	1	\N	\N
4773	EL BOSQUE	20	8349	f	1	\N	\N
4774	EL CHOLAR	20	8353	f	1	\N	\N
4775	EL HUECU	20	8349	f	1	\N	\N
4776	HAYCU	20	8349	f	1	\N	\N
4777	NALAY CULLIN	20	8349	f	1	\N	\N
4778	NAU NAUCO	20	8351	f	1	\N	\N
4779		20	8349	f	1	\N	\N
4780	PICHAIHUE	20	8351	f	1	\N	\N
4781	PICHI NEUQUEN	20	8351	f	1	\N	\N
4782	RANQUELES	20	8349	f	1	\N	\N
4783	RANQUILCO	20	8349	f	1	\N	\N
4784	RANQUILON	20	8349	f	1	\N	\N
4785	TAQUIMILAN	20	8351	f	1	\N	\N
4786	TAQUIMILLAN ABAJO	20	8353	f	1	\N	\N
4787	TRALAITUE	20	8349	f	1	\N	\N
4788	TRES CHORROS	20	8353	f	1	\N	\N
4789	VILU MALLIN	20	8349	f	1	\N	\N
4790	BARRANCAS	20	8353	f	1	\N	\N
4791	BUTA CO	20	8353	f	1	\N	\N
4792	BUTA RANQUIL	20	8353	f	1	\N	\N
4793	HUITRIN	20	8353	f	1	\N	\N
4794	MINA CARRASCOSA	20	8353	f	1	\N	\N
4795	PAMPA DE TRIL	20	8353	f	1	\N	\N
4796	PASO BARDA	20	8353	f	1	\N	\N
4797	PUESTO HERNANDEZ BATERIAS	20	8319	f	1	\N	\N
4798	RINCON DE LOS SAUCES	20	8319	f	1	\N	\N
4799	RIO BARRANCAS	20	8353	f	1	\N	\N
4800	SAN EDUARDO	20	8353	f	1	\N	\N
4801	CERRO DEL LEON	20	8313	f	1	\N	\N
4802	EL SAUCE	20	8313	f	1	\N	\N
4803	LIMAY CENTRO	20	8313	f	1	\N	\N
4804	LOS SAUCES	20	8313	f	1	\N	\N
4805	PANTANITOS	20	8313	f	1	\N	\N
4806	PASO AGUERRE	20	8313	f	1	\N	\N
4807	PICUN LEUFU	20	8313	f	1	\N	\N
4808	AGRIO BALSA	20	8351	f	1	\N	\N
4809	ARROYO CAHUNCO	20	8347	f	1	\N	\N
4810	BAJADA DEL AGRIO	20	8351	f	1	\N	\N
4811	BALNEARIO DEL RIO AGRIO	20	8351	f	1	\N	\N
4812	BALSA DEL RIO AGRIO	20	8351	f	1	\N	\N
4813	CAJON DEL TORO	20	8347	f	1	\N	\N
4814	CALIHUE	20	8347	f	1	\N	\N
4815	CARRERI	20	8347	f	1	\N	\N
4816	CERRO COLORADO	20	8347	f	1	\N	\N
4817	CERRO DE LA GRASA	20	8347	f	1	\N	\N
4818	CHACAY	20	8347	f	1	\N	\N
4819	COCHICO	20	8347	f	1	\N	\N
4820	CODIHUE	20	8347	f	1	\N	\N
4821	COLI MALAL	20	8351	f	1	\N	\N
4822	CONFLUENCIA DEL AGUIJON	20	8351	f	1	\N	\N
4823	CORRAL DE PIEDRA	20	8347	f	1	\N	\N
4824	CUCHILLO CURA	20	8347	f	1	\N	\N
4825	EL ATRAVESADO	20	8347	f	1	\N	\N
4826	EL ESCORIAL	20	8347	f	1	\N	\N
4827	EL PALAO	20	8347	f	1	\N	\N
4828	HAICHOL	20	8347	f	1	\N	\N
4829	HUARENCHENQUE	20	8349	f	1	\N	\N
4830	HUILLILON	20	8347	f	1	\N	\N
4831	LA BUITRERA	20	8347	f	1	\N	\N
4832	LA PORTE	20	8347	f	1	\N	\N
4833	LA VERDAD	20	8347	f	1	\N	\N
4834	LAS LAJAS	20	8347	f	1	\N	\N
4835	LAS LAJITAS	20	8347	f	1	\N	\N
4836	LAS TOSCAS	20	8347	f	1	\N	\N
4837	LAS TRES LAGUNAS	20	8347	f	1	\N	\N
4838	LIU CULLIN	20	8347	f	1	\N	\N
4839	LLAMUCO	20	8347	f	1	\N	\N
4840	LOS GALPONES	20	8347	f	1	\N	\N
4841	MALLIN BLANCO	20	8347	f	1	\N	\N
4842	MALLIN CHILENO	20	8347	f	1	\N	\N
4843	MALLIN DE LA CUEVA	20	8347	f	1	\N	\N
4844	MALLIN DE MENA	20	8347	f	1	\N	\N
4845	MALLIN DEL RUBIO	20	8347	f	1	\N	\N
4846	MALLIN QUEMADO	20	8347	f	1	\N	\N
4847	PASO ANCHO	20	8347	f	1	\N	\N
4848	PICHE PONON	20	8347	f	1	\N	\N
4849	PIEDRAS BAYAS	20	8347	f	1	\N	\N
4850	PILMATUE	20	8351	f	1	\N	\N
4851	PINO HACHADO	20	8347	f	1	\N	\N
4852	PINO SOLO	20	8347	f	1	\N	\N
4853	POZO HUALICHES	20	8347	f	1	\N	\N
4854	PRIMEROS PINOS	20	8347	f	1	\N	\N
4855	QUEBRADA HONDA	20	8347	f	1	\N	\N
4856	QUILI MALAL	20	8351	f	1	\N	\N
4857	RAMICHAL	20	8347	f	1	\N	\N
4858	RIO AGRIO	20	8351	f	1	\N	\N
4859	SALQUICO	20	8347	f	1	\N	\N
4860	SAN DEMETRIO	20	8347	f	1	\N	\N
4861	VACA MUERTA	20	8351	f	1	\N	\N
4862	LA SUSANA	20	8340	f	1	\N	\N
4863	BAJADA DE LOS MOLLES	20	8340	f	1	\N	\N
4864	BARDA ANGUIL	20	8340	f	1	\N	\N
4865	BARDA NEGRA	20	8340	f	1	\N	\N
4866	CAICHIHUE	20	8340	f	1	\N	\N
4867	COVUNCO	20	8340	f	1	\N	\N
4868	COVUNCO ABAJO	20	8351	f	1	\N	\N
4869	COVUNCO ARRIBA	20	8340	f	1	\N	\N
4870	COVUNCO CENTRO	20	8351	f	1	\N	\N
4871	EL TROPEZON	20	8340	f	1	\N	\N
4872	GO	20	8340	f	1	\N	\N
4873	HUECHAHUE	20	8375	f	1	\N	\N
4874	LA POCHOLA	20	8340	f	1	\N	\N
4875	LA FRIA	20	8340	f	1	\N	\N
4876	LA ISABEL	20	8340	f	1	\N	\N
4877	LA PATAGONIA	20	8340	f	1	\N	\N
4878	LA PATRIA	20	8340	f	1	\N	\N
4879	LA TERESA	20	8340	f	1	\N	\N
4880	LAGUNA BLANCA	20	8340	f	1	\N	\N
4881	LAGUNA MIRANDA	20	8340	f	1	\N	\N
4882	LAS BARDITAS	20	8340	f	1	\N	\N
4883	LAS CORTADERAS	20	8340	f	1	\N	\N
4884	LOS MUCHACHOS	20	8340	f	1	\N	\N
4885	MARIANO MORENO	20	8351	f	1	\N	\N
4886		20	8340	f	1	\N	\N
4887	OJO DE AGUA	20	8340	f	1	\N	\N
4888	PASO DE LOS INDIOS	20	8318	f	1	\N	\N
4889	PORTADA COVUNCO	20	8340	f	1	\N	\N
4890	PUENTE PICUN LEUFU	20	8340	f	1	\N	\N
4891	SANTO DOMINGO	20	8340	f	1	\N	\N
4892	TAQUI NILEU	20	8340	f	1	\N	\N
4893	TRES PIEDRAS	20	8340	f	1	\N	\N
4894	ZAPALA	20	8340	f	1	\N	\N
4895	CA	23	9305	f	1	\N	\N
4896	CA	23	9300	f	1	\N	\N
4897	CA	23	9300	f	1	\N	\N
4898	CA	23	9303	f	1	\N	\N
4899	CERRO REDONDO	23	9303	f	1	\N	\N
4900	CHONQUE	23	9303	f	1	\N	\N
4901	COMANDANTE LUIS PIEDRABUENA	23	9303	f	1	\N	\N
4902	EL BAILE	23	9303	f	1	\N	\N
4903	EL PAN DE AZUCAR	23	9303	f	1	\N	\N
4904	EL PASO	23	9303	f	1	\N	\N
4905	GARMINUE	23	9303	f	1	\N	\N
4906	LA BARRETA	23	9303	f	1	\N	\N
4907	LA JULIA	23	9303	f	1	\N	\N
4908	LA PIGMEA	23	9303	f	1	\N	\N
4909	LA PORTE	23	9303	f	1	\N	\N
4910	LAGUNA GRANDE	23	9303	f	1	\N	\N
4911	LAS MERCEDES	23	9303	f	1	\N	\N
4912	PASO DE LOS INDIOS	23	9303	f	1	\N	\N
4913	PASO DEL RIO SANTA CRUZ	23	9303	f	1	\N	\N
4914	PASO IBA	23	9303	f	1	\N	\N
4915	PUERTO SANTA CRUZ	23	9300	f	1	\N	\N
4916	RIO CHICO	23	9303	f	1	\N	\N
4917	SIERRA DE LA VENTANA	23	9303	f	1	\N	\N
4918	TAUEL AIKE	23	9303	f	1	\N	\N
4919	AGUADA GRANDE	23	9053	f	1	\N	\N
4920	AGUADA ESCONDIDA	23	9019	f	1	\N	\N
4921	ALMA GRANDE	23	9015	f	1	\N	\N
4922	ZANJON DEL PESCADO	23	9015	f	1	\N	\N
4923	BAHIA LANGARA	23	9011	f	1	\N	\N
4924	CABO BLANCO	23	9051	f	1	\N	\N
4925	CABO TRES PUNTAS	23	9051	f	1	\N	\N
4926	CALETA OLIVIA	23	9011	f	1	\N	\N
4927	CAMERON	23	9017	f	1	\N	\N
4928	CERRO SILVA	23	9017	f	1	\N	\N
4929	LA ESTHER	23	9011	f	1	\N	\N
4930	CA	23	9013	f	1	\N	\N
4931	CARA MALA	23	9313	f	1	\N	\N
4932	CERRO ALTO	23	9053	f	1	\N	\N
4933	CERRO LA SETENTA	23	9017	f	1	\N	\N
4934	CERRO RENZEL	23	9017	f	1	\N	\N
4935	COLONIA CARLOS PELLEGRINI	23	9017	f	1	\N	\N
4936	EL BARBUCHO	23	9053	f	1	\N	\N
4937	MESETA GUENGUE	23	9017	f	1	\N	\N
4938	EL HUECO	23	9051	f	1	\N	\N
4939	CERRO MANGRULLO	23	9011	f	1	\N	\N
4940	CERRO MORO	23	9019	f	1	\N	\N
4941	CERRO PUNTUDO	23	9051	f	1	\N	\N
4942	EL POLVORIN	23	9051	f	1	\N	\N
4943	FARO CABO GUARDIAN	23	9313	f	1	\N	\N
4944	FARO CAMPANA	23	9313	f	1	\N	\N
4945	FITZ ROY	23	9019	f	1	\N	\N
4946	FLORADORA	23	9053	f	1	\N	\N
4947	GOBERNADOR MOYANO	23	9050	f	1	\N	\N
4948	INDIA MUERTA	23	9017	f	1	\N	\N
4949	JARAMILLO	23	9053	f	1	\N	\N
4950	JELAINA	23	9015	f	1	\N	\N
4951	KOLUEL KAIKE	23	9019	f	1	\N	\N
4952	LA ANTONIA	23	9015	f	1	\N	\N
4953	LA ARGENTINA	23	9017	f	1	\N	\N
4954	LA CENTRAL	23	9051	f	1	\N	\N
4955	LA GUARDIA	23	9015	f	1	\N	\N
4956	LA MADRUGADA	23	9051	f	1	\N	\N
4957	LA MARGARITA	23	9051	f	1	\N	\N
4958	LA PROTEGIDA	23	9051	f	1	\N	\N
4959	LA ROSA	23	9015	f	1	\N	\N
4960	LA ROSADA	23	9051	f	1	\N	\N
4961	LA VIOLETA	23	9051	f	1	\N	\N
4962	LAS HERAS	23	9017	f	1	\N	\N
4963	LAS MASITAS	23	9017	f	1	\N	\N
4964	CERRO NEGRO	23	9053	f	1	\N	\N
4965	MATA MAGALLANES	23	9017	f	1	\N	\N
4966	MAZAREDO	23	9051	f	1	\N	\N
4967	MINERALES	23	9015	f	1	\N	\N
4968	MONTE VERDE	23	9019	f	1	\N	\N
4969	PAMPA VERDUM	23	9017	f	1	\N	\N
4970	EL PLUMA	23	9017	f	1	\N	\N
4971	PELLEGRINI	23	9017	f	1	\N	\N
4972	PICO TRUNCADO	23	9015	f	1	\N	\N
4973	PIEDRA CLAVADA	23	9017	f	1	\N	\N
4974	LAS PIRAMIDES	23	9017	f	1	\N	\N
4975	PUERTO DESEADO	23	9050	f	1	\N	\N
4976	PUNTA MERCEDES	23	9313	f	1	\N	\N
4977	SARAI	23	9051	f	1	\N	\N
4978	TEHUELCHES	23	9019	f	1	\N	\N
4979	TELLIER	23	9050	f	1	\N	\N
4980	TRES CERROS	23	9050	f	1	\N	\N
4981	YEGUA MUERTA	23	9017	f	1	\N	\N
4982	28 DE NOVIEMBRE	23	9407	f	1	\N	\N
4983	AN AIKE	23	9400	f	1	\N	\N
4984	BELLA VISTA	23	9400	f	1	\N	\N
4985	CA	23	9400	f	1	\N	\N
4986	CAP	23	9400	f	1	\N	\N
4987	CERRO PALIQUE	23	9400	f	1	\N	\N
4988	CHALL AIKE	23	9400	f	1	\N	\N
4989	CORONEL GUARUMBA	23	9400	f	1	\N	\N
4990	EL ZURDO	23	9401	f	1	\N	\N
4991	ESTACION ING ATILIO CAPPA	23	9400	f	1	\N	\N
4992	FUENTES DE COYLE	23	9401	f	1	\N	\N
4993	GAYPON	23	9407	f	1	\N	\N
4994	GOBERNADOR MAYER	23	9401	f	1	\N	\N
4995	JULIA DUFOUR	23	9407	f	1	\N	\N
4996	LA ESPERANZA	23	9401	f	1	\N	\N
4997	LAGUNA COLORADA	23	9400	f	1	\N	\N
4998	LAS HORQUETAS	23	9400	f	1	\N	\N
4999	MINA 3	23	9407	f	1	\N	\N
5000	MORRO CHICO	23	9407	f	1	\N	\N
5001	PALERMO AIKE	23	9400	f	1	\N	\N
5002	PALI AIKE	23	9400	f	1	\N	\N
5003	PASO DEL MEDIO	23	9400	f	1	\N	\N
5004	PUEBLO NUEVO	23	9407	f	1	\N	\N
5005	PUENTE BLANCO	23	9407	f	1	\N	\N
5006	PUNTA DEL MONTE	23	9400	f	1	\N	\N
5007	RINCON DE LOS MORROS	23	9407	f	1	\N	\N
5008	RIO TURBIO	23	9407	f	1	\N	\N
5009	ROSPENTEK	23	9407	f	1	\N	\N
5010	TAPI AIKE	23	9420	f	1	\N	\N
5011	BAHIA TRANQUILA	23	9405	f	1	\N	\N
5012	CONDOR CLIF	23	9405	f	1	\N	\N
5013	EL CALAFATE	23	9405	f	1	\N	\N
5014	EL CERRITO	23	9405	f	1	\N	\N
5015	EL CHALTEN	23	9301	t	1	\N	\N
5016	FORTALEZA	23	9401	f	1	\N	\N
5017	GUARDAPARQUE FITZ ROY	23	9301	f	1	\N	\N
5018	LA FEDERICA	23	9301	f	1	\N	\N
5019	LA FLORIDA	23	9301	f	1	\N	\N
5020	LA LEONA	23	9303	f	1	\N	\N
5021	LAGO ARGENTINO	23	9405	f	1	\N	\N
5022	LAGO ROCA	23	9405	f	1	\N	\N
5023	LAGO SAN MARTIN	23	9301	f	1	\N	\N
5024	LAGO TAR	23	9301	f	1	\N	\N
5025	PASO CHARLES FHUR	23	9405	f	1	\N	\N
5026	PASO RIO LA LEONA	23	9301	f	1	\N	\N
5027	PENINSULA MAIPU	23	9301	f	1	\N	\N
5028	PIEDRA CLAVADA	23	9301	f	1	\N	\N
5029	PUNTA BANDERA	23	9405	f	1	\N	\N
5030	PUNTA DEL LAGO VIEDMA	23	9301	f	1	\N	\N
5031	QUIEN SABE	23	9405	f	1	\N	\N
5032	RIO BOTE	23	9405	f	1	\N	\N
5033	TRES LAGOS	23	9301	f	1	\N	\N
5034	VENTISQUERO MORENO	23	9405	f	1	\N	\N
5035	CA	23	9040	f	1	\N	\N
5036	CA	23	9017	f	1	\N	\N
5037	COLONIA LEANDRO N ALEM	23	9040	f	1	\N	\N
5038	EL PLUMA	23	9017	f	1	\N	\N
5039	EL PORTEZUELO	23	9040	f	1	\N	\N
5040	INGENIERO PALLAVICINI	23	9040	f	1	\N	\N
5041	LA ASTURIANA	23	9040	f	1	\N	\N
5042	LA MARIA	23	9017	f	1	\N	\N
5043	LAGO BUENOS AIRES	23	9040	f	1	\N	\N
5044	LOS ANTIGUOS	23	9041	f	1	\N	\N
5045	MONTE CEBALLOS	23	9040	f	1	\N	\N
5046	NACIMIENTOS DEL PLUMA	23	9040	f	1	\N	\N
5047	PERITO MORENO	23	9040	f	1	\N	\N
5048	EL SALADO	23	9313	f	1	\N	\N
5049	LOS MANANTIALES	23	9313	f	1	\N	\N
5050	PUERTO SAN JULIAN	23	9310	f	1	\N	\N
5051	CA	23	9311	f	1	\N	\N
5052	GOBERNADOR GREGORES	23	9311	f	1	\N	\N
5053	LAGO CARDIEL	23	9301	f	1	\N	\N
5054	H YRIGOYEN LAGO POSADAS	23	9315	f	1	\N	\N
5055	LAGO STROBEL	23	9311	f	1	\N	\N
5056	PASO DEL AGUILA	23	9311	f	1	\N	\N
5057	TUCU TUCU	23	9311	f	1	\N	\N
5058	AGUA VERDE	18	3636	f	1	\N	\N
5059	ALFONSINA STORNI	18	3634	f	1	\N	\N
5060	BAJO HONDO	18	3630	f	1	\N	\N
5061	BUEN LUGAR	18	3636	f	1	\N	\N
5062	CABALLO MUERTO	18	3636	f	1	\N	\N
5063	CABO PRIMERO CHAVEZ	18	3630	f	1	\N	\N
5064	CAPITAN JUAN SOLA	18	3634	f	1	\N	\N
5065	COLONIA BUENA VISTA	18	3620	f	1	\N	\N
5066	CNEL MIGUEL MARTINEZ DE HOZ	18	3636	f	1	\N	\N
5067	COSTA DEL PILCOMAYO	18	3630	f	1	\N	\N
5068	DOCTOR GUMERSINDO SAYAGO	18	3636	f	1	\N	\N
5069	EL AZOTADO	18	3636	f	1	\N	\N
5070	EL PIMPIN	18	3632	f	1	\N	\N
5071	EL PINDO	18	3634	f	1	\N	\N
5072	EL QUEMADO	18	3636	f	1	\N	\N
5073	EL TASTAS	18	3632	f	1	\N	\N
5074	EL ZORRO	18	3636	f	1	\N	\N
5075	FLORENCIO SANCHEZ	18	3636	f	1	\N	\N
5076	FORTIN CABO 1RO CHAVES	18	3630	f	1	\N	\N
5077	FORTIN GUEMES	18	3630	f	1	\N	\N
5078	FORTIN LA SOLEDAD	18	3630	f	1	\N	\N
5079	FORTIN PILCOMAYO	18	3630	f	1	\N	\N
5080	GUADALCAZAR	18	3636	f	1	\N	\N
5081	JOAQUIN V GONZALEZ	18	3634	f	1	\N	\N
5082	JOSE MANUEL ESTRADA	18	3634	f	1	\N	\N
5083	LA PALMA SOLA	18	3636	f	1	\N	\N
5084	LAGUNA YEMA	18	3634	f	1	\N	\N
5085	MATIAS GULACSI	18	3632	f	1	\N	\N
5086	MEDIA LUNA	18	3634	f	1	\N	\N
5087	PASO DE LOS TOBAS	18	3630	f	1	\N	\N
5088	POZO DEL MORTERO	18	3632	f	1	\N	\N
5089	POZO LA NEGRA	18	3630	f	1	\N	\N
5090	RIACHO LINDO	18	3634	f	1	\N	\N
5091	RICARDO GUIRALDES	18	3636	f	1	\N	\N
5092	SOLDADO MARCELINO TORALES	18	3630	f	1	\N	\N
5093	SUMAYEN	18	3634	f	1	\N	\N
5094	COLONIA PASTORIL	18	3601	f	1	\N	\N
5095	FORMOSA	18	3600	f	1	\N	\N
5096	GRAN GUARDIA	18	3604	f	1	\N	\N
5097	ITUZAINGO	18	3601	f	1	\N	\N
5098	KILOMETRO 642 NAV R BERMEJO	18	3630	f	1	\N	\N
5099	LOS PILAGAS	18	3604	f	1	\N	\N
5100	MARIANO BOEDO	18	3604	f	1	\N	\N
5101	MOJON DE FIERRO	18	3600	f	1	\N	\N
5102	SAN HILARIO	18	3604	f	1	\N	\N
5103	BAHIA NEGRA	18	3600	f	1	\N	\N
5104	BANCO PAYAGUA	18	3601	f	1	\N	\N
5105	CABO ADRIANO AYALA	18	3526	f	1	\N	\N
5106	CAMPO GORETA	18	3601	f	1	\N	\N
5107	CHURQUI CUE	18	3601	f	1	\N	\N
5108	COLONIA AQUINO	18	3601	f	1	\N	\N
5109	COLONIA TATANE	18	3626	f	1	\N	\N
5110	COMISARIA PTE YRIGOYEN	18	3601	f	1	\N	\N
5111	COSTA DEL LINDO	18	3601	f	1	\N	\N
5112	CURUPAY	18	3601	f	1	\N	\N
5113	EL ANGELITO	18	3601	f	1	\N	\N
5114	EL ARBOL SOLO	18	3601	f	1	\N	\N
5115	EL ARBOLITO	18	3601	f	1	\N	\N
5116	EL OLVIDO	18	3601	f	1	\N	\N
5117	EL OMBU	18	3601	f	1	\N	\N
5118	EL PINDO	18	3601	f	1	\N	\N
5119	EL SILENCIO	18	3601	f	1	\N	\N
5120	ESTERITO	18	3601	f	1	\N	\N
5121	FORTIN GALPON	18	3601	f	1	\N	\N
5122	FRAY MAMERTO ESQUIU	18	3601	f	1	\N	\N
5123	GRAL LUCIO V MANSILLA	18	3526	f	1	\N	\N
5124	HERRADURA	18	3601	f	1	\N	\N
5125	ISLA PAYAGUA	18	3601	f	1	\N	\N
5126	LA CHINA	18	3601	f	1	\N	\N
5127	LA LUCRECIA	18	3601	f	1	\N	\N
5128	LA PASION	18	3601	f	1	\N	\N
5129	NUEVO PILCOMAYO	18	3526	f	1	\N	\N
5130	OLEGARIO VICTOR ANDRADE	18	3526	f	1	\N	\N
5131	RIACHO RAMIREZ	18	3601	f	1	\N	\N
5132	SAN ANTONIO	18	3601	f	1	\N	\N
5133	SAN CAYETANO	18	3601	f	1	\N	\N
5134	SAN FRANCISCO DE LAISHI	18	3601	f	1	\N	\N
5135	SANTA MARIA	18	3601	f	1	\N	\N
5136	SARGENTO CABRAL	18	3601	f	1	\N	\N
5137	TRES MOJONES	18	3601	f	1	\N	\N
5138	TRES POCITOS	18	3601	f	1	\N	\N
5139	VILLA ESCOLAR	18	3526	f	1	\N	\N
5140	BOLSA DE PALOMO	18	3636	f	1	\N	\N
5141	CAMPO GRANDE	18	3636	f	1	\N	\N
5142	CA	18	3636	f	1	\N	\N
5143	CARLOS PELEGRINI	18	3636	f	1	\N	\N
5144	DOCTOR LUIS AGOTE	18	3636	f	1	\N	\N
5145	EL DESMONTE	18	3636	f	1	\N	\N
5146	FRANCISCO NARCISO DE LAPRIDA	18	3636	f	1	\N	\N
5147	GOBERNADOR YALUR	18	3636	f	1	\N	\N
5148	ING GUILLERMO N JUAREZ	18	3636	f	1	\N	\N
5149	LAS TRES MARIAS	18	3636	f	1	\N	\N
5150	LOS CHAGUANCOS	18	3636	f	1	\N	\N
5151	MISTOL MARCADO	18	3636	f	1	\N	\N
5152	POZO DE LA YEGUA	18	3636	f	1	\N	\N
5153	POZO DEL MAZA	18	3636	f	1	\N	\N
5154	POZO VERDE ING G N JUAREZ	18	3636	f	1	\N	\N
5155	PUERTO IRIGOYEN	18	3636	f	1	\N	\N
5156	AGENTE FELIPE SANTIAGO IBA	18	3624	f	1	\N	\N
5157	ALOLAGUE	18	3626	f	1	\N	\N
5158	ALTO ALEGRE	18	3620	f	1	\N	\N
5159	ARBOL SOLO	18	3628	f	1	\N	\N
5160	BARTOLOME DE LAS CASAS	18	3622	f	1	\N	\N
5161	BRUCHARD	18	3622	f	1	\N	\N
5162	CABO 1RO CASIMIRO BENITEZ	18	3626	f	1	\N	\N
5163	CAMPO AZCURRA	18	3624	f	1	\N	\N
5164	CAMPO DEL CIELO	18	3624	f	1	\N	\N
5165	CATANEO CUE	18	3615	f	1	\N	\N
5166	COLONIA FRANCISCO J MU	18	3630	f	1	\N	\N
5167	COLONIA EL CATORCE	18	3624	f	1	\N	\N
5168	COLONIA EL SILENCIO	18	3624	f	1	\N	\N
5169	COLONIA GUILLERMINA	18	3624	f	1	\N	\N
5170	COLONIA ISLA SOLA	18	3624	f	1	\N	\N
5171	COLONIA JUAN B ALBERDI	18	3626	f	1	\N	\N
5172	COLONIA JUANITA	18	3626	f	1	\N	\N
5173	COLONIA LA BRAVA	18	3626	f	1	\N	\N
5174	COLONIA PERIN	18	3624	f	1	\N	\N
5175	COLONIA RECONQUISTA	18	3624	f	1	\N	\N
5176	COLONIA SAN ISIDRO	18	3630	f	1	\N	\N
5177	COLONIA SAN JOSE	18	3626	f	1	\N	\N
5178	COLONIA UNION ESCUELA	18	3626	f	1	\N	\N
5179	COMANDANTE FONTANA	18	3620	f	1	\N	\N
5180	CORONEL ARGENTINO LARRABURE	18	3620	f	1	\N	\N
5181	CORONEL ENRIQUE ROSTAGNO	18	3624	f	1	\N	\N
5182	CORONEL FELIX BOGADO	18	3626	f	1	\N	\N
5183	DOCTOR CARLOS MONTAG	18	3624	f	1	\N	\N
5184	DOMINGO F SARMIENTO	18	3621	f	1	\N	\N
5185	EL CEIBAL	18	3630	f	1	\N	\N
5186	EL COGOIK	18	3620	f	1	\N	\N
5187	EL DESCANSO	18	3630	f	1	\N	\N
5188	EL OCULTO	18	3624	f	1	\N	\N
5189	EL PORTE	18	3621	f	1	\N	\N
5190	EL PORTE	18	3620	f	1	\N	\N
5191	EL RECREO	18	3626	f	1	\N	\N
5192	EL SAUCE	18	3628	f	1	\N	\N
5193	ESTANISLAO DEL CAMPO	18	3626	f	1	\N	\N
5194	FORTIN CABO 1RO LUGONES	18	3621	f	1	\N	\N
5195	FORTIN SARGENTO 1RO LEYES	18	3621	f	1	\N	\N
5196	HERMINDO BONAS	18	3626	f	1	\N	\N
5197	IBARRETA	18	3624	f	1	\N	\N
5198	ISLETA	18	3630	f	1	\N	\N
5199	JUAN G BAZAN	18	3632	f	1	\N	\N
5200	JUAN JOSE PASO	18	3626	f	1	\N	\N
5201	KILOMETRO 1769	18	3628	f	1	\N	\N
5202	KILOMETRO 503	18	3626	f	1	\N	\N
5203	LA INMACULADA	18	3624	f	1	\N	\N
5204	LA PALOMA	18	3628	f	1	\N	\N
5205	LAS CHOYAS	18	3626	f	1	\N	\N
5206	LAS LOLAS	18	3621	f	1	\N	\N
5207	LAS LOMITAS	18	3630	f	1	\N	\N
5208	LAS MOCHAS	18	3626	f	1	\N	\N
5209	LAS SALADAS	18	3630	f	1	\N	\N
5210	LAZO QUEMADO	18	3624	f	1	\N	\N
5211	LEGUA A	18	3624	f	1	\N	\N
5212	LOMA CLAVEL	18	3626	f	1	\N	\N
5213	LOS ESTEROS	18	3628	f	1	\N	\N
5214	LOS INMIGRANTES	18	3626	f	1	\N	\N
5215	MAESTRA BLANCA GOMEZ	18	3624	f	1	\N	\N
5216	MAESTRO FERMIN BAEZ	18	3621	f	1	\N	\N
5217	PASO DE NAITE	18	3628	f	1	\N	\N
5218	PATO MARCADO	18	3626	f	1	\N	\N
5219	PORTE	18	3626	f	1	\N	\N
5220	POSTA CAMBIO A ZALAZAR	18	3632	f	1	\N	\N
5221	POSTA SARGENTO CABRAL	18	3630	f	1	\N	\N
5222	POZO DE LAS GARZAS	18	3630	f	1	\N	\N
5223	POZO DEL TIGRE	18	3628	f	1	\N	\N
5224	POZO VERDE	18	3628	f	1	\N	\N
5225	QUEBRACHO MARCADO	18	3630	f	1	\N	\N
5226	RANERO CUE	18	3626	f	1	\N	\N
5227	RINCON FLORIDO	18	3620	f	1	\N	\N
5228	SAN LORENZO	18	3626	f	1	\N	\N
5229	SAN MARTIN 2	18	3621	f	1	\N	\N
5230	SARGENTO AGRAMONTE	18	3630	f	1	\N	\N
5231	SGTO AYUDANTE V SANABRIA	18	3626	f	1	\N	\N
5232	SATURNINO SEGUROLA	18	3626	f	1	\N	\N
5233	SOLDADO ALBERTO VILLALBA	18	3636	f	1	\N	\N
5234	SOLDADO DANTE SALVATIERRA	18	3624	f	1	\N	\N
5235	SOLDADO ERMINDO LUNA	18	3630	f	1	\N	\N
5236	SOLDADO ISMAEL SANCHEZ	18	3624	f	1	\N	\N
5237	SOLDADO RAMON A ARRIETA	18	3620	f	1	\N	\N
5238	SUBTENIENTE PERIN	18	3624	f	1	\N	\N
5239	SUIPACHA	18	3630	f	1	\N	\N
5240	TATANE	18	3601	f	1	\N	\N
5241	TENIENTE BROWN	18	3622	f	1	\N	\N
5242	TOMAS GODOY CRUZ	18	3630	f	1	\N	\N
5243	TRANSITO CUE	18	3626	f	1	\N	\N
5244	TRES POZOS	18	3626	f	1	\N	\N
5245	URBANA VIEJA	18	3621	f	1	\N	\N
5246	VILLA ADELAIDA	18	3624	f	1	\N	\N
5247	VILLA GENERAL GUEMES	18	3621	f	1	\N	\N
5248	VILLA GRAL MANUEL BELGRANO	18	3615	f	1	\N	\N
5249	VILLA GENERAL URQUIZA	18	3628	f	1	\N	\N
5250	APAYEREY	18	3615	f	1	\N	\N
5251	BELLA VISTA	18	3615	f	1	\N	\N
5252	BUENA VISTA	18	3615	f	1	\N	\N
5253	CHIROCHILAS	18	3613	f	1	\N	\N
5254	EL ESPINILLO	18	3615	f	1	\N	\N
5255	GENERAL JULIO DE VEDIA	18	3615	f	1	\N	\N
5256	JULIO CUE	18	3615	f	1	\N	\N
5257	LA FRONTERA	18	3613	f	1	\N	\N
5258	LAGUNA GALLO	18	3611	f	1	\N	\N
5259	LAGUNA INES	18	3613	f	1	\N	\N
5260	LOMA ZAPATU	18	3615	f	1	\N	\N
5261	LORO CUE	18	3615	f	1	\N	\N
5262	MISION TACAAGLE	18	3615	f	1	\N	\N
5263	PORTON NEGRO	18	3615	f	1	\N	\N
5264	SALVACION	18	3611	f	1	\N	\N
5265	SEGUNDA PUNTA	18	3613	f	1	\N	\N
5266	SOLDADO HERIBERTO AVALOS	18	3615	f	1	\N	\N
5267	SUBTTE RICARDO E MASAFERRO	18	3615	f	1	\N	\N
5268	VILLA REAL	18	3615	f	1	\N	\N
5269	CENTRO FRONTERIZO CLORINDA	18	3611	f	1	\N	\N
5270	CLORINDA	18	3610	f	1	\N	\N
5271	COLONIA ALFONSO	18	3613	f	1	\N	\N
5272	COLONIA BOUVIER	18	3611	f	1	\N	\N
5273	EL PARAISO	18	3610	f	1	\N	\N
5274	FRONTERA	18	3613	f	1	\N	\N
5275	GARCETE CUE	18	3611	f	1	\N	\N
5276	GOBERNADOR LUNA OLMOS	18	3611	f	1	\N	\N
5277	ISLA DE PUEN	18	3610	f	1	\N	\N
5278	LAGUNA BLANCA	18	3613	f	1	\N	\N
5279	LAGUNA NAICK NECK	18	3611	f	1	\N	\N
5280	MARCA M	18	3613	f	1	\N	\N
5281	MONTE LINDO CNIA PASTORIL	18	3601	f	1	\N	\N
5282	PALMA SOLA	18	3611	f	1	\N	\N
5283	PRIMERA JUNTA	18	3613	f	1	\N	\N
5284	PUERTO PILCOMAYO	18	3611	f	1	\N	\N
5285	RIACHO HE HE	18	3611	f	1	\N	\N
5286	SAN JUAN	18	3611	f	1	\N	\N
5287	SANTA ISABEL	18	3611	f	1	\N	\N
5288	SGTO MAYOR BERNARDO AGUILA	18	3611	f	1	\N	\N
5289	SIETE PALMAS	18	3613	f	1	\N	\N
5290	TORO PASO	18	3611	f	1	\N	\N
5291	TRES LAGUNAS	18	3611	f	1	\N	\N
5292	VILLA LUCERO	18	3611	f	1	\N	\N
5293	BARRIO SAN JOSE OBRERO	18	3606	f	1	\N	\N
5294	MAYOR EDMUNDO V VILLAFA	18	3601	f	1	\N	\N
5295	COLONIA LA SOCIEDAD	18	3626	f	1	\N	\N
5296	COLONIA SANTA ROSA	18	3626	f	1	\N	\N
5297	DESVIO LOS MATACOS	18	3608	f	1	\N	\N
5298	EL COLORADO	18	3603	f	1	\N	\N
5299	EL CORRALITO	18	3606	f	1	\N	\N
5300	EL GATO	18	3601	f	1	\N	\N
5301	EL SALADO	18	3606	f	1	\N	\N
5302	ESPINILLO	18	3603	f	1	\N	\N
5303	KILOMETRO 139	18	3526	f	1	\N	\N
5304	KILOMETRO 142	18	3603	f	1	\N	\N
5305	KILOMETRO 1695	18	3606	f	1	\N	\N
5306	KILOMETRO 1895	18	3608	f	1	\N	\N
5307	KILOMETRO 232	18	3603	f	1	\N	\N
5308	LA ESPERANZA	18	3601	f	1	\N	\N
5309	LA LOMA	18	3606	f	1	\N	\N
5310	LA PICADITA	18	3601	f	1	\N	\N
5311	LA URBANA	18	3615	f	1	\N	\N
5312	LAS CA	18	3603	f	1	\N	\N
5313	MERCEDES CUE	18	3601	f	1	\N	\N
5314	MONSE	18	3606	f	1	\N	\N
5315	PALO SANTO	18	3608	f	1	\N	\N
5316	PARA TODO	18	3606	f	1	\N	\N
5317	PIRANE	18	3606	f	1	\N	\N
5318	POTRERO NORTE	18	3608	f	1	\N	\N
5319	RACEDO ESCOBAR	18	3603	f	1	\N	\N
5320	SOLDADO TOMAS SANCHEZ	18	3601	f	1	\N	\N
5321	CARLOS SAAVEDRA LAMAS	18	3636	f	1	\N	\N
5322	EL TOTORAL	18	3636	f	1	\N	\N
5323	GENERAL MOSCONI	18	3636	f	1	\N	\N
5324	LOTE NRO 8	18	3636	f	1	\N	\N
5325	MARIA CRISTINA	18	3636	f	1	\N	\N
5326	SANTA TERESA	18	3636	f	1	\N	\N
5327	SELVA MARIA	18	3636	f	1	\N	\N
5328	SOMBRERO NEGRO	18	3636	f	1	\N	\N
5329	ARROYO BARU	6	3269	f	1	\N	\N
5330	BERDUC	6	3285	f	1	\N	\N
5331	CA	6	3267	f	1	\N	\N
5332	CANTERA LA CONSTANCIA	6	3287	f	1	\N	\N
5333	COLON	6	3280	f	1	\N	\N
5334	COLONIA AMBIS	6	3269	f	1	\N	\N
5335	COLONIA BAYLINA	6	3269	f	1	\N	\N
5336	COLONIA CARABALLO	6	3265	f	1	\N	\N
5337	COLONIA EL CARMEN	6	3267	f	1	\N	\N
5338	COLONIA F SILLEN	6	3269	f	1	\N	\N
5339	COLONIA HOCKER	6	3265	f	1	\N	\N
5340	COLONIA HUGHES	6	3281	f	1	\N	\N
5341	COLONIA LAS PEPAS	6	3267	f	1	\N	\N
5342	COLONIA MABRAGA	6	3283	f	1	\N	\N
5343	COLONIA NUEVA SUR	6	3281	f	1	\N	\N
5344	COLONIA NUEVA SAN MIGUEL	6	3267	f	1	\N	\N
5345	COLONIA PEREIRA	6	3272	f	1	\N	\N
5346	COLONIA SAENZ VALIENTE	6	3287	f	1	\N	\N
5347	COLONIA SAN ANTONIO	6	3212	f	1	\N	\N
5348	COLONIA SAN FRANCISCO	6	3283	f	1	\N	\N
5349	COLONIA SAN IGNACIO	6	3267	f	1	\N	\N
5350	COLONIA SAN JOSE	6	3218	f	1	\N	\N
5351	COLONIA SAN MIGUEL	6	3265	f	1	\N	\N
5352	COLONIA SANTA ELENA	6	3269	f	1	\N	\N
5353	COLONIA SANTA ROSA	6	3267	f	1	\N	\N
5354	EJIDO COLON	6	3281	f	1	\N	\N
5355	EL BRILLANTE	6	3283	f	1	\N	\N
5356	ENRIQUE BERDUC	6	3118	f	1	\N	\N
5357	FABRICA COLON	6	3281	f	1	\N	\N
5358	HAMBIS	6	3269	f	1	\N	\N
5359	ISLA SAN JOSE	6	3287	f	1	\N	\N
5360	JUAN JORGE	6	3285	f	1	\N	\N
5361	LA CARLOTA	6	3218	f	1	\N	\N
5362	LA CLARITA	6	3269	f	1	\N	\N
5363	MARTINIANO LEGUIZAMON	6	3285	f	1	\N	\N
5364	PALMAR	6	3285	f	1	\N	\N
5365	PALMAR YATAY	6	3287	f	1	\N	\N
5366	PERUCHO VERNA	6	3283	f	1	\N	\N
5367	POS POS	6	3285	f	1	\N	\N
5368	PUEBLO CAZES	6	3269	f	1	\N	\N
5369	PUEBLO COLORADO	6	3281	f	1	\N	\N
5370	PUEBLO LIEBIG	6	3281	f	1	\N	\N
5371	PUNTAS DEL GUALEGUAYCHU	6	3269	f	1	\N	\N
5372	PUNTAS DEL PALMAR	6	3280	f	1	\N	\N
5373	SAN ANSELMO	6	3281	f	1	\N	\N
5374	SAN FRANCISCO	6	3265	f	1	\N	\N
5375	SAN GREGORIO	6	3203	f	1	\N	\N
5376	SAN JOSE	6	3283	f	1	\N	\N
5377	SAN MIGUEL	6	3269	f	1	\N	\N
5378	SAN MIGUEL NRO 2	6	3269	f	1	\N	\N
5379	SAN SALVADOR	6	3218	f	1	\N	\N
5380	SANTA INES	6	3285	f	1	\N	\N
5381	UBAJAY	6	3287	f	1	\N	\N
5382	VILLA ELISA	6	3265	f	1	\N	\N
5383	YATAY	6	3281	f	1	\N	\N
5384	AYUI PARADA	6	3204	f	1	\N	\N
5385	BENITO LEGEREN	6	3203	f	1	\N	\N
5386	CALABACILLAS	6	3203	f	1	\N	\N
5387	CAMBA PASO	6	3201	f	1	\N	\N
5388	CLODOMIRO LEDESMA	6	3203	f	1	\N	\N
5389	COLONIA ADELA	6	3201	f	1	\N	\N
5390	COLONIA AYUI	6	3201	f	1	\N	\N
5391	COLONIA CAMPOS	6	3216	f	1	\N	\N
5392	COLONIA CURBELO	6	3216	f	1	\N	\N
5393	COLONIA GENERAL ROCA	6	3201	f	1	\N	\N
5394	CNIA JUSTO JOSE DE URQUIZA	6	3212	f	1	\N	\N
5395	COLONIA LA MORA	6	3216	f	1	\N	\N
5396	COLONIA LA QUINTA	6	3216	f	1	\N	\N
5397	COLONIA LOMA NEGRA	6	3112	f	1	\N	\N
5398	COLONIA NAVARRO	6	3201	f	1	\N	\N
5399	COLONIA OFICIAL N 5	6	3216	f	1	\N	\N
5400	COLONIA SAN BONIFACIO	6	3212	f	1	\N	\N
5401	COLONIA YERUA	6	3201	f	1	\N	\N
5402	CONCORDIA	6	3200	f	1	\N	\N
5403	CUEVA DEL TIGRE	6	3201	f	1	\N	\N
5404	DON ROBERTO	6	3212	f	1	\N	\N
5405	EL DURAZNAL	6	3212	f	1	\N	\N
5406	EL MARTILLO	6	3201	f	1	\N	\N
5407	EL REDOMON	6	3212	f	1	\N	\N
5408	EL REFUGIO	6	3212	f	1	\N	\N
5409	EMBARCADERO FERRARI	6	3201	f	1	\N	\N
5410	ESTACION YERUA	6	3214	f	1	\N	\N
5411	FRIGORIFICO YUQUERI	6	3203	f	1	\N	\N
5412	GENERAL CAMPOS	6	3216	f	1	\N	\N
5413	HERVIDERO	6	3201	f	1	\N	\N
5414	ISTHILART	6	3204	f	1	\N	\N
5415	JUAN B MONTI	6	3201	f	1	\N	\N
5416	KILOMETRO 343	6	3216	f	1	\N	\N
5417	LA ALICIA	6	3212	f	1	\N	\N
5418	LA COLORADA	6	3212	f	1	\N	\N
5419	LA CRIOLLA	6	3212	f	1	\N	\N
5420	LA EMILIA	6	3212	f	1	\N	\N
5421	LA GRANJA	6	3212	f	1	\N	\N
5422	LA INVERNADA	6	3212	f	1	\N	\N
5423	LA NOBLEZA	6	3212	f	1	\N	\N
5424	LA ODILIA	6	3212	f	1	\N	\N
5425	LA PERLA	6	3216	f	1	\N	\N
5426	LA QUERENCIA	6	3212	f	1	\N	\N
5427	LA QUINTA	6	3216	f	1	\N	\N
5428	LA ROSADA	6	3201	f	1	\N	\N
5429	LAS MOCHAS	6	3216	f	1	\N	\N
5430	LAS TEJAS	6	3201	f	1	\N	\N
5431	LESCA	6	3200	f	1	\N	\N
5432	LOMA NEGRA	6	3212	f	1	\N	\N
5433	LOS BRILLANTES	6	3212	f	1	\N	\N
5434	LOS CHARRUAS	6	3212	f	1	\N	\N
5435	NUEVA ESCOCIA	6	3201	f	1	\N	\N
5436	OSVALDO MAGNASCO	6	3212	f	1	\N	\N
5437	PARADA YUQUERI	6	3214	f	1	\N	\N
5438	PEDERMAR	6	3203	f	1	\N	\N
5439	PEDERNAL	6	3203	f	1	\N	\N
5440	PUEBLO FERRE	6	3216	f	1	\N	\N
5441	PUERTO YERUA	6	3201	f	1	\N	\N
5442	RUTA 14 KM 443	6	3201	f	1	\N	\N
5443	SALADERO CONCORDIA	6	3200	f	1	\N	\N
5444	SAN BUENAVENTURA	6	3212	f	1	\N	\N
5445	SAN JORGE	6	3212	f	1	\N	\N
5446	SAN JUAN LA QUERENCIA	6	3212	f	1	\N	\N
5447	SANTA ISABEL	6	3203	f	1	\N	\N
5448	TABLADA NORTE CONCORDIA	6	3200	f	1	\N	\N
5449	TABLADA OESTE CONCORDIA	6	3200	f	1	\N	\N
5450	VILLA ZORRAQUIN	6	3201	f	1	\N	\N
5451	WALTER MOSS	6	3216	f	1	\N	\N
5452	YAROS	6	3212	f	1	\N	\N
5453	YERUA	6	3214	f	1	\N	\N
5454	YUQUERI	6	3214	f	1	\N	\N
5455	ALDEA BRASILERA	6	3101	f	1	\N	\N
5456	ALDEA PROTESTANTE	6	3101	f	1	\N	\N
5457	ALDEA SALTO	6	3101	f	1	\N	\N
5458	ALDEA SPATZENKUTTER	6	3101	f	1	\N	\N
5459	ALDEA VALLE MARIA	6	3101	f	1	\N	\N
5460	CARRIZAL	6	3101	f	1	\N	\N
5461	COLEGIO ADVENTISTA DEL PLATA	6	3103	f	1	\N	\N
5462	COLONIA ENSAYO	6	3101	f	1	\N	\N
5463	COLONIA GRAPSCHENTAL	6	3114	f	1	\N	\N
5464	COLONIA PALMAR	6	3101	f	1	\N	\N
5465	COLONIA RIVAS	6	3164	f	1	\N	\N
5466	COSTA GRANDE	6	3101	f	1	\N	\N
5467	COSTA GRANDE DOLL	6	3101	f	1	\N	\N
5468	DIAMANTE	6	3105	f	1	\N	\N
5469	DOCTOR GARCIA	6	3101	f	1	\N	\N
5470	EJIDO DIAMANTE	6	3105	f	1	\N	\N
5471	GENERAL ALVEAR	6	3101	f	1	\N	\N
5472	GENERAL RAMIREZ	6	3164	f	1	\N	\N
5473	LAS CUEVAS	6	3101	f	1	\N	\N
5474	PAJA BRAVA	6	3101	f	1	\N	\N
5475	PUEBLO GENERAL BELGRANO	6	2821	f	1	\N	\N
5476	RACEDO	6	3114	f	1	\N	\N
5477	RIVAS	6	3164	f	1	\N	\N
5478	SAN FRANCISCO	6	3101	f	1	\N	\N
5479	SANATORIO ADVENTISTA DEL PLATA	6	3103	f	1	\N	\N
5480	STROBEL	6	3101	f	1	\N	\N
5481	VILLA AIDA	6	3103	f	1	\N	\N
5482	VILLA LIBERTADOR SAN MARTIN	6	3103	f	1	\N	\N
5483	BIZCOCHO	6	3206	f	1	\N	\N
5484	CABI MONDA	6	3228	f	1	\N	\N
5485	CHAJARI	6	3228	f	1	\N	\N
5486	CHAVIYU PARADA FCGU	6	3206	f	1	\N	\N
5487	CHAVIYU COLONIA FLORES	6	3204	f	1	\N	\N
5488	COLONIA ALEMANA	6	3228	f	1	\N	\N
5489	COLONIA BELGRANO	6	3228	f	1	\N	\N
5490	COLONIA BIZCOCHO	6	3206	f	1	\N	\N
5491	COLONIA DON BOSCO	6	3204	f	1	\N	\N
5492	COLONIA ENSANCHE SAUCE	6	3208	f	1	\N	\N
5493	COLONIA FLORES	6	3206	f	1	\N	\N
5494	COLONIA FRAZER	6	3228	f	1	\N	\N
5495	COLONIA FREITAS	6	3229	f	1	\N	\N
5496	COLONIA GUALEGUAYCITO	6	3206	f	1	\N	\N
5497	COLONIA LA GLORIA	6	3204	f	1	\N	\N
5498	COLONIA LA MATILDE	6	3208	f	1	\N	\N
5499	COLONIA LA PAZ	6	3206	f	1	\N	\N
5500	COLONIA LAMARCA	6	3206	f	1	\N	\N
5501	COLONIA OFICIAL N 1 LA FLORIDA	6	3228	f	1	\N	\N
5502	COLONIA SAUCE	6	3261	f	1	\N	\N
5503	COLONIA VILLA LIBERTAD	6	3228	f	1	\N	\N
5504	COOPERATIVA GRAL SAN MARTIN	6	3228	f	1	\N	\N
5505	CUATRO BOCAS	6	3185	f	1	\N	\N
5506	ESTACION GENERAL RACEDO	6	3114	f	1	\N	\N
5507	FEDERACION	6	3206	f	1	\N	\N
5508	GUALEGUAYCITO	6	3204	f	1	\N	\N
5509	GUAYAQUIL	6	3206	f	1	\N	\N
5510	LA ARGENTINA	6	2846	f	1	\N	\N
5511	LA CALERA	6	3272	f	1	\N	\N
5512	LAMARCA	6	3206	f	1	\N	\N
5513	LAS CATORCE	6	3228	f	1	\N	\N
5514	LAS PE	6	3206	f	1	\N	\N
5515	LOMAS BLANCAS	6	3185	f	1	\N	\N
5516	LOS CONQUISTADORES	6	3183	f	1	\N	\N
5517	SAN JAIME	6	3185	f	1	\N	\N
5518	SAN JAIME DE LA FRONTERA	6	3185	f	1	\N	\N
5519	SAN PEDRO	6	3212	f	1	\N	\N
5520	SANTA ANA	6	3208	f	1	\N	\N
5521	SARANDI	6	3228	f	1	\N	\N
5522	VILLA DEL ROSARIO	6	3229	f	1	\N	\N
5523	ARROYO DEL MEDIO	6	3144	f	1	\N	\N
5524	BANDERAS	6	3190	f	1	\N	\N
5525	CHA	6	3181	f	1	\N	\N
5526	COLONIA FALCO	6	3188	f	1	\N	\N
5527	CONSCRIPTO BERNARDI	6	3188	f	1	\N	\N
5528	EL CIMARRON	6	3188	f	1	\N	\N
5529	EL GRAMIYAL	6	3144	f	1	\N	\N
5530	EL PAGO APEADERO FCGU	6	3212	f	1	\N	\N
5531	FEDERAL	6	3180	f	1	\N	\N
5532	LAS ACHIRAS	6	3281	f	1	\N	\N
5533	SAUCE DE LUNA	6	3144	f	1	\N	\N
5534	TTE PRIMERO BRIGIO CAINZO	6	3212	f	1	\N	\N
5535	VILLA PERPER	6	3188	f	1	\N	\N
5536	ATENCIO	6	3187	f	1	\N	\N
5537	CATALOTTI	6	3187	f	1	\N	\N
5538	CHA	6	3187	f	1	\N	\N
5539	CHIRCALITO	6	3187	f	1	\N	\N
5540	COLONIA LA MATILDE	6	3287	f	1	\N	\N
5541	CORREA	6	3187	f	1	\N	\N
5542	LA ESMERALDA	6	3187	f	1	\N	\N
5543	LA HIERRA	6	3183	f	1	\N	\N
5544	LA VERBENA	6	3185	f	1	\N	\N
5545	LAS LAGUNAS	6	3187	f	1	\N	\N
5546	LAS MULITAS	6	3191	f	1	\N	\N
5547	MAC KELLER	6	3187	f	1	\N	\N
5548	MESA	6	3187	f	1	\N	\N
5549	PAJAS BLANCAS	6	3187	f	1	\N	\N
5550	PALO A PIQUE	6	3191	f	1	\N	\N
5551	SAN JOSE DE FELICIANO	6	3187	f	1	\N	\N
5552	SAN LUIS SAN JOSE FELICIANO	6	3187	f	1	\N	\N
5553	SAN VICTOR	6	3191	f	1	\N	\N
5554	TASES	6	3187	f	1	\N	\N
5555	VIBORAS	6	3187	f	1	\N	\N
5556	VILLA PORTE	6	3191	f	1	\N	\N
5557	ALBARDON	6	2840	f	1	\N	\N
5558	ALDEA ASUNCION	6	2841	f	1	\N	\N
5559	BOCA GUALEGUAY	6	2840	f	1	\N	\N
5560	CHACRAS	6	2840	f	1	\N	\N
5561	COSTA DEL NOGOYA	6	3155	f	1	\N	\N
5562	CUATRO MANOS	6	2841	f	1	\N	\N
5563	CUCHILLA	6	2840	f	1	\N	\N
5564	EL GUALEGUAY	6	3212	f	1	\N	\N
5565	EL REMANCE	6	2840	f	1	\N	\N
5566	GENERAL GALARZA	6	2843	f	1	\N	\N
5567	GONZALEZ CALDERON	6	2841	f	1	\N	\N
5568	GUALEGUAY	6	2840	f	1	\N	\N
5569	GUALEYAN	6	2821	f	1	\N	\N
5570	HOJAS ANCHAS	6	2840	f	1	\N	\N
5571	ISLAS DE LAS LECHIGUANAS	6	2846	f	1	\N	\N
5572	LAS BATEAS	6	2840	f	1	\N	\N
5573	LAS COLAS	6	2841	f	1	\N	\N
5574	LAZO	6	2841	f	1	\N	\N
5575	PUERTA DE CRESPO	6	3155	f	1	\N	\N
5576	PUERTO RUIZ	6	2840	f	1	\N	\N
5577	PUNTA DEL MONTE	6	2840	f	1	\N	\N
5578	QUINTO DISTRITO	6	2843	f	1	\N	\N
5579	SALADERO ALZUA	6	2840	f	1	\N	\N
5580	SALADERO SAN JOSE	6	2840	f	1	\N	\N
5581	SAN JULIAN	6	2841	f	1	\N	\N
5582	SANTA MARTA	6	2840	f	1	\N	\N
5583	TRES BOCAS	6	3155	f	1	\N	\N
5584	ALARCON	6	2852	f	1	\N	\N
5585	ALDEA SAN ANTONIO	6	2826	f	1	\N	\N
5586	ARROYO DEL CURA	6	2821	f	1	\N	\N
5587	BERISSO	6	2848	f	1	\N	\N
5588	BERISSO DESVIO FCGU	6	2852	f	1	\N	\N
5589	BRAZO LARGO	6	1647	f	1	\N	\N
5590	BRITOS	6	2824	f	1	\N	\N
5591	CEIBAL	6	2823	f	1	\N	\N
5592	CEIBAS	6	2823	f	1	\N	\N
5593	COLONIA DELTA	6	2805	f	1	\N	\N
5594	COLONIA GDOR BASAVILBASO	6	2824	f	1	\N	\N
5595	COLONIA ITALIANA	6	2824	f	1	\N	\N
5596	COOPERATIVA BRAZO LARGO	6	2823	f	1	\N	\N
5597	COSTA SAN ANTONIO	6	2826	f	1	\N	\N
5598	CUCHILLA REDONDA	6	2852	f	1	\N	\N
5599	DOCTOR EUGENIO MU	6	2824	f	1	\N	\N
5600	DOS HERMANAS	6	2854	f	1	\N	\N
5601	EL SARANDI	6	3191	f	1	\N	\N
5602	EMPALME HOLT	6	2846	f	1	\N	\N
5603	ENRIQUE CARBO	6	2852	f	1	\N	\N
5604	ESCRI	6	2828	f	1	\N	\N
5605	FAUSTINO M PARERA	6	2824	f	1	\N	\N
5606	GENERAL ALMADA	6	2824	f	1	\N	\N
5607	GILBERT	6	2828	f	1	\N	\N
5608	GUALEGUAYCHU	6	2820	f	1	\N	\N
5609	HOLT	6	2846	f	1	\N	\N
5610	IRAZUSTA	6	2852	f	1	\N	\N
5611	ISLA DEL IBICUY	6	2823	f	1	\N	\N
5612	ISLA EL DORADO	6	2805	f	1	\N	\N
5613	KILOMETRO 311	6	2820	f	1	\N	\N
5614	KILOMETRO 340	6	2848	f	1	\N	\N
5615	KILOMETRO 361	6	2848	f	1	\N	\N
5616	KILOMETRO 389	6	2846	f	1	\N	\N
5617	LA CALERA	6	2823	f	1	\N	\N
5618	LA CHICA	6	2824	f	1	\N	\N
5619	LA COSTA	6	2852	f	1	\N	\N
5620	LA CUADRA	6	2823	f	1	\N	\N
5621	LA ESCONDIDA	6	2826	f	1	\N	\N
5622	LA FLORIDA	6	2824	f	1	\N	\N
5623	LA LATA	6	2820	f	1	\N	\N
5624	LARROQUE	6	2854	f	1	\N	\N
5625	LAS MASITAS	6	2828	f	1	\N	\N
5626	LAS MERCEDES	6	2854	f	1	\N	\N
5627	LOS AMIGOS	6	2828	f	1	\N	\N
5628	MAZARUCA	6	2846	f	1	\N	\N
5629		6	2821	f	1	\N	\N
5630	PALAVECINO	6	2820	f	1	\N	\N
5631	PARANA BRAVO	6	2805	f	1	\N	\N
5632	PASO DEL CISNERO	6	2846	f	1	\N	\N
5633	PASTOR BRITOS	6	2826	f	1	\N	\N
5634	PEHUAJO NORTE	6	2821	f	1	\N	\N
5635	PEHUAJO SUD	6	2854	f	1	\N	\N
5636	PERDICES	6	2823	f	1	\N	\N
5637	PUEBLO NUEVO	6	2820	f	1	\N	\N
5638	PUENTE PARANACITO	6	2823	f	1	\N	\N
5639	PUERTO PERAZZO	6	2846	f	1	\N	\N
5640	PUERTO SAN JUAN	6	2846	f	1	\N	\N
5641	PUERTO UNZUE	6	2820	f	1	\N	\N
5642	RINCON DEL GATO	6	2821	f	1	\N	\N
5643	SAN ANTONIO	6	2826	f	1	\N	\N
5644	SARANDI	6	2821	f	1	\N	\N
5645	TALITAS GUALEGUAYCHU	6	2852	f	1	\N	\N
5646	URDINARRAIN	6	2826	f	1	\N	\N
5647	VILLA ANTONY	6	2820	f	1	\N	\N
5648	VILLA DEL CERRO	6	2821	f	1	\N	\N
5649	VILLA FAUSTINO M PARERA	6	2824	f	1	\N	\N
5650	VILLA LILA	6	2820	f	1	\N	\N
5651	VILLA ROMERO	6	2824	f	1	\N	\N
5652	FERNANDEZ	6	2846	f	1	\N	\N
5653	IBICUY	6	2846	f	1	\N	\N
5654	MEDANOS	6	2848	f	1	\N	\N
5655	PARANACITO	6	2846	f	1	\N	\N
5656	PUERTO CONSTANZA	6	2846	f	1	\N	\N
5657	VILLA PARANACITO	6	2823	f	1	\N	\N
5658	ALCARACITO	6	3142	f	1	\N	\N
5659	ALCARAZ 2DO	6	3138	f	1	\N	\N
5660	PUEBLO ARRUA EST ALCARAZ	6	3138	f	1	\N	\N
5661	ALCARAZ 1RO	6	3144	f	1	\N	\N
5662	ALCARAZ NORTE	6	3136	f	1	\N	\N
5663	ALCARAZ SUD	6	3137	f	1	\N	\N
5664	BONALDI	6	3191	f	1	\N	\N
5665	BOVRIL	6	3142	f	1	\N	\N
5666	CALANDRIA	6	3191	f	1	\N	\N
5667	CENTENARIO PARANA	6	3190	f	1	\N	\N
5668	COLONIA ALCARCITO	6	3138	f	1	\N	\N
5669	COLONIA AVIGDOR	6	3142	f	1	\N	\N
5670	COLONIA BUENA VISTA	6	3190	f	1	\N	\N
5671	COLONIA FONTANINI	6	3191	f	1	\N	\N
5672	COLONIA LA DELIA	6	3190	f	1	\N	\N
5673	COLONIA LA PROVIDENCIA	6	3137	f	1	\N	\N
5674	COLONIA OFICIAL N 13	6	3191	f	1	\N	\N
5675	COLONIA OFICIAL N 14	6	3191	f	1	\N	\N
5676	COLONIA OFICIAL N 3	6	3190	f	1	\N	\N
5677	COLONIA OUGRIE	6	3138	f	1	\N	\N
5678	COLONIA VIRARO	6	3142	f	1	\N	\N
5679	CURUZU CHALI	6	3190	f	1	\N	\N
5680	DON GONZALO	6	3144	f	1	\N	\N
5681	EJIDO SUD	6	3190	f	1	\N	\N
5682	EL CARMEN	6	3190	f	1	\N	\N
5683	EL COLORADO	6	3192	f	1	\N	\N
5684	EL CORCOVADO	6	3142	f	1	\N	\N
5685	EL GAUCHO	6	3191	f	1	\N	\N
5686	EL QUEBRACHO	6	3192	f	1	\N	\N
5687	EL ROSARIO	6	3191	f	1	\N	\N
5688	EL SOLAR	6	3137	f	1	\N	\N
5689	ESTACAS	6	3191	f	1	\N	\N
5690	ESTACION ALCARAZ	6	3188	f	1	\N	\N
5691	FLORESTA	6	3191	f	1	\N	\N
5692	GONZALEZ	6	3191	f	1	\N	\N
5693	ISLA CURUZU CHALI	6	3190	f	1	\N	\N
5694	LA DILIGENCIA	6	3142	f	1	\N	\N
5695	LA PAZ	6	3190	f	1	\N	\N
5696	LAS LAGUNAS	6	3191	f	1	\N	\N
5697	LAS TOSCAS	6	3191	f	1	\N	\N
5698	MANANTIALES	6	3191	f	1	\N	\N
5699	MARTINETTI	6	3191	f	1	\N	\N
5700	MIRA MONTE	6	3191	f	1	\N	\N
5701	MONTIEL	6	3191	f	1	\N	\N
5702	OMBU	6	3190	f	1	\N	\N
5703	PIEDRAS BLANCAS	6	3129	f	1	\N	\N
5704	PILOTO AVILA	6	3190	f	1	\N	\N
5705	PRIMER CONGRESO	6	3142	f	1	\N	\N
5706	PUEBLO ELLISON	6	3142	f	1	\N	\N
5707	SAN ANTONIO	6	3191	f	1	\N	\N
5708	SAN GERONIMO	6	3191	f	1	\N	\N
5709	SAN GUSTAVO	6	3191	f	1	\N	\N
5710	SAN JUAN	6	3191	f	1	\N	\N
5711	SAN RAMIREZ	6	3191	f	1	\N	\N
5712	SANTA ELENA	6	3192	f	1	\N	\N
5713	SANTA MARIA	6	3191	f	1	\N	\N
5714	SARANDI CORA	6	3190	f	1	\N	\N
5715	SIR LEONARD	6	3142	f	1	\N	\N
5716	TACUARAS YACARE	6	3190	f	1	\N	\N
5717	VILLA BOREILO	6	3191	f	1	\N	\N
5718	VIZCACHERA	6	3127	f	1	\N	\N
5719	YACARE	6	3190	f	1	\N	\N
5720	YESO	6	3190	f	1	\N	\N
5721	20 DE SEPTIEMBRE	6	3158	f	1	\N	\N
5722	ARANGUREN	6	3162	f	1	\N	\N
5723	BETBEDER	6	3156	f	1	\N	\N
5724	CHIQUEROS	6	3158	f	1	\N	\N
5725	COLONIA ALGARRABITOS	6	3156	f	1	\N	\N
5726	COLONIA LA LLAVE	6	3158	f	1	\N	\N
5727	CRUCESITAS 3 SECCION	6	3151	f	1	\N	\N
5728	CRUCESITAS 7 SECCION	6	3109	f	1	\N	\N
5729	CRUCESITAS 8 SECCION	6	3177	f	1	\N	\N
5730	DON CRISTOBAL	6	3164	f	1	\N	\N
5731	DON CRISTOBAL 1 SECCION	6	3150	f	1	\N	\N
5732	DON CRISTOBAL 2 SECCION	6	3162	f	1	\N	\N
5733	EL PUEBLITO	6	3151	f	1	\N	\N
5734	EL TALLER	6	3117	f	1	\N	\N
5735	GOBERNADOR FEBRE	6	3151	f	1	\N	\N
5736	HERNANDEZ	6	3156	f	1	\N	\N
5737	LA COLINA	6	3158	f	1	\N	\N
5738	LA FAVORITA	6	3158	f	1	\N	\N
5739	LA LLAVE	6	3158	f	1	\N	\N
5740	LA MARUJA A	6	3151	f	1	\N	\N
5741	LAURENCENA	6	3150	f	1	\N	\N
5742	LOS PARAISOS	6	3158	f	1	\N	\N
5743	LUCAS GONZALEZ	6	3158	f	1	\N	\N
5744	LUCAS NORESTE	6	3216	f	1	\N	\N
5745	MONTOYA	6	3150	f	1	\N	\N
5746	NOGOYA	6	3150	f	1	\N	\N
5747	PUEBLITO	6	3164	f	1	\N	\N
5748	SAN LORENZO	6	3158	f	1	\N	\N
5749	SAUCE	6	3150	f	1	\N	\N
5750	SECCION URQUIZA	6	3109	f	1	\N	\N
5751	VILLA TRES DE FEBRERO	6	3150	f	1	\N	\N
5752	ALDEA MARIA LUISA	6	3114	f	1	\N	\N
5753	ALDEA SAN RAFAEL	6	3116	f	1	\N	\N
5754	ALDEA SANTA MARIA	6	3123	f	1	\N	\N
5755	ALMACEN CRISTIAN SCHUBERT	6	3111	f	1	\N	\N
5756	ANTONIO TOMAS SUD	6	3134	f	1	\N	\N
5757	ARROYO LAS TUNAS	6	3111	f	1	\N	\N
5758	AVENIDA EJERCITO PARANA	6	3100	f	1	\N	\N
5759	BAJADA GRANDE	6	3100	f	1	\N	\N
5760	BARRANCAS COLORADAS	6	3133	f	1	\N	\N
5761	CENTRO COMUNITARIO CNIA NUE	6	3118	f	1	\N	\N
5762	CERRITO	6	3122	f	1	\N	\N
5763	CHA	6	3111	f	1	\N	\N
5764	COLONIA ARGENTINA	6	3118	f	1	\N	\N
5765	COLONIA CELINA	6	3113	f	1	\N	\N
5766	COLONIA CENTENARIO	6	3109	f	1	\N	\N
5767	COLONIA CRESPO	6	3118	f	1	\N	\N
5768	COLONIA HERNANDARIAS	6	3129	f	1	\N	\N
5769	COLONIA HIGUERA	6	3138	f	1	\N	\N
5770	COLONIA MARIA LUISA	6	3114	f	1	\N	\N
5771	COLONIA NUEVA	6	3118	f	1	\N	\N
5772	COLONIA OFICIAL N 4	6	3134	f	1	\N	\N
5773	COLONIA REFFINO	6	3114	f	1	\N	\N
5774	COLONIA RIVADAVIA	6	3123	f	1	\N	\N
5775	COLONIA SAN JUAN	6	3123	f	1	\N	\N
5776	COLONIA SAN MARTIN	6	3113	f	1	\N	\N
5777	COLONIA SANTA LUISA	6	3133	f	1	\N	\N
5778	CORRALES NUEVOS	6	3100	f	1	\N	\N
5779	CRESPO	6	3116	f	1	\N	\N
5780	CRESPO NORTE	6	3118	f	1	\N	\N
5781	CURTIEMBRE	6	3113	f	1	\N	\N
5782	DESTACAMENTO GENERAL GUEMES	6	3125	f	1	\N	\N
5783	DISTRITO ESPINILLO	6	3107	f	1	\N	\N
5784	DISTRITO TALA	6	3118	f	1	\N	\N
5785	EL PALENQUE	6	3122	f	1	\N	\N
5786	EL PINGO	6	3132	f	1	\N	\N
5787	EL RAMBLON	6	3109	f	1	\N	\N
5788	GENERAL RACEDO	6	3122	f	1	\N	\N
5789	HASENKAMP	6	3134	f	1	\N	\N
5790	HERNANDARIAS	6	3127	f	1	\N	\N
5791	LA BALSA	6	3113	f	1	\N	\N
5792	LA COLMENA	6	3134	f	1	\N	\N
5793	LA JULIANA	6	3134	f	1	\N	\N
5794	LA PICADA	6	3118	f	1	\N	\N
5795	LA PICADA NORTE	6	3118	f	1	\N	\N
5796	LA VIRGINIA	6	3134	f	1	\N	\N
5797	LAS GARZAS	6	3136	f	1	\N	\N
5798	LAS TUNAS	6	3111	f	1	\N	\N
5799	LOS NARANJOS	6	3134	f	1	\N	\N
5800	MARIA GRANDE	6	3133	f	1	\N	\N
5801	MARIA GRANDE PRIMERA	6	3111	f	1	\N	\N
5802	MARIA GRANDE SEGUNDA	6	3133	f	1	\N	\N
5803	MORENO	6	3122	f	1	\N	\N
5804	ORO VERDE	6	3100	f	1	\N	\N
5805	PARACAO	6	3100	f	1	\N	\N
5806	PARANA	6	3100	f	1	\N	\N
5807	COLONIA AVELLANEDA	6	3107	f	1	\N	\N
5808	PUEBLO BELLOCQ	6	3136	f	1	\N	\N
5809	PUEBLO BRUGO	6	3125	f	1	\N	\N
5810	PUEBLO GENERAL PAZ	6	3123	f	1	\N	\N
5811	PUEBLO MORENO	6	3122	f	1	\N	\N
5812	PUERTO CURTIEMBRE	6	3113	f	1	\N	\N
5813	QUINTAS AL SUD	6	3100	f	1	\N	\N
5814	RAMBLON	6	3109	f	1	\N	\N
5815	RAMON A PARERA	6	3118	f	1	\N	\N
5816	SAN BENITO	6	3107	f	1	\N	\N
5817	SANTA LUISA	6	3133	f	1	\N	\N
5818	SANTA SARA	6	3134	f	1	\N	\N
5819	SAUCE MONTRULL	6	3118	f	1	\N	\N
5820	SAUCE PINTO	6	3107	f	1	\N	\N
5821	SEGUI	6	3117	f	1	\N	\N
5822	SOLA	6	3176	f	1	\N	\N
5823	SOSA	6	3133	f	1	\N	\N
5824	TABOSSI	6	3111	f	1	\N	\N
5825	TALITAS	6	3136	f	1	\N	\N
5826	TEZANOS PINTO	6	3114	f	1	\N	\N
5827	TIRO FEDERAL	6	3100	f	1	\N	\N
5828	TRES LAGUNAS	6	3113	f	1	\N	\N
5829	VIALE	6	3109	f	1	\N	\N
5830	VILLA FONTANA	6	3114	f	1	\N	\N
5831	VILLA GOB LUIS ETCHEVEHERE	6	3114	f	1	\N	\N
5832	VILLA HERNANDARIAS	6	3127	f	1	\N	\N
5833	VILLA SARMIENTO	6	3100	f	1	\N	\N
5834	VILLA URANGA	6	3100	f	1	\N	\N
5835	VILLA URQUIZA	6	3113	f	1	\N	\N
5836	COLONIA DUPORTAL	6	2845	f	1	\N	\N
5837	DURAZNO	6	3177	f	1	\N	\N
5838	GOBERNADOR ECHAGUE	6	2845	f	1	\N	\N
5839	GOBERNADOR MANSILLA	6	2845	f	1	\N	\N
5840	GOBERNADOR SOLA	6	3174	f	1	\N	\N
5841	GUARDAMONTE	6	3177	f	1	\N	\N
5842	LAS GUACHAS	6	3174	f	1	\N	\N
5843	GOBERNADOR MACIA	6	3177	f	1	\N	\N
5844	ROSARIO DEL TALA	6	3174	f	1	\N	\N
5845	SAUCE SUR	6	2845	f	1	\N	\N
5846	ACHIRAS	6	3246	f	1	\N	\N
5847	ALBERTO GERCHUNOFF	6	3170	f	1	\N	\N
5848	BALNEARIO PELAY	6	3260	f	1	\N	\N
5849	BASAVILBASO	6	3170	f	1	\N	\N
5850	CARAGUATA	6	3248	f	1	\N	\N
5851	CASEROS	6	3262	f	1	\N	\N
5852	CENTELLA	6	3261	f	1	\N	\N
5853	COLONIA 1 DE MAYO	6	3272	f	1	\N	\N
5854	COLONIA 5 ENSANCHE DE MAYO	6	3281	f	1	\N	\N
5855	COLONIA ARROYO URQUIZA	6	3281	f	1	\N	\N
5856	COLONIA CARMELO	6	3263	f	1	\N	\N
5857	COLONIA CRUCESITAS	6	3263	f	1	\N	\N
5858	COLONIA CUPALEN	6	3261	f	1	\N	\N
5859	COLONIA ELIA	6	3261	f	1	\N	\N
5860	COLONIA ELISA	6	3260	f	1	\N	\N
5861	COLONIA ENSANCHE MAYO	6	3263	f	1	\N	\N
5862	COLONIA GRAL URQUIZA	6	3263	f	1	\N	\N
5863	COLONIA LUCA	6	3261	f	1	\N	\N
5864	COLONIA LUCIENVILLE	6	3170	f	1	\N	\N
5865	COLONIA LUCRECIA	6	3248	f	1	\N	\N
5866	COLONIA N 1	6	3170	f	1	\N	\N
5867	COLONIA N 2	6	3170	f	1	\N	\N
5868	COLONIA N 3	6	3170	f	1	\N	\N
5869	COLONIA N 4	6	3170	f	1	\N	\N
5870	COLONIA NUEVA MONTEVIDEO	6	2828	f	1	\N	\N
5871	COLONIA OFICIAL N 6	6	3261	f	1	\N	\N
5872	COLONIA PERFECCION	6	3260	f	1	\N	\N
5873	COLONIA SAGASTUME	6	3246	f	1	\N	\N
5874	COLONIA SAN ANTONIO	6	3269	f	1	\N	\N
5875	COLONIA SAN CIPRIANO	6	3263	f	1	\N	\N
5876	COLONIA SAN JORGE	6	3263	f	1	\N	\N
5877	COLONIA SANTA ANA	6	3261	f	1	\N	\N
5878	COLONIA SANTA TERESITA	6	3263	f	1	\N	\N
5879	COLONIA TRES DE FEBRERO	6	3265	f	1	\N	\N
5880	CONCEPCION DEL URUGUAY	6	3260	f	1	\N	\N
5881	CUPALEN	6	3261	f	1	\N	\N
5882	ESTACION URQUIZA	6	3248	f	1	\N	\N
5883	ESTACION URUGUAY	6	3260	f	1	\N	\N
5884	GENACITO	6	3272	f	1	\N	\N
5885	GRUPO ACHIRAS	6	3246	f	1	\N	\N
5886	HERRERA	6	3272	f	1	\N	\N
5887	LA MARIA LUISA	6	3261	f	1	\N	\N
5888	LA TIGRESA	6	3260	f	1	\N	\N
5889	LA ZELMIRA	6	2820	f	1	\N	\N
5890	LAS MERCEDES	6	3272	f	1	\N	\N
5891	LAS MOSCAS	6	3244	f	1	\N	\N
5892	LAS ROSAS	6	2828	f	1	\N	\N
5893	LIBAROS	6	3244	f	1	\N	\N
5894	LIEBIG	6	3281	f	1	\N	\N
5895	MAC DOUGALL	6	3244	f	1	\N	\N
5896	MANGRULLO	6	3248	f	1	\N	\N
5897	NICOLAS HERRERA	6	3272	f	1	\N	\N
5898	PALACIO SAN JOSE	6	3262	f	1	\N	\N
5899	1 DE MAYO	6	3263	f	1	\N	\N
5900	PRONUNCIAMIENTO	6	3263	f	1	\N	\N
5901	ROCAMORA	6	3172	f	1	\N	\N
5902	SAGASTUME	6	3246	f	1	\N	\N
5903	SAN CIPRIANO	6	3263	f	1	\N	\N
5904	SAN JUSTO	6	3260	f	1	\N	\N
5905	SAN MARTIN	6	3111	f	1	\N	\N
5906	SANTA ANITA	6	3248	f	1	\N	\N
5907	SANTA ROSA	6	3248	f	1	\N	\N
5908	TALITA	6	3261	f	1	\N	\N
5909	TOMAS ROCAMORA	6	3261	f	1	\N	\N
5910	VILLA MANTERO	6	3272	f	1	\N	\N
5911	VILLA SAN MARCIAL	6	3248	f	1	\N	\N
5912	VILLA SAN MIGUEL	6	3272	f	1	\N	\N
5913	VILLA UDINE	6	3262	f	1	\N	\N
5914	ANTELO	6	3151	f	1	\N	\N
5915	CHILCAS	6	3162	f	1	\N	\N
5916	COLONIA ANGELA	6	3151	f	1	\N	\N
5917	HINOJAL	6	3162	f	1	\N	\N
5918	ISLA EL PILLO	6	3101	f	1	\N	\N
5919	LAGUNA DEL PESCADO	6	3155	f	1	\N	\N
5920	LOS GANSOS	6	3101	f	1	\N	\N
5921	MOLINO DOLL	6	3101	f	1	\N	\N
5922	MONTOYA	6	3151	f	1	\N	\N
5923	PAJONAL	6	3101	f	1	\N	\N
5924	PUEBLITO NORTE	6	3155	f	1	\N	\N
5925	PUENTE VICTORIA	6	3153	f	1	\N	\N
5926	QUINTO CUARTEL VICTORIA	6	3153	f	1	\N	\N
5927	RINCON DEL DOLL	6	3101	f	1	\N	\N
5928	TRES ESQUINAS	6	3156	f	1	\N	\N
5929	VICTORIA	6	3153	f	1	\N	\N
5930	BARON HIRSCH	6	3246	f	1	\N	\N
5931	BELEZ	6	3252	f	1	\N	\N
5932	BENITEZ	6	3216	f	1	\N	\N
5933	CAMPO MORENO	6	3252	f	1	\N	\N
5934	CLARA	6	3252	f	1	\N	\N
5935	COLONIA ACHIRAS	6	3246	f	1	\N	\N
5936	COLONIA BARON HIRSCH	6	3246	f	1	\N	\N
5937	COLONIA BELEZ	6	3252	f	1	\N	\N
5938	COLONIA BERRO	6	3128	f	1	\N	\N
5939	COLONIA CARLOS CALVO	6	3252	f	1	\N	\N
5940	COLONIA CARMEL	6	3246	f	1	\N	\N
5941	COLONIA HEBREA	6	3216	f	1	\N	\N
5942	COLONIA IDA	6	3246	f	1	\N	\N
5943	COLONIA LA ARMONIA	6	3216	f	1	\N	\N
5944	COLONIA LA ESPERANZA	6	3216	f	1	\N	\N
5945	COLONIA LA MORA	6	3216	f	1	\N	\N
5946	COLONIA LA ROSADA	6	3252	f	1	\N	\N
5947	COLONIA LOPEZ	6	3218	f	1	\N	\N
5948	COLONIA MIGUEL	6	3246	f	1	\N	\N
5949	COLONIA NUEVA ALEMANIA	6	3218	f	1	\N	\N
5950	COLONIA PERLIZA	6	3246	f	1	\N	\N
5951	COLONIA SAN JORGE	6	3252	f	1	\N	\N
5952	COLONIA SAN MANUEL	6	3246	f	1	\N	\N
5953	COLONIA SANDOVAL	6	3252	f	1	\N	\N
5954	COLONIA SONENFELD	6	3246	f	1	\N	\N
5955	COLONIA VELEZ	6	3252	f	1	\N	\N
5956	COSTA DEL PAYTICU	6	3138	f	1	\N	\N
5957	DESPARRAMADOS	6	3246	f	1	\N	\N
5958	EBEN HOROSCHA	6	3246	f	1	\N	\N
5959	EL AVESTRUZ	6	3216	f	1	\N	\N
5960	ING MIGUEL SAJAROFF	6	3246	f	1	\N	\N
5961	JUBILEO	6	3254	f	1	\N	\N
5962	LA ENCIERRA	6	3144	f	1	\N	\N
5963	LA ESTRELLA	6	3254	f	1	\N	\N
5964	LA PAMPA	6	3254	f	1	\N	\N
5965	LOS OMBUES	6	3241	f	1	\N	\N
5966	LUCAS SUR 1RA SECCION	6	3241	f	1	\N	\N
5967	MAURICIO RIBOLE	6	3216	f	1	\N	\N
5968	PARAJE GUAYABO	6	3240	f	1	\N	\N
5969	RAICES OESTE	6	3241	f	1	\N	\N
5970	RINCON DE MOJONES	6	3241	f	1	\N	\N
5971	ROSPINA	6	3246	f	1	\N	\N
5972	SAN VICENTE	6	3252	f	1	\N	\N
5973	LUCAS SUR 2DA SECCION	6	3240	f	1	\N	\N
5974	SPINDOLA	6	3252	f	1	\N	\N
5975	VERGARA	6	3252	f	1	\N	\N
5976	VILLA CLARA	6	3252	f	1	\N	\N
5977	VILLA DOMINGUEZ	6	3246	f	1	\N	\N
5978	VILLAGUAY	6	3240	f	1	\N	\N
5979	VILLAGUAY ESTE	6	3244	f	1	\N	\N
5980	VILLAGUAYCITO	6	3218	f	1	\N	\N
5981	VIRANO	6	3142	f	1	\N	\N
5982	DOS HERMANAS	19	3366	f	1	\N	\N
5983	25 DE MAYO	19	3363	f	1	\N	\N
5984	ACARAGUA	19	3361	f	1	\N	\N
5985	ALBA POSSE	19	3363	f	1	\N	\N
5986	BARTOLITO	19	3363	f	1	\N	\N
5987	COLONIA ALICIA	19	3363	f	1	\N	\N
5988	COLONIA AURORA	19	3363	f	1	\N	\N
5989	COLONIA EL DORADILLO	19	3363	f	1	\N	\N
5990	COLONIA EL PROGRESO	19	3363	f	1	\N	\N
5991	DESPLAYADA	19	3363	f	1	\N	\N
5992	EL MACACO	19	3363	f	1	\N	\N
5993	EL SALTI	19	3363	f	1	\N	\N
5994	EL SALTITO	19	3363	f	1	\N	\N
5995	MAI BAO	19	3363	f	1	\N	\N
5996	PUERTO ALICIA	19	3363	f	1	\N	\N
5997	PUERTO AURORA	19	3363	f	1	\N	\N
5998	PUERTO INSUA	19	3363	f	1	\N	\N
5999	PUERTO LONDERO	19	3363	f	1	\N	\N
6000	PUERTO SAN MARTIN	19	3363	f	1	\N	\N
6001	SAN CARLOS	19	3363	f	1	\N	\N
6002	SAN FRANCISCO DE ASIS	19	3363	f	1	\N	\N
6003	SANTA RITA	19	3363	f	1	\N	\N
6004	TORTA QUEMADA	19	3363	f	1	\N	\N
6005	TRES BOCAS	19	3363	f	1	\N	\N
6006	VILLA VILMA	19	3363	f	1	\N	\N
6007	VILLAFA	19	3363	f	1	\N	\N
6008	APOSTOLES	19	3350	f	1	\N	\N
6009	ARROYO TUNITAS	19	3350	f	1	\N	\N
6010	AZARA	19	3351	f	1	\N	\N
6011	CAMPO RICHARDSON	19	3350	f	1	\N	\N
6012	CARRILLO VIEJO	19	3350	f	1	\N	\N
6013	CENTINELA	19	3306	f	1	\N	\N
6014	CHEROGUITA	19	3358	f	1	\N	\N
6015	CHIRIMAY	19	3350	f	1	\N	\N
6016	COLONIA APOSTOLES	19	3350	f	1	\N	\N
6017	EL RANCHO	19	3358	f	1	\N	\N
6018	ENSANCHE ESTE	19	3350	f	1	\N	\N
6019	ENSANCHE NORTE	19	3350	f	1	\N	\N
6020	ESTACION APOSTOLES	19	3358	f	1	\N	\N
6021	LA CAPILLA	19	3350	f	1	\N	\N
6022	LAS TUNAS	19	3350	f	1	\N	\N
6023	LOTE 117	19	3351	f	1	\N	\N
6024	MONTE HERMOSO	19	3351	f	1	\N	\N
6025	NACIENTES DEL TUNAR	19	3350	f	1	\N	\N
6026	PINDAPOY	19	3306	f	1	\N	\N
6027	RINCON DE CHIMTRAY	19	3350	f	1	\N	\N
6028	SAN JOSE	19	3306	f	1	\N	\N
6029	SAN JUAN DE LA SIERRA	19	3306	f	1	\N	\N
6030	SIERRAS SAN JUAN	19	3306	f	1	\N	\N
6031	TIGRE	19	3350	f	1	\N	\N
6032	TRES CAPONES	19	3353	f	1	\N	\N
6033	ARISTOBULO DEL VALLE	19	3364	f	1	\N	\N
6034	BERNARDINO RIVADAVIA	19	3364	f	1	\N	\N
6035	CAINGUAS	19	3364	f	1	\N	\N
6036	CAMPO GRANDE	19	3362	f	1	\N	\N
6037	COLONIA SEGUI	19	3361	f	1	\N	\N
6038	DESTACAMENTO BOSQUES	19	3362	f	1	\N	\N
6039	2 DE MAYO	19	3364	f	1	\N	\N
6040	EL TIGRE	19	3364	f	1	\N	\N
6041	FRONTERAS	19	3364	f	1	\N	\N
6042	KILOMETRO 17 RUTA 8	19	3362	f	1	\N	\N
6043	PARAJE LUCERO	19	3364	f	1	\N	\N
6044	PINDAITI	19	3364	f	1	\N	\N
6045	PINDAYTI	19	3364	f	1	\N	\N
6046	1 DE MAYO	19	3362	f	1	\N	\N
6047	SALTO ENCANTADO	19	3364	f	1	\N	\N
6048	ARROYO MAGDALENA	19	3317	f	1	\N	\N
6049	ARROYO PASTORA	19	3316	f	1	\N	\N
6050	ARROYO TOMAS	19	3309	f	1	\N	\N
6051	BA	19	3317	f	1	\N	\N
6052	BELLA VISTA	19	3309	f	1	\N	\N
6053	BONPLAND	19	3317	f	1	\N	\N
6054	BONPLAND NORTE	19	3318	f	1	\N	\N
6055	BRAZO DEL TACUARUZU	19	3309	f	1	\N	\N
6056	CAAPORA	19	3316	f	1	\N	\N
6057	CAMPI	19	3317	f	1	\N	\N
6058	CAMPI	19	3309	f	1	\N	\N
6059	CANDELARIA	19	3308	f	1	\N	\N
6060	CAPUERON	19	3309	f	1	\N	\N
6061	CERRO CORA	19	3309	f	1	\N	\N
6062	COLONIA ALEMANA	19	3309	f	1	\N	\N
6063	COLONIA ARISTOBULO DEL VALLE	19	3317	f	1	\N	\N
6064	COLONIA GUARANI	19	3309	f	1	\N	\N
6065	COLONIA MARTIRES	19	3318	f	1	\N	\N
6066	COLONIA PROFUNDIDAD	19	3308	f	1	\N	\N
6067	LA INVERNADA	19	3309	f	1	\N	\N
6068	LAS QUEMADAS	19	3309	f	1	\N	\N
6069	LORETO	19	3316	f	1	\N	\N
6070	LOTE 12	19	3316	f	1	\N	\N
6071	NACIENTES DEL ISABEL	19	3309	f	1	\N	\N
6072	PICADA FINLANDESA	19	3317	f	1	\N	\N
6073	PICADA PORTUGUESA	19	3317	f	1	\N	\N
6074	PICADA SAN JAVIER	19	3317	f	1	\N	\N
6075	PICADA SAN MARTIN	19	3317	f	1	\N	\N
6076	PROFUNDIDAD	19	3308	f	1	\N	\N
6077	PUERTO LA MINA	19	3308	f	1	\N	\N
6078	RINCON DE BONPLAND	19	3317	f	1	\N	\N
6079	RUINAS DE LORETO	19	3316	f	1	\N	\N
6080	SANTA ANA	19	3316	f	1	\N	\N
6081	SOL DE MAYO	19	3308	f	1	\N	\N
6082	TACUARUZU	19	3309	f	1	\N	\N
6083	TEYUGUARE	19	3322	f	1	\N	\N
6084	TIMBAUBA	19	3317	f	1	\N	\N
6085	TRATADO DE PAZ	19	3317	f	1	\N	\N
6086	VILLA VENECIA	19	3309	f	1	\N	\N
6087	YABEBIRI	19	3308	f	1	\N	\N
6088	YACUTINGA	19	3308	f	1	\N	\N
6089	YERBAL MAMBORETA	19	3316	f	1	\N	\N
6090	BARRIO DON SANTIAGO	19	3304	f	1	\N	\N
6091	DAMUS	19	3306	f	1	\N	\N
6092	DOMINGO BARTHE	19	3304	f	1	\N	\N
6093	FACHINAL	19	3304	f	1	\N	\N
6094	GARUPA	19	3304	f	1	\N	\N
6095	GARUPA NORTE	19	3304	f	1	\N	\N
6096	KILOMETRO 538	19	3306	f	1	\N	\N
6097	KILOMETRO 546	19	3306	f	1	\N	\N
6098	KILOMETRO 577	19	3304	f	1	\N	\N
6099	MANANTIALES	19	3306	f	1	\N	\N
6100	MIGUEL LANUS	19	3304	f	1	\N	\N
6101	NUEVA VALENCIA	19	3306	f	1	\N	\N
6102	PARADA LEIS	19	3306	f	1	\N	\N
6103	PUENTE NACIONAL	19	3306	f	1	\N	\N
6104	RINCON DE BUGRES	19	3306	f	1	\N	\N
6105	SAN ANDRES	19	3304	f	1	\N	\N
6106	SAN ISIDRO	19	3300	f	1	\N	\N
6107	SAN JUAN	19	3306	f	1	\N	\N
6108	SANTA INES	19	3304	f	1	\N	\N
6109	SIERRA DE SAN JOSE	19	3306	f	1	\N	\N
6110	TORORO	19	3306	f	1	\N	\N
6111	VILLA LANUS	19	3300	f	1	\N	\N
6112	VILLALONGA	19	3300	f	1	\N	\N
6113	ARRECHEA	19	3355	f	1	\N	\N
6114	ARROYO PERSIGUERO	19	3355	f	1	\N	\N
6115	ARROYO SANTA MARIA	19	3353	f	1	\N	\N
6116	BARRA CONCEPCION	19	3355	f	1	\N	\N
6117	BRETES MARTIRES	19	3355	f	1	\N	\N
6118	COLONIA CAPON BONITO	19	3355	f	1	\N	\N
6119	COLONIA MARTIR SANTA MARIA	19	3355	f	1	\N	\N
6120	COLONIA SAN JAVIER	19	3355	f	1	\N	\N
6121	COLONIA SANTA MARIA	19	3353	f	1	\N	\N
6122	CONCEPCION DE LA SIERRA	19	3355	f	1	\N	\N
6123	EL PERSIGUERO	19	3355	f	1	\N	\N
6124	OJO DE AGUA	19	3328	f	1	\N	\N
6125	PASO DEL ARROYO PERSIGUERO	19	3355	f	1	\N	\N
6126	PASO PORTE	19	3355	f	1	\N	\N
6127	PERSIGUERO	19	3355	f	1	\N	\N
6128	PUERTO CONCEPCION	19	3355	f	1	\N	\N
6129	PUERTO SAN LUCAS	19	3355	f	1	\N	\N
6130	SAN ISIDRO	19	3355	f	1	\N	\N
6131	SAN LUCAS	19	3355	f	1	\N	\N
6132	SANTA MARIA LA MAYOR	19	3355	f	1	\N	\N
6133	SANTA MARIA MARTIR	19	3355	f	1	\N	\N
6134	ISLA SAN LUCAS	19	3355	f	1	\N	\N
6135	9 DE JULIO KILOMETRO 20	19	3380	f	1	\N	\N
6136	COLONIA VICTORIA	19	3382	f	1	\N	\N
6137	ELDORADO	19	3380	f	1	\N	\N
6138	KILOMETRO 10	19	3380	f	1	\N	\N
6139	MARIA MAGDALENA	19	3381	f	1	\N	\N
6140	PATI CUA	19	3382	f	1	\N	\N
6141	PUERTO DELICIA	19	3381	f	1	\N	\N
6142	PUERTO PINARES	19	3382	f	1	\N	\N
6143	PUERTO VICTORIA	19	3382	f	1	\N	\N
6144	SANTIAGO DE LINIERS	19	3381	f	1	\N	\N
6145	VILLA ROULET	19	3382	f	1	\N	\N
6146	ALMIRANTE BROWN	19	3366	f	1	\N	\N
6147	BARRACON	19	3366	f	1	\N	\N
6148	BERNARDO DE IRIGOYEN	19	3366	f	1	\N	\N
6149	CABURE	19	3371	f	1	\N	\N
6150	COLONIA MANUEL BELGRANO	19	3316	f	1	\N	\N
6151	DESEADO	19	3384	f	1	\N	\N
6152	EL PORVENIR	19	3374	f	1	\N	\N
6153	INTEGRACION	19	3366	f	1	\N	\N
6154	PI	19	3366	f	1	\N	\N
6155	PI	19	3366	f	1	\N	\N
6156	SAN ANTONIO	19	3366	f	1	\N	\N
6157	CAPITAN ANTONIO MORALES	19	3364	f	1	\N	\N
6158	COMANDANTE ANDRESITO	19	3364	f	1	\N	\N
6159	EL SOBERBIO	19	3364	f	1	\N	\N
6160	FRACRAN	19	3364	f	1	\N	\N
6161	MONTEAGUDO	19	3364	f	1	\N	\N
6162	SAN VICENTE	19	3364	f	1	\N	\N
6163	CATARATAS DEL IGUAZU	19	3372	f	1	\N	\N
6164	PUERTO ESPERANZA	19	3378	f	1	\N	\N
6165	GOBERNADOR LANUSSE	19	3376	f	1	\N	\N
6166	LA PLANTADORA	19	3322	f	1	\N	\N
6167	LIBERTAD	19	3374	f	1	\N	\N
6168	PUERTO AGUIRRE	19	3370	f	1	\N	\N
6169	PUERTO BEMBERG	19	3374	f	1	\N	\N
6170	PUERTO BOSSETTI	19	3374	f	1	\N	\N
6171	PUERTO CAROLINA	19	3370	f	1	\N	\N
6172	PUERTO ERRECABORDE	19	3374	f	1	\N	\N
6173	PUERTO IGUAZU	19	3370	t	1	\N	\N
6174	PUERTO PENINSULA	19	3370	f	1	\N	\N
6175	PUERTO URUGUAY	19	3370	f	1	\N	\N
6176	22 DE DICIEMBRE	19	3378	f	1	\N	\N
6177	WANDA	19	3376	f	1	\N	\N
6178	ARROYO DEL MEDIO	19	3313	f	1	\N	\N
6179	ARROYO ISABEL	19	3311	f	1	\N	\N
6180	CAMPO TORNQUINST	19	3315	f	1	\N	\N
6181	CERRO AZUL	19	3313	f	1	\N	\N
6182	COLONIA ALBERDI	19	3311	f	1	\N	\N
6183	COLONIA ALMAFUERTE	19	3317	f	1	\N	\N
6184	COLONIA CAAGUAZU	19	3315	f	1	\N	\N
6185	COLONIA FINLANDESA	19	3317	f	1	\N	\N
6186	COLONIA POLACA	19	3313	f	1	\N	\N
6187	DOS ARROYOS	19	3315	f	1	\N	\N
6188	EL CHATON	19	3315	f	1	\N	\N
6189	GRAL GUEMES	19	3313	f	1	\N	\N
6190	LEANDRO N ALEM	19	3315	f	1	\N	\N
6191	MECKING	19	3315	f	1	\N	\N
6192	OLEGARIO VICTOR ANDRADE	19	3311	f	1	\N	\N
6193	ONCE VUELTAS	19	3315	f	1	\N	\N
6194	PICADA BELGRANO	19	3315	f	1	\N	\N
6195	PICADA BONPLAND	19	3315	f	1	\N	\N
6196	PICADA ESPA	19	3315	f	1	\N	\N
6197	GOBERNADOR LOPEZ	19	3315	f	1	\N	\N
6198	PICADA IGLESIA	19	3315	f	1	\N	\N
6199	PICADA LIBERTAD	19	3315	f	1	\N	\N
6200	PICADA POLACA	19	3313	f	1	\N	\N
6201	PICADA POZO FEO	19	3315	f	1	\N	\N
6202	PICADA RUSA	19	3315	f	1	\N	\N
6203	PICADA SAN JAVIER	19	3315	f	1	\N	\N
6204	PICADA SUR MECKING	19	3315	f	1	\N	\N
6205	VILLA LIBERTAD	19	3315	f	1	\N	\N
6206	CAPIOVI	19	3332	f	1	\N	\N
6207	CAPIOVISI	19	3334	f	1	\N	\N
6208	CAPIVU	19	3332	f	1	\N	\N
6209	COLONIA LA OTILIA	19	3332	f	1	\N	\N
6210	COLONIA ORO VERDE	19	3334	f	1	\N	\N
6211	CU	19	3334	f	1	\N	\N
6212	EL ALCAZAR	19	3384	f	1	\N	\N
6213	GARUHAPE	19	3334	f	1	\N	\N
6214	LINEA CUCHILLA	19	3334	f	1	\N	\N
6215	LOS TEALES	19	3328	f	1	\N	\N
6216	PUERTO INGENIERO MORANDI	19	3332	f	1	\N	\N
6217	PUERTO LEONI	19	3332	f	1	\N	\N
6218	PUERTO MBOPICUA	19	3334	f	1	\N	\N
6219	PUERTO MINERAL	19	3332	f	1	\N	\N
6220	PUERTO ORO VERDE	19	3334	f	1	\N	\N
6221	PUERTO PARANAY	19	3384	f	1	\N	\N
6222	PUERTO RICO	19	3334	f	1	\N	\N
6223	PUERTO SAN ALBERTO	19	3334	f	1	\N	\N
6224	PUERTO TIGRE	19	3334	f	1	\N	\N
6225	RUIZ DE MONTOYA	19	3334	f	1	\N	\N
6226	SAN ALBERTO	19	3334	f	1	\N	\N
6227	SAN GOTARDO	19	3332	f	1	\N	\N
6228	SAN MIGUEL	19	3334	f	1	\N	\N
6229	SAN SEBASTIAN	19	3334	f	1	\N	\N
6230	3 DE MAYO	19	3334	f	1	\N	\N
6231	MBOPICUA	19	3332	f	1	\N	\N
6232	BARRANCON	19	3384	f	1	\N	\N
6233	CARAGUATAY	19	3386	f	1	\N	\N
6234	GUARAYPO	19	3384	f	1	\N	\N
6235	ITA CURUZU	19	3384	f	1	\N	\N
6236	LARRAQUE	19	3384	f	1	\N	\N
6237	LINEA DE PERAY	19	3384	f	1	\N	\N
6238	MONTECARLO	19	3384	f	1	\N	\N
6239	PARANAY	19	3386	f	1	\N	\N
6240	PUERTO ALCAZAR	19	3386	f	1	\N	\N
6241	PUERTO AVELLANEDA	19	3384	f	1	\N	\N
6242	PUERTO CARAGUATAY	19	3386	f	1	\N	\N
6243	PUERTO LAHARRAGUE	19	3384	f	1	\N	\N
6244	PUERTO PIRAY	19	3381	f	1	\N	\N
6245	TARUMA	19	3386	f	1	\N	\N
6246	PIRAY	19	3381	f	1	\N	\N
6247	ARROYO FEDOR	19	3360	f	1	\N	\N
6248	BARRA BONITA	19	3360	f	1	\N	\N
6249	BAYO TRONCHO	19	3360	f	1	\N	\N
6250	CAMPO RAMON	19	3361	f	1	\N	\N
6251	CAMPO VIERA	19	3362	f	1	\N	\N
6252	COLONIA ALBERDI	19	3361	f	1	\N	\N
6253	COLONIA CHAPA	19	3361	f	1	\N	\N
6254	COLONIA YABEBIRI	19	3316	f	1	\N	\N
6255	FLORENTINO AMEGHINO	19	3361	f	1	\N	\N
6256	GENERAL ALVEAR	19	3361	f	1	\N	\N
6257	GUARANI	19	3361	f	1	\N	\N
6258	GUAYABERA	19	3361	f	1	\N	\N
6259	KILOMETRO 4	19	3361	f	1	\N	\N
6260	KILOMETRO 8	19	3361	f	1	\N	\N
6261	LOS HELECHOS	19	3361	f	1	\N	\N
6262	OBERA	19	3360	f	1	\N	\N
6263	PANAMBI	19	3361	f	1	\N	\N
6264	PICADA SAN MARTIN	19	3360	f	1	\N	\N
6265	PICADA SUECA	19	3361	f	1	\N	\N
6266	PICADA YAPEYU	19	3361	f	1	\N	\N
6267	PUEBLO SALTO	19	3360	f	1	\N	\N
6268	SAMAMBAYA	19	3361	f	1	\N	\N
6269	SAN MARTIN	19	3360	f	1	\N	\N
6270	VILLA ARMONIA	19	3361	f	1	\N	\N
6271	VILLA BLANQUITA	19	3360	f	1	\N	\N
6272	VILLA BONITA	19	3361	f	1	\N	\N
6273	VILLA SVEA	19	3361	f	1	\N	\N
6274	YAPEYU CENTRO	19	3361	f	1	\N	\N
6275	APARICIO CUE	19	3322	f	1	\N	\N
6276	ARROYO YABEBIRI	19	3322	f	1	\N	\N
6277	BARRANCON	19	3322	f	1	\N	\N
6278	COLONIA DOMINGO SAVIO	19	3322	f	1	\N	\N
6279	COLONIA JAPONESA	19	3328	f	1	\N	\N
6280	COLONIA LEIVA	19	3326	f	1	\N	\N
6281	COLONIA 	19	3328	f	1	\N	\N
6282	COLONIA POLANA	19	3326	f	1	\N	\N
6283	COLONIA ROCA	19	3327	f	1	\N	\N
6284	COLONIA ROCA CHICA	19	3322	f	1	\N	\N
6285	COLONIA SAN IGNACIO	19	3322	f	1	\N	\N
6286	COLONIA YACUTINGA	19	3317	f	1	\N	\N
6287	CORPUS	19	3327	f	1	\N	\N
6288	EL 26	19	3326	f	1	\N	\N
6289	EL DESTIERRO	19	3326	f	1	\N	\N
6290	EL TRIUNFO	19	3322	f	1	\N	\N
6291	ESTACION EXPERIMENTAL DE LORET	19	3322	f	1	\N	\N
6292	GOBERNADOR ROCA	19	3324	f	1	\N	\N
6293	HEKENAN	19	3327	f	1	\N	\N
6294	HIPOLITO YRIGOYEN	19	3328	f	1	\N	\N
6295	INVERNADA SAN IGNACIO	19	3322	f	1	\N	\N
6296	ISLA ARGENTINA	19	3353	f	1	\N	\N
6297	JARDIN AMERICA	19	3328	f	1	\N	\N
6298	LA HORQUETA	19	3322	f	1	\N	\N
6299	LA OTILIA	19	3328	f	1	\N	\N
6300	LOTE 25	19	3327	f	1	\N	\N
6301	LOTE 5	19	3318	f	1	\N	\N
6302	MANIS	19	3327	f	1	\N	\N
6303	MARIA ANTONIA	19	3322	f	1	\N	\N
6304	OASIS	19	3328	f	1	\N	\N
6305	OBLIGADO	19	3327	f	1	\N	\N
6306	OTILIA	19	3328	f	1	\N	\N
6307	PASTOREO	19	3322	f	1	\N	\N
6308	PUERTO CAZADOR	19	3327	f	1	\N	\N
6309	PUERTO CHU	19	3322	f	1	\N	\N
6310	PUERTO DOCE	19	3327	f	1	\N	\N
6311	PUERTO ESPA	19	3326	f	1	\N	\N
6312	PUERTO GISELA	19	3326	f	1	\N	\N
6313	PUERTO HARDELASTE	19	3327	f	1	\N	\N
6314	PUERTO MENOCHIO	19	3326	f	1	\N	\N
6315	PUERTO NARANJITO	19	3326	f	1	\N	\N
6316	PUERTO SAN IGNACIO	19	3322	f	1	\N	\N
6317	PUERTO TABAY	19	3328	f	1	\N	\N
6318	PUERTO VIEJO	19	3322	f	1	\N	\N
6319	PUERTO YABEBIRI	19	3322	f	1	\N	\N
6320	ROCA CHICA	19	3324	f	1	\N	\N
6321	SAN IGNACIO	19	3322	f	1	\N	\N
6322	SANTO PIPO	19	3326	f	1	\N	\N
6323	BUENA VISTA	19	3357	f	1	\N	\N
6324	COLONIA CUMANDAY	19	3357	f	1	\N	\N
6325	COSTA PORTERA	19	3357	f	1	\N	\N
6326	FRANCES	19	3357	f	1	\N	\N
6327	GUERRERO	19	3357	f	1	\N	\N
6328	INVERNADA CHICA	19	3353	f	1	\N	\N
6329	INVERNADA GRANDE	19	3353	f	1	\N	\N
6330	ITACARUARE	19	3353	f	1	\N	\N
6331	KILOMETRO 26	19	3357	f	1	\N	\N
6332	KILOMETRO 78	19	3315	f	1	\N	\N
6333	LOS GALPONES	19	3353	f	1	\N	\N
6334	MACHADI	19	3353	f	1	\N	\N
6335	MOJON GRANDE	19	3315	f	1	\N	\N
6336	PICADA SAN JAVIER	19	3353	f	1	\N	\N
6337	PUERTO ROSARIO	19	3357	f	1	\N	\N
6338	PUERTO RUBEN	19	3357	f	1	\N	\N
6339	PUERTO SALTI	19	3357	f	1	\N	\N
6340	RINCON DE LOPEZ	19	3353	f	1	\N	\N
6341	RINCON DEL GUERRERO	19	3357	f	1	\N	\N
6342	SAN JAVIER	19	3357	f	1	\N	\N
6343	TRES ESQUINAS	19	3357	f	1	\N	\N
6344	BARRACON	19	3364	f	1	\N	\N
6345	CAMPANA	19	3361	f	1	\N	\N
6346	CRUCE CABALLERO	19	3364	f	1	\N	\N
6347	EL PARAISO	19	3351	f	1	\N	\N
6348	PIRAY MINI	19	3366	f	1	\N	\N
6349	SAN PEDRO	19	3364	f	1	\N	\N
6350	TOBUNAS	19	3364	f	1	\N	\N
6351	ARROYITO	5	3448	f	1	\N	\N
6352	BELLA VISTA	5	3432	f	1	\N	\N
6353	CARRIZAL NORTE	5	3433	f	1	\N	\N
6354	CEBOLLAS	5	3432	f	1	\N	\N
6355	COLONIA 3 DE ABRIL	5	3433	f	1	\N	\N
6356	COLONIA PROGRESO	5	3433	f	1	\N	\N
6357	DESMOCHADO	5	3441	f	1	\N	\N
6358	EL CARRIZAL	5	3432	f	1	\N	\N
6359	ISLA ALTA	5	3449	f	1	\N	\N
6360	PROGRESO	5	3432	f	1	\N	\N
6361	RAICES	5	3433	f	1	\N	\N
6362	VILLA ROLLET	5	3432	f	1	\N	\N
6363	YAGUA RINCON	5	3432	f	1	\N	\N
6364	ARERUNGUA	5	3481	f	1	\N	\N
6365	BERON DE ASTRADA	5	3481	f	1	\N	\N
6366	COLONIA BERON DE ASTRADA	5	3197	f	1	\N	\N
6367	MARTINEZ CUE	5	3481	f	1	\N	\N
6368	PASO POTRERO	5	3481	f	1	\N	\N
6369	TORO PICHAY	5	3481	f	1	\N	\N
6370	VALENCIA	5	3481	f	1	\N	\N
6371	YAHAPE	5	3412	f	1	\N	\N
6372	CORRIENTES	5	3400	f	1	\N	\N
6373	LAGUNA BRAVA	5	3401	f	1	\N	\N
6374	PARAJE EL CARMEN	5	3199	f	1	\N	\N
6375	RIACHUELO	5	3416	f	1	\N	\N
6376	RIACHUELO SUD	5	3416	f	1	\N	\N
6377	SAN CAYETANO	5	3401	f	1	\N	\N
6378	BAJO GUAZU	5	3421	f	1	\N	\N
6379	BATEL	5	3421	f	1	\N	\N
6380	CARAMBOLA	5	3423	f	1	\N	\N
6381	COLONIA DORA ELENA	5	3421	f	1	\N	\N
6382	COLONIA LA HABANA	5	3423	f	1	\N	\N
6383	COLONIA LUCERO	5	3421	f	1	\N	\N
6384	COLONIA SANTA ROSA	5	3421	f	1	\N	\N
6385	CONCEPCION	5	3423	f	1	\N	\N
6386	COSTA DEL BATEL	5	3423	f	1	\N	\N
6387	EL BUEN RETIRO	5	3423	f	1	\N	\N
6388	EL CARMEN	5	3485	f	1	\N	\N
6389	EL PORVENIR	5	3423	f	1	\N	\N
6390	SAN ANTONIO DEL CAIMAN	5	3485	f	1	\N	\N
6391	SANTA ROSA	5	3421	f	1	\N	\N
6392	TABAY	5	3421	f	1	\N	\N
6393	TALITA CUE	5	3423	f	1	\N	\N
6394	TARTAGUITO	5	3423	f	1	\N	\N
6395	TATACUA	5	3421	f	1	\N	\N
6396	TRES HERMANAS	5	3423	f	1	\N	\N
6397	VIRGEN MARIA	5	3423	f	1	\N	\N
6398	YAGUARU	5	3423	f	1	\N	\N
6399	LA CRIOLLA	5	3342	f	1	\N	\N
6400	ABALO	5	3466	f	1	\N	\N
6401	ABELI	5	3466	f	1	\N	\N
6402	ABO NEZU	5	3461	f	1	\N	\N
6403	AGUAY	5	3461	f	1	\N	\N
6404	ARROYO CASCO	5	3465	f	1	\N	\N
6405	ARROYO GARAY	5	3185	f	1	\N	\N
6406	ARROYO SECO	5	3641	f	1	\N	\N
6407	BAIBIENE	5	3466	f	1	\N	\N
6408	BASUALDO	5	3185	f	1	\N	\N
6409	CASUALIDAD	5	3461	f	1	\N	\N
6410	CAZADORES CORRENTINOS	5	3465	f	1	\N	\N
6411	COLONIA ACU	5	3460	f	1	\N	\N
6412	COLONIA BASUALDO	5	3185	f	1	\N	\N
6413	COLONIA CHIRCAL	5	3461	f	1	\N	\N
6414	COLONIA PAIRIRI	5	3185	f	1	\N	\N
6415	COSTA ARROYO GARAY	5	3185	f	1	\N	\N
6416	CURUZU CUATIA	5	3460	f	1	\N	\N
6417	EL CEIBO	5	3460	f	1	\N	\N
6418	EL CERRO	5	3461	f	1	\N	\N
6419	EL LOTO	5	3466	f	1	\N	\N
6420	EMILIO R CONI	5	3465	f	1	\N	\N
6421	ESPERANZA	5	3461	f	1	\N	\N
6422	ESPINILLO	5	3460	f	1	\N	\N
6423	ESTRELLA	5	3461	f	1	\N	\N
6424	IBAVIYU	5	3466	f	1	\N	\N
6425	KILOMETRO 405	5	3460	f	1	\N	\N
6426	LOBORY	5	3460	f	1	\N	\N
6427	MINUANES	5	3465	f	1	\N	\N
6428	PAGO LARGO	5	3465	f	1	\N	\N
6429	PARAJE PORTILLO	5	3185	f	1	\N	\N
6430	PEDRO DIAZ COLODRERO	5	3185	f	1	\N	\N
6431	PERUGORRIA	5	3461	f	1	\N	\N
6432	RINCON DE TUNAS	5	3185	f	1	\N	\N
6433	SAN JUAN	5	3466	f	1	\N	\N
6434	SARANDI	5	3460	f	1	\N	\N
6435	PASO TALA	5	3461	f	1	\N	\N
6436	TIERRA COLORADA	5	3460	f	1	\N	\N
6437	TUNITAS	5	3460	f	1	\N	\N
6438	VACA CUA	5	3460	f	1	\N	\N
6439	YAGUARY	5	3460	f	1	\N	\N
6440	ARROYO SOLIS	5	3401	f	1	\N	\N
6441	BARTOLOME MITRE	5	3418	f	1	\N	\N
6442	COSTA GRANDE	5	3425	f	1	\N	\N
6443	EL POLLO	5	3401	f	1	\N	\N
6444	EL SOMBRERO	5	3416	f	1	\N	\N
6445	EMPEDRADO	5	3418	f	1	\N	\N
6446	KILOMETRO 451	5	3418	f	1	\N	\N
6447	KILOMETRO 462	5	3418	f	1	\N	\N
6448	KILOMETRO 494	5	3416	f	1	\N	\N
6449	KILOMETRO 501	5	3416	f	1	\N	\N
6450	KILOMETRO 504	5	3416	f	1	\N	\N
6451	LOMAS DE EMPEDRADO	5	3418	f	1	\N	\N
6452	MANUEL DERQUI	5	3416	f	1	\N	\N
6453	VILLA SAN ISIDRO	5	3401	f	1	\N	\N
6454	ABRA GUAZU	5	3197	f	1	\N	\N
6455	ALEJANDRIA	5	3197	f	1	\N	\N
6456	ARROYO SARANDI	5	3194	f	1	\N	\N
6457	ARROYO SATURNO	5	3197	f	1	\N	\N
6458	ARROYO SORO	5	3194	f	1	\N	\N
6459	ARROYO VEGA	5	3196	f	1	\N	\N
6460	BORANZA	5	3197	f	1	\N	\N
6461	BUENA VISTA	5	3196	f	1	\N	\N
6462	CAMPO BORDON	5	3196	f	1	\N	\N
6463	CAMPO CAFFERATA	5	3196	f	1	\N	\N
6464	CAMPO DE CARLOS	5	3196	f	1	\N	\N
6465	CAMPO MORATO	5	3196	f	1	\N	\N
6466	CAMPO ROMERO	5	3196	f	1	\N	\N
6467	CAMPO SAN JACINTO	5	3196	f	1	\N	\N
6468	CHACRAS NORTE	5	3196	f	1	\N	\N
6469	CHACRAS SECCION EJIDO	5	3196	f	1	\N	\N
6470	CHACRAS SUD	5	3196	f	1	\N	\N
6471	CORONEL ABRAHAM SCHWEIZER	5	3197	f	1	\N	\N
6472	CU	5	3197	f	1	\N	\N
6473	EL COQUITO	5	3197	f	1	\N	\N
6474	EL PARQUE	5	3196	f	1	\N	\N
6475	EL PORVENIR	5	3197	f	1	\N	\N
6476	EL YAPU	5	3197	f	1	\N	\N
6477	ESQUINA	5	3196	f	1	\N	\N
6478	ESTERO GRANDE	5	3197	f	1	\N	\N
6479	ESTERO SAUCE	5	3197	f	1	\N	\N
6480	ESTERO YATAY	5	3197	f	1	\N	\N
6481	GUAYQUIRARO	5	3194	f	1	\N	\N
6482	INGA	5	3196	f	1	\N	\N
6483	JESUS MARIA	5	3196	f	1	\N	\N
6484	LA AMISTAD	5	3196	f	1	\N	\N
6485	LA CONCEPCION	5	3454	f	1	\N	\N
6486	LA EMILIA	5	3196	f	1	\N	\N
6487	LA FLORENCIA	5	3197	f	1	\N	\N
6488	LA ISABEL	5	3196	f	1	\N	\N
6489	LA MOROCHA	5	3196	f	1	\N	\N
6490	LA NENA	5	3197	f	1	\N	\N
6491	LA PALMERA	5	3197	f	1	\N	\N
6492	LAS CUCHILLAS	5	3463	f	1	\N	\N
6493	LIBERTAD	5	3196	f	1	\N	\N
6494	LIBERTADOR	5	3197	f	1	\N	\N
6495	LOS ALGARROBOS	5	3197	f	1	\N	\N
6496	LOS EUCALIPTOS	5	3197	f	1	\N	\N
6497	LOS FLOTADORES	5	3196	f	1	\N	\N
6498	LOS LAURELES	5	3199	f	1	\N	\N
6499	LOS MEDIOS	5	3197	f	1	\N	\N
6500	LOS PARAISOS	5	3197	f	1	\N	\N
6501	MALVINAS	5	3199	f	1	\N	\N
6502	MALVINAS CENTRO	5	3199	f	1	\N	\N
6503	OMBU SOLO	5	3196	f	1	\N	\N
6504	PARAJE POTON	5	3197	f	1	\N	\N
6505	PASO ALGARROBO	5	3197	f	1	\N	\N
6506	PASO CEJAS	5	3197	f	1	\N	\N
6507	PUEBLITO	5	3196	f	1	\N	\N
6508	RINCON DE SARANDY	5	3197	f	1	\N	\N
6509	SAN ANTONIO	5	3196	f	1	\N	\N
6510	SAN FERNANDO	5	3196	f	1	\N	\N
6511	SAN FRANCISCO	5	3196	f	1	\N	\N
6512	SAN GUSTAVO	5	3196	f	1	\N	\N
6513	SAN JACINTO	5	3196	f	1	\N	\N
6514	SAN JUAN	5	3196	f	1	\N	\N
6515	SAN LORENZO	5	3197	f	1	\N	\N
6516	SAN LUIS	5	3197	f	1	\N	\N
6517	SAN MARTIN	5	3197	f	1	\N	\N
6518	SAN ROQUE	5	3196	f	1	\N	\N
6519	SAN VICENTE	5	3196	f	1	\N	\N
6520	SANTA ANA	5	3197	f	1	\N	\N
6521	SANTA CECILIA	5	3196	f	1	\N	\N
6522	SANTA ISABEL	5	3197	f	1	\N	\N
6523	SANTA LIBRADA	5	3196	f	1	\N	\N
6524	SANTA RITA	5	3196	f	1	\N	\N
6525	SARANDI	5	3196	f	1	\N	\N
6526	TORO CHIPAY	5	3197	f	1	\N	\N
6527	TRES BOCAS	5	3194	f	1	\N	\N
6528	VILLA CRISTIA	5	3196	f	1	\N	\N
6529	ALTAMIRA	5	3344	f	1	\N	\N
6530	ALVEAR	5	3344	f	1	\N	\N
6531	ARROYO MENDEZ	5	3344	f	1	\N	\N
6532	BATAY	5	3344	f	1	\N	\N
6533	CAMBARA	5	3344	f	1	\N	\N
6534	CONCEPCION	5	3344	f	1	\N	\N
6535	CUAY CHICO	5	3344	f	1	\N	\N
6536	2 DE JULIO	5	3344	f	1	\N	\N
6537	EL PARAISO	5	3344	f	1	\N	\N
6538	ESFADAL	5	3344	f	1	\N	\N
6539	ESPINILLAR	5	3344	f	1	\N	\N
6540	FLORIDA	5	3344	f	1	\N	\N
6541	KILOMETRO 393	5	3344	f	1	\N	\N
6542	KILOMETRO 394	5	3344	f	1	\N	\N
6543	KILOMETRO 396	5	3344	f	1	\N	\N
6544	LA BLANQUEADA	5	3344	f	1	\N	\N
6545	LA CHIQUITA	5	3344	f	1	\N	\N
6546	LA ELSA	5	3344	f	1	\N	\N
6547	LA ELVA	5	3344	f	1	\N	\N
6548	MORICA	5	3344	f	1	\N	\N
6549	PALMITA	5	3344	f	1	\N	\N
6550	PANCHO CUE	5	3344	f	1	\N	\N
6551	PIRACU	5	3344	f	1	\N	\N
6552	PIRAYU	5	3344	f	1	\N	\N
6553	SAN CARLOS	5	3344	f	1	\N	\N
6554	SAN JOSE	5	3344	f	1	\N	\N
6555	SAN JUAN	5	3344	f	1	\N	\N
6556	SAN PEDRO	5	3344	f	1	\N	\N
6557	SANTA ANA	5	3344	f	1	\N	\N
6558	SANTA ISABEL	5	3344	f	1	\N	\N
6559	SANTA RITA	5	3344	f	1	\N	\N
6560	TAMBO NUEVO	5	3344	f	1	\N	\N
6561	TINGUI	5	3344	f	1	\N	\N
6562	TORRENT	5	3344	f	1	\N	\N
6563	TRES CAPONES	5	3344	f	1	\N	\N
6564	AGUAY	5	3407	f	1	\N	\N
6565	ALGARROBAL	5	3480	f	1	\N	\N
6566	ALGARROBALES	5	3407	f	1	\N	\N
6567	ALTAMORA PARADA	5	3407	f	1	\N	\N
6568	ANGOSTURA	5	3481	f	1	\N	\N
6569	AYALA CUE	5	3407	f	1	\N	\N
6570	BLANCO CUE	5	3480	f	1	\N	\N
6571	CAA CATI	5	3407	f	1	\N	\N
6572	CAPILLITA	5	3407	f	1	\N	\N
6573	CERRITO	5	3405	f	1	\N	\N
6574	COLONIA BRANCHI	5	3480	f	1	\N	\N
6575	COLONIA ROMERO	5	3481	f	1	\N	\N
6576	EL PALMAR	5	3481	f	1	\N	\N
6577	IBAHAY	5	3480	f	1	\N	\N
6578	ITA IBATE	5	3480	f	1	\N	\N
6579	LA LOMA	5	3480	f	1	\N	\N
6580	LOMAS DE VALLEJOS	5	3405	f	1	\N	\N
6581	NTRA SRA DEL ROS DE CAA CATI	5	3407	f	1	\N	\N
6582	PALMAR GRANDE	5	3405	f	1	\N	\N
6583	PARAJE BARRANQUITAS	5	3480	f	1	\N	\N
6584	PASO FLORENTIN	5	3407	f	1	\N	\N
6585	PUISOYE	5	3405	f	1	\N	\N
6586	ROMERO	5	3407	f	1	\N	\N
6587	SANTA ISABEL	5	3480	f	1	\N	\N
6588	TACUARACARENDY	5	3481	f	1	\N	\N
6589	TACUARAL	5	3405	f	1	\N	\N
6590	TALATY	5	3405	f	1	\N	\N
6591	TILITA	5	3480	f	1	\N	\N
6592	TOLATU	5	3405	f	1	\N	\N
6593	VERGARA	5	3405	f	1	\N	\N
6594	VERGARA LOMAS	5	3405	f	1	\N	\N
6595	ZAPALLAR	5	3405	f	1	\N	\N
6596	ALAMO	5	3450	f	1	\N	\N
6597	ARROYO CARANCHO	5	3450	f	1	\N	\N
6598	BALENGO	5	3450	f	1	\N	\N
6599	BA	5	3454	f	1	\N	\N
6600	BUENA ESPERANZA	5	3454	f	1	\N	\N
6601	BUENA VISTA	5	3454	f	1	\N	\N
6602	CAMPO ARAUJO	5	3450	f	1	\N	\N
6603	CAMPO ESCALADA	5	3450	f	1	\N	\N
6604	CASUALIDAD	5	3450	f	1	\N	\N
6605	COLONIA CAROLINA	5	3451	f	1	\N	\N
6606	GOYA	5	3450	f	1	\N	\N
6607	IFRAN	5	3453	f	1	\N	\N
6608	ISABEL VICTORIA	5	3453	f	1	\N	\N
6609	LUJAN	5	3450	f	1	\N	\N
6610	MARUCHAS	5	3451	f	1	\N	\N
6611	MORA	5	3451	f	1	\N	\N
6612	PAGO REDONDO	5	3451	f	1	\N	\N
6613	PASO RUBIO	5	3451	f	1	\N	\N
6614	PASO SAN JUAN	5	3454	f	1	\N	\N
6615	PASO SANTA ROSA	5	3450	f	1	\N	\N
6616	PUERTO GOYA	5	3451	f	1	\N	\N
6617	SAN ALEJO	5	3454	f	1	\N	\N
6618	SAN ISIDRO	5	3454	f	1	\N	\N
6619	SAN MANUEL	5	3454	f	1	\N	\N
6620	SAN MARCOS	5	3454	f	1	\N	\N
6621	SAN MARTIN	5	3450	f	1	\N	\N
6622	SANTILLAN	5	3450	f	1	\N	\N
6623	TRES BOCAS	5	3454	f	1	\N	\N
6624	ABRA	5	3414	f	1	\N	\N
6625	CURUZU	5	3414	f	1	\N	\N
6626	GUAYU	5	3412	f	1	\N	\N
6627	ISLA IBATE	5	3412	f	1	\N	\N
6628	ITATI	5	3414	f	1	\N	\N
6629	LA UNION	5	3414	f	1	\N	\N
6630	RAMADA PASO	5	3412	f	1	\N	\N
6631	TUYUTI	5	3412	f	1	\N	\N
6632	YACAREY	5	3412	f	1	\N	\N
6633	AGUAPEY	5	3306	f	1	\N	\N
6634	AGUARA CUA	5	3302	f	1	\N	\N
6635	APIPE GRANDE	5	3302	f	1	\N	\N
6636	BOQUERON	5	3302	f	1	\N	\N
6637	BUENA VISTA	5	3302	f	1	\N	\N
6638	CAA GARAY	5	3302	f	1	\N	\N
6639	COLONIA LIEBIGS	5	3358	f	1	\N	\N
6640	DOS HERMANOS	5	3358	f	1	\N	\N
6641	EL SOCORRO	5	3358	f	1	\N	\N
6642	ESTABLECIMIENTO LA MERCED	5	3358	f	1	\N	\N
6643	ISLA APIPE CHICO	5	3302	f	1	\N	\N
6644	ITUZAINGO	5	3302	f	1	\N	\N
6645	LA PUPII	5	3358	f	1	\N	\N
6646	OJO DE AGUA	5	3306	f	1	\N	\N
6647	OMBU	5	3302	f	1	\N	\N
6648	PLAYADITO	5	3358	f	1	\N	\N
6649	PORVENIR	5	3306	f	1	\N	\N
6650	PUERTO VALLE	5	3302	f	1	\N	\N
6651	RINCON ITAEMBE	5	3300	f	1	\N	\N
6652	SAN ANTONIO	5	3302	f	1	\N	\N
6653	SAN BORJITA	5	3300	f	1	\N	\N
6654	SAN CARLOS	5	3306	f	1	\N	\N
6655	SAN JOAQUIN	5	3302	f	1	\N	\N
6656	SANTA ROSA	5	3358	f	1	\N	\N
6657	SANTO TOMAS	5	3306	f	1	\N	\N
6658	VILLA OLIVARI	5	3486	f	1	\N	\N
6659	ALGARROBO	5	3441	f	1	\N	\N
6660	BARRIO VILLA CORDOBA	5	3440	f	1	\N	\N
6661	COLONIA CECILIO ECHEVERRIA	5	3440	f	1	\N	\N
6662	COLONIA GENERAL FERRE	5	3440	f	1	\N	\N
6663	COLONIA MENDEZ BAR	5	3443	f	1	\N	\N
6664	CRUZ DE LOS MILAGROS	5	3441	f	1	\N	\N
6665	GOBERNADOR JUAN E MARTINEZ	5	3445	f	1	\N	\N
6666	LA BOLSA	5	3443	f	1	\N	\N
6667	LAVALLE	5	3443	f	1	\N	\N
6668	QUINTA TERESA	5	3440	f	1	\N	\N
6669	RINCON DE SOTO	5	3443	f	1	\N	\N
6670	SALADERO SAN ANTONIO	5	3443	f	1	\N	\N
6671	SAN ANTONIO	5	3445	f	1	\N	\N
6672	SAN EUGENIO	5	3440	f	1	\N	\N
6673	SAN LUIS	5	3445	f	1	\N	\N
6674	SANTA LUCIA	5	3445	f	1	\N	\N
6675	VEDOYA	5	3445	f	1	\N	\N
6676	VILLA AQUINO	5	3440	f	1	\N	\N
6677	VILLA CORDOBA	5	3440	f	1	\N	\N
6678	YATAYTI CALLE	5	3445	f	1	\N	\N
6679	YATAY	5	3445	f	1	\N	\N
6680	ABRA	5	3427	f	1	\N	\N
6681	ARROYITO	5	3427	f	1	\N	\N
6682	BUENA VISTA	5	3427	f	1	\N	\N
6683	CAMPO CARDOZO	5	3427	f	1	\N	\N
6684	LOMA ALTA	5	3425	f	1	\N	\N
6685	MANANTIALES	5	3427	f	1	\N	\N
6686	MBURUCUYA	5	3427	f	1	\N	\N
6687	PASO AGUIRRE	5	3427	f	1	\N	\N
6688	SAN JUAN	5	3427	f	1	\N	\N
6689	SAN LORENZO	5	3427	f	1	\N	\N
6690	SANTA ANA	5	3427	f	1	\N	\N
6691	SANTA TERESA	5	3427	f	1	\N	\N
6692	TOROS CORA	5	3427	f	1	\N	\N
6693	VELOSO	5	3427	f	1	\N	\N
6694	ALEN CUE	5	3471	f	1	\N	\N
6695	ALFONSO LOMAS	5	3471	f	1	\N	\N
6696	ARBOL SOLO	5	3230	f	1	\N	\N
6697	BAYGORRIA	5	3230	f	1	\N	\N
6698	BOQUERON	5	3471	f	1	\N	\N
6699	CAAGUAZU	5	3472	f	1	\N	\N
6700	CAPITA MINI	5	3472	f	1	\N	\N
6701	CAPITAN JOAQUIN MADARIAGA	5	3465	f	1	\N	\N
6702	EL CERRITO	5	3472	f	1	\N	\N
6703	EL PILAR	5	3472	f	1	\N	\N
6704	EL REMANSO	5	3476	f	1	\N	\N
6705	FELIPE YOFRE	5	3472	f	1	\N	\N
6706	ITA CORA	5	3470	f	1	\N	\N
6707	ITA PUCU	5	3470	f	1	\N	\N
6708	ITATI RINCON	5	3470	f	1	\N	\N
6709	KILOMETRO 261	5	3476	f	1	\N	\N
6710	LA AGRIPINA	5	3476	f	1	\N	\N
6711	LA AURORA	5	3472	f	1	\N	\N
6712	LA BELERMINA	5	3470	f	1	\N	\N
6713	LA CARLOTA	5	3472	f	1	\N	\N
6714	LA HAYDEE	5	3230	f	1	\N	\N
6715	LAS ELINAS	5	3472	f	1	\N	\N
6716	LAS ROSAS	5	3472	f	1	\N	\N
6717	MARIANO I LOZA EST SOLARI	5	3476	f	1	\N	\N
6718	MERCEDES	5	3470	f	1	\N	\N
6719	PAY UBRE CHICO	5	3470	f	1	\N	\N
6720	RINCON DE YAGUARY	5	3460	f	1	\N	\N
6721	TACURAL MERCEDES	5	3471	f	1	\N	\N
6722	UGUAY	5	3471	f	1	\N	\N
6723	YUQUERI	5	3470	f	1	\N	\N
6724	ACU	5	3466	f	1	\N	\N
6725	ARROYO MANGANGA	5	3220	f	1	\N	\N
6726	ARROYO TIMBOY	5	3220	f	1	\N	\N
6727	ARROYO TOTORAS	5	3220	f	1	\N	\N
6728	BUEN RETIRO	5	3222	f	1	\N	\N
6729	CAMBA CUA	5	3222	f	1	\N	\N
6730	CASUARINA	5	3222	f	1	\N	\N
6731	CHACRAS 1A SECCION	5	3220	f	1	\N	\N
6732	CHACRAS 2A SECCION	5	3220	f	1	\N	\N
6733	CHACRAS 3A SECCION	5	3220	f	1	\N	\N
6734	CHACRAS 4A SECCION	5	3220	f	1	\N	\N
6735	CHIRCAL	5	3220	f	1	\N	\N
6736	COLONIA LIBERTAD	5	3224	f	1	\N	\N
6737	EL CEIBO	5	3220	f	1	\N	\N
6738	EL CHIRCAL	5	3220	f	1	\N	\N
6739	EL PORVENIR COLONIA LIBERTAD	5	3224	f	1	\N	\N
6740	ESTACION LIBERTAD	5	3224	f	1	\N	\N
6741	ESTE ARGENTINO	5	3220	f	1	\N	\N
6742	INDEPENDENCIA	5	3222	f	1	\N	\N
6743	JUAN PUJOL	5	3222	f	1	\N	\N
6744	KILOMETRO 104	5	3226	f	1	\N	\N
6745	KILOMETRO 134	5	3222	f	1	\N	\N
6746	KILOMETRO 148	5	3405	f	1	\N	\N
6747	KILOMETRO 161	5	3220	f	1	\N	\N
6748	KILOMETRO 167	5	3220	f	1	\N	\N
6749	KILOMETRO 173	5	3220	f	1	\N	\N
6750	KILOMETRO 182	5	3224	f	1	\N	\N
6751	LA FLOR	5	3222	f	1	\N	\N
6752	LA FLORIDA	5	3220	f	1	\N	\N
6753	LA PALMA	5	3224	f	1	\N	\N
6754	MIRA FLORES	5	3222	f	1	\N	\N
6755	MOCORETA	5	3226	f	1	\N	\N
6756	MONTE CASEROS	5	3220	f	1	\N	\N
6757	MOTA	5	3222	f	1	\N	\N
6758	PARADA LABOUGLE	5	3222	f	1	\N	\N
6759	PILINCHO	5	3222	f	1	\N	\N
6760	PUERTO JUAN DE DIOS	5	3226	f	1	\N	\N
6761	SAN ANDRES	5	3226	f	1	\N	\N
6762	SAN ANTONIO	5	3222	f	1	\N	\N
6763	SAN FERMIN	5	3222	f	1	\N	\N
6764	SAN FERNANDO	5	3222	f	1	\N	\N
6765	SAN GREGORIO	5	3226	f	1	\N	\N
6766	SAN JOSE EST LIBERTAD DP	5	3224	f	1	\N	\N
6767	SAN LUIS EST LIBERTAD DP	5	3224	f	1	\N	\N
6768	SAN MIGUEL ESTACION LIBERTAD	5	3224	f	1	\N	\N
6769	SAN SALVADOR	5	3222	f	1	\N	\N
6770	SANTA LEA	5	3224	f	1	\N	\N
6771	SANTA MAGDALENA	5	3222	f	1	\N	\N
6772	SANTA MARTA	5	3224	f	1	\N	\N
6773	SANTA RITA	5	3222	f	1	\N	\N
6774	SANTO DOMINGO	5	3222	f	1	\N	\N
6775	TACUABE	5	3222	f	1	\N	\N
6776	TALLERES	5	3220	f	1	\N	\N
6777	TIMBOY	5	3222	f	1	\N	\N
6778	VILLA LA FLORIDA	5	3220	f	1	\N	\N
6779	BONPLAND	5	3234	f	1	\N	\N
6780	EL PROGRESO	5	3230	f	1	\N	\N
6781	KILOMETRO 204	5	3232	f	1	\N	\N
6782	KILOMETRO 235	5	3234	f	1	\N	\N
6783	KILOMETRO 268	5	3230	f	1	\N	\N
6784	LA AMELIA	5	3230	f	1	\N	\N
6785	LA COLORADA	5	3230	f	1	\N	\N
6786	LA CONSTANCIA	5	3230	f	1	\N	\N
6787	LA ELENA	5	3230	f	1	\N	\N
6788	LA VERDE	5	3230	f	1	\N	\N
6789	LOS PINOS	5	3230	f	1	\N	\N
6790	MADARIAGA	5	3230	f	1	\N	\N
6791	MIRADOR	5	3230	f	1	\N	\N
6792	MIRUNGA	5	3231	f	1	\N	\N
6793	NUEVA ESPERANZA	5	3230	f	1	\N	\N
6794	NUEVA PALMIRA	5	3230	f	1	\N	\N
6795	OMBUCITO	5	3230	f	1	\N	\N
6796	PALMAR	5	3230	f	1	\N	\N
6797	PALMITA	5	3230	f	1	\N	\N
6798	PARADA PUCHETA	5	3232	f	1	\N	\N
6799	PASO DE LOS LIBRES	5	3230	f	1	\N	\N
6800	PASO LEDESMA	5	3234	f	1	\N	\N
6801	QUINTA SECCION OMBUCITO	5	3230	f	1	\N	\N
6802	QUIYATI	5	3230	f	1	\N	\N
6803	RECREO	5	3230	f	1	\N	\N
6804	REDUCCION	5	3230	f	1	\N	\N
6805	SAN ANTONIO	5	3234	f	1	\N	\N
6806	SAN CARLOS	5	3230	f	1	\N	\N
6807	SAN FELIPE	5	3230	f	1	\N	\N
6808	SAN FRANCISCO	5	3232	f	1	\N	\N
6809	SAN IGNACIO	5	3232	f	1	\N	\N
6810	SAN JOAQUIN	5	3230	f	1	\N	\N
6811	SAN JUAN	5	3230	f	1	\N	\N
6812	SAN PALADIO	5	3230	f	1	\N	\N
6813	SAN PEDRO	5	3230	f	1	\N	\N
6814	SAN ROQUITO	5	3471	f	1	\N	\N
6815	SAN SALVADOR	5	3471	f	1	\N	\N
6816	SANTA EMILIA	5	3232	f	1	\N	\N
6817	SANTA ISABEL	5	3230	f	1	\N	\N
6818	SANTA RITA PARADA PUCHETA	5	3232	f	1	\N	\N
6819	TAPEBICUA	5	3232	f	1	\N	\N
6820	TRES HOJAS	5	3230	f	1	\N	\N
6821	TRISTAN CHICO	5	3230	f	1	\N	\N
6822	YAPEYU	5	3232	f	1	\N	\N
6823	ARROYO AMBROSIO	5	3420	f	1	\N	\N
6824	CNIA OFICIAL JUAN BAUTISTA	5	3420	f	1	\N	\N
6825	ESTACION SALADAS	5	3428	f	1	\N	\N
6826	KILOMETRO 406	5	3420	f	1	\N	\N
6827	KILOMETRO 431	5	3428	f	1	\N	\N
6828	PAGO ALEGRE	5	3425	f	1	\N	\N
6829	PAGO DE LOS DESEOS	5	3425	f	1	\N	\N
6830	PINDONCITO	5	3420	f	1	\N	\N
6831	RINCON DE AMBROSIO	5	3416	f	1	\N	\N
6832	SALADAS	5	3420	f	1	\N	\N
6833	SAN LORENZO	5	3416	f	1	\N	\N
6834	ARROYO SAN JUAN	5	3409	f	1	\N	\N
6835	COLONIA M ABERASTURY	5	3409	f	1	\N	\N
6836	COSTA TOLEDO	5	3409	f	1	\N	\N
6837	EL PELON	5	3401	f	1	\N	\N
6838	MATILDE	5	3412	f	1	\N	\N
6839	PASO DE LA PATRIA	5	3409	f	1	\N	\N
6840	PUERTO ARAZA	5	3409	f	1	\N	\N
6841	SAN COSME	5	3412	f	1	\N	\N
6842	SANTA ANA	5	3401	f	1	\N	\N
6843	SANTA RITA	5	3412	f	1	\N	\N
6844	SANTO DOMINGO	5	3412	f	1	\N	\N
6845	SOCORRO	5	3412	f	1	\N	\N
6846	SOLEDAD	5	3412	f	1	\N	\N
6847	VILLAGA CUE	5	3412	f	1	\N	\N
6848	CERRUDO CUE	5	3403	f	1	\N	\N
6849	COSTA GRANDE	5	3403	f	1	\N	\N
6850	HERLITZKA	5	3403	f	1	\N	\N
6851	LOMAS DE AGUIRRE	5	3405	f	1	\N	\N
6852	LOMAS DE GONZALEZ	5	3403	f	1	\N	\N
6853	SAN LUIS DEL PALMAR	5	3403	f	1	\N	\N
6854	BUENA VISTA	5	3471	f	1	\N	\N
6855	COLONIA AROCENA INA	5	3231	f	1	\N	\N
6856	COLONIA CARLOS PELLEGRINI	5	3471	f	1	\N	\N
6857	GUAVIRAVI	5	3232	f	1	\N	\N
6858	LA CRUZ	5	3346	f	1	\N	\N
6859	LOS MANANTIALES	5	3230	f	1	\N	\N
6860	LOS TRES CERROS	5	3346	f	1	\N	\N
6861	SAN GABRIEL	5	3346	f	1	\N	\N
6862	SANTA ELISA	5	3230	f	1	\N	\N
6863	TRES CERROS	5	3346	f	1	\N	\N
6864	YAPEYU	5	3231	f	1	\N	\N
6865	YURUCUA	5	3346	f	1	\N	\N
6866	BARRANQUERAS	5	3480	f	1	\N	\N
6867	COLONIA CAIMAN	5	3485	f	1	\N	\N
6868	COLONIA SAN ANTONIO	5	3485	f	1	\N	\N
6869	INFANTE	5	3483	f	1	\N	\N
6870	LA ANGELA	5	3483	f	1	\N	\N
6871	LA PACHINA	5	3483	f	1	\N	\N
6872	LAPACHO	5	3483	f	1	\N	\N
6873	LOMAS SAN JUAN	5	3483	f	1	\N	\N
6874	LORETO	5	3483	f	1	\N	\N
6875		5	3483	f	1	\N	\N
6876	OMBU	5	3485	f	1	\N	\N
6877	PALMA SOLA	5	3485	f	1	\N	\N
6878	SAN MIGUEL	5	3485	f	1	\N	\N
6879	SAN NICOLAS	5	3485	f	1	\N	\N
6880	SAN SEBASTIAN	5	3483	f	1	\N	\N
6881	SANTA ISABEL	5	3485	f	1	\N	\N
6882	SILVERO CUE	5	3485	f	1	\N	\N
6883	TACUARAL	5	3485	f	1	\N	\N
6884	TACUAREMBO	5	3485	f	1	\N	\N
6885	TAPE RATI	5	3485	f	1	\N	\N
6886	TIMBO PASO	5	3483	f	1	\N	\N
6887	VERON CUE	5	3485	f	1	\N	\N
6888	YATAYTI POI	5	3485	f	1	\N	\N
6889	YATAYTI SATA	5	3485	f	1	\N	\N
6890	YTA PASO	5	3483	f	1	\N	\N
6891	YUQUERI	5	3483	f	1	\N	\N
6892	9 DE JULIO	5	3445	f	1	\N	\N
6893	ALAMO	5	3448	f	1	\N	\N
6894	ALGARROBAL	5	3445	f	1	\N	\N
6895	ARROYO GONZALEZ	5	3445	f	1	\N	\N
6896	ARROYO PAISO	5	3445	f	1	\N	\N
6897	BAJO GRANDE	5	3445	f	1	\N	\N
6898	BARRIO ALGARROBO	5	3445	f	1	\N	\N
6899	BOLICHE LATA	5	3449	f	1	\N	\N
6900	CAAYOBAY	5	3448	f	1	\N	\N
6901	CA	5	3448	f	1	\N	\N
6902	CARAYA	5	3448	f	1	\N	\N
6903	CERRITO	5	3445	f	1	\N	\N
6904	CHAVARRIA	5	3474	f	1	\N	\N
6905	COLONIA PANDO	5	3449	f	1	\N	\N
6906	ESTANCIA LAS SALINAS	5	3474	f	1	\N	\N
6907	KILOMETRO 374	5	3446	f	1	\N	\N
6908	KILOMETRO 387	5	3446	f	1	\N	\N
6909	LA LUISA	5	3446	f	1	\N	\N
6910	MANUEL FLORENCIO MANTILLA	5	3446	f	1	\N	\N
6911	NARANJITO	5	3448	f	1	\N	\N
6912	NUEVA ESPERANZA	5	3474	f	1	\N	\N
6913	OSCURO	5	3474	f	1	\N	\N
6914	PASO LUCERO	5	3423	f	1	\N	\N
6915	PEDRO R FERNANDEZ	5	3446	f	1	\N	\N
6916	PIEDRITA	5	3222	f	1	\N	\N
6917	SAN DIEGO	5	3446	f	1	\N	\N
6918	SAN PEDRO	5	3474	f	1	\N	\N
6919	SAN RAFAEL	5	3446	f	1	\N	\N
6920	SAN ROQUE	5	3448	f	1	\N	\N
6921	SAN SEBASTIAN	5	3448	f	1	\N	\N
6922	SANTA SINFOROSA	5	3446	f	1	\N	\N
6923	SANTIAGO ALCORTA	5	3446	f	1	\N	\N
6924	SANTO DOMINGO	5	3449	f	1	\N	\N
6925	SANTO TOMAS	5	3448	f	1	\N	\N
6926	TATACUA	5	3448	f	1	\N	\N
6927	TIMBO	5	3448	f	1	\N	\N
6928	URUGUAY	5	3474	f	1	\N	\N
6929	YACARE	5	3446	f	1	\N	\N
6930	YAZUCA	5	3448	f	1	\N	\N
6931	AGUAPEY	5	3342	f	1	\N	\N
6932	CAA GARAY GDOR VALENTIN	5	3342	f	1	\N	\N
6933	CAABY POY	5	3342	f	1	\N	\N
6934	CARABI POY	5	3342	f	1	\N	\N
6935	CASUALIDAD	5	3340	f	1	\N	\N
6936	CAU GARAY	5	3342	f	1	\N	\N
6937	CAZA PAVA	5	3342	f	1	\N	\N
6938	JOSE RAFAEL GOMEZ GARABI	5	3342	f	1	\N	\N
6939	COLONIA JOSE R GOMEZ	5	3340	f	1	\N	\N
6940	CORONEL DESIDERIO SOSA	5	3342	f	1	\N	\N
6941	CUAY GRANDE	5	3344	f	1	\N	\N
6942	EL CARMEN	5	3342	f	1	\N	\N
6943	GALARZA CUE	5	3340	f	1	\N	\N
6944	GARRUCHOS	5	3351	f	1	\N	\N
6945	GDOR ING V VIRASORO	5	3342	f	1	\N	\N
6946	GOMEZ CUE	5	3340	f	1	\N	\N
6947	IBERA	5	3342	f	1	\N	\N
6948	ISLA GRANDE	5	3342	f	1	\N	\N
6949	KILOMETRO 442	5	3340	f	1	\N	\N
6950	KILOMETRO 459	5	3340	f	1	\N	\N
6951	KILOMETRO 470	5	3342	f	1	\N	\N
6952	KILOMETRO 475	5	3342	f	1	\N	\N
6953	KILOMETRO 479	5	3342	f	1	\N	\N
6954	KILOMETRO 489	5	3342	f	1	\N	\N
6955	KILOMETRO 506	5	3342	f	1	\N	\N
6956	KILOMETRO 517	5	3342	f	1	\N	\N
6957	LAS RATAS	5	3342	f	1	\N	\N
6958	PUERTO HORMIGUERO	5	3340	f	1	\N	\N
6959	RINCON DE MERCEDES	5	3351	f	1	\N	\N
6960	SAN ALONSO	5	3342	f	1	\N	\N
6961	SAN JUSTO	5	3342	f	1	\N	\N
6962	SAN VICENTE	5	3342	f	1	\N	\N
6963	SANTO TOME	5	3340	f	1	\N	\N
6964	SOSA	5	3342	f	1	\N	\N
6965	TAREIRI	5	3342	f	1	\N	\N
6966	VUELTA DEL OMBU	5	3342	f	1	\N	\N
6967	CA	5	3463	f	1	\N	\N
6968	LINDA VISTA	5	3463	f	1	\N	\N
6969	LOS EUCALIPTOS	5	3463	f	1	\N	\N
6970	SAN LUIS	5	3463	f	1	\N	\N
6971	SAUCE	5	3463	f	1	\N	\N
6972	SERIANO CUE	5	3463	f	1	\N	\N
6973	AMBATO	3	4711	f	1	\N	\N
6974	CASA VIEJAS	3	4711	f	1	\N	\N
6975	CHAMORRO	3	4715	f	1	\N	\N
6976	CHAVARRIA	3	4715	f	1	\N	\N
6977	CHUCHUCARUANA	3	4711	f	1	\N	\N
6978	COLPES	3	4711	f	1	\N	\N
6979	EL ARBOL SOLO	3	4711	f	1	\N	\N
6980	EL ATOYAL	3	4715	f	1	\N	\N
6981	EL BISCOTE	3	4715	f	1	\N	\N
6982	EL BOLSON	3	4711	f	1	\N	\N
6983	EL CHORRO	3	4711	f	1	\N	\N
6984	EL NOGAL	3	4711	f	1	\N	\N
6985	EL PARQUE	3	4711	f	1	\N	\N
6986	EL PIE DE LA CUESTA	3	4711	f	1	\N	\N
6987	EL POLEAR	3	4711	f	1	\N	\N
6988	EL POTRERILLO	3	4711	f	1	\N	\N
6989	EL RODEO	3	4715	f	1	\N	\N
6990	EL RODEO GRANDE	3	4711	f	1	\N	\N
6991	EL TABIQUE	3	4711	f	1	\N	\N
6992	EL TALA	3	4715	f	1	\N	\N
6993	HUMAYA	3	4711	f	1	\N	\N
6994	ISLA LARGA	3	4711	f	1	\N	\N
6995	LA AGUADA	3	4711	f	1	\N	\N
6996	LA CA	3	4715	f	1	\N	\N
6997	LA PIEDRA	3	4715	f	1	\N	\N
6998	LA PUERTA	3	4711	f	1	\N	\N
6999	LAS AGUITAS	3	4715	f	1	\N	\N
7000	LAS BURRAS	3	4715	f	1	\N	\N
7001	LAS CHACRITAS	3	4711	f	1	\N	\N
7002	LAS CUCHILLAS	3	4715	f	1	\N	\N
7003	LAS JUNTAS	3	4715	f	1	\N	\N
7004	LAS LAJAS	3	4715	f	1	\N	\N
7005	LAS PAMPITAS	3	4711	f	1	\N	\N
7006	LAS PIEDRAS BLANCAS	3	4715	f	1	\N	\N
7007	LOS CASTILLOS	3	4711	f	1	\N	\N
7008	LOS GUINDOS	3	4711	f	1	\N	\N
7009	LOS LOROS	3	4715	f	1	\N	\N
7010	LOS MOLLES	3	4715	f	1	\N	\N
7011	LOS NARVAEZ	3	4711	f	1	\N	\N
7012	LOS NAVARROS	3	4711	f	1	\N	\N
7013	LOS PUESTOS	3	5319	f	1	\N	\N
7014	LOS TALAS	3	4711	f	1	\N	\N
7015	LOS VARELA	3	4711	f	1	\N	\N
7016	MOLLE QUEMADO	3	4715	f	1	\N	\N
7017	SINGUIL	3	4711	f	1	\N	\N
7018	VILLA QUINTIN AHUMADA	3	4715	f	1	\N	\N
7019	ACOSTILLA	3	4701	f	1	\N	\N
7020	AGUA DEL SIMBOL	3	5261	f	1	\N	\N
7021	AGUA LOS MATOS	3	5265	f	1	\N	\N
7022	ALTO DEL ROSARIO	3	5261	f	1	\N	\N
7023	AMANA	3	4701	f	1	\N	\N
7024	ANCASTI	3	4701	f	1	\N	\N
7025	ANQUINCILA	3	4701	f	1	\N	\N
7026	BREA	3	5265	f	1	\N	\N
7027	CABRERA	3	4701	f	1	\N	\N
7028	CALACIO	3	4701	f	1	\N	\N
7029	CALERA	3	4701	f	1	\N	\N
7030	CA	3	4701	f	1	\N	\N
7031	CA	3	4701	f	1	\N	\N
7032	CA	3	5265	f	1	\N	\N
7033	CANDELARIA	3	4701	f	1	\N	\N
7034	CASA ARMADA	3	4701	f	1	\N	\N
7035	CASA DE LA CUMBRE	3	5261	f	1	\N	\N
7036	CASA VIEJA	3	4701	f	1	\N	\N
7037	CHACRITAS	3	5265	f	1	\N	\N
7038	CONCEPCION	3	4701	f	1	\N	\N
7039	CORRAL DE PIEDRA	3	4701	f	1	\N	\N
7040	CORRAL VIEJO	3	4701	f	1	\N	\N
7041	CORRALITO	3	5265	f	1	\N	\N
7042	EL ARBOLITO	3	4701	f	1	\N	\N
7043	EL ARENAL	3	5261	f	1	\N	\N
7044	EL BARREAL	3	4701	f	1	\N	\N
7045	EL CERCADO	3	4701	f	1	\N	\N
7046	EL CEVILARCITO	3	4701	f	1	\N	\N
7047	EL CHA	3	4701	f	1	\N	\N
7048	EL CHORRO	3	4701	f	1	\N	\N
7049	EL MOJON	3	4701	f	1	\N	\N
7050	EL MOLLAR	3	4701	f	1	\N	\N
7051	EL POTRERO DE LOS CORDOBA	3	4701	f	1	\N	\N
7052	EL POZO	3	4701	f	1	\N	\N
7053	EL QUEBRACHAL	3	5261	f	1	\N	\N
7054	EL SALTITO	3	5261	f	1	\N	\N
7055	EL SAUCE	3	4701	f	1	\N	\N
7056	EL SAUCE IPIZCA	3	4701	f	1	\N	\N
7057	EL TOTORAL	3	4701	f	1	\N	\N
7058	EL VALLECITO	3	4701	f	1	\N	\N
7059	EL ZAPALLAR	3	4701	f	1	\N	\N
7060	ESTANCIA	3	5265	f	1	\N	\N
7061	ESTANCIA VIEJA	3	4701	f	1	\N	\N
7062	GUANACO	3	4701	f	1	\N	\N
7063	HIGUERA DEL ALUMBRE	3	4701	f	1	\N	\N
7064	IPIZCA	3	4701	f	1	\N	\N
7065	LA AGUADITA	3	4701	f	1	\N	\N
7066	LA BARROSA	3	4701	f	1	\N	\N
7067	LA BEBIDA	3	4701	f	1	\N	\N
7068	LA ESTANCIA	3	4701	f	1	\N	\N
7069	LA ESTANCITA	3	4701	f	1	\N	\N
7070	LA FALDA	3	4701	f	1	\N	\N
7071	LA HIGUERITA	3	4701	f	1	\N	\N
7072	LA HUERTA	3	5261	f	1	\N	\N
7073	LA MESADA	3	4701	f	1	\N	\N
7074	LA PE	3	5261	f	1	\N	\N
7075	LA TIGRA	3	5261	f	1	\N	\N
7076	LAS BARRANCAS	3	4701	f	1	\N	\N
7077	LAS BARRANCAS CASA ARMADA	3	4701	f	1	\N	\N
7078	LAS CHACRAS	3	4701	f	1	\N	\N
7079	LAS CUCHILLAS	3	5261	f	1	\N	\N
7080	LAS CUCHILLAS DEL AYBAL	3	5265	f	1	\N	\N
7081	LAS TAPIAS	3	4701	f	1	\N	\N
7082	LAS TUNAS	3	4701	f	1	\N	\N
7083	LOMA SOLA	3	4701	f	1	\N	\N
7084	LOS BULACIO	3	4701	f	1	\N	\N
7085	LOS HUAYCOS	3	4701	f	1	\N	\N
7086	LOS MOGOTES	3	5261	f	1	\N	\N
7087	LOS MOLLES	3	5261	f	1	\N	\N
7088	LOS MORTEROS	3	4701	f	1	\N	\N
7089	LOS PIQUILLINES	3	4701	f	1	\N	\N
7090	MAJADA	3	5265	f	1	\N	\N
7091	NAVAGUIN	3	5261	f	1	\N	\N
7092	OJO DE AGUA	3	4701	f	1	\N	\N
7093	PE	3	4701	f	1	\N	\N
7094	POTRERO	3	4701	f	1	\N	\N
7095	QUEBRACHO	3	4701	f	1	\N	\N
7096	RIO LOS MOLINOS	3	4701	f	1	\N	\N
7097	SAN ANTONIO	3	4701	f	1	\N	\N
7098	SAN JOSE	3	4701	f	1	\N	\N
7099	SAN MARTIN	3	4234	f	1	\N	\N
7100	SANTA GERTRUDIS	3	4701	f	1	\N	\N
7101	SAUCE DE LOS CEJAS	3	5265	f	1	\N	\N
7102	SAUCE HUACHO	3	4701	f	1	\N	\N
7103	TACANA	3	4701	f	1	\N	\N
7104	TACO DE ABAJO	3	4701	f	1	\N	\N
7105	TOTORAL	3	4701	f	1	\N	\N
7106	YERBA BUENA	3	5265	f	1	\N	\N
7107	ACONQUIJA	3	4743	f	1	\N	\N
7108	AGUA DE LAS PALOMAS	3	4741	f	1	\N	\N
7109	AGUA VERDE	3	4740	f	1	\N	\N
7110	ALTO DE LA JUNTA	3	4743	f	1	\N	\N
7111	LA ALUMBRERA	3	4743	f	1	\N	\N
7112	AMANAO	3	4741	f	1	\N	\N
7113	ANDALGALA	3	4740	f	1	\N	\N
7114	ASERRADERO EL PILCIO	3	4740	f	1	\N	\N
7115	BUENA VISTA	3	4743	f	1	\N	\N
7116	CARAPUNCO	3	4741	f	1	\N	\N
7117	CASA DE PIEDRA	3	4741	f	1	\N	\N
7118	CHA	3	4751	f	1	\N	\N
7119	CHAQUIAGO	3	4741	f	1	\N	\N
7120	CHILCA	3	4740	f	1	\N	\N
7121	CHOYA	3	4741	f	1	\N	\N
7122	CONDOR HUASI	3	4711	f	1	\N	\N
7123	DISTRITO ESPINILLO	3	4740	f	1	\N	\N
7124	EL ALAMITO	3	4743	f	1	\N	\N
7125	EL ARBOLITO	3	4743	f	1	\N	\N
7126	EL CARRIZAL	3	4741	f	1	\N	\N
7127	EL COLEGIO	3	4740	f	1	\N	\N
7128	EL ESPINILLO	3	4743	f	1	\N	\N
7129	EL LINDERO	3	4740	f	1	\N	\N
7130	EL MOLLE	3	4740	f	1	\N	\N
7131	EL PUCARA	3	4711	f	1	\N	\N
7132	EL SUNCHO	3	4743	f	1	\N	\N
7133	EL ZAPALLAR	3	4741	f	1	\N	\N
7134	HUACO	3	4741	f	1	\N	\N
7135	HUASCHASCHI	3	4740	f	1	\N	\N
7136	HUASAN	3	4740	f	1	\N	\N
7137	LA AGUADA	3	4740	f	1	\N	\N
7138	LA BANDA	3	4740	f	1	\N	\N
7139	LA HOYADA	3	4139	f	1	\N	\N
7140	LA LAGUNA	3	4741	f	1	\N	\N
7141	LAS ESTANCIAS	3	4743	f	1	\N	\N
7142	LAS PAMPITAS	3	4743	f	1	\N	\N
7143	LOS RASTROJOS	3	4701	f	1	\N	\N
7144	MALLI 1	3	4740	f	1	\N	\N
7145	MALLI 2	3	4740	f	1	\N	\N
7146	MOLLECITO	3	5319	f	1	\N	\N
7147	PILCIAO	3	4740	f	1	\N	\N
7148	EL POTRERO	3	4743	f	1	\N	\N
7149	RODEO GRANDE	3	4740	f	1	\N	\N
7150	VILLA CORONEL ARROYO	3	4741	f	1	\N	\N
7151	MINA INCA HUASI	3	4705	f	1	\N	\N
7152	ANTOFAGASTA DE LA SIERRA	3	4705	f	1	\N	\N
7153	AGUA COLORADA	3	4750	f	1	\N	\N
7154	AGUA DE DIONISIO	3	4751	f	1	\N	\N
7155	AGUAS CALIENTES	3	4751	f	1	\N	\N
7156	ALTO EL BOLSON	3	4751	f	1	\N	\N
7157	AMPUJACO	3	4750	f	1	\N	\N
7158	ASAMPAY	3	4751	f	1	\N	\N
7159	BARRANCA LARGA	3	4751	f	1	\N	\N
7160	BELEN	3	4750	f	1	\N	\N
7161	CACHIJAN	3	4751	f	1	\N	\N
7162	CARRIZAL	3	4751	f	1	\N	\N
7163	CARRIZAL DE ABAJO	3	4751	f	1	\N	\N
7164	CARRIZAL DE LA COSTA	3	4751	f	1	\N	\N
7165	CONDOR HUASI DE BELEN	3	4751	f	1	\N	\N
7166	CORRAL QUEMADO	3	4751	f	1	\N	\N
7167	CORRALITO	3	4753	f	1	\N	\N
7168	COTAGUA	3	4751	f	1	\N	\N
7169	CULAMPAJA	3	4751	f	1	\N	\N
7170	DURAZNO	3	4753	f	1	\N	\N
7171	EL CAJON	3	4751	f	1	\N	\N
7172	EL CAMPILLO	3	4751	f	1	\N	\N
7173	EL CARRIZAL	3	4751	f	1	\N	\N
7174	EL DURAZNO	3	4751	f	1	\N	\N
7175	EL EJE	3	4751	f	1	\N	\N
7176	EL MEDIO	3	4750	f	1	\N	\N
7177	EL MOLINO	3	4750	f	1	\N	\N
7178	EL PORTEZUELO	3	4750	f	1	\N	\N
7179	EL TIO	3	4751	f	1	\N	\N
7180	EL TOLAR	3	4751	f	1	\N	\N
7181	FARALLON NEGRO	3	4751	f	1	\N	\N
7182	HUACO	3	4750	f	1	\N	\N
7183	HUALFIN	3	4751	f	1	\N	\N
7184	HUASAYACO	3	4751	f	1	\N	\N
7185	HUASI CIENAGA	3	4751	f	1	\N	\N
7186	JACIPUNCO	3	4751	f	1	\N	\N
7187	LA AGUADA	3	4751	f	1	\N	\N
7188	LA BANDA	3	4750	f	1	\N	\N
7189	LA CA	3	4751	f	1	\N	\N
7190	LA CAPELLANIA	3	4751	f	1	\N	\N
7191	LA CIENAGA	3	4751	f	1	\N	\N
7192	LA COSTA	3	4750	f	1	\N	\N
7193	LA CUESTA	3	4751	f	1	\N	\N
7194	LA ESTANCIA	3	4751	f	1	\N	\N
7195	LA PUERTA DE SAN JOSE	3	4751	f	1	\N	\N
7196	LA PUNTILLA	3	4750	f	1	\N	\N
7197	LA QUEBRADA	3	4751	f	1	\N	\N
7198	LA RAMADA	3	4753	f	1	\N	\N
7199	LA TOMA	3	4751	f	1	\N	\N
7200	LA VI	3	4751	f	1	\N	\N
7201	LAGUNA BLANCA	3	4751	f	1	\N	\N
7202	LAGUNA COLORADA	3	4751	f	1	\N	\N
7203	LAS BAYAS	3	4753	f	1	\N	\N
7204	LAS CUEVAS	3	4751	f	1	\N	\N
7205	LAS JUNTAS	3	4751	f	1	\N	\N
7206	LAS MANZAS	3	4751	f	1	\N	\N
7207	LOCONTE	3	4751	f	1	\N	\N
7208	LONDRES	3	4753	f	1	\N	\N
7209	LONDRES ESTE	3	4750	f	1	\N	\N
7210	LONDRES OESTE	3	4753	f	1	\N	\N
7211	LOS COLORADOS	3	4753	f	1	\N	\N
7212	LOS MORTERITOS	3	4711	f	1	\N	\N
7213	LOS NACIMIENTOS	3	4751	f	1	\N	\N
7214	LOS POZUELOS	3	4751	f	1	\N	\N
7215	MINAS AGUA TAPADA	3	4751	f	1	\N	\N
7216	NACIMIENTOS DE ARRIBA	3	4751	f	1	\N	\N
7217	NACIMIENTOS DE SAN ANTONIO	3	4751	f	1	\N	\N
7218	NACIMIENTOS DEL BOLSON	3	4751	f	1	\N	\N
7219	PAPA CHACRA	3	4751	f	1	\N	\N
7220	PIEDRA LARGA	3	4753	f	1	\N	\N
7221	POZO DE PIEDRA	3	4751	f	1	\N	\N
7222	RODEO GERVAN	3	4751	f	1	\N	\N
7223	SAN FERNANDO	3	4751	f	1	\N	\N
7224	TALAMAYO	3	4750	f	1	\N	\N
7225	VILLA VIL	3	4751	f	1	\N	\N
7226	VICU	3	4751	f	1	\N	\N
7227	ADOLFO E CARRANZA	3	5263	f	1	\N	\N
7228	BALDE LA PUNTA	3	5263	f	1	\N	\N
7229	BALDE NUEVO	3	5263	f	1	\N	\N
7230	BUENA VISTA	3	5263	f	1	\N	\N
7231	CAPAYAN	3	4726	f	1	\N	\N
7232	CERRILLOS	3	4139	f	1	\N	\N
7233	LOS CHA	3	4726	f	1	\N	\N
7234	CHUMBICHA	3	4728	f	1	\N	\N
7235	COLONIA DEL VALLE	3	4726	f	1	\N	\N
7236	COLONIA NUEVA CONETA	3	4724	f	1	\N	\N
7237	CONCEPCION	3	4726	f	1	\N	\N
7238	CONETA	3	4724	f	1	\N	\N
7239	EL BA	3	4724	f	1	\N	\N
7240	EL CARRIZAL	3	4726	f	1	\N	\N
7241	EL MILAGRO	3	4726	f	1	\N	\N
7242	HUILLAPIMA	3	4726	f	1	\N	\N
7243	KILOMETRO 128	3	4728	f	1	\N	\N
7244	KILOMETRO 99	3	5263	f	1	\N	\N
7245	LA CA	3	4726	f	1	\N	\N
7246	LA HORQUETA	3	5263	f	1	\N	\N
7247	LA PARAGUAYA	3	4724	f	1	\N	\N
7248	LAMPASILLO	3	4726	f	1	\N	\N
7249	LAS PALMAS	3	4726	f	1	\N	\N
7250	LOS ANGELES	3	4724	f	1	\N	\N
7251	LOS BAZAN	3	4724	f	1	\N	\N
7252	LOS PINOS	3	4724	f	1	\N	\N
7253	LOS PUESTOS	3	4724	f	1	\N	\N
7254	MIRAFLORES	3	4724	f	1	\N	\N
7255	SAN GERONIMO	3	4728	f	1	\N	\N
7256	SAN LORENZO	3	4724	f	1	\N	\N
7257	SAN MARTIN	3	5263	f	1	\N	\N
7258	SAN PABLO	3	4726	f	1	\N	\N
7259	SAN PEDRO CAPAYAN	3	4726	f	1	\N	\N
7260	SISIGUASI	3	4724	f	1	\N	\N
7261	TELARITOS	3	5263	f	1	\N	\N
7262	TRAMPASACHA	3	4728	f	1	\N	\N
7263	BANDA VARELA	3	4700	f	1	\N	\N
7264	SAN FDO DEL VALLE DE CATAMARCA	3	4700	f	1	\N	\N
7265	CHACABUCO	3	4700	f	1	\N	\N
7266	EL TALA	3	4700	f	1	\N	\N
7267	LA AGUADA	3	4700	f	1	\N	\N
7268	LA BREA	3	4700	f	1	\N	\N
7269	LA CALERA	3	4700	f	1	\N	\N
7270	LA CHACARITA	3	4700	f	1	\N	\N
7271	LA CHACARITA DE LOS PADRES	3	4700	f	1	\N	\N
7272	LAS VARITAS	3	4700	f	1	\N	\N
7273	LAZARETO	3	4700	f	1	\N	\N
7274	LOMA CORTADA	3	4700	f	1	\N	\N
7275	RIO DEL TALA	3	4700	f	1	\N	\N
7276	VILLA CUBAS	3	4700	f	1	\N	\N
7277	VILLA PARQUE CHACABUCO	3	4700	f	1	\N	\N
7278	LA TERCENA	3	4707	f	1	\N	\N
7279	ACHALCO	3	4234	f	1	\N	\N
7280	ALBIGASTA	3	4231	f	1	\N	\N
7281	AYAPASO	3	4234	f	1	\N	\N
7282	BARRANQUITAS	3	4235	f	1	\N	\N
7283	BEBIDA	3	4235	f	1	\N	\N
7284	BELLA VISTA	3	4235	f	1	\N	\N
7285	BREA CHIMPANA	3	4230	f	1	\N	\N
7286	CHA	3	4234	f	1	\N	\N
7287	EL ALTO	3	4235	f	1	\N	\N
7288	EL RODEITO	3	4235	f	1	\N	\N
7289	EL ROSARIO	3	4235	f	1	\N	\N
7290	EL SIMBOL	3	4234	f	1	\N	\N
7291	EL VALLECITO	3	4235	f	1	\N	\N
7292	ESTANZUELA	3	4235	f	1	\N	\N
7293	GUAYAMBA	3	4235	f	1	\N	\N
7294	ICHIPUCA	3	4234	f	1	\N	\N
7295	ILOGA	3	4235	f	1	\N	\N
7296	INACILLO	3	4235	f	1	\N	\N
7297	INFANZON	3	4235	f	1	\N	\N
7298	KILOMETRO 1093	3	4234	f	1	\N	\N
7299	LA CALERA	3	4234	f	1	\N	\N
7300	LA CALERA DEL SAUCE	3	4235	f	1	\N	\N
7301	LA ESTANCIA	3	4235	f	1	\N	\N
7302	LA ESTANZUELA	3	4235	f	1	\N	\N
7303	LA HUERTA	3	4235	f	1	\N	\N
7304	LA QUEBRADA	3	4234	f	1	\N	\N
7305	LAS JUSTAS	3	4235	f	1	\N	\N
7306	LAS LOMITAS	3	4234	f	1	\N	\N
7307	LAS TAPIAS	3	4235	f	1	\N	\N
7308	LAS TRANCAS	3	4235	f	1	\N	\N
7309	LAS TRILLAS	3	4235	f	1	\N	\N
7310	LINDERO	3	4235	f	1	\N	\N
7311	LOS CISTERNAS	3	4701	f	1	\N	\N
7312	LOS MORTEROS	3	4234	f	1	\N	\N
7313	LOS ORTICES	3	4235	f	1	\N	\N
7314	LOS PEDRAZAS	3	4235	f	1	\N	\N
7315	MINA DAL	3	4235	f	1	\N	\N
7316	NOGALITO	3	4235	f	1	\N	\N
7317	ORELLANO	3	4235	f	1	\N	\N
7318	OYOLA	3	4235	f	1	\N	\N
7319	POZO GRANDE	3	4234	f	1	\N	\N
7320	PUEBLITO	3	4235	f	1	\N	\N
7321	PUESTO LOS GOMEZ	3	4235	f	1	\N	\N
7322	RIO DE AVILA	3	4235	f	1	\N	\N
7323	RIO DE LA PLATA	3	4235	f	1	\N	\N
7324	SAN JERONIMO	3	4235	f	1	\N	\N
7325	SAN VICENTE	3	4235	f	1	\N	\N
7326	SAUCE HUACHO	3	4235	f	1	\N	\N
7327	SOLEDAD	3	4701	f	1	\N	\N
7328	SUCUMA	3	4235	f	1	\N	\N
7329	SURUIPIANA	3	4235	f	1	\N	\N
7330	EL TACO	3	4701	f	1	\N	\N
7331	TALEGA	3	4235	f	1	\N	\N
7332	TAPSO	3	4234	f	1	\N	\N
7333	TINTIGASTA	3	4235	f	1	\N	\N
7334	VILISMAN	3	4235	f	1	\N	\N
7335	EL SALADILLO	3	5261	f	1	\N	\N
7336	COLLAGASTA	3	4711	f	1	\N	\N
7337	EL DESMONTE	3	4707	f	1	\N	\N
7338	LA CARRERA	3	4711	f	1	\N	\N
7339	LA FALDA DE SAN ANTONIO	3	4707	f	1	\N	\N
7340	OCHO VADOS	3	4713	f	1	\N	\N
7341	SAN JOSE DE PIEDRA BLANCA	3	4709	f	1	\N	\N
7342	POMANCILLO	3	4711	f	1	\N	\N
7343	SAN ANTONIO DE P BLANCA	3	4707	f	1	\N	\N
7344	SAN ANTONIO FRAY M ESQUIU	3	4707	f	1	\N	\N
7345	SIERRA BRAVA	3	4711	f	1	\N	\N
7346	VILLA LAS PIRQUITAS	3	4713	f	1	\N	\N
7347	ALBIGASTA	3	4235	f	1	\N	\N
7348	ALTO BELLO	3	5261	f	1	\N	\N
7349	ANCASTILLO	3	4231	f	1	\N	\N
7350	ANGELINA	3	5264	f	1	\N	\N
7351	ANJULI	3	4231	f	1	\N	\N
7352	BA	3	5261	f	1	\N	\N
7353	BAVIANO	3	5265	f	1	\N	\N
7354	CABALLA	3	5261	f	1	\N	\N
7355	CA	3	5264	f	1	\N	\N
7356	CERRILLADA	3	5264	f	1	\N	\N
7357	CHA	3	5264	f	1	\N	\N
7358	CHICHAGASTA	3	5266	f	1	\N	\N
7359	CORRALITOS	3	4230	f	1	\N	\N
7360	CORTADERAS	3	5261	f	1	\N	\N
7361	DIVISADERO	3	5260	f	1	\N	\N
7362	EL ABRA	3	5261	f	1	\N	\N
7363	EL AYBAL	3	5261	f	1	\N	\N
7364	EL BA	3	5261	f	1	\N	\N
7365	EL BARREAL	3	5260	f	1	\N	\N
7366	EL BARRIAL	3	5261	f	1	\N	\N
7367	EL BARRIALITO	3	4231	f	1	\N	\N
7368	EL BELLO	3	5260	f	1	\N	\N
7369	EL CACHO	3	5261	f	1	\N	\N
7370	EL CENTENARIO	3	4231	f	1	\N	\N
7371	EL CERCADO	3	5260	f	1	\N	\N
7372	EL CERRITO	3	5261	f	1	\N	\N
7373	EL CHA	3	5261	f	1	\N	\N
7374	EL CIENAGO	3	5261	f	1	\N	\N
7375	EL GACHO	3	5261	f	1	\N	\N
7376	EL LINDERO	3	5260	f	1	\N	\N
7377	EL MILAGRO	3	5261	f	1	\N	\N
7378	EL MISTOLITO	3	5261	f	1	\N	\N
7379	EL MORENO	3	5261	f	1	\N	\N
7380	EL POLEAR	3	5261	f	1	\N	\N
7381	EL PORTEZUELO	3	5261	f	1	\N	\N
7382	EL POTRERO	3	5261	f	1	\N	\N
7383	EL PUESTITO	3	5261	f	1	\N	\N
7384	EL PUESTO	3	5261	f	1	\N	\N
7385	EL QUIMILO	3	5263	f	1	\N	\N
7386	EL RETIRO	3	5264	f	1	\N	\N
7387	EL ROSARIO	3	5264	f	1	\N	\N
7388	EL SUNCHO	3	5261	f	1	\N	\N
7389	EL TALA	3	5264	f	1	\N	\N
7390	EL VALLE	3	5261	f	1	\N	\N
7391	EL VALLECITO	3	4230	f	1	\N	\N
7392	EMPALME SAN CARLOS	3	5260	f	1	\N	\N
7393	ENSENADA	3	5266	f	1	\N	\N
7394	ESQUIU	3	5261	f	1	\N	\N
7395	GARAY	3	5261	f	1	\N	\N
7396	GARZON	3	4231	f	1	\N	\N
7397	ICA	3	5265	f	1	\N	\N
7398	JESUS MARIA	3	5264	f	1	\N	\N
7399	KILOMETRO 1008	3	5264	f	1	\N	\N
7400	KILOMETRO 1017	3	5264	f	1	\N	\N
7401	KILOMETRO 38	3	5261	f	1	\N	\N
7402	KILOMETRO 955	3	5260	f	1	\N	\N
7403	KILOMETRO 969	3	5260	f	1	\N	\N
7404	KILOMETRO 997	3	5260	f	1	\N	\N
7405	LA AGUADA	3	5261	f	1	\N	\N
7406	LA ANTIGUA	3	5261	f	1	\N	\N
7407	LA BARROSA	3	5265	f	1	\N	\N
7408	LA BREA	3	5260	f	1	\N	\N
7409	LA BUENA ESTRELLA	3	5260	f	1	\N	\N
7410	LA CA	3	5261	f	1	\N	\N
7411	LA COLONIA	3	5261	f	1	\N	\N
7412	LA DORADA	3	5261	f	1	\N	\N
7413	LA FALDA	3	5265	f	1	\N	\N
7414	LA FLORIDA	3	5261	f	1	\N	\N
7415	LA GRANJA	3	5264	f	1	\N	\N
7416	LA GUARDIA	3	5263	f	1	\N	\N
7417	LA ISLA	3	5264	f	1	\N	\N
7418	LA MONTOSA	3	5261	f	1	\N	\N
7419	LA PARADA	3	5265	f	1	\N	\N
7420	LA PE	3	5261	f	1	\N	\N
7421	LA QUINTA	3	5261	f	1	\N	\N
7422	LA RENOVACION	3	4231	f	1	\N	\N
7423	LA VALENTINA	3	5261	f	1	\N	\N
7424	LA ZANJA	3	5261	f	1	\N	\N
7425	LAS CORTADERAS	3	5261	f	1	\N	\N
7426	LAS FLORES	3	5261	f	1	\N	\N
7427	LAS IGUANAS	3	4231	f	1	\N	\N
7428	LAS LOMITAS	3	5261	f	1	\N	\N
7429	LAS PALMITAS	3	4231	f	1	\N	\N
7430	LAS PALOMAS	3	5261	f	1	\N	\N
7431	LAS PE	3	5263	f	1	\N	\N
7432	LAS TEJAS	3	4231	f	1	\N	\N
7433	LAS TOSCAS	3	5265	f	1	\N	\N
7434	LOS ALAMOS	3	4235	f	1	\N	\N
7435	LOS CADILLOS	3	5261	f	1	\N	\N
7436	LOS CORDOBESES	3	4231	f	1	\N	\N
7437	LOS CORRALES	3	4235	f	1	\N	\N
7438	LOS NOGALES	3	4235	f	1	\N	\N
7439	LOS POCITOS	3	5261	f	1	\N	\N
7440	MARIA DORA	3	5264	f	1	\N	\N
7441	MARIA ELENA	3	5261	f	1	\N	\N
7442	MOTEGASTA	3	5261	f	1	\N	\N
7443	OLTA	3	5261	f	1	\N	\N
7444	PALO CRUZ	3	5261	f	1	\N	\N
7445	PALO PARADO	3	4231	f	1	\N	\N
7446	PARADA KILOMETRO 62	3	5263	f	1	\N	\N
7447	PORTILLO CHICO	3	5261	f	1	\N	\N
7448	POZANCONES	3	5260	f	1	\N	\N
7449	POZOS CAVADOS	3	5266	f	1	\N	\N
7450	PUESTO DE FADEL O DE LOBO	3	5260	f	1	\N	\N
7451	PUESTO DE LOS MORALES	3	4231	f	1	\N	\N
7452	PUESTO DE VERA	3	5265	f	1	\N	\N
7453	PUESTO SABATTE	3	5261	f	1	\N	\N
7454	QUIROS	3	5266	f	1	\N	\N
7455	RAMBLONES	3	5261	f	1	\N	\N
7456	RECREO	3	5260	f	1	\N	\N
7457	RIO CHICO	3	5265	f	1	\N	\N
7458	RIO DE BAZANES	3	5261	f	1	\N	\N
7459	RIO DE DON DIEGO	3	5261	f	1	\N	\N
7460	RIO DE LA DORADA	3	5261	f	1	\N	\N
7461	SAN ANTONIO	3	5264	f	1	\N	\N
7462	SAN ANTONIO DE LA PAZ	3	5264	f	1	\N	\N
7463	SAN ANTONIO VIEJO	3	5264	f	1	\N	\N
7464	SAN FRANCISCO	3	5265	f	1	\N	\N
7465	SAN JOSE	3	5319	f	1	\N	\N
7466	SAN LORENZO	3	5261	f	1	\N	\N
7467	SAN MANUEL	3	5264	f	1	\N	\N
7468	SAN MIGUEL	3	5261	f	1	\N	\N
7469	SAN NICOLAS	3	5261	f	1	\N	\N
7470	SAN RAFAEL	3	5260	f	1	\N	\N
7471	SANTA LUCIA	3	5260	f	1	\N	\N
7472	SANTO DOMINGO	3	5260	f	1	\N	\N
7473	SICHA	3	5265	f	1	\N	\N
7474	TACOPAMPA	3	5261	f	1	\N	\N
7475	TULA	3	5264	f	1	\N	\N
7476	LAS BARRANCAS	3	4751	f	1	\N	\N
7477	LAS MINAS	3	4740	f	1	\N	\N
7478	AMADORES	3	4716	f	1	\N	\N
7479	BALCOSNA	3	4719	f	1	\N	\N
7480	BALCOSNA DE AFUERA	3	4719	f	1	\N	\N
7481	CERVI	3	4716	f	1	\N	\N
7482	EL BASTIDOR	3	4718	f	1	\N	\N
7483	EL CEVIL	3	4716	f	1	\N	\N
7484	EL CHAMICO	3	4719	f	1	\N	\N
7485	EL CIFLON	3	4719	f	1	\N	\N
7486	EL CONTADOR	3	4719	f	1	\N	\N
7487	EL DURAZNILLO	3	4722	f	1	\N	\N
7488	EL GARABATO	3	4716	f	1	\N	\N
7489	EL RETIRO	3	4716	f	1	\N	\N
7490	EL ROSARIO	3	4719	f	1	\N	\N
7491	EL TOTORAL	3	4718	f	1	\N	\N
7492	HUACRA	3	4722	f	1	\N	\N
7493	LA BAJADA	3	4716	f	1	\N	\N
7494	LA BANDA	3	4716	f	1	\N	\N
7495	LA ESQUINA	3	4718	f	1	\N	\N
7496	LA FALDA	3	4718	f	1	\N	\N
7497	LA HIGUERA	3	4719	f	1	\N	\N
7498	LA MERCED	3	4718	f	1	\N	\N
7499	LA VI	3	4722	f	1	\N	\N
7500	LA VI	3	4722	f	1	\N	\N
7501	LAS HUERTAS	3	4722	f	1	\N	\N
7502	LAS LAJAS	3	4719	f	1	\N	\N
7503	LAS TRANQUITAS	3	4722	f	1	\N	\N
7504	LOS GALPONES	3	4718	f	1	\N	\N
7505	LOS OVEJEROS	3	4722	f	1	\N	\N
7506	LOS PINTADOS	3	4722	f	1	\N	\N
7507	MONTE POTRERO	3	4716	f	1	\N	\N
7508	PALO LABRADO	3	4716	f	1	\N	\N
7509	POZO DEL ALGARROBO	3	4723	f	1	\N	\N
7510	POZO DEL CAMPO	3	4723	f	1	\N	\N
7511	RAFAEL CASTILLO	3	4716	f	1	\N	\N
7512	SALCEDO	3	4716	f	1	\N	\N
7513	SAN ANTONIO DE PACLIN	3	4719	f	1	\N	\N
7514	SANTA ANA	3	4718	f	1	\N	\N
7515	SANTA BARBARA	3	4718	f	1	\N	\N
7516	SAUCE MAYO	3	4722	f	1	\N	\N
7517	SUMAMPA	3	4722	f	1	\N	\N
7518	SUPERI	3	4718	f	1	\N	\N
7519	TALAGUADA	3	4718	f	1	\N	\N
7520	TIERRA VERDE	3	4719	f	1	\N	\N
7521	VILLA COLLANTES	3	4719	f	1	\N	\N
7522	YOCAN	3	4716	f	1	\N	\N
7523	APOYACO	3	5317	f	1	\N	\N
7524	CALERA LA NORMA	3	5315	f	1	\N	\N
7525	COLPES	3	5319	f	1	\N	\N
7526	EL PAJONAL	3	5315	f	1	\N	\N
7527	EL POTRERO	3	5321	f	1	\N	\N
7528	ESTABLECIMIENTO MINERO CERRO B	3	5317	f	1	\N	\N
7529	ESTACION POMAN	3	5315	f	1	\N	\N
7530	JOYANGO	3	5321	f	1	\N	\N
7531	KILOMETRO 975	3	5321	f	1	\N	\N
7532	LA AGUADA GRANDE	3	5321	f	1	\N	\N
7533	LA YEGUA MUERTA	3	5321	f	1	\N	\N
7534	LAS BREAS	3	5321	f	1	\N	\N
7535	LAS CASITAS	3	5315	f	1	\N	\N
7536	LAS CIENAGAS	3	5315	f	1	\N	\N
7537	LOS BALDES	3	5315	f	1	\N	\N
7538	LOS CAJONES	3	5317	f	1	\N	\N
7539	MALCASCO	3	5315	f	1	\N	\N
7540	MISCHANGO	3	5315	f	1	\N	\N
7541	MUTQUIN	3	5317	f	1	\N	\N
7542	POMAN	3	5315	f	1	\N	\N
7543	RETIRO DE COLANA	3	5317	f	1	\N	\N
7544	RINCON	3	5317	f	1	\N	\N
7545	ROSARIO DE COLANA	3	5317	f	1	\N	\N
7546	SAN MIGUEL	3	5321	f	1	\N	\N
7547	SAUJIL	3	5321	f	1	\N	\N
7548	SIJAN	3	5319	f	1	\N	\N
7549	TUSCUMAYO	3	5315	f	1	\N	\N
7550	AGUA AMARILLA LA HOYADA	3	4139	f	1	\N	\N
7551	AGUA AMARILLA PTA DE BALASTO	3	4139	f	1	\N	\N
7552	AMPAJANGO	3	4139	f	1	\N	\N
7553	ANDALHUALA	3	4139	f	1	\N	\N
7554	BANDA	3	4139	f	1	\N	\N
7555	CAMPITOS	3	4139	f	1	\N	\N
7556	CASPINCHANGO	3	4139	f	1	\N	\N
7557	CASA DE PIEDRA	3	4139	f	1	\N	\N
7558	CERRILLOS	3	4139	f	1	\N	\N
7559	CHAFI	3	4139	f	1	\N	\N
7560	CHA	3	4139	f	1	\N	\N
7561	EL ARROYO	3	4139	f	1	\N	\N
7562	EL BALDE	3	4139	f	1	\N	\N
7563	EL CAJON	3	4139	f	1	\N	\N
7564	EL CALCHAQUI	3	4139	f	1	\N	\N
7565	EL CERRITO	3	4139	f	1	\N	\N
7566	EL DESMONTE	3	4139	f	1	\N	\N
7567	EL MEDANITO	3	4139	f	1	\N	\N
7568	EL TESORO	3	4139	f	1	\N	\N
7569	EL TRAPICHE	3	4139	f	1	\N	\N
7570	EL ZARZO	3	4139	f	1	\N	\N
7571	ENTRE RIOS	3	4139	f	1	\N	\N
7572	ESTANCIA VIEJA	3	4139	f	1	\N	\N
7573	FAMABALASTRO	3	4139	f	1	\N	\N
7574	FAMATANCA	3	4139	f	1	\N	\N
7575	FUERTE QUEMADO	3	4141	f	1	\N	\N
7576	IAPES	3	4139	f	1	\N	\N
7577	JULIPAO	3	4139	f	1	\N	\N
7578	LA OLLADA	3	4139	f	1	\N	\N
7579	LA OVEJERIA	3	4719	f	1	\N	\N
7580	LA QUEBRADA	3	4139	f	1	\N	\N
7581	LA SOLEDAD	3	4139	f	1	\N	\N
7582	LAS MOJARRAS	3	4139	f	1	\N	\N
7583	LOS POZUELOS	3	4139	f	1	\N	\N
7584	LOS SALTOS	3	4139	f	1	\N	\N
7585	MEDANITO	3	4139	f	1	\N	\N
7586	OVEJERIA	3	4139	f	1	\N	\N
7587	PAJANGUILLO	3	4139	f	1	\N	\N
7588	PALOMA YACO	3	4139	f	1	\N	\N
7589	PIE DEL MEDANO	3	4139	f	1	\N	\N
7590	PUNTA DE BALASTO	3	4139	f	1	\N	\N
7591	SAN ANTONIO DEL CAJON	3	4139	f	1	\N	\N
7592	SAN JOSE NORTE	3	4139	f	1	\N	\N
7593	SANTA MARIA	3	4139	f	1	\N	\N
7594	TOROYACO	3	4139	f	1	\N	\N
7595	TOTORILLA	3	4139	f	1	\N	\N
7596	ALIJILAN	3	4723	f	1	\N	\N
7597	ALMIGAUCHO	3	4723	f	1	\N	\N
7598	ALTA GRACIA	3	4723	f	1	\N	\N
7599	AMANCALA	3	4723	f	1	\N	\N
7600	AMPOLLA	3	4723	f	1	\N	\N
7601	BA	3	4723	f	1	\N	\N
7602	CACHI	3	4723	f	1	\N	\N
7603	CORTADERAS	3	4237	f	1	\N	\N
7604	DOS POCITOS	3	4723	f	1	\N	\N
7605	DOS TRONCOS	3	4723	f	1	\N	\N
7606	EL CARMEN	3	4723	f	1	\N	\N
7607	EL DESMONTE	3	4723	f	1	\N	\N
7608	EL POTRERO	3	4723	f	1	\N	\N
7609	EL QUEBRACHITO	3	4235	f	1	\N	\N
7610	LA AGUADA	3	4723	f	1	\N	\N
7611	LA BAJADA	3	4723	f	1	\N	\N
7612	LA CALERA	3	4723	f	1	\N	\N
7613	LA MARAVILLA	3	5264	f	1	\N	\N
7614	LAS CA	3	4235	f	1	\N	\N
7615	LAS CAYAS	3	4723	f	1	\N	\N
7616	LAS LOMITAS	3	4235	f	1	\N	\N
7617	LAS PAMPAS	3	4235	f	1	\N	\N
7618	LAS TUNAS	3	4723	f	1	\N	\N
7619	LOS ALTOS	3	4723	f	1	\N	\N
7620	LOS BASTIDORES	3	4723	f	1	\N	\N
7621	LOS ESTANTES	3	4723	f	1	\N	\N
7622	LOS MOLLES	3	4723	f	1	\N	\N
7623	LOS ORTICES	3	4723	f	1	\N	\N
7624	LOS POCITOS	3	4723	f	1	\N	\N
7625	LOS TRONCOS	3	4723	f	1	\N	\N
7626	LOS ZANJONES	3	4723	f	1	\N	\N
7627	MANANTIALES	3	4723	f	1	\N	\N
7628	MISTOL ANCHO	3	4723	f	1	\N	\N
7629	MONTE REDONDO	3	4723	f	1	\N	\N
7630	OVANTA	3	4723	f	1	\N	\N
7631	PAMPA CHACRA	3	4723	f	1	\N	\N
7632	PUERTA GRANDE	3	4723	f	1	\N	\N
7633	PUESTO DE LA VIUDA	3	4237	f	1	\N	\N
7634	PUESTO DEL MEDIO	3	4723	f	1	\N	\N
7635	QUEBRACHAL	3	4723	f	1	\N	\N
7636	QUEBRACHOS BLANCOS	3	4723	f	1	\N	\N
7637	QUIMILPA	3	4723	f	1	\N	\N
7638	RETIRO	3	5317	f	1	\N	\N
7639	SALAUCA	3	4723	f	1	\N	\N
7640	SAN LUIS	3	4723	f	1	\N	\N
7641	YAQUICHO	3	4723	f	1	\N	\N
7642	LAVALLE	3	5343	f	1	\N	\N
7643	ANDALUCIA	3	5331	f	1	\N	\N
7644	ANILLACO	3	5341	f	1	\N	\N
7645	BANDA DE LUCERO	3	5333	f	1	\N	\N
7646	BA	3	5345	f	1	\N	\N
7647	CARRIZAL	3	5333	f	1	\N	\N
7648	CERRO NEGRO	3	5331	f	1	\N	\N
7649	CIENAGUITA	3	5333	f	1	\N	\N
7650	COPACABANA	3	5333	f	1	\N	\N
7651	CORDOBITA	3	5331	f	1	\N	\N
7652	CORRAL DE PIEDRA	3	5341	f	1	\N	\N
7653	COSTA DE REYES	3	5341	f	1	\N	\N
7654	EL ALTO	3	5333	f	1	\N	\N
7655	EL BARRIALITO	3	5345	f	1	\N	\N
7656	EL CACHIYUYO	3	5341	f	1	\N	\N
7657	EL PE	3	5345	f	1	\N	\N
7658	EL PUEBLITO	3	5331	f	1	\N	\N
7659	EL PUESTO	3	5341	f	1	\N	\N
7660	EL RETIRO	3	5345	f	1	\N	\N
7661	EL TAMBILLO	3	4753	f	1	\N	\N
7662	FIAMBALA	3	5345	f	1	\N	\N
7663	KILOMETRO 1006	3	5331	f	1	\N	\N
7664	KILOMETRO 999	3	5331	f	1	\N	\N
7665	LA AGUADITA	3	5345	f	1	\N	\N
7666	LA CA	3	5341	f	1	\N	\N
7667	LA CANDELARIA	3	5333	f	1	\N	\N
7668	LA CAPELLANIA	3	5333	f	1	\N	\N
7669	LA CIENAGA	3	5341	f	1	\N	\N
7670	LA CIENAGA DE LOS ZONDONES	3	5341	f	1	\N	\N
7671	LA FALDA	3	5341	f	1	\N	\N
7672	LA FLORIDA	3	5341	f	1	\N	\N
7673	LA ISLA	3	5333	f	1	\N	\N
7674	LA MAJADA	3	5341	f	1	\N	\N
7675	LA MESADA	3	5341	f	1	\N	\N
7676	LA PALCA	3	5341	f	1	\N	\N
7677	LA PUNTILLA	3	5331	f	1	\N	\N
7678	LA PUNTILLA DE SAN JOSE	3	5341	f	1	\N	\N
7679	LA RAMADITA	3	5341	f	1	\N	\N
7680	LAS CHACRAS	3	5331	f	1	\N	\N
7681	LAS HIGUERITAS	3	5340	f	1	\N	\N
7682	LAS PAMPAS	3	5341	f	1	\N	\N
7683	LAS PAPAS	3	5341	f	1	\N	\N
7684	LAS RETAMAS	3	5345	f	1	\N	\N
7685	LORO HUASI	3	5340	f	1	\N	\N
7686	LOS BALVERDIS	3	5331	f	1	\N	\N
7687	LOS GONZALES	3	5331	f	1	\N	\N
7688	LOS GUAYTIMAS	3	5340	f	1	\N	\N
7689	LOS MORTEROS	3	5345	f	1	\N	\N
7690	LOS PALACIOS	3	5340	f	1	\N	\N
7691	LOS POTRERILLOS	3	5341	f	1	\N	\N
7692	LOS QUINTEROS	3	5331	f	1	\N	\N
7693	LOS RINCONES	3	5331	f	1	\N	\N
7694	LOS ROBLEDOS	3	5340	f	1	\N	\N
7695	LOS VALDEZ	3	5340	f	1	\N	\N
7696	MEDANITOS	3	5341	f	1	\N	\N
7697	MESADA DE LOS ZARATE	3	5341	f	1	\N	\N
7698	MESADA GRANDE	3	5341	f	1	\N	\N
7699	PALO BLANCO	3	5341	f	1	\N	\N
7700	PAMPA BLANCA	3	5341	f	1	\N	\N
7701	PASO SAN FRANCISCO	3	5341	f	1	\N	\N
7702	PE	3	5331	f	1	\N	\N
7703	PLAZA DE SAN PEDRO	3	5341	f	1	\N	\N
7704	RIO COLORADO	3	5331	f	1	\N	\N
7705	RIO GRANDE	3	5341	f	1	\N	\N
7706	SALADO	3	5331	f	1	\N	\N
7707	SAN BUENAVENTURA	3	5340	f	1	\N	\N
7708	SAN JOSE DE TINOGASTA	3	5341	f	1	\N	\N
7709	SANTA CRUZ	3	5331	f	1	\N	\N
7710	SANTA ROSA	3	5343	f	1	\N	\N
7711	SANTO TOMAS	3	5341	f	1	\N	\N
7712	SAUJIL DE TINOGASTA	3	5341	f	1	\N	\N
7713	TATON	3	5341	f	1	\N	\N
7714	TINOGASTA	3	5340	f	1	\N	\N
7715	VILLA SAN ROQUE	3	5343	f	1	\N	\N
7716	VILLA SELEME	3	5331	f	1	\N	\N
7717	VI	3	5333	f	1	\N	\N
7718	AGUA COLORADA	3	4724	f	1	\N	\N
7719	ANTAPOCA	3	4705	f	1	\N	\N
7720	EL BA	3	4707	f	1	\N	\N
7721	EL HUECO	3	4707	f	1	\N	\N
7722	HUAYCAMA	3	4705	f	1	\N	\N
7723	LA ESTRELLA	3	4724	f	1	\N	\N
7724	LAS ESQUINAS	3	4707	f	1	\N	\N
7725	LAS TEJAS DE VALLE VIEJO	3	4700	f	1	\N	\N
7726	MOTA BOTELLO	3	4705	f	1	\N	\N
7727	POLCOS	3	4707	f	1	\N	\N
7728	PORTEZUELO	3	4716	f	1	\N	\N
7729	POZO DEL MISTOL	3	4705	f	1	\N	\N
7730	ROSARIO DEL SUMALAO	3	4707	f	1	\N	\N
7731	SAN ISIDRO	3	4707	f	1	\N	\N
7732	SANTA CRUZ	3	4705	f	1	\N	\N
7733	SANTA ROSA	3	4707	f	1	\N	\N
7734	SUMALAO	3	4705	f	1	\N	\N
7735	TRES PUENTES	3	4707	f	1	\N	\N
7736	VILLA DOLORES	3	4707	f	1	\N	\N
7737	VILLA MACEDO	3	4707	f	1	\N	\N
7738	COLONIA BENITEZ	16	3505	f	1	\N	\N
7739	COLONIA EL PILAR	16	3505	f	1	\N	\N
7740	EL TRAGADERO	16	3505	f	1	\N	\N
7741	PUERTO ANTEQUERA	16	3505	f	1	\N	\N
7742	ARROYO QUINTANA	16	3505	f	1	\N	\N
7743	ISLA ANTEQUERA	16	3505	f	1	\N	\N
7744	LA PILAR	16	3505	f	1	\N	\N
7745	MARGARITA BELEN	16	3505	f	1	\N	\N
7746	PILAR	16	3505	f	1	\N	\N
7747	PUENTE INE	16	3505	f	1	\N	\N
7748	PUNTA NUEVA	16	3505	f	1	\N	\N
7749	TRES HORQUETAS	16	3505	f	1	\N	\N
7750	GENERAL CAPDEVILA	16	3732	f	1	\N	\N
7751	COLONIA HAMBURGUESA	16	3732	f	1	\N	\N
7752	EL ESTERO	16	3734	f	1	\N	\N
7753	EL PORONGAL	16	3734	f	1	\N	\N
7754	EL ZAPALLAR	16	3509	f	1	\N	\N
7755	GANCEDO	16	3734	f	1	\N	\N
7756	GENERAL PINEDO	16	3732	f	1	\N	\N
7757	HERMOSO CAMPO	16	3733	f	1	\N	\N
7758	ITIN	16	3733	f	1	\N	\N
7759	KILOMETRO 523	16	3733	f	1	\N	\N
7760	LOS FORTINES	16	3734	f	1	\N	\N
7761	PAMPA LANDRIEL	16	3731	f	1	\N	\N
7762	PINEDO CENTRAL	16	3732	f	1	\N	\N
7763	VIBORAS	16	3734	f	1	\N	\N
7764	COLONIA ABORIGEN	16	3531	f	1	\N	\N
7765	COLONIA BLAS PARERA	16	3531	f	1	\N	\N
7766	KILOMETRO 22	16	3534	f	1	\N	\N
7767	LA ESPERANZA	16	3534	f	1	\N	\N
7768	LA SOLEDAD	16	3534	f	1	\N	\N
7769	LA TAMBORA	16	3534	f	1	\N	\N
7770	MACHAGAI	16	3534	f	1	\N	\N
7771	SANTA MARTA	16	3534	f	1	\N	\N
7772	TRES PALMAS	16	3534	f	1	\N	\N
7773	COLONIA ABORIGEN CHACO	16	3531	f	1	\N	\N
7774	COLONIA EL AGUARA	16	3534	f	1	\N	\N
7775	COLONIA LA LOLA	16	3534	f	1	\N	\N
7776	EL TOTORAL	16	3534	f	1	\N	\N
7777	NAPALPI	16	3531	f	1	\N	\N
7778	CAMPO ZAPA	16	3722	f	1	\N	\N
7779	COLONIA CUERO QUEMADO	16	3722	f	1	\N	\N
7780	COLONIA GENERAL NECOCHEA	16	3722	f	1	\N	\N
7781	COLONIA JUAN LAVALLE	16	3722	f	1	\N	\N
7782	EL CAJON	16	3722	f	1	\N	\N
7783	EL ORO BLANCO	16	3722	f	1	\N	\N
7784	EL TRIANGULO	16	3706	f	1	\N	\N
7785	LAS BRE	16	3722	f	1	\N	\N
7786	PAMPA DEL HUEVO	16	3722	f	1	\N	\N
7787	PAMPA DEL TORDILLO	16	3722	f	1	\N	\N
7788	PAMPA DEL ZORRO	16	3722	f	1	\N	\N
7789	PAMPA SAN MARTIN	16	3722	f	1	\N	\N
7790	POZO DEL INDIO ESTACION FCGB	16	3722	f	1	\N	\N
7791	LOS CERRITOS	16	3722	f	1	\N	\N
7792	LOS CHINACOS	16	3722	f	1	\N	\N
7793	PAMPA IPORA GUAZU	16	3722	f	1	\N	\N
7794	AGUA BUENA	16	3714	f	1	\N	\N
7795	BOTIJA	16	3714	f	1	\N	\N
7796	CONCEPCION DEL BERMEJO	16	3708	f	1	\N	\N
7797	LORENA	16	3714	f	1	\N	\N
7798	LOS FRENTONES	16	3712	f	1	\N	\N
7799	PAMPA BORRACHO	16	3708	f	1	\N	\N
7800	PAMPA DEL INFIERNO	16	3708	f	1	\N	\N
7801	PAMPA HERMOSA	16	3708	f	1	\N	\N
7802	PAMPA JUANITA	16	3708	f	1	\N	\N
7803	POZO HONDO	16	3714	f	1	\N	\N
7804	RIO MUERTO	16	3712	f	1	\N	\N
7805	TACO POZO	16	3714	f	1	\N	\N
7806	CABRAL CUE	16	3518	f	1	\N	\N
7807	CANCHA LARGA	16	3518	f	1	\N	\N
7808	COLONIA RIO DE ORO	16	3518	f	1	\N	\N
7809	EL CAMPAMENTO	16	3524	f	1	\N	\N
7810	EL LAPACHO	16	3518	f	1	\N	\N
7811	EL MIRASOL	16	3524	f	1	\N	\N
7812	EL RETIRO	16	3522	f	1	\N	\N
7813	FLORADORA	16	3522	f	1	\N	\N
7814	GANDOLFI	16	3526	f	1	\N	\N
7815	GENERAL VEDIA	16	3522	f	1	\N	\N
7816	GUAYCURU	16	3518	f	1	\N	\N
7817	ISLA DEL CERRITO	16	3505	f	1	\N	\N
7818	KILOMETRO 76 RIO BERMEJO	16	3526	f	1	\N	\N
7819	LA LEONESA	16	3518	f	1	\N	\N
7820	LA MAGDALENA	16	3522	f	1	\N	\N
7821	LA POSTA	16	3524	f	1	\N	\N
7822	LA RINCONADA	16	3524	f	1	\N	\N
7823	LAGUNA PATOS	16	3518	f	1	\N	\N
7824	LAPACHO	16	3518	f	1	\N	\N
7825	LAS PALMAS	16	3518	f	1	\N	\N
7826	LAS ROSAS	16	3518	f	1	\N	\N
7827	LOMA ALTA	16	3518	f	1	\N	\N
7828	MIERES	16	3524	f	1	\N	\N
7829	PUERTO BERMEJO	16	3524	f	1	\N	\N
7830	PUERTO LAS PALMAS	16	3518	f	1	\N	\N
7831	PUERTO EVA PERON	16	3526	f	1	\N	\N
7832	RANCHOS VIEJOS	16	3518	f	1	\N	\N
7833	RINCON DEL ZORRO	16	3518	f	1	\N	\N
7834	RIO BERMEJO	16	3524	f	1	\N	\N
7835	RIO DE ORO	16	3518	f	1	\N	\N
7836	SAN CARLOS	16	3522	f	1	\N	\N
7837	SAN EDUARDO	16	3522	f	1	\N	\N
7838	SAN FERNANDO	16	3518	f	1	\N	\N
7839	SOLALINDE	16	3524	f	1	\N	\N
7840	TACUARI	16	3518	f	1	\N	\N
7841	TIMBO	16	3524	f	1	\N	\N
7842	TRES HORQUETAS	16	3522	f	1	\N	\N
7843	VELAZ	16	3526	f	1	\N	\N
7844	PUNTA DE RIELES	16	3518	f	1	\N	\N
7845	QUIA	16	3518	f	1	\N	\N
7846	CERRITO	16	3730	f	1	\N	\N
7847	COLONIA JUAN LARREA	16	3730	f	1	\N	\N
7848	EL PUCA	16	3730	f	1	\N	\N
7849	PAMPA BARRERA	16	3730	f	1	\N	\N
7850	PUEBLO PUCA	16	3730	f	1	\N	\N
7851	SANTA ELVIRA	16	3731	f	1	\N	\N
7852	TRES ESTACAS	16	3731	f	1	\N	\N
7853	CHARATA	16	3730	f	1	\N	\N
7854	GENERAL NECOCHEA	16	3730	f	1	\N	\N
7855	MESON DE FIERRO	16	3731	f	1	\N	\N
7856	PAMPA CABRERA	16	3731	f	1	\N	\N
7857	PAMPA SOMMER	16	3730	f	1	\N	\N
7858	COLONIA BERNARDINO RIVADAVIA	16	3701	f	1	\N	\N
7859	BARRIO GRAL JOSE DE SAN MARTIN	16	3700	f	1	\N	\N
7860	BARRIO SARMIENTO	16	3700	f	1	\N	\N
7861	COLONIA BAJO HONDO	16	3700	f	1	\N	\N
7862	GIRASOL	16	3703	f	1	\N	\N
7863	KILOMETRO 15	16	3700	f	1	\N	\N
7864	LAS CUCHILLAS CNIA J MARMOL	16	3701	f	1	\N	\N
7865	PAMPA AGUADO	16	3700	f	1	\N	\N
7866	PAMPA ALEGRIA	16	3700	f	1	\N	\N
7867	PAMPA DE LOS LOCOS	16	3700	f	1	\N	\N
7868	PAMPA FLORIDA	16	3703	f	1	\N	\N
7869	PAMPA GALPON	16	3700	f	1	\N	\N
7870	PAMPA LOCA	16	3700	f	1	\N	\N
7871	PRESIDENCIA ROQUE SAENZ PEÑA	16	3700	f	1	\N	\N
7872	CABEZA DE TIGRE	16	3540	f	1	\N	\N
7873	KILOMETRO 596	16	3541	f	1	\N	\N
7874	SANTA MARIA	16	3541	f	1	\N	\N
7875	CAMPO EL JACARANDA	16	3733	f	1	\N	\N
7876	CHOROTIS	16	3733	f	1	\N	\N
7877	SANTA SYLVINA	16	3541	f	1	\N	\N
7878	ZUBERBHULER	16	3733	f	1	\N	\N
7879	AMAMBAY	16	3718	f	1	\N	\N
7880	CORZUELA	16	3718	f	1	\N	\N
7881	COLONIA JUAN PENCO	16	3514	f	1	\N	\N
7882	COLONIA MIXTA	16	3514	f	1	\N	\N
7883	HIVONNAIT	16	3514	f	1	\N	\N
7884	KILOMETRO 29	16	3514	f	1	\N	\N
7885	KILOMETRO 34	16	3514	f	1	\N	\N
7886	KILOMETRO 38	16	3514	f	1	\N	\N
7887	KILOMETRO 5	16	3514	f	1	\N	\N
7888	LA ELABORADORA	16	3514	f	1	\N	\N
7889	LAGUNA ESCONDIDA	16	3514	f	1	\N	\N
7890	PUENTE PHILIPPON	16	3514	f	1	\N	\N
7891	PUENTE SVRITZ	16	3514	f	1	\N	\N
7892	EL OBRAJE	16	3514	f	1	\N	\N
7893	KILOMETRO 2 FCGB	16	3514	f	1	\N	\N
7894	KILOMETRO 22	16	3514	f	1	\N	\N
7895	LA ESCONDIDA	16	3514	f	1	\N	\N
7896	LA VERDE	16	3514	f	1	\N	\N
7897	LAPACHITO	16	3514	f	1	\N	\N
7898	MAKALLE	16	3514	f	1	\N	\N
7899	LA LIBERTAD	16	3705	f	1	\N	\N
7900	JUAN JOSE CASTELLI	16	3705	f	1	\N	\N
7901	EL ESPINILLO	16	3703	f	1	\N	\N
7902	EL PINTADO	16	3705	f	1	\N	\N
7903	EL QUEBRACHAL	16	3705	f	1	\N	\N
7904	EL SAUZALITO	16	3705	f	1	\N	\N
7905	FORTIN LAVALLE	16	3703	f	1	\N	\N
7906	FUERTE ESPERANZA	16	3705	f	1	\N	\N
7907	KILOMETRO 184	16	3620	f	1	\N	\N
7908	MANANTIALES	16	3705	f	1	\N	\N
7909	MIRAFLORES	16	3705	f	1	\N	\N
7910	MISION NUEVA POMPEYA	16	3705	f	1	\N	\N
7911	NUEVA POBLACION	16	3705	f	1	\N	\N
7912	POZO DE LAS GARZAS	16	3705	f	1	\N	\N
7913	POZO NAVAGAN	16	3621	f	1	\N	\N
7914	VILLA RIO BERMEJITO	16	3703	f	1	\N	\N
7915	WICHI	16	3705	f	1	\N	\N
7916	AVIA TERAI	16	3706	f	1	\N	\N
7917	CAMPO LARGO	16	3716	f	1	\N	\N
7918	CNIA AGRICOLA PAMPA NAPENAY	16	3706	f	1	\N	\N
7919	COLONIA JOSE MARMOL	16	3700	f	1	\N	\N
7920	COLONIA MALGRATTI	16	3716	f	1	\N	\N
7921	COLONIA MARIANO SARRATEA	16	3706	f	1	\N	\N
7922	EL CATORCE	16	3706	f	1	\N	\N
7923	FORTIN LAS CHU	16	3716	f	1	\N	\N
7924	LA MASCOTA	16	3706	f	1	\N	\N
7925	MALBALAES	16	3701	f	1	\N	\N
7926	NAPENAY	16	3706	f	1	\N	\N
7927	PAMPA DEL REGIMIENTO	16	3706	f	1	\N	\N
7928	PAMPA GRANDE	16	3701	f	1	\N	\N
7929	PAMPA OCULTA	16	3716	f	1	\N	\N
7930	CAMPO EL BERMEJO	16	3509	f	1	\N	\N
7931	CAMPO WINTER	16	3509	f	1	\N	\N
7932	CIERVO PETISO	16	3515	f	1	\N	\N
7933	COLONIA CORONEL DORREGO	16	3511	f	1	\N	\N
7934	COLONIA RODRIGUEZ PE	16	3511	f	1	\N	\N
7935	COLONIA SIETE ARBOLES	16	3509	f	1	\N	\N
7936	GENERAL JOSE DE SAN MARTIN	16	3509	f	1	\N	\N
7937	KILOMETRO 39	16	3509	f	1	\N	\N
7938	KILOMETRO 42	16	3509	f	1	\N	\N
7939	KILOMETRO 48	16	3509	f	1	\N	\N
7940	KILOMETRO 59	16	3509	f	1	\N	\N
7941	LAGUNA LIMPIA	16	3515	f	1	\N	\N
7942	LOS POZOS	16	3511	f	1	\N	\N
7943	PAMPA ALMIRON	16	3507	f	1	\N	\N
7944	PAMPA DEL INDIO	16	3531	f	1	\N	\N
7945	PRESIDENCIA ROCA	16	3511	f	1	\N	\N
7946	PUERTO ZAPALLAR	16	3509	f	1	\N	\N
7947	SANTOS LUGARES	16	3531	f	1	\N	\N
7948	SELVAS DEL RIO DE ORO	16	3507	f	1	\N	\N
7949	VENEZUELA	16	3509	f	1	\N	\N
7950	10 DE MAYO	16	3705	f	1	\N	\N
7951	LA EDUVIGIS	16	3507	f	1	\N	\N
7952	CAMPO DE LA CHOZA	16	3514	f	1	\N	\N
7953	CAMPO ECHEGARAY	16	3514	f	1	\N	\N
7954	COLONIA ECHEGARAY	16	3514	f	1	\N	\N
7955	COLONIA POPULAR	16	3505	f	1	\N	\N
7956	CORONEL AVALOS	16	3505	f	1	\N	\N
7957	FORTIN CARDOSO	16	3513	f	1	\N	\N
7958	GENERAL DONOVAN	16	3514	f	1	\N	\N
7959	GENERAL OBLIGADO	16	3513	f	1	\N	\N
7960	KILOMETRO 501	16	3513	f	1	\N	\N
7961	LA CHOZA	16	3513	f	1	\N	\N
7962	LAGUNA BELIGAY	16	3505	f	1	\N	\N
7963	LAGUNA BLANCA	16	3514	f	1	\N	\N
7964	PUERTO BASTIANI	16	3505	f	1	\N	\N
7965	PUERTO TIROL	16	3505	f	1	\N	\N
7966	RIO ARAZA	16	3514	f	1	\N	\N
7967	VILLA JALON	16	3505	f	1	\N	\N
7968	LA EVANGELICA	16	3505	f	1	\N	\N
7969	ALELOY	16	3703	f	1	\N	\N
7970	COLONIA VELEZ SARSFIELD	16	3703	f	1	\N	\N
7971	EL BOQUERON	16	3703	f	1	\N	\N
7972	EL PALMAR TRES ISLETAS	16	3703	f	1	\N	\N
7973	LA POBLADORA	16	3703	f	1	\N	\N
7974	PAMPA AGUARA	16	3703	f	1	\N	\N
7975	PAMPA VARGAS	16	3703	f	1	\N	\N
7976	EL TREINTA Y SEIS	16	3703	f	1	\N	\N
7977	KILOMETRO 841	16	3703	f	1	\N	\N
7978	KILOMETRO 884	16	3703	f	1	\N	\N
7979	TRES ISLETAS	16	3703	f	1	\N	\N
7980	AVANZADA	16	3540	f	1	\N	\N
7981	COLONIA EL TIGRE	16	3541	f	1	\N	\N
7982	COLONIA JUAN JOSE PASO	16	3540	f	1	\N	\N
7983	COLONIA MATHEU	16	3540	f	1	\N	\N
7984	CORONEL DU GRATY	16	3541	f	1	\N	\N
7985	EL ESQUINERO	16	3543	f	1	\N	\N
7986	EL 	16	3541	f	1	\N	\N
7987	EL PORVENIR	16	3543	f	1	\N	\N
7988	ENRIQUE URIEN	16	3543	f	1	\N	\N
7989	FORTIN POTRERO	16	3540	f	1	\N	\N
7990	LA 	16	3540	f	1	\N	\N
7991	LA NUEVA	16	3540	f	1	\N	\N
7992	LA OFELIA	16	3540	f	1	\N	\N
7993	LOS FORTINES	16	3540	f	1	\N	\N
7994	LOS GANSOS	16	3540	f	1	\N	\N
7995	PUEBLO CLODOMIRO DIAZ	16	3541	f	1	\N	\N
7996	TUCURU	16	3540	f	1	\N	\N
7997	VILLA ANGELA	16	3540	f	1	\N	\N
7998	LA TIGRA	16	3701	f	1	\N	\N
7999	LA CLOTILDE	16	3701	f	1	\N	\N
8000	MALBALAES	16	3701	f	1	\N	\N
8001	SAN BERNARDO	16	3701	f	1	\N	\N
8002	COLONIA CORONEL BRANDSEN	16	3536	f	1	\N	\N
8003	GUAYAIBI	16	3531	f	1	\N	\N
8004	COLONIA HERRERA	16	3536	f	1	\N	\N
8005	COLONIA HIPOLITO VIEYTES	16	3536	f	1	\N	\N
8006	COLONIA SANTA ELENA	16	3536	f	1	\N	\N
8007	CORONEL BRANDSEN	16	3536	f	1	\N	\N
8008	CUATRO ARBOLES	16	3536	f	1	\N	\N
8009	EL CURUNDU	16	3536	f	1	\N	\N
8010	FORTIN AGUILAR	16	3532	f	1	\N	\N
8011	FORTIN CHAJA	16	3536	f	1	\N	\N
8012	LAS BANDERAS	16	3536	f	1	\N	\N
8013	MARTINEZ DE HOZ	16	3536	f	1	\N	\N
8014	PASO DEL OSO	16	3536	f	1	\N	\N
8015	PRESIDENCIA DE LA PLAZA	16	3536	f	1	\N	\N
8016	CAMPO FELDMAN	16	3530	f	1	\N	\N
8017	COLONIA PUENTE URIBURU	16	3530	f	1	\N	\N
8018	LA CHIQUITA	16	3701	f	1	\N	\N
8019	LA MATANZA	16	3531	f	1	\N	\N
8020	PAMPA VERDE	16	3531	f	1	\N	\N
8021	PICADITAS	16	3530	f	1	\N	\N
8022	QUITILIPI	16	3530	f	1	\N	\N
8023	REDUCCION NAPALPI	16	3530	f	1	\N	\N
8024	VILLA EL PALMAR	16	3530	f	1	\N	\N
8025	BARRANQUERAS	16	3503	f	1	\N	\N
8026	EL PALMAR	16	3501	f	1	\N	\N
8027	RESISTENCIA	16	3500	f	1	\N	\N
8028	TIGRE	16	3500	f	1	\N	\N
8029	VILLA ALTA	16	3500	f	1	\N	\N
8030	BASAIL	16	3516	f	1	\N	\N
8031	CACUI	16	3514	f	1	\N	\N
8032	CAMPO DE GALNASI	16	3501	f	1	\N	\N
8033	COLONIA BARANDA	16	3505	f	1	\N	\N
8034	COLONIA PUENTE PHILIPON	16	3514	f	1	\N	\N
8035	COLONIA TACUARI	16	3516	f	1	\N	\N
8036	EL BA	16	3516	f	1	\N	\N
8037	FONTANA	16	3514	f	1	\N	\N
8038	KILOMETRO 34	16	3516	f	1	\N	\N
8039	LA COLONIA	16	3500	f	1	\N	\N
8040	LA GANADERA	16	3505	f	1	\N	\N
8041	LA ISLA	16	3503	f	1	\N	\N
8042	LA LIGURIA	16	3501	f	1	\N	\N
8043	LA PALOMETA	16	3505	f	1	\N	\N
8044	LIVA	16	3514	f	1	\N	\N
8045	LOS ALGARROBOS	16	3505	f	1	\N	\N
8046	LOS PALMARES	16	3516	f	1	\N	\N
8047	MARIA SARA	16	3505	f	1	\N	\N
8048	PARALELO 28	16	3516	f	1	\N	\N
8049	PUENTE PALOMETA	16	3505	f	1	\N	\N
8050	PUERTO VICENTINI	16	3514	f	1	\N	\N
8051	PUERTO VILELAS	16	3503	f	1	\N	\N
8052	TROPEZON	16	3500	f	1	\N	\N
8053	VICENTINI	16	3514	f	1	\N	\N
8054	VILLA BARBERAN	16	3500	f	1	\N	\N
8055	VILLA EL DORADO	16	3500	f	1	\N	\N
8056	VILLA FORESTACION	16	3503	f	1	\N	\N
8057	VILLA JUAN DE GARAY	16	3500	f	1	\N	\N
8058	VILLA LIBERTAD	16	3500	f	1	\N	\N
8059	KILOMETRO 525	16	3545	f	1	\N	\N
8060	KILOMETRO 530	16	3545	f	1	\N	\N
8061	SAMUHU	16	3543	f	1	\N	\N
8062	VILLA BERTHET	16	3545	f	1	\N	\N
8063	CAPITAN SOLARI	16	3515	f	1	\N	\N
8064	COLONIA ELISA	16	3515	f	1	\N	\N
8065	COLONIAS UNIDAS	16	3515	f	1	\N	\N
8066	INGENIERO BARBET	16	3515	f	1	\N	\N
8067	KILOMETRO 602	16	3515	f	1	\N	\N
8068	LAS GARCITAS	16	3515	f	1	\N	\N
8069	SALTO DE LA VIEJA	16	3515	f	1	\N	\N
8070	KILOMETRO 575	16	3515	f	1	\N	\N
8071	LA DIFICULTAD	16	3515	f	1	\N	\N
8072	LA PASTORIL	16	3515	f	1	\N	\N
8073	ARBOL SOLO	16	3513	f	1	\N	\N
8074	CHARADAI	16	3513	f	1	\N	\N
8075	COTE LAI	16	3513	f	1	\N	\N
8076	ESTERO REDONDO	16	3513	f	1	\N	\N
8077	HORQUILLA	16	3543	f	1	\N	\N
8078	KILOMETRO 443	16	3513	f	1	\N	\N
8079	KILOMETRO 498	16	3543	f	1	\N	\N
8080	KILOMETRO 520	16	3543	f	1	\N	\N
8081	LA SABANA	16	3513	f	1	\N	\N
8082	LA VICU	16	3513	f	1	\N	\N
8083	LAS TOSCAS	16	3513	f	1	\N	\N
8084	MACOMITAS	16	3513	f	1	\N	\N
8085	OBRAJE LA VICU	16	3513	f	1	\N	\N
8086	RIO TAPENAGA	16	3513	f	1	\N	\N
8087	HAUMONIA	16	3543	f	1	\N	\N
8088	LOS CHIRIGUANOS	18	3632	f	1	\N	\N
8089	AGUA SUCIA	10	4449	f	1	\N	\N
8090	ALGARROBAL	10	4446	f	1	\N	\N
8091	ALTO ALEGRE	10	4449	f	1	\N	\N
8092	CABEZA DE ANTA	10	4434	f	1	\N	\N
8093	APOLINARIO SARAVIA	10	4449	f	1	\N	\N
8094	EL ARENAL	10	4446	f	1	\N	\N
8095	ARITA	10	4449	f	1	\N	\N
8096	BARREALITO	10	4449	f	1	\N	\N
8097	CAMPO ALEGRE	10	4449	f	1	\N	\N
8098	CARRERAS	10	4434	f	1	\N	\N
8099	CEIBALITO	10	4446	f	1	\N	\N
8100	CHA	10	4446	f	1	\N	\N
8101	CHORROARIN	10	4446	f	1	\N	\N
8102	COLONIA HURLINGHAM	10	4449	f	1	\N	\N
8103	CORONEL MOLLINEDO	10	4449	f	1	\N	\N
8104	CORONEL OLLEROS	10	4446	f	1	\N	\N
8105	CORONEL VIDT	10	4448	f	1	\N	\N
8106	DIVISADERO	10	4446	f	1	\N	\N
8107	EL BORDO	10	4449	f	1	\N	\N
8108	EL CARMEN	10	4449	f	1	\N	\N
8109	EL CARRIZAL	10	4446	f	1	\N	\N
8110	EL JARAVI	10	4446	f	1	\N	\N
8111	EL LIBANO	10	4434	f	1	\N	\N
8112	EL MANANTIAL	10	4449	f	1	\N	\N
8113	EL NARANJO	10	4434	f	1	\N	\N
8114	EL PACARA	10	4446	f	1	\N	\N
8115	EL PERICOTE	10	4449	f	1	\N	\N
8116	EL QUEBRACHAL	10	4452	f	1	\N	\N
8117	EL REY	10	4434	f	1	\N	\N
8118	EL SIMBOLAR	10	4423	f	1	\N	\N
8119	EL VENCIDO	10	4452	f	1	\N	\N
8120	EL YESO	10	4434	f	1	\N	\N
8121	ESPINILLO	10	4449	f	1	\N	\N
8122	ESQUINA	10	4449	f	1	\N	\N
8123	ESTANCIA VIEJA	10	4434	f	1	\N	\N
8124	FINCA MISION ZENTA	10	4448	f	1	\N	\N
8125	FLORESTA	10	4452	f	1	\N	\N
8126	FUERTE EL PITO	10	4452	f	1	\N	\N
8127	GAONA	10	4452	f	1	\N	\N
8128	GENERAL PIZARRO	10	4449	f	1	\N	\N
8129	GONZALEZ	10	4434	f	1	\N	\N
8130	JOAQUIN V GONZALEZ	10	4448	f	1	\N	\N
8131	KILOMETRO 1088	10	4448	f	1	\N	\N
8132	KILOMETRO 1104	10	4449	f	1	\N	\N
8133	KILOMETRO 1152	10	4452	f	1	\N	\N
8134	LA CUESTITA ANTA	10	4434	f	1	\N	\N
8135	LA MANGA	10	4446	f	1	\N	\N
8136	LAGUNA BLANCA	10	4448	f	1	\N	\N
8137	LAGUNA VERDE	10	4449	f	1	\N	\N
8138	LAS BATEAS	10	4449	f	1	\N	\N
8139	LAS FLACAS	10	4434	f	1	\N	\N
8140	LAS FLORES	10	4449	f	1	\N	\N
8141	LAS LAJITAS	10	4449	f	1	\N	\N
8142	LAS TORTUGAS	10	4449	f	1	\N	\N
8143	LAS VIBORAS	10	4434	f	1	\N	\N
8144	LIMONCITO	10	4448	f	1	\N	\N
8145	LLUCHA	10	4452	f	1	\N	\N
8146	LOS CHIFLES	10	4446	f	1	\N	\N
8147	LOS NOGALES	10	4434	f	1	\N	\N
8148	LUIS BURELA	10	4449	f	1	\N	\N
8149	MACAPILLO	10	4452	f	1	\N	\N
8150	MANGA VIEJA	10	4452	f	1	\N	\N
8151	MEDIA LUNA	10	4449	f	1	\N	\N
8152	MINAS YPF	10	4448	f	1	\N	\N
8153	MOLLE POZO	10	4446	f	1	\N	\N
8154	MONASTERIOS	10	4449	f	1	\N	\N
8155	NUESTRA SE	10	4452	f	1	\N	\N
8156	PALERMO	10	4449	f	1	\N	\N
8157	LAS PALMAS	10	4449	f	1	\N	\N
8158	PASO DE LA CRUZ	10	4434	f	1	\N	\N
8159	PASO DE LAS CARRETAS	10	4446	f	1	\N	\N
8160	PIQUETE CABADO	10	4449	f	1	\N	\N
8161	PIQUETE DE ANTA	10	4448	f	1	\N	\N
8162	POBLACION	10	4448	f	1	\N	\N
8163	EL PORVENIR	10	4452	f	1	\N	\N
8164	POTRERILLO	10	4446	f	1	\N	\N
8165	POZO GRANDE	10	4449	f	1	\N	\N
8166	POZO VERDE	10	4449	f	1	\N	\N
8167	PRINGLES	10	4452	f	1	\N	\N
8168	PULI	10	4446	f	1	\N	\N
8169	QUEBRACHAL	10	4452	f	1	\N	\N
8170	RIO DEL VALLE	10	4449	f	1	\N	\N
8171	ROCA	10	4452	f	1	\N	\N
8172	ROSARIO DEL DORADO	10	4449	f	1	\N	\N
8173	SALADILLO	10	4434	f	1	\N	\N
8174	SAN GABRIEL	10	4452	f	1	\N	\N
8175	SAN JUAN	10	4446	f	1	\N	\N
8176	SAN LUIS	10	4449	f	1	\N	\N
8177	SAN MARTIN	10	4449	f	1	\N	\N
8178	SAN RAMON	10	4449	f	1	\N	\N
8179	SAN SEBASTIAN	10	4434	f	1	\N	\N
8180	SANTA ROSA	10	4449	f	1	\N	\N
8181	SANTA ROSA DE ANTA	10	4452	f	1	\N	\N
8182	SANTO DOMINGO	10	4449	f	1	\N	\N
8183	SAUCE BAJADA	10	4434	f	1	\N	\N
8184	SAUCE SOLO	10	4448	f	1	\N	\N
8185	SIMBOLAR	10	4452	f	1	\N	\N
8186	SANTO DOMINGO	10	4448	f	1	\N	\N
8187	SUNCHALITO	10	4452	f	1	\N	\N
8188	TACO PAMPA	10	4452	f	1	\N	\N
8189	TALAVERA	10	4452	f	1	\N	\N
8190	TOLLOCHE	10	4452	f	1	\N	\N
8191	TORO PAMPA	10	4452	f	1	\N	\N
8192	TOTORAL	10	4449	f	1	\N	\N
8193	TUNALITO	10	4449	f	1	\N	\N
8194	VENCIDA	10	4452	f	1	\N	\N
8195	VINAL POZO	10	4452	f	1	\N	\N
8196	YASQUIASME	10	4430	f	1	\N	\N
8197	CACHI	10	4417	f	1	\N	\N
8198	LA PAYA	10	4419	f	1	\N	\N
8199	PALERMO OESTE	10	4415	f	1	\N	\N
8200	PAYOGASTA	10	4415	f	1	\N	\N
8201	PUEBLO VIEJO	10	4417	f	1	\N	\N
8202	PUERTA DE LA PAYA	10	4417	f	1	\N	\N
8203	PUIL	10	4417	f	1	\N	\N
8204	PUNTA DE AGUA	10	4415	f	1	\N	\N
8205	RIO TORO	10	4417	f	1	\N	\N
8206	SAN JOSE DE ESCALCHI	10	4419	f	1	\N	\N
8207	VALLECITO	10	4644	f	1	\N	\N
8208	CAFAYATE	10	4427	t	1	\N	\N
8209	EL RECREO	10	4427	f	1	\N	\N
8210	LA ARMONIA	10	4427	f	1	\N	\N
8211	LA BANDA	10	4427	f	1	\N	\N
8212	LA PUNILLA	10	4427	f	1	\N	\N
8213	LAS CONCHAS	10	4427	f	1	\N	\N
8214	LOROHUASI	10	4427	f	1	\N	\N
8215	TOLOMBON	10	4141	f	1	\N	\N
8216	YACOCHUYA	10	4427	f	1	\N	\N
8217	SALTA	10	4400	t	1	\N	\N
8218	CERRILLOS	10	4403	f	1	\N	\N
8219	EL LEONCITO	10	4421	f	1	\N	\N
8220	LA MERCED	10	4421	f	1	\N	\N
8221	LAS PIRCAS	10	4421	f	1	\N	\N
8222	LAS TIENDITAS	10	4421	f	1	\N	\N
8223	SAN GERONIMO	10	4421	f	1	\N	\N
8224	SAN MARTIN	10	4421	f	1	\N	\N
8225	SUMALAO	10	4421	f	1	\N	\N
8226	AGUA NEGRA	10	4415	f	1	\N	\N
8227	BELLA VISTA	10	4423	f	1	\N	\N
8228	CACHO MOLINO	10	4421	f	1	\N	\N
8229	CALVIMONTE	10	4421	f	1	\N	\N
8230	CAMPO ALEGRE	10	4423	f	1	\N	\N
8231	CHICOANA	10	4423	f	1	\N	\N
8232	CHIVILME	10	4423	f	1	\N	\N
8233	CUESTA DEL OBISPO	10	4417	f	1	\N	\N
8234	DOCTOR FACUNDO ZUVIRIA	10	4423	f	1	\N	\N
8235	EL CANDADO	10	4415	f	1	\N	\N
8236	EL CARRIL	10	4421	f	1	\N	\N
8237	EL MARAY	10	4415	f	1	\N	\N
8238	EL MOYAR	10	4423	f	1	\N	\N
8239	EL QUEMADO	10	4423	f	1	\N	\N
8240	EL TIPAL	10	4423	f	1	\N	\N
8241	LA CALAVERA	10	4423	f	1	\N	\N
8242	LA ESPERANZA	10	4423	f	1	\N	\N
8243	LA GUARDIA	10	4423	f	1	\N	\N
8244	LA MARGARITA	10	4423	f	1	\N	\N
8245	LA MAROMA	10	4423	f	1	\N	\N
8246	LA TOMA	10	4421	f	1	\N	\N
8247	LAS ANIMAS	10	4415	f	1	\N	\N
8248	LAS GARZAS	10	4421	f	1	\N	\N
8249	LAS MORAS	10	4423	f	1	\N	\N
8250	LAS ZANJAS	10	4415	f	1	\N	\N
8251	LOS LOS	10	4423	f	1	\N	\N
8252	MAL PASO	10	4415	f	1	\N	\N
8253	MOLINO	10	4423	f	1	\N	\N
8254	PALMIRA	10	4423	f	1	\N	\N
8255	PEDREGAL	10	4423	f	1	\N	\N
8256	PE	10	4423	f	1	\N	\N
8257	POTRERO DE DIAZ	10	4423	f	1	\N	\N
8258	PULARES	10	4423	f	1	\N	\N
8259	QUEBRADA DE ESCOIPE	10	4415	f	1	\N	\N
8260	SAN ANTONIO CHICOANA	10	4421	f	1	\N	\N
8261	SAN FERNANDO DE ESCOIPE	10	4423	f	1	\N	\N
8262	SAN JOAQUIN	10	4423	f	1	\N	\N
8263	SAN JOSE	10	4421	f	1	\N	\N
8264	SAN JOSE DE LA VI	10	4423	f	1	\N	\N
8265	SAN MARTIN LA CUESTA	10	4415	f	1	\N	\N
8266	SANTA ANA	10	4423	f	1	\N	\N
8267	SANTA GERTRUDIS	10	4423	f	1	\N	\N
8268	SANTA ROSA	10	4423	f	1	\N	\N
8269	TILIAN	10	4423	f	1	\N	\N
8270	VILLA FANNY	10	4423	f	1	\N	\N
8271	VI	10	4423	f	1	\N	\N
8272	YACERA	10	4415	f	1	\N	\N
8273	AGUAS CALIENTES	10	4430	f	1	\N	\N
8274	ALGARROBAL	10	4430	f	1	\N	\N
8275	BETANIA	10	4432	f	1	\N	\N
8276	CABEZA DE BUEY	10	4434	f	1	\N	\N
8277	CAMPO SANTO	10	4432	f	1	\N	\N
8278	CANTERA DEL SAUCE	10	4432	f	1	\N	\N
8279	CHACRA EXPERIMENTAL	10	4430	f	1	\N	\N
8280	COBA	10	4434	f	1	\N	\N
8281	COBOS	10	4432	f	1	\N	\N
8282	CRUZ QUEMADA	10	4434	f	1	\N	\N
8283	EBRO	10	4434	f	1	\N	\N
8284	EL ALGARROBO	10	4434	f	1	\N	\N
8285	EL BORDE DE SAN MIGUEL	10	4432	f	1	\N	\N
8286	EL ESTANQUE	10	4434	f	1	\N	\N
8287	EL OSO	10	4434	f	1	\N	\N
8288	EL SAUCE	10	4432	f	1	\N	\N
8289	EL ZANJON	10	4434	f	1	\N	\N
8290	GALLINATO	10	4432	f	1	\N	\N
8291	INGENIO SAN ISIDRO	10	4432	f	1	\N	\N
8292	KILOMETRO 1094	10	4430	f	1	\N	\N
8293	KILOMETRO 1102	10	4432	f	1	\N	\N
8294	LA OFELIA	10	4432	f	1	\N	\N
8295	LA OLIVA	10	4432	f	1	\N	\N
8296	LA PUNTILLA	10	4434	f	1	\N	\N
8297	LA RAMADA	10	4432	f	1	\N	\N
8298	LA TRAMPA	10	4434	f	1	\N	\N
8299	LA VI	10	4432	f	1	\N	\N
8300	LAS MESITAS	10	4434	f	1	\N	\N
8301	LAS VERTIENTES SANTA RITA DE	10	4430	f	1	\N	\N
8302	LECHIGUANA	10	4434	f	1	\N	\N
8303	LOS CORRALES	10	4434	f	1	\N	\N
8304	MADRE VIEJA	10	4430	f	1	\N	\N
8305	OJO DE AGUA	10	4430	f	1	\N	\N
8306	PALOMITAS	10	4434	f	1	\N	\N
8307	PUESTO VIEJO	10	4430	f	1	\N	\N
8308	QUISTO	10	4430	f	1	\N	\N
8309	RODEO GRANDE	10	4432	f	1	\N	\N
8310	SALADILLO	10	4430	f	1	\N	\N
8311	SAN ISIDRO	10	4430	f	1	\N	\N
8312	SAN MARTIN	10	4432	f	1	\N	\N
8313	SANTA ROSA	10	4432	f	1	\N	\N
8314	SAUSALITO	10	4430	f	1	\N	\N
8315	TORZALITO	10	4430	f	1	\N	\N
8316	VILLA MAYOR ZABALETA	10	4430	f	1	\N	\N
8317	VIRGILIO TEDIN	10	4434	f	1	\N	\N
8318	ZAPALLITO	10	4430	f	1	\N	\N
8319	ACAMBUCO	10	4568	f	1	\N	\N
8320	AGUARAY	10	4566	f	1	\N	\N
8321	ANTONIO QUIJARRO	10	4552	f	1	\N	\N
8322	ARENAL	10	4560	f	1	\N	\N
8323	BUEN LUGAR	10	4550	f	1	\N	\N
8324	CAMINERA SAN PEDRITO	10	4563	f	1	\N	\N
8325	CAMPAMENTO TABLILLA	10	4563	f	1	\N	\N
8326	CAMPAMENTO VESPUCIO	10	4563	f	1	\N	\N
8327	CAMPICHUELO	10	4552	f	1	\N	\N
8328	CAMPO DURAN	10	4566	f	1	\N	\N
8329	CAMPO LIBRE	10	4554	f	1	\N	\N
8330	COLONIA OTOMANA	10	4550	f	1	\N	\N
8331	CORONEL CORNEJO	10	4552	f	1	\N	\N
8332	CORRALITO	10	4552	f	1	\N	\N
8333	CORZUELA	10	4550	f	1	\N	\N
8334	DRAGONES	10	4554	f	1	\N	\N
8335	EL AGUAY	10	4563	f	1	\N	\N
8336	EL CUCHILLO	10	4550	f	1	\N	\N
8337	EL ESPINILLO	10	4554	f	1	\N	\N
8338	EL RETIRO	10	4550	f	1	\N	\N
8339	EMBARCACION	10	4550	f	1	\N	\N
8340	EMBOSCADA	10	4554	f	1	\N	\N
8341	GENERAL BALLIVIAN	10	4552	f	1	\N	\N
8342	GENERAL ENRIQUE MOSCONI	10	4562	f	1	\N	\N
8343	HICKMANN	10	4554	f	1	\N	\N
8344	ITUYURO	10	4566	f	1	\N	\N
8345	KILOMETRO 1306 FCGB	10	4550	f	1	\N	\N
8346	KILOMETRO 1398	10	4562	f	1	\N	\N
8347	KILOMETRO 1448	10	4564	f	1	\N	\N
8348	LA FORTUNA	10	4550	f	1	\N	\N
8349	LA QUENA	10	4550	f	1	\N	\N
8350	LAS LOMITAS	10	4562	f	1	\N	\N
8351	LOS BALDES	10	4550	f	1	\N	\N
8352	LOTE ESTELA	10	4533	f	1	\N	\N
8353	LUNA MUERTA	10	4554	f	1	\N	\N
8354	MACUETA	10	4566	f	1	\N	\N
8355	MANUELA PEDRAZA	10	4560	f	1	\N	\N
8356	MISION CHAQUE	10	4554	f	1	\N	\N
8357	MISTOLAR	10	4554	f	1	\N	\N
8358	MONTE CARMELO	10	4554	f	1	\N	\N
8359	NUEVO PORVENIR	10	4550	f	1	\N	\N
8360	OTOMANA	10	4550	f	1	\N	\N
8361	EST POCITOS	10	4568	f	1	\N	\N
8362	PASTOR SEVILLOSA	10	4552	f	1	\N	\N
8363	PEDRO LOZANO	10	4554	f	1	\N	\N
8364	PIQUIRENDA	10	4564	f	1	\N	\N
8365	PLUMA DEL PATO	10	4560	f	1	\N	\N
8366	POCOY	10	4552	f	1	\N	\N
8367	POZO BRAVO	10	4554	f	1	\N	\N
8368	PUESTO GRANDE	10	4550	f	1	\N	\N
8369	RECAREDO	10	4563	f	1	\N	\N
8370	RIO CARAPAN	10	4566	f	1	\N	\N
8371	SANTA VICTORIA	10	4550	f	1	\N	\N
8372	SENDA HACHADA ESTACION FCGB	10	4552	f	1	\N	\N
8373	TABACO CIMARRON	10	4554	f	1	\N	\N
8374	TARTAGAL	10	4560	f	1	\N	\N
8375	TOBANTIRENDA	10	4564	f	1	\N	\N
8376	TONONO	10	4560	f	1	\N	\N
8377	TRANQUITAS	10	4552	f	1	\N	\N
8378	VESPUCIO	10	4562	f	1	\N	\N
8379	VILLA SAAVEDRA	10	4560	f	1	\N	\N
8380	YACUY	10	4564	f	1	\N	\N
8381	YARIGUARENDA	10	4560	f	1	\N	\N
8382	ACOSTA	10	4425	f	1	\N	\N
8383	CAMPOS DE ALEMANIA	10	4425	f	1	\N	\N
8384	BODEGUITA	10	4425	f	1	\N	\N
8385	CARAHUASI	10	4425	f	1	\N	\N
8386	CEVILAR	10	4425	f	1	\N	\N
8387	COROPAMPA	10	4425	f	1	\N	\N
8388	DURAZNO	10	4425	f	1	\N	\N
8389	FINCA EL CARMEN	10	4425	f	1	\N	\N
8390	GUACHIPAS	10	4425	f	1	\N	\N
8391	LA COSTA	10	4425	f	1	\N	\N
8392	LA FLORIDA	10	4425	f	1	\N	\N
8393	LA PAMPA	10	4425	f	1	\N	\N
8394	LA POBLACION	10	4425	f	1	\N	\N
8395	LOS CHURQUIS	10	4425	f	1	\N	\N
8396	LOS SAUCES	10	4425	f	1	\N	\N
8397	PAMPA GRANDE	10	4425	f	1	\N	\N
8398	REDONDO	10	4425	f	1	\N	\N
8399	RIO ALEMANIA	10	4425	f	1	\N	\N
8400	SANTA BARBARA	10	4425	f	1	\N	\N
8401	SANTA ELENA	10	4425	f	1	\N	\N
8402	SAUCE	10	4425	f	1	\N	\N
8403	SAUCE REDONDO	10	4425	f	1	\N	\N
8404	TIPA SOLA	10	4425	f	1	\N	\N
8405	ASTILLERO	10	4633	f	1	\N	\N
8406	CANCILLAR	10	4633	f	1	\N	\N
8407	CASA GRANDE	10	4633	f	1	\N	\N
8408	CHIYAYOC	10	4633	f	1	\N	\N
8409	COLANZULI	10	4633	f	1	\N	\N
8410	FINCA SANTIAGO	10	4633	f	1	\N	\N
8411	LAS HIGUERAS	10	4633	f	1	\N	\N
8412	IRUYA	10	4633	f	1	\N	\N
8413	ISLA DE CA	10	4531	f	1	\N	\N
8414	LA HUERTA	10	4633	f	1	\N	\N
8415	MATANCILLAS	10	4633	f	1	\N	\N
8416	MOLINO	10	4644	f	1	\N	\N
8417	MOLLAR	10	4644	f	1	\N	\N
8418	PINAL	10	4633	f	1	\N	\N
8419	RODEO COLORADO	10	4633	f	1	\N	\N
8420	SAN ANTONIO DE IRUYA	10	4633	f	1	\N	\N
8421	SAN ISIDRO DE IRUYA	10	4633	f	1	\N	\N
8422	SAN JUAN	10	4633	f	1	\N	\N
8423	SAN PEDRO DE IRUYA	10	4633	f	1	\N	\N
8424	TIPAYOC	10	4633	f	1	\N	\N
8425	TOROYOC	10	4644	f	1	\N	\N
8426	UCHOGOL	10	4633	f	1	\N	\N
8427	VILLA ALEM	10	4633	f	1	\N	\N
8428	VIZCARRA	10	4644	f	1	\N	\N
8429	VOLCAN HIGUERAS	10	4633	f	1	\N	\N
8430	MOJOTORO	10	4432	f	1	\N	\N
8431	VILLA SAN LORENZO	10	4401	f	1	\N	\N
8432	BARRO NEGRO	10	4415	f	1	\N	\N
8433	EL RODEO	10	4415	f	1	\N	\N
8434	LA POMA	10	4415	f	1	\N	\N
8435	LOMA DE BURRO	10	4415	f	1	\N	\N
8436	MINA SAN ESTEBAN	10	4415	f	1	\N	\N
8437	MINA SAN GUILLERMO	10	4415	f	1	\N	\N
8438	MINA SAN WALTERIO	10	4415	f	1	\N	\N
8439	MINAS VICTORIA	10	4415	f	1	\N	\N
8440	PUEBLO VIEJO	10	4415	f	1	\N	\N
8441	TRIGAL	10	4415	f	1	\N	\N
8442	VILLITAS	10	4415	f	1	\N	\N
8443	ABLOME	10	4421	f	1	\N	\N
8444	AMPASCACHI	10	4421	f	1	\N	\N
8445	BELLA VISTA	10	4421	f	1	\N	\N
8446	CABRA CORRAL DIQUE	10	4421	f	1	\N	\N
8447	CASTA	10	4425	f	1	\N	\N
8448	CORONEL MOLDES	10	4421	f	1	\N	\N
8449	EL ACHERAL	10	4425	f	1	\N	\N
8450	EL CARANCHO	10	4421	f	1	\N	\N
8451	EL CARMEN	10	4421	f	1	\N	\N
8452	ENTRE RIOS	10	4430	f	1	\N	\N
8453	GUALIANA	10	4421	f	1	\N	\N
8454	KILOMETRO 1176 300	10	4421	f	1	\N	\N
8455	LA ARGENTINA	10	4421	f	1	\N	\N
8456	LA ARMONIA	10	4421	f	1	\N	\N
8457	LA BODEGA	10	4421	f	1	\N	\N
8458	LA COSTA	10	4421	f	1	\N	\N
8459	LA VI	10	4425	f	1	\N	\N
8460	LAS CA	10	4421	f	1	\N	\N
8461	LAS LECHUZAS	10	4425	f	1	\N	\N
8462	OSMA	10	4421	f	1	\N	\N
8463	PASO DEL RIO	10	4421	f	1	\N	\N
8464	PE	10	4421	f	1	\N	\N
8465	PIEDRAS MORADAS	10	4421	f	1	\N	\N
8466	PUENTE DE DIAZ	10	4421	f	1	\N	\N
8467	QUISCA LORO	10	4421	f	1	\N	\N
8468	RETIRO	10	4421	f	1	\N	\N
8469	SALADILLO DE OSMA	10	4421	f	1	\N	\N
8470	SAN ANTONIO LA VI	10	4421	f	1	\N	\N
8471	SAN NICOLAS	10	4421	f	1	\N	\N
8472	SAN VICENTE	10	4421	f	1	\N	\N
8473	SAUCE ALEGRE	10	4421	f	1	\N	\N
8474	SEVILLAR	10	4421	f	1	\N	\N
8475	SI	10	4421	f	1	\N	\N
8476	TALAPAMPA	10	4425	f	1	\N	\N
8477	TRES ACEQUIAS	10	4421	f	1	\N	\N
8478	CAIPE	10	4413	f	1	\N	\N
8479	SALAR DEL HOMBRE MUERTO	10	4419	f	1	\N	\N
8480	SALADILLO	10	4415	f	1	\N	\N
8481	SAN ANTONIO DE LOS COBRES	10	4411	f	1	\N	\N
8482	ACHARAS	10	4434	f	1	\N	\N
8483	ALTO DEL MISTOL	10	4446	f	1	\N	\N
8484	ARROCERO ITALIANO	10	4444	f	1	\N	\N
8485	BAJO GRANDE	10	4446	f	1	\N	\N
8486	BALDERRAMA	10	4440	f	1	\N	\N
8487	CAMPO ALEGRE	10	4440	f	1	\N	\N
8488	CAMPO AZUL	10	4440	f	1	\N	\N
8489	CHILCAS	10	4434	f	1	\N	\N
8490	CONCHAS	10	4440	f	1	\N	\N
8491	DURAZNO	10	4440	f	1	\N	\N
8492	EL GALPON	10	4444	f	1	\N	\N
8493	EL GUANACO	10	4440	f	1	\N	\N
8494	EL PARQUE	10	4444	f	1	\N	\N
8495	EL SAUZAL	10	4440	f	1	\N	\N
8496	EL TUNAL	10	4446	f	1	\N	\N
8497	ESTECO EMBARCADERO FCGB	10	4440	f	1	\N	\N
8498	FINCA ARMONIA	10	4444	f	1	\N	\N
8499	FINCA ROCCA	10	4444	f	1	\N	\N
8500	JURAMENTO	10	4434	f	1	\N	\N
8501	LA AGUADITA	10	4440	f	1	\N	\N
8502	LA ARMONIA	10	4444	f	1	\N	\N
8503	LA CARRETERA	10	4446	f	1	\N	\N
8504	LA CUESTITA METAN	10	4434	f	1	\N	\N
8505	LA POBLACION	10	4444	f	1	\N	\N
8506	LA POSTA	10	4434	f	1	\N	\N
8507	LAGUNITA NUEVA POBLACION	10	4446	f	1	\N	\N
8508	LAS ACHERAS	10	4434	f	1	\N	\N
8509	LAS CUESTITAS	10	4434	f	1	\N	\N
8510	LAS DELICIAS	10	4444	f	1	\N	\N
8511	LAS JUNTAS	10	4440	f	1	\N	\N
8512	LOS ROSALES	10	4446	f	1	\N	\N
8513	LUMBRERAS	10	4434	f	1	\N	\N
8514	METAN	10	4440	f	1	\N	\N
8515	METAN VIEJO	10	4441	f	1	\N	\N
8516	MIRAFLORES	10	4434	f	1	\N	\N
8517	NOGALITO	10	4440	f	1	\N	\N
8518	OVEJERIA	10	4444	f	1	\N	\N
8519	PASO DEL DURAZNO	10	4440	f	1	\N	\N
8520	PASTEADERO	10	4440	f	1	\N	\N
8521	PERU	10	4440	f	1	\N	\N
8522	POBLACION DE ORTEGA	10	4444	f	1	\N	\N
8523	POTRERO	10	4446	f	1	\N	\N
8524	PUNTA DEL AGUA	10	4440	f	1	\N	\N
8525	QUESERA	10	4434	f	1	\N	\N
8526	ROSALES	10	4446	f	1	\N	\N
8527	SAN JOSE DE ORQUERAS	10	4446	f	1	\N	\N
8528	SANTA ELENA	10	4440	f	1	\N	\N
8529	SCHNEIDEWIND	10	4440	f	1	\N	\N
8530	SACHA PERA	10	4440	f	1	\N	\N
8531	TALA MUYO	10	4440	f	1	\N	\N
8532	TALAS	10	4446	f	1	\N	\N
8533	TUNALITO	10	4446	f	1	\N	\N
8534	VERA CRUZ	10	4440	f	1	\N	\N
8535	YATASTO	10	4440	f	1	\N	\N
8536	ANGOSTURA	10	4419	f	1	\N	\N
8537	BANDA GRANDE	10	4419	f	1	\N	\N
8538	BREALITO	10	4419	f	1	\N	\N
8539	BURRO YACO	10	4419	f	1	\N	\N
8540	CERRO BRAVO	10	4419	f	1	\N	\N
8541	CERRO DE LA ZORRA VIEJA	10	4419	f	1	\N	\N
8542	CERRO DEL AGUA DE LA FALDA	10	4419	f	1	\N	\N
8543	COLMENAR	10	4419	f	1	\N	\N
8544	COLTE	10	4419	f	1	\N	\N
8545	CORRIDA DE CORI	10	4419	f	1	\N	\N
8546	DIAMANTE	10	4419	f	1	\N	\N
8547	EL BREALITO	10	4419	f	1	\N	\N
8548	EL CHURCAL	10	4419	f	1	\N	\N
8549	ESQUINA	10	4419	f	1	\N	\N
8550	HUMANAS	10	4419	f	1	\N	\N
8551	LURACATAO	10	4419	f	1	\N	\N
8552	MOLINOS	10	4419	f	1	\N	\N
8553	PE	10	4419	f	1	\N	\N
8554	SAN JOSE DE COLTE	10	4419	f	1	\N	\N
8555	SECLANTAS ADENTRO	10	4419	f	1	\N	\N
8556	SECLANTAS	10	4419	f	1	\N	\N
8557	TACUIL	10	4419	f	1	\N	\N
8558	TOMUCO	10	4419	f	1	\N	\N
8559	VOLCAN AZUFRE	10	4419	f	1	\N	\N
8560	AGUAS BLANCAS	10	4531	f	1	\N	\N
8561	ALGARROBAL	10	4534	f	1	\N	\N
8562	ANGEL PEREDO	10	4533	f	1	\N	\N
8563	ANGELICA	10	4533	f	1	\N	\N
8564	ARBOL SOLO	10	4534	f	1	\N	\N
8565	ARENALES	10	4535	f	1	\N	\N
8566	CHAGUARAL	10	4537	f	1	\N	\N
8567	COLONIA SANTA ROSA	10	4531	f	1	\N	\N
8568	POZO DEL CUINCO	10	4542	f	1	\N	\N
8569	EL MISTOL	10	4534	f	1	\N	\N
8570	EL QUIMILAR CARBONCITO	10	4534	f	1	\N	\N
8571	EL TABACAL	10	4533	f	1	\N	\N
8572	ESTEBAN DE URIZAR	10	4537	f	1	\N	\N
8573	HIPOLITO YRIGOYEN	10	4533	f	1	\N	\N
8574	INGENIO SAN MARTIN	10	4533	f	1	\N	\N
8575	JERONIMO MATORRAS	10	4537	f	1	\N	\N
8576	KILOMETRO 1281	10	4534	f	1	\N	\N
8577	KILOMETRO 1291	10	4534	f	1	\N	\N
8578	KILOMETRO 1280	10	4534	f	1	\N	\N
8579	KILOMETRO 1298	10	4533	f	1	\N	\N
8580	LA ESTRELLA	10	4537	f	1	\N	\N
8581	LAS VARAS	10	4534	f	1	\N	\N
8582	MANUEL ELORDI	10	4550	f	1	\N	\N
8583	MARIA LUISA	10	4533	f	1	\N	\N
8584	MARTINEZ DEL TINEO	10	4537	f	1	\N	\N
8585	ORAN	10	4530	f	1	\N	\N
8586	PARANI	10	4530	f	1	\N	\N
8587	PICHANAL	10	4534	f	1	\N	\N
8588	PIEDRA DEL POTRILLO	10	4530	f	1	\N	\N
8589	PIZARRO	10	4534	f	1	\N	\N
8590	POZO AZUL	10	4530	f	1	\N	\N
8591	POZO CERCADO	10	4535	f	1	\N	\N
8592	PUESTO DEL MEDIO	10	4534	f	1	\N	\N
8593	RIO COLORADO	10	4530	f	1	\N	\N
8594	RIO DE LAS PIEDRAS	10	4530	f	1	\N	\N
8595	RIO PESCADO	10	4530	f	1	\N	\N
8596	SAN ANDRES	10	4530	f	1	\N	\N
8597	SAN ANTONIO	10	4530	f	1	\N	\N
8598	SAN BERNARDO	10	4530	f	1	\N	\N
8599	SAN IGNACIO	10	4530	f	1	\N	\N
8600	SAN RAMON DE LA NUEVA ORAN	10	4530	f	1	\N	\N
8601	SANTA CRUZ	10	4531	f	1	\N	\N
8602	SANTA MARINA	10	4542	f	1	\N	\N
8603	SANTA ROSA	10	4534	f	1	\N	\N
8604	SAUCELITO	10	4538	f	1	\N	\N
8605	SOLEDAD	10	4530	f	1	\N	\N
8606	TABACAL INGENIO	10	4533	f	1	\N	\N
8607	TRES POZOS	10	4530	f	1	\N	\N
8608	URUNDEL	10	4542	f	1	\N	\N
8609	YACARA	10	4534	f	1	\N	\N
8610	YUCHAN	10	4537	f	1	\N	\N
8611	AGUAS MUERTAS	10	4535	f	1	\N	\N
8612	ALGARROBAL	10	4535	f	1	\N	\N
8613	ALTO DE LA SIERRA	10	4561	f	1	\N	\N
8614	ALTO VERDE	10	4535	f	1	\N	\N
8615	AMBERES	10	4561	f	1	\N	\N
8616	BELGRANO FORTIN 2	10	4535	f	1	\N	\N
8617	BELLA VISTA	10	4535	f	1	\N	\N
8618	CAMPO ARGENTINO	10	4535	f	1	\N	\N
8619	CAPITAN JUAN PAGE	10	4554	f	1	\N	\N
8620	EL DESTIERRO	10	4535	f	1	\N	\N
8621	EL SOLDADITO	10	4535	f	1	\N	\N
8622	EL TUNALITO	10	4535	f	1	\N	\N
8623	FORTIN FRIAS	10	4535	f	1	\N	\N
8624	GENERAL GUEMES	10	4430	f	1	\N	\N
8625	HITO 1	10	4561	f	1	\N	\N
8626	LA CANCHA	10	4535	f	1	\N	\N
8627	LA CHINA	10	4561	f	1	\N	\N
8628	LA ESQUINITA	10	4535	f	1	\N	\N
8629	LA MONTA	10	4535	f	1	\N	\N
8630	PUESTO LA PAZ	10	4561	f	1	\N	\N
8631	LA TABLADA	10	4535	f	1	\N	\N
8632	LA UNION	10	4535	f	1	\N	\N
8633	LAS BOLSAS	10	4535	f	1	\N	\N
8634	LAS CA	10	4535	f	1	\N	\N
8635	LAS CONCHAS	10	4535	f	1	\N	\N
8636	LAS LLAVES	10	4535	f	1	\N	\N
8637	LOS BLANCOS	10	4554	f	1	\N	\N
8638	LOS RANCHILLOS	10	4554	f	1	\N	\N
8639	MARTIN GARCIA	10	4535	f	1	\N	\N
8640	MEDIA LUNA	10	4554	f	1	\N	\N
8641	MISION LA PAZ	10	4561	f	1	\N	\N
8642	MISTOL MAREADO	10	4554	f	1	\N	\N
8643	MOLLINEDO	10	4535	f	1	\N	\N
8644	CNEL JUAN SOLA EST MORILLO	10	4554	f	1	\N	\N
8645	PALMARCITO	10	4535	f	1	\N	\N
8646	PARAISO	10	4535	f	1	\N	\N
8647	PASO EL MILAGRO SAN ANICETO	10	4535	f	1	\N	\N
8648	PORONGAL	10	4535	f	1	\N	\N
8649	POZO DEL PATO	10	4535	f	1	\N	\N
8650	POZO DEL ZORRO	10	4535	f	1	\N	\N
8651	POZO VERDE	10	4535	f	1	\N	\N
8652	PUESTO DE LA VIUDA	10	4535	f	1	\N	\N
8653	RESISTENCIA	10	4554	f	1	\N	\N
8654	RIVADAVIA	10	4535	f	1	\N	\N
8655	SAN BERNARDO	10	4561	f	1	\N	\N
8656	SAN ISIDRO	10	4535	f	1	\N	\N
8657	SAN JOAQUIN	10	4535	f	1	\N	\N
8658	SAN PATRICIO	10	4554	f	1	\N	\N
8659	SANTA CLARA	10	4554	f	1	\N	\N
8660	SANTA MARIA	10	4561	f	1	\N	\N
8661	SANTA VICTORIA ESTE	10	4561	f	1	\N	\N
8662	SANTO DOMINGO	10	4535	f	1	\N	\N
8663	SURI PINTADO	10	4554	f	1	\N	\N
8664	EL TALA	10	4126	f	1	\N	\N
8665	TRES POZOS	10	4554	f	1	\N	\N
8666	VICTORICA	10	4535	f	1	\N	\N
8667	VILLA PETRONA	10	4535	f	1	\N	\N
8668	ALMONA	10	4421	f	1	\N	\N
8669	ANTILLA	10	4193	f	1	\N	\N
8670	LAS MERCEDES	10	4193	f	1	\N	\N
8671	SALVADOR MAZZA	10	4568	f	1	\N	\N
8672	ROSARIO DE LA FRONTERA	10	4190	f	1	\N	\N
8673	SAN PEDRO	10	4193	f	1	\N	\N
8674	SANTA MARIA	10	4193	f	1	\N	\N
8675	CACHI	10	4409	f	1	\N	\N
8676	CAMPO QUIJANO	10	4407	f	1	\N	\N
8677	EL POTRERO	10	4405	f	1	\N	\N
8678	LA SILLETA	10	4407	f	1	\N	\N
8679	ROSARIO DE LERMA	10	4405	f	1	\N	\N
8680	AMBLAYO	10	4425	f	1	\N	\N
8681	ANGASTACO	10	4427	f	1	\N	\N
8682	ANIMANA	10	4427	f	1	\N	\N
8683	BARRIAL	10	4427	f	1	\N	\N
8684	BUENA VISTA	10	4427	f	1	\N	\N
8685	CORRALITO	10	4427	f	1	\N	\N
8686	JACIMANA	10	4427	f	1	\N	\N
8687	LA ARCADIA	10	4427	f	1	\N	\N
8688	LA VI	10	4427	f	1	\N	\N
8689	LOS SAUCES	10	4427	f	1	\N	\N
8690	MONTE VIEJO	10	4427	f	1	\N	\N
8691	PAYOGASTILLA	10	4427	f	1	\N	\N
8692	PUCARA	10	4427	f	1	\N	\N
8693	SAN ANTONIO	10	4427	f	1	\N	\N
8694	SAN CARLOS	10	4427	f	1	\N	\N
8695	SAN FELIPE	10	4427	f	1	\N	\N
8696	SAN LUCAS	10	4427	f	1	\N	\N
8697	SAN RAFAEL	10	4427	f	1	\N	\N
8698	SANTA ROSA	10	4427	f	1	\N	\N
8699	SIMBOLAR	10	4427	f	1	\N	\N
8700	TONCO	10	4415	f	1	\N	\N
8701	ACOYTE	10	4651	f	1	\N	\N
8702	BACOYA	10	4644	f	1	\N	\N
8703	BARITU	10	4651	f	1	\N	\N
8704	HORNILLOS	10	4651	f	1	\N	\N
8705	LA FALDA	10	4651	f	1	\N	\N
8706	LIZOITE	10	4651	f	1	\N	\N
8707	LOS TOLDOS	10	4531	f	1	\N	\N
8708	MESON	10	4651	f	1	\N	\N
8709	NAZARENO	10	4651	f	1	\N	\N
8710	PAL TOLCO	10	4651	f	1	\N	\N
8711	PAPA CHACRA	10	4651	f	1	\N	\N
8712	PASCALLA	10	4651	f	1	\N	\N
8713	PUNCA VISCANA	10	4651	f	1	\N	\N
8714	PUCARA	10	4651	f	1	\N	\N
8715	PUESTO	10	4651	f	1	\N	\N
8716	RODEO PAMPA	10	4651	f	1	\N	\N
8717	SAN FELIPE	10	4651	f	1	\N	\N
8718	SAN FRANCISCO	10	4651	f	1	\N	\N
8719	SAN JUAN DE ORO	10	4651	f	1	\N	\N
8720	SAN LEON	10	4651	f	1	\N	\N
8721	SANTA CRUZ	10	4651	f	1	\N	\N
8722	SANTA VICTORIA OESTE	10	4651	f	1	\N	\N
8723	SOLEDAD	10	4651	f	1	\N	\N
8724	TRIGO HUAYCO	10	4651	f	1	\N	\N
8725	TUCTUCA	10	4651	f	1	\N	\N
8726	AGUA NEGRA	15	4101	f	1	\N	\N
8727	ALTA GRACIA DE VILLA BURRUYACU	15	4101	f	1	\N	\N
8728	ANGOSTURA	15	4117	f	1	\N	\N
8729	ANTA CHICA	15	4187	f	1	\N	\N
8730	ANTILLAS	15	4119	f	1	\N	\N
8731	ASERRADERO	15	4101	f	1	\N	\N
8732	CA	15	4119	f	1	\N	\N
8733	CA	15	4117	f	1	\N	\N
8734	CA	15	4119	f	1	\N	\N
8735	CA	15	4101	f	1	\N	\N
8736	CA	15	4101	f	1	\N	\N
8737	CEJA POZO	15	4187	f	1	\N	\N
8738	CHABELA	15	4117	f	1	\N	\N
8739	CHA	15	4117	f	1	\N	\N
8740	CHA	15	4117	f	1	\N	\N
8741	CHILCA	15	4119	f	1	\N	\N
8742	COLONIA LOS HILLS	15	4101	f	1	\N	\N
8743	COLONIA NRO 2	15	4119	f	1	\N	\N
8744	COLONIA SAN RAMON	15	4101	f	1	\N	\N
8745	CORTADERAS	15	4195	f	1	\N	\N
8746	COSSIO	15	4119	f	1	\N	\N
8747	CUCHILLAS	15	4101	f	1	\N	\N
8748	EL BACHI	15	4187	f	1	\N	\N
8749	EL BARCO	15	4119	f	1	\N	\N
8750	EL CAJON	15	4119	f	1	\N	\N
8751	EL CHA	15	4117	f	1	\N	\N
8752	EL CHORRO	15	4119	f	1	\N	\N
8753	EL ESPINILLO	15	4117	f	1	\N	\N
8754	EL MUTUL	15	4101	f	1	\N	\N
8755	EL NARANJO	15	4117	f	1	\N	\N
8756	EL OBRAJE	15	4119	f	1	\N	\N
8757	EL PUESTITO	15	4119	f	1	\N	\N
8758	EL PUESTO DEL MEDIO	15	4187	f	1	\N	\N
8759	EL RODEO	15	4119	f	1	\N	\N
8760	EL SAUZAL	15	4151	f	1	\N	\N
8761	EL TAJAMAR	15	4119	f	1	\N	\N
8762	EL TIMBO NUEVO	15	4101	f	1	\N	\N
8763	EL ZAPALLAR	15	4119	f	1	\N	\N
8764	GARMENDIA	15	4187	f	1	\N	\N
8765	GOBERNADOR PIEDRABUENA	15	4187	f	1	\N	\N
8766	JAGUEL	15	4119	f	1	\N	\N
8767	KILOMETRO 37	15	4119	f	1	\N	\N
8768	LA ARGENTINA	15	4119	f	1	\N	\N
8769	LA CA	15	4119	f	1	\N	\N
8770	LA CIENAGA	15	4101	f	1	\N	\N
8771	LA CRUZ	15	4119	f	1	\N	\N
8772	LA FLORIDA	15	4195	f	1	\N	\N
8773	LA PUERTA	15	4101	f	1	\N	\N
8774	LA RAMADA	15	4119	f	1	\N	\N
8775	LA RAMADA DE ABAJO	15	4119	f	1	\N	\N
8776	LA SALA	15	4119	f	1	\N	\N
8777	LAGUNA DE ROBLES	15	4119	f	1	\N	\N
8778	LAS COLAS	15	4195	f	1	\N	\N
8779	LAS PECHOSAS	15	4119	f	1	\N	\N
8780	LAS ZANJAS	15	4119	f	1	\N	\N
8781	LEO HUASI	15	4101	f	1	\N	\N
8782	LOMA GRANDE	15	4119	f	1	\N	\N
8783	LOS CHORRILLOS	15	4119	f	1	\N	\N
8784	LOS HILOS	15	4101	f	1	\N	\N
8785	LUJAN	15	4187	f	1	\N	\N
8786	MACOMITA	15	4117	f	1	\N	\N
8787	MARI	15	4117	f	1	\N	\N
8788	MATUL	15	4101	f	1	\N	\N
8789	MEDINA	15	4101	f	1	\N	\N
8790	MOJON	15	4115	f	1	\N	\N
8791	MONTE CRISTO	15	4187	f	1	\N	\N
8792	NIO VILLA PADRE MONTI	15	4101	f	1	\N	\N
8793	NOGALITO	15	4101	f	1	\N	\N
8794	NUEVA ROSA	15	4101	f	1	\N	\N
8795	OJO	15	4101	f	1	\N	\N
8796	PACARA MARCADO	15	4119	f	1	\N	\N
8797	PAJA COLORADA	15	4187	f	1	\N	\N
8798	PALOMITAS	15	4119	f	1	\N	\N
8799	PAMPA POZO	15	4242	f	1	\N	\N
8800	PASO DE LA PATRIA	15	4187	f	1	\N	\N
8801	POZO CAVADO	15	4162	f	1	\N	\N
8802	POZO DEL ALGARROBO	15	4119	f	1	\N	\N
8803	POZO GRANDE	15	4195	f	1	\N	\N
8804	POZO HONDO	15	4117	f	1	\N	\N
8805	POZO LARGO	15	4195	f	1	\N	\N
8806	PUERTA ALEGRE	15	4187	f	1	\N	\N
8807	PUERTA VIEJA	15	4101	f	1	\N	\N
8808	PUESTO DE LOS VALDES	15	4149	f	1	\N	\N
8809	PUESTO DE UNCOS	15	4119	f	1	\N	\N
8810	REQUELME	15	4119	f	1	\N	\N
8811	RIO DEL NIO	15	4119	f	1	\N	\N
8812	RIO LORO	15	4101	f	1	\N	\N
8813	RODEO TORO	15	4119	f	1	\N	\N
8814	ROSARIO	15	4187	f	1	\N	\N
8815	SALADILLO	15	4146	f	1	\N	\N
8816	SAN ARTURO	15	4187	f	1	\N	\N
8817	SAN CARLOS	15	4186	f	1	\N	\N
8818	SAN EUSEBIO	15	4119	f	1	\N	\N
8819	SAN FEDERICO	15	4187	f	1	\N	\N
8820	SAN IGNACIO	15	4178	f	1	\N	\N
8821	SAN JOSE	15	4124	f	1	\N	\N
8822	SAN JOSE DE MACOMITA	15	4117	f	1	\N	\N
8823	SAN MIGUEL	15	4119	f	1	\N	\N
8824	SAN PATRICIO	15	4119	f	1	\N	\N
8825	SAN PEDRO	15	4187	f	1	\N	\N
8826	SAN RAMON	15	4149	f	1	\N	\N
8827	SANTA ROSA	15	4119	f	1	\N	\N
8828	SANTA TERESA	15	4117	f	1	\N	\N
8829	7 DE ABRIL	15	4195	f	1	\N	\N
8830	SINQUEAL	15	4119	f	1	\N	\N
8831	SUNCHAL	15	4101	f	1	\N	\N
8832	SURIYACU	15	4195	f	1	\N	\N
8833	TACO	15	4117	f	1	\N	\N
8834	TACO PALTA	15	4117	f	1	\N	\N
8835	TALA BAJADA	15	4195	f	1	\N	\N
8836	TALA POZO	15	4119	f	1	\N	\N
8837	TAQUELLO	15	4117	f	1	\N	\N
8838	TARUCA PAMPA	15	4119	f	1	\N	\N
8839	TIMBO NUEVO	15	4101	f	1	\N	\N
8840	TIMBO VIEJO	15	4101	f	1	\N	\N
8841	TINAJEROS	15	4187	f	1	\N	\N
8842	TRANQUITAS	15	4101	f	1	\N	\N
8843	TRES SARGENTOS	15	4101	f	1	\N	\N
8844	TUSCAL REDONDO	15	4186	f	1	\N	\N
8845	URIZAR	15	4187	f	1	\N	\N
8846	UTURUNO	15	4187	f	1	\N	\N
8847	VACAHUASI	15	4101	f	1	\N	\N
8848	VILLA BENJAMIN ARAOZ	15	4119	f	1	\N	\N
8849	VILLA BURRUYACU	15	4119	f	1	\N	\N
8850	VILLA COLMENA	15	4103	f	1	\N	\N
8851	VILLA DE LOS BRITOS	15	4101	f	1	\N	\N
8852	VILLA DESIERTO DE LUZ	15	4187	f	1	\N	\N
8853	VILLA EL BACHE	15	4187	f	1	\N	\N
8854	VILLA EL RETIRO	15	4187	f	1	\N	\N
8855	VILLA LA SOLEDAD	15	4187	f	1	\N	\N
8856	VILLA LA TUNA	15	4187	f	1	\N	\N
8857	VILLA MARIA	15	4187	f	1	\N	\N
8858	VILLA MERCEDES	15	4187	f	1	\N	\N
8859	VILLA MONTE CRISTO	15	4187	f	1	\N	\N
8860	VILLA NUEVA	15	4162	f	1	\N	\N
8861	VILLA PADRE MONTI	15	4101	f	1	\N	\N
8862	VILLA ROSA	15	4101	f	1	\N	\N
8863	VILLA SAN ANTONIO	15	4187	f	1	\N	\N
8864	VIRGINIA	15	4186	f	1	\N	\N
8865	ESTACION EXPERIMENTAL AGRICOLA	15	4101	f	1	\N	\N
8866	ESTACION SUPERIOR AGRICOLA	15	4101	f	1	\N	\N
8867	GOBERNADOR NOUGES	15	4111	f	1	\N	\N
8868	KILOMETRO 792	15	4105	f	1	\N	\N
8869	NUEVOS MATADEROS	15	4109	f	1	\N	\N
8870	SAN MIGUEL DE TUCUMAN	15	4000	t	1	\N	\N
8871	VILLA ZENON SANTILLAN	15	4000	f	1	\N	\N
8872	ALPACHIRI	15	4149	f	1	\N	\N
8873	ALTO VERDE	15	4153	f	1	\N	\N
8874	ARCADIA	15	4147	f	1	\N	\N
8875	BAJO DE LOS SUELDOS	15	4151	f	1	\N	\N
8876	BARRIO BELGRANO	15	4146	f	1	\N	\N
8877	BELICHA HUAICO	15	4149	f	1	\N	\N
8878	CARRETA QUEMADA	15	4146	f	1	\N	\N
8879	COCHUNA	15	4149	f	1	\N	\N
8880	COLONIA FARA	15	4147	f	1	\N	\N
8881	COLONIA HUMAITA PRIMERA	15	4151	f	1	\N	\N
8882	COLONIA JUAN JOSE IRAMAIN	15	4147	f	1	\N	\N
8883	COLONIA PEDRO LEON CORNET	15	4147	f	1	\N	\N
8884	CONCEPCION	15	4146	f	1	\N	\N
8885	CORTADERAS	15	4153	f	1	\N	\N
8886	CUESTA DE CHILCA	15	4146	f	1	\N	\N
8887	EL CEIBAL	15	4153	f	1	\N	\N
8888	EL MILAGRO	15	4151	f	1	\N	\N
8889	EL MISTOLAR	15	4174	f	1	\N	\N
8890	EL MOLINO	15	4149	f	1	\N	\N
8891	EL PORVENIR	15	4151	f	1	\N	\N
8892	EL POTRERILLO	15	4149	f	1	\N	\N
8893	EL POTRERO	15	4146	f	1	\N	\N
8894	FINCA ENTRE RIOS	15	4151	f	1	\N	\N
8895	GASTONA	15	4149	f	1	\N	\N
8896	GASTONILLA	15	4147	f	1	\N	\N
8897	HUMAITA 1	15	4151	f	1	\N	\N
8898	HUMAITA 2	15	4151	f	1	\N	\N
8899	ILTICO	15	4146	f	1	\N	\N
8900	INGENIO LA CORONA	15	4146	f	1	\N	\N
8901	INGENIO LA TRINIDAD	15	4151	f	1	\N	\N
8902	JAYA	15	4149	f	1	\N	\N
8903	KILOMETRO 1185	15	4174	f	1	\N	\N
8904	KILOMETRO 66	15	4146	f	1	\N	\N
8905	LA CALERA	15	4158	f	1	\N	\N
8906	LA ESPERANZA	15	4151	f	1	\N	\N
8907	LA HIGUERA	15	4122	f	1	\N	\N
8908	LA TRINIDAD	15	4151	f	1	\N	\N
8909	LAGARTE	15	4174	f	1	\N	\N
8910	LAS ANIMAS	15	4149	f	1	\N	\N
8911	LAS FALDAS	15	4147	f	1	\N	\N
8912	LAS LEGUAS	15	4149	f	1	\N	\N
8913	LESCANO	15	4146	f	1	\N	\N
8914	LOS GUCHEA	15	4151	f	1	\N	\N
8915	LOS TIMBRES	15	4147	f	1	\N	\N
8916	LOS VEGA	15	4146	f	1	\N	\N
8917	MARIA LUISA	15	4174	f	1	\N	\N
8918	MEDINAS	15	4151	f	1	\N	\N
8919	MEMBRILLO	15	4146	f	1	\N	\N
8920	MOLINOS	15	4151	f	1	\N	\N
8921	MONTE RICO	15	4152	f	1	\N	\N
8922	POSTA	15	4157	f	1	\N	\N
8923	RESCATE	15	4174	f	1	\N	\N
8924	RIO SECO KILOMETRO 1207	15	4174	f	1	\N	\N
8925	RODEO GRANDE	15	4174	f	1	\N	\N
8926	ROSARIO OESTE	15	4151	f	1	\N	\N
8927	SAN JOSE	15	4146	f	1	\N	\N
8928	SAN RAMON CHICLIGASTA	15	4149	f	1	\N	\N
8929	SUD DE SANDOVALES	15	4174	f	1	\N	\N
8930	SURIYACO	15	4174	f	1	\N	\N
8931	VILLA ALVEAR	15	4146	f	1	\N	\N
8932	VILLA CAROLINA	15	4147	f	1	\N	\N
8933	VILLA LA TRINIDAD	15	4151	f	1	\N	\N
8934	YUCUMANITA	15	4151	f	1	\N	\N
8935	AGUA DULCE	15	4115	f	1	\N	\N
8936	ALABAMA	15	4117	f	1	\N	\N
8937	ALDERETES	15	4178	f	1	\N	\N
8938	ALTO NUESTRA SE	15	4109	f	1	\N	\N
8939	ARBOL SOLO	15	4178	f	1	\N	\N
8940	BANDA DEL RIO SALI	15	4109	f	1	\N	\N
8941	BARRIO BELGRANO	15	4109	f	1	\N	\N
8942	BLANCO POZO	15	4178	f	1	\N	\N
8943	BOCA DEL TIGRE	15	4178	f	1	\N	\N
8944	CAMPO LA FLOR	15	4178	f	1	\N	\N
8945	CA	15	4186	f	1	\N	\N
8946	CARBON POZO	15	4111	f	1	\N	\N
8947	CAROLINAS BAJAS	15	4117	f	1	\N	\N
8948	CASA ROSADA	15	4178	f	1	\N	\N
8949	CEJAS DE BE	15	4178	f	1	\N	\N
8950	CEVIL POZO	15	4178	f	1	\N	\N
8951	CHA	15	4117	f	1	\N	\N
8952	COHIGAC	15	4178	f	1	\N	\N
8953	COLMENA LOLITA	15	4182	f	1	\N	\N
8954	COLOMBRES	15	4111	f	1	\N	\N
8955	COLONIA LOLITA NORTE	15	4182	f	1	\N	\N
8956	CRUZ DEL NORTE ESTACION FCGM	15	4178	f	1	\N	\N
8957	DELFIN GALLO	15	4117	f	1	\N	\N
8958	EL BRACHO	15	4111	f	1	\N	\N
8959	EL CEVILAR COLOMBRES	15	4111	f	1	\N	\N
8960	EL COCHUCHAL	15	4117	f	1	\N	\N
8961	EL NARANJITO	15	4115	f	1	\N	\N
8962	EL PARAISO	15	4117	f	1	\N	\N
8963	EL PUERTO	15	4178	f	1	\N	\N
8964	EL PUESTO	15	4178	f	1	\N	\N
8965	EL RINCON	15	4186	f	1	\N	\N
8966	EMPALME AGUA DULCE	15	4178	f	1	\N	\N
8967	FAVORINA	15	4115	f	1	\N	\N
8968	FINCA ELISA	15	4111	f	1	\N	\N
8969	FINCA MAYO	15	4182	f	1	\N	\N
8970	LA FAVORITA	15	4178	f	1	\N	\N
8971	LA FLOR	15	4178	f	1	\N	\N
8972	LA FLORIDA	15	4117	f	1	\N	\N
8973	LA LIBERTAD	15	4186	f	1	\N	\N
8974	LA MARAVILLA	15	4124	f	1	\N	\N
8975	LA TALA	15	4178	f	1	\N	\N
8976	LAPACHITOS	15	4186	f	1	\N	\N
8977	LAS CEJAS	15	4186	f	1	\N	\N
8978	LAS MERCEDES	15	4111	f	1	\N	\N
8979	LAS PALOMITAS	15	4178	f	1	\N	\N
8980	LAS PIEDRITAS	15	4178	f	1	\N	\N
8981	LASTENIA	15	4111	f	1	\N	\N
8982	LOLITA	15	4182	f	1	\N	\N
8983	LOS GODOS	15	4117	f	1	\N	\N
8984	LOS GODOY	15	4186	f	1	\N	\N
8985	LOS GUTIERREZ	15	4178	f	1	\N	\N
8986	LOS HARDOY	15	4186	f	1	\N	\N
8987	LOS PEREYRA	15	4178	f	1	\N	\N
8988	LOS PEREZ	15	4117	f	1	\N	\N
8989	LOS PORCELES	15	4111	f	1	\N	\N
8990	LOS RALOS	15	4182	f	1	\N	\N
8991	LOS VALLISTOS	15	4109	f	1	\N	\N
8992	LOS VILLAGRA	15	4111	f	1	\N	\N
8993	LUISIANA ESTACION FCGM	15	4117	f	1	\N	\N
8994	LUJAN	15	4117	f	1	\N	\N
8995	MAYO	15	4182	f	1	\N	\N
8996	MONTE LARGO	15	4117	f	1	\N	\N
8997	MOYA	15	4117	f	1	\N	\N
8998	NUEVO PUEBLO LA FLORIDA	15	4117	f	1	\N	\N
8999	PACARA	15	4111	f	1	\N	\N
9000	PACARA PINTADO	15	4111	f	1	\N	\N
9001	PALMAS REDONDAS	15	4178	f	1	\N	\N
9002	POLITO	15	4111	f	1	\N	\N
9003	POZO LAPACHO	15	4186	f	1	\N	\N
9004	PUENTE RIO SALI	15	4109	f	1	\N	\N
9005	RANCHILLOS	15	4178	f	1	\N	\N
9006	RANCHILLOS VIEJOS	15	4178	f	1	\N	\N
9007	RETIRO	15	4111	f	1	\N	\N
9008	SAN AGUSTIN	15	4186	f	1	\N	\N
9009	SAN ANTONIO	15	4115	f	1	\N	\N
9010	SAN JOSE	15	4186	f	1	\N	\N
9011	SAN MIGUEL	15	4178	f	1	\N	\N
9012	SAN MIGUELITO	15	4178	f	1	\N	\N
9013	SAN PEDRO	15	4117	f	1	\N	\N
9014	SAN PEREYRA	15	4182	f	1	\N	\N
9015	SAN VICENTE	15	4178	f	1	\N	\N
9016	SANTA LUISA	15	4186	f	1	\N	\N
9017	SANTILLAN	15	4186	f	1	\N	\N
9018	VILLA TERCERA	15	4182	f	1	\N	\N
9019	GUANACO MUERTO	15	4178	f	1	\N	\N
9020	GUZMAN ESTACION FCGB	15	4117	f	1	\N	\N
9021	INGENIO CONCEPCION	15	4109	f	1	\N	\N
9022	INGENIO CRUZ ALTA	15	4184	f	1	\N	\N
9023	INGENIO LA FLORIDA	15	4117	f	1	\N	\N
9024	INGENIO SAN JUAN	15	4109	f	1	\N	\N
9025	AGUA AZUL	15	4132	f	1	\N	\N
9026	ARROYO DE LA CRUZ	15	4132	f	1	\N	\N
9027	BUEN RETIRO	15	4132	f	1	\N	\N
9028	CAMPO HERRERA	15	4105	f	1	\N	\N
9029	CA	15	4129	f	1	\N	\N
9030	CARRICHANGO	15	4132	f	1	\N	\N
9031	COLONIA EL SUNCHAL	15	4168	f	1	\N	\N
9032	COLONIA MARIA ELENA	15	4129	f	1	\N	\N
9033	COLONIA SANTA CLARA	15	4132	f	1	\N	\N
9034	EL CARMEN	15	4128	f	1	\N	\N
9035	EL CEIBAL	15	4105	f	1	\N	\N
9036	EL CRUCE	15	4132	f	1	\N	\N
9037	EL MOYAR	15	4168	f	1	\N	\N
9038	EL OBRAJE	15	4129	f	1	\N	\N
9039	ENTRE RIOS	15	4166	f	1	\N	\N
9040	FAMAILLA	15	4132	f	1	\N	\N
9041	FINCA PEREYRA	15	4132	f	1	\N	\N
9042	FINCA TULIO	15	4168	f	1	\N	\N
9043	INGENIO LULES	15	4129	f	1	\N	\N
9044	INVERNADA	15	4132	f	1	\N	\N
9045	KILOMETRO 102	15	4132	f	1	\N	\N
9046	KILOMETRO 5	15	4166	f	1	\N	\N
9047	KILOMETRO 99	15	4134	f	1	\N	\N
9048	LA AGUADITA	15	4101	f	1	\N	\N
9049	LA BANDA	15	4133	f	1	\N	\N
9050	LA CAPILLA	15	4128	f	1	\N	\N
9051	LA FRONTERITA	15	4132	f	1	\N	\N
9052	LA RINCONADA PARADA	15	4107	f	1	\N	\N
9053	LAS BANDERITAS	15	4132	f	1	\N	\N
9054	LAS MORERAS	15	4128	f	1	\N	\N
9055	LAS TABLAS	15	4129	f	1	\N	\N
9056	LAURELES	15	4132	f	1	\N	\N
9057	MALVINAS	15	4129	f	1	\N	\N
9058	MANANTIAL DE OVANTA	15	4105	f	1	\N	\N
9059	MERCEDES	15	4128	f	1	\N	\N
9060	MONTE GRANDE	15	4133	f	1	\N	\N
9061	NUEVA BAVIERA	15	4132	f	1	\N	\N
9062	OBRAJE	15	4129	f	1	\N	\N
9063	PADILLA	15	4133	f	1	\N	\N
9064	POTRERO	15	4129	f	1	\N	\N
9065	PUERTAS GRANDES	15	4168	f	1	\N	\N
9066	PUNTA DEL MONTE	15	4129	f	1	\N	\N
9067	QUEBRADA DE LULES	15	4129	f	1	\N	\N
9068	RIO LULES	15	4166	f	1	\N	\N
9069	SAN FELIPE	15	4166	f	1	\N	\N
9070	SAN GABRIEL DEL MONTE	15	4132	f	1	\N	\N
9071	SAN JENARO	15	4129	f	1	\N	\N
9072	SAN JOSE DE BUENA VISTA	15	4132	f	1	\N	\N
9073	SAN JOSE DE LULES	15	4128	f	1	\N	\N
9074	SAN LUIS	15	4132	f	1	\N	\N
9075	SAUCE HUACHO	15	4132	f	1	\N	\N
9076	TRES ALMACENES	15	4132	f	1	\N	\N
9077	25 DE MAYO	15	4242	f	1	\N	\N
9078	9 DE JULIO	15	4242	f	1	\N	\N
9079	ALONGO	15	4161	f	1	\N	\N
9080	AMUNPA	15	4176	f	1	\N	\N
9081	ARBOLES GRANDES	15	4176	f	1	\N	\N
9082	BARRANCAS	15	4176	f	1	\N	\N
9083	BELTRAN	15	4242	f	1	\N	\N
9084	CAMPO GRANDE	15	4159	f	1	\N	\N
9085	CAMPO LA CRUZ	15	4161	f	1	\N	\N
9086	CASA VIEJA	15	4162	f	1	\N	\N
9087	CHALCHACITO	15	4242	f	1	\N	\N
9088	CHILCA	15	4242	f	1	\N	\N
9089	COCO	15	4242	f	1	\N	\N
9090	DURAZNO	15	4242	f	1	\N	\N
9091	EL PARAISO	15	4242	f	1	\N	\N
9092	EL PUESTITO	15	4242	f	1	\N	\N
9093	EL QUEBRACHITO	15	4242	f	1	\N	\N
9094	EL SESTEADERO	15	4242	f	1	\N	\N
9095	EL TOSTADO	15	4242	f	1	\N	\N
9096	ENCRUCIJADA	15	4242	f	1	\N	\N
9097	ESCOBAS	15	4159	f	1	\N	\N
9098	GRANEROS	15	4159	f	1	\N	\N
9099	KILOMETRO 19	15	4162	f	1	\N	\N
9100	LA CA	15	4242	f	1	\N	\N
9101	LA CHILCA	15	4242	f	1	\N	\N
9102	LA FLORIDA	15	4174	f	1	\N	\N
9103	LA GRAMA	15	4174	f	1	\N	\N
9104	LA IGUANA	15	4242	f	1	\N	\N
9105	LA LAGUNILLA	15	4163	f	1	\N	\N
9106	LA TRINIDAD	15	4151	f	1	\N	\N
9107	LA ZANJA	15	4242	f	1	\N	\N
9108	LACHICO	15	4242	f	1	\N	\N
9109	LAMADRID	15	4176	f	1	\N	\N
9110	LAS BRISAS	15	4242	f	1	\N	\N
9111	LAS CA	15	4103	f	1	\N	\N
9112	LAS LOMITAS	15	4176	f	1	\N	\N
9113	LOS AGUDOS	15	4157	f	1	\N	\N
9114	LOS AGUIRRE	15	4174	f	1	\N	\N
9115	LOS CERCOS	15	4176	f	1	\N	\N
9116	LOS DIAZ	15	4159	f	1	\N	\N
9117	LOS GONZALEZ	15	4119	f	1	\N	\N
9118	LOS GRAMAJOS	15	4159	f	1	\N	\N
9119	LOS PARAISOS	15	4176	f	1	\N	\N
9120	LOS SAUCES	15	4176	f	1	\N	\N
9121	MISTOL	15	4162	f	1	\N	\N
9122	MONTUOSO	15	4242	f	1	\N	\N
9123	MORON	15	4242	f	1	\N	\N
9124	PAEZ	15	4242	f	1	\N	\N
9125	PALO BLANCO	15	4161	f	1	\N	\N
9126	PALOMAS	15	4174	f	1	\N	\N
9127	PAMPA LARGA	15	4159	f	1	\N	\N
9128	POZO HONDO	15	4242	f	1	\N	\N
9129	PUESTO 9 DE JULIO	15	4242	f	1	\N	\N
9130	PUESTO LOS AVILAS	15	4242	f	1	\N	\N
9131	PUESTO LOS PEREZ	15	4242	f	1	\N	\N
9132	RAMADITAS	15	4242	f	1	\N	\N
9133	RAMOS	15	4242	f	1	\N	\N
9134	RETIRO	15	4162	f	1	\N	\N
9135	ROMERELLO	15	4163	f	1	\N	\N
9136	RUMI YURA	15	4242	f	1	\N	\N
9137	SALA VIEJA	15	4242	f	1	\N	\N
9138	SAN ANTONIO DE QUISCA	15	4176	f	1	\N	\N
9139	SAN FRANCISCO	15	4161	f	1	\N	\N
9140	SAN GERMAN	15	4242	f	1	\N	\N
9141	SAN JUANCITO	15	4242	f	1	\N	\N
9142	SAN MIGUEL	15	4242	f	1	\N	\N
9143	SANTA BARBARA	15	4242	f	1	\N	\N
9144	SANTA CRUZ	15	4149	f	1	\N	\N
9145	SANTA ROSA	15	4242	f	1	\N	\N
9146	SAUCE GAUCHO	15	4242	f	1	\N	\N
9147	SAUCE SECO	15	4162	f	1	\N	\N
9148	SIMBOL	15	4242	f	1	\N	\N
9149	SOL DE MAYO	15	4176	f	1	\N	\N
9150	TACO RALO	15	4242	f	1	\N	\N
9151	TACO RODEO	15	4159	f	1	\N	\N
9152	TALA CAIDA	15	4176	f	1	\N	\N
9153	TALITAS	15	4242	f	1	\N	\N
9154	TORO MUERTO	15	4242	f	1	\N	\N
9155	TRES POZOS	15	4178	f	1	\N	\N
9156	VILTRAN	15	4242	f	1	\N	\N
9157	YAPACHIN	15	4242	f	1	\N	\N
9158	YMPAS	15	4159	f	1	\N	\N
9159	ZAPALLAR	15	4159	f	1	\N	\N
9160	CAMPO BELLO	15	4159	f	1	\N	\N
9161	DONATO ALVAREZ	15	4161	f	1	\N	\N
9162	EL BATIRUANO	15	4158	f	1	\N	\N
9163	EL CORRALITO	15	4158	f	1	\N	\N
9164	ESCABA	15	4158	f	1	\N	\N
9165	KILOMETRO 36	15	4158	f	1	\N	\N
9166	KILOMETRO 46	15	4158	f	1	\N	\N
9167	LA PUERTA DE MARAPA	15	4158	f	1	\N	\N
9168	LOS ARROYO	15	4158	f	1	\N	\N
9169	LOS GUAYACANES	15	4158	f	1	\N	\N
9170	MARAPA	15	4158	f	1	\N	\N
9171	NARANJO ESQUINA	15	4158	f	1	\N	\N
9172	TALAMUYO	15	4158	f	1	\N	\N
9173	VILLA BELGRANO	15	4158	f	1	\N	\N
9174	YAQUILO	15	4158	f	1	\N	\N
9175	ALTO EL PUESTO	15	4159	f	1	\N	\N
9176	BAJASTINE	15	4164	f	1	\N	\N
9177	DOMINGO MILLAN	15	4161	f	1	\N	\N
9178	EL BAJO	15	4164	f	1	\N	\N
9179	EL HUAICO	15	4142	f	1	\N	\N
9180	EL NOGAL	15	4161	f	1	\N	\N
9181	EL PORVENIR	15	4162	f	1	\N	\N
9182	EL RINCON	15	4157	f	1	\N	\N
9183	EL SUNCHO	15	4164	f	1	\N	\N
9184	HUASA PAMPA NORTE	15	4163	f	1	\N	\N
9185	KILOMETRO 29	15	4159	f	1	\N	\N
9186	KILOMETRO 10 FCGB	15	4161	f	1	\N	\N
9187	LA CA	15	4159	f	1	\N	\N
9188	LA COCHA	15	4162	f	1	\N	\N
9189	LA INVERNADA	15	4158	f	1	\N	\N
9190	LA POSTA	15	4164	f	1	\N	\N
9191	LAS ABRAS	15	4187	f	1	\N	\N
9192	LAS CEJAS	15	4162	f	1	\N	\N
9193	LOS BAJOS	15	4161	f	1	\N	\N
9194	LOS MOLLES	15	4242	f	1	\N	\N
9195	LOS PIZARRO	15	4162	f	1	\N	\N
9196	MAL PASO	15	4157	f	1	\N	\N
9197	MONTE GRANDE	15	4162	f	1	\N	\N
9198	MONTE REDONDO	15	4162	f	1	\N	\N
9199	POZO CAVADO	15	4162	f	1	\N	\N
9200	PUEBLO VIEJO	15	4164	f	1	\N	\N
9201	PUESTO NUEVO	15	4163	f	1	\N	\N
9202	RUMI PUNCO	15	4164	f	1	\N	\N
9203	SACRIFICIO	15	4161	f	1	\N	\N
9204	SAN FRANCISCO	15	4161	f	1	\N	\N
9205	SAN IGNACIO	15	4162	f	1	\N	\N
9206	SAN LUIS DE LAS CASAS VIEJAS	15	4159	f	1	\N	\N
9207	SAN PABLO	15	4129	f	1	\N	\N
9208	SAUCE YACU	15	4162	f	1	\N	\N
9209	TACO RODEO	15	4159	f	1	\N	\N
9210	ACOSTILLA	15	4113	f	1	\N	\N
9211	AGUA BLANCA	15	4168	f	1	\N	\N
9212	AGUADA	15	4111	f	1	\N	\N
9213	AHI VEREMOS	15	4115	f	1	\N	\N
9214	AMAICHA DEL LLANO	15	4168	f	1	\N	\N
9215	AVESTILLA	15	4113	f	1	\N	\N
9216	BAJO GRANDE	15	4111	f	1	\N	\N
9217	BA	15	4111	f	1	\N	\N
9218	BARREALITO	15	4115	f	1	\N	\N
9219	BELLA VISTA	15	4168	f	1	\N	\N
9220	BUENA VISTA	15	4115	f	1	\N	\N
9221	CACHI HUASI	15	4168	f	1	\N	\N
9222	CACHI YACO	15	4113	f	1	\N	\N
9223	CAMAS AMONTONADAS	15	4168	f	1	\N	\N
9224	CAMPANA	15	4168	f	1	\N	\N
9225	CAMPO AZUL	15	4168	f	1	\N	\N
9226	CA	15	4168	f	1	\N	\N
9227	CA	15	4168	f	1	\N	\N
9228	CANDELILLAL	15	4168	f	1	\N	\N
9229	CEVILARCITO	15	4168	f	1	\N	\N
9230	CHA	15	4111	f	1	\N	\N
9231	CHA	15	4168	f	1	\N	\N
9232	COLONIA AGRICOLA	15	4111	f	1	\N	\N
9233	COLONIA ARGENTINA	15	4111	f	1	\N	\N
9234	CONDOR HUASI	15	4115	f	1	\N	\N
9235	CORTADERAL	15	4111	f	1	\N	\N
9236	CORTADERAS	15	4111	f	1	\N	\N
9237	COSTA ARROYO ESQUINA	15	4111	f	1	\N	\N
9238	CUATRO SAUCES	15	4105	f	1	\N	\N
9239	EL BARRIALITO	15	4119	f	1	\N	\N
9240	EL CARMEN	15	4113	f	1	\N	\N
9241	EL CORTADERAL	15	4111	f	1	\N	\N
9242	EL DURAZNO	15	4113	f	1	\N	\N
9243	EL GUARDAMONTE	15	4113	f	1	\N	\N
9244	EL MELON	15	4178	f	1	\N	\N
9245	EL MOJON	15	4178	f	1	\N	\N
9246	EL MOLLAR	15	4115	f	1	\N	\N
9247	EL NARANJO	15	4113	f	1	\N	\N
9248	EL PAVON	15	4115	f	1	\N	\N
9249	EL QUIMIL	15	4178	f	1	\N	\N
9250	EL ROSARIO	15	4113	f	1	\N	\N
9251	EL SUNCHO	15	4115	f	1	\N	\N
9252	ENTRE RIOS	15	4113	f	1	\N	\N
9253	ESQUINA DEL LLANO	15	4111	f	1	\N	\N
9254	ESTACION ARAOZ	15	4178	f	1	\N	\N
9255	GOMEZ CHICO	15	4113	f	1	\N	\N
9256	INGENIO BELLA VISTA	15	4168	f	1	\N	\N
9257	INGENIO LEALES	15	4111	f	1	\N	\N
9258	JUAN POSSE	15	4111	f	1	\N	\N
9259	JUSCO POZO	15	4115	f	1	\N	\N
9260	KILOMETRO 1220	15	4166	f	1	\N	\N
9261	KILOMETRO 1235	15	4166	f	1	\N	\N
9262	KILOMETRO 1248	15	4166	f	1	\N	\N
9263	KILOMETRO 1256	15	4166	f	1	\N	\N
9264	KILOMETRO 794	15	4111	f	1	\N	\N
9265	LA EMPATADA	15	4111	f	1	\N	\N
9266	LA FLORIDA	15	4115	f	1	\N	\N
9267	LA FRONTERITA	15	4111	f	1	\N	\N
9268	LA TUNA	15	4149	f	1	\N	\N
9269	LAGUNA BLANCA	15	4115	f	1	\N	\N
9270	LAS ACOSTILLAS	15	4113	f	1	\N	\N
9271	LAS CA	15	4113	f	1	\N	\N
9272	LAS CELAYAS	15	4115	f	1	\N	\N
9273	LAS COLONIAS	15	4115	f	1	\N	\N
9274	LAS ENCRUCIJADAS	15	4115	f	1	\N	\N
9275	LAS MERCEDES	15	4111	f	1	\N	\N
9276	LAS PALMITAS	15	4115	f	1	\N	\N
9277	LAS ZORRAS	15	4115	f	1	\N	\N
9278	LOMA VERDE	15	4111	f	1	\N	\N
9279	LOS BRITOS	15	4113	f	1	\N	\N
9280	LOS CAMPEROS	15	4111	f	1	\N	\N
9281	LOS CHA	15	4115	f	1	\N	\N
9282	LOS CRESPO	15	4113	f	1	\N	\N
9283	LOS DIAZ	15	4159	f	1	\N	\N
9284	LOS GOMEZ	15	4113	f	1	\N	\N
9285	LOS HERRERAS	15	4113	f	1	\N	\N
9286	LOS JUAREZ	15	4113	f	1	\N	\N
9287	LOS PUESTOS	15	4115	f	1	\N	\N
9288	LOS QUEMADOS	15	4113	f	1	\N	\N
9289	LOS ROMANOS	15	4113	f	1	\N	\N
9290	LOS SUELDOS	15	4111	f	1	\N	\N
9291	LOS VILLEGAS	15	4115	f	1	\N	\N
9292	LOS ZELAYAS	15	4115	f	1	\N	\N
9293	LUNAREJOS	15	4113	f	1	\N	\N
9294	MANCHALA	15	4166	f	1	\N	\N
9295	MANCOPA	15	4115	f	1	\N	\N
9296	MANUEL GARCIA FERNANDEZ	15	4166	f	1	\N	\N
9297	MARIA ELENA	15	4168	f	1	\N	\N
9298	MIGUEL LILLO	15	4113	f	1	\N	\N
9299	MIXTA	15	4115	f	1	\N	\N
9300	MONTE BELLO	15	4115	f	1	\N	\N
9301	MOYAR	15	4115	f	1	\N	\N
9302	MUJER MUERTA	15	4178	f	1	\N	\N
9303	NOARIO	15	4113	f	1	\N	\N
9304	NUEVA ESPA	15	4113	f	1	\N	\N
9305	ORAN	15	4115	f	1	\N	\N
9306	PALA PALA	15	4111	f	1	\N	\N
9307	PALMITAS	15	4115	f	1	\N	\N
9308	PIRHUAS	15	4115	f	1	\N	\N
9309	POSSE DESVIO PARTICULAR FCGM	15	4115	f	1	\N	\N
9310	POZO DEL ALTO	15	4111	f	1	\N	\N
9311	PUENTE EL MANANTIAL	15	4166	f	1	\N	\N
9312	PUESTO CHICO	15	4111	f	1	\N	\N
9313	PUMA POZO	15	4115	f	1	\N	\N
9314	PUNTA RIELES	15	4115	f	1	\N	\N
9315	QUILMES	15	4111	f	1	\N	\N
9316	RIO COLORADO	15	4166	f	1	\N	\N
9317	ROMA	15	4111	f	1	\N	\N
9318	ROMERA POZO	15	4115	f	1	\N	\N
9319	ROSARIO OESTE	15	4111	f	1	\N	\N
9320	SAN ANTONIO	15	4115	f	1	\N	\N
9321	SAN JOSE DE LEALES	15	4113	f	1	\N	\N
9322	SAN NICOLAS	15	4111	f	1	\N	\N
9323	SAN RAMON	15	4166	f	1	\N	\N
9324	SANDIS	15	4115	f	1	\N	\N
9325	SANTA FELISA	15	4111	f	1	\N	\N
9326	SANTA ROSA DE LEALES	15	4111	f	1	\N	\N
9327	SOL DE MAYO	15	4176	f	1	\N	\N
9328	SOLEDAD	15	4115	f	1	\N	\N
9329	SUELDOS	15	4111	f	1	\N	\N
9330	SUPERINTENDENTE LEDESMA	15	4178	f	1	\N	\N
9331	TACANAS	15	4178	f	1	\N	\N
9332	TRES POZOS	15	4178	f	1	\N	\N
9333	TUSCA POZO	15	4113	f	1	\N	\N
9334	TUSQUITAS	15	4113	f	1	\N	\N
9335	VIELOS	15	4115	f	1	\N	\N
9336	VILCA POZO	15	4115	f	1	\N	\N
9337	VILLA FIAD	15	4111	f	1	\N	\N
9338	VILLA DE LEALES	15	4113	f	1	\N	\N
9339	YALAPA	15	4147	f	1	\N	\N
9340	YATAPAYANA	15	4113	f	1	\N	\N
9341	EL CEIBAL	15	4128	f	1	\N	\N
9342	EL MANANTIAL	15	4105	f	1	\N	\N
9343	EL NOGALITO	15	4105	f	1	\N	\N
9344	LA BOLSA	15	4128	f	1	\N	\N
9345	LA REDUCCION	15	4129	f	1	\N	\N
9346	LAS TIPAS	15	4105	f	1	\N	\N
9347	LOS AGUIRRE	15	4105	f	1	\N	\N
9348	LOS ALCARACES	15	4105	f	1	\N	\N
9349	LOS CHA	15	4111	f	1	\N	\N
9350	LULES	15	4128	f	1	\N	\N
9351	POTRERO DE LAS TABLAS	15	4128	f	1	\N	\N
9352	PUERTA GRANDE	15	4164	f	1	\N	\N
9353	SAN FELIPE	15	4105	f	1	\N	\N
9354	SAN JOSE	15	4163	f	1	\N	\N
9355	SAN PABLO	15	4129	f	1	\N	\N
9356	SAN RAFAEL	15	4129	f	1	\N	\N
9357	SANTA BARBARA	15	4105	f	1	\N	\N
9358	VILLA NOGUES	15	4105	f	1	\N	\N
9359	ACHERAL	15	4134	f	1	\N	\N
9360	AMBERES	15	4144	f	1	\N	\N
9361	ARAGONES	15	4142	f	1	\N	\N
9362	ARAN	15	4142	f	1	\N	\N
9363	ARENILLA	15	4134	f	1	\N	\N
9364	CAPITAN CACERES	15	4142	f	1	\N	\N
9365	CASA DE PIEDRA	15	4142	f	1	\N	\N
9366	CASPINCHANGO	15	4135	f	1	\N	\N
9367	CHILCAR	15	4142	f	1	\N	\N
9368	COLONIA SANTA CATALINA	15	4142	f	1	\N	\N
9369	COSTILLA	15	4142	f	1	\N	\N
9370	DURAZNOS BLANCOS	15	4135	f	1	\N	\N
9371	EL CERCADO	15	4142	f	1	\N	\N
9372	EL CHURQUIS	15	4142	f	1	\N	\N
9373	EL NOGALAR	15	4135	f	1	\N	\N
9374	HUASA PAMPA	15	4142	f	1	\N	\N
9375	INDEPENDENCIA	15	4143	f	1	\N	\N
9376	INGENIO 	15	4142	f	1	\N	\N
9377	INGENIO LA PROVIDENCIA	15	4145	f	1	\N	\N
9378	INGENIO SANTA ROSA	15	4143	f	1	\N	\N
9379	ISLA SAN JOSE	15	4142	f	1	\N	\N
9380	LA FLORIDA	15	4144	f	1	\N	\N
9381	LA MARAVILLA	15	4124	f	1	\N	\N
9382	LA RAMADITA	15	4135	f	1	\N	\N
9383	LAS CIENAGAS	15	4135	f	1	\N	\N
9384	LAS HIGUERITAS	15	4144	f	1	\N	\N
9385	LAS MESADAS	15	4132	f	1	\N	\N
9386	LEON ROUGES	15	4143	f	1	\N	\N
9387	LOS MOYES	15	4143	f	1	\N	\N
9388	LOS REYES	15	4143	f	1	\N	\N
9389	LOS ROBLES	15	4142	f	1	\N	\N
9390	LOS RODRIGUEZ	15	4135	f	1	\N	\N
9391	LOS ROJOS	15	4143	f	1	\N	\N
9392	LOS SOSAS	15	4142	f	1	\N	\N
9393	MACIO	15	4172	f	1	\N	\N
9394	MONTEROS	15	4142	f	1	\N	\N
9395	NEGRO POTRERO	15	4135	f	1	\N	\N
9396	ORAN	15	4142	f	1	\N	\N
9397	PILCO	15	4142	f	1	\N	\N
9398	PUEBLO VIEJO	15	4164	f	1	\N	\N
9399	RINCON DE BALDERRAMA	15	4166	f	1	\N	\N
9400	RIO SECO	15	4145	f	1	\N	\N
9401	SAN GABRIEL	15	4134	f	1	\N	\N
9402	SAN JOSE DE FLORES	15	4134	f	1	\N	\N
9403	SANTA CATALINA	15	4142	f	1	\N	\N
9404	SANTA ELENA	15	4135	f	1	\N	\N
9405	SANTA LUCIA	15	4135	f	1	\N	\N
9406	SANTA MONICA	15	4135	f	1	\N	\N
9407	SANTA ROSA	15	4143	f	1	\N	\N
9408	SARGENTO MOYA	15	4144	f	1	\N	\N
9409	SOLDADO MALDONADO	15	4142	f	1	\N	\N
9410	TENIENTE BERDINA	15	4132	f	1	\N	\N
9411	VILLA NUEVA AGUILARES	15	4142	f	1	\N	\N
9412	VILLA QUINTEROS	15	4144	f	1	\N	\N
9413	YACUCHINA	15	4142	f	1	\N	\N
9414	YONOPONGO	15	4142	f	1	\N	\N
9415	AGUILARES	15	4152	f	1	\N	\N
9416	ARROYO BARRIENTO	15	4152	f	1	\N	\N
9417	ARROYO MAL PASO	15	4157	f	1	\N	\N
9418	CEVIL GRANDE	15	4155	f	1	\N	\N
9419	CEVIL SOLO	15	4157	f	1	\N	\N
9420	CHAVARRIA	15	4155	f	1	\N	\N
9421	COLONIA MARULL	15	4152	f	1	\N	\N
9422	COLONIA NASCHI	15	4152	f	1	\N	\N
9423	DOLAVON	15	4161	f	1	\N	\N
9424	EL CARMEN	15	4157	f	1	\N	\N
9425	EL POLEAR	15	4161	f	1	\N	\N
9426	EL RODEO	15	4155	f	1	\N	\N
9427	EL TUSCAL	15	4157	f	1	\N	\N
9428	FALDA DE ARCADIA	15	4157	f	1	\N	\N
9429	HUASA RINCON	15	4152	f	1	\N	\N
9430	INGENIO MARAPA	15	4158	f	1	\N	\N
9431	INGENIO SANTA BARBARA	15	4157	f	1	\N	\N
9432	JUAN BAUTISTA ALBERDI	15	4158	f	1	\N	\N
9433	KILOMETRO 55	15	4155	f	1	\N	\N
9434	LA TAPIA	15	4157	f	1	\N	\N
9435	LA TIPA	15	4157	f	1	\N	\N
9436	LAS ANIMAS	15	4176	f	1	\N	\N
9437	LOS ALISOS	15	4158	f	1	\N	\N
9438	LOS CALLEJONES	15	4152	f	1	\N	\N
9439	LOS CORDOBA	15	4157	f	1	\N	\N
9440	LOS GALPONES	15	4157	f	1	\N	\N
9441	LOS LUNAS	15	4155	f	1	\N	\N
9442	LOS RIOS	15	4157	f	1	\N	\N
9443	LOS RIZOS	15	4157	f	1	\N	\N
9444	LOS SARMIENTOS	15	4157	f	1	\N	\N
9445	MAL PASO	15	4157	f	1	\N	\N
9446	MARIA BLANCA	15	4157	f	1	\N	\N
9447	MERCEDES	15	4152	f	1	\N	\N
9448	MONTE BELLO	15	4157	f	1	\N	\N
9449	MONTE REDONDO	15	4152	f	1	\N	\N
9450	MULTIFLORES	15	4152	f	1	\N	\N
9451	NASCHE	15	4152	f	1	\N	\N
9452	NUEVA ESQUINA	15	4161	f	1	\N	\N
9453	RINCON HUASA	15	4152	f	1	\N	\N
9454	RIO CHICO	15	4153	f	1	\N	\N
9455	SAN MIGUEL	15	4152	f	1	\N	\N
9456	SANTA ANA	15	4155	f	1	\N	\N
9457	SANTA ROSA	15	4152	f	1	\N	\N
9458	TUSCAL	15	4155	f	1	\N	\N
9459	VILLA ALBERDI	15	4158	f	1	\N	\N
9460	VILLA CLODOMIRO HILERET	15	4155	f	1	\N	\N
9461	YAMINAS	15	4158	f	1	\N	\N
9462	ATAHONA	15	4174	f	1	\N	\N
9463	ALTO LAS FLORES	15	4152	f	1	\N	\N
9464	AMPATA	15	4174	f	1	\N	\N
9465	AMPATILLA	15	4174	f	1	\N	\N
9466	ARROYO ATAHONA	15	4174	f	1	\N	\N
9467	BALDERRAMA	15	4166	f	1	\N	\N
9468	BUENA VISTA	15	4172	f	1	\N	\N
9469	CAMPO VOLANTE	15	4172	f	1	\N	\N
9470	CEJAS DE AROCA	15	4174	f	1	\N	\N
9471	CHIGLIGASTA	15	4174	f	1	\N	\N
9472	CIUDACITA	15	4174	f	1	\N	\N
9473	EL CHILCAR	15	4172	f	1	\N	\N
9474	EL JARDIN	15	4172	f	1	\N	\N
9475	EL POLEAR	15	4172	f	1	\N	\N
9476	EL TOBAR	15	4174	f	1	\N	\N
9477	GUEMES	15	4172	f	1	\N	\N
9478	ICHIPUCA	15	4174	f	1	\N	\N
9479	KILOMETRO 1194	15	4174	f	1	\N	\N
9480	KILOMETRO 1207	15	4174	f	1	\N	\N
9481	LA RINCONADA	15	4172	f	1	\N	\N
9482	LAS CEJAS	15	4172	f	1	\N	\N
9483	LAZARTE	15	4174	f	1	\N	\N
9484	LOS ARRIETAS	15	4151	f	1	\N	\N
9485	LOS MENDOZAS	15	4174	f	1	\N	\N
9486	LOS PEREZ	15	4174	f	1	\N	\N
9487	LOS TREJOS	15	4174	f	1	\N	\N
9488	MACIO	15	4172	f	1	\N	\N
9489	MANUELA PEDRAZA	15	4166	f	1	\N	\N
9490	MONTEAGUDO	15	4174	f	1	\N	\N
9491	NIOGASTA	15	4174	f	1	\N	\N
9492	NUEVA TRINIDAD	15	4157	f	1	\N	\N
9493	PALOMINOS	15	4174	f	1	\N	\N
9494	SAN ANTONIO DE PADUA	15	4174	f	1	\N	\N
9495	SANDOVALES	15	4174	f	1	\N	\N
9496	SANTA ISABEL	15	4152	f	1	\N	\N
9497	SIMOCA	15	4172	f	1	\N	\N
9498	SUD DE LAZARTE	15	4174	f	1	\N	\N
9499	SUD DE TREJOS	15	4174	f	1	\N	\N
9500	VALENZUELA	15	4149	f	1	\N	\N
9501	VILLA STA ROSA DE NVA TRINIDAD	15	4187	f	1	\N	\N
9502	YERBA BUENA	15	4172	f	1	\N	\N
9503	ACONQUIJA	15	4107	f	1	\N	\N
9504	ALISOS	15	4137	f	1	\N	\N
9505	AMAICHA DEL VALLE	15	4137	f	1	\N	\N
9506	ANCHILLOS	15	4141	f	1	\N	\N
9507	ANJUANA	15	4141	f	1	\N	\N
9508	ANTAMA	15	4107	f	1	\N	\N
9509	BARRIO CASINO	15	4107	f	1	\N	\N
9510	CALIMONTE	15	4141	f	1	\N	\N
9511	CA	15	4129	f	1	\N	\N
9512	CASAS VIEJAS	15	4137	f	1	\N	\N
9513	CHORRILLOS	15	4101	f	1	\N	\N
9514	CHURQUI	15	4119	f	1	\N	\N
9515	COLALAO DEL VALLE	15	4141	f	1	\N	\N
9516	CUATRO GATOS	15	4107	f	1	\N	\N
9517	EL ARBOLAR	15	4141	f	1	\N	\N
9518	EL BA	15	4141	f	1	\N	\N
9519	EL CARRIZAL	15	4141	f	1	\N	\N
9520	EL CATORCE	15	4105	f	1	\N	\N
9521	EL CUARTEADERO	15	4103	f	1	\N	\N
9522	EL MOLINO	15	4158	f	1	\N	\N
9523	EL MOLLAR	15	4135	f	1	\N	\N
9524	EL PASO	15	4141	f	1	\N	\N
9525	EL ZANJON	15	4103	f	1	\N	\N
9526	ESQUINA	15	4111	f	1	\N	\N
9527	FRONTERITAS	15	4111	f	1	\N	\N
9528	HIGUERITAS	15	4107	f	1	\N	\N
9529	HOYADA	15	4105	f	1	\N	\N
9530	HUASAMAYO	15	4122	f	1	\N	\N
9531	JULIPAO	15	4141	f	1	\N	\N
9532	JUNTA	15	4122	f	1	\N	\N
9533	LA AGUADITA	15	4101	f	1	\N	\N
9534	LA ANGOSTURA	15	4137	f	1	\N	\N
9535	LA CA	15	4107	f	1	\N	\N
9536	LA CIENAGA	15	4137	f	1	\N	\N
9537	LA CRUZ	15	4119	f	1	\N	\N
9538	LA QUEBRADA	15	4129	f	1	\N	\N
9539	LARA	15	4137	f	1	\N	\N
9540	LAS ARCAS	15	4124	f	1	\N	\N
9541	LAS CA	15	4141	f	1	\N	\N
9542	LAS CARRERAS	15	4137	f	1	\N	\N
9543	LAS MORITAS	15	4103	f	1	\N	\N
9544	LAS SALINAS	15	4101	f	1	\N	\N
9545	LAS TIPAS DE COLALAO	15	4124	f	1	\N	\N
9546	LAS ZANJAS	15	4119	f	1	\N	\N
9547	LOMA COLORADA	15	4141	f	1	\N	\N
9548	LOS CHA	15	4141	f	1	\N	\N
9549	LOS COLORADOS	15	4137	f	1	\N	\N
9550	LOS CORDONES	15	4137	f	1	\N	\N
9551	LOS CORPITOS	15	4137	f	1	\N	\N
9552	LOS CUARTOS	15	4137	f	1	\N	\N
9553	LOS ZAZOS	15	4137	f	1	\N	\N
9554	MANAGUA	15	4141	f	1	\N	\N
9555	OJO DE AGUA	15	4107	f	1	\N	\N
9556	OVEJERIA	15	4124	f	1	\N	\N
9557	PARAISO	15	4117	f	1	\N	\N
9558	PICHAO	15	4141	f	1	\N	\N
9559	PIE DE LA CUESTA	15	4124	f	1	\N	\N
9560	PIE DEL ACONQUIJA	15	4107	f	1	\N	\N
9561	PUERTA SAN JAVIER	15	4107	f	1	\N	\N
9562	QUILMES	15	4141	f	1	\N	\N
9563	QUISCA CHICA	15	4141	f	1	\N	\N
9564	RINCON	15	4103	f	1	\N	\N
9565	RODEO GRANDE	15	4174	f	1	\N	\N
9566	SALADILLO	15	4146	f	1	\N	\N
9567	SALAS	15	4137	f	1	\N	\N
9568	SAN JOSE DE CHASQUIVIL	15	4137	f	1	\N	\N
9569	SINQUEAL	15	4119	f	1	\N	\N
9570	TAFI DEL VALLE	15	4137	f	1	\N	\N
9571	TALA PASO	15	4141	f	1	\N	\N
9572	TALLERES NACIONALES	15	4103	f	1	\N	\N
9573	TIO FRANCO	15	4141	f	1	\N	\N
9574	TIO PUNCO	15	4137	f	1	\N	\N
9575	TOTORITAS	15	4141	f	1	\N	\N
9576	YASYAMAYO	15	4141	f	1	\N	\N
9577	ZURITA	15	4137	f	1	\N	\N
9578	AGUADITA	15	4101	f	1	\N	\N
9579	ALTO DE ANFAMA	15	4107	f	1	\N	\N
9580	ANCA JULI	15	4105	f	1	\N	\N
9581	ANFANA	15	4105	f	1	\N	\N
9582	BARRIO DIAGONAL	15	4101	f	1	\N	\N
9583	BARRIO RIVADAVIA	15	4101	f	1	\N	\N
9584	CHASQUIVIL	15	4105	f	1	\N	\N
9585	COMUNA LA ESPERANZA	15	4103	f	1	\N	\N
9586	EL COLMENAR	15	4101	f	1	\N	\N
9587	EL DURAZNITO	15	4103	f	1	\N	\N
9588	EL SIAMBON	15	4105	f	1	\N	\N
9589	EL TIRO ARGENTINO	15	4103	f	1	\N	\N
9590	EMBALSE EL CADILLAL	15	4101	f	1	\N	\N
9591	GRANJA MODELO	15	4101	f	1	\N	\N
9592	LA ESPERANZA	15	4176	f	1	\N	\N
9593	LA PICADA	15	4103	f	1	\N	\N
9594	LA TOMA	15	4103	f	1	\N	\N
9595	LAS TALITAS	15	4101	f	1	\N	\N
9596	LAS TIPAS	15	4105	f	1	\N	\N
9597	LOS ESTANQUES	15	4103	f	1	\N	\N
9598	LOS NOGALES	15	4101	f	1	\N	\N
9599	LOS POCITOS	15	4101	f	1	\N	\N
9600	NUEVA ESPERANZA	15	4103	f	1	\N	\N
9601	PUEBLO OBRERO	15	4103	f	1	\N	\N
9602	QUILMES	15	4141	f	1	\N	\N
9603	RACO	15	4105	f	1	\N	\N
9604	RIO LORO	15	4101	f	1	\N	\N
9605	SAN JAVIER	15	4105	f	1	\N	\N
9606	TAFI VIEJO	15	4103	f	1	\N	\N
9607	TAFICILLO	15	4103	f	1	\N	\N
9608	VILLA MITRE	15	4103	f	1	\N	\N
9609	ACEQUIONES	15	4124	f	1	\N	\N
9610	AGUA ROSADA	15	4124	f	1	\N	\N
9611	AGUA SALADA	15	4124	f	1	\N	\N
9612	BARBORIN	15	4124	f	1	\N	\N
9613	BENJAMIN PAZ	15	4122	f	1	\N	\N
9614	CASA DEL ALTO	15	4122	f	1	\N	\N
9615	CHOROMORO	15	4122	f	1	\N	\N
9616	CHULCA	15	4124	f	1	\N	\N
9617	CHUSCHA	15	4122	f	1	\N	\N
9618	CORRAL VIEJO	15	4124	f	1	\N	\N
9619	DESMONTE	15	4122	f	1	\N	\N
9620	EL CEDRO	15	4122	f	1	\N	\N
9621	EL MISTOL	15	4124	f	1	\N	\N
9622	EL OJO	15	4122	f	1	\N	\N
9623	EL QUEBRACHAL	15	4124	f	1	\N	\N
9624	GONZALO	15	4122	f	1	\N	\N
9625	LA AGUADITA	15	4101	f	1	\N	\N
9626	LA BANDA	15	4119	f	1	\N	\N
9627	LA CA	15	4124	f	1	\N	\N
9628	LA CUESTA	15	4126	f	1	\N	\N
9629	LA DORITA	15	4124	f	1	\N	\N
9630	LA HIGUERA	15	4122	f	1	\N	\N
9631	LA TOMA	15	4119	f	1	\N	\N
9632	LA ZANJA	15	4242	f	1	\N	\N
9633	LAS ARCAS	15	4124	f	1	\N	\N
9634	LAS CRIOLLAS	15	4122	f	1	\N	\N
9635	LAS MESADAS	15	4132	f	1	\N	\N
9636	LAS TACANAS	15	4124	f	1	\N	\N
9637	LAUREL YACO	15	4124	f	1	\N	\N
9638	LEOCADIO PAZ	15	4124	f	1	\N	\N
9639	LOMA DEL MEDIO	15	4122	f	1	\N	\N
9640	LOS PLANCHONES	15	4105	f	1	\N	\N
9641	LOS SAUCES	15	4176	f	1	\N	\N
9642	MANANTIALES	15	4124	f	1	\N	\N
9643	MATO YACO	15	4122	f	1	\N	\N
9644	MIRANDA	15	4124	f	1	\N	\N
9645	MONTE BELLO	15	4124	f	1	\N	\N
9646		15	4122	f	1	\N	\N
9647	PERUCHO	15	4124	f	1	\N	\N
9648	PIE DE LA CUESTA	15	4124	f	1	\N	\N
9649	PINGOLLAR	15	4124	f	1	\N	\N
9650	PUERTAS	15	4122	f	1	\N	\N
9651	PUESTO GRANDE	15	4122	f	1	\N	\N
9652	RIARTE	15	4126	f	1	\N	\N
9653	RIO VIPOS	15	4122	f	1	\N	\N
9654	RODEO DEL ALGARROBO	15	4122	f	1	\N	\N
9655	RODEO GRANDE	15	4122	f	1	\N	\N
9656	SALAMANCA	15	4122	f	1	\N	\N
9657	SALINAS	15	4122	f	1	\N	\N
9658	SAN FERNANDO	15	4124	f	1	\N	\N
9659	SAN ISIDRO	15	4124	f	1	\N	\N
9660	SAN JOSE	15	4124	f	1	\N	\N
9661	SAN JULIAN YACO	15	4122	f	1	\N	\N
9662	SAN MIGUEL	15	4122	f	1	\N	\N
9663	SAN PEDRO DE COLALAO	15	4124	f	1	\N	\N
9664	SAN VICENTE	15	4122	f	1	\N	\N
9665	SAUCE YACU	15	4122	f	1	\N	\N
9666	SAUZAL	15	4124	f	1	\N	\N
9667	SEPULTURA	15	4122	f	1	\N	\N
9668	SIMBOLAR	15	4122	f	1	\N	\N
9669	TACO YANA	15	4124	f	1	\N	\N
9670	TALA YACO	15	4122	f	1	\N	\N
9671	TAPIA	15	4122	f	1	\N	\N
9672	TICUCHO	15	4122	f	1	\N	\N
9673	TOCO LLANA	15	4124	f	1	\N	\N
9674	TORO LOCO	15	4124	f	1	\N	\N
9675	TOTORAL	15	4119	f	1	\N	\N
9676	TUNA SOLA	15	4122	f	1	\N	\N
9677	UTURUNGU	15	4113	f	1	\N	\N
9678	VIADUCTO DEL TORO	15	4122	f	1	\N	\N
9679	VILLA TRANCAS	15	4124	f	1	\N	\N
9680	VIPOS	15	4122	f	1	\N	\N
9681	ZARATE	15	4124	f	1	\N	\N
9682	CAMINO DEL PERU	15	4105	f	1	\N	\N
9683	CEVIL REDONDO	15	4105	f	1	\N	\N
9684	CURVA DE LOS VEGAS	15	4105	f	1	\N	\N
9685	KILOMETRO 808	15	4105	f	1	\N	\N
9686	LA BANDA	15	4105	f	1	\N	\N
9687	LA CAVERA	15	4105	f	1	\N	\N
9688	LAS TALAS	15	4105	f	1	\N	\N
9689	LOS BULACIO	15	4105	f	1	\N	\N
9690	PARADA DE OHUANTA	15	4105	f	1	\N	\N
9691	POTRERILLO	15	4101	f	1	\N	\N
9692	SAN ALBERTO	15	4105	f	1	\N	\N
9693	VILLA CARMELA	15	4105	f	1	\N	\N
9694	VILLA MARCOS PAZ	15	4107	f	1	\N	\N
9695	ABDON CASTRO TOLAY	7	4641	f	1	\N	\N
9696	ABRA PAMPA	7	4640	f	1	\N	\N
9697	ABRALAITE	7	4634	f	1	\N	\N
9698	AGUA CALIENTE DE LA PUNA	7	4641	f	1	\N	\N
9699	AGUA CHICA	7	4640	f	1	\N	\N
9700	AGUAS CALIENTES	7	4431	f	1	\N	\N
9701	ARBOLITO NUEVO	7	4643	f	1	\N	\N
9702	BARRANCAS	7	4641	f	1	\N	\N
9703	CASA COLORADA	7	4643	f	1	\N	\N
9704	CASABINDO	7	4641	f	1	\N	\N
9705	CATARI	7	4640	f	1	\N	\N
9706	CHAUPI RODERO	7	4640	f	1	\N	\N
9707	CHOROJRA	7	4640	f	1	\N	\N
9708	COCHINOCA	7	4641	f	1	\N	\N
9709	COLORADOS	7	4618	f	1	\N	\N
9710	DONCELLAS	7	4641	f	1	\N	\N
9711	ESTACION ZOOTECNICA	7	4640	f	1	\N	\N
9712	LLULLUCHAYOC	7	4644	f	1	\N	\N
9713	LOTE MIRAFLORES	7	4503	f	1	\N	\N
9714	MIRAFLORES DE LA CANDELARIA	7	4640	f	1	\N	\N
9715	POTRERO	7	4640	f	1	\N	\N
9716	POTRERO DE LA PUNA	7	4640	f	1	\N	\N
9717	PUESTO DEL MARQUEZ	7	4644	f	1	\N	\N
9718	QUERA	7	4634	f	1	\N	\N
9719	QUETA	7	4641	f	1	\N	\N
9720	QUICHAGUA	7	4641	f	1	\N	\N
9721	RACHAITE	7	4641	f	1	\N	\N
9722	RINCONADILLAS	7	4641	f	1	\N	\N
9723	RONTUYOC	7	4640	f	1	\N	\N
9724	RUMI CRUZ	7	4640	f	1	\N	\N
9725	SAN FRANCISCO DE ALFARCITO	7	4641	f	1	\N	\N
9726	SAN JUAN DE QUILLAGUES	7	4641	f	1	\N	\N
9727	SANTA ANA DE LA PUNA	7	4641	f	1	\N	\N
9728	SANTUARIO	7	4640	f	1	\N	\N
9729	SAYATE	7	4640	f	1	\N	\N
9730	TABLADITAS	7	4640	f	1	\N	\N
9731	TAMBILLOS	7	4641	f	1	\N	\N
9732	TUSAQUILLAS	7	4641	f	1	\N	\N
9733	ALTO COMEDERO	7	4600	f	1	\N	\N
9734	GUERRERO	7	4600	f	1	\N	\N
9735	HUAICO CHICO	7	4601	f	1	\N	\N
9736	LOZANO	7	4616	f	1	\N	\N
9737	REYES	7	4600	f	1	\N	\N
9738	SAN SALVADOR DE JUJUY	7	4600	t	1	\N	\N
9739	TERMAS DE REYES	7	4600	f	1	\N	\N
9740	TILQUIZA	7	4600	f	1	\N	\N
9741	BARRIO ALBERDI	7	4600	f	1	\N	\N
9742	VILLA CIUDAD DE NIEVA	7	4600	f	1	\N	\N
9743	BARRIO CUYAYA	7	4600	f	1	\N	\N
9744	VILLA GORRITI	7	4600	f	1	\N	\N
9745	BARRIO LUJAN	7	4600	f	1	\N	\N
9746	BARRIO SANTA RITA	7	4600	f	1	\N	\N
9747	YALA	7	4616	f	1	\N	\N
9748	ALTO VERDE	7	4608	f	1	\N	\N
9749	BARRIO LA UNION	7	4648	f	1	\N	\N
9750	BORDO LA ISLA	7	4608	f	1	\N	\N
9751	CAMPO LA TUNA	7	4608	f	1	\N	\N
9752	CATAMONTA	7	4603	f	1	\N	\N
9753	CHAMICAL	7	4608	f	1	\N	\N
9754	CORONEL ARIAS	7	4608	f	1	\N	\N
9755	EL CADILLAL	7	4608	f	1	\N	\N
9756	EL CARMEN	7	4603	f	1	\N	\N
9757	CHUCUPAL	7	4603	f	1	\N	\N
9758	EL OLLERO	7	4603	f	1	\N	\N
9759	EL PONGO	7	4608	f	1	\N	\N
9760	EL SUNCHAL	7	4603	f	1	\N	\N
9761	EL TOBA	7	4606	f	1	\N	\N
9762	ESTACION PERICO	7	4608	f	1	\N	\N
9763	KILOMETRO 1129	7	4608	f	1	\N	\N
9764	LA CIENAGA	7	4603	f	1	\N	\N
9765	LA OVEJERIA	7	4606	f	1	\N	\N
9766	LAS CA	7	4606	f	1	\N	\N
9767	LAS PAMPITAS	7	4608	f	1	\N	\N
9768	LAS PICHANAS	7	4606	f	1	\N	\N
9769	LAS PIRCAS	7	4603	f	1	\N	\N
9770	LAVAYEN	7	4503	f	1	\N	\N
9771	LOS CEDROS	7	4603	f	1	\N	\N
9772	LOS LAPACHOS	7	4606	f	1	\N	\N
9773	LOS MANANTIALES	7	4606	f	1	\N	\N
9774	LOTE SAN JUANCITO	7	4522	f	1	\N	\N
9775	MAQUINISTA VERON	7	4606	f	1	\N	\N
9776	MONTERRICO	7	4608	f	1	\N	\N
9777	PALO BLANCO	7	4522	f	1	\N	\N
9778	PAMPA BLANCA	7	4606	f	1	\N	\N
9779	PAMPA VIEJA	7	4606	f	1	\N	\N
9780	PERICO	7	4608	f	1	\N	\N
9781	PUEBLO VIEJO	7	4632	f	1	\N	\N
9782	SAN VICENTE	7	4608	f	1	\N	\N
9783	SANTO DOMINGO	7	4608	f	1	\N	\N
9784	APARZO	7	4630	f	1	\N	\N
9785	AZUL PAMPA	7	4631	f	1	\N	\N
9786	BALIAZO	7	4630	f	1	\N	\N
9787	CARAYOC	7	4651	f	1	\N	\N
9788	CHAUPI RODERO	7	4632	f	1	\N	\N
9789	CHORCAN	7	4631	f	1	\N	\N
9790	CHUCALEZNA	7	4626	f	1	\N	\N
9791	CIANZO	7	4630	f	1	\N	\N
9792	COCTACA	7	4631	f	1	\N	\N
9793	CORAYA	7	4630	f	1	\N	\N
9794	DOGLONZO	7	4631	f	1	\N	\N
9795	EL AGUILAR	7	4634	f	1	\N	\N
9796	EL CONDOR	7	4644	f	1	\N	\N
9797	HIPOLITO YRIGOYEN EST ITURBE	7	4632	f	1	\N	\N
9798	HORNADITAS	7	4630	f	1	\N	\N
9799	HUMAHUACA	7	4630	f	1	\N	\N
9800	LA VETA	7	4634	f	1	\N	\N
9801	MIYUYOC	7	4632	f	1	\N	\N
9802	OCUMAZO	7	4626	f	1	\N	\N
9803	OVARA	7	4630	f	1	\N	\N
9804	PALCA DE APARZO	7	4631	f	1	\N	\N
9805	PE	7	4632	f	1	\N	\N
9806	PUCARA	7	4624	f	1	\N	\N
9807	RODERO	7	4631	f	1	\N	\N
9808	RONQUE	7	4631	f	1	\N	\N
9809	SAN ROQUE	7	4630	f	1	\N	\N
9810	SENADOR PEREZ	7	4626	f	1	\N	\N
9811	TEJADAS	7	4634	f	1	\N	\N
9812	TRES CRUCES	7	4634	f	1	\N	\N
9813	UQUIA	7	4626	f	1	\N	\N
9814	VARAS	7	4631	f	1	\N	\N
9815	VETA MINA AGUILAR	7	4634	f	1	\N	\N
9816	ALTO CALILEGUA	7	4513	f	1	\N	\N
9817	ARENAL BARROSO	7	4506	f	1	\N	\N
9818	CAIMANCITO	7	4516	f	1	\N	\N
9819	CALILEGUA	7	4514	f	1	\N	\N
9820	CASILLAS	7	4632	f	1	\N	\N
9821	CHALICAN	7	4504	f	1	\N	\N
9822	FRAILE PINTADO	7	4506	f	1	\N	\N
9823	GUAYACAN	7	4506	f	1	\N	\N
9824	INGENIO LEDESMA	7	4512	f	1	\N	\N
9825	LA BAJADA	7	4506	f	1	\N	\N
9826	NORMENTA	7	4512	f	1	\N	\N
9827	PUEBLO LEDESMA	7	4512	f	1	\N	\N
9828	23 DE AGOSTO	7	4504	f	1	\N	\N
9829	YUTO	7	4518	f	1	\N	\N
9830	CARAHUNCO	7	4612	f	1	\N	\N
9831	CENTRO FORESTAL	7	4612	f	1	\N	\N
9832	CERROS ZAPLA	7	4612	f	1	\N	\N
9833	EL ALGARROBAL	7	4612	f	1	\N	\N
9834	EL BRETE	7	4612	f	1	\N	\N
9835	EL CUCHO	7	4612	f	1	\N	\N
9836	EL REMATE	7	4612	f	1	\N	\N
9837	GENERAL MANUEL SAVIO	7	4612	f	1	\N	\N
9838	LA CUESTA	7	4612	f	1	\N	\N
9839	LAS CAPILLAS	7	4612	f	1	\N	\N
9840	LAS ESCALERAS	7	4612	f	1	\N	\N
9841	LOS BLANCOS	7	4612	f	1	\N	\N
9842	MINA 9 DE OCTUBRE	7	4612	f	1	\N	\N
9843	PALPALA	7	4612	f	1	\N	\N
9844	CARAHUASI	7	4643	f	1	\N	\N
9845	CIENEGO GRANDE	7	4643	f	1	\N	\N
9846	COYAGUAIMA	7	4643	f	1	\N	\N
9847	CUSI CUSI	7	4643	f	1	\N	\N
9848	GUAYATAYOC	7	4643	f	1	\N	\N
9849	HUALLATAYOC	7	4653	f	1	\N	\N
9850	LOMA BLANCA	7	4643	f	1	\N	\N
9851	MINA PIRQUITAS	7	4643	f	1	\N	\N
9852	OROSMAYO	7	4643	f	1	\N	\N
9853	PAICONE	7	4643	f	1	\N	\N
9854	MINA PAN DE AZUCAR	7	4643	f	1	\N	\N
9855	POZUELO	7	4643	f	1	\N	\N
9856	RINCONADA	7	4643	f	1	\N	\N
9857	SAN JUAN	7	4643	f	1	\N	\N
9858	SAN PEDRO	7	4500	f	1	\N	\N
9859	ALISOS DE ABAJO	7	4605	f	1	\N	\N
9860	CEIBAL	7	4605	f	1	\N	\N
9861	CERRO NEGRO	7	4605	f	1	\N	\N
9862	LA CABA	7	4605	f	1	\N	\N
9863	LA TOMA	7	4605	f	1	\N	\N
9864	LOS ALISOS	7	4605	f	1	\N	\N
9865	PA	7	4605	f	1	\N	\N
9866	SAN ANTONIO	7	4605	f	1	\N	\N
9867	ARRAYANAL	7	4503	f	1	\N	\N
9868	ARROYO COLORADO	7	4501	f	1	\N	\N
9869	BARRO NEGRO	7	4522	f	1	\N	\N
9870	EL QUEMADO	7	4504	f	1	\N	\N
9871	LA ESPERANZA	7	4503	f	1	\N	\N
9872	LA MENDIETA	7	4522	f	1	\N	\N
9873	LOTE DON DAVID	7	4522	f	1	\N	\N
9874	LOTE DON EMILIO	7	4522	f	1	\N	\N
9875	LOTE EL PUESTO	7	4503	f	1	\N	\N
9876	LOTE PALMERA	7	4503	f	1	\N	\N
9877	LOTE PARAPETI	7	4503	f	1	\N	\N
9878	LOTE PIEDRITAS	7	4522	f	1	\N	\N
9879	LOTE SAN ANTONIO	7	4512	f	1	\N	\N
9880	RODEITO	7	4500	f	1	\N	\N
9881	SAN JOSE DEL BORDO	7	4500	f	1	\N	\N
9882	SAN JUAN DE DIOS	7	4501	f	1	\N	\N
9883	SAN LUCAS	7	4500	f	1	\N	\N
9884	EL ARENAL	7	4500	f	1	\N	\N
9885	EL FUERTE	7	4501	f	1	\N	\N
9886	EL PALMAR	7	4501	f	1	\N	\N
9887	EL PALMAR DE SAN FRANCISCO	7	4542	f	1	\N	\N
9888	EL PIQUETE	7	4501	f	1	\N	\N
9889	EL TALAR	7	4542	f	1	\N	\N
9890	INGENIO LA ESPERANZA	7	4542	f	1	\N	\N
9891	ISLA CHICA	7	4501	f	1	\N	\N
9892	ISLA GRANDE	7	4501	f	1	\N	\N
9893	LEACHS	7	4504	f	1	\N	\N
9894	LOTE SAUZAL	7	4522	f	1	\N	\N
9895	PALMA SOLA	7	4501	f	1	\N	\N
9896	PUESTO NUEVO	7	4501	f	1	\N	\N
9897	PUESTO VIEJO	7	4606	f	1	\N	\N
9898	REAL DE LOS TOROS	7	4501	f	1	\N	\N
9899	RIO NEGRO	7	4504	f	1	\N	\N
9900	SAN RAFAEL	7	4501	f	1	\N	\N
9901	SANTA CLARA	7	4501	f	1	\N	\N
9902	SIETE AGUAS	7	4501	f	1	\N	\N
9903	VINALITO	7	4518	f	1	\N	\N
9904	CABRERIA	7	4655	f	1	\N	\N
9905	CASIRA	7	4653	f	1	\N	\N
9906	CERRITO	7	4653	f	1	\N	\N
9907	CIENEGUILLAS	7	4653	f	1	\N	\N
9908	HORNILLOS	7	4653	f	1	\N	\N
9909	LA CRUZ	7	4655	f	1	\N	\N
9910	ORATORIO	7	4655	f	1	\N	\N
9911	OROS SAN JUAN	7	4655	f	1	\N	\N
9912	PASAJES	7	4653	f	1	\N	\N
9913	PASTO PAMPA	7	4653	f	1	\N	\N
9914	PUESTO CHICO	7	4653	f	1	\N	\N
9915	PUESTO GRANDE	7	4653	f	1	\N	\N
9916	RODEO CHICO	7	4653	f	1	\N	\N
9917	SAN FRANCISCO	7	4655	f	1	\N	\N
9918	SAN LEON	7	4655	f	1	\N	\N
9919	SANTA CATALINA	7	4655	f	1	\N	\N
9920	TIMON CRUZ	7	4655	f	1	\N	\N
9921	TOQUERO	7	4653	f	1	\N	\N
9922	YOSCABA	7	4653	f	1	\N	\N
9923	CATUA	7	4413	f	1	\N	\N
9924	VILLA CORANZULI	7	4643	f	1	\N	\N
9925	EL TORO	7	4643	f	1	\N	\N
9926	HUANCAR	7	4641	f	1	\N	\N
9927	MU	7	4641	f	1	\N	\N
9928	OLAROZ CHICO	7	4641	f	1	\N	\N
9929	SEY	7	4411	f	1	\N	\N
9930	SUSQUES	7	4641	f	1	\N	\N
9931	ABRA MAYO	7	4624	f	1	\N	\N
9932	ALFARCITO	7	4624	f	1	\N	\N
9933	CHORRILLOS	7	4626	f	1	\N	\N
9934	EL DURAZNO	7	4624	f	1	\N	\N
9935	POSTA DE HORNILLOS	7	4618	f	1	\N	\N
9936	HUACALERA	7	4626	f	1	\N	\N
9937	HUICHAIRA	7	4624	f	1	\N	\N
9938	JUELLA	7	4624	f	1	\N	\N
9939	EL PERCHEL	7	4624	f	1	\N	\N
9940	LA BANDA	7	4624	f	1	\N	\N
9941	MAIMARA	7	4622	f	1	\N	\N
9942	QUEBRADA HUASAMAYO	7	4624	f	1	\N	\N
9943	SAN JOSE	7	4626	f	1	\N	\N
9944	SAN PEDRITO	7	4622	f	1	\N	\N
9945	TILCARA	7	4624	f	1	\N	\N
9946	VILLA DEL PERCHEL	7	4626	f	1	\N	\N
9947	BARCENA	7	4616	f	1	\N	\N
9948	BOMBA	7	4616	f	1	\N	\N
9949	CHILCAYOC	7	4616	f	1	\N	\N
9950	EL ANGOSTO	7	4655	f	1	\N	\N
9951	EL MORENO	7	4618	f	1	\N	\N
9952	EL SALADILLO	7	4500	f	1	\N	\N
9953	HUACHICHOCANA	7	4618	f	1	\N	\N
9954	KILOMETRO 1183	7	4616	f	1	\N	\N
9955	LA AGUADITA	7	4618	f	1	\N	\N
9956	LA CIENAGA	7	4618	f	1	\N	\N
9957	LAGUNAS DE YALA	7	4616	f	1	\N	\N
9958	LEON	7	4616	f	1	\N	\N
9959	MOLINOS	7	4616	f	1	\N	\N
9960	PISCUNO	7	4655	f	1	\N	\N
9961	PUERTA DE LIPAN	7	4618	f	1	\N	\N
9962	PUNA DE JUJUY	7	4618	f	1	\N	\N
9963	PUNTA CORRAL	7	4618	f	1	\N	\N
9964	PURMAMARCA	7	4618	t	1	\N	\N
9965	SAN BERNARDO	7	4618	f	1	\N	\N
9966	SAN JOSE DEL CHA	7	4618	f	1	\N	\N
9967	TESORERO	7	4616	f	1	\N	\N
9968	TIRAXI	7	4616	f	1	\N	\N
9969	TRES MORROS	7	4618	f	1	\N	\N
9970	TUMBAYA	7	4618	f	1	\N	\N
9971	TUNALITO	7	4618	f	1	\N	\N
9972	VOLCAN	7	4616	f	1	\N	\N
9973	CASPALA	7	4631	f	1	\N	\N
9974	MOLULO	7	4624	f	1	\N	\N
9975	OCLOYAS	7	4601	f	1	\N	\N
9976	PAMPICHUELA	7	4513	f	1	\N	\N
9977	SAN FRANCISCO	7	4512	f	1	\N	\N
9978	SAN LUCAS	7	4513	f	1	\N	\N
9979	SANTA ANA	7	4631	f	1	\N	\N
9980	SANTA BARBARA	7	4513	f	1	\N	\N
9981	VALLE COLORADO	7	4631	f	1	\N	\N
9982	VALLE GRANDE	7	4513	f	1	\N	\N
9983	YALA DE MONTE CARMELO	7	4624	f	1	\N	\N
9984	BARRIOS	7	4650	f	1	\N	\N
9985	CANGREJILLOS	7	4644	f	1	\N	\N
9986	CANGREJOS	7	4644	f	1	\N	\N
9987	CARACARA	7	4644	f	1	\N	\N
9988	CASTI	7	4651	f	1	\N	\N
9989	CHOCOITE	7	4644	f	1	\N	\N
9990	ESCAYA	7	4644	f	1	\N	\N
9991	INTICANCHO	7	4651	f	1	\N	\N
9992	LA CIENAGA	7	4650	f	1	\N	\N
9993	LA CUEVA	7	4632	f	1	\N	\N
9994	LA QUIACA	7	4650	f	1	\N	\N
9995	MAYINTE	7	4644	f	1	\N	\N
9996	MINA BELGICA	7	4644	f	1	\N	\N
9997	MINA PULPERA	7	4644	f	1	\N	\N
9998	MINA SAN FRANCISCO	7	4644	f	1	\N	\N
9999	PUMAHUASI	7	4644	f	1	\N	\N
10000	REDONDA	7	4644	f	1	\N	\N
10001	RIO COLORADO	7	4644	f	1	\N	\N
10002	SANSANA	7	4650	f	1	\N	\N
10003	SURIPUJIO	7	4651	f	1	\N	\N
10004	TAFNA	7	4650	f	1	\N	\N
10005	VISCACHANI	7	4651	f	1	\N	\N
10006	YAVI	7	4651	f	1	\N	\N
10007	YAVI CHICO	7	4644	f	1	\N	\N
10008	AIMOGASTA	9	5310	f	1	\N	\N
10009	ARAUCO	9	5311	f	1	\N	\N
10010	BA	9	5310	f	1	\N	\N
10011	ESTACION MAZAN	9	5313	f	1	\N	\N
10012	LOS BALDES	9	5310	f	1	\N	\N
10013	MACHIGASTA	9	5311	f	1	\N	\N
10014	SAN ANTONIO	9	5310	f	1	\N	\N
10015	TERMAS DE SANTA TERESITA	9	5313	f	1	\N	\N
10016	TINOCAN	9	5313	f	1	\N	\N
10017	UDPINANGO	9	5311	f	1	\N	\N
10018	VILLA MAZAN	9	5313	f	1	\N	\N
10019	CAMPANAS	9	5361	f	1	\N	\N
10020	AMILGANCHO	9	5300	f	1	\N	\N
10021	ANCHICO	9	5301	f	1	\N	\N
10022	BAJO HONDO	9	5300	f	1	\N	\N
10023	BAZAN	9	5300	f	1	\N	\N
10024	CAMPO TRES POZOS	9	5301	f	1	\N	\N
10025	CEBOLLAR	9	5300	f	1	\N	\N
10026	EL BAYITO	9	5301	f	1	\N	\N
10027	EL DURAZNILLO	9	5300	f	1	\N	\N
10028	EL ESCONDIDO	9	5301	f	1	\N	\N
10029	EL ROSARIO	9	5263	f	1	\N	\N
10030	EL TALA	9	5304	f	1	\N	\N
10031	EL VALLE	9	5301	f	1	\N	\N
10032	ESPERANZA DE LOS CERRILLOS	9	5263	f	1	\N	\N
10033	LA ANTIGUA	9	5301	f	1	\N	\N
10034	LA BUENA ESTRELLA	9	5301	f	1	\N	\N
10035	LA BUENA SUERTE	9	5300	f	1	\N	\N
10036	LA ESPERANZA	9	5300	f	1	\N	\N
10037	LA LIBERTAD	9	5263	f	1	\N	\N
10038	LA RAMADITA	9	5300	f	1	\N	\N
10039	LA RIOJA	9	5300	t	1	\N	\N
10040	LA ROSILLA	9	5301	f	1	\N	\N
10041	LAS CATAS	9	5301	f	1	\N	\N
10042	LAS SIERRAS BRAVAS	9	5301	f	1	\N	\N
10043	LOS CERRILLOS	9	5301	f	1	\N	\N
10044	MEDANO	9	5300	f	1	\N	\N
10045	MESILLAS BLANCAS	9	5301	f	1	\N	\N
10046	POZO BLANCO	9	5301	f	1	\N	\N
10047	POZO DE AVILA	9	5300	f	1	\N	\N
10048	POZO DE LA YEGUA	9	5301	f	1	\N	\N
10049	PUERTA DE LA QUEBRADA	9	5300	f	1	\N	\N
10050	PUERTO ALEGRE	9	5300	f	1	\N	\N
10051	PUERTO DEL VALLE	9	5301	f	1	\N	\N
10052	PUNTA DEL NEGRO	9	5300	f	1	\N	\N
10053	SAN ANTONIO	9	5301	f	1	\N	\N
10054	SAN BERNARDO	9	5301	f	1	\N	\N
10055	SAN IGNACIO	9	5301	f	1	\N	\N
10056	SAN JOSE	9	5301	f	1	\N	\N
10057	SAN LORENZO	9	5301	f	1	\N	\N
10058	SAN MARTIN	9	5300	f	1	\N	\N
10059	SAN MIGUEL	9	5301	f	1	\N	\N
10060	SAN NICOLAS	9	5301	f	1	\N	\N
10061	SAN RAFAEL	9	5301	f	1	\N	\N
10062	SANTA ANA	9	5301	f	1	\N	\N
10063	SANTA TERESA	9	5301	f	1	\N	\N
10064	TALAMUYUNA	9	5304	f	1	\N	\N
10065	TRAMPA DEL TIGRE	9	5300	f	1	\N	\N
10066	AGUA BLANCA	9	5301	f	1	\N	\N
10067	AGUADA	9	5301	f	1	\N	\N
10068	AMINGA	9	5301	f	1	\N	\N
10069	ANILLACO	9	5301	f	1	\N	\N
10070	ANJULLON	9	5303	f	1	\N	\N
10071	CHUQUIS	9	5301	f	1	\N	\N
10072	ISMIANGO	9	5301	f	1	\N	\N
10073	LOS MOLINOS	9	5301	f	1	\N	\N
10074	PINCHAS	9	5301	f	1	\N	\N
10075	SANTA VERA CRUZ	9	5301	f	1	\N	\N
10076	CHULO	9	5380	f	1	\N	\N
10077	EL RETAMO	9	5380	f	1	\N	\N
10078	LA SERENA	9	5380	f	1	\N	\N
10079	LOS BORDOS	9	5380	f	1	\N	\N
10080	POLCO	9	5380	f	1	\N	\N
10081	QUEBRACHAL	9	5381	f	1	\N	\N
10082	SANTA BARBARA	9	5381	f	1	\N	\N
10083	ANGUINAN	9	5363	f	1	\N	\N
10084	CACHIYUYAL	9	5367	f	1	\N	\N
10085	CATINZACO	9	5374	f	1	\N	\N
10086	CATINZACO EMBARCADERO FCGB	9	5374	f	1	\N	\N
10087	CHILECITO	9	5360	f	1	\N	\N
10088	GUACHIN	9	5367	f	1	\N	\N
10089	LA PUNTILLA	9	5367	f	1	\N	\N
10090	LOS SARMIENTOS	9	5361	f	1	\N	\N
10091	MALLIGASTA	9	5361	f	1	\N	\N
10092	MIRANDA	9	5367	f	1	\N	\N
10093	NONOGASTA	9	5372	f	1	\N	\N
10094	SAMAY HUASI	9	5360	f	1	\N	\N
10095	SAN MIGUEL	9	5361	f	1	\N	\N
10096	SAN NICOLAS	9	5360	f	1	\N	\N
10097	SA	9	5367	f	1	\N	\N
10098	SANTA FLORENTINA	9	5360	f	1	\N	\N
10099	TILIMUQUI	9	5361	f	1	\N	\N
10100	VICHIGASTA	9	5374	f	1	\N	\N
10101	AICU	9	5361	f	1	\N	\N
10102	BANDA FLORIDA	9	5351	f	1	\N	\N
10103	EL FUERTE	9	5351	f	1	\N	\N
10104	EL MOLLE	9	5350	f	1	\N	\N
10105	EL ZAPALLAR	9	5353	f	1	\N	\N
10106	LA MARAVILLA	9	5351	f	1	\N	\N
10107	LA PAMPA	9	5361	f	1	\N	\N
10108	LA PERLITA	9	5350	f	1	\N	\N
10109	LOS FRANCES	9	5350	f	1	\N	\N
10110	LOS NACIMIENTOS	9	5353	f	1	\N	\N
10111	LOS PALACIOS	9	5351	f	1	\N	\N
10112	LOS TAMBILLOS	9	5361	f	1	\N	\N
10113	PAGANCILLO	9	5369	f	1	\N	\N
10114	PASO SAN ISIDRO	9	5351	f	1	\N	\N
10115	PUERTO ALEGRE	9	5361	f	1	\N	\N
10116	SAN BERNARDO	9	5350	f	1	\N	\N
10117	SANTA CLARA	9	5351	f	1	\N	\N
10118	VILLA UNION	9	5350	f	1	\N	\N
10119	EL DIVISADERO	9	5470	f	1	\N	\N
10120	ALTO CARRIZAL	9	5361	f	1	\N	\N
10121	ANGULOS	9	5361	f	1	\N	\N
10122	ANTINACO	9	5361	f	1	\N	\N
10123	BARRIO DE GALLI	9	5361	f	1	\N	\N
10124	CARRIZALILLO	9	5361	f	1	\N	\N
10125	EL CHOCOY	9	5361	f	1	\N	\N
10126	EL JUMEAL	9	5365	f	1	\N	\N
10127	EL PEDREGAL	9	5361	f	1	\N	\N
10128	FAMATINA	9	5365	f	1	\N	\N
10129	LA BANDA	9	5365	f	1	\N	\N
10130	LA CUADRA	9	5361	f	1	\N	\N
10131	LAS GREDAS	9	5365	f	1	\N	\N
10132	LOS CORRALES	9	5361	f	1	\N	\N
10133	PITUIL	9	5361	f	1	\N	\N
10134	PLAZA NUEVA	9	5365	f	1	\N	\N
10135	PLAZA VIEJA	9	5361	f	1	\N	\N
10136	SANTA CRUZ	9	5361	f	1	\N	\N
10137	SANTO DOMINGO	9	5361	f	1	\N	\N
10138	BELLA VISTA	9	5381	f	1	\N	\N
10139	ESQUINA DEL NORTE	9	5380	f	1	\N	\N
10140	SANTA RITA LA ZANJA	9	5276	f	1	\N	\N
10141	ALCAZAR	9	5385	f	1	\N	\N
10142	TAMA	9	5385	f	1	\N	\N
10143	CHILA	9	5385	f	1	\N	\N
10144	COLONIA ALFREDO	9	5380	f	1	\N	\N
10145	EL PUESTO	9	5385	f	1	\N	\N
10146	FALDA DE CITAN	9	5385	f	1	\N	\N
10147	LA LOMITA	9	5385	f	1	\N	\N
10148	LA MERCED	9	5385	f	1	\N	\N
10149	LA REPRESA	9	5385	f	1	\N	\N
10150	LAS HIGUERAS	9	5385	f	1	\N	\N
10151	PACATALA	9	5385	f	1	\N	\N
10152	PUNTA DE LOS LLANOS	9	5384	f	1	\N	\N
10153	TASQUIN	9	5385	f	1	\N	\N
10154	TUIZON	9	5385	f	1	\N	\N
10155	VILLA CASANA	9	5471	f	1	\N	\N
10156	AGUA COLORADA	9	5383	f	1	\N	\N
10157	BAJO GRANDE	9	5383	f	1	\N	\N
10158	BALDE SALADO	9	5383	f	1	\N	\N
10159	BALDES DE PACHECO	9	5276	f	1	\N	\N
10160	CISCO	9	5383	f	1	\N	\N
10161	EL CHUSCO	9	5276	f	1	\N	\N
10162	EL QUEBRACHO	9	5383	f	1	\N	\N
10163	ESQUINA DEL SUD	9	5383	f	1	\N	\N
10164	ILIAR	9	5381	f	1	\N	\N
10165	LA FLORIDA	9	5276	f	1	\N	\N
10166	LA HUERTA	9	5383	f	1	\N	\N
10167	LA TRAMPA	9	5383	f	1	\N	\N
10168	LAS VERTIENTES	9	5276	f	1	\N	\N
10169	LOMA BLANCA	9	5381	f	1	\N	\N
10170	LOMA LARGA	9	5383	f	1	\N	\N
10171	NEPES	9	5276	f	1	\N	\N
10172	OLTA	9	5383	f	1	\N	\N
10173	SIMBOLAR	9	5276	f	1	\N	\N
10174	TALA VERDE	9	5383	f	1	\N	\N
10175	TALVA	9	5381	f	1	\N	\N
10176	VERDE OLIVO	9	5276	f	1	\N	\N
10177	CHAMICAL	9	5380	f	1	\N	\N
10178	EL MOLLAR	9	5381	f	1	\N	\N
10179	AGUADITA	9	5385	f	1	\N	\N
10180	ATILES	9	5385	f	1	\N	\N
10181	CASANGATE	9	5385	f	1	\N	\N
10182	CHIMENEA	9	5385	f	1	\N	\N
10183	EL BARRANCO	9	5385	f	1	\N	\N
10184	EL PORTEZUELO	9	5385	f	1	\N	\N
10185	EL POTRERILLO	9	5385	f	1	\N	\N
10186	EL POTRERO	9	5385	f	1	\N	\N
10187	HUAJA	9	5385	f	1	\N	\N
10188	ILISCO	9	5471	f	1	\N	\N
10189	LA ESQUINA	9	5471	f	1	\N	\N
10190	LA TORDILLA	9	5471	f	1	\N	\N
10191	LA YESERA	9	5471	f	1	\N	\N
10192	LOS ALGARROBOS	9	5385	f	1	\N	\N
10193	MALANZAN	9	5385	f	1	\N	\N
10194	MOLLACO	9	5385	f	1	\N	\N
10195	NACATE	9	5385	f	1	\N	\N
10196	PUESTO DE LOS SANCHEZ	9	5471	f	1	\N	\N
10197	RETAMAL	9	5385	f	1	\N	\N
10198	RIO DE LAS CA	9	5385	f	1	\N	\N
10199	SALANA	9	5385	f	1	\N	\N
10200	SAN ANTONIO	9	5471	f	1	\N	\N
10201	SOLCA	9	5385	f	1	\N	\N
10202	TUANI	9	5385	f	1	\N	\N
10203	EL ALTILLO	9	5355	f	1	\N	\N
10204	EL CONDADO	9	5355	f	1	\N	\N
10205	LAS AGUADITAS	9	5355	f	1	\N	\N
10206	PADERCITAS	9	5355	f	1	\N	\N
10207	RIVADAVIA	9	5355	f	1	\N	\N
10208	VILLA CASTELLI	9	5355	f	1	\N	\N
10209	AGUA COLORADA	9	5275	f	1	\N	\N
10210	ALTILLO DEL MEDIO	9	5274	f	1	\N	\N
10211	AMBIL	9	5475	f	1	\N	\N
10212	CATUNA	9	5275	f	1	\N	\N
10213	CHA	9	5276	f	1	\N	\N
10214	COLONIA ORTIZ DE OCAMPO	9	5275	f	1	\N	\N
10215	COMANDANTE LEAL	9	5272	f	1	\N	\N
10216	DIQUE DE ANZULON	9	5275	f	1	\N	\N
10217	DIQUE LOS SAUCES	9	5274	f	1	\N	\N
10218	EL CARRIZAL	9	5475	f	1	\N	\N
10219	EL CERCO	9	5475	f	1	\N	\N
10220	EL CIENAGO	9	5275	f	1	\N	\N
10221	EL FRAILE	9	5274	f	1	\N	\N
10222	EL QUEMADO	9	5475	f	1	\N	\N
10223	EL VERDE	9	5275	f	1	\N	\N
10224	ESQUINA GRANDE	9	5275	f	1	\N	\N
10225	FRANCISCO ORTIZ DE OCAMPO	9	5275	f	1	\N	\N
10226	LA AGUADITA	9	5275	f	1	\N	\N
10227	LA DORA	9	5475	f	1	\N	\N
10228	LA IGUALDAD	9	5474	f	1	\N	\N
10229	LAS PALOMAS	9	5275	f	1	\N	\N
10230	LOS AGUIRRES	9	5275	f	1	\N	\N
10231	LOS ALANICES	9	5275	f	1	\N	\N
10232	LOS BARRIACITOS	9	5274	f	1	\N	\N
10233	LOS MISTOLES	9	5275	f	1	\N	\N
10234	MILAGRO	9	5274	f	1	\N	\N
10235	OLPAS	9	5275	f	1	\N	\N
10236	PIEDRA LARGA	9	5475	f	1	\N	\N
10237	POZO DEL MEDIO	9	5274	f	1	\N	\N
10238	SAN CRISTOBAL	9	5274	f	1	\N	\N
10239	SAN JOSE	9	5475	f	1	\N	\N
10240	TORRECITAS	9	5275	f	1	\N	\N
10241	VILLA SANTA RITA	9	5275	f	1	\N	\N
10242	AGUAYO	9	5473	f	1	\N	\N
10243	CA	9	5471	f	1	\N	\N
10244	CORRAL DE ISAAC	9	5471	f	1	\N	\N
10245	CORTADERAS	9	5381	f	1	\N	\N
10246	CUATRO ESQUINAS	9	5473	f	1	\N	\N
10247	EL BALDE	9	5471	f	1	\N	\N
10248	EL CALDEN	9	5717	f	1	\N	\N
10249	EL CATORCE	9	5474	f	1	\N	\N
10250	EL VALLECITO	9	5360	f	1	\N	\N
10251	LA ISLA	9	5274	f	1	\N	\N
10252	NUEVA ESPERANZA	9	5473	f	1	\N	\N
10253	POZO DE LA PIEDRA	9	5473	f	1	\N	\N
10254	PUESTO DE CARRIZO	9	5471	f	1	\N	\N
10255	PUESTO DICHOSO	9	5471	f	1	\N	\N
10256	SAN ANTONIO	9	5473	f	1	\N	\N
10257	SANTO DOMINGO	9	5473	f	1	\N	\N
10258	SIEMPRE VERDE	9	5473	f	1	\N	\N
10259	ULAPES	9	5473	f	1	\N	\N
10260	VILLA NIDIA	9	5473	f	1	\N	\N
10261	AMANA	9	5386	f	1	\N	\N
10262	LA TORRE	9	5386	f	1	\N	\N
10263	LOS COLORADOS	9	5386	f	1	\N	\N
10264	PAGANZO	9	5386	f	1	\N	\N
10265	PATQUIA	9	5386	f	1	\N	\N
10266	SALINAS DE BUSTOS	9	5386	f	1	\N	\N
10267	ABRA VERDE	9	5470	f	1	\N	\N
10268	AGUA BLANCA	9	5471	f	1	\N	\N
10269	AGUA DE LA PIEDRA	9	5475	f	1	\N	\N
10270	AGUA DE PIEDRA	9	5470	f	1	\N	\N
10271	ALTO BAYO	9	5470	f	1	\N	\N
10272	BARRANQUITAS	9	5474	f	1	\N	\N
10273	CA	9	5470	f	1	\N	\N
10274	CASAS VIEJAS	9	5471	f	1	\N	\N
10275	CHEPES	9	5470	f	1	\N	\N
10276	DESIDERIO TELLO	9	5474	f	1	\N	\N
10277	EL ALTO	9	5470	f	1	\N	\N
10278	EL BARREAL	9	5470	f	1	\N	\N
10279	EL CINCUENTA	9	5470	f	1	\N	\N
10280	EL POTRERILLO	9	5475	f	1	\N	\N
10281	EL TALA	9	5471	f	1	\N	\N
10282	LA AGUADA	9	5470	f	1	\N	\N
10283	LA CALERA	9	5471	f	1	\N	\N
10284	LA CALLANA	9	5471	f	1	\N	\N
10285	LA CONSULTA	9	5470	f	1	\N	\N
10286	LA JARILLA	9	5471	f	1	\N	\N
10287	LA LAGUNA	9	5471	f	1	\N	\N
10288	LA PINTADA	9	5470	f	1	\N	\N
10289	LA PRIMAVERA	9	5470	f	1	\N	\N
10290	LA REFORMA	9	5471	f	1	\N	\N
10291	LAS SALINAS	9	5471	f	1	\N	\N
10292	LAS TOSCAS	9	5471	f	1	\N	\N
10293	LAS TUSCAS	9	5470	f	1	\N	\N
10294	LOS CORIAS	9	5471	f	1	\N	\N
10295	LOS OROS	9	5470	f	1	\N	\N
10296	MASCASIN	9	5471	f	1	\N	\N
10297		9	5471	f	1	\N	\N
10298	PORTEZUELO DE LOS ARCE	9	5471	f	1	\N	\N
10299	PUNTA DEL CERRO	9	5470	f	1	\N	\N
10300	QUEBRADA DEL VALLECITO	9	5471	f	1	\N	\N
10301	REAL DEL CADILLO	9	5471	f	1	\N	\N
10302	SAN JOSE	9	5471	f	1	\N	\N
10303	SAN RAFAEL	9	5471	f	1	\N	\N
10304	SANTA CRUZ	9	5470	f	1	\N	\N
10305	TAMA	9	5385	f	1	\N	\N
10306	TOTORAL	9	5471	f	1	\N	\N
10307	VALLE HERMOSO	9	5471	f	1	\N	\N
10308	VILLA CHEPES	9	5471	f	1	\N	\N
10309	ALPASINCHE	9	5325	f	1	\N	\N
10310	AMUSCHINA	9	5329	f	1	\N	\N
10311	ANDOLUCAS	9	5329	f	1	\N	\N
10312	CHAUPIHUASI	9	5327	f	1	\N	\N
10313	CUIPAN	9	5329	f	1	\N	\N
10314	EL RETIRO	9	5325	f	1	\N	\N
10315	LA PIRGUA	9	5325	f	1	\N	\N
10316	LA PLAZA	9	5329	f	1	\N	\N
10317	LAS TALAS	9	5329	f	1	\N	\N
10318	LOROHUASI	9	5325	f	1	\N	\N
10319	LOS OLIVARES	9	5327	f	1	\N	\N
10320	LOS ROBLES	9	5329	f	1	\N	\N
10321	SALICAS	9	5327	f	1	\N	\N
10322	SCHAQUI	9	5329	f	1	\N	\N
10323	SURIYACO	9	5329	f	1	\N	\N
10324	TUYUBIL	9	5329	f	1	\N	\N
10325	EL HUACO	9	5301	f	1	\N	\N
10326	HUACO	9	5301	f	1	\N	\N
10327	LAS BOMBAS	9	5301	f	1	\N	\N
10328	VILLA BUSTOS	9	5301	f	1	\N	\N
10329	VILLA SANAGASTA	9	5301	f	1	\N	\N
10330	EL HORNO	9	5357	f	1	\N	\N
10331	LA BANDA	9	5359	f	1	\N	\N
10332	PE	9	5359	f	1	\N	\N
10333	POTRERO GRANDE	9	5359	f	1	\N	\N
10334	VALLE HERMOSO	9	5359	f	1	\N	\N
10335	VINCHINA	9	5357	f	1	\N	\N
10336	ALTO JAGUEL	9	5359	f	1	\N	\N
10337	BAJO JAGUEL	9	5359	f	1	\N	\N
10338	CASA PINTADA	9	5359	f	1	\N	\N
10339	DISTRITO PUEBLO	9	5359	f	1	\N	\N
10340	JAGUE	9	5359	f	1	\N	\N
10341	LA CIENAGA	9	5350	f	1	\N	\N
10342	COLONIA SANTA ROSA AGUIRRE	14	2357	f	1	\N	\N
10343	MALBRAN	14	2354	f	1	\N	\N
10479	KILOMETRO 18	14	4233	f	1	\N	\N
10344	PINTO VILLA GENERAL MITRE	14	2356	f	1	\N	\N
10345	BUEN LUGAR	14	4301	f	1	\N	\N
10346	CAMPO GALLO	14	3747	f	1	\N	\N
10347	CAMPO GRANDE	14	4301	f	1	\N	\N
10348	CEJAS	14	4301	f	1	\N	\N
10349	CUQUENOS	14	4301	f	1	\N	\N
10350	EL BA	14	4301	f	1	\N	\N
10351	EL MILAGRO	14	4301	f	1	\N	\N
10352	EL OLIVAR	14	4301	f	1	\N	\N
10353	EL PORVENIR	14	4301	f	1	\N	\N
10354	ESTEROS	14	4301	f	1	\N	\N
10355	FORTUNA	14	4301	f	1	\N	\N
10356	HUACHANA	14	4301	f	1	\N	\N
10357	LA PALOMA	14	4301	f	1	\N	\N
10358	LAS PALMITAS	14	4301	f	1	\N	\N
10359	MAJANCITO	14	4301	f	1	\N	\N
10360	MONTEVIDEO	14	4301	f	1	\N	\N
10361	MORADITO	14	4301	f	1	\N	\N
10362	NARANJITO	14	4301	f	1	\N	\N
10363	NORQUEOJ	14	4301	f	1	\N	\N
10364	NUEVA GRANADA	14	4301	f	1	\N	\N
10365	POZO DEL CASTA	14	4301	f	1	\N	\N
10366	POZO GRANDE	14	4301	f	1	\N	\N
10367	RANCHITOS	14	4301	f	1	\N	\N
10368	RETIRO	14	4301	f	1	\N	\N
10369	SACHAYOJ	14	3731	f	1	\N	\N
10370	SANTA CRUZ	14	4301	f	1	\N	\N
10371	SANTA ROSA	14	3749	f	1	\N	\N
10372	SANTOS LUGARES	14	4301	f	1	\N	\N
10373	TACA	14	4301	f	1	\N	\N
10374	TACO POZO	14	4301	f	1	\N	\N
10375	TARPUNA	14	4301	f	1	\N	\N
10376	VILLA PALMAR	14	4301	f	1	\N	\N
10377	ALBARDON	14	4208	f	1	\N	\N
10378	ALBARDON CHU	14	4208	f	1	\N	\N
10379	AYUNCHA	14	4208	f	1	\N	\N
10380	BURRA HUA	14	4208	f	1	\N	\N
10381	CA	14	4201	f	1	\N	\N
10382	EL REMANSO	14	4208	f	1	\N	\N
10383	ISLA VERDE	14	4212	f	1	\N	\N
10384	VILLA ATAMISQUI	14	4317	f	1	\N	\N
10385	COLONIA DORA	14	4332	f	1	\N	\N
10386	HERRERA	14	4328	f	1	\N	\N
10387	ICA	14	4334	f	1	\N	\N
10388	LUGONES	14	4326	f	1	\N	\N
10389	REAL SAYANA	14	4334	f	1	\N	\N
10390	ABRA GRANDE	14	4336	f	1	\N	\N
10391	ALTO POZO	14	4302	f	1	\N	\N
10392	ANTAJE	14	4302	f	1	\N	\N
10393	ARDILES	14	4302	f	1	\N	\N
10394	ARDILES DE LA COSTA	14	4302	f	1	\N	\N
10395	BARRIO ESTE	14	4300	f	1	\N	\N
10396	BEJAN	14	4225	f	1	\N	\N
10397	CA	14	4301	f	1	\N	\N
10398	CHA	14	4302	f	1	\N	\N
10399	CHAUPI POZO	14	4302	f	1	\N	\N
10400	CLODOMIRA	14	4338	f	1	\N	\N
10401	COLONIAS	14	4302	f	1	\N	\N
10402	COLONIA MARIA LUISA	14	4300	f	1	\N	\N
10403	CORVALANES	14	4302	f	1	\N	\N
10404	CUYOJ	14	4300	f	1	\N	\N
10405	EL AIBE	14	4302	f	1	\N	\N
10406	EL ALAMBRADO	14	4300	f	1	\N	\N
10407	EL BARRIAL	14	4300	f	1	\N	\N
10408	EL BOSQUE	14	4300	f	1	\N	\N
10409	EL CARMEN	14	4300	f	1	\N	\N
10410	EL CEBOLLIN	14	4302	f	1	\N	\N
10411	EL PARAISO	14	4300	f	1	\N	\N
10412	EL PUENTE	14	4302	f	1	\N	\N
10413	EL ROSARIO	14	4300	f	1	\N	\N
10414	KILOMETRO 661	14	4300	f	1	\N	\N
10415	KILOMETRO 665	14	4300	f	1	\N	\N
10416	KISKA HURMANA	14	4302	f	1	\N	\N
10417	LA BANDA	14	4300	f	1	\N	\N
10418	LA CA	14	4302	f	1	\N	\N
10419	LA CUARTEADA	14	4302	f	1	\N	\N
10420	LA FALDA	14	4302	f	1	\N	\N
10421	LA GERMANIA	14	4302	f	1	\N	\N
10422	LA ISLA	14	4300	f	1	\N	\N
10423	LA VUELTA	14	4302	f	1	\N	\N
10424	LAS COLONIAS	14	4302	f	1	\N	\N
10425	LAS HERMANAS	14	4300	f	1	\N	\N
10426	LOS ALDERETES	14	4302	f	1	\N	\N
10427	LOS DIAZ	14	4302	f	1	\N	\N
10428	LOS DOCE QUEBRACHOS	14	4302	f	1	\N	\N
10429	LOS GALLARDOS	14	4302	f	1	\N	\N
10430	LOS HERREROS	14	4302	f	1	\N	\N
10431	LOS NARANJOS	14	4300	f	1	\N	\N
10432	LOS PUESTOS	14	4302	f	1	\N	\N
10433	LOS PUNTOS	14	4302	f	1	\N	\N
10434	MEDIA FLOR	14	4336	f	1	\N	\N
10435	NUEVA ANTAJE	14	4300	f	1	\N	\N
10436	NUEVA TRINIDAD	14	4300	f	1	\N	\N
10437	PALERMO	14	4302	f	1	\N	\N
10438	QUISHCA	14	4302	f	1	\N	\N
10439	QUITA PUNCO	14	4302	f	1	\N	\N
10440	RINCON	14	4300	f	1	\N	\N
10441	RUBIA MORENO	14	4300	f	1	\N	\N
10442	SAN CARLOS	14	4300	f	1	\N	\N
10443	SAN JUAN	14	4300	f	1	\N	\N
10444	SAN LORENZO	14	4302	f	1	\N	\N
10445	SAN MARTIN	14	4302	f	1	\N	\N
10446	SAN RAMON	14	4302	f	1	\N	\N
10447	SAN ROQUE	14	4302	f	1	\N	\N
10448	SANTA CRUZ	14	4302	f	1	\N	\N
10449	SANTA RITA	14	4302	f	1	\N	\N
10450	SANTA ROSA	14	4302	f	1	\N	\N
10451	SANTOS LUGARES	14	4300	f	1	\N	\N
10452	SIMBOLAR	14	4339	f	1	\N	\N
10453	SINQUEN PUNCO	14	4302	f	1	\N	\N
10454	SURI POZO	14	4302	f	1	\N	\N
10455	TAPERAS	14	4302	f	1	\N	\N
10456	TRAMO 16	14	4301	f	1	\N	\N
10457	VILLA UNION	14	4300	f	1	\N	\N
10458	BANDERA	14	3064	f	1	\N	\N
10459	FORTIN INCA	14	3062	f	1	\N	\N
10460	GUARDIA ESCOLTA	14	3062	f	1	\N	\N
10461	ANTILO	14	4225	f	1	\N	\N
10462	EL BARRIAL	14	4225	f	1	\N	\N
10463	EL CHURQUI	14	4225	f	1	\N	\N
10464	LAS CEJAS	14	4221	f	1	\N	\N
10465	SANTIAGO DEL ESTERO	14	4200	f	1	\N	\N
10466	25 DE MAYO SUD	14	4231	f	1	\N	\N
10467	ANCAJAN	14	4233	f	1	\N	\N
10468	BALDE POZO	14	4237	f	1	\N	\N
10469	BARRIO JARDIN	14	4230	f	1	\N	\N
10470	CERRO RICO	14	4231	f	1	\N	\N
10471	CHA	14	4230	f	1	\N	\N
10472	CHILLIMO	14	4237	f	1	\N	\N
10473	EL ABRA	14	4237	f	1	\N	\N
10474	EL SALVADOR	14	4231	f	1	\N	\N
10475	FLORIDA	14	4237	f	1	\N	\N
10476	GUATANA	14	4230	f	1	\N	\N
10477	KILOMETRO 1073	14	4230	f	1	\N	\N
10478	KILOMETRO 1098	14	4234	f	1	\N	\N
10480	KILOMETRO 3	14	4230	f	1	\N	\N
10481	LA ESPERANZA	14	4230	f	1	\N	\N
10482	LA ESQUINA	14	4230	f	1	\N	\N
10483	LA GUARDIA	14	4233	f	1	\N	\N
10484	LA LAGUNA	14	4230	f	1	\N	\N
10485	LA REPRESA	14	4233	f	1	\N	\N
10486	LAPRIDA	14	4205	f	1	\N	\N
10487	LAS FLORES	14	4230	f	1	\N	\N
10488	LAS PE	14	4237	f	1	\N	\N
10489	LOS RALOS	14	4230	f	1	\N	\N
10490	MENDOZA	14	4237	f	1	\N	\N
10491	MOJONCITO	14	4233	f	1	\N	\N
10492	POZO DE LA PUERTA	14	4230	f	1	\N	\N
10493	PUERTA DE LAS PIEDRAS	14	4230	f	1	\N	\N
10494	REMANSITO	14	4230	f	1	\N	\N
10495	RUMI ESQUINA	14	4234	f	1	\N	\N
10496	SAN JOSE	14	4237	f	1	\N	\N
10497	SAN JUAN	14	4233	f	1	\N	\N
10498	SAN JUANCITO	14	4233	f	1	\N	\N
10499	SAN PEDRO	14	4233	f	1	\N	\N
10500	VILLA COINOR	14	4230	f	1	\N	\N
10501	ZORRO HUARCUNA	14	4237	f	1	\N	\N
10502	BELGRANO	14	4301	f	1	\N	\N
10503	DOS ARBOLES	14	4452	f	1	\N	\N
10504	MANGA BAJADA	14	4301	f	1	\N	\N
10505	MONTE QUEMADO	14	3714	f	1	\N	\N
10506	PAMPA DE LOS GUANACOS	14	3712	f	1	\N	\N
10507	RIO MUERTO	14	4301	f	1	\N	\N
10508	SAN JOSE DEL BOQUERON	14	4301	f	1	\N	\N
10509	SAN VICENTE	14	4301	f	1	\N	\N
10510	VINAL VIEJO	14	4301	f	1	\N	\N
10511	BANDERA BAJADA	14	4301	f	1	\N	\N
10512	CALLEJON BAJADA	14	4301	f	1	\N	\N
10513	CANTEROS	14	4301	f	1	\N	\N
10514	CARDON ESQUINA	14	4301	f	1	\N	\N
10515	CASPI CORRAL	14	4301	f	1	\N	\N
10516	CHILE	14	4301	f	1	\N	\N
10517	DIQUE FIGUEROA	14	4301	f	1	\N	\N
10518	EL CHA	14	4301	f	1	\N	\N
10519	EL PIRUCHO	14	4301	f	1	\N	\N
10520	EL QUEMADO	14	4301	f	1	\N	\N
10521	JUMI VIEJO	14	4301	f	1	\N	\N
10522	LA PACIENCIA	14	4301	f	1	\N	\N
10523	PALIZAS	14	4301	f	1	\N	\N
10524	PORONGOS	14	4301	f	1	\N	\N
10525	QUEBRACHAL	14	4301	f	1	\N	\N
10526	REPARO	14	4301	f	1	\N	\N
10527	RINCON	14	4301	f	1	\N	\N
10528	SAN JORGE	14	4301	f	1	\N	\N
10529	SAN JOSE	14	4301	f	1	\N	\N
10530	SAN PABLO	14	4301	f	1	\N	\N
10531	SAN ROQUE	14	4301	f	1	\N	\N
10532	SAN VICENTE	14	4301	f	1	\N	\N
10533	SANTA RITA	14	4301	f	1	\N	\N
10534	SANTA ROSA	14	4354	f	1	\N	\N
10535	SAUCE ESQUINA	14	4301	f	1	\N	\N
10536	TAJAMAR	14	4301	f	1	\N	\N
10537	VACA HUA	14	4353	f	1	\N	\N
10538	A	14	3760	f	1	\N	\N
10539	AVERIAS	14	3766	f	1	\N	\N
10540	EL MALACARA	14	3761	f	1	\N	\N
10541	LOS JURIES	14	3763	f	1	\N	\N
10542	TRES CERROS	14	4237	f	1	\N	\N
10543	LOMA DE YESO	14	4238	f	1	\N	\N
10544	9 DE JULIO	14	4238	f	1	\N	\N
10545	ABRA DE QUIMIL	14	4238	f	1	\N	\N
10546	AGUJEREADO	14	4238	f	1	\N	\N
10547	AHI VEREMOS	14	4238	f	1	\N	\N
10548	AIBALITO	14	4238	f	1	\N	\N
10549	CAMPO VERDE	14	4238	f	1	\N	\N
10550	CODILLO	14	4238	f	1	\N	\N
10551	DO	14	4225	f	1	\N	\N
10552	EL CADILLO	14	4238	f	1	\N	\N
10553	EL CARMEN	14	4238	f	1	\N	\N
10554	EL PORVENIR	14	4238	f	1	\N	\N
10555	EL PUESTITO	14	4238	f	1	\N	\N
10556	EL QUILLIN	14	4234	f	1	\N	\N
10557	EL SIMBOLAR	14	4238	f	1	\N	\N
10558	ILIAGES	14	4238	f	1	\N	\N
10559	JUMIAL	14	4238	f	1	\N	\N
10560	KILOMETRO 1121	14	4234	f	1	\N	\N
10561	LA CHILCA	14	4238	f	1	\N	\N
10562	LAS FLORES	14	4234	f	1	\N	\N
10563	LAS JUNTAS	14	4238	f	1	\N	\N
10564	LAS MARAVILLAS	14	4238	f	1	\N	\N
10565	LAS TALITAS	14	4238	f	1	\N	\N
10566	LOS COBRES	14	4238	f	1	\N	\N
10567	LOS CORREAS	14	4238	f	1	\N	\N
10568	MANGRULLO	14	4234	f	1	\N	\N
10569	MEDIO MUNDO	14	4238	f	1	\N	\N
10570	MISTOL MUYOJ	14	4225	f	1	\N	\N
10571	MORON	14	4238	f	1	\N	\N
10572	PALMITAS	14	4238	f	1	\N	\N
10573	PAMPA POZO	14	4238	f	1	\N	\N
10574	POZANCON	14	4238	f	1	\N	\N
10575	POZO CABADO	14	4238	f	1	\N	\N
10576	POZO HUASCHO	14	4225	f	1	\N	\N
10577	PROVIDENCIA	14	4238	f	1	\N	\N
10578	PUESTO DE DIAZ	14	4238	f	1	\N	\N
10579	PUESTO DEL MEDIO	14	4238	f	1	\N	\N
10580	QUEBRACHOS	14	4225	f	1	\N	\N
10581	SAN ANTONIO	14	4234	f	1	\N	\N
10582	SAN ANTONIO	14	4238	f	1	\N	\N
10583	SAN JOSE	14	4238	f	1	\N	\N
10584	SAN JUAN	14	4238	f	1	\N	\N
10585	SAN LORENZO	14	4238	f	1	\N	\N
10586	SAN PEDRO	14	4238	f	1	\N	\N
10587	SAN RAMON	14	4238	f	1	\N	\N
10588	SANTA BARBARA	14	4208	f	1	\N	\N
10589	TABLEADO	14	4238	f	1	\N	\N
10590	TALA POZO	14	4238	f	1	\N	\N
10591	TIBILAR	14	4238	f	1	\N	\N
10592	TONZU	14	4234	f	1	\N	\N
10593	VILLA GUASAYAN	14	4238	f	1	\N	\N
10594	VILLARES	14	4238	f	1	\N	\N
10595	EL CHARCO	14	4306	f	1	\N	\N
10596	LA FORTUNA	14	4304	f	1	\N	\N
10597	LAS ORELLANAS	14	4304	f	1	\N	\N
10598	POZO HONDO	14	4184	f	1	\N	\N
10599	SAN GREGORIO	14	4301	f	1	\N	\N
10600	COLONIA SIEGEL	14	4356	f	1	\N	\N
10601	EL CUADRADO	14	3765	f	1	\N	\N
10602	MATARA	14	4356	f	1	\N	\N
10603	SUNCHO CORRAL	14	4350	f	1	\N	\N
10604	TOBAS	14	3752	f	1	\N	\N
10605	VILELAS	14	3752	f	1	\N	\N
10606	CA	14	4208	f	1	\N	\N
10607	CA	14	4315	f	1	\N	\N
10608	CHU	14	4208	f	1	\N	\N
10609	DIENTE DEL ARADO	14	4208	f	1	\N	\N
10610	DORMIDA	14	4208	f	1	\N	\N
10611	EL MULATO	14	4208	f	1	\N	\N
10612	EL PINTO	14	4208	f	1	\N	\N
10613	JUMI POZO	14	4208	f	1	\N	\N
10614	KILOMETRO 88	14	4208	f	1	\N	\N
10615	LA NORIA	14	4208	f	1	\N	\N
10616	LA REVANCHA	14	4208	f	1	\N	\N
10617	LOMITAS	14	4208	f	1	\N	\N
10618	LORETO	14	4208	f	1	\N	\N
10619	MONTE REDONDO	14	4212	f	1	\N	\N
10620	MORAMPA	14	4208	f	1	\N	\N
10621	POZO CIEGO	14	4208	f	1	\N	\N
10622	PUESTO DE JUANES	14	4208	f	1	\N	\N
10623	RAMADITA	14	4208	f	1	\N	\N
10624	SAN GREGORIO	14	4208	f	1	\N	\N
10625	SAN ISIDRO	14	4208	f	1	\N	\N
10626	SAN JERONIMO	14	4208	f	1	\N	\N
10627	SAN JOSE	14	4208	f	1	\N	\N
10628	SAN JUAN	14	4208	f	1	\N	\N
10629	SAN MIGUEL	14	4208	f	1	\N	\N
10630	SAN PABLO	14	4208	f	1	\N	\N
10631	SAN VICENTE	14	4212	f	1	\N	\N
10632	SANDIA HUAJCHU	14	4208	f	1	\N	\N
10633	SANTA BARBARA FERREIRA	14	4208	f	1	\N	\N
10634	SANTA MARIA	14	4208	f	1	\N	\N
10635	TACA	14	4208	f	1	\N	\N
10636	TALA ATUN	14	4208	f	1	\N	\N
10637	TAQUETUYOJ	14	4208	f	1	\N	\N
10638	TONTOLA	14	4208	f	1	\N	\N
10639	TORO CHARQUINA	14	4208	f	1	\N	\N
10640	TOTORA PAMPA	14	4208	f	1	\N	\N
10641	TOTORAS	14	4208	f	1	\N	\N
10642	TUSCA POZO	14	4208	f	1	\N	\N
10643	TUSCA POZO	14	4212	f	1	\N	\N
10644	TUSCAYOJ	14	4208	f	1	\N	\N
10645	YALAN	14	4208	f	1	\N	\N
10646	YOLOHUASI	14	4208	f	1	\N	\N
10647	YULU HUASI	14	4208	f	1	\N	\N
10648	ALHUAMPA	14	3741	f	1	\N	\N
10649	AMAMA	14	4353	f	1	\N	\N
10650	GIRARDET	14	3736	f	1	\N	\N
10651	LIBERTAD	14	3745	f	1	\N	\N
10652	MONTE REDONDO	14	4301	f	1	\N	\N
10653	QUIMILI	14	3740	f	1	\N	\N
10654	TINTINA	14	3743	f	1	\N	\N
10655	WEISBURD	14	4351	f	1	\N	\N
10656	KILOMETRO 49	14	5258	f	1	\N	\N
10657	LA ISLA	14	5251	f	1	\N	\N
10658	SOL DE JULIO	14	5255	f	1	\N	\N
10659	VILLA OJO DE AGUA	14	5250	f	1	\N	\N
10660	BABILONIA	14	4301	f	1	\N	\N
10661	BAJO GRANDE	14	4301	f	1	\N	\N
10662	BOBADAL	14	4187	f	1	\N	\N
10663	CAMPO GRANDE	14	4189	f	1	\N	\N
10664	CASA VERDE	14	4301	f	1	\N	\N
10665	CHA	14	4301	f	1	\N	\N
10666	CHA	14	4301	f	1	\N	\N
10667	EL MOJON	14	4197	f	1	\N	\N
10668	EL PORVENIR	14	4301	f	1	\N	\N
10669	EL REMATE	14	4195	f	1	\N	\N
10670	ESTECO	14	4301	f	1	\N	\N
10671	HOYO CERCO	14	4301	f	1	\N	\N
10672	HU	14	4301	f	1	\N	\N
10673	LA LOMADA	14	4301	f	1	\N	\N
10674	LOMA NEGRA	14	4302	f	1	\N	\N
10675	NUEVA ESPERANZA	14	4197	f	1	\N	\N
10676	NUEVO SIMBOLAR	14	4301	f	1	\N	\N
10677	POTRERO BAJADA	14	4301	f	1	\N	\N
10678	POZO DEL SIMBOL	14	4301	f	1	\N	\N
10679	RANCHITOS	14	4301	f	1	\N	\N
10680	SAN LUIS	14	4301	f	1	\N	\N
10681	SAN RAMON	14	4339	f	1	\N	\N
10682	SANTO DOMINGO PELLEGRINI	14	4301	f	1	\N	\N
10683	SORIA BAJADA	14	4301	f	1	\N	\N
10684	TACA	14	4301	f	1	\N	\N
10685	VILLA NUEVA	14	4301	f	1	\N	\N
10686	SUMAMPA	14	5253	f	1	\N	\N
10687	ABRA DE LA CRUZ	14	4225	f	1	\N	\N
10688	ABRAS DEL MARTIRIZADO	14	4225	f	1	\N	\N
10689	AGUADA	14	4220	f	1	\N	\N
10690	ALGARROBALES	14	4304	f	1	\N	\N
10691	ALPA PUCA	14	4225	f	1	\N	\N
10692	AMAPOLA	14	4223	f	1	\N	\N
10693	ANJULI	14	4220	f	1	\N	\N
10694	BAHOMA	14	4220	f	1	\N	\N
10695	BAJO VERDE	14	4223	f	1	\N	\N
10696	BARRIALITO	14	4225	f	1	\N	\N
10697	BAUMAN	14	4225	f	1	\N	\N
10698	BEBIDAS	14	4225	f	1	\N	\N
10699	BUENA VISTA	14	4220	f	1	\N	\N
10700	CA	14	4220	f	1	\N	\N
10701	CA	14	4220	f	1	\N	\N
10702	CA	14	4223	f	1	\N	\N
10703	CHA	14	4225	f	1	\N	\N
10704	CHA	14	4304	f	1	\N	\N
10705	CHA	14	4220	f	1	\N	\N
10706	CHA	14	4225	f	1	\N	\N
10707	CHURQUI	14	4301	f	1	\N	\N
10708	COLONIA TINCO	14	4220	f	1	\N	\N
10709	EL ALAMBRADO	14	4223	f	1	\N	\N
10710	EL MANANTIAL	14	4220	f	1	\N	\N
10711	EL PUESTO	14	4223	f	1	\N	\N
10712	EL RETIRO	14	4223	f	1	\N	\N
10713	EL RINCON	14	4220	f	1	\N	\N
10714	ESPINAL	14	4220	f	1	\N	\N
10715	ESTANCIA VIEJA	14	4220	f	1	\N	\N
10716	GALEANO	14	4220	f	1	\N	\N
10717	GRAMILLA	14	4304	f	1	\N	\N
10718	HUASCHO PATILLA	14	4220	f	1	\N	\N
10719	ISLA DE LOS CASTILLOS	14	4220	f	1	\N	\N
10720	ISLA DE LOS SOTELOS	14	4304	f	1	\N	\N
10721	LA AGUADA	14	4220	f	1	\N	\N
10722	LA SOLEDAD	14	4225	f	1	\N	\N
10723	LOMA DEL MEDIO	14	4223	f	1	\N	\N
10724	LORO HUASI	14	4220	f	1	\N	\N
10725	LOS CASTILLOS	14	4220	f	1	\N	\N
10726	LOS DECIMAS	14	4221	f	1	\N	\N
10727	LOS FIERROS	14	4220	f	1	\N	\N
10728	MANANTIALES	14	4220	f	1	\N	\N
10729	MANSUPA	14	4220	f	1	\N	\N
10730	PALMA REDONDA	14	4223	f	1	\N	\N
10731	PATILLO	14	4225	f	1	\N	\N
10732	PEREZ DE ZURITA	14	4221	f	1	\N	\N
10733	PUESTO DE VIEYRA	14	4225	f	1	\N	\N
10734	PUESTO DEL RETIRO	14	4223	f	1	\N	\N
10735	PUNTA POZO	14	4225	f	1	\N	\N
10736	QUEBRACHOS	14	4225	f	1	\N	\N
10737	QUERA	14	4225	f	1	\N	\N
10738	SAN CARLOS	14	4225	f	1	\N	\N
10739	SAN COSME	14	4225	f	1	\N	\N
10740	SAN PABLO	14	4220	f	1	\N	\N
10741	TACAMAMPA	14	4220	f	1	\N	\N
10742	TALA	14	4220	f	1	\N	\N
10743	TALA POZO	14	4223	f	1	\N	\N
10744	TAQUELLO	14	4223	f	1	\N	\N
10745	TERMAS DE RIO HONDO	14	4220	f	1	\N	\N
10746	VILLA BALNEARIA	14	4220	f	1	\N	\N
10747	VILLA RIO HONDO	14	4225	f	1	\N	\N
10748	YUTO YACA	14	4221	f	1	\N	\N
10749	YUTU YACO	14	4221	f	1	\N	\N
10750	CLAVEL BLANCO	14	2341	f	1	\N	\N
10751	NUEVA CERES	14	2340	f	1	\N	\N
10752	SELVA	14	2354	f	1	\N	\N
10753	ACOSTA	14	4302	f	1	\N	\N
10754	AGUAS COLORADAS	14	4301	f	1	\N	\N
10755	AREAS	14	4301	f	1	\N	\N
10756	BANEGAS	14	4302	f	1	\N	\N
10757	BELTRAN	14	4308	f	1	\N	\N
10758	COLONIA EL SIMBOLAR	14	4354	f	1	\N	\N
10759	DIQUE CHICO	14	4301	f	1	\N	\N
10760	EL CERCADO	14	4302	f	1	\N	\N
10761	FERNANDEZ	14	4322	f	1	\N	\N
10762	GUAYCURU	14	4302	f	1	\N	\N
10763	LA PAZ	14	4301	f	1	\N	\N
10764	LA RIVERA	14	4301	f	1	\N	\N
10765	LOS ARIAS	14	4301	f	1	\N	\N
10766	LOS PEREYRA	14	4301	f	1	\N	\N
10767	POZO LIMPIO	14	4301	f	1	\N	\N
10768	POZO VERDE	14	4301	f	1	\N	\N
10769	QUEBRACHO YACU	14	4301	f	1	\N	\N
10770	ROMANOS	14	4302	f	1	\N	\N
10771	SANTO DOMINGO ROBLES	14	4301	f	1	\N	\N
10772	SARMIENTO	14	4302	f	1	\N	\N
10773	TABLADA DEL BOQUERON	14	4301	f	1	\N	\N
10774	TURENA	14	4302	f	1	\N	\N
10775	TUSCA BAJADA	14	4301	f	1	\N	\N
10776	VILLA HIPOLITA	14	4301	f	1	\N	\N
10777	VILMER	14	4302	f	1	\N	\N
10778	BARRANCAS	14	4319	f	1	\N	\N
10779	LOS TELARES	14	4321	f	1	\N	\N
10780	ORATORIO	14	5257	f	1	\N	\N
10781	BREA POZO	14	4313	f	1	\N	\N
10782	LA HIGUERA	14	4301	f	1	\N	\N
10783	GARZA	14	4324	f	1	\N	\N
10784	ARRAGA	14	4206	f	1	\N	\N
10785	KILOMETRO 112	14	4208	f	1	\N	\N
10786	KILOMETRO 118	14	4208	f	1	\N	\N
10787	KILOMETRO 120	14	4208	f	1	\N	\N
10788	NUEVA FRANCIA	14	4206	f	1	\N	\N
10789	SAUCE SOLO	14	4206	f	1	\N	\N
10790	AGUA HEDIONDA	12	5705	f	1	\N	\N
10791	AGUADITA	12	5719	f	1	\N	\N
10792	ALGARROBAL	12	5707	f	1	\N	\N
10793	ARBOL VERDE	12	5715	f	1	\N	\N
10794	BAJADA	12	5711	f	1	\N	\N
10795	BALDE AHUMADA	12	5713	f	1	\N	\N
10796	BALDE DE ARRIBA	12	5707	f	1	\N	\N
10797	BALDE DE AZCURRA	12	5707	f	1	\N	\N
10798	BALDE DE GARCIA	12	5715	f	1	\N	\N
10799	BALDE DE GUARDIA	12	5713	f	1	\N	\N
10800	BALDE DE LEDESMA	12	5715	f	1	\N	\N
10801	BALDE DE MONTE	12	5715	f	1	\N	\N
10802	BALDE DE PUERTAS	12	5707	f	1	\N	\N
10803	BALDE DE QUINES	12	5715	f	1	\N	\N
10804	BALDE DE TORRES	12	5713	f	1	\N	\N
10805	BALDE EL CARRIL	12	5713	f	1	\N	\N
10806	BALDE HONDO	12	5705	f	1	\N	\N
10807	BALDE RETAMO	12	5711	f	1	\N	\N
10808	BALDE VIEJO	12	5711	f	1	\N	\N
10809	BALDECITO	12	5713	f	1	\N	\N
10810	BALDECITO LA PAMPA	12	5707	f	1	\N	\N
10811	BA	12	5707	f	1	\N	\N
10812	BA	12	5705	f	1	\N	\N
10813	BANDA SUD	12	5705	f	1	\N	\N
10814	BA	12	5711	f	1	\N	\N
10815	BARRIALES	12	5707	f	1	\N	\N
10816	BARZOLA	12	5707	f	1	\N	\N
10817	BELLA VISTA	12	5705	f	1	\N	\N
10818	BOTIJAS	12	5707	f	1	\N	\N
10819	CAMPANARIO	12	5705	f	1	\N	\N
10820	CA	12	5703	f	1	\N	\N
10821	CA	12	5709	f	1	\N	\N
10822	CANDELARIA	12	5713	f	1	\N	\N
10823	CANTANTAL	12	5707	f	1	\N	\N
10824	CARMELO	12	5707	f	1	\N	\N
10825	CEBOLLAR	12	5709	f	1	\N	\N
10826	CERRO BAYO	12	5707	f	1	\N	\N
10827	CERRO NEGRO	12	5707	f	1	\N	\N
10828	CHIMBAS	12	5707	f	1	\N	\N
10829	CHIMBORAZO	12	5707	f	1	\N	\N
10830	CONSULTA	12	5709	f	1	\N	\N
10831	CORRAL DE PIEDRA	12	5709	f	1	\N	\N
10832	EL ALTO	12	5715	f	1	\N	\N
10833	EL BA	12	5711	f	1	\N	\N
10834	EL CADILLO	12	5713	f	1	\N	\N
10835	EL CALDEN	12	5711	f	1	\N	\N
10836	EL CARMEN	12	5719	f	1	\N	\N
10837	EL CHA	12	5711	f	1	\N	\N
10838	EL ESPINILLO	12	5703	f	1	\N	\N
10839	EL HORMIGUERO	12	5713	f	1	\N	\N
10840	EL INJERTO	12	5711	f	1	\N	\N
10841	EL MANANTIAL	12	5709	f	1	\N	\N
10842	EL MOLINO	12	5709	f	1	\N	\N
10843	EL MOLLAR	12	5713	f	1	\N	\N
10844	EL MOLLARCITO	12	5707	f	1	\N	\N
10845	EL PAYERO	12	5707	f	1	\N	\N
10846	EL PIMPOLLO	12	5717	f	1	\N	\N
10847	EL POTRERILLO	12	5711	f	1	\N	\N
10848	EL POTRERO DE LEYES	12	5703	f	1	\N	\N
10849	EL PUESTITO	12	5713	f	1	\N	\N
10850	EL PUESTO	12	5711	f	1	\N	\N
10851	EL RINCON	12	5707	f	1	\N	\N
10852	EL SEMBRADO	12	5713	f	1	\N	\N
10853	EL VERANO	12	5707	f	1	\N	\N
10854	EL ZAPALLAR	12	5711	f	1	\N	\N
10855	ENTRE RIOS	12	5711	f	1	\N	\N
10856	LA AGUADA	12	5711	f	1	\N	\N
10857	LA BAJADA	12	5713	f	1	\N	\N
10858	LA BAVA	12	5705	f	1	\N	\N
10859	LA BREA	12	5711	f	1	\N	\N
10860	LA COLONIA	12	5713	f	1	\N	\N
10861	LA ESQUINA	12	5709	f	1	\N	\N
10862	LA FLORIDA	12	5711	f	1	\N	\N
10863	LA LEGUA	12	5709	f	1	\N	\N
10864	LA MAJADA	12	5703	f	1	\N	\N
10865	LA MEDULA	12	5713	f	1	\N	\N
10866	LA MODERNA	12	5713	f	1	\N	\N
10867	LA PATRIA	12	5707	f	1	\N	\N
10868	LA PLATA	12	5713	f	1	\N	\N
10869	LA PORFIA	12	5705	f	1	\N	\N
10870	LA PRIMAVERA	12	5719	f	1	\N	\N
10871	LA RAMADA	12	5713	f	1	\N	\N
10872	LA REPRESITA	12	5705	f	1	\N	\N
10873	LA RESISTENCIA	12	5713	f	1	\N	\N
10874	LA SALVADORA	12	5707	f	1	\N	\N
10875	LA SIRENA	12	5713	f	1	\N	\N
10876	LA TRANCA	12	5421	f	1	\N	\N
10877	LA TUSCA	12	5713	f	1	\N	\N
10878	LA VERTIENTE	12	5711	f	1	\N	\N
10879	LAS BAJADAS	12	5713	f	1	\N	\N
10880	LAS CHIMBAS	12	5713	f	1	\N	\N
10881	LAS LAGUNAS	12	5719	f	1	\N	\N
10882	LAS LAGUNITAS	12	5707	f	1	\N	\N
10883	LAS MESIAS	12	5707	f	1	\N	\N
10884	LAS PALOMAS	12	5715	f	1	\N	\N
10885	LAS PAMPITAS	12	5707	f	1	\N	\N
10886	LAS PLAYAS ARGENTINAS	12	5713	f	1	\N	\N
10887	LAS PUERTAS	12	5711	f	1	\N	\N
10888	LAS SALINAS	12	5705	f	1	\N	\N
10889	LEANDRO N ALEM	12	5703	f	1	\N	\N
10890	LINDO	12	5707	f	1	\N	\N
10891	LOMAS BLANCAS	12	5731	f	1	\N	\N
10892	LOS ALMACIGOS	12	5707	f	1	\N	\N
10893	LOS ARCES	12	5713	f	1	\N	\N
10894	LOS CERRILLOS	12	5715	f	1	\N	\N
10895	LOS MENDOCINOS	12	5707	f	1	\N	\N
10896	LOS PEJES	12	5709	f	1	\N	\N
10897	LUJAN	12	5709	f	1	\N	\N
10898	MANANTIAL	12	5709	f	1	\N	\N
10899	MARAVILLA	12	5705	f	1	\N	\N
10900	MEDANO BELLO	12	5713	f	1	\N	\N
10901	MONTE CARMELO	12	5707	f	1	\N	\N
10902	MONTE VERDE	12	5719	f	1	\N	\N
10903	PAMPA GRANDE	12	5707	f	1	\N	\N
10904	PAMPA INVERNADA	12	5705	f	1	\N	\N
10905	PASO DE PIEDRA	12	5707	f	1	\N	\N
10906	PASTAL	12	5707	f	1	\N	\N
10907	PATIO LIMPIO	12	5713	f	1	\N	\N
10908	PE	12	5707	f	1	\N	\N
10909	PIE DE LA CUESTA	12	5711	f	1	\N	\N
10910	POZO CAVADO	12	5705	f	1	\N	\N
10911	POZO DE LOS RAYOS	12	5705	f	1	\N	\N
10912	POZO DEL MOLLE	12	5707	f	1	\N	\N
10913	PUERTO RICO	12	5705	f	1	\N	\N
10914	PUESTO DE TABARES	12	5711	f	1	\N	\N
10915	PUESTO PAMPA INVERNADA	12	5705	f	1	\N	\N
10916	PUESTO QUEBRADA CAL	12	5705	f	1	\N	\N
10917	PUESTO ROBERTO	12	5713	f	1	\N	\N
10918	PUESTO TALAR	12	5711	f	1	\N	\N
10919	QUEBRACHITO	12	5713	f	1	\N	\N
10920	QUINES	12	5711	f	1	\N	\N
10921	RAMADITA	12	5705	f	1	\N	\N
10922	RAMBLONES	12	5705	f	1	\N	\N
10923	RIO JUAN GOMEZ	12	5705	f	1	\N	\N
10924	RODEO CADENAS	12	5705	f	1	\N	\N
10925	SALINAS	12	5713	f	1	\N	\N
10926	SAN CELESTINO	12	5713	f	1	\N	\N
10927	SAN FRANCISCO DEL MONTE DE ORO	12	5705	f	1	\N	\N
10928	SAN MARTIN	12	5713	f	1	\N	\N
10929	SAN MIGUEL	12	5711	f	1	\N	\N
10930	SAN PEDRO	12	5713	f	1	\N	\N
10931	SAN ROQUE	12	5703	f	1	\N	\N
10932	SAN RUFINO	12	5707	f	1	\N	\N
10933	SAN SALVADOR	12	5707	f	1	\N	\N
10934	SANTA ANA QUINES	12	5711	f	1	\N	\N
10935	SANTA ANA	12	5719	f	1	\N	\N
10936	SANTA CLARA	12	5711	f	1	\N	\N
10937	SANTA MARIA	12	5719	f	1	\N	\N
10938	SANTA RUFINA	12	5709	f	1	\N	\N
10939	SANTA TERESITA	12	5709	f	1	\N	\N
10940	SANTO DOMINGO	12	5707	f	1	\N	\N
10941	6 DE SEPTIEMBRE	12	5703	f	1	\N	\N
10942	SOCOSCORA	12	5705	f	1	\N	\N
10943	TEMERARIA	12	5707	f	1	\N	\N
10944	TINTITACO	12	5705	f	1	\N	\N
10945	TRES CA	12	5713	f	1	\N	\N
10946	VISTA ALEGRE	12	5707	f	1	\N	\N
10947	EL ZAMPAL	12	5707	f	1	\N	\N
10948	AGUA AMARGA	12	5719	f	1	\N	\N
10949	ALAZANAS	12	5719	f	1	\N	\N
10950	ALGARROBOS GRANDES	12	5719	f	1	\N	\N
10951	ALTA GRACIA	12	5703	f	1	\N	\N
10952	ALTILLO	12	5719	f	1	\N	\N
10953	ALTO	12	5703	f	1	\N	\N
10954	ARBOL SOLO	12	5703	f	1	\N	\N
10955	BAJO DE LA CRUZ	12	5719	f	1	\N	\N
10956	BEBIDA	12	5719	f	1	\N	\N
10957	BELLA ESTANCIA	12	5719	f	1	\N	\N
10958	CA	12	5719	f	1	\N	\N
10959	DIVISADERO	12	5703	f	1	\N	\N
10960	EL BAGUAL	12	5703	f	1	\N	\N
10961	EL BALDE	12	5703	f	1	\N	\N
10962	EL JARILLAL	12	5719	f	1	\N	\N
10963	EL PARAISO	12	5703	f	1	\N	\N
10964	EL PEDERNAL	12	5719	f	1	\N	\N
10965	EL RAMBLON	12	5719	f	1	\N	\N
10966	EL SALTO	12	5703	f	1	\N	\N
10967	EL VALLE	12	5719	f	1	\N	\N
10968	ESPINILLO	12	5703	f	1	\N	\N
10969	ESTANCIA SAN ROQUE	12	5719	f	1	\N	\N
10970	GIGANTE	12	5719	f	1	\N	\N
10971	HIPOLITO YRIGOYEN	12	5703	f	1	\N	\N
10972	HUALTARAN	12	5719	f	1	\N	\N
10973	LA AGUADA	12	5719	f	1	\N	\N
10974	LA ALAMEDA	12	5719	f	1	\N	\N
10975	LA CALERA	12	5719	f	1	\N	\N
10976	LA CHILCA	12	5703	f	1	\N	\N
10977	LA CORINA	12	5703	f	1	\N	\N
10978	LA DUDA	12	5703	f	1	\N	\N
10979	LA EMPAJADA	12	5719	f	1	\N	\N
10980	LA ESCONDIDA	12	5703	f	1	\N	\N
10981	LA ESPERANZA	12	5703	f	1	\N	\N
10982	LA ESTRELLA	12	5719	f	1	\N	\N
10983	LA EULOGIA	12	5703	f	1	\N	\N
10984	LA FLORIDA	12	5719	f	1	\N	\N
10985	LA GARZA	12	5703	f	1	\N	\N
10986	LA JOSEFA	12	5719	f	1	\N	\N
10987	LA JULIA	12	5703	f	1	\N	\N
10988	LA SANDIA	12	5703	f	1	\N	\N
10989	LA SERRANA	12	5703	f	1	\N	\N
10990	LA UNION	12	5703	f	1	\N	\N
10991	LA YESERA	12	5719	f	1	\N	\N
10992	LAS CARITAS	12	5703	f	1	\N	\N
10993	LAS GALERAS	12	5719	f	1	\N	\N
10994	LAS LOMAS	12	5703	f	1	\N	\N
10995	LONGARI	12	5703	f	1	\N	\N
10996	LOS AGUADOS	12	5719	f	1	\N	\N
10997	LOS ALGARROBOS	12	5703	f	1	\N	\N
10998	LOS ARADITOS	12	5719	f	1	\N	\N
10999	LOS CERRITOS	12	5719	f	1	\N	\N
11000	LOS CHA	12	5703	f	1	\N	\N
11001	LOS CHANCAROS	12	5719	f	1	\N	\N
11002	LOS MOLLES	12	5703	f	1	\N	\N
11003	LOS RAMBLONES	12	5703	f	1	\N	\N
11004	LOS TALAS	12	5719	f	1	\N	\N
11005	LOS TELARIOS	12	5719	f	1	\N	\N
11006	MANANTIALES	12	5703	f	1	\N	\N
11007	PALIGUANTA	12	5703	f	1	\N	\N
11008	PARAISO	12	5703	f	1	\N	\N
11009	PORTEZUELO	12	5719	f	1	\N	\N
11010	POZO DEL ESPINILLO	12	5703	f	1	\N	\N
11011	POZO DEL TALA	12	5703	f	1	\N	\N
11012	PUNTA DE LA SIERRA	12	5719	f	1	\N	\N
11013	RECREO	12	5719	f	1	\N	\N
11014	REPRESA DEL CARMEN	12	5719	f	1	\N	\N
11015	RETAMO	12	5703	f	1	\N	\N
11016	ROMANCE	12	5719	f	1	\N	\N
11017	RUMIGUASI	12	5703	f	1	\N	\N
11018	SAN AGUSTIN	12	5719	f	1	\N	\N
11019	SAN ANTONIO	12	5719	f	1	\N	\N
11020	SAN ISIDRO	12	5719	f	1	\N	\N
11021	SAN JOSE	12	5703	f	1	\N	\N
11022	SAN PEDRO	12	5719	f	1	\N	\N
11023	SANTA ROSA DEL GIGANTE	12	5719	f	1	\N	\N
11024	TAZA BLANCA	12	5703	f	1	\N	\N
11025	TORO NEGRO	12	5703	f	1	\N	\N
11026	TRES LOMAS	12	5719	f	1	\N	\N
11027	TRES PUERTAS	12	5719	f	1	\N	\N
11028	VILLA DE LA QUEBRADA	12	5703	f	1	\N	\N
11029	VILLA GENERAL ROCA	12	5703	f	1	\N	\N
11030	VIZCACHERAS	12	5703	f	1	\N	\N
11031	ALTO LINDO	12	5883	f	1	\N	\N
11032	BALCARCE	12	5883	f	1	\N	\N
11033	BELLA VISTA	12	5835	f	1	\N	\N
11034	CALERA ARGENTINA	12	5759	f	1	\N	\N
11035	CALERAS CA	12	5759	f	1	\N	\N
11036	CHACRAS VIEJAS	12	5770	f	1	\N	\N
11037	CHA	12	5773	f	1	\N	\N
11038	CHA	12	5883	f	1	\N	\N
11039	CHILCAS	12	5777	f	1	\N	\N
11040	CONCARAN	12	5770	f	1	\N	\N
11041	CONLARA	12	5759	f	1	\N	\N
11042	CORRAL DE TORRES	12	5777	f	1	\N	\N
11043	CORTADERAS	12	5883	f	1	\N	\N
11044	DOMINGUEZ	12	5835	f	1	\N	\N
11045	DURAZNITO	12	5777	f	1	\N	\N
11046	EL ARROYO	12	5770	f	1	\N	\N
11047	EL BA	12	5770	f	1	\N	\N
11048	EL CALDEN	12	5770	f	1	\N	\N
11049	EL CAVADO	12	5770	f	1	\N	\N
11050	EL CERRO	12	5770	f	1	\N	\N
11051	EL POLEO	12	5770	f	1	\N	\N
11052	EL PUESTO	12	5759	f	1	\N	\N
11053	EL RECUERDO	12	5883	f	1	\N	\N
11054	EL SAUCE	12	5831	f	1	\N	\N
11055	EL SAUCE	12	5770	f	1	\N	\N
11056	EL SOCORRO	12	5770	f	1	\N	\N
11057	EL TALA	12	5835	f	1	\N	\N
11058	EL TOTORAL	12	5773	f	1	\N	\N
11059	ESTANCIA	12	5883	f	1	\N	\N
11060	ESTANZUELA	12	5831	f	1	\N	\N
11061	FENOGLIO	12	5770	f	1	\N	\N
11062	HUCHISSON	12	5759	f	1	\N	\N
11063	LA ARGENTINA	12	5835	f	1	\N	\N
11064	LA AURORA	12	5835	f	1	\N	\N
11065	LA CRISTINA	12	5773	f	1	\N	\N
11066	LA ELVIRA	12	5773	f	1	\N	\N
11067	LA ESTANZUELA	12	5773	f	1	\N	\N
11068	LA GRAMILLA	12	5770	f	1	\N	\N
11069	LA RIOJITA	12	5773	f	1	\N	\N
11070	LA SUIZA	12	5759	f	1	\N	\N
11071	LAS CANTERAS	12	5759	f	1	\N	\N
11072	LAS NIEVES	12	5770	f	1	\N	\N
11073	LOS CHA	12	5835	f	1	\N	\N
11074	LOS COMEDORES	12	5770	f	1	\N	\N
11075	LOS CORRALITOS	12	5759	f	1	\N	\N
11076	LOS CUADROS	12	5835	f	1	\N	\N
11077	LOS ESPINILLOS	12	5883	f	1	\N	\N
11078	LOS MANANTIALES	12	5773	f	1	\N	\N
11079	LOS MOLLECITOS	12	5759	f	1	\N	\N
11080	LOS PUESTOS	12	5770	f	1	\N	\N
11081	LOS QUEBRACHOS	12	5770	f	1	\N	\N
11082	LOS SAUCES	12	5775	f	1	\N	\N
11083	MANANTIAL DE FLORES	12	5775	f	1	\N	\N
11084	MANANTIAL DE RENCA	12	5759	f	1	\N	\N
11085	MINA LOS CONDORES	12	5770	f	1	\N	\N
11086	NASCHEL	12	5759	f	1	\N	\N
11087	OTRA BANDA	12	5773	f	1	\N	\N
11088	PAPAGAYOS	12	5883	f	1	\N	\N
11089	PASO DE LOS ALGARROBOS	12	5773	f	1	\N	\N
11090	PIEDRAS CHATAS	12	5759	f	1	\N	\N
11091	PIQUILLINES	12	5835	f	1	\N	\N
11092	PORVENIR	12	5835	f	1	\N	\N
11093	PUENTE HIERRO	12	5773	f	1	\N	\N
11094	PUNTA DE LA LOMA	12	5773	f	1	\N	\N
11095	PUNTA DEL ALTO	12	5773	f	1	\N	\N
11096	RENCA	12	5775	f	1	\N	\N
11097	RETAZO DEL MONTE	12	5759	f	1	\N	\N
11098	RIOJITA	12	5773	f	1	\N	\N
11099	SAN FELIPE	12	5759	f	1	\N	\N
11100	SAN PABLO	12	5773	f	1	\N	\N
11101	SAN VICENTE	12	5770	f	1	\N	\N
11102	SANTA MARTINA	12	5770	f	1	\N	\N
11103	SANTA SIMONA	12	5770	f	1	\N	\N
11104	SELCI	12	5773	f	1	\N	\N
11105	TILISARAO	12	5773	f	1	\N	\N
11106	TOIGUS	12	5831	f	1	\N	\N
11107	USPARA	12	5835	f	1	\N	\N
11108	VILLA DEL CARMEN	12	5835	f	1	\N	\N
11109	VILLA DOLORES	12	5770	f	1	\N	\N
11110	VILLA ELENA	12	5883	f	1	\N	\N
11111	VILLA LARCA	12	5883	f	1	\N	\N
11112	VOLCAN ESTANZUELA	12	5835	f	1	\N	\N
11113	AGUA SALADA	12	5751	f	1	\N	\N
11114	ANTIHUASI	12	5701	f	1	\N	\N
11115	ARENILLA	12	5701	f	1	\N	\N
11116	BALDE DE LA ISLA	12	5701	f	1	\N	\N
11117	BUENA VENTURA	12	5701	f	1	\N	\N
11118	BUENA VISTA	12	5701	f	1	\N	\N
11119	CA	12	5750	f	1	\N	\N
11120	CA	12	5701	f	1	\N	\N
11121	CA	12	5701	f	1	\N	\N
11122	CANTERAS SANTA ISABEL	12	5750	f	1	\N	\N
11123	CAROLINA	12	5701	f	1	\N	\N
11124	CASA DE PIEDRA	12	5701	f	1	\N	\N
11125	CASAS VIEJAS	12	5750	f	1	\N	\N
11126	CERRO BLANCO	12	5701	f	1	\N	\N
11127	CERRO DE LA PILA	12	5750	f	1	\N	\N
11128	CERRO DE PIEDRA	12	5701	f	1	\N	\N
11129	CERRO VERDE	12	5750	f	1	\N	\N
11130	CERROS LARGOS	12	5701	f	1	\N	\N
11131	CHIPICAL	12	5701	f	1	\N	\N
11132	COMANDANTE GRANVILLE	12	5736	f	1	\N	\N
11133	CRUZ DE CA	12	5701	f	1	\N	\N
11134	CRUZ DE PIEDRA	12	5701	f	1	\N	\N
11135	EL VALLE	12	5701	f	1	\N	\N
11136	EL AMPARO	12	5701	f	1	\N	\N
11137	EL ARENAL	12	5701	f	1	\N	\N
11138	EL BLANCO	12	5750	f	1	\N	\N
11139	EL CHA	12	5751	f	1	\N	\N
11140	EL DURAZNO	12	5701	f	1	\N	\N
11141	EL PORTEZUELO	12	5750	f	1	\N	\N
11142	EL POZO	12	5750	f	1	\N	\N
11143	EL ROSARIO	12	5750	f	1	\N	\N
11144	EL TALITA	12	5751	f	1	\N	\N
11145	ELEODORO LOBOS	12	5722	f	1	\N	\N
11146	EMBALSE LA FLORIDA	12	5701	f	1	\N	\N
11147	ESTABLECIMIENTO LAS FLORES	12	5750	f	1	\N	\N
11148	ESTANCIA GRANDE	12	5701	f	1	\N	\N
11149	FRAGA	12	5736	f	1	\N	\N
11150	GRUTA DE INTIHUASI	12	5701	f	1	\N	\N
11151	HINOJITO	12	5701	f	1	\N	\N
11152	INTIHUASI	12	5701	f	1	\N	\N
11153	ISLA	12	5701	f	1	\N	\N
11154	LA AGUADA	12	5750	f	1	\N	\N
11155	LA ALAMEDA	12	5750	f	1	\N	\N
11156	LA ALIANZA	12	5701	f	1	\N	\N
11157	LA ARBOLEDA	12	5751	f	1	\N	\N
11158	LA BAJADA	12	5701	f	1	\N	\N
11159	LA CALAGUALA	12	5701	f	1	\N	\N
11160	LA CA	12	5750	f	1	\N	\N
11161	LA CAUTIVA	12	5736	f	1	\N	\N
11162	LA FLORIDA	12	5701	f	1	\N	\N
11163	LA FRAGUA	12	5750	f	1	\N	\N
11164	LA HIGUERITA	12	5701	f	1	\N	\N
11165	LA JUSTA	12	5750	f	1	\N	\N
11166	LA PETRA	12	5751	f	1	\N	\N
11167	LA RINCONADA	12	5750	f	1	\N	\N
11168	LA TOMA	12	5750	f	1	\N	\N
11169	LA TOTORA	12	5751	f	1	\N	\N
11170	LAGUNA BRAVA	12	5701	f	1	\N	\N
11171	LAS BARRANQUITAS	12	5701	f	1	\N	\N
11172	LAS DELICIAS	12	5750	f	1	\N	\N
11173	LAS FLORES	12	5750	f	1	\N	\N
11174	LAS PE	12	5750	f	1	\N	\N
11175	LAS ROSAS	12	5750	f	1	\N	\N
11176	LOS ARROYOS	12	5701	f	1	\N	\N
11177	LOS CARRICITOS	12	5701	f	1	\N	\N
11178	LOS MEDANITOS	12	5751	f	1	\N	\N
11179	LOS MEMBRILLOS	12	5751	f	1	\N	\N
11180	LOS MONTES	12	5701	f	1	\N	\N
11181	LOS PASITOS	12	5701	f	1	\N	\N
11182	LOS TAPIALES	12	5701	f	1	\N	\N
11183	MANANTIAL GRANDE	12	5751	f	1	\N	\N
11184	MARAY	12	5701	f	1	\N	\N
11185	MARMOL VERDE	12	5701	f	1	\N	\N
11186	MEDANOS	12	5736	f	1	\N	\N
11187	MINA SANTO DOMINGO	12	5701	f	1	\N	\N
11188	MONTE CHIQUITO	12	5701	f	1	\N	\N
11189	OJO DE AGUA	12	5701	f	1	\N	\N
11190	11 DE MAYO	12	5701	f	1	\N	\N
11191	PAMPA DEL TAMBORERO	12	5701	f	1	\N	\N
11192	PAMPITA	12	5701	f	1	\N	\N
11193	PANTANILLOS	12	5701	f	1	\N	\N
11194	PASO DE CUERO	12	5701	f	1	\N	\N
11195	PASO DE LAS CARRETAS	12	5736	f	1	\N	\N
11196	PASO DEL REY	12	5701	f	1	\N	\N
11197	PASO JUAN GOMEZ	12	5701	f	1	\N	\N
11198	QUEBRADA DE LA BURRA	12	5701	f	1	\N	\N
11199	QUEBRADA HONDA	12	5750	f	1	\N	\N
11200	RIO GRANDE	12	5701	f	1	\N	\N
11201	SALADILLO	12	5751	f	1	\N	\N
11202	SALADO	12	5755	f	1	\N	\N
11203	SAN ANTONIO	12	5750	f	1	\N	\N
11204	SAN GREGORIO	12	5751	f	1	\N	\N
11205	SAN IGNACIO	12	5736	f	1	\N	\N
11206	SAN JOSE DE LOS CHA	12	5701	f	1	\N	\N
11207	SAN MIGUEL	12	5701	f	1	\N	\N
11208	SANTA ISABEL	12	5750	f	1	\N	\N
11209	SAUCESITO	12	5701	f	1	\N	\N
11210	SOLOBASTA	12	5701	f	1	\N	\N
11211	TOTORAL	12	5701	f	1	\N	\N
11212	TOTORILLA	12	5771	f	1	\N	\N
11213	TRAPICHE	12	5701	f	1	\N	\N
11214	VALLE DE LA PANCANTA	12	5701	f	1	\N	\N
11215	VALLECITO	12	5701	f	1	\N	\N
11216	VIRARCO	12	5701	f	1	\N	\N
11217	VISTA HERMOSA	12	5730	f	1	\N	\N
11218	YACORO	12	5750	f	1	\N	\N
11219	ALEGRIA	12	6389	f	1	\N	\N
11220	ANCHORENA	12	6389	f	1	\N	\N
11221	ARIZONA	12	6389	f	1	\N	\N
11222	BAGUAL	12	6216	f	1	\N	\N
11223	BAJADA NUEVA	12	6216	f	1	\N	\N
11224	BATAVIA	12	6279	f	1	\N	\N
11225	BILLIKEN	12	6216	f	1	\N	\N
11226	BUENA ESPERANZA	12	6277	f	1	\N	\N
11227	CASIMIRO GOMEZ	12	6214	f	1	\N	\N
11228	COCHENELOS	12	6277	f	1	\N	\N
11229	COCHEQUINGAN	12	6216	f	1	\N	\N
11230	COLONIA CALZADA	12	6279	f	1	\N	\N
11231	COLONIA EL CAMPAMENTO	12	6216	f	1	\N	\N
11232	COLONIA LA FLORIDA	12	6216	f	1	\N	\N
11233	COLONIA URDANIZ	12	6216	f	1	\N	\N
11234	CORONEL SEGOVIA	12	6279	f	1	\N	\N
11235	EL AGUILA	12	6279	f	1	\N	\N
11236	EL CAMPAMENTO	12	6216	f	1	\N	\N
11237	EL CINCO	12	6216	f	1	\N	\N
11238	EL MARTILLO	12	6216	f	1	\N	\N
11239	EL OASIS	12	6277	f	1	\N	\N
11240	EL PICHE	12	6279	f	1	\N	\N
11241	EL PORVENIR	12	6216	f	1	\N	\N
11242	EL QUINGUAL	12	6277	f	1	\N	\N
11243	EL RODEO	12	6389	f	1	\N	\N
11244	EL TORO MUERTO	12	6216	f	1	\N	\N
11245	EL VERANO	12	6277	f	1	\N	\N
11246	EL YACATAN	12	6279	f	1	\N	\N
11247	ESTANCIA 30 DE OCTUBRE	12	6279	f	1	\N	\N
11248	ESTANCIA DON ARTURO	12	6279	f	1	\N	\N
11249	FORTIN EL PATRIA	12	6279	f	1	\N	\N
11250	FORTUNA	12	6216	f	1	\N	\N
11251	FRISIA	12	6277	f	1	\N	\N
11252	GLORIA A DIOS	12	6279	f	1	\N	\N
11253	LA ALCORTE	12	6216	f	1	\N	\N
11254	LA AMALIA	12	6279	f	1	\N	\N
11255	LA AROMA	12	6279	f	1	\N	\N
11256	LA AURORA	12	6216	f	1	\N	\N
11257	LA BAVARIA	12	6279	f	1	\N	\N
11258	LA BOLIVIA	12	6279	f	1	\N	\N
11259	LA CALDERA	12	6216	f	1	\N	\N
11260	LA COLINA	12	6269	f	1	\N	\N
11261	LA CORA	12	6279	f	1	\N	\N
11262	LA DONOSTIA	12	6216	f	1	\N	\N
11263	LA DULCE	12	6277	f	1	\N	\N
11264	LA ELENA	12	6216	f	1	\N	\N
11265	LA ELENITA	12	6216	f	1	\N	\N
11266	LA EMMA	12	6216	f	1	\N	\N
11267	LA ERNESTINA	12	6216	f	1	\N	\N
11268	LA ESCONDIDA	12	6216	f	1	\N	\N
11269	LA ESMERALDA	12	6277	f	1	\N	\N
11270	LA ESPERANZA	12	6279	f	1	\N	\N
11271	LA ESTRELLA	12	6216	f	1	\N	\N
11272	LA ETHEL	12	6277	f	1	\N	\N
11273	LA FELISA	12	6279	f	1	\N	\N
11274	LA FLORIDA	12	6216	f	1	\N	\N
11275	LA GAVIOTA	12	6216	f	1	\N	\N
11276	LA GERMANIA	12	6279	f	1	\N	\N
11277	LA GITANA	12	6216	f	1	\N	\N
11278	LA HOLANDA	12	6216	f	1	\N	\N
11279	LA HORTENSIA	12	6279	f	1	\N	\N
11280	LA INVERNADA	12	6277	f	1	\N	\N
11281	LA ISLA	12	6279	f	1	\N	\N
11282	LA JOSEFA	12	6216	f	1	\N	\N
11283	LA JUANA	12	6279	f	1	\N	\N
11284	LA JUANITA	12	6216	f	1	\N	\N
11285	LA LAURA	12	6279	f	1	\N	\N
11286	LA LINDA	12	6216	f	1	\N	\N
11287	LA LUISA	12	6279	f	1	\N	\N
11288	LA MARAVILLA	12	6216	f	1	\N	\N
11289	LA MARGARITA	12	6216	f	1	\N	\N
11290	LA MARGARITA CARLOTA	12	6216	f	1	\N	\N
11291	LA MARIA ESTHER	12	6279	f	1	\N	\N
11292	LA MARIA LUISA	12	6277	f	1	\N	\N
11293	LA MAROMA	12	6216	f	1	\N	\N
11294	LA MASCOTA	12	6216	f	1	\N	\N
11295	LA MEDIA LEGUA	12	6216	f	1	\N	\N
11296	LA MELINA	12	6216	f	1	\N	\N
11297	LA NUTRIA	12	6279	f	1	\N	\N
11298	LA REINA	12	6279	f	1	\N	\N
11299	LA RESERVA	12	6279	f	1	\N	\N
11300	LA ROSALIA	12	6279	f	1	\N	\N
11301	LA ROSINA	12	6277	f	1	\N	\N
11302	LA SEGUNDA	12	6277	f	1	\N	\N
11303	LA TIGRA	12	6216	f	1	\N	\N
11304	LA TRAVESIA	12	6389	f	1	\N	\N
11305	LA URUGUAYA	12	6216	f	1	\N	\N
11306	LA VACA	12	6389	f	1	\N	\N
11307	LA VERDE	12	6389	f	1	\N	\N
11308	LAS AROMAS	12	6277	f	1	\N	\N
11309	LAS CORTADERAS	12	6216	f	1	\N	\N
11310	LAS GITANAS	12	6216	f	1	\N	\N
11311	LAS LAGUNAS	12	6216	f	1	\N	\N
11312	LAS MARTINETAS	12	6216	f	1	\N	\N
11313	LAS MESTIZAS	12	6277	f	1	\N	\N
11314	LAURA ELISA	12	6279	f	1	\N	\N
11315	LOS BARRIALES	12	6216	f	1	\N	\N
11316	LOS CHA	12	6279	f	1	\N	\N
11317	LOS DOS RIOS	12	6216	f	1	\N	\N
11318	LOS DURAZNOS	12	6216	f	1	\N	\N
11319	LOS HUAYCOS	12	6279	f	1	\N	\N
11320	LOS LOBOS	12	6216	f	1	\N	\N
11321	LOS OSCUROS	12	6277	f	1	\N	\N
11322	LOS VALLES	12	6279	f	1	\N	\N
11323	MACHAO	12	6277	f	1	\N	\N
11324	MARTIN DE LOYOLA	12	6279	f	1	\N	\N
11325	MILAGRO	12	6216	f	1	\N	\N
11326	MONTE COCHEQUINGAN	12	6216	f	1	\N	\N
11327	NAHUEL MAPA	12	6279	f	1	\N	\N
11328	NAVIA	12	6279	f	1	\N	\N
11329	NILINAST	12	6277	f	1	\N	\N
11330	NUEVA ESPERANZA	12	6279	f	1	\N	\N
11331	NUEVA GALIA	12	6216	f	1	\N	\N
11332		12	6279	f	1	\N	\N
11333	PASO DE LOS GAUCHOS	12	6216	f	1	\N	\N
11334	PENICE	12	6279	f	1	\N	\N
11335	PLACILLA	12	6277	f	1	\N	\N
11336	POLLEDO	12	6216	f	1	\N	\N
11337	RANQUELCO	12	6216	f	1	\N	\N
11338	ROSALES	12	6216	f	1	\N	\N
11339	SAN ANTONIO	12	6279	f	1	\N	\N
11340	SAN CARLOS	12	6389	f	1	\N	\N
11341	SAN ISIDRO	12	6279	f	1	\N	\N
11342	SAN JORGE	12	6216	f	1	\N	\N
11343	SAN JOSE	12	6279	f	1	\N	\N
11344	SAN JUAN	12	6277	f	1	\N	\N
11345	SANTA CECILIA	12	6279	f	1	\N	\N
11346	SANTA LUCIA	12	6216	f	1	\N	\N
11347	SANTA MARIA	12	6279	f	1	\N	\N
11348	SANTA TERESA	12	6216	f	1	\N	\N
11349	SANTO DOMINGO	12	6216	f	1	\N	\N
11350	TOINGUA	12	6216	f	1	\N	\N
11351	TORO BAYO	12	6279	f	1	\N	\N
11352	UCHAIMA	12	6279	f	1	\N	\N
11353	UNION	12	6216	f	1	\N	\N
11354	VALLE HERMOSO	12	6279	f	1	\N	\N
11355	VIVA LA PATRIA	12	6279	f	1	\N	\N
11356	AGUA FRIA	12	5831	f	1	\N	\N
11357	ALFALAND	12	5731	f	1	\N	\N
11358	ALTO VERDE	12	5741	f	1	\N	\N
11359	AVANZADA	12	5738	f	1	\N	\N
11360	AVIADOR ORIGONE	12	5741	f	1	\N	\N
11361	BOCA DEL RIO	12	5831	f	1	\N	\N
11362	CALDENADAS	12	5738	f	1	\N	\N
11363	CENTENARIO	12	6279	f	1	\N	\N
11364	CERRO BLANCO	12	5731	f	1	\N	\N
11365	CERRO NEGRO	12	5731	f	1	\N	\N
11366	CHALANTA	12	5721	f	1	\N	\N
11367	CHANCARITA	12	5831	f	1	\N	\N
11368	COLONIA BELLA VISTA	12	5735	f	1	\N	\N
11369	COLONIA LUNA	12	5738	f	1	\N	\N
11370	CORONEL ALZOGARAY	12	5730	f	1	\N	\N
11371	CRAMER	12	5733	f	1	\N	\N
11372	CIUDAD JARDIN DE SAN LUIS	12	5730	f	1	\N	\N
11373	EL CARMEN	12	5738	f	1	\N	\N
11374	EL CHA	12	5730	f	1	\N	\N
11375	EL DIQUE	12	5730	f	1	\N	\N
11376	EL FORTIN	12	5730	f	1	\N	\N
11377	EL MANGRULLO	12	5738	f	1	\N	\N
11378	EL MORRO	12	5731	f	1	\N	\N
11379	EL NASAO	12	5738	f	1	\N	\N
11380	EL PASAJERO	12	5731	f	1	\N	\N
11381	EL PLATEADO	12	5731	f	1	\N	\N
11382	EL SARCO	12	5731	f	1	\N	\N
11383	EL TALITA	12	5831	f	1	\N	\N
11384	GENERAL PEDERNERA	12	5738	f	1	\N	\N
11385	GUANACO	12	5759	f	1	\N	\N
11386	ISONDU	12	5735	f	1	\N	\N
11387	JUAN JORBA	12	5731	f	1	\N	\N
11388	JUAN LLERENA	12	5735	f	1	\N	\N
11389	JUSTO DARACT	12	5738	f	1	\N	\N
11390	KILOMETRO 656	12	5738	f	1	\N	\N
11391	LA AGUADA	12	5831	f	1	\N	\N
11392	LA ANGELINA	12	5731	f	1	\N	\N
11393	LA BERTITA	12	5731	f	1	\N	\N
11394	LA CA	12	5831	f	1	\N	\N
11395	LA CARMEN	12	5738	f	1	\N	\N
11396	LA ELIDA	12	5738	f	1	\N	\N
11397	LA EMILIA	12	5721	f	1	\N	\N
11398	LA GAMA	12	5731	f	1	\N	\N
11399	LA GARRAPATA	12	5738	f	1	\N	\N
11400	LA GUARDIA	12	5759	f	1	\N	\N
11401	LA HERMOSURA	12	5831	f	1	\N	\N
11402	LA IBERIA	12	5731	f	1	\N	\N
11403	LA JAVIERA	12	5731	f	1	\N	\N
11404	LA MAGDALENA	12	5738	f	1	\N	\N
11405	LA MASCOTA	12	5738	f	1	\N	\N
11406	LA NEGRA	12	5730	f	1	\N	\N
11407	LA NEGRITA	12	5731	f	1	\N	\N
11408	LA PORTADA	12	5731	f	1	\N	\N
11409	LA ROSADA	12	5831	f	1	\N	\N
11410	LA TULA	12	5738	f	1	\N	\N
11411	LA VENECIA	12	5735	f	1	\N	\N
11412	LAS CAROLINAS	12	5731	f	1	\N	\N
11413	LAS ENCADENADAS	12	5738	f	1	\N	\N
11414	LAS MELADAS	12	5738	f	1	\N	\N
11415	LAS PALMAS	12	5730	f	1	\N	\N
11416	LAS PRADERAS	12	5731	f	1	\N	\N
11417	LAS TOTORITAS	12	5738	f	1	\N	\N
11418	LAVAISSE	12	5730	f	1	\N	\N
11419	LIBORIO LUNA	12	5730	f	1	\N	\N
11420	LOS ALAMOS	12	5831	f	1	\N	\N
11421	LOS CESARES	12	5738	f	1	\N	\N
11422	LOS CISNES	12	5731	f	1	\N	\N
11423	LOS ESQUINEROS	12	5738	f	1	\N	\N
11424	LOS MEDANOS	12	5738	f	1	\N	\N
11425	LOS POZOS	12	5738	f	1	\N	\N
11426	MARLITO	12	5730	f	1	\N	\N
11427	VILLA MERCEDES	12	5730	f	1	\N	\N
11428	NO ES MIA	12	5831	f	1	\N	\N
11429	NUEVA ESCOCIA	12	5743	f	1	\N	\N
11430	PEDERNERA	12	5730	f	1	\N	\N
11431	POSTA DE FIERRO	12	5831	f	1	\N	\N
11432	PRIMER AGUA	12	5831	f	1	\N	\N
11433	PUNILLA	12	5831	f	1	\N	\N
11434	REAL	12	5831	f	1	\N	\N
11435	RIO QUINTO	12	5738	f	1	\N	\N
11436	SAN ALEJANDRO	12	5831	f	1	\N	\N
11437	SAN JUAN DE TASTU	12	5731	f	1	\N	\N
11438	SAN NICOLAS PUNILLA	12	5831	f	1	\N	\N
11439	SAN PEDRO	12	5831	f	1	\N	\N
11440	SAN RAMON	12	5730	f	1	\N	\N
11441	SANTA CATALINA	12	5738	f	1	\N	\N
11442	SANTA CLARA	12	5730	f	1	\N	\N
11443	SANTA CLARA	12	5831	f	1	\N	\N
11444	SANTA FELISA	12	5831	f	1	\N	\N
11445	SANTA ISABEL	12	5831	f	1	\N	\N
11446	TASTO	12	5731	f	1	\N	\N
11447	TRES ESQUINAS	12	5730	f	1	\N	\N
11448	VILLA REYNOLDS	12	5733	f	1	\N	\N
11449	VISCACHERAS	12	5731	f	1	\N	\N
11450	ADOLFO RODRIGUEZ SAA	12	5777	f	1	\N	\N
11451	ANGELITA	12	5711	f	1	\N	\N
11452	BALDE	12	5883	f	1	\N	\N
11453	BALDE DE GUI	12	5715	f	1	\N	\N
11454	BALDE DE NUEVO	12	5715	f	1	\N	\N
11455	BALDE DEL ESCUDERO	12	5715	f	1	\N	\N
11456	BA	12	5711	f	1	\N	\N
11457	BA	12	5711	f	1	\N	\N
11458	BARRIO BLANCO	12	5777	f	1	\N	\N
11459	CA	12	5715	f	1	\N	\N
11460	CA	12	5771	f	1	\N	\N
11461	CA	12	5777	f	1	\N	\N
11462	CA	12	5777	f	1	\N	\N
11463	CA	12	5881	f	1	\N	\N
11464	CA	12	5777	f	1	\N	\N
11465	CARPINTERIA	12	5883	f	1	\N	\N
11466	CERRITO BLANCO	12	5777	f	1	\N	\N
11467	CERRO DE ORO	12	5881	f	1	\N	\N
11468	EL BARRIAL	12	5715	f	1	\N	\N
11469	EL POCITO	12	5715	f	1	\N	\N
11470	EL PUEBLITO	12	5777	f	1	\N	\N
11471	EL RINCON	12	5881	f	1	\N	\N
11472	EL RIO	12	5711	f	1	\N	\N
11473	EL TEMBLEQUE	12	5715	f	1	\N	\N
11474	FLORIDA	12	5715	f	1	\N	\N
11475	INVERNADA	12	5777	f	1	\N	\N
11476	ISLA	12	5873	f	1	\N	\N
11477	ISLITAS	12	5715	f	1	\N	\N
11478	LA AGUADA DE LAS ANIMAS	12	5871	f	1	\N	\N
11479	LA ALEGRIA	12	5871	f	1	\N	\N
11480	LA ANGOSTURA	12	5873	f	1	\N	\N
11481	LA CHILCA	12	5779	f	1	\N	\N
11482	LA LINEA	12	5711	f	1	\N	\N
11483	LA LOMA	12	5871	f	1	\N	\N
11484	LA RAMADA	12	5881	f	1	\N	\N
11485	LA UNION	12	5711	f	1	\N	\N
11486	LAFINUR	12	5871	f	1	\N	\N
11487	LAS BARRANCAS	12	5871	f	1	\N	\N
11488	LAS CABRAS	12	5715	f	1	\N	\N
11489	LAS ISLITAS	12	5715	f	1	\N	\N
11490	LAS PLAYAS	12	5711	f	1	\N	\N
11491	LAS ROSADAS	12	5715	f	1	\N	\N
11492	LAS TIGRAS	12	5777	f	1	\N	\N
11493	LOMITAS	12	5871	f	1	\N	\N
11494	LOS ALGARROBITOS	12	5715	f	1	\N	\N
11495	LOS ARGUELLOS	12	5777	f	1	\N	\N
11496	LOS CAJONES	12	5871	f	1	\N	\N
11497	LOS CHA	12	5777	f	1	\N	\N
11498	LOS MOLLES	12	5711	f	1	\N	\N
11499	LOS PEROS	12	5777	f	1	\N	\N
11500	LOS ROLDANES	12	5777	f	1	\N	\N
11501	LOS TIGRES	12	5777	f	1	\N	\N
11502	MERLO	12	5881	f	1	\N	\N
11503	MOYAR	12	5777	f	1	\N	\N
11504	NARANJO	12	5711	f	1	\N	\N
11505	OJO DEL RIO	12	5777	f	1	\N	\N
11506	PASO DE LA CRUZ	12	5777	f	1	\N	\N
11507	PASO DE LAS SIERRAS	12	5873	f	1	\N	\N
11508	PASO DEL MEDIO	12	5711	f	1	\N	\N
11509	PICOS YACU	12	5777	f	1	\N	\N
11510	PIEDRA BLANCA	12	5881	f	1	\N	\N
11511	PIZARRAS BAJO VELEZ	12	5777	f	1	\N	\N
11512	POCITOS	12	5715	f	1	\N	\N
11513	POZO DE LAS RAICES	12	5777	f	1	\N	\N
11514	POZO DEL MEDIO	12	5715	f	1	\N	\N
11515	PUNTA DEL AGUA	12	5873	f	1	\N	\N
11516	PUNTOS DE LA LINEA	12	5711	f	1	\N	\N
11517	QUEBRADA DEL TIGRE	12	5711	f	1	\N	\N
11518	RINCON DEL ESTE	12	5881	f	1	\N	\N
11519	SAN MIGUEL	12	5883	f	1	\N	\N
11520	SANTA ANA	12	5871	f	1	\N	\N
11521	SANTA LUCIA	12	5715	f	1	\N	\N
11522	SANTA LUCINDA	12	5715	f	1	\N	\N
11523	SANTA ROSA DE CONLARA	12	5777	f	1	\N	\N
11524	TALITA	12	5711	f	1	\N	\N
11525	VILLA LUISA	12	5871	f	1	\N	\N
11526	AGUA SEBALLE	12	5721	f	1	\N	\N
11527	AGUAS DE PIEDRAS	12	5721	f	1	\N	\N
11528	ALGARROBITOS	12	5701	f	1	\N	\N
11529	ALTO GRANDE	12	5700	f	1	\N	\N
11530	ALTO PELADO	12	5721	f	1	\N	\N
11531	ALTO PENCOSO	12	5724	f	1	\N	\N
11532	BALDE	12	5724	f	1	\N	\N
11533	BARRANCA COLORADA	12	5703	f	1	\N	\N
11534	EL BARRIAL	12	5703	f	1	\N	\N
11535	BEAZLEY	12	5721	f	1	\N	\N
11536	BEBEDERO	12	5724	f	1	\N	\N
11537	CA	12	5721	f	1	\N	\N
11538	CERRO VARELA	12	5721	f	1	\N	\N
11539	CERRO VIEJO	12	5721	f	1	\N	\N
11540	CHARLONE	12	5719	f	1	\N	\N
11541	CHISCHACA	12	5721	f	1	\N	\N
11542	CHICHAQUITA	12	5721	f	1	\N	\N
11543	CHOSMES	12	5724	f	1	\N	\N
11544	DANIEL DONOVAN	12	5701	f	1	\N	\N
11545	EL CAZADOR	12	5721	f	1	\N	\N
11546	EL CHA	12	5703	f	1	\N	\N
11547	EL CHARCO	12	5724	f	1	\N	\N
11548	EL CHORRILLO	12	5701	f	1	\N	\N
11549	EL LECHUZO	12	5724	f	1	\N	\N
11550	EL MATACO	12	5724	f	1	\N	\N
11551	EL MILAGRO	12	5724	f	1	\N	\N
11552	EL MOLLE	12	5721	f	1	\N	\N
11553	EL RIECITO	12	5722	f	1	\N	\N
11554	EL SOCORRO	12	5721	f	1	\N	\N
11555	EL TALITA	12	5701	f	1	\N	\N
11556	EL TOTORAL	12	5721	f	1	\N	\N
11557	EL VOLCAN	12	5701	f	1	\N	\N
11558	ESTACION ZANJITAS	12	5721	f	1	\N	\N
11559	GORGONTA	12	5721	f	1	\N	\N
11560	GUASQUITA	12	5724	f	1	\N	\N
11561	HUEJEDA	12	5721	f	1	\N	\N
11562	JARILLA	12	5724	f	1	\N	\N
11563	JUANA KOSLAY	12	5701	f	1	\N	\N
11564	LA BONITA	12	5721	f	1	\N	\N
11565	LA CABRA	12	5724	f	1	\N	\N
11566	LA CA	12	5721	f	1	\N	\N
11567	LA IRENE	12	5721	f	1	\N	\N
11568	LA PAMPA	12	5701	f	1	\N	\N
11569	LA PEREGRINA	12	5721	f	1	\N	\N
11570	LA REPRESA	12	5721	f	1	\N	\N
11571	LA SELVA	12	5724	f	1	\N	\N
11572	LA SE	12	5721	f	1	\N	\N
11573	LA TOSCA	12	5721	f	1	\N	\N
11574	LA UNION	12	5724	f	1	\N	\N
11575	LA VERDE	12	5721	f	1	\N	\N
11576	LAGUNA SECA	12	5724	f	1	\N	\N
11577	LAS BARRANCAS	12	5719	f	1	\N	\N
11578	LAS COLONIAS	12	5721	f	1	\N	\N
11579	LAS GAMAS	12	5721	f	1	\N	\N
11580	LAS LAGUNITAS	12	5721	f	1	\N	\N
11581	LAS TRES CA	12	5721	f	1	\N	\N
11582	LAS VIZCACHERAS	12	5721	f	1	\N	\N
11583	LOS CERRILLOS	12	5721	f	1	\N	\N
11584	LOS CHA	12	5721	f	1	\N	\N
11585	LOS JAGUELES	12	5724	f	1	\N	\N
11586	LOS PUQUIOS	12	5701	f	1	\N	\N
11587	LOS TAMARI	12	5724	f	1	\N	\N
11588	MANTILLA	12	5724	f	1	\N	\N
11589	MOSMOTA	12	5721	f	1	\N	\N
11590	NEGRO MUERTO	12	5724	f	1	\N	\N
11591	NOGOLI	12	5703	f	1	\N	\N
11592	PAJE	12	5721	f	1	\N	\N
11593	PASO ANCHO	12	5721	f	1	\N	\N
11594	PASO DE LAS SALINAS	12	5721	f	1	\N	\N
11595	PASO DE LAS TOSCAS	12	5721	f	1	\N	\N
11596	PASO DE LAS VACAS	12	5721	f	1	\N	\N
11597	PASO DE LOS BAYOS	12	5721	f	1	\N	\N
11598	PASO LOS ALGARROBOS	12	5724	f	1	\N	\N
11599	POTRERO DE LOS FUNES	12	5701	f	1	\N	\N
11600	POZO CERCADO	12	5721	f	1	\N	\N
11601	POZO DEL CARRIL	12	5703	f	1	\N	\N
11602	PUESTO DE LOS JUMES	12	5721	f	1	\N	\N
11603	PUNTA DEL CERRO	12	5721	f	1	\N	\N
11604	REPRESA DEL CHA	12	5703	f	1	\N	\N
11605	REPRESA DEL MONTE	12	5700	f	1	\N	\N
11606	SALINAS DEL BEBEDERO	12	5724	f	1	\N	\N
11607	SALITRAL	12	5721	f	1	\N	\N
11608	SALTO CHICO	12	5721	f	1	\N	\N
11609	SAN ANTONIO	12	5724	f	1	\N	\N
11610	SAN ANTONIO	12	5721	f	1	\N	\N
11611	SAN GERONIMO	12	5719	f	1	\N	\N
11612	SAN JORGE	12	5721	f	1	\N	\N
11613	SAN LUIS	12	5700	f	1	\N	\N
11614	SAN MARTIN	12	5721	f	1	\N	\N
11615	SAN RAIMUNDO	12	5703	f	1	\N	\N
11616	SAN ROQUE	12	5701	f	1	\N	\N
11617	SAN VICENTE	12	5721	f	1	\N	\N
11618	SANTA RITA	12	5724	f	1	\N	\N
11619	SANTA ROSA	12	5719	f	1	\N	\N
11620	SANTO DOMINGO	12	5721	f	1	\N	\N
11621	TRAVESIA	12	5721	f	1	\N	\N
11622	TRES CA	12	5721	f	1	\N	\N
11623	TUKIROS	12	5701	f	1	\N	\N
11624	VARELA	12	5721	f	1	\N	\N
11625	AGUA LINDA	12	5753	f	1	\N	\N
11626	ALANICES	12	5771	f	1	\N	\N
11627	ALTO DEL MOLLE	12	5755	f	1	\N	\N
11628	ALTO DEL VALLE	12	5755	f	1	\N	\N
11629	ANCAMILLA	12	5753	f	1	\N	\N
11630	ARBOLES BLANCOS	12	5771	f	1	\N	\N
11631	ARROYO DE VILCHES	12	5771	f	1	\N	\N
11632	ARROYO LA CAL	12	5753	f	1	\N	\N
11633	BAJO DE CONLARA	12	5753	f	1	\N	\N
11634	BAJO LA LAGUNA	12	5753	f	1	\N	\N
11635	BARRANQUITAS	12	5771	f	1	\N	\N
11636	CABEZA DE NOVILLO	12	5771	f	1	\N	\N
11637	CAIN DE LOS TIGRES	12	5771	f	1	\N	\N
11638	CA	12	5773	f	1	\N	\N
11639	CA	12	5753	f	1	\N	\N
11640	CA	12	5773	f	1	\N	\N
11641	CA	12	5771	f	1	\N	\N
11642	CA	12	5753	f	1	\N	\N
11643	CA	12	5753	f	1	\N	\N
11644	CA	12	5753	f	1	\N	\N
11645	CA	12	5755	f	1	\N	\N
11646	CA	12	5773	f	1	\N	\N
11647	CASA DE CONDOR	12	5753	f	1	\N	\N
11648	CASA DE PIEDRA	12	5753	f	1	\N	\N
11649	CERRITO	12	5753	f	1	\N	\N
11650	CERRITO NEGRO	12	5755	f	1	\N	\N
11651	CERRO COLORADO	12	5753	f	1	\N	\N
11652	CHACRITAS	12	5753	f	1	\N	\N
11653	CHUTUNSA	12	5753	f	1	\N	\N
11654	CONSUELO	12	5753	f	1	\N	\N
11655	CORRAL DEL TALA	12	5753	f	1	\N	\N
11656	CORRALES	12	5753	f	1	\N	\N
11657	CORTADERAS	12	5771	f	1	\N	\N
11658	CRUCECITAS	12	5773	f	1	\N	\N
11659	CRUZ BRILLANTE	12	5753	f	1	\N	\N
11660	CUEVA DE TIGRE	12	5755	f	1	\N	\N
11661	DIVISADERO	12	5753	f	1	\N	\N
11662	DORMIDA	12	5753	f	1	\N	\N
11663	DURAZNITO	12	5773	f	1	\N	\N
11664	EL BAJO	12	5755	f	1	\N	\N
11665	EL BALDECITO	12	5753	f	1	\N	\N
11666	EL BURRITO	12	5753	f	1	\N	\N
11667	EL CARDAL	12	5753	f	1	\N	\N
11668	EL CERRITO	12	5753	f	1	\N	\N
11669	EL CONDOR	12	5753	f	1	\N	\N
11670	EL CORO	12	5753	f	1	\N	\N
11671	EL MANANTIAL ESCONDIDO	12	5701	f	1	\N	\N
11672	EL OLMO	12	5773	f	1	\N	\N
11673	EL PAJARETE	12	5753	f	1	\N	\N
11674	EL PANTANILLO	12	5753	f	1	\N	\N
11675	EL PARAGUAY	12	5753	f	1	\N	\N
11676	EL PARAISO	12	5755	f	1	\N	\N
11677	EL PEJE	12	5755	f	1	\N	\N
11678	EL POLEO	12	5773	f	1	\N	\N
11679	EL PORVENIR	12	5773	f	1	\N	\N
11680	EL PROGRESO	12	5753	f	1	\N	\N
11681	EL PUERTO	12	5753	f	1	\N	\N
11682	EL PUESTO	12	5755	f	1	\N	\N
11683	EL RODEO	12	5771	f	1	\N	\N
11684	EL SALADO	12	5753	f	1	\N	\N
11685	EL SALVADOR	12	5771	f	1	\N	\N
11686	EL TALITA	12	5753	f	1	\N	\N
11687	EL TORCIDO	12	5773	f	1	\N	\N
11688	EL VALLE	12	5753	f	1	\N	\N
11689	EL VALLECITO	12	5773	f	1	\N	\N
11690	ENSENADA	12	5773	f	1	\N	\N
11691	FORTUNA DE SAN JUAN	12	5755	f	1	\N	\N
11692	GENERAL URQUIZA	12	5763	f	1	\N	\N
11693	GUANACO PAMPA	12	5771	f	1	\N	\N
11694	GUZMAN	12	5773	f	1	\N	\N
11695	HINOJOS	12	5753	f	1	\N	\N
11696	HORNITO	12	5753	f	1	\N	\N
11697	HUERTAS	12	5771	f	1	\N	\N
11698	LA AGUEDA	12	5753	f	1	\N	\N
11699	LA ARMONIA	12	5773	f	1	\N	\N
11700	LA AURORA	12	5771	f	1	\N	\N
11701	LA CARMENCITA	12	5753	f	1	\N	\N
11702	LA CHILLA	12	5771	f	1	\N	\N
11703	LA CIENAGA	12	5701	f	1	\N	\N
11704	LA COCHA	12	5773	f	1	\N	\N
11705	LA DORA	12	5753	f	1	\N	\N
11706	LA ELVIRA	12	5770	f	1	\N	\N
11707	LA ESPERANZA	12	5753	f	1	\N	\N
11708	LA ESQUINA	12	5753	f	1	\N	\N
11709	LA ESQUINA DEL RIO	12	5753	f	1	\N	\N
11710	LA ESTANCIA	12	5753	f	1	\N	\N
11711	LA FLORIDA	12	5773	f	1	\N	\N
11712	LA HUERTA	12	5753	f	1	\N	\N
11713	LA HUERTITA	12	5755	f	1	\N	\N
11714	LA PUERTA	12	5755	f	1	\N	\N
11715	LA RAMADA	12	5753	f	1	\N	\N
11716	LA SALA	12	5771	f	1	\N	\N
11717	LA TOTORA	12	5753	f	1	\N	\N
11718	LA ULBARA	12	5753	f	1	\N	\N
11719	LAS VERTIENTES	12	5701	f	1	\N	\N
11720	LAGUNA DE LA CA	12	5773	f	1	\N	\N
11721	LAGUNA DE LOS PATOS	12	5773	f	1	\N	\N
11722	LAGUNA LARGA	12	5753	f	1	\N	\N
11723	LAS AGUADAS	12	5771	f	1	\N	\N
11724	LAS BARRANQUITAS	12	5755	f	1	\N	\N
11725	LAS CA	12	5773	f	1	\N	\N
11726	LAS CHACRAS	12	5753	f	1	\N	\N
11727	LAS CHACRAS DE SAN MARTIN	12	5755	f	1	\N	\N
11728	LAS CHACRITAS	12	5753	f	1	\N	\N
11729	LAS FLORES	12	5753	f	1	\N	\N
11730	LAS HIGUERAS	12	5755	f	1	\N	\N
11731	LAS LAGUNAS	12	5773	f	1	\N	\N
11732	LAS LAJAS	12	5753	f	1	\N	\N
11733	LAS LOMAS	12	5753	f	1	\N	\N
11734	LAS MANGAS	12	5753	f	1	\N	\N
11735	LAS TOSCAS	12	5753	f	1	\N	\N
11736	LOS ALAMOS	12	5753	f	1	\N	\N
11737	LOS ALGARROBOS	12	5753	f	1	\N	\N
11738	LOS COMEDEROS	12	5753	f	1	\N	\N
11739	LOS CONDORES	12	5773	f	1	\N	\N
11740	LOS CORRALES	12	5753	f	1	\N	\N
11741	LOS DURAZNITOS	12	5773	f	1	\N	\N
11742	LOS HINOJOS	12	5753	f	1	\N	\N
11743	LOS LECHUZONES	12	5753	f	1	\N	\N
11744	LOS LOBOS	12	5771	f	1	\N	\N
11745	LOS MOLLES	12	5753	f	1	\N	\N
11746	LOS NOQUES	12	5773	f	1	\N	\N
11747	LOS POLEOS	12	5755	f	1	\N	\N
11748	LOS TALAS	12	5753	f	1	\N	\N
11749	MANANTIAL	12	5755	f	1	\N	\N
11750	MANANTIAL BLANCO	12	5701	f	1	\N	\N
11751	MANANTIAL LINDO	12	5753	f	1	\N	\N
11752	MEDIA LUNA	12	5755	f	1	\N	\N
11753	OJO DE AGUA	12	5753	f	1	\N	\N
11754	PAMPA	12	5755	f	1	\N	\N
11755	PAMPA DEL BAJO	12	5753	f	1	\N	\N
11756	PAMPA GRANDE	12	5771	f	1	\N	\N
11757	PANTANILLO	12	5753	f	1	\N	\N
11758	PASO GRANDE	12	5753	f	1	\N	\N
11759	PIEDRA BOLA	12	5753	f	1	\N	\N
11760	PIEDRA LARGA	12	5753	f	1	\N	\N
11761	PIEDRA ROSADA	12	5753	f	1	\N	\N
11762	PIEDRA SOLA	12	5753	f	1	\N	\N
11763	PLANTA DE SANDIA	12	5753	f	1	\N	\N
11764	POTRERILLO	12	5753	f	1	\N	\N
11765	POZO SECO	12	5753	f	1	\N	\N
11766	PUERTA COLORADA	12	5771	f	1	\N	\N
11767	PUERTA DE PALO	12	5755	f	1	\N	\N
11768	PUESTITO	12	5753	f	1	\N	\N
11769	QUEBRADA DE LA MORA	12	5755	f	1	\N	\N
11770	QUEBRADA DE LOS BARROSOS	12	5753	f	1	\N	\N
11771	QUEBRADA DE SAN VICENTE	12	5755	f	1	\N	\N
11772	RINCON DEL CARMEN	12	5771	f	1	\N	\N
11773	SALADO DE AMAYA	12	5771	f	1	\N	\N
11774	SAN FERNANDO	12	5753	f	1	\N	\N
11775	SAN ISIDRO	12	5753	f	1	\N	\N
11776	SAN ISIDRO	12	5771	f	1	\N	\N
11777	SAN JOSE	12	5753	f	1	\N	\N
11778	SAN LORENZO	12	5753	f	1	\N	\N
11779	SAN MARTIN	12	5755	f	1	\N	\N
11780	SAN MIGUEL	12	5753	f	1	\N	\N
11781	SAN PEDRO	12	5753	f	1	\N	\N
11782	SAN RAFAEL	12	5753	f	1	\N	\N
11783	SAN RAMON	12	5753	f	1	\N	\N
11784	SAUCE	12	5753	f	1	\N	\N
11785	SOL DE ABRIL SAN MARTIN	12	5701	f	1	\N	\N
11786	TALA VERDE	12	5771	f	1	\N	\N
11787	TALARCITO	12	5701	f	1	\N	\N
11788	TOTORAL	12	5771	f	1	\N	\N
11789	UNQUILLO	12	5771	f	1	\N	\N
11790	VENTA DE LOS RIOS	12	5753	f	1	\N	\N
11791	VILLA DE PRAGA	12	5753	f	1	\N	\N
11792	CASTRO BARROS	9	5276	f	1	\N	\N
11793	COPAHUE	20	8349	f	1	\N	\N
11794	SAN EUGENIO	13	2253	f	1	\N	\N
11795	ALGARROBO VERDE	11	5443	f	1	\N	\N
11796	CUATRO ESQUINAS	11	5443	f	1	\N	\N
11797	CUYO	11	5443	f	1	\N	\N
11798	EL RINCON	11	5443	f	1	\N	\N
11799	ENCON	11	5421	f	1	\N	\N
11800	JOSE MARTI	11	5443	f	1	\N	\N
11801	KILOMETRO 910	11	5443	f	1	\N	\N
11802	KILOMETRO 936	11	5443	f	1	\N	\N
11803	LAS CASUARINAS	11	5443	f	1	\N	\N
11804	LOS CORREDORES	11	5443	f	1	\N	\N
11805	PUNTA DEL MEDANO	11	5443	f	1	\N	\N
11806	SAN ANTONIO	11	5443	f	1	\N	\N
11807	SANTA MARIA DEL ROSARIO	11	5443	f	1	\N	\N
11808	TUPELI	11	5443	f	1	\N	\N
11809	VILLA BORJAS	11	5443	f	1	\N	\N
11810	VILLA SANTA ROSA	11	5443	f	1	\N	\N
11811	9 DE JULIO	11	5417	f	1	\N	\N
11812	COLONIA GUTIERREZ	11	5438	f	1	\N	\N
11813	FINCA ZAPATA	11	5417	f	1	\N	\N
11814	LA MAJADITA	11	5417	f	1	\N	\N
11815	CHACRITAS	11	5417	f	1	\N	\N
11816	TIERRA ADENTRO	11	5417	f	1	\N	\N
11817	USINA	11	5438	f	1	\N	\N
11818	BA	11	5419	f	1	\N	\N
11819	CAMPO AFUERA	11	5419	f	1	\N	\N
11820	DOS PUENTES	11	5419	f	1	\N	\N
11821	EL SALADO	11	5419	f	1	\N	\N
11822	LA CA	11	5419	f	1	\N	\N
11823	LA LAJA	11	5419	f	1	\N	\N
11824	LAS LOMITAS	11	5419	f	1	\N	\N
11825	LAS PIEDRITAS	11	5419	f	1	\N	\N
11826	LOS PUESTOS	11	5419	f	1	\N	\N
11827	TERMA LA LAJA	11	5419	f	1	\N	\N
11828	VILLA GENERAL SAN MARTIN	11	5419	f	1	\N	\N
11829	EL ALAMITO	11	5415	f	1	\N	\N
11830	ANGACO NORTE	11	5415	f	1	\N	\N
11831	CALLE AGUILERAS	11	5415	f	1	\N	\N
11832	CALLE NACIONAL	11	5415	f	1	\N	\N
11833	DOMINGO DE ORO	11	5415	f	1	\N	\N
11834	LAS TAPIAS	11	5415	f	1	\N	\N
11835	PAQUITA	11	5415	f	1	\N	\N
11836	PICHAGUAL	11	5415	f	1	\N	\N
11837	PLUMERILLO	11	5415	f	1	\N	\N
11838	VILLA DEL SALVADOR	11	5415	f	1	\N	\N
11839	VILLA GENERAL ACHA	11	5415	f	1	\N	\N
11840	BARREAL	11	5405	f	1	\N	\N
11841	BELLA VISTA	11	5403	f	1	\N	\N
11842	CABECERA DEL BARRIAL	11	5403	f	1	\N	\N
11843	CALINGASTA	11	5403	f	1	\N	\N
11844	CASTA	11	5403	f	1	\N	\N
11845	COLON	11	5401	f	1	\N	\N
11846	HILARIO	11	5401	f	1	\N	\N
11847	MINA SAN JORGE	11	5403	f	1	\N	\N
11848	RUTA 20 KILOMETRO 114	11	5401	f	1	\N	\N
11849	TAMBERIAS	11	5401	f	1	\N	\N
11850	DESAMPARADOS	11	5400	f	1	\N	\N
11851	DIAZ VELEZ	11	5400	f	1	\N	\N
11852	PRESBITERO FCO PEREZ HERNADEZ	11	5400	f	1	\N	\N
11853	SAN JUAN	11	5400	t	1	\N	\N
11854	TRINIDAD	11	5400	f	1	\N	\N
11855	VILLA CAROLINA	11	5400	f	1	\N	\N
11856	VILLA HUASIHUL	11	5400	f	1	\N	\N
11857	VILLA MARINI	11	5400	f	1	\N	\N
11858	VILLA SAN ISIDRO	11	5415	f	1	\N	\N
11859	AMBAS PUNTILLAS	11	5442	f	1	\N	\N
11860	AMPACAMA	11	5444	f	1	\N	\N
11861	BALDE DE LEYES	11	5446	f	1	\N	\N
11862	BERMEJO	11	5444	f	1	\N	\N
11863	CAUCETE	11	5442	f	1	\N	\N
11864	DIFUNTA CORREA	11	5443	f	1	\N	\N
11865	EL CHUPINO	11	5446	f	1	\N	\N
11866	FINCA DE IZASA	11	5442	f	1	\N	\N
11867	GUAYAMAS	11	5444	f	1	\N	\N
11868	KILOMETRO 893	11	5444	f	1	\N	\N
11869	KILOMETRO 895	11	5442	f	1	\N	\N
11870	LA PUNTILLA	11	5442	f	1	\N	\N
11871	LAGUNA SECA	11	5444	f	1	\N	\N
11872	LAS CHACRAS	11	5446	f	1	\N	\N
11873	LAS SALINAS	11	5446	f	1	\N	\N
11874	LOS MEDANOS	11	5443	f	1	\N	\N
11875	LOS PAPAGAYOS	11	5446	f	1	\N	\N
11876	LOTES ESCUELA 138	11	5442	f	1	\N	\N
11877	LOTES DE ALVAREZ	11	5442	f	1	\N	\N
11878	LOTES DE CORIA	11	5442	f	1	\N	\N
11879	LOTES DE URIBURU	11	5442	f	1	\N	\N
11880	LOTES RIVERA	11	5442	f	1	\N	\N
11881	MARAYES	11	5446	f	1	\N	\N
11882	NIKISANGA	11	5444	f	1	\N	\N
11883	NUEVA CASTILLA	11	5444	f	1	\N	\N
11884	POZO DE LOS ALGARROBOS	11	5443	f	1	\N	\N
11885	POZO SALADO	11	5442	f	1	\N	\N
11886	PUNTILLA	11	5443	f	1	\N	\N
11887	PUNTILLA BLANCA	11	5443	f	1	\N	\N
11888	RINCON	11	5442	f	1	\N	\N
11889	SAN CARLOS	11	5446	f	1	\N	\N
11890	URIBURU	11	5442	f	1	\N	\N
11891	VALLECITO	11	5443	f	1	\N	\N
11892	VILLA COLON	11	5442	f	1	\N	\N
11893	VILLA INDEPENDENCIA	11	5443	f	1	\N	\N
11894	CHIMBAS	11	5413	f	1	\N	\N
11895	LAS CHIMBAS	11	5436	f	1	\N	\N
11896	VILLA JUAN XXIII	11	5413	f	1	\N	\N
11897	VILLA MORRONES	11	5413	f	1	\N	\N
11898	VILLA SANTA PAULA	11	5413	f	1	\N	\N
11899	BA	11	5467	f	1	\N	\N
11900	BA	11	5465	f	1	\N	\N
11901	BELLA VISTA	11	5467	f	1	\N	\N
11902	BUENA ESPERANZA	11	5467	f	1	\N	\N
11903	CAMPANARIO NUEVO	11	5467	f	1	\N	\N
11904	CA	11	5467	f	1	\N	\N
11905	CERRO NEGRO	11	5465	f	1	\N	\N
11906	CHISNASCO	11	5467	f	1	\N	\N
11907	COLANGUIL	11	5467	f	1	\N	\N
11908	COLOLA	11	5465	f	1	\N	\N
11909	EL CARRIZAL	11	5467	f	1	\N	\N
11910	EL CHINGUILLO	11	5467	f	1	\N	\N
11911	GUA	11	5465	f	1	\N	\N
11912	IGLESIA	11	5467	f	1	\N	\N
11913	LA CHIGUA	11	5467	f	1	\N	\N
11914	LA MARAL	11	5465	f	1	\N	\N
11915	LA MORAL	11	5465	f	1	\N	\N
11916	LAS FLORES	11	5467	f	1	\N	\N
11917	LOS QUILLAY	11	5417	f	1	\N	\N
11918	MACLACASTO	11	5467	f	1	\N	\N
11919	MALIMAN	11	5467	f	1	\N	\N
11920	MANANTIALES	11	5467	f	1	\N	\N
11921	RODEO	11	5465	f	1	\N	\N
11922	TERMA PISMANTA	11	5467	f	1	\N	\N
11923	TOTORALITO	11	5465	f	1	\N	\N
11924	TUDCUM	11	5467	f	1	\N	\N
11925	ADAN QUIROGA	11	5409	f	1	\N	\N
11926	AGUA DE LOS CABALLOS	11	5460	f	1	\N	\N
11927	AGUADA DE LA PE	11	5461	f	1	\N	\N
11928	AGUADITAS DEL RIO JACHAL	11	5461	f	1	\N	\N
11929	AGUAS DEL PAJARO	11	5461	f	1	\N	\N
11930	ALCAUCHA	11	5461	f	1	\N	\N
11931	ALTO HUACO	11	5463	f	1	\N	\N
11932	BELLA VISTA	11	5460	f	1	\N	\N
11933	CERRO NEGRO	11	5460	f	1	\N	\N
11934	COLANQUI	11	5460	f	1	\N	\N
11935	COYON	11	5409	f	1	\N	\N
11936	CRUZ DE PIEDRA	11	5460	f	1	\N	\N
11937	CUMIYANGO	11	5409	f	1	\N	\N
11938	EL BALDE	11	5409	f	1	\N	\N
11939	EL BUEN RETIRO	11	5461	f	1	\N	\N
11940	EL FICAL	11	5461	f	1	\N	\N
11941	EL FUERTE	11	5409	f	1	\N	\N
11942	EL VOLCAN	11	5409	f	1	\N	\N
11943	ENTRE RIOS	11	5461	f	1	\N	\N
11944	FINCA EL MOLINO	11	5460	f	1	\N	\N
11945	GRAN CHINA	11	5461	f	1	\N	\N
11946	GUAJA	11	5461	f	1	\N	\N
11947	HUACO	11	5463	f	1	\N	\N
11948	HUERTA DE GUACHI	11	5461	f	1	\N	\N
11949	INGENIERO MATIAS G SANCHEZ	11	5409	f	1	\N	\N
11950	LA CHILCA	11	5460	f	1	\N	\N
11951	LA FALDA	11	5461	f	1	\N	\N
11952	LA OVERA	11	5460	f	1	\N	\N
11953	LAS AGUADITAS	11	5409	f	1	\N	\N
11954	LOS DIAGUITAS	11	5409	f	1	\N	\N
11955	LOS HORNOS	11	5460	f	1	\N	\N
11956	LOS QUIMBALETES	11	5461	f	1	\N	\N
11957	LOS RANCHOS	11	5460	f	1	\N	\N
11958	NIQUIVIL	11	5409	f	1	\N	\N
11959	NIQUIVIL VIEJO	11	5409	f	1	\N	\N
11960	OTRA BANDA	11	5460	f	1	\N	\N
11961	PAMPA DEL CHA	11	5461	f	1	\N	\N
11962	PAMPA VIEJA	11	5461	f	1	\N	\N
11963	PANACAN	11	5461	f	1	\N	\N
11964	PASO DEL LAMAR	11	5463	f	1	\N	\N
11965	PIMPA	11	5461	f	1	\N	\N
11966	PUNTA DE AGUA	11	5463	f	1	\N	\N
11967	RINCON	11	5460	f	1	\N	\N
11968	RIO PALO	11	5460	f	1	\N	\N
11969	SAN ROQUE	11	5409	f	1	\N	\N
11970	SANTA BARBARA	11	5409	f	1	\N	\N
11971	SIERRA BILLICUM	11	5460	f	1	\N	\N
11972	TAMBERIAS	11	5461	f	1	\N	\N
11973	TRANCAS	11	5460	f	1	\N	\N
11974	TUCUNUCO	11	5409	f	1	\N	\N
11975	VILLA	11	5460	f	1	\N	\N
11976	VILLA MERCEDES	11	5461	f	1	\N	\N
11977	VOLCAN	11	5460	f	1	\N	\N
11978	BARRIO SANTA BARBARA	11	5427	f	1	\N	\N
11979	CARPINTERIA	11	5435	f	1	\N	\N
11980	CENTRO AVIACION CIVIL SAN JUAN	11	5427	f	1	\N	\N
11981	COLONIA ROCA	11	5427	f	1	\N	\N
11982	COLONIA RODAS	11	5421	f	1	\N	\N
11983	COLONIA RODRIGUEZ ZAVALLA	11	5425	f	1	\N	\N
11984	CONTEGRAND	11	5421	f	1	\N	\N
11985	EL ABANICO	11	5429	f	1	\N	\N
11986	ESTACION LA RINCONADA	11	5433	f	1	\N	\N
11987	JUAN CELANI	11	5427	f	1	\N	\N
11988	LA CALLECITA	11	5421	f	1	\N	\N
11989	LA COSECHERA	11	5427	f	1	\N	\N
11990	POCITO	11	5429	f	1	\N	\N
11991	QUINTO CUARTEL	11	5427	f	1	\N	\N
11992	QUIROGA	11	5435	f	1	\N	\N
11993	RINCONADA	11	5429	f	1	\N	\N
11994	SANCHEZ DE LORIA	11	5427	f	1	\N	\N
11995	VILLA ABERASTAIN	11	5427	f	1	\N	\N
11996	VILLA BARBOZA	11	5427	f	1	\N	\N
11997	VILLA NACUSI	11	5427	f	1	\N	\N
11998	ALBARRACIN	11	5425	f	1	\N	\N
11999	BARRIO OBRERO RAWSON	11	5425	f	1	\N	\N
12000	CAPITAN LAZO	11	5423	f	1	\N	\N
12001	COLONIA CENTENARIO	11	5421	f	1	\N	\N
12002	COLONIA EL MOLINO	11	5425	f	1	\N	\N
12003	COLONIA FLORIDA	11	5425	f	1	\N	\N
12004	COLONIA JUAN SOLARI	11	5425	f	1	\N	\N
12005	COLONIA YORNER	11	5425	f	1	\N	\N
12006	COLONIA ZAPATA	11	5436	f	1	\N	\N
12007	COLONIA RODRIGUEZ ZAVALLA	11	5425	f	1	\N	\N
12008	EL MEDANITO	11	5400	f	1	\N	\N
12009	EL MOLINO	11	5425	f	1	\N	\N
12010	GERMANIA	11	5425	f	1	\N	\N
12011	LA FLORIDA	11	5425	f	1	\N	\N
12012	LA ORILLA	11	5425	f	1	\N	\N
12013	LLOVERAS	11	5425	f	1	\N	\N
12014	MEDANO DE ORO	11	5421	f	1	\N	\N
12015	PRIMER CUARTEL	11	5425	f	1	\N	\N
12016	SANTA CLARA	11	5425	f	1	\N	\N
12017	SEGUNDO CUARTEL	11	5425	f	1	\N	\N
12018	VILLA FLEURY	11	5425	f	1	\N	\N
12019	VILLA FRANCA	11	5425	f	1	\N	\N
12020	VILLA KRAUSE	11	5425	f	1	\N	\N
12021	VILLA LAPRIDA	11	5425	f	1	\N	\N
12022	VILLA LERGA	11	5424	f	1	\N	\N
12023	VILLA RACHEL	11	5425	f	1	\N	\N
12024	ZAVALLA	11	5425	f	1	\N	\N
12025	DIQUE TOMA	11	5407	f	1	\N	\N
12026	RIO SASO	11	5407	f	1	\N	\N
12027	RIVADAVIA	11	5400	f	1	\N	\N
12028	VILLA OBRERA	11	5407	f	1	\N	\N
12029	BELGRANO	11	5439	f	1	\N	\N
12030	CALIBAR	11	5442	f	1	\N	\N
12031	CALLE LARGA	11	5439	f	1	\N	\N
12032	CALLECITA	11	5439	f	1	\N	\N
12033	DOS ACEQUIAS	11	5439	f	1	\N	\N
12034	KILOMETRO 905	11	5439	f	1	\N	\N
12035	LA GERMANIA	11	5439	f	1	\N	\N
12036	LA PUNTILLA	11	5439	f	1	\N	\N
12037	LOS ANGACOS	11	5439	f	1	\N	\N
12038	PUNTILLA BLANCA	11	5439	f	1	\N	\N
12039	PUNTILLA NEGRA	11	5439	f	1	\N	\N
12040	SAN ISIDRO	11	5439	f	1	\N	\N
12041	SAN MARTIN	11	5439	f	1	\N	\N
12042	VILLA ALEM	11	5439	f	1	\N	\N
12043	VILLA LUGANO	11	5439	f	1	\N	\N
12044	ALTO DE SIERRA	11	5438	f	1	\N	\N
12045	COLL	11	5438	f	1	\N	\N
12046	COLONIA RICHET	11	5438	f	1	\N	\N
12047	LOS COMPARTOS	11	5439	f	1	\N	\N
12048	LOS VI	11	5438	f	1	\N	\N
12049	LUZ DEL MUNDO	11	5411	f	1	\N	\N
12050	PAJAS BLANCAS	11	5411	f	1	\N	\N
12051	PEDRO ECHAGUE	11	5436	f	1	\N	\N
12052	PUENTE NACIONAL	11	5438	f	1	\N	\N
12053	PUENTE RIO SAN JUAN	11	5438	f	1	\N	\N
12054	PUENTE RUFINO	11	5438	f	1	\N	\N
12055	SANTA LUCIA	11	5411	f	1	\N	\N
12056	ALGARROBO GRANDE	11	5435	f	1	\N	\N
12057	AZUCARERA DE CUYO	11	5435	f	1	\N	\N
12058	COCHAGUAL	11	5435	f	1	\N	\N
12059	COLONIA FIORITO	11	5435	f	1	\N	\N
12060	COLONIA FISCAL SARMIENTO	11	5435	f	1	\N	\N
12061	COLONIA SAN ANTONIO	11	5435	f	1	\N	\N
12062	DIVISADERO	11	5431	f	1	\N	\N
12063	GUANACACHE	11	5431	f	1	\N	\N
12064	LA CIENEGUITA	11	5435	f	1	\N	\N
12065	LAGUNA DEL ROSARIO	11	5435	f	1	\N	\N
12066	LAS LAGUNAS	11	5435	f	1	\N	\N
12067	LOS BERROS	11	5431	f	1	\N	\N
12068	LOS CHA	11	5435	f	1	\N	\N
12069	LOS SOMBREROS	11	5431	f	1	\N	\N
12070	LOTE ALVARADO	11	5435	f	1	\N	\N
12071	MEDIA AGUA	11	5435	f	1	\N	\N
12072	PEDERNAL	11	5431	f	1	\N	\N
12073	PUNTA DE LAGUNA	11	5435	f	1	\N	\N
12074	RAMBLON	11	5435	f	1	\N	\N
12075	RETAMITO	11	5435	f	1	\N	\N
12076	SAN CARLOS	11	5435	f	1	\N	\N
12077	TRES ESQUINAS	11	5435	f	1	\N	\N
12078	BARRIO GRAFFIGNA	11	5409	f	1	\N	\N
12079	BODEGA GRAFFIGNA	11	5409	f	1	\N	\N
12080	MATAGUSANOS	11	5419	f	1	\N	\N
12081	TALACASTO	11	5400	f	1	\N	\N
12082	ULLUM	11	5409	f	1	\N	\N
12083	AGUA ESCONDIDA	11	5447	f	1	\N	\N
12084	AGUANGO	11	5449	f	1	\N	\N
12085	BALDE DEL NORTE	11	5449	f	1	\N	\N
12086	BALDE DEL ROSARIO	11	5449	f	1	\N	\N
12087	BALDECITO	11	5449	f	1	\N	\N
12088	BALDECITO DEL MORADO	11	5449	f	1	\N	\N
12089	BALDES DE LA CHILCA	11	5449	f	1	\N	\N
12090	BALDES DEL SUD	11	5449	f	1	\N	\N
12091	BALDES DEL TARABAY	11	5447	f	1	\N	\N
12092	BARREALITO	11	5447	f	1	\N	\N
12093	CABEZA DEL TORO	11	5449	f	1	\N	\N
12094	CUCHILLAZO	11	5447	f	1	\N	\N
12095	CHA	11	5449	f	1	\N	\N
12096	EL GIGANTILLO	11	5447	f	1	\N	\N
12097	EL PUERTO	11	5449	f	1	\N	\N
12098	LA CIENEGUITA	11	5449	f	1	\N	\N
12099	LA COLONIA	11	5449	f	1	\N	\N
12100	LA HUERTA	11	5447	f	1	\N	\N
12101	LA MESADA	11	5447	f	1	\N	\N
12102	LA RAMADA	11	5449	f	1	\N	\N
12103	LAS DELICIAS	11	5447	f	1	\N	\N
12104	LAS HIGUERITAS	11	5449	f	1	\N	\N
12105	LAS TUMANAS	11	5447	f	1	\N	\N
12106	LOMA NEGRA	11	5449	f	1	\N	\N
12107	LOMAS BLANCAS	11	5449	f	1	\N	\N
12108	LOS BALDECITOS	11	5449	f	1	\N	\N
12109	LOS BALDES	11	5447	f	1	\N	\N
12110	LOS BALDES DE ASTICA	11	5447	f	1	\N	\N
12111	LOS BARRIALES	11	5449	f	1	\N	\N
12112	LOS CHAVES	11	5449	f	1	\N	\N
12113	LOS MOLLES	11	5449	f	1	\N	\N
12114	LOS RINCONES	11	5449	f	1	\N	\N
12115	MEDANO COLORADO	11	5449	f	1	\N	\N
12116	PAPAGAYOS	11	5449	f	1	\N	\N
12117	RINCONES	11	5449	f	1	\N	\N
12118	SAN ANTONIO	11	5449	f	1	\N	\N
12119	SAN JUAN BAUTISTA USNO	11	5449	f	1	\N	\N
12120	SIERRA DE CHAVEZ	11	5449	f	1	\N	\N
12121	SIERRA DE ELIZONDO	11	5447	f	1	\N	\N
12122	SIERRA DE RIVERO	11	5449	f	1	\N	\N
12123	TUMANAS	11	5447	f	1	\N	\N
12124	USNO	11	5449	f	1	\N	\N
12125	VILLA CARLOTA	11	5449	f	1	\N	\N
12126	YOCA	11	5449	f	1	\N	\N
12127	ANGUALASTO	11	5467	f	1	\N	\N
12128	EMBALSE	4	5856	f	1	\N	\N
12129	LA CRUZ	4	5859	f	1	\N	\N
12130	LOS CONDORES	4	5823	f	1	\N	\N
12131	LOS MOLINOS	4	5189	f	1	\N	\N
12132	RIO DE LOS SAUCES	4	5821	f	1	\N	\N
12133	SAN AGUSTIN	4	5191	f	1	\N	\N
12134	SANTA ROSA DE CALAMUCHITA	4	5196	f	1	\N	\N
12135	UNIDAD TURISTICA EMBALSE	4	5857	f	1	\N	\N
12136	VILLA DEL DIQUE	4	5862	f	1	\N	\N
12137	VILLA GENERAL BELGRANO	4	5194	t	1	\N	\N
12138	VILLA RUMIPAL	4	5864	f	1	\N	\N
12139	VILLA YACANTO	4	5197	f	1	\N	\N
12140	SALDAN	4	5149	f	1	\N	\N
12141	TOLEDO	4	5123	f	1	\N	\N
12142	AGUA DE ORO	4	5107	f	1	\N	\N
12143	CABANA	4	5109	f	1	\N	\N
12144	CANTERAS EL SAUCE	4	5107	f	1	\N	\N
12145	COLONIA CAROYA	4	5223	f	1	\N	\N
12146	DUMESNIL	4	5149	f	1	\N	\N
12147	EL DIQUECITO	4	5151	f	1	\N	\N
12148	EL MANZANO	4	5107	f	1	\N	\N
12149	EL PUEBLITO	4	5107	f	1	\N	\N
12150	JESUS MARIA	4	5220	f	1	\N	\N
12151	LA CALERA	4	5151	f	1	\N	\N
12152	LA GRANJA	4	5115	f	1	\N	\N
12153	LA PUERTA	4	5101	f	1	\N	\N
12154	MALVINAS ARGENTINAS	4	5125	f	1	\N	\N
12155	MENDIOLAZA	4	5107	f	1	\N	\N
12156	MI GRANJA	4	5125	f	1	\N	\N
12157	RIO CEBALLOS	4	5111	f	1	\N	\N
12158	SALSIPUEDES	4	5113	f	1	\N	\N
12159	UNQUILLO	4	5109	f	1	\N	\N
12160	VILLA ALLENDE	4	5105	f	1	\N	\N
12161	VILLA CERRO AZUL	4	5107	f	1	\N	\N
12162	CRUZ DEL EJE	4	5280	f	1	\N	\N
12163	EL BRETE	4	5281	f	1	\N	\N
12164	LA HIGUERA	4	5285	f	1	\N	\N
12165	LA LAGUNA	4	5284	f	1	\N	\N
12166	PASO VIEJO	4	5284	f	1	\N	\N
12167	SAN MARCOS SIERRAS	4	5282	f	1	\N	\N
12168	SERREZUELA	4	5270	f	1	\N	\N
12169	VILLA DE SOTO	4	5284	f	1	\N	\N
12170	DEL CAMPILLO	4	6271	f	1	\N	\N
12171	HIPOLITO BOUCHARD	4	6225	f	1	\N	\N
12172	HUINCA RENANCO	4	6270	f	1	\N	\N
12173	ITALO	4	6271	f	1	\N	\N
12174	MATTALDI	4	6271	f	1	\N	\N
12175	NICOLAS BRUZONE	4	6271	f	1	\N	\N
12176	JOVITA	4	6127	f	1	\N	\N
12177	VILLA HUIDOBRO	4	6275	f	1	\N	\N
12178	VILLA VALERIA	4	6273	f	1	\N	\N
12179	ARROYO ALGODON	4	5909	f	1	\N	\N
12180	ARROYO CABRAL	4	5917	f	1	\N	\N
12181	AUSONIA	4	5901	f	1	\N	\N
12182	CHAZON	4	2675	f	1	\N	\N
12183	COLONIA SILVIO PELLICO	4	5907	f	1	\N	\N
12184	ETRURIA	4	2681	f	1	\N	\N
12185	LA LAGUNA	4	5901	f	1	\N	\N
12186	LA PALESTINA	4	5925	f	1	\N	\N
12187	LA PLAYOSA	4	5911	f	1	\N	\N
12188	LOS ZORROS	4	5901	f	1	\N	\N
12189	LUCA	4	5917	f	1	\N	\N
12190	PASCO	4	5925	f	1	\N	\N
12191	TICINO	4	5927	f	1	\N	\N
12192	TIO PUJIO	4	5936	f	1	\N	\N
12193	VILLA NUEVA	4	5903	f	1	\N	\N
12194	CHU	4	5218	f	1	\N	\N
12195	DEAN FUNES	4	5200	f	1	\N	\N
12196	MOGNA	11	5409	f	1	\N	\N
12197	QUILINO	4	5214	f	1	\N	\N
12198	VILLA QUILINO	4	5214	f	1	\N	\N
12199	ALEJANDRO ROCA	4	2686	f	1	\N	\N
12200	BENGOLEA	4	5807	f	1	\N	\N
12201	CARNERILLO	4	5805	f	1	\N	\N
12202	CHARRAS	4	5807	f	1	\N	\N
12203	GENERAL CABRERA	4	5809	f	1	\N	\N
12204	GENERAL DEHEZA	4	5923	f	1	\N	\N
12205	HUANCHILLA	4	6121	f	1	\N	\N
12206	LA CARLOTA	4	2670	f	1	\N	\N
12207	OLAETA	4	5807	f	1	\N	\N
12208	REDUCCION	4	5803	f	1	\N	\N
12209	SANTA EUFEMIA	4	2671	f	1	\N	\N
12210	UCACHA	4	2677	f	1	\N	\N
12211	CHUCUMA	11	5447	f	1	\N	\N
12212	ALEJO LEDESMA	4	2662	f	1	\N	\N
12213	ARIAS	4	2624	f	1	\N	\N
12214	CAMILO ALDAO	4	2585	f	1	\N	\N
12215	CAP GRAL BERNARDO O HIGGINS	4	2645	f	1	\N	\N
12216	CAVANAGH	4	2625	f	1	\N	\N
12217	COLONIA ITALIANA	4	2645	f	1	\N	\N
12218	CORRAL DE BUSTOS	4	2645	f	1	\N	\N
12219	CRUZ ALTA	4	2189	f	1	\N	\N
12220	GENERAL BALDISSERA	4	2583	f	1	\N	\N
12221	GENERAL ROCA	4	2592	f	1	\N	\N
12222	GUATIMOZIN	4	2627	f	1	\N	\N
12223	INRIVILLE	4	2587	f	1	\N	\N
12224	ISLA VERDE	4	2661	f	1	\N	\N
12225	LEONES	4	2594	f	1	\N	\N
12226	LOS SURGENTES	4	2581	f	1	\N	\N
12227	MARCOS JUAREZ	4	2580	f	1	\N	\N
12228	MONTE BUEY	4	2589	f	1	\N	\N
12229	SAIRA	4	2525	f	1	\N	\N
12230	SALADILLO	4	2587	f	1	\N	\N
12231	SAN CARLOS	4	5291	f	1	\N	\N
12232	SALSACATE	4	5295	f	1	\N	\N
12233	GENERAL LEVALLE	4	6132	f	1	\N	\N
12234	LA CESIRA	4	6101	f	1	\N	\N
12235	LABOULAYE	4	6120	f	1	\N	\N
12236	MELO	4	6123	f	1	\N	\N
12237	RIO BAMBA	4	6134	f	1	\N	\N
12238	ROSALES	4	6128	f	1	\N	\N
12239	SERRANO	4	6125	f	1	\N	\N
12240	VILLA ROSSI	4	6128	f	1	\N	\N
12241	BIALET MASSE	4	5158	f	1	\N	\N
12242	CABALANGO	4	5155	f	1	\N	\N
12243	CAPILLA DEL MONTE	4	5184	f	1	\N	\N
12244	CASA GRANDE	4	5162	f	1	\N	\N
12245	COSQUIN	4	5166	f	1	\N	\N
12246	CRUZ CHICA	4	5178	f	1	\N	\N
12247	CUESTA BLANCA	4	5153	f	1	\N	\N
12248	HUERTA GRANDE	4	5174	f	1	\N	\N
12249	YCHO CRUZ SIERRAS	4	5153	f	1	\N	\N
12250	LA CUMBRE	4	5178	f	1	\N	\N
12251	LA FALDA	4	5172	f	1	\N	\N
12252	LOS COCOS	4	5182	f	1	\N	\N
12253	SAN ANTONIO DE ARREDONDO	4	5153	f	1	\N	\N
12254	SAN ESTEBAN	4	5182	f	1	\N	\N
12255	SANTA MARIA DE PUNILLA	4	5164	f	1	\N	\N
12256	SOLARES DE YCHO CRUZ	4	5153	f	1	\N	\N
12257	TALA HUASI	4	5153	f	1	\N	\N
12258	TANTI	4	5155	f	1	\N	\N
12259	VALLE HERMOSO	4	5168	f	1	\N	\N
12260	VILLA CARLOS PAZ	4	5152	t	1	\N	\N
12261	VILLA GIARDINO	4	5176	f	1	\N	\N
12262	VILLA PARQUE SIQUIMAN	4	5152	f	1	\N	\N
12263	VILLA RIO YCHO CRUZ	4	5153	f	1	\N	\N
12264	ACHIRAS	4	5833	f	1	\N	\N
12265	ADELIA MARIA	4	5843	f	1	\N	\N
12266	ALCIRA ESTACION GIGENA	4	5813	f	1	\N	\N
12267	BERROTARAN	4	5817	f	1	\N	\N
12268	BULNES	4	5845	f	1	\N	\N
12269	CHAJAN	4	5837	f	1	\N	\N
12270	CORONEL BAIGORRIA	4	5811	f	1	\N	\N
12271	CORONEL MOLDES	4	5847	f	1	\N	\N
12272	ELENA	4	5815	f	1	\N	\N
12273	LA CAUTIVA	4	6142	f	1	\N	\N
12274	LAS ACEQUIAS	4	5848	f	1	\N	\N
12275	LAS HIGUERAS	4	5805	f	1	\N	\N
12276	LAS VERTIENTES	4	5839	f	1	\N	\N
12277	MONTE DE LOS GAUCHOS	4	5831	f	1	\N	\N
12278	SAMPACHO	4	5829	f	1	\N	\N
12279	SAN BASILIO	4	5841	f	1	\N	\N
12280	SANTA CATALINA	4	5825	f	1	\N	\N
12281	TOSQUITA	4	6141	f	1	\N	\N
12282	VICU	4	6140	f	1	\N	\N
12283	WASHINGTON	4	6144	f	1	\N	\N
12284	CAPILLA DE LOS REMEDIOS	4	5101	f	1	\N	\N
12285	COLONIA EL FORTIN	4	5133	f	1	\N	\N
12286	COMECHINGONES	4	5129	f	1	\N	\N
12287	DIEGO DE ROJAS	4	5135	f	1	\N	\N
12288	ESQUINA	4	5131	f	1	\N	\N
12289	LA PARA	4	5137	f	1	\N	\N
12290	LA PUERTA	4	5137	f	1	\N	\N
12291	LAS AVERIAS	4	5135	f	1	\N	\N
12292	LAS SALADAS	4	5137	f	1	\N	\N
12293	MONTE CRISTO	4	5125	f	1	\N	\N
12294	OBISPO TREJO	4	5225	f	1	\N	\N
12295	PIQUILLIN	4	5125	f	1	\N	\N
12296	RIO PRIMERO	4	5127	f	1	\N	\N
12297	SANTA ROSA DE RIO PRIMERO	4	5133	f	1	\N	\N
12298	VILLA FONTANA	4	5137	f	1	\N	\N
12299	GUTEMBERG	4	5249	f	1	\N	\N
12300	SEBASTIAN ELCANO	4	5231	f	1	\N	\N
12301	VILLA DE MARIA	4	5248	f	1	\N	\N
12302	CALCHIN	4	5969	f	1	\N	\N
12303	CALCHIN OESTE	4	5965	f	1	\N	\N
12304	CARRILOBO	4	5915	f	1	\N	\N
12305	COLAZO	4	5965	f	1	\N	\N
12306	COSTA SACATE	4	5961	f	1	\N	\N
12307	LAGUNA LARGA	4	5974	f	1	\N	\N
12308	LAS JUNTURAS	4	5965	f	1	\N	\N
12309	LUQUE	4	5967	f	1	\N	\N
12310	MANFREDI	4	5988	f	1	\N	\N
12311	MATORRALES	4	5965	f	1	\N	\N
12312	ONCATIVO	4	5986	f	1	\N	\N
12313	PILAR	4	5972	f	1	\N	\N
12314	POZO DEL MOLLE	4	5913	f	1	\N	\N
12315	RIO SEGUNDO	4	5960	f	1	\N	\N
12316	SANTIAGO TEMPLE	4	5125	f	1	\N	\N
12317	VILLA DEL ROSARIO	4	5963	f	1	\N	\N
12318	MINA CLAVERO	4	5889	f	1	\N	\N
12319	NONO	4	5887	f	1	\N	\N
12320	VILLA SARMIENTO	4	5871	f	1	\N	\N
12321	SAN PEDRO	4	5871	f	1	\N	\N
12322	VILLA PALERMO	11	5400	f	1	\N	\N
12323	VILLA CURA BROCHERO	4	5891	f	1	\N	\N
12324	CRUZ DE CA	4	5875	f	1	\N	\N
12325	LA PAZ	4	5879	f	1	\N	\N
12326	LA RAMADA	4	5875	f	1	\N	\N
12327	LAS CHACRAS	4	5875	f	1	\N	\N
12328	LAS TAPIAS	4	5885	f	1	\N	\N
12329	LOS CERRILLOS	4	5871	f	1	\N	\N
12330	LOS HORNILLOS	4	5885	f	1	\N	\N
12331	LUYABA	4	5875	f	1	\N	\N
12332	PIEDRA PINTADA	4	5871	f	1	\N	\N
12333	QUEBRACHO LADEADO	4	5875	f	1	\N	\N
12334	SAN JOSE	4	5871	f	1	\N	\N
12335	VILLA DE LAS ROSAS	4	5885	f	1	\N	\N
12336	VILLA DOLORES	4	5870	f	1	\N	\N
12337	YACANTO	4	5877	f	1	\N	\N
12338	ALICIA	4	5949	f	1	\N	\N
12339	ALTOS DE CHIPION	4	2417	f	1	\N	\N
12340	ARROYITO	4	2434	f	1	\N	\N
12341	BALNEARIA	4	5141	f	1	\N	\N
12342	BRINKMANN	4	2419	f	1	\N	\N
12343	COLONIA MARINA	4	2424	f	1	\N	\N
12344	COLONIA PROSPERIDAD	4	2423	f	1	\N	\N
12345	COLONIA SAN BARTOLOME	4	2426	f	1	\N	\N
12346	COLONIA VALTELINA	4	2413	f	1	\N	\N
12347	COLONIA VIGNAUD	4	2419	f	1	\N	\N
12348	DEVOTO	4	2424	f	1	\N	\N
12349	EL ARA	4	5947	f	1	\N	\N
12350	EL FORTIN	4	5951	f	1	\N	\N
12351	PARAJE BEBIDA	11	5407	f	1	\N	\N
12352	EL TIO	4	2432	f	1	\N	\N
12353	FREYRE	4	2413	f	1	\N	\N
12354	VILLA DEL CARMEN	11	5400	f	1	\N	\N
12355	LA LEGUA	11	5411	f	1	\N	\N
12356	JACHAL	11	5460	f	1	\N	\N
12357	CA	11	5431	f	1	\N	\N
12358	CAMPO DE BATALLA	11	5435	f	1	\N	\N
12359	ALTA GRACIA	4	5186	f	1	\N	\N
12360	BOUWER	4	5119	f	1	\N	\N
12361	ANISACATE	4	5189	f	1	\N	\N
12362	DESPE	4	5121	f	1	\N	\N
12363	LA SERRANITA	4	5189	f	1	\N	\N
12364	LOZADA	4	5101	f	1	\N	\N
12365	MALAGUE	4	5101	f	1	\N	\N
12366	MONTE RALO	4	5119	f	1	\N	\N
12367	RAFAEL GARCIA	4	5119	f	1	\N	\N
12368	SAN CLEMENTE	4	5187	f	1	\N	\N
12369	SAN NICOLAS	4	5187	f	1	\N	\N
12370	VILLA PARQUE SANTA ANA	4	5101	f	1	\N	\N
12371	VILLA ANISACATE	4	5189	f	1	\N	\N
12372	VILLA EL DESCANSO	4	5189	f	1	\N	\N
12373	VILLA LA BOLSA	4	5189	f	1	\N	\N
12374	YOCSINA	4	5101	f	1	\N	\N
12375	CAMINIAGA	4	5244	f	1	\N	\N
12376	SAN FRANCISCO DEL CHA	4	5209	f	1	\N	\N
12377	ALMAFUERTE	4	5854	f	1	\N	\N
12378	CORRALITO	4	5853	f	1	\N	\N
12379	DALMACIO VELEZ SARSFIELD	4	5919	f	1	\N	\N
12380	GENERAL FOTHERINGHAM	4	5933	f	1	\N	\N
12381	HERNANDO	4	5929	f	1	\N	\N
12382	JAMES CRAIK	4	5984	f	1	\N	\N
12383	LAS PERDICES	4	5921	f	1	\N	\N
12384	OLIVA	4	5980	f	1	\N	\N
12385	PAMPAYASTA NORTE	4	5931	f	1	\N	\N
12386	PAMPAYASTA SUR	4	5931	f	1	\N	\N
12387	RIO TERCERO	4	5850	f	1	\N	\N
12388	TANCACHA	4	5933	f	1	\N	\N
12389	VILLA ASCASUBI	4	5935	f	1	\N	\N
12390	CA	4	5229	f	1	\N	\N
12391	LAS PE	4	5238	f	1	\N	\N
12392	SINSACATE	4	5220	f	1	\N	\N
12393	VILLA DEL TOTORAL	4	5236	f	1	\N	\N
12394	CERRO COLORADO	4	5244	f	1	\N	\N
12395	LAS ARRIAS	4	5231	f	1	\N	\N
12396	LUCIO V MANSILLA	4	5216	f	1	\N	\N
12397	SAN JOSE DE LA DORMIDA	4	5244	f	1	\N	\N
12398	SAN JOSE DE LAS SALINAS	4	5216	f	1	\N	\N
12399	SAN PEDRO NORTE	4	5205	f	1	\N	\N
12400	TULUMBA	4	5203	f	1	\N	\N
12401	ALTO ALEGRE	4	5907	f	1	\N	\N
12402	BALLESTEROS	4	2572	f	1	\N	\N
12403	BALLESTEROS SUD	4	2572	f	1	\N	\N
12404	BELL VILLE	4	2550	f	1	\N	\N
12405	BENJAMIN GOULD	4	2664	f	1	\N	\N
12406	CANALS	4	2650	f	1	\N	\N
12407	CHILIBROSTE	4	2561	f	1	\N	\N
12408	CINTRA	4	2559	f	1	\N	\N
12409	COLONIA BISMARCK	4	2651	f	1	\N	\N
12410	IDIAZABAL	4	2557	f	1	\N	\N
12411	JUSTINIANO POSSE	4	2553	f	1	\N	\N
12412	LABORDE	4	2657	f	1	\N	\N
12413	MONTE MAIZ	4	2659	f	1	\N	\N
12414	MORRISON	4	2568	f	1	\N	\N
12415	NOETINGER	4	2563	f	1	\N	\N
12416	ORDO	4	2555	f	1	\N	\N
12417	PASCANAS	4	2679	f	1	\N	\N
12418	PUEBLO ITALIANO	4	2651	f	1	\N	\N
12419	SAN ANTONIO DE LITIN	4	2559	f	1	\N	\N
12420	SAN MARCOS SUD	4	2566	f	1	\N	\N
12421	VIAMONTE	4	2671	f	1	\N	\N
12422	WENCESLAO ESCALANTE	4	2655	f	1	\N	\N
12423	ZONDA	11	5401	f	1	\N	\N
12424	ASTICA	11	5447	f	1	\N	\N
12425	LA CIENAGA	11	5463	f	1	\N	\N
12426	BOCA DE LA QUEBRADA	11	5461	f	1	\N	\N
12427	PIE DE PALO	11	5444	f	1	\N	\N
12428	LA ISLA	11	5401	f	1	\N	\N
12429	EL BOSQUE	11	5415	f	1	\N	\N
12430	PUNTA DEL MONTE	11	5415	f	1	\N	\N
12431	DIVISORIA	11	5443	f	1	\N	\N
12432	LA CHIMBERA	11	5443	f	1	\N	\N
12433	NUEVA ESPA	11	5443	f	1	\N	\N
12434	VILLA NUEVA	11	5401	f	1	\N	\N
12435	VILLA CORRAL	11	5401	f	1	\N	\N
12436	SOROCAYENSE	11	5401	f	1	\N	\N
12437	PUCHUZUN	11	5401	f	1	\N	\N
12438	BAHIA BLANCA	2	8000	f	1	\N	\N
12439	PERGAMINO	2	2700	f	1	\N	\N
12440	TANDIL	2	7000	t	1	\N	\N
12441	LA TORDILLA NORTE	4	2435	f	1	\N	\N
12442	LA PAQUITA	4	2417	f	1	\N	\N
12443	SEEBER	4	2419	f	1	\N	\N
12444	LUXARDO	4	2411	f	1	\N	\N
12445	QUEBRACHO HERRADO	4	2423	f	1	\N	\N
12446	GERLI	2	1870	f	1	\N	\N
12447	CANNING	2	1804	f	1	\N	\N
12448	MONTE GRANDE	2	1842	f	1	\N	\N
12449	GERLI	2	1824	f	1	\N	\N
12450	LANUS	2	1824	f	1	\N	\N
12451	SAN CARLOS DE BARILOCHE	22	8400	t	1	\N	\N
12452	SANTA FE	13	3000	f	1	\N	\N
12453	VILLA UNION	14	2357	f	1	\N	\N
12454	LIB GRAL SAN MARTIN	7	4512	f	1	\N	\N
12455	LAS ABRAS	14	2357	f	1	\N	\N
12456	EL JARDIN	10	4126	f	1	\N	\N
12457	VILLA BASILIO NIEVAS	11	5401	f	1	\N	\N
12458	VILLA CONCEPCION DEL TIO	4	2433	f	1	\N	\N
12459	SAN FRANCISCO	4	2400	f	1	\N	\N
12460	LAS VARILLAS	4	5940	f	1	\N	\N
12461	TRANSITO	4	2436	f	1	\N	\N
12462	LA FRANCIA	4	2426	f	1	\N	\N
12463	MORTEROS	4	2421	f	1	\N	\N
12464	SACANTA	4	5945	f	1	\N	\N
12465	PORTE	4	2415	f	1	\N	\N
12466	SATURNINO M LASPIUR	4	5943	f	1	\N	\N
12467	MARULL	4	5139	f	1	\N	\N
12468	LAS VARAS	4	5941	f	1	\N	\N
12469	VILLA DOS TRECE	18	3603	f	1	\N	\N
12470	GUANDACOL	9	5353	f	1	\N	\N
12471	TRES LOMAS	2	6409	f	1	\N	\N
12472	SARMIENTO	4	5212	f	1	\N	\N
12473	MAYU SUMAJ	4	5831	f	1	\N	\N
12474	VILLA SANTA CRUZ DEL LAGO	4	5152	f	1	\N	\N
12475	TUCLAME	4	5284	f	1	\N	\N
12476	VILLA SANTA MARIA	4	5186	f	1	\N	\N
12477	VILLA DEL PRADO	4	5186	f	1	\N	\N
12478	MARQUESADO	11	5407	f	1	\N	\N
12479	COLONIA JULIA Y ECHARREN	22	8138	f	1	\N	\N
12480	HURLINGHAM	2	1686	f	1	\N	\N
12481	VILLA SANTOS TESEI	2	1688	f	1	\N	\N
12482	CASTELAR	2	1712	f	1	\N	\N
12483	VILLA SARMIENTO	2	1706	f	1	\N	\N
12484	EL PALOMAR	2	1684	f	1	\N	\N
12485	HAEDO	2	1706	f	1	\N	\N
12486	MORON	2	1708	f	1	\N	\N
12487	SAN FERNANDO	2	1646	f	1	\N	\N
12488	VICTORIA	2	1644	f	1	\N	\N
12489	VIRREYES	2	1646	f	1	\N	\N
12490	ZONA DELTA SAN FERNANDO	2	1647	f	1	\N	\N
12491	GENERAL PAZ	4	5145	f	1	\N	\N
12492	MALENA	4	5839	f	1	\N	\N
12493	VILLA GOBERNADOR UDAONDO	2	1713	f	1	\N	\N
12494	ITUZAINGO	2	1714	f	1	\N	\N
12495	BARRIO PARQUE LELOIR	2	1713	f	1	\N	\N
12496	BANFIELD	2	1828	f	1	\N	\N
12497	LLAVALLOL	2	1836	f	1	\N	\N
12498	LOMAS DE ZAMORA	2	1832	f	1	\N	\N
12499	TEMPERLEY	2	1834	f	1	\N	\N
12500	TURDERA	2	1834	f	1	\N	\N
12501	AEROPUERTO EZEIZA	2	1802	f	1	\N	\N
12502	CANNING	2	1804	f	1	\N	\N
12503	CARLOS SPEGAZZINI	2	1812	f	1	\N	\N
12504	EZEIZA	2	1804	f	1	\N	\N
12505	LA UNION	2	1804	f	1	\N	\N
12506	TRISTAN SUAREZ	2	1806	f	1	\N	\N
12507	GRAND BOURG	2	1615	f	1	\N	\N
12508	INGENIERO ADOLFO SOURDEAUX	2	1612	f	1	\N	\N
12509	LOS POLVORINES	2	1613	f	1	\N	\N
12510	PABLO NOGUES	2	1613	f	1	\N	\N
12511	TORTUGUITAS	2	1667	f	1	\N	\N
12512	VILLA DE MAYO	2	1614	f	1	\N	\N
12513	CASEROS	2	1678	f	1	\N	\N
12514	CHURRUCA	2	1657	f	1	\N	\N
12515	CIUDAD JARDIN DEL PALOMAR	2	1684	f	1	\N	\N
12516	CIUDADELA	2	1702	f	1	\N	\N
12517	EL LIBERTADOR	2	1657	f	1	\N	\N
12518	JOSE INGENIEROS	2	1702	f	1	\N	\N
12519	LOMA HERMOSA	2	1657	f	1	\N	\N
12520	MARTIN CORONADO	2	1682	f	1	\N	\N
12521	11 DE SEPTIEMBRE	2	1657	f	1	\N	\N
12522	PABLO PODESTA	2	1657	f	1	\N	\N
12523	REMEDIOS DE ESCALADA	2	1657	f	1	\N	\N
12524	SANTOS LUGARES	2	1676	f	1	\N	\N
12525	VILLA BOSCH	2	1682	f	1	\N	\N
12526	VILLA RAFFO	2	1674	f	1	\N	\N
12527	VILLA SAENZ PE	2	1674	f	1	\N	\N
12528	ALDO BONZI	2	1770	f	1	\N	\N
12529	20 DE JUNIO	2	1761	f	1	\N	\N
12530	CIUDAD MADERO	2	1768	f	1	\N	\N
12531	CIUDAD EVITA	2	1778	f	1	\N	\N
12532	GONZALEZ CATAN	2	1759	f	1	\N	\N
12533	GREGORIO DE LAFERRERE	2	1757	f	1	\N	\N
12534	ISIDRO CASANOVA	2	1765	f	1	\N	\N
12535	LA SALADA	2	1774	f	1	\N	\N
12536	LOMAS DEL MIRADOR	2	1752	f	1	\N	\N
12537	MERCADO CENTRAL	2	1771	f	1	\N	\N
12538	RAFAEL CASTILLO	2	1755	f	1	\N	\N
12539	RAMOS MEJIA	2	1704	f	1	\N	\N
12540	SAN JUSTO	2	1754	f	1	\N	\N
12541	TABLADA	2	1766	f	1	\N	\N
12542	TAPIALES	2	1770	f	1	\N	\N
12543	VILLA INSUPERABLE	2	1752	f	1	\N	\N
12544	VILLA LUZURIAGA	2	1754	f	1	\N	\N
12545	VIRREY DEL PINO	2	1763	f	1	\N	\N
12546	JOSE CLEMENTE PAZ	2	1665	f	1	\N	\N
12547	CHUCUL	4	5805	f	1	\N	\N
12548	BELLA VISTA	2	1661	f	1	\N	\N
12549	CAMPO DE MAYO	2	1659	f	1	\N	\N
12550	MU	2	1663	f	1	\N	\N
12551	SAN MIGUEL	2	1663	f	1	\N	\N
12552	CUARTEL V	2	1744	f	1	\N	\N
12553	FRANCISCO ALVAREZ	2	1746	f	1	\N	\N
12554	LA REJA	2	1744	f	1	\N	\N
12555	MORENO	2	1744	f	1	\N	\N
12556	PASO DEL REY	2	1742	f	1	\N	\N
12557	TRUJUI	2	1664	f	1	\N	\N
12558	BENAVIDEZ	2	1621	f	1	\N	\N
12559	DIQUE LUJAN	2	1623	f	1	\N	\N
12560	DON TORCUATO	2	1611	f	1	\N	\N
12561	EL TALAR	2	1617	f	1	\N	\N
12562	GENERAL PACHECO	2	1617	f	1	\N	\N
12563	RICARDO ROJAS	2	1618	f	1	\N	\N
12564	RINCON DE MILBERG	2	1648	f	1	\N	\N
12565	TIGRE	2	1648	f	1	\N	\N
12566	TRONCOS DEL TALAR	2	1618	f	1	\N	\N
12567	BERNAL ESTE	2	1876	f	1	\N	\N
12568	BERNAL OESTE	2	1876	f	1	\N	\N
12569	DON BOSCO	2	1876	f	1	\N	\N
12570	EZPELETA ESTE	2	1882	f	1	\N	\N
12571	EZPELETA OESTE	2	1882	f	1	\N	\N
12572	QUILMES	2	1878	f	1	\N	\N
12573	QUILMES OESTE	2	1879	f	1	\N	\N
12574	SAN FRANCISCO SOLANO	2	1881	f	1	\N	\N
12575	VILLA LA FLORIDA	2	1881	f	1	\N	\N
12576	GENERAL SAN MARTIN	2	1650	f	1	\N	\N
12577	JOSE LEON SUAREZ	2	1655	f	1	\N	\N
12578	SAN ANDRES	2	1651	f	1	\N	\N
12579	VILLA BALLESTER	2	1653	f	1	\N	\N
12580	VILLA LYNCH	2	1672	f	1	\N	\N
12581	LIBERTAD	2	1716	f	1	\N	\N
12582	MARIANO ACOSTA	2	1723	f	1	\N	\N
12583	MERLO	2	1722	t	1	\N	\N
12584	PARQUE SAN MARTIN	2	1722	f	1	\N	\N
12585	PONTEVEDRA	2	1761	f	1	\N	\N
12586	SAN ANTONIO DE PADUA	2	1718	f	1	\N	\N
12587	BOSQUES	2	1889	f	1	\N	\N
12588	FLORENCIO VARELA	2	1888	f	1	\N	\N
12589	GOBERNADOR COSTA	2	1888	f	1	\N	\N
12590	INGENIERO ALLAN	2	1891	f	1	\N	\N
12591	SANTA ROSA	2	1888	f	1	\N	\N
12592	VILLA BROWN	2	1888	f	1	\N	\N
12593	VILLA VATTEONE	2	1888	f	1	\N	\N
12594	ZEBALLOS	2	1888	f	1	\N	\N
12595	LAS PE	9	5301	f	1	\N	\N
12596	SAN PEDRO	9	5301	f	1	\N	\N
12597	EL CARRIZAL TAMA	9	5385	f	1	\N	\N
12598	BERAZATEGUI	2	1884	f	1	\N	\N
12599	CENTRO AGRICOLA EL PATO	2	1893	f	1	\N	\N
12600	GUILLERMO E HUDSON	2	1885	f	1	\N	\N
12601	JUAN MARIA GUTIERREZ	2	1890	f	1	\N	\N
12602	PEREYRA	2	1894	f	1	\N	\N
12603	PLATANOS	2	1885	f	1	\N	\N
12604	RANELAGH	2	1886	f	1	\N	\N
12605	SOURIGUES	2	1885	f	1	\N	\N
12606	VILLA ESPA	2	1884	f	1	\N	\N
12607	SAN JAVIER	15	4105	f	1	\N	\N
12608	YERBA BUENA	15	4107	f	1	\N	\N
12609	SAN JOSE	3	4139	f	1	\N	\N
12610	LOTE ESTELA	10	4533	f	1	\N	\N
12611	EL ESPINILLO	12	6279	f	1	\N	\N
12612	INGENIERO FORRES	14	4322	f	1	\N	\N
12613	AGUA VERDE	3	4715	f	1	\N	\N
12614	BISCOTAL	3	4715	f	1	\N	\N
12615	CORRALITA	3	4715	f	1	\N	\N
12616	FERNANDO MARTI	2	6223	f	1	\N	\N
12617	ITURBE	7	4632	f	1	\N	\N
12618	GUEMES	7	4640	f	1	\N	\N
12619	TEUCO	7	4641	f	1	\N	\N
12620	TURU TARI	7	4640	f	1	\N	\N
12621	CERRO CHICO	7	4640	f	1	\N	\N
12622	LA FALDA	7	4640	f	1	\N	\N
12623	LUMARA	7	4640	f	1	\N	\N
12624	MIRA FLORES	7	4640	f	1	\N	\N
12625	PUERTA POTRERO	7	4640	f	1	\N	\N
12626	SAN JOSE DE MIRAFLORES	7	4640	f	1	\N	\N
12627	COLONIA LOS LAPACHOS	7	4606	f	1	\N	\N
12628	TOBA	7	4648	f	1	\N	\N
12629	ALEGRIA	7	4506	f	1	\N	\N
12630	BAJADA ALTA	7	4506	f	1	\N	\N
12631	COLONIA 8 DE SEPTIEMBRE	7	4512	f	1	\N	\N
12632	EL CARDONAL	7	4506	f	1	\N	\N
12633	LA REDUCCION	7	4506	f	1	\N	\N
12634	LOTE MAIZ NEGRO	7	4506	f	1	\N	\N
12635	OCULTO	7	4506	f	1	\N	\N
12636	OJO DE AGUA	7	4506	f	1	\N	\N
12637	SIBERIA	7	4506	f	1	\N	\N
12638	LOS BAYOS	7	4503	f	1	\N	\N
12639	LOTE LA CIENAGA	7	4503	f	1	\N	\N
12640	LOTE LA POSTA	7	4503	f	1	\N	\N
12641	ALTO DEL SALADILLO	7	4500	f	1	\N	\N
12642	LA SANGA	7	4500	f	1	\N	\N
12643	PALO SANTO	7	4522	f	1	\N	\N
12644	SALADILLO LEDESMA	7	4500	f	1	\N	\N
12645	SALADILLO SAN PEDRO	7	4522	f	1	\N	\N
12646	POTRERO	7	4616	f	1	\N	\N
12647	SANTUYOC	7	4616	f	1	\N	\N
12648	AMANCAYOC	7	4513	f	1	\N	\N
12649	TIRAXI CHICO	7	4616	f	1	\N	\N
12650	AMARGURAS	7	4513	f	1	\N	\N
12651	CACHO	7	4513	f	1	\N	\N
12652	CHORRO	7	4513	f	1	\N	\N
12653	LOMA LARGA	7	4513	f	1	\N	\N
12654	NOGAL	7	4513	f	1	\N	\N
12655	NOGALES	7	4513	f	1	\N	\N
12656	NOGALITO	7	4513	f	1	\N	\N
12657	PICACHO	7	4513	f	1	\N	\N
12658	PILCOMAYO	7	4513	f	1	\N	\N
12659	PUEBLO	7	4513	f	1	\N	\N
12660	QUE	7	4513	f	1	\N	\N
12661	SAN ANTONIO	7	4513	f	1	\N	\N
12662	TALAR	7	4513	f	1	\N	\N
12663	ABRA DE PE	7	4650	f	1	\N	\N
12664	EL MONUMENTO	7	4650	f	1	\N	\N
12665	LA CHINACA	7	4561	f	1	\N	\N
12666	LAS BLANCAS	10	4448	f	1	\N	\N
12667	RIO BLANCO	10	4417	f	1	\N	\N
12668	JACIMANA	10	4427	f	1	\N	\N
12669	LA ARCADIA	10	4427	f	1	\N	\N
12670	MONTE VIEJO	10	4427	f	1	\N	\N
12671	SAN ANTONIO	10	4427	f	1	\N	\N
12672	CHACHAPOYAS	10	4400	f	1	\N	\N
12673	CEBADOS	10	4403	f	1	\N	\N
12674	FINCA CAMINO A COLON	10	4403	f	1	\N	\N
12675	FINCA CAMINO VALLISIOS	10	4403	f	1	\N	\N
12676	FINCA COLON	10	4403	f	1	\N	\N
12677	FINCA EL COLEGIO	10	4403	f	1	\N	\N
12678	ISLA DE LA CANDELARIA	10	4403	f	1	\N	\N
12679	KILOMETRO 1156	10	4403	f	1	\N	\N
12680	LA FAMA	10	4403	f	1	\N	\N
12681	OLMOS	10	4403	f	1	\N	\N
12682	PARAJE ZANJON	10	4403	f	1	\N	\N
12683	PIEDEMONTE	10	4403	f	1	\N	\N
12684	RIO ANCHO	10	4403	f	1	\N	\N
12685	RODEOS	10	4403	f	1	\N	\N
12686	SAN MIGUEL	10	4403	f	1	\N	\N
12687	SANTA ELENA	10	4403	f	1	\N	\N
12688	VILLA LOS TARCOS	10	4403	f	1	\N	\N
12689	GUAMACHI	10	4560	f	1	\N	\N
12690	SAN PEDRO	10	4560	f	1	\N	\N
12691	EL ACHERAL	10	4425	f	1	\N	\N
12692	LAS CURTIEMBRES	10	4425	f	1	\N	\N
12693	TRES CRUCES	10	4425	f	1	\N	\N
12694	CHA	10	4633	f	1	\N	\N
12695	SAN ANTONIO	10	4633	f	1	\N	\N
12696	EL TRIGAL	10	4415	f	1	\N	\N
12697	ABRA DEL GALLO	10	4411	f	1	\N	\N
12698	ACAZOQUE	10	4411	f	1	\N	\N
12699	ESTACION CACHI	10	4411	f	1	\N	\N
12700	JUNCAL	10	4411	f	1	\N	\N
12701	PARAJE CERRO NEGRO	10	4411	f	1	\N	\N
12702	PARAJE COBRES	10	4411	f	1	\N	\N
12703	PARAJE CORTADERAS	10	4411	f	1	\N	\N
12704	PARAJE ESQUINA DE GUARDIA	10	4411	f	1	\N	\N
12705	PARAJE LAS CUEVAS	10	4411	f	1	\N	\N
12706	PARAJE MINA CONCORDIA	10	4411	f	1	\N	\N
12707	PARAJE MORRO COLORADO	10	4411	f	1	\N	\N
12708	PARAJE NACIMIENTOS	10	4411	f	1	\N	\N
12709	PARAJE OLACAPATO	10	4413	f	1	\N	\N
12710	PARAJE PASTOS GRANDES	10	4411	f	1	\N	\N
12711	PARAJE PIRCAS	10	4411	f	1	\N	\N
12712	PARAJE PIZCUNO	10	4411	f	1	\N	\N
12713	PARAJE UNCURU	10	4411	f	1	\N	\N
12714	SALAR DE HOMBRE MUERTO	10	4419	f	1	\N	\N
12715	EL MOLLE	10	4530	f	1	\N	\N
12716	POZO DE LA ESQUINA	10	4530	f	1	\N	\N
12717	EL ZAPALLAR	10	4430	f	1	\N	\N
12718	EL CEIBAL	10	4430	f	1	\N	\N
12719	EL SUNCHAL	10	4430	f	1	\N	\N
12720	LA ASUNCION	10	4430	f	1	\N	\N
12721	LA MARAVILLA	10	4430	f	1	\N	\N
12722	SAN PEDRO DE ARANDA	10	4430	f	1	\N	\N
12723	BAJADA BLANCA	10	4193	f	1	\N	\N
12724	CABEZA DE ANTA	10	4193	f	1	\N	\N
12725	CA	10	4193	f	1	\N	\N
12726	CA	10	4193	f	1	\N	\N
12727	CERRO COLORADO	10	4193	f	1	\N	\N
12728	CERRO NEGRO	10	4193	f	1	\N	\N
12729	CHA	10	4193	f	1	\N	\N
12730	COLGADAS	10	4193	f	1	\N	\N
12731	EL CEIBAL	10	4193	f	1	\N	\N
12732	EL OJO	10	4193	f	1	\N	\N
12733	LA CRUZ	10	4193	f	1	\N	\N
12734	LA FIRMEZA	10	4193	f	1	\N	\N
12735	LA PAJITA	10	4193	f	1	\N	\N
12736	LAS CATITAS	10	4193	f	1	\N	\N
12737	LAS SALADAS	10	4193	f	1	\N	\N
12738	LAS TUNILLAS	10	4193	f	1	\N	\N
12739	POZO BLANCO	10	4193	f	1	\N	\N
12740	RECREO	10	4193	f	1	\N	\N
12741	SAN ROQUE	10	4193	f	1	\N	\N
12742	SANTA CATALINA	10	4193	f	1	\N	\N
12743	SURI MICUNA	10	4193	f	1	\N	\N
12744	TALA YACO	10	4193	f	1	\N	\N
12745	VILLA CORTA	10	4193	f	1	\N	\N
12746	VIZCACHERAL	10	4193	f	1	\N	\N
12747	BARBAYASCO	10	4190	f	1	\N	\N
12748	EL MOLINITO	3	4715	f	1	\N	\N
12749	EL REALITO	3	4715	f	1	\N	\N
12750	FALDEO	3	4715	f	1	\N	\N
12751	GALPON	3	4715	f	1	\N	\N
12752	LA AGUITA	3	4715	f	1	\N	\N
12753	LA SALVIA	3	4715	f	1	\N	\N
12754	LAMPASO	3	4715	f	1	\N	\N
12755	LAS BARRAS	3	4715	f	1	\N	\N
12756	AGUA SALADA	3	4740	f	1	\N	\N
12757	ALGARROBAL	3	4740	f	1	\N	\N
12758	ARIMA	3	4740	f	1	\N	\N
12759	AGUADITA	3	4705	f	1	\N	\N
12760	BALSA	3	4705	f	1	\N	\N
12761	CUMBRE DEL LAUDO	3	4705	f	1	\N	\N
12762	GENTILE	3	4705	f	1	\N	\N
12763	ROSARIO DEL SUMALAO	3	4705	f	1	\N	\N
12764	TACAHUASI	3	4705	f	1	\N	\N
12765	TORO MUERTO	3	4705	f	1	\N	\N
12766	VEGA CURUTU	3	4705	f	1	\N	\N
12767	VEGA TAMBERIA	3	4705	f	1	\N	\N
12768	AGUA DEL CAMPO	3	4750	f	1	\N	\N
12769	ANGOSTURA	3	4750	f	1	\N	\N
12770	CASA GRANDE	3	4750	f	1	\N	\N
12771	CHIQUERITO	3	4750	f	1	\N	\N
12772	CHUCOLAY	3	4750	f	1	\N	\N
12773	CORTADERA	3	4750	f	1	\N	\N
12774	CUEVA BLANCA	3	4750	f	1	\N	\N
12775	LA REPRESA	3	4750	f	1	\N	\N
12776	LA TOTORA	3	4750	f	1	\N	\N
12777	LORO HUASI	3	4139	f	1	\N	\N
12778	LUNA AGUADA	3	4750	f	1	\N	\N
12779	OJO DE LA CORTADERA	3	4750	f	1	\N	\N
12780	PALO BLANCO	3	4750	f	1	\N	\N
12781	PAMPA CIENAGA	3	4750	f	1	\N	\N
12782	POTRERITO	3	4750	f	1	\N	\N
12783	PUERTO POTRERO	3	4750	f	1	\N	\N
12784	PUERTO CHIPI	3	4750	f	1	\N	\N
12785	PUERTO DE LA PAMPA	3	4750	f	1	\N	\N
12786	RINCON GRANDE	3	4750	f	1	\N	\N
12787	RUMIMONION	3	4750	f	1	\N	\N
12788	SAN ANTONIO	3	4750	f	1	\N	\N
12789	SAN BUENAVENTURA	3	4750	f	1	\N	\N
12790	SHINCAL	3	4750	f	1	\N	\N
12791	VISCOTE	3	4750	f	1	\N	\N
12792	ZARCITO	3	4750	f	1	\N	\N
12793	ZARZA	3	4750	f	1	\N	\N
12794	CACHUAN	3	4750	f	1	\N	\N
12795	LA BARRANCA LARGA	3	4750	f	1	\N	\N
12796	NACIMIENTO	3	4750	f	1	\N	\N
12797	NACIMIENTOS DE ABAJO	3	4750	f	1	\N	\N
12798	POZUELOS	3	4750	f	1	\N	\N
12799	DURAZNILLO	3	4750	f	1	\N	\N
12800	LAS LATILLAS	3	4750	f	1	\N	\N
12801	SEBILA	3	4750	f	1	\N	\N
12802	PAYABUAYCA	3	4700	f	1	\N	\N
12803	SAUCE	3	4700	f	1	\N	\N
12804	PE	3	4700	f	1	\N	\N
12805	EL SALTO	3	5260	f	1	\N	\N
12806	LAS CORTADERITAS	3	5260	f	1	\N	\N
12807	LOS CAUDILLOS	3	5260	f	1	\N	\N
12808	NAVIGAN	3	5260	f	1	\N	\N
12809	ACHERAL	3	5260	f	1	\N	\N
12810	AGUA ESCONDIDA	3	5260	f	1	\N	\N
12811	BUEN RETIRO	3	5260	f	1	\N	\N
12812	CAMPO BELLO	3	5260	f	1	\N	\N
12813	CAMPO BLANCO	3	5260	f	1	\N	\N
12814	CATITA	3	5260	f	1	\N	\N
12815	JUMEAL	3	5260	f	1	\N	\N
12816	LAGUNITA	3	5260	f	1	\N	\N
12817	LAJA	3	5260	f	1	\N	\N
12818	LAS PUERTAS	3	5260	f	1	\N	\N
12819	LAS ZANJAS	3	5260	f	1	\N	\N
12820	LIEBRE	3	5260	f	1	\N	\N
12821	LOS CHA	3	5260	f	1	\N	\N
12822	MOLLEGASTA	3	5260	f	1	\N	\N
12823	OLMOS	3	5260	f	1	\N	\N
12824	PAMPA POZO	3	5260	f	1	\N	\N
12825	PLUMERO	3	5260	f	1	\N	\N
12826	PTO ESPINAL	3	5260	f	1	\N	\N
12827	PUNTA DEL POZO	3	5260	f	1	\N	\N
12828	SANCHO	3	5260	f	1	\N	\N
12829	TAJAMARES	3	5260	f	1	\N	\N
12830	TINAJERA	3	5260	f	1	\N	\N
12831	VILLA OFELIA	3	5260	f	1	\N	\N
12832	VILLA SOTOMAYOR	3	5260	f	1	\N	\N
12833	PARAJE LOS CHA	3	5260	f	1	\N	\N
12834	BALDE	3	5260	f	1	\N	\N
12835	BUEY MUERTO	3	5260	f	1	\N	\N
12836	CERRO COLORADO	3	5260	f	1	\N	\N
12837	EL RECREO	3	5260	f	1	\N	\N
12838	LA CAMPANA	3	5260	f	1	\N	\N
12839	LA HOYADA	3	5260	f	1	\N	\N
12840	LA LOMA	3	5260	f	1	\N	\N
12841	PALO SECO	3	5260	f	1	\N	\N
12842	SAN ROQUE	3	5260	f	1	\N	\N
12843	YAPES	3	5260	f	1	\N	\N
12844	BARRO NEGRO	3	4718	f	1	\N	\N
12845	BASTIDOR	3	4718	f	1	\N	\N
12846	CHIFLON	3	4718	f	1	\N	\N
12847	POSTA	3	4718	f	1	\N	\N
12848	JOYANGUITO	3	5315	f	1	\N	\N
12849	BUEY MUERTO	3	4139	f	1	\N	\N
12850	CERRO COLORADO	3	4139	f	1	\N	\N
12851	CIENAGA	3	4139	f	1	\N	\N
12852	PUERTO BLANCO	3	4750	f	1	\N	\N
12853	LAS LATILLAS	3	4728	f	1	\N	\N
12854	SEBILA	3	4728	f	1	\N	\N
12855	OLLITA	3	5260	f	1	\N	\N
12856	CIENAGA	3	5260	f	1	\N	\N
12857	DESRUMBE	3	4139	f	1	\N	\N
12858	EL RECREO	3	4139	f	1	\N	\N
12859	LA CAMPANA	3	4139	f	1	\N	\N
12860	LA HOYADA	3	4139	f	1	\N	\N
12861	LA LOMA	3	4139	f	1	\N	\N
12862	PALO SECO	3	4139	f	1	\N	\N
12863	SAN JOSE BANDA	3	4139	f	1	\N	\N
12864	YAPES	3	4139	f	1	\N	\N
12865	CARIDAD	3	4723	f	1	\N	\N
12866	EL RODEITO	3	4723	f	1	\N	\N
12867	EL SAUCECITO	3	4723	f	1	\N	\N
12868	LA VICTORIA	3	4723	f	1	\N	\N
12869	NAIPA	3	4723	f	1	\N	\N
12870	SANTOS LUGARES	3	4723	f	1	\N	\N
12871	AGUA GRANDE	3	5340	f	1	\N	\N
12872	AGUADA	3	5340	f	1	\N	\N
12873	ANCHOCA	3	5340	f	1	\N	\N
12874	APOCANGO	3	5340	f	1	\N	\N
12875	BALUNGASTA	3	5340	f	1	\N	\N
12876	CANTERA ROTA	3	5340	f	1	\N	\N
12877	CASA DE ALTO	3	5340	f	1	\N	\N
12878	CASA GRANDE	3	5340	f	1	\N	\N
12879	CASTA	3	5340	f	1	\N	\N
12880	CERDAS	3	5340	f	1	\N	\N
12881	CHANERO	3	5340	f	1	\N	\N
12882	CHAVERO	3	5340	f	1	\N	\N
12883	ESTANCITO	3	5340	f	1	\N	\N
12884	GUANCHICITO	3	5340	f	1	\N	\N
12885	GUANCHIN	3	5340	f	1	\N	\N
12886	GUINCHO	3	5340	f	1	\N	\N
12887	JUNTA	3	5340	f	1	\N	\N
12888	LA CHILCA	3	5340	f	1	\N	\N
12889	LAS LOSAS	3	5340	f	1	\N	\N
12890	LAS PELADAS	3	5340	f	1	\N	\N
12891	LOMA GRANDE	3	5340	f	1	\N	\N
12892	LOS CHANAMPA	3	5340	f	1	\N	\N
12893	LOS VALVEROS	3	5340	f	1	\N	\N
12894	MATAMBRE	3	5340	f	1	\N	\N
12895	MEDANO	3	5340	f	1	\N	\N
12896	NEGRO MUERTO	3	5340	f	1	\N	\N
12897	OJO DE AGUA	3	5340	f	1	\N	\N
12898	PALACIOS	3	5340	f	1	\N	\N
12899	PAN DE AZUCAR	3	5340	f	1	\N	\N
12900	PANTANOS	3	5340	f	1	\N	\N
12901	PASTOS AMARILLOS	3	5340	f	1	\N	\N
12902	PILLAHUASI	3	5340	f	1	\N	\N
12903	PLANCHADA	3	5340	f	1	\N	\N
12904	POCITOS	3	5340	f	1	\N	\N
12905	QUEBRADA HONDA	3	5340	f	1	\N	\N
12906	QUEMADITA	3	5340	f	1	\N	\N
12907	QUEMADO	3	5340	f	1	\N	\N
12908	QUIQUERO	3	5340	f	1	\N	\N
12909	QUSTO	3	5340	f	1	\N	\N
12910	RIO ABAJO	3	5340	f	1	\N	\N
12911	RIO DE LOS INDIOS	3	5340	f	1	\N	\N
12912	RODEO	3	5340	f	1	\N	\N
12913	SUNCHO	3	5340	f	1	\N	\N
12914	TALA ZAPATA	3	5340	f	1	\N	\N
12915	TALAR	3	5265	f	1	\N	\N
12916	TALITA	3	5340	f	1	\N	\N
12917	TAMBERIA	3	5340	f	1	\N	\N
12918	TAMBU	3	5340	f	1	\N	\N
12919	TOTORA	3	5340	f	1	\N	\N
12920	TROYA	3	5340	f	1	\N	\N
12921	VALLECITO	3	5340	f	1	\N	\N
12922	VEGA	3	5340	f	1	\N	\N
12923	VINQUIS	3	5340	f	1	\N	\N
12924	YACOCHUYO	3	5340	f	1	\N	\N
12925	CHA	3	4707	f	1	\N	\N
12926	ESTANQUE	3	4707	f	1	\N	\N
12927	PAMPA	3	4707	f	1	\N	\N
12928	SEBILA	3	4707	f	1	\N	\N
12929	TALA	3	4707	f	1	\N	\N
12930	TIORCO	3	4707	f	1	\N	\N
12931	ZANJA	3	4707	f	1	\N	\N
12932	CORTADERA	3	5340	f	1	\N	\N
12933	CORRAL VIEJO	3	4139	f	1	\N	\N
12934	LA HIGUERITA	3	5261	f	1	\N	\N
12935	OJO DE AGUA	3	4750	f	1	\N	\N
12936	AGUA NUEVA	8	5600	f	1	\N	\N
12937	AGUA DE LA MULA	8	5600	f	1	\N	\N
12938	CAJON DE MAYO	8	5600	f	1	\N	\N
12939	CENTRAL HIDROELECTRICA 1	8	5600	f	1	\N	\N
12940	CENTRAL HIDROELECTRICA 2	8	5600	f	1	\N	\N
12941	COLONIA LA LLAVE	8	5600	f	1	\N	\N
12942	COLONIA SOITUE	8	5600	f	1	\N	\N
12943	COMISION NAC DE EMERGENCIA	8	5600	f	1	\N	\N
12944	CUESTA DE LOS TERNEROS	8	5600	f	1	\N	\N
12945	EL PICONA	8	5600	f	1	\N	\N
12946	EL PLATEADO	8	5600	f	1	\N	\N
12947	EMBALSE VALLE GRANDE	8	5600	f	1	\N	\N
12948	ESTANCIA EL CAMPAMENTO	8	5600	f	1	\N	\N
12949	ESTANCIA LA SARITA	8	5600	f	1	\N	\N
12950	ESTANCIA LA TRINTRICA	8	5600	f	1	\N	\N
12951	ESTANCIA LOS HUAICOS	8	5600	f	1	\N	\N
12952	ESTANCIA LOS LEONES	8	5600	f	1	\N	\N
12953	ESTANCIA SOFIA RAQUEL	8	5600	f	1	\N	\N
12954	ESTANCIA TIERRAS BLANCAS	8	5600	f	1	\N	\N
12955	LA LLAVE NUEVA	8	5600	f	1	\N	\N
12956	LA MINA DEL PECE	8	5600	f	1	\N	\N
12957	LA PICASA	8	5600	f	1	\N	\N
12958	MINAS EL SOSNEADO	8	5600	f	1	\N	\N
12959	PTA DEL AGUA VIEJA	8	5600	f	1	\N	\N
12960	PUESTA EL CAVADO	8	5600	f	1	\N	\N
12961	PUESTO AGUA DE LA LIEBRE	8	5600	f	1	\N	\N
12962	PUESTO AGUA DEL MEDANO	8	5600	f	1	\N	\N
12963	PUESTO EL JILGUERO	8	5600	f	1	\N	\N
12964	PUESTO LAS PUNTANAS	8	5600	f	1	\N	\N
12965	ALGARROBO DE SORTUE	8	5600	f	1	\N	\N
12966	LA CARUSINA	8	5600	f	1	\N	\N
12967	LA JAULA	8	5600	f	1	\N	\N
12968	LA PICARONA	8	5600	f	1	\N	\N
12969	LA TOSCA	8	5600	f	1	\N	\N
12970	LOS CLAVELES	8	5600	f	1	\N	\N
12971	LOS PATOS	8	5600	f	1	\N	\N
12972	LOS PEJECITOS	8	5600	f	1	\N	\N
12973	LOS REPUNTES	8	5600	f	1	\N	\N
12974	LOS TOLDITOS	8	5600	f	1	\N	\N
12975	CABO DE LAS VIRGENES	23	9400	f	1	\N	\N
12976	CAMUZU AIKE	23	9400	f	1	\N	\N
12977	CANCHA CARRERA	23	9400	f	1	\N	\N
12978	CONDOR	23	9400	f	1	\N	\N
12979	MONTE AYMOND	23	9400	f	1	\N	\N
12980	PUNTA LOYOLA	23	9400	f	1	\N	\N
12981	EL TURBIO	23	9407	f	1	\N	\N
12982	GLENCROSS	23	9407	f	1	\N	\N
12983	BAJO CARACOLES	23	9315	f	1	\N	\N
12984	HOTEL LAS HORQUETAS	23	9315	f	1	\N	\N
12985	TAMEL AIKE	23	9315	f	1	\N	\N
12986	PASO ROBALLO	23	9315	f	1	\N	\N
12987	LA MANCHURIA	23	9311	f	1	\N	\N
12988	YACIMIENTO CERRO VANGUARDIA	23	9310	f	1	\N	\N
12989	CORONEL MARTIN IRIGOYEN	23	9407	f	1	\N	\N
12990	9 DE JULIO	19	3363	f	1	\N	\N
12991	CHACRA LA CASILDA	21	6221	f	1	\N	\N
12992	CHACRA LA MAGDALENA	21	6621	f	1	\N	\N
12993	ESTANCIA LA LUCHA	21	6221	f	1	\N	\N
12994	ESTANCIA LA PAMPEANA	21	6221	f	1	\N	\N
12995	ESTANCIA LA VOLUNTAD	21	6221	f	1	\N	\N
12996	EL GUANACO	21	6380	f	1	\N	\N
12997	EL BOQUERON	21	8200	f	1	\N	\N
12998	PTO LOS AMARILLOS	8	5636	f	1	\N	\N
12999	EX ESCUELA HOGAR NRO 5	21	8200	f	1	\N	\N
13000	CIUDAD OESTE	8	5634	f	1	\N	\N
13001	EL BUEN PASTOR	8	5634	f	1	\N	\N
13002	EL DESVIO	8	5621	f	1	\N	\N
13003	EL VENTARRON	8	5621	f	1	\N	\N
13004	ESTANCIA EL BALDERON	8	5634	f	1	\N	\N
13005	ESTANCIA LA CORTADERA	8	5634	f	1	\N	\N
13006	ESTANCIA LA VARITA	8	5634	f	1	\N	\N
13007	KILOMETRO 84	8	5634	f	1	\N	\N
13008	LA CALDENADA	8	5634	f	1	\N	\N
13009	LA CALIFORNIA	8	5621	f	1	\N	\N
13010	LA CORONA	8	5634	f	1	\N	\N
13011	LA LUNINA	8	5634	f	1	\N	\N
13012	LA SE	8	5634	f	1	\N	\N
13013	LOS AMARILLOS	8	5634	f	1	\N	\N
13014	MEDANOS COLORADOS	8	5636	f	1	\N	\N
13015	VUELTA DEL ZANJON	8	5634	f	1	\N	\N
13016	CAMPO MORENO	16	3734	f	1	\N	\N
13017	COLONIA ABATE	16	3732	f	1	\N	\N
13018	COLONIA BRAVO	16	3732	f	1	\N	\N
13019	COLONIA DRYDALE	16	3734	f	1	\N	\N
13020	COLONIA ECONOMIA	16	3732	f	1	\N	\N
13021	COLONIA EL TRIANGULO	16	3732	f	1	\N	\N
13022	COLONIA LA MARIA LUISA	16	3734	f	1	\N	\N
13023	COLONIA LA TOTA	16	3734	f	1	\N	\N
13024	ADRIAN MATURANO	8	5590	f	1	\N	\N
13025	ALEJANDRO PEREZ	8	5590	f	1	\N	\N
13026	ALFREDO LUCERO	8	5590	f	1	\N	\N
13027	ALTO DE LOS PERROS	8	5590	f	1	\N	\N
13028	ALTO DE LOS SAPOS	8	5590	f	1	\N	\N
13029	COLONIA NECOCHEA SUD	16	3732	f	1	\N	\N
13030	ALVAREZ	8	5590	f	1	\N	\N
13031	ANA DE DONAIRE	8	5590	f	1	\N	\N
13032	ANACLETA VIUDA DE PEREZ	8	5590	f	1	\N	\N
13033	ANDRES PEREZ	8	5590	f	1	\N	\N
13034	ANTONIO SOSA	8	5590	f	1	\N	\N
13035	B ELENA	8	5590	f	1	\N	\N
13036	CHACRAS	5	3432	f	1	\N	\N
13037	COLONIA WELHERS	16	3732	f	1	\N	\N
13038	BAJADA DEL PERRO	8	5590	f	1	\N	\N
13039	BA	8	5598	f	1	\N	\N
13040	LA BANDERITA	21	8200	f	1	\N	\N
13041	BECERRA	8	5590	f	1	\N	\N
13042	BLAS PANELO	8	5590	f	1	\N	\N
13043	BOYEROS	8	5590	f	1	\N	\N
13044	C GONZALES VIDELA	8	5590	f	1	\N	\N
13045	CAMPO EL TORO	8	5590	f	1	\N	\N
13046	EL CUADRADO	16	3734	f	1	\N	\N
13047	CHACRAS DE LIMA	8	5590	f	1	\N	\N
13048	CHAMUSCAO	8	5590	f	1	\N	\N
13049	CHA	8	5590	f	1	\N	\N
13050	CIRILO MAHONA	8	5590	f	1	\N	\N
13051	ARROYO CARABALLO	6	3265	f	1	\N	\N
13052	CLARENTINO ROLDAN	8	5590	f	1	\N	\N
13053	COLONIA EL REGADIO	8	5590	f	1	\N	\N
13054	CORRAL DE CUERO	8	5590	f	1	\N	\N
13055	CRUZ DEL YUGO	8	5590	f	1	\N	\N
13056	EL PALMAR	16	3732	f	1	\N	\N
13057	CRUZ LEDESMA	8	5590	f	1	\N	\N
13058	DALMIRO ZAPATA	8	5590	f	1	\N	\N
13059	DANIEL LUCERO	8	5590	f	1	\N	\N
13060	DANIEL MORGAN	8	5590	f	1	\N	\N
13061	ESTANCIA ACHALA	13	3060	f	1	\N	\N
13062	DIONISIO ORDO	8	5590	f	1	\N	\N
13063	DIONISIO ORTUBIA	8	5590	f	1	\N	\N
13064	DOMINGO GIMENEZ	8	5590	f	1	\N	\N
13065	DOMINGO LARA	8	5590	f	1	\N	\N
13066	DOMINGO OGA	8	5590	f	1	\N	\N
13067	DOMINGO REAL	8	5590	f	1	\N	\N
13068	EL PUMA	16	3734	f	1	\N	\N
13069	DONATO OJEDA	8	5590	f	1	\N	\N
13070	ARROYO CONCEPCION	6	3287	f	1	\N	\N
13071	EL TRIANGULO	13	3060	f	1	\N	\N
13072	DOROTEO ORDO	8	5590	f	1	\N	\N
13073	EL TORO PI	5	3432	f	1	\N	\N
13074	EL SALADILLO	16	3734	f	1	\N	\N
13075	EL TRIANGULO	16	3732	f	1	\N	\N
13076	ESTACION AGRONOMICA	5	3432	f	1	\N	\N
13077	ARROYO GRANDE	6	3203	f	1	\N	\N
13078	KILOMETRO 402	5	3448	f	1	\N	\N
13079	ARROYO PALMAR	6	3218	f	1	\N	\N
13080	LAS GARZAS	5	3432	f	1	\N	\N
13081	ARROYO URQUIZA	6	3280	f	1	\N	\N
13082	LOMAS	5	3432	f	1	\N	\N
13083	LOMAS ESTE	5	3432	f	1	\N	\N
13084	FORTIN TACURU	13	3060	f	1	\N	\N
13085	MACEDO	5	3432	f	1	\N	\N
13086	DULCE	8	5590	f	1	\N	\N
13087	E ROSALES	8	5590	f	1	\N	\N
13088	EL CARANCHITO	8	5590	f	1	\N	\N
13089	EL CAVADO CHICO	8	5590	f	1	\N	\N
13090	EL CERCADO	8	5590	f	1	\N	\N
13091	EL CHALET	8	5590	f	1	\N	\N
13092	EL GONZANO	8	5590	f	1	\N	\N
13093	CALERA	6	3281	f	1	\N	\N
13094	MARTIN	5	3432	f	1	\N	\N
13095	EL GUERRINO	8	5590	f	1	\N	\N
13096	EL JILGUERO	8	5590	f	1	\N	\N
13097	LA ECONOMIA	16	3732	f	1	\N	\N
13098	EL LECHUCITO	8	5590	f	1	\N	\N
13099	EL PERINO	8	5590	f	1	\N	\N
13100	EL REGADIO	8	5590	f	1	\N	\N
13101	EL VAQUERO	8	5590	f	1	\N	\N
13102	EL ZAMPAL	8	5590	f	1	\N	\N
13103	EL ZAPATINO	8	5590	f	1	\N	\N
13104	ELOY FUNES	8	5590	f	1	\N	\N
13105	EMILIO NIETA	8	5590	f	1	\N	\N
13106	EPIFANIO FERNANDEZ	8	5590	f	1	\N	\N
13107	ERNESTO ALCARAZ	8	5590	f	1	\N	\N
13108	ROMERO CUAZU	5	3432	f	1	\N	\N
13109	LAS LEONAS	16	3732	f	1	\N	\N
13110	ESTANCIA LA VIZCACHERA	8	5590	f	1	\N	\N
13111	ESTANCIA LAS VIZCACHERAS	8	5590	f	1	\N	\N
13112	ESTANISLAO ORDO	8	5590	f	1	\N	\N
13113	SAN FERNANDO	5	3432	f	1	\N	\N
13114	LOS QUEBRACHITOS	16	3734	f	1	\N	\N
13115	EUSEBIA VIUDA DE GOMEZ	8	5590	f	1	\N	\N
13116	EVARISTO ACEVEDO	8	5590	f	1	\N	\N
13117	EVARISTO SALAS	8	5590	f	1	\N	\N
13118	FABRICIANO ROJAS	8	5590	f	1	\N	\N
13119	FELIPE GARRO	8	5590	f	1	\N	\N
13120	FLORENCIO MOLINA	8	5590	f	1	\N	\N
13121	LAS ARENAS	13	3060	f	1	\N	\N
13122	FERMIN PEREZ	8	5590	f	1	\N	\N
13123	MINISTRO RAMON GOMEZ	16	3732	f	1	\N	\N
13124	YUQUERI	5	3432	f	1	\N	\N
13125	FLORENCIO ORDO	8	5590	f	1	\N	\N
13126	FRANCISCO MOLINA	8	5590	f	1	\N	\N
13127	FRANCISCO ROJAS	8	5590	f	1	\N	\N
13128	FRUCTUOSO DIAZ	8	5590	f	1	\N	\N
13129	GERMAN MATURANO	8	5590	f	1	\N	\N
13130	GERTRUDIS DE OJEDA	8	5590	f	1	\N	\N
13131	PALMAR CENTRAL	16	3732	f	1	\N	\N
13132	GILBERTO PEREZ	8	5590	f	1	\N	\N
13133	GREGORIO ZAPATA	8	5590	f	1	\N	\N
13134	GUILLERMO DONAIRE	8	5590	f	1	\N	\N
13135	H GARZALA	8	5590	f	1	\N	\N
13136	COLONIA ELISA	6	3265	f	1	\N	\N
13137	HERMENEGILDO DIAZ	8	5590	f	1	\N	\N
13138	PALMAR NORTE	16	3732	f	1	\N	\N
13139	HONORIO ZAPATA	8	5590	f	1	\N	\N
13140	HUAICOS DE RUFINO	8	5590	f	1	\N	\N
13141	HUECOS DE LOS TORDILLOS	8	5590	f	1	\N	\N
13142	IGNACIO VILLEGAS	8	5590	f	1	\N	\N
13143	IRINEO ZAPATA	8	5590	f	1	\N	\N
13144	ISLA RETAMITO	8	5590	f	1	\N	\N
13145	J ORTUBIA	8	5590	f	1	\N	\N
13146	CARRIZAL	5	3432	f	1	\N	\N
13147	JOSE DIAZ	8	5590	f	1	\N	\N
13148	JOSE FERNANDEZ	8	5590	f	1	\N	\N
13149	JOSE LUCERO	8	5590	f	1	\N	\N
13150	JOSE R MOLINA	8	5590	f	1	\N	\N
13151	PAMPA DOROTIER	16	3732	f	1	\N	\N
13152	JOSE SUAREZ	8	5590	f	1	\N	\N
13153	JUAN B DUFAU	8	5590	f	1	\N	\N
13154	JUAN H ORTIZ	8	5590	f	1	\N	\N
13155	JUAN MILLAN	8	5590	f	1	\N	\N
13156	JUAN ZAPATA	8	5590	f	1	\N	\N
13157	COLONIA EMILIO GOUCHON	6	3269	f	1	\N	\N
13158	JULIO COMEGLIO	8	5590	f	1	\N	\N
13159	JUNTA DE LOS RIOS	8	5590	f	1	\N	\N
13160	LA CA	8	5590	f	1	\N	\N
13161	SAN BERNARDO	13	3061	f	1	\N	\N
13162	PUERTA DE LEON	16	3732	f	1	\N	\N
13163	LA CAUTIVA	8	5590	f	1	\N	\N
13164	LA CHAPINA	8	5590	f	1	\N	\N
13165	WELHERS	16	3732	f	1	\N	\N
13166	LA COLA	8	5590	f	1	\N	\N
13167	LA ESQUINA	8	5590	f	1	\N	\N
13168	LA ESTANCIA	8	5590	f	1	\N	\N
13169	SIN PEREZA	13	3060	f	1	\N	\N
13170	LA FORTUNA	8	5590	f	1	\N	\N
13171	LA ISLA	8	5590	f	1	\N	\N
13172	LA LEONA	8	5590	f	1	\N	\N
13173	LADISLAO	8	5590	f	1	\N	\N
13174	LAS CRUCES	8	5590	f	1	\N	\N
13175	LAS ROSAS	8	5590	f	1	\N	\N
13176	LAS VISTAS	8	5590	f	1	\N	\N
13177	LADISLAO CAMPOS	8	5590	f	1	\N	\N
13178	LINO PEREZ	8	5590	f	1	\N	\N
13179	BEDOYA	5	3412	f	1	\N	\N
13180	LISANDRO ESCUDERO	8	5590	f	1	\N	\N
13181	LOS ALTAMIQUES	8	5590	f	1	\N	\N
13182	LOS BURGOS	8	5590	f	1	\N	\N
13183	LOS COLORADOS	8	5590	f	1	\N	\N
13184	COSTA INE	16	3505	f	1	\N	\N
13185	COLONIA	5	3481	f	1	\N	\N
13186	LOS HORCONCITOS	8	5590	f	1	\N	\N
13187	LOS RAMBLONES	8	5590	f	1	\N	\N
13188	LOS ROSETI	8	5590	f	1	\N	\N
13189	LOS TAMARINDOS	8	5590	f	1	\N	\N
13190	ESTANCIA LA CARMENCHA	5	3481	f	1	\N	\N
13191	LOS TORDILLOS	8	5621	f	1	\N	\N
13192	LOS VERDES	8	5590	f	1	\N	\N
13193	LOS VILLEGAS	8	5590	f	1	\N	\N
13194	LUCAS DONAIRE	8	5590	f	1	\N	\N
13195	LUIS MARQUEZ	8	5590	f	1	\N	\N
13196	M ESCUDERO	8	5590	f	1	\N	\N
13197	M QUIROGA	8	5590	f	1	\N	\N
13198	MARAVILLA	8	5590	f	1	\N	\N
13199	MARIA GARCIA	8	5590	f	1	\N	\N
13200	MARIA VIUDA DE DONAIRE	8	5590	f	1	\N	\N
13201	ESTANCIA MBOTA	5	3481	f	1	\N	\N
13202	MARIO OLGUIN	8	5590	f	1	\N	\N
13203	MATIAS GARRO	8	5590	f	1	\N	\N
13204	MAURICIO CALDERON	8	5590	f	1	\N	\N
13205	MEDARDO MIRANDA	8	5590	f	1	\N	\N
13206	MOSMOTA	8	5590	f	1	\N	\N
13207	ESTANCIA SAN ANTONIO	5	3481	f	1	\N	\N
13208	NATALIA DONAIRE	8	5590	f	1	\N	\N
13209	NECTO SOSA	8	5590	f	1	\N	\N
13210	NESTOR AGUILERA	8	5590	f	1	\N	\N
13211	ISLA TACUARA	5	3481	f	1	\N	\N
13212	NICOLAS ORDO	8	5590	f	1	\N	\N
13213	ONOTRE PUEBLA	8	5590	f	1	\N	\N
13214	PASCUAL SOSA	8	5590	f	1	\N	\N
13215	PASO DE LAS CANOAS	8	5590	f	1	\N	\N
13216	PAULINO MATURA	8	5590	f	1	\N	\N
13217	PEDRO CASTELU	8	5590	f	1	\N	\N
13218	PEDRO PABLO PEREZ	8	5590	f	1	\N	\N
13219	LA LOMA	16	3505	f	1	\N	\N
13220	PUENTE VIEJO	8	5590	f	1	\N	\N
13221	PUESTO DE GARRO	8	5590	f	1	\N	\N
13222	PUESTO DE LAS CARRETAS	8	5590	f	1	\N	\N
13223	PUESTO DE LAS TROPAS	8	5590	f	1	\N	\N
13224	PUESTO DE OLGUIN	8	5590	f	1	\N	\N
13225	PUESTO DE OROZCO	8	5590	f	1	\N	\N
13226	PUESTO DE PETRA	8	5590	f	1	\N	\N
13227	PUESTO DE SOSA	8	5590	f	1	\N	\N
13228	MBARIGUI	5	3481	f	1	\N	\N
13229	PUESTO DEL CHA	8	5590	f	1	\N	\N
13230	PUESTO EL RETAMITO	8	5590	f	1	\N	\N
13231	PUESTO NUERAS	8	5590	f	1	\N	\N
13232	PUNTA DE RIELES	16	3505	f	1	\N	\N
13233	PUESTO ZAMPAL	8	5590	f	1	\N	\N
13234	PALMAR ARERUNGUA	5	3481	f	1	\N	\N
13235	PUNTOS DE AGUA	8	5590	f	1	\N	\N
13236	R BEBEDERA	8	5590	f	1	\N	\N
13237	RAMBLON DE LA PAMPA	8	5590	f	1	\N	\N
13238	RAMBLON GRANDE	8	5590	f	1	\N	\N
13239	PIRAYU	5	3481	f	1	\N	\N
13240	RAMON DONAIRE	8	5590	f	1	\N	\N
13241	RAMON GIMENEZ	8	5590	f	1	\N	\N
13242	PUESTO DE ISLA	5	3487	f	1	\N	\N
13243	REGINO OJEDA	8	5590	f	1	\N	\N
13244	RETAMO PARTIDO	8	5590	f	1	\N	\N
13245	ROSARIO GATICA	8	5590	f	1	\N	\N
13246	RINCON	5	3481	f	1	\N	\N
13247	PUNTA RIELES	16	3505	f	1	\N	\N
13248	RUFINO GOMEZ	8	5590	f	1	\N	\N
13249	RUIZ CUE	5	3481	f	1	\N	\N
13250	COLONIA SAN ERNESTO	6	3254	f	1	\N	\N
13251	S CORTIS	8	5590	f	1	\N	\N
13252	SAN ANTONIO	8	5590	f	1	\N	\N
13253	SAN PEDRO	8	5590	f	1	\N	\N
13254	SAN MIGUEL	16	3505	f	1	\N	\N
13255	TORO I	5	3481	f	1	\N	\N
13256	SANTIAGO ROMERO	8	5590	f	1	\N	\N
13257	SATURNINO ROMERO	8	5590	f	1	\N	\N
13258	SIXTO LEDESMA	8	5590	f	1	\N	\N
13259	LAS LIEBRES	13	2520	f	1	\N	\N
13260	SERVILIANO OJEDA	8	5590	f	1	\N	\N
13261	COLONIA GUALTIERI	16	3534	f	1	\N	\N
13262	BA	5	3400	f	1	\N	\N
13263	TEODORO GARRO	8	5590	f	1	\N	\N
13264	BA	5	3400	f	1	\N	\N
13265	TEODORO VILLARUEL	8	5590	f	1	\N	\N
13266	CA	5	3401	f	1	\N	\N
13267	TEOFILA ACEVEDO	8	5590	f	1	\N	\N
13268	AREQUITO	13	2183	f	1	\N	\N
13269	COLONIA VAZQUEZ	6	3267	f	1	\N	\N
13270	TEOFILO RUBEN	8	5590	f	1	\N	\N
13271	TEOFILO ZAPATA	8	5590	f	1	\N	\N
13272	CARABAJAL ESTE	5	3416	f	1	\N	\N
13273	LAS LOMITAS	16	3534	f	1	\N	\N
13274	COLONIA ARROCERA	5	3416	f	1	\N	\N
13275	TILA	8	5590	f	1	\N	\N
13276	LOTE 11	16	3534	f	1	\N	\N
13277	TILIO ALCARAZ	8	5590	f	1	\N	\N
13278	COLONIA NUEVA VALENCIA	5	3416	f	1	\N	\N
13279	TOMAS MERCADO	8	5590	f	1	\N	\N
13280	TRAVESIA	8	5590	f	1	\N	\N
13281	LOTE 14	16	3534	f	1	\N	\N
13282	TRINO ROSALESO	8	5590	f	1	\N	\N
13283	VICENTE MU	8	5590	f	1	\N	\N
13284	LOTE 23	16	3534	f	1	\N	\N
13285	VICENTE PELETAY	8	5590	f	1	\N	\N
13286	VIUDA DE OROZCO	8	5590	f	1	\N	\N
13287	ZANON CANAL	8	5590	f	1	\N	\N
13288	DOCTOR FELIX MARIA GOMEZ	5	3400	f	1	\N	\N
13289	LOTE 3	16	3534	f	1	\N	\N
13290	GARRIDO CUE	5	3416	f	1	\N	\N
13291	ESTABLECIMIENTO LA CALERA	6	3287	f	1	\N	\N
13292	LOTE 42	16	3534	f	1	\N	\N
13293	KILOMETRO 13	5	3401	f	1	\N	\N
13294	KILOMETRO 512	5	3416	f	1	\N	\N
13295	KILOMETRO 516	5	3416	f	1	\N	\N
13296	PAMPA BANDERA	16	3534	f	1	\N	\N
13297	LAGUNA PAIVA	5	3401	f	1	\N	\N
13298	LAGUNA SOTO	5	3401	f	1	\N	\N
13299	LOMAS SAN CAYETANO	5	3401	f	1	\N	\N
13300	MATADERO SANTA CATALINA	5	3416	f	1	\N	\N
13301	CURVA DE NOVOA	16	3722	f	1	\N	\N
13302	DOS BOLICHES	16	3722	f	1	\N	\N
13303	PALMERA	5	3401	f	1	\N	\N
13304	2 DE MAYO	16	3722	f	1	\N	\N
13305	PARQUE SAN MARTIN	5	3400	f	1	\N	\N
13306	PASO LOVERA	5	3401	f	1	\N	\N
13307	PASO PESOA	5	3401	f	1	\N	\N
13308	RINCON DEL SOMBRERO	5	3416	f	1	\N	\N
13309	VILLA EL DORADO	5	3400	f	1	\N	\N
13310	VILLA JUAN DE VERA	5	3400	f	1	\N	\N
13311	VILLA SOLARI	5	3401	f	1	\N	\N
13312	PAMPIN	5	3401	f	1	\N	\N
13313	ESTABLECIMIENTO LOS MONIGOTES	6	3287	f	1	\N	\N
13314	AURELIA NORTE	13	2318	f	1	\N	\N
13315	KILOMETRO 25	6	3177	f	1	\N	\N
13316	EL ESTERO	16	3722	f	1	\N	\N
13317	KILOMETRO 114	6	3280	f	1	\N	\N
13318	AURELIA SUD	13	2318	f	1	\N	\N
13319	EL RECOVECO	16	3722	f	1	\N	\N
13320	KILOMETRO 305	6	3265	f	1	\N	\N
13321	EL RECOVO	16	3722	f	1	\N	\N
13322	KILOMETRO 310	6	3280	f	1	\N	\N
13323	KILOMETRO 311	6	3269	f	1	\N	\N
13324	LAS CUCHILLAS	16	3722	f	1	\N	\N
13325	KILOMETRO 322	6	3280	f	1	\N	\N
13326	LAS PIEDRITAS	16	3722	f	1	\N	\N
13327	KILOMETRO 324	6	3280	f	1	\N	\N
13328	KILOMETRO 336	6	3280	f	1	\N	\N
13329	PAMPA BRUGNOLI	16	3722	f	1	\N	\N
13330	KILOMETRO 337	6	3269	f	1	\N	\N
13331	PAMPA DEL CIELO	16	3722	f	1	\N	\N
13332	KILOMETRO 344	6	3269	f	1	\N	\N
13333	KILOMETRO 353	6	3218	f	1	\N	\N
13334	KILOMETRO 45	6	3287	f	1	\N	\N
13335	KILOMETRO 49	6	3280	f	1	\N	\N
13336	PAMPA HERMOSA	16	3722	f	1	\N	\N
13337	KILOMETRO 50	6	3287	f	1	\N	\N
13338	PAMPA MITRE	16	3722	f	1	\N	\N
13339	KILOMETRO 56	6	3285	f	1	\N	\N
13340	PAMPA VILLORDO	16	3722	f	1	\N	\N
13341	KILOMETRO 86	6	3285	f	1	\N	\N
13342	PAMPA ZANATA	16	3722	f	1	\N	\N
13343	KILOMETRO 88	6	3280	f	1	\N	\N
13344	KILOMETRO 89	6	3285	f	1	\N	\N
13345	PAMPINI	16	3722	f	1	\N	\N
13346	KILOMETRO 99	6	3283	f	1	\N	\N
13347	PUEBLO PUCA	16	3722	f	1	\N	\N
13348	KILOMETRO 1183	16	3714	f	1	\N	\N
13349	ALTO TRES COMPADRES	8	5537	f	1	\N	\N
13350	ALTO DE LAS ARA	8	5519	f	1	\N	\N
13351	CAPILLA DEL COVADITO	8	5533	f	1	\N	\N
13352	CAPILLA SAN JOSE	8	5533	f	1	\N	\N
13353	COLONIA ESTRELLA	8	5533	f	1	\N	\N
13354	COLONIA SAN FRANCISCO	8	5533	f	1	\N	\N
13355	ARA	5	3423	f	1	\N	\N
13356	DON MARTIN	8	5537	f	1	\N	\N
13357	EL 15	8	5533	f	1	\N	\N
13358	BATARA	5	3423	f	1	\N	\N
13359	CAIMAN	5	3423	f	1	\N	\N
13360	EL BALSADERO	8	5533	f	1	\N	\N
13361	COLONIA CABRAL	16	3518	f	1	\N	\N
13362	EL CALVADITO	8	5533	f	1	\N	\N
13363	EL CAVADITO	8	5537	f	1	\N	\N
13364	CAPILLA CUE	5	3423	f	1	\N	\N
13365	EL CHILCAL	8	5533	f	1	\N	\N
13366	EL COLON	8	5535	f	1	\N	\N
13367	EL 14	16	3518	f	1	\N	\N
13368	EL PASCAL	8	5533	f	1	\N	\N
13369	COLONIA JACOBO FINH	5	3423	f	1	\N	\N
13370	EL SALADO	8	5563	f	1	\N	\N
13371	EL TAPON	8	5533	f	1	\N	\N
13372	EL BAYO	13	2300	f	1	\N	\N
13373	FORZUDO	8	5537	f	1	\N	\N
13374	GUADAL DE LOS PEREZ	8	5533	f	1	\N	\N
13375	LA ESPERANZA	8	5533	f	1	\N	\N
13376	LA EXCAVACION	8	5537	f	1	\N	\N
13377	LA FORTUNA	8	5533	f	1	\N	\N
13378	LA HOLANDA	8	5533	f	1	\N	\N
13379	LA TOMA	8	5563	f	1	\N	\N
13380	ESTACION MARIA JUANA	13	2445	f	1	\N	\N
13381	LAGUNA DE GUANACACHE	8	5535	f	1	\N	\N
13382	LAS CRUCES	8	5537	f	1	\N	\N
13383	EL PALMAR	16	3518	f	1	\N	\N
13384	LAS GATEADAS	8	5533	f	1	\N	\N
13385	LAS VIOLETAS	8	5533	f	1	\N	\N
13386	LOS ALGODONES	8	5537	f	1	\N	\N
13387	LOS YAULLINES	8	5533	f	1	\N	\N
13388	MARIA LUISA	8	5563	f	1	\N	\N
13389	FASSI	13	2300	f	1	\N	\N
13390	LA ESPERANZA	16	3518	f	1	\N	\N
13391	PAMPA DEL SALADO	8	5535	f	1	\N	\N
13392	PASO DEL CISNE	8	5533	f	1	\N	\N
13393	PUERTO HORTENSA	8	5533	f	1	\N	\N
13394	PUESTO ALGARROBO GRANDE	8	5533	f	1	\N	\N
13395	PUESTO EL PICHON	8	5533	f	1	\N	\N
13396	HUGENTOBLER	13	2317	f	1	\N	\N
13397	PUESTO LA HORTENSIA	8	5537	f	1	\N	\N
13398	PUESTO RANCHO DE LA PAMPA	8	5582	f	1	\N	\N
13399	RAMBLON DE LOS CHILENOS	8	5533	f	1	\N	\N
13400	SAN PEDRO	8	5537	f	1	\N	\N
13401	AGUA BOTADA	8	5613	f	1	\N	\N
13402	AGUA DE CABRERA	8	5613	f	1	\N	\N
13403	AGUA DEL CHANCHO	8	5613	f	1	\N	\N
13404	AGUADA PENEPE	8	5613	f	1	\N	\N
13405	AGUADA PEREZ	8	5613	f	1	\N	\N
13406	AGUADA PUESTO LA TOTORA	8	5611	f	1	\N	\N
13407	LOTE 15 ESCUELA 268	16	3522	f	1	\N	\N
13408	COLONIA TATACUA	5	3423	f	1	\N	\N
13409	BAJO DEL PELUDO	8	5613	f	1	\N	\N
13410	BARREAL COLORADO	8	5613	f	1	\N	\N
13411	LOTE 16 ESCUELA 204	16	3522	f	1	\N	\N
13412	BARREAL DE LA MESILLA	8	5613	f	1	\N	\N
13413	BARRIALES LOS RANCHOS	8	5613	f	1	\N	\N
13414	BOLICHE	8	5613	f	1	\N	\N
13415	LOTE 92 LA RINCONADA	16	3524	f	1	\N	\N
13416	BOLICHE LOS BARREALES	8	5611	f	1	\N	\N
13417	BUTA BILLON	8	5613	f	1	\N	\N
13418	EL YUQUERI	5	3423	f	1	\N	\N
13419	PINDO	16	3518	f	1	\N	\N
13420	ESTANCIA SAN ROBERTO	5	3423	f	1	\N	\N
13421	ESTANCIA SANTA MARIA	5	3423	f	1	\N	\N
13422	IGUATE PORA	5	3423	f	1	\N	\N
13423	LA ANGELITA	5	3423	f	1	\N	\N
13424	LA AURORA	5	3423	f	1	\N	\N
13425	LA PEPITA	5	3423	f	1	\N	\N
13426	LOS ANGELES	5	3423	f	1	\N	\N
13427	PUEBLO TERRAGNI	13	2300	f	1	\N	\N
13428	LUJAMBIO	5	3423	f	1	\N	\N
13429	MONTEVIDEO	5	3423	f	1	\N	\N
13430	NUEVO PORVENIR	5	3423	f	1	\N	\N
13431	PALMAR	5	3423	f	1	\N	\N
13432	PARAJE FLORIDA	5	3423	f	1	\N	\N
13433	PASO IRIBU CUA	5	3423	f	1	\N	\N
13434	TERMAS DEL CERRITO	16	3518	f	1	\N	\N
13435	PINDO	5	3421	f	1	\N	\N
13436	PORVENIR	5	3423	f	1	\N	\N
13437	SIERRA PEREYRA	13	2300	f	1	\N	\N
13438	SAN AGUSTIN	5	3423	f	1	\N	\N
13439	SAN FRANCISCO	5	3423	f	1	\N	\N
13440	YATAY	16	3518	f	1	\N	\N
13441	SAN JOSE	5	3423	f	1	\N	\N
13442	SAN JUAN	5	3423	f	1	\N	\N
13443	TRES COLONIAS	13	2300	f	1	\N	\N
13444	SAN NICANOR	5	3423	f	1	\N	\N
13445	SAN NICOLAS	5	3421	f	1	\N	\N
13446	SANTA MARIA	5	3423	f	1	\N	\N
13447	9 DE JULIO	16	3714	f	1	\N	\N
13448	SANTA RITA	5	3423	f	1	\N	\N
13449	SAUCE	5	3423	f	1	\N	\N
13450	CASTELLIN	16	3714	f	1	\N	\N
13451	TAJIBO	5	3423	f	1	\N	\N
13452	COLOMBIA	16	3714	f	1	\N	\N
13453	EL CA	16	3714	f	1	\N	\N
13454	EL GUANACO	16	3714	f	1	\N	\N
13455	LA SUIZA	6	3280	f	1	\N	\N
13456	EL INDIO	16	3714	f	1	\N	\N
13457	LA S DIEZ CASAS	6	3269	f	1	\N	\N
13458	EL PARAISO	16	3714	f	1	\N	\N
13459	EL VALLA	16	3714	f	1	\N	\N
13460	LA AGUADA	16	3714	f	1	\N	\N
13461	PARQUE NACIONAL EL PALMAR	6	3280	f	1	\N	\N
13462	ARROYO CASTILLO	5	3460	f	1	\N	\N
13463	CABEZA DE VACA	8	5613	f	1	\N	\N
13464	CAMPAMENTO CARAPACHO	8	5611	f	1	\N	\N
13465	CAMPO EL ALAMO	8	5613	f	1	\N	\N
13466	CANCHA DE ESQUI	8	5613	f	1	\N	\N
13467	AGUAS NEGRAS	18	3634	f	1	\N	\N
13468	CHACHAO	8	5613	f	1	\N	\N
13469	CHACHARALEN	8	5611	f	1	\N	\N
13470	EL ALAMO	8	5613	f	1	\N	\N
13471	EL CAJON	8	5613	f	1	\N	\N
13472	EL CIENAGO	8	5611	f	1	\N	\N
13473	EL DURAZNO	8	5611	f	1	\N	\N
13474	EL INFIERNILLO	8	5509	f	1	\N	\N
13475	EL PAYEN	8	5613	f	1	\N	\N
13476	EL PUESTITO	8	5613	f	1	\N	\N
13477	EL VATRO	8	5613	f	1	\N	\N
13478	EL ZAMPAL	8	5613	f	1	\N	\N
13479	GUAYQUERIA COLORADA	8	5613	f	1	\N	\N
13480	PUENTE DE GUALEGUAYCHU	6	3265	f	1	\N	\N
13481	HOTEL TERMAS DEL AZUFRE	8	5613	f	1	\N	\N
13482	HOTEL TERMAS EL SOSNEADO	8	5613	f	1	\N	\N
13483	JAGUEL AMARILLO	8	5611	f	1	\N	\N
13484	JAGUEL DE LAS CHILCAS	8	5509	f	1	\N	\N
13485	PUERTO ALMIRON	6	3281	f	1	\N	\N
13486	JAGUEL DE ROSAS	8	5611	f	1	\N	\N
13487	JAGUEL DEL CATALAN	8	5611	f	1	\N	\N
13488	JAGUEL DEL GAUCHO	8	5613	f	1	\N	\N
13489	PUERTO COLORADO	6	3280	f	1	\N	\N
13490	JAGUEL DEL GOBIERNO	8	5613	f	1	\N	\N
13491	JAGUEL	8	5611	f	1	\N	\N
13492	JUNTA DE LA VAINA	8	5613	f	1	\N	\N
13493	LA BANDERA	8	5613	f	1	\N	\N
13494	LA BARDA CORTADA	8	5613	f	1	\N	\N
13495	LA CORTADERA	8	5613	f	1	\N	\N
13496	LA ESTRECHURA	8	5613	f	1	\N	\N
13497	LA JUNTA	8	5613	f	1	\N	\N
13498	LA NEGRITA	8	5613	f	1	\N	\N
13499	LA SALINILLA	8	5613	f	1	\N	\N
13500	LA YESERA	8	5613	f	1	\N	\N
13501	LAGUNA NEGRA	8	5613	f	1	\N	\N
13502	LAGUNA SALADA	8	5613	f	1	\N	\N
13503	LAS LOICAS	8	5613	f	1	\N	\N
13504	LAS YEGUAS	8	5613	f	1	\N	\N
13505	LLANO BLANCO	8	5611	f	1	\N	\N
13506	LOMA EXTENDIDA	8	5613	f	1	\N	\N
13507	LOMAS ALTAS	8	5613	f	1	\N	\N
13508	LOMAS CHICAS	8	5613	f	1	\N	\N
13509	LONCO VACAS	8	5613	f	1	\N	\N
13510	LOS BARRIALES	8	5613	f	1	\N	\N
13511	LOS CARRIZALES	8	5613	f	1	\N	\N
13512	LOS COLADOS	8	5613	f	1	\N	\N
13513	LOS POZOS	8	5613	f	1	\N	\N
13514	LOS RAMBLONES	8	5611	f	1	\N	\N
13515	MALAL DEL MEDIO	8	5611	f	1	\N	\N
13516	MALLIN QUEMADO	8	5613	f	1	\N	\N
13517	MATANCILLA	8	5613	f	1	\N	\N
13518	MATONCILLA	8	5611	f	1	\N	\N
13519	MECHANQUIL	8	5613	f	1	\N	\N
13520	MINA ARGENTINA	8	5613	f	1	\N	\N
13521	MINA ETHEL	8	5613	f	1	\N	\N
13522	SANTA ROSA	6	3252	f	1	\N	\N
13523	MINA HUEMUL	8	5613	f	1	\N	\N
13524	MINA SANTA CRUZ	8	5613	f	1	\N	\N
13525	MOLINO	8	5613	f	1	\N	\N
13526	NIRE CO	8	5611	f	1	\N	\N
13527	SEXTO DISTRITO COLON	6	3287	f	1	\N	\N
13528	P PLANCHON	8	5613	f	1	\N	\N
13529	PATA MORA	8	5613	f	1	\N	\N
13530	PAYUN	8	5613	f	1	\N	\N
13531	PO DEL HUANACO	8	5613	f	1	\N	\N
13532	PO MALLAN	8	5613	f	1	\N	\N
13533	PO PEHUENCHE	8	5613	f	1	\N	\N
13534	PORTEZUELO CHOIQUE	8	5613	f	1	\N	\N
13535	ARROYO EL MOCHO	6	3212	f	1	\N	\N
13536	ARROYO HONDO	6	3216	f	1	\N	\N
13537	ARROYO LA VIRGEN	6	3212	f	1	\N	\N
13538	ARROYO MOREIRA	6	3181	f	1	\N	\N
13539	ALTO ALEGRE	18	3634	f	1	\N	\N
13540	PUESTO AGUA AMARGA	8	5613	f	1	\N	\N
13541	PUESTO ATAMISQUI	8	5613	f	1	\N	\N
13542	PUESTO GENDARMERIA NACIONAL PO	8	5613	f	1	\N	\N
13543	PUESTO LA VENTANA	8	5613	f	1	\N	\N
13544	PUESTO LORETO	8	5621	f	1	\N	\N
13545	PUESTO RINCON ESCALONA	8	5611	f	1	\N	\N
13546	QUIRCACO	8	5613	f	1	\N	\N
13547	RINCON CHICO	8	5613	f	1	\N	\N
13548	CAMPO DOMINGUEZ	6	3212	f	1	\N	\N
13549	RINCON DE LA RAMADA CHATO	8	5613	f	1	\N	\N
13550	RINCON ESCONDIDO	8	5613	f	1	\N	\N
13551	LA ARGENTINA	16	3714	f	1	\N	\N
13552	BAJO VERDE	18	3634	f	1	\N	\N
13553	TOSCAL DEL TORO	8	5613	f	1	\N	\N
13554	CARPINCHORIS	6	3183	f	1	\N	\N
13555	V N DE COCHIQUITA	8	5613	f	1	\N	\N
13556	VEGA FERRAINA	8	5549	f	1	\N	\N
13557	ARAGANITA	8	5569	f	1	\N	\N
13558	LA CHINA	16	3714	f	1	\N	\N
13559	BAJADA DE LA SALADA	8	5569	f	1	\N	\N
13560	BAJADA DE LOS GAUCHOS	8	5569	f	1	\N	\N
13561	BAJADA DE LOS PAPAGAYOS	8	5569	f	1	\N	\N
13562	BAJADA DE YAUCHA	8	5569	f	1	\N	\N
13563	BAJADA DEL AGUA ESCONDIDA	8	5569	f	1	\N	\N
13564	BAJADA DEL FUERTE	8	5569	f	1	\N	\N
13565	LA ILUSION	16	3714	f	1	\N	\N
13566	BA	8	5569	f	1	\N	\N
13567	BA	8	5569	f	1	\N	\N
13568	COPACABANA	13	2919	f	1	\N	\N
13569	BORDO AMARILLO DE LA CRUZ PIED	8	5569	f	1	\N	\N
13570	BORDO EL ALGARROBO	8	5569	f	1	\N	\N
13571	LA PALOMA	16	3714	f	1	\N	\N
13572	BORDO LECHUZO	8	5569	f	1	\N	\N
13573	BORDOS DEL PLUMERILLO	8	5569	f	1	\N	\N
13574	CAMP VIZCACHERAS YPF	8	5569	f	1	\N	\N
13575	CASAS VIEJAS	8	5569	f	1	\N	\N
13576	LA PINTA	16	3714	f	1	\N	\N
13577	CERRITO MORO	8	5569	f	1	\N	\N
13578	CIENAGA DEL ALTO	8	5569	f	1	\N	\N
13579	CAMPO EL SURI	18	3634	f	1	\N	\N
13580	CASILLAS	5	3460	f	1	\N	\N
13581	LA PROVIDENCIA	16	3714	f	1	\N	\N
13582	COLONIA JORGE FINK	6	3181	f	1	\N	\N
13583	CAPIRARI	5	3465	f	1	\N	\N
13584	CERRO ALTO DE LAS PE	8	5569	f	1	\N	\N
13585	CERRO LOS BAJOS	8	5569	f	1	\N	\N
13586	LA SARA	16	3714	f	1	\N	\N
13587	CERRO PIEDRA COLORADA	8	5569	f	1	\N	\N
13588	CERRO AGUA NEGRA	8	5569	f	1	\N	\N
13589	CERRO ALVARADO CENTRO	8	5569	f	1	\N	\N
13590	CHAQUITO	5	3465	f	1	\N	\N
13591	CERRO ARROYO HONDO	8	5569	f	1	\N	\N
13592	CERRO BALEADO	8	5569	f	1	\N	\N
13593	LA TRANQUILIDAD	16	3714	f	1	\N	\N
13594	CERRO BARBARAN O TRES PICOS	8	5569	f	1	\N	\N
13595	EL 	5	3460	f	1	\N	\N
13596	CERRO CHATO	8	5569	f	1	\N	\N
13597	LAS CARPAS	16	3714	f	1	\N	\N
13598	CERRO COLORADO DE LAS LAGUNILL	8	5569	f	1	\N	\N
13599	LAS DELICIAS	16	3714	f	1	\N	\N
13600	CERRO COLORADO	8	5569	f	1	\N	\N
13601	LAS FLORES	16	3714	f	1	\N	\N
13602	CERRO DE LA BANDEROLA	8	5569	f	1	\N	\N
13603	CERRO DE LOS LEONES	8	5569	f	1	\N	\N
13604	COLONIA LOS SAUCES	6	3200	f	1	\N	\N
13605	CERRO DEL POZO	8	5569	f	1	\N	\N
13606	CERRO DEL ZORRO	8	5569	f	1	\N	\N
13607	CERRO DIVISADERO DE LA CIENEGU	8	5569	f	1	\N	\N
13608	LOS MAGOS	16	3714	f	1	\N	\N
13609	CERRO FIERO	8	5569	f	1	\N	\N
13610	CERRO GASPAR	8	5569	f	1	\N	\N
13611	CERRO GUADALOSO	8	5569	f	1	\N	\N
13612	CERRO LA INVERNADA	8	5569	f	1	\N	\N
13613	LOS TIGRES	16	3714	f	1	\N	\N
13614	CERRO LAS PIEDRAS	8	5569	f	1	\N	\N
13615	CERRO LOS BARROS	8	5569	f	1	\N	\N
13616	ESTANCIA EL CHA	5	3460	f	1	\N	\N
13617	CERRO NEGROS DE LAS MESILLAS	8	5569	f	1	\N	\N
13618	CERRO PLOMO	8	5569	f	1	\N	\N
13619	LOS TOBAS	16	3714	f	1	\N	\N
13620	CERRO POTRERILLOS	8	5569	f	1	\N	\N
13621	COLONIA ALAZANES	8	5569	f	1	\N	\N
13622	COLONIA ASPERA	8	5569	f	1	\N	\N
13623	COLONIA CHALET	8	5569	f	1	\N	\N
13624	COLONIA COLINA	8	5569	f	1	\N	\N
13625	LOTE 33	16	3714	f	1	\N	\N
13626	COLONIA CURNI	8	5569	f	1	\N	\N
13627	COLONIA DE LOS GUANAQUEROS	8	5569	f	1	\N	\N
13628	COLONIA DEL LEON	8	5569	f	1	\N	\N
13629	ESTANCIA LOS PARAISOS	5	3460	f	1	\N	\N
13630	MADRE DE DIOS	16	3714	f	1	\N	\N
13631	ESTANCIA SAN JULIO	5	3460	f	1	\N	\N
13632	COLONIA DIVISADERO DEL CARDAL	8	5569	f	1	\N	\N
13633	COLONIA DIVISADERO NEGRO	8	5569	f	1	\N	\N
13634	NUEVA YORK	16	3714	f	1	\N	\N
13635	COLONIA DURAZNO	8	5569	f	1	\N	\N
13636	GUAYCURU	5	3465	f	1	\N	\N
13637	COLONIA SANTA ROSA	18	3634	f	1	\N	\N
13638	COLONIA EL CAMPANARIO	8	5569	f	1	\N	\N
13639	COLONIA GUADAL	8	5569	f	1	\N	\N
13640	LA CA	5	3460	f	1	\N	\N
13641	COLONIA GUANACO	8	5569	f	1	\N	\N
13642	COLONIA LOLA	8	5569	f	1	\N	\N
13643	COLONIA LOS HUEVOS	8	5569	f	1	\N	\N
13644	COLONIA MIRADOR	8	5569	f	1	\N	\N
13645	COLONIA MURALLA	8	5569	f	1	\N	\N
13646	PALO BLANCO	16	3714	f	1	\N	\N
13647	LA CAUTIVA	5	3460	f	1	\N	\N
13648	COLONIA NACIONAL DE LOS INDIOS	8	5569	f	1	\N	\N
13649	COLONIA NEGRO	8	5569	f	1	\N	\N
13650	COLONIA OSAMENTA	8	5569	f	1	\N	\N
13651	LA FLOR	5	3461	f	1	\N	\N
13652	COLONIA PAPAL	8	5569	f	1	\N	\N
13653	PAMPA BOLSA	16	3714	f	1	\N	\N
13654	COLONIA PEDERNALES	8	5569	f	1	\N	\N
13655	COLONIA PENCAL	8	5569	f	1	\N	\N
13656	LA FLORENTINA	5	3461	f	1	\N	\N
13657	COLONIA PICO COLORADO	8	5569	f	1	\N	\N
13658	COLONIA SAN AGUSTIN	8	5569	f	1	\N	\N
13659	LA FORTUNA	5	3461	f	1	\N	\N
13660	COLONIA TORRECILLAS	8	5569	f	1	\N	\N
13661	PAMPA CABURE	16	3714	f	1	\N	\N
13662	LA LEONTINA	5	3466	f	1	\N	\N
13663	ACHAVAL RODRIGUEZ	13	2344	f	1	\N	\N
13664	COLONIA TORRECITO	8	5569	f	1	\N	\N
13665	LABORY	5	3460	f	1	\N	\N
13666	COLONIA TRES ALTITOS	8	5569	f	1	\N	\N
13667	PAMPA EL FOSFORITO	16	3714	f	1	\N	\N
13668	CONTROL YPF	8	5569	f	1	\N	\N
13669	LAS LOMAS	5	3461	f	1	\N	\N
13670	EL ACHERAL	18	3634	f	1	\N	\N
13671	CRUZ DE PIEDRA PTO GENDARMERIA	8	5569	f	1	\N	\N
13672	DIVISADERO COLORADO	8	5569	f	1	\N	\N
13673	EL CEPILLO	8	5569	f	1	\N	\N
13674	LAS VIOLETAS	5	3466	f	1	\N	\N
13675	EL GUADAL DE CAMPOS	8	5569	f	1	\N	\N
13676	EL LECHUCITO	8	5569	f	1	\N	\N
13677	PAMPA EL MANGRULLO	16	3714	f	1	\N	\N
13678	EL PARRAL	8	5569	f	1	\N	\N
13679	LOS TRES AMIGOS	5	3461	f	1	\N	\N
13680	EL PUMA	8	5569	f	1	\N	\N
13681	MARIA	5	3461	f	1	\N	\N
13682	EL RINCON	8	5569	f	1	\N	\N
13683	ESTANCIA AGUANDA	8	5569	f	1	\N	\N
13684	ESTANCIA ARROYO HONDO	8	5569	f	1	\N	\N
13685	PAMPA EL MOLLAR	16	3714	f	1	\N	\N
13686	EL AIBALITO	18	3634	f	1	\N	\N
13687	ESTANCIA CASAS VIEJAS	8	5569	f	1	\N	\N
13688	ESTANCIA LA PUMA	8	5569	f	1	\N	\N
13689	PAMPA PELADO	16	3714	f	1	\N	\N
13690	ESTANCIA VILUCO	8	5569	f	1	\N	\N
13691	ESTANCIA YAUCHA	8	5569	f	1	\N	\N
13692	HUAIQUERIA DE LA HORQUETA	8	5569	f	1	\N	\N
13693	HUAIQUERIA DE LOS BURROS	8	5569	f	1	\N	\N
13694	PAMPA PEREYRA	16	3714	f	1	\N	\N
13695	ISLA DEL CUCHILLO	8	5569	f	1	\N	\N
13696	J CAMPOS	8	5569	f	1	\N	\N
13697	J VERON	8	5569	f	1	\N	\N
13698	L PRADO	8	5569	f	1	\N	\N
13699	LA ARGENTINA	8	5569	f	1	\N	\N
13700	LA JAULA	8	5569	f	1	\N	\N
13701	EL BORDO SANTO	18	3634	f	1	\N	\N
13702	LA PICAZA	8	5569	f	1	\N	\N
13703	LAS MINAS	8	5569	f	1	\N	\N
13704	LAS PE	8	5569	f	1	\N	\N
13705	LOMA ALTA	8	5569	f	1	\N	\N
13706	PAMPA QUIMILI	16	3714	f	1	\N	\N
13707	LOMA DEL CERRO ASPERO	8	5569	f	1	\N	\N
13708	EL BRAGADO	18	3634	f	1	\N	\N
13709	LOMA DEL MEDIO	8	5569	f	1	\N	\N
13710	LOMA NEGRA GRANDE	8	5569	f	1	\N	\N
13711	PAMPA RALERA	16	3714	f	1	\N	\N
13712	COLONIA DOS ROSAS Y LA LEGUA	13	2349	f	1	\N	\N
13713	LOMA NEGRA	8	5569	f	1	\N	\N
13714	EL CA	18	3634	f	1	\N	\N
13715	LOMA PELADA	8	5569	f	1	\N	\N
13716	PAMPA VIRGEN	16	3714	f	1	\N	\N
13717	LOMITA LARGA	8	5569	f	1	\N	\N
13718	LOMITA MORADA	8	5569	f	1	\N	\N
13719	NINA	5	3461	f	1	\N	\N
13720	LOS ALAMOS	8	5569	f	1	\N	\N
13721	LOS PARAMILLOS	8	5569	f	1	\N	\N
13722	MESETA COLORADA	8	5569	f	1	\N	\N
13723	PARAJE INDEPENDENCIA	16	3714	f	1	\N	\N
13724	MINA VOLCAN OVERO	8	5569	f	1	\N	\N
13725	NUEVA GRANADA	5	3461	f	1	\N	\N
13726	EL CAVADO	18	3634	f	1	\N	\N
13727	MORRO DEL CUERO	8	5569	f	1	\N	\N
13728	PAMPA DE LOS BAYOS	8	5569	f	1	\N	\N
13729	PALMITAS	5	3461	f	1	\N	\N
13730	PASO DE LAS CARRETAS	8	5569	f	1	\N	\N
13731	PICOS BAYOS	8	5569	f	1	\N	\N
13732	PARAJE KILOMETRO 77	16	3714	f	1	\N	\N
13733	PARAISO	5	3460	f	1	\N	\N
13734	EL CORRALITO	18	3634	f	1	\N	\N
13735	PAMPA DE LAS YARETAS	8	5569	f	1	\N	\N
13736	EL MARCADO	18	3634	f	1	\N	\N
13737	PARAJE OJO DE AGUA	16	3714	f	1	\N	\N
13738	PIRCAS DE OSORIO	8	5569	f	1	\N	\N
13739	PARAJE SANTA CRUZ	16	3714	f	1	\N	\N
13740	PO ALVARADO NORTE	8	5569	f	1	\N	\N
13741	EL MOJON	18	3634	f	1	\N	\N
13742	PO ALVARADO SUR	8	5569	f	1	\N	\N
13743	EL PALO SANTO	18	3634	f	1	\N	\N
13744	PO AMARILLO	8	5569	f	1	\N	\N
13745	PO DE LOS ESCALONES	8	5569	f	1	\N	\N
13746	EL PARAISO	18	3634	f	1	\N	\N
13747	PO MAIPU	8	5569	f	1	\N	\N
13748	PORTILLO CRUZ DE PIEDRA	8	5569	f	1	\N	\N
13749	EL PILON	18	3634	f	1	\N	\N
13750	PORTILLO DE COLINA	8	5569	f	1	\N	\N
13751	SAN AGUSTIN	16	3714	f	1	\N	\N
13752	ESTANCIA SAN FRANCISCO	13	2344	f	1	\N	\N
13753	PORTILLO DE LA G DEL CAMINO	8	5569	f	1	\N	\N
13754	PASO DE LAS PIEDRAS	5	3460	f	1	\N	\N
13755	EL EMBALSADO	6	3183	f	1	\N	\N
13756	SAN ANTONIO	16	3714	f	1	\N	\N
13757	PASO LOPEZ	5	3460	f	1	\N	\N
13758	PORTILLO CANALES	8	5569	f	1	\N	\N
13759	PUENTE AVALOS	5	3461	f	1	\N	\N
13760	RINCON	5	3460	f	1	\N	\N
13761	SAN JOSE	16	3714	f	1	\N	\N
13762	SAN CELESTINO	5	3466	f	1	\N	\N
13763	SAN PEDRO	5	3461	f	1	\N	\N
13764	SAN RAFAEL	5	3461	f	1	\N	\N
13765	SAN LUIS	16	3714	f	1	\N	\N
13766	SANTA MARIA	5	3466	f	1	\N	\N
13767	PUESTO A MARTINEZ	8	5569	f	1	\N	\N
13768	SANTA ROSA	5	3466	f	1	\N	\N
13769	PUESTO AGUA DE LA ZORRA	8	5569	f	1	\N	\N
13770	PUESTO DE LA SALADA	8	5569	f	1	\N	\N
13771	PUESTO EL JAGUAL	8	5569	f	1	\N	\N
13772	PUESTO F TELLO	8	5569	f	1	\N	\N
13773	SAN MARTIN	16	3714	f	1	\N	\N
13774	PUESTO HORQUETA	8	5569	f	1	\N	\N
13775	PUESTO J ALVAREZ	8	5569	f	1	\N	\N
13776	PUESTO LAS AGUADAS	8	5569	f	1	\N	\N
13777	SAN TELMO	16	3714	f	1	\N	\N
13778	PUESTO LAS CORTADERAS	8	5569	f	1	\N	\N
13779	PUESTO LOS RAMBLONES	8	5569	f	1	\N	\N
13780	PUESTO MANGA DE ARRIBA	8	5569	f	1	\N	\N
13781	PUESTO NIEVES NEGRAS	8	5569	f	1	\N	\N
13782	EL REMANSO	18	3634	f	1	\N	\N
13783	JORGE FINK	6	3181	f	1	\N	\N
13784	SANTA AGUEDA	16	3714	f	1	\N	\N
13785	PUESTO P MIRANDA	8	5569	f	1	\N	\N
13786	PUESTO PUNTA DEL AGUA	8	5569	f	1	\N	\N
13787	EL SIMBOLAR	18	3634	f	1	\N	\N
13788	PUESTO QUIROGA	8	5569	f	1	\N	\N
13789	PUESTO S PEREZ	8	5569	f	1	\N	\N
13790	PUESTO ULTIMA AGUADA	8	5569	f	1	\N	\N
13791	R BARRI	8	5569	f	1	\N	\N
13792	SANTA ELENA	16	3714	f	1	\N	\N
13793	EL SOMBRERO NEGRO	18	3634	f	1	\N	\N
13794	REAL BAYO	8	5569	f	1	\N	\N
13795	REAL DE MOYANO	8	5569	f	1	\N	\N
13796	EL SURR	18	3634	f	1	\N	\N
13797	REAL DEL COLORADO	8	5569	f	1	\N	\N
13798	SANTA ROSA	16	3714	f	1	\N	\N
13799	REAL DEL LEON	8	5569	f	1	\N	\N
13800	REAL DEL PELAMBRE	8	5569	f	1	\N	\N
13801	SANTA TERESA DE CARBALLO	16	3714	f	1	\N	\N
13802	REAL LOMA BLANCA	8	5569	f	1	\N	\N
13803	URUNDEL	16	3714	f	1	\N	\N
13804	REAL ESCONDIDO	8	5569	f	1	\N	\N
13805	KILOMETRO 11	6	3203	f	1	\N	\N
13806	REAL PIEDRA HORADADA	8	5569	f	1	\N	\N
13807	REAL PRIMER RIO	8	5569	f	1	\N	\N
13808	REAL RINCON DE LAS OVEJAS	8	5569	f	1	\N	\N
13809	EL YULO	18	3634	f	1	\N	\N
13810	REFUGIO LA FAJA	8	5569	f	1	\N	\N
13811	REFUGIO VIALIDAD	8	5569	f	1	\N	\N
13812	RINCON HUAIQUERIAS	8	5569	f	1	\N	\N
13813	CABRAL	16	3730	f	1	\N	\N
13814	RIVAS	8	5569	f	1	\N	\N
13815	S ESTRELLA	8	5569	f	1	\N	\N
13816	VIUDA DE SATELO	8	5569	f	1	\N	\N
13817	VEGA DE PRASO	8	5569	f	1	\N	\N
13818	VEGAS DE LAS OVEJAS	8	5569	f	1	\N	\N
13819	VOLCAN MAIPU	8	5569	f	1	\N	\N
13820	KILOMETRO 24	6	3203	f	1	\N	\N
13821	CAMPO FERRANDO	16	3730	f	1	\N	\N
13822	ALBERTO FLORES	8	5582	f	1	\N	\N
13823	AZCURRA	8	5582	f	1	\N	\N
13824	EX FORTIN SOLA	18	3634	f	1	\N	\N
13825	KILOMETRO 32	6	3200	f	1	\N	\N
13826	BALDE DE LA JARILLA	8	5582	f	1	\N	\N
13827	BALDE DE LOS GAUCHOS	8	5582	f	1	\N	\N
13828	BALDE JOFRE	8	5582	f	1	\N	\N
13829	EX POSTA GENERAL LAVALLE	18	3634	f	1	\N	\N
13830	BALDE LA PICHANA VIEJA	8	5582	f	1	\N	\N
13831	BALDE LAS CARPAS	8	5582	f	1	\N	\N
13832	BALDE LAS CATITAS	8	5582	f	1	\N	\N
13833	KILOMETRO 329	6	3212	f	1	\N	\N
13834	COLONIA BARRERA	16	3730	f	1	\N	\N
13835	BALDE SAN AGUSTIN	8	5582	f	1	\N	\N
13836	BALDE E AQUERA	8	5582	f	1	\N	\N
13837	LOLA MORA	8	5582	f	1	\N	\N
13838	COLONIA MONTE CASEROS	8	5582	f	1	\N	\N
13839	EL PLUMERO	8	5582	f	1	\N	\N
13840	EL PUNTIAGUDO	8	5582	f	1	\N	\N
13841	KILOMETRO 33	6	3203	f	1	\N	\N
13842	FLORINDO FLORES	8	5582	f	1	\N	\N
13843	ISABEL FLORES	8	5582	f	1	\N	\N
13844	LA PICHANA	8	5582	f	1	\N	\N
13845	COLONIA LOS ZAPALLOS	13	3003	f	1	\N	\N
13846	LA VERDE	8	5582	f	1	\N	\N
13847	LAS TORRECITAS	8	5582	f	1	\N	\N
13848	LOS AHUMADOS	8	5582	f	1	\N	\N
13849	LOS TORDILLOS	8	5582	f	1	\N	\N
13850	KILOMETRO 333	6	3212	f	1	\N	\N
13851	COLONIA SCHMIDT	16	3730	f	1	\N	\N
13852	MASA	8	5582	f	1	\N	\N
13853	PUESTO LA FLORIDA	8	5582	f	1	\N	\N
13854	PUESTO LAS JUNTITAS	8	5582	f	1	\N	\N
13855	PUESTO LAS PICHANAS	8	5582	f	1	\N	\N
13856	KILOMETRO 342	6	3200	f	1	\N	\N
13857	PUESTO LAS VIBORAS	8	5582	f	1	\N	\N
13858	PUESTO LOS CAUSES	8	5582	f	1	\N	\N
13859	KILOMETRO 355	6	3216	f	1	\N	\N
13860	EL PICASO	16	3730	f	1	\N	\N
13861	PUESTO LOS GAUCHOS	8	5582	f	1	\N	\N
13862	KILOMETRO 373	6	3214	f	1	\N	\N
13863	PUESTO SAN JOSE	8	5582	f	1	\N	\N
13864	PUESTO SAN MIGUEL	8	5582	f	1	\N	\N
13865	BERNACHEA	5	3418	f	1	\N	\N
13866	PUESTO SANTA MARIA	8	5582	f	1	\N	\N
13867	PUESTO VEGA	8	5582	f	1	\N	\N
13868	CA	5	3418	f	1	\N	\N
13869	KILOMETRO 376	6	3214	f	1	\N	\N
13870	TAPERA NEGRA	8	5582	f	1	\N	\N
13871	COLONIA BROUGNES	5	3418	f	1	\N	\N
13872	INDIA MUERTA	16	3730	f	1	\N	\N
13873	COSTA DE EMPEDRADO	5	3416	f	1	\N	\N
13874	KILOMETRO 6	6	3201	f	1	\N	\N
13875	EMPEDRADO LIMPIO	5	3418	f	1	\N	\N
13876	LA LIBERTAD	18	3634	f	1	\N	\N
13877	IPORA GUAZU	16	3730	f	1	\N	\N
13878	LA MANIJA	18	3634	f	1	\N	\N
13879	KILOMETRO 476	5	3416	f	1	\N	\N
13880	LOS GUALCOS	16	3730	f	1	\N	\N
13881	LA MEDIA LUNA	18	3634	f	1	\N	\N
13882	KILOMETRO 485	5	3416	f	1	\N	\N
13883	ALTO CON ZAMPA	8	5594	f	1	\N	\N
13884	LA NOBLEZA	18	3634	f	1	\N	\N
13885	ARANCIBIA	8	5594	f	1	\N	\N
13886	ARANZABAL	8	5594	f	1	\N	\N
13887	B DE ARAYA	8	5594	f	1	\N	\N
13888	B DE QUEBRADO	8	5594	f	1	\N	\N
13889	KILOMETRO 492	5	3416	f	1	\N	\N
13890	BAJO DEL YUYO	8	5594	f	1	\N	\N
13891	BALDE LAS LAGUNITAS	8	5594	f	1	\N	\N
13892	LOTE 77	16	3730	f	1	\N	\N
13893	BALDE NUEVO	8	5594	f	1	\N	\N
13894	BANDERITA	8	5594	f	1	\N	\N
13895	MANSION DE INVIERNO	5	3418	f	1	\N	\N
13896	BELLE VILLE	8	5594	f	1	\N	\N
13897	OCANTO CUE	5	3418	f	1	\N	\N
13898	BORDE DE LA LINEA	8	5594	f	1	\N	\N
13899	LA PALMITA	18	3634	f	1	\N	\N
13900	PAGO POI	5	3418	f	1	\N	\N
13901	CASA DE ADOBE	8	5594	f	1	\N	\N
13902	LA PRIMAVERA	18	3634	f	1	\N	\N
13903	CHILOTE	8	5594	f	1	\N	\N
13904	CLODOMIRO RETA	8	5594	f	1	\N	\N
13905	PUEBLITO SAN JUAN	5	3416	f	1	\N	\N
13906	COLONIA SAN JORGE	8	5594	f	1	\N	\N
13907	LA REPRESA	18	3634	f	1	\N	\N
13908	PAMPA AVILA	16	3730	f	1	\N	\N
13909	CRISTOBAL LOPEZ	8	5594	f	1	\N	\N
13910	D LOPEZ	8	5594	f	1	\N	\N
13911	RAMONES	5	3427	f	1	\N	\N
13912	DIVISADERO	8	5594	f	1	\N	\N
13913	EL ALGARROBO	8	5594	f	1	\N	\N
13914	EL BONITO	8	5594	f	1	\N	\N
13915	EL CABAO VIEJO	8	5594	f	1	\N	\N
13916	EL CARMEN	8	5594	f	1	\N	\N
13917	SECCION PRIMERA SAN JUAN	5	3416	f	1	\N	\N
13918	EL CHACALLAL	8	5594	f	1	\N	\N
13919	EL CORBALNO	8	5594	f	1	\N	\N
13920	EL DIVISADERO	8	5594	f	1	\N	\N
13921	VILLA SAN JUAN	5	3418	f	1	\N	\N
13922	EL ESCONDIDO	8	5594	f	1	\N	\N
13923	PEHUAHO	5	3416	f	1	\N	\N
13924	EL GORGINO	8	5594	f	1	\N	\N
13925	EL GUANACO	8	5594	f	1	\N	\N
13926	PAMPA CEJAS	16	3730	f	1	\N	\N
13927	EL LEMINO	8	5594	f	1	\N	\N
13928	EL MARCADO	8	5594	f	1	\N	\N
13929	EL MARUCHO	8	5594	f	1	\N	\N
13930	EL MAURINO	8	5594	f	1	\N	\N
13931	EL MOLINO	8	5594	f	1	\N	\N
13932	EL PLUMERO	8	5594	f	1	\N	\N
13933	LAMADRID	18	3634	f	1	\N	\N
13934	EL PORVENIR	8	5594	f	1	\N	\N
13935	EL RETAMOSO	8	5594	f	1	\N	\N
13936	EL TAMARINDO	8	5594	f	1	\N	\N
13937	LAS AVISPAS	18	3634	f	1	\N	\N
13938	EL VALLE	8	5594	f	1	\N	\N
13939	PAMPA DEL CIELO	16	3730	f	1	\N	\N
13940	EL ZAMPAL	8	5594	f	1	\N	\N
13941	LAS BOLIVIANAS	18	3634	f	1	\N	\N
13942	EL ZORZAL	8	5594	f	1	\N	\N
13943	EMILIANO LUCERO	8	5594	f	1	\N	\N
13944	ERNESTO LOPEZ	8	5594	f	1	\N	\N
13945	ESCUDERO	8	5594	f	1	\N	\N
13946	ESTANCIA GIL	8	5594	f	1	\N	\N
13947	ESTANCIA EL BONITO	8	5594	f	1	\N	\N
13948	LOS CLAVELES	18	3601	f	1	\N	\N
13949	PAMPA FLORES	16	3730	f	1	\N	\N
13950	ESTANCIA LA CHU	8	5594	f	1	\N	\N
13951	FELIPE PEREZ	8	5594	f	1	\N	\N
13952	CRUZ GIMENEZ	8	5594	f	1	\N	\N
13953	LOS GALPONES	18	3634	f	1	\N	\N
13954	LOS NIDOS	18	3634	f	1	\N	\N
13955	HUAICOS DE RUFINO	8	5594	f	1	\N	\N
13956	JARILLOSO	8	5594	f	1	\N	\N
13957	JOFRE	8	5594	f	1	\N	\N
13958	JOSE CAMPOS	8	5594	f	1	\N	\N
13959	JOSE SOSA	8	5594	f	1	\N	\N
13960	LOS POCITOS	18	3634	f	1	\N	\N
13961	KILOMETRO 947	8	5594	f	1	\N	\N
13962	L DEL AGUERO	8	5594	f	1	\N	\N
13963	CICARELLI	13	2500	f	1	\N	\N
13964	L PEREZ	8	5594	f	1	\N	\N
13965	LA ANGELINA	8	5594	f	1	\N	\N
13966	LA ARGENTINA	8	5594	f	1	\N	\N
13967	LA CHUNA	8	5595	f	1	\N	\N
13968	LA CIENAGUITA	8	5594	f	1	\N	\N
13969	LA CLARITA	8	5594	f	1	\N	\N
13970	LA FLORIDA	8	5594	f	1	\N	\N
13971	LA JACINTO	8	5594	f	1	\N	\N
13972	LOS SAUER	6	3200	f	1	\N	\N
13973	LA LAGUNITA	8	5594	f	1	\N	\N
13974	LA PORTE	8	5594	f	1	\N	\N
13975	LA SOMBRILLA	8	5594	f	1	\N	\N
13976	LAS ARABIAS	8	5594	f	1	\N	\N
13977	MIGUEL CANE	18	3634	f	1	\N	\N
13978	LAS GATITAS	8	5594	f	1	\N	\N
13979	LAS RAJADURAS	8	5594	f	1	\N	\N
13980	LAS VAYAS	8	5594	f	1	\N	\N
13981	LEZCANO	8	5594	f	1	\N	\N
13982	LIRA	8	5594	f	1	\N	\N
13983	LOMA DEL CHA	8	5594	f	1	\N	\N
13984	MISION EL CARMEN	18	3634	f	1	\N	\N
13985	LOMAS BLANCAS	8	5594	f	1	\N	\N
13986	LOMAS COLORADAS	8	5594	f	1	\N	\N
13987	LOS MEDANOS NEGROS	8	5594	f	1	\N	\N
13988	MISION EVANGELICA LAG YACARE	18	3634	f	1	\N	\N
13989	LOS MOROS	8	5594	f	1	\N	\N
13990	LOS VERDES	8	5594	f	1	\N	\N
13991	LOS YOLES	8	5594	f	1	\N	\N
13992	EL LUQUINO	8	5594	f	1	\N	\N
13993	PASO DEL GALLO	6	3212	f	1	\N	\N
13994	NUEVO PILCOMAYO	18	3630	f	1	\N	\N
13995	MATURANA	8	5594	f	1	\N	\N
13996	MELITON CAMPOS	8	5594	f	1	\N	\N
13997	MIGUEZ	8	5594	f	1	\N	\N
13998	MORON CHICO	8	5594	f	1	\N	\N
13999	MORON VIEJO	8	5594	f	1	\N	\N
14000	PASO MARGARI	6	3200	f	1	\N	\N
14001	N ZAPATA	8	5594	f	1	\N	\N
14002		8	5595	f	1	\N	\N
14003	NAVARRO	8	5594	f	1	\N	\N
14004	OLEGARIO VICTOR ANDRADE	18	3630	f	1	\N	\N
14005	P ROSALES	8	5594	f	1	\N	\N
14006	PE	8	5594	f	1	\N	\N
14007	PONCE	8	5594	f	1	\N	\N
14008	PALMA SOLA	18	3636	f	1	\N	\N
14009	PUESTO EL TRUENO	8	5594	f	1	\N	\N
14010	PASO SOCIEDAD	6	3181	f	1	\N	\N
14011	PUESTO GARCIA	8	5594	f	1	\N	\N
14012	PUESTO LORCA	8	5594	f	1	\N	\N
14013	PUESTO SAN VICENTE	8	5594	f	1	\N	\N
14014	PUNTA DEL CANAL	8	5594	f	1	\N	\N
14015	R BUSTOS	8	5594	f	1	\N	\N
14016	RODRIGUEZ	8	5594	f	1	\N	\N
14017	SAN PEDRO	8	5594	f	1	\N	\N
14018	SANTA ANA	8	5594	f	1	\N	\N
14019	SANTA MARIA	8	5594	f	1	\N	\N
14020	SANTO DOMINGO	8	5594	f	1	\N	\N
14021	T OROZCO	8	5594	f	1	\N	\N
14022	TALQUENCA	8	5594	f	1	\N	\N
14023	URISA	8	5594	f	1	\N	\N
14024	EL MANZANO HISTORICO	8	5560	f	1	\N	\N
14025	DOCTOR ANTONIO SOOMAS	8	5560	f	1	\N	\N
14026	LAS TROJAS	13	2500	f	1	\N	\N
14027	PONCHO QUEMADO	18	3634	f	1	\N	\N
14028	PAMPA GAMBA	16	3700	f	1	\N	\N
14029	POSTA LENCINA	18	3634	f	1	\N	\N
14030	PUNTAS DE MOREIRA	6	3181	f	1	\N	\N
14031	POZO DE LAS BOTIJAS	18	3634	f	1	\N	\N
14032	QUEBRACHO	6	3212	f	1	\N	\N
14033	POZO DE MAZA	18	3634	f	1	\N	\N
14034	POZO DE PIEDRA	18	3634	f	1	\N	\N
14035	POZO DEL CUCHILLO	18	3634	f	1	\N	\N
14036	POZO DEL LEON	18	3634	f	1	\N	\N
14037	SAUCE NORTE	6	3183	f	1	\N	\N
14038	VILLA LA RIBERA	13	2500	f	1	\N	\N
14039	TRES MOJONES	16	3733	f	1	\N	\N
14040	SUBCENTRAL SANTA MARIA	6	3180	f	1	\N	\N
14041	VILLAMIL	6	3181	f	1	\N	\N
14042	TRES MONJES	16	3541	f	1	\N	\N
14043	VENADOS GRANDES	16	3733	f	1	\N	\N
14044	CAMPO LAS PUERTAS	16	3541	f	1	\N	\N
14045	KILOMETRO 344	6	3212	f	1	\N	\N
14046	CAMPO NUEVO	16	3541	f	1	\N	\N
14047	KILOMETRO 347	6	3200	f	1	\N	\N
14048	COLONIA EL CURUPI	16	3541	f	1	\N	\N
14049	PUERTO URQUIZA	16	3705	f	1	\N	\N
14050	SAN ANTONIO	16	3705	f	1	\N	\N
14051	ALDEA SAN FRANCISCO	6	3101	f	1	\N	\N
14052	LORO BLANCO	16	3718	f	1	\N	\N
14053	ALDEA SANTAFECINA	6	3103	f	1	\N	\N
14054	PAMPA ALSINA	16	3718	f	1	\N	\N
14055	PAMPA CUVALO	16	3718	f	1	\N	\N
14056	EL AGUILA	8	5636	f	1	\N	\N
14057	PAMPA GRANDE	16	3718	f	1	\N	\N
14058	CAMPO RIQUELME	6	3101	f	1	\N	\N
14059	PUESTO CARRIZO	16	3718	f	1	\N	\N
14060	SANTA TECLA	5	3302	f	1	\N	\N
14061	RUTA 9 KILOMETRO 72	2	2804	f	1	\N	\N
14062	LOTE 9 ESCUELA 140	21	6315	f	1	\N	\N
14063	LOS MORROS	21	8138	f	1	\N	\N
14064	LOTE 14	21	8138	f	1	\N	\N
14065	EL CINCO	21	8201	f	1	\N	\N
14066	FRANCISCO CASAL	2	6230	f	1	\N	\N
14067	BUCHANAN	2	1903	f	1	\N	\N
14068	CAMINO CENTENARIO KM 11500	2	1896	f	1	\N	\N
14069	IGNACIO CORREAS ARANA	2	1909	f	1	\N	\N
14070	JUAN VUCETICH EX DR R LEVENE	2	1894	f	1	\N	\N
14071	HORNOS	2	1739	f	1	\N	\N
14072	VILLA LAZA	2	7000	f	1	\N	\N
14073	CERRO DE LA GLORIA CANAL 15	2	7101	f	1	\N	\N
14074	LA CORINA	2	7114	f	1	\N	\N
14075	COLONIA BELLA VISTA	2	8000	f	1	\N	\N
14076	ESCRIBANO P NICOLAS	2	7135	f	1	\N	\N
14077	ESPARTILLAR	2	7135	f	1	\N	\N
14078	VILLA ROCH	2	7101	f	1	\N	\N
14079	SAN RAFAEL	2	7130	f	1	\N	\N
14080	EMILIO AYERZA	2	6628	f	1	\N	\N
14081	BASE AERONAVAL CMTE ESPORA	2	8107	f	1	\N	\N
14082	VILLA IGOLLO	2	2930	f	1	\N	\N
14083	SAUCE CORTO	2	7540	f	1	\N	\N
14084	ANDERSON	2	6621	f	1	\N	\N
14085	EL LUCERO	2	7513	f	1	\N	\N
14086	CAMPOMAR VI	2	1625	f	1	\N	\N
14087	LA CALETA	2	7609	f	1	\N	\N
14088	MAR DE COBO	2	7609	f	1	\N	\N
14089	GENERAL MANSILLA	2	1911	f	1	\N	\N
14090	ROBERTO PAYRO	2	1915	f	1	\N	\N
14091	SANTA ELENA	2	7609	f	1	\N	\N
14092	KILOMETRO 125	2	6600	f	1	\N	\N
14093	SAUCE GRANDE	2	8150	f	1	\N	\N
14094	PUERTO UBAJAY	5	3302	f	1	\N	\N
14095	12 DE AGOSTO	2	2701	f	1	\N	\N
14096	PILINCHO	5	3302	f	1	\N	\N
14097	LOS LAURELES	5	3302	f	1	\N	\N
14098	CAABI POI	5	3463	f	1	\N	\N
14099	CAMBIRETA	5	3302	f	1	\N	\N
14100	EL PLATA	5	3302	f	1	\N	\N
14101	BELGRANO	21	8201	f	1	\N	\N
14102	EL HUITRU	21	8201	f	1	\N	\N
14103	LA CHIRLANDIA	21	8203	f	1	\N	\N
14104	LOS OLIVOS	21	8203	f	1	\N	\N
14105	SAN ANTONIO	21	8203	f	1	\N	\N
14106	SAN ERNESTO	21	8203	f	1	\N	\N
14107	SAN SIMON	21	8200	f	1	\N	\N
14108	SANTA ELENA	21	8201	f	1	\N	\N
14109	SANTO DOMINGO	21	8203	f	1	\N	\N
14110	ESCUELA ALBERDI	6	3114	f	1	\N	\N
14111	ESTABLECIMIENTO EL CARMEN	6	3114	f	1	\N	\N
14112	ESTABLECIMIENTO LA ESPERANZA	6	3114	f	1	\N	\N
14113	ESTABLECIMIENTO LAS MARGARITAS	6	3114	f	1	\N	\N
14114	KILOMETRO 43	6	3116	f	1	\N	\N
14115	LIBERTADOR SAN MARTIN	6	3103	f	1	\N	\N
14116	LOS BURGOS APEADERO FCGU	6	3116	f	1	\N	\N
14117	PUENTE DE LAS PENCAS	6	3101	f	1	\N	\N
14118	LOTE 8 ESCUELA 141	21	6369	f	1	\N	\N
14119	PUENTE DEL DOLL	6	3101	f	1	\N	\N
14120	BOCA P 25	13	2600	f	1	\N	\N
14121	PUERTO DIAMANTE	6	3105	f	1	\N	\N
14122	PUERTO LAS CUEVAS	6	3101	f	1	\N	\N
14123	CHATEAUBRIAND	13	2600	f	1	\N	\N
14124	SANATORIO APEADERO FCGU	6	3101	f	1	\N	\N
14125	LA SIN name	21	8203	f	1	\N	\N
14126	ESTACION TEODELINA	13	2600	f	1	\N	\N
14127	ALBARI	6	3183	f	1	\N	\N
14128	SANTA TERESA	13	6106	f	1	\N	\N
14129	BELLA UNION PARAJE	6	3206	f	1	\N	\N
14130	LA PASTORA	2	7500	f	1	\N	\N
14131	RICARDO LAVALLE	21	6312	f	1	\N	\N
14132	RABIOLA	13	2600	f	1	\N	\N
14133	VILLA ESTELA	13	2726	f	1	\N	\N
14134	CAMPO UBAJO	13	3560	f	1	\N	\N
14135	COLONIA LA ARGENTINA	6	3206	f	1	\N	\N
14136	COLONIA EL VEINTICINCO	13	3560	f	1	\N	\N
14137	COLONIA SAN RAMON	6	3229	f	1	\N	\N
14138	COLONIA YAGUARETE	13	3560	f	1	\N	\N
14139	COLONIA SANTA ELOISA	6	3206	f	1	\N	\N
14140	COLONIA SANTA ELVIRA	6	3229	f	1	\N	\N
14141	LAS ANINTAS	13	3560	f	1	\N	\N
14142	LAS CATALINAS	13	3560	f	1	\N	\N
14143	LA POMONA	21	6214	f	1	\N	\N
14144	BARRIO SAN JACINTO	2	2800	f	1	\N	\N
14145	LAS GARSITAS	13	3560	f	1	\N	\N
14146	ESTACION SANTA ANA	6	3206	f	1	\N	\N
14147	LA PRIMAVERA CHAMAICO	21	6214	f	1	\N	\N
14148	ESTANCIA LA FLORESTA	6	3206	f	1	\N	\N
14149	TRES BOCAS	13	3560	f	1	\N	\N
14150	ESTANCIA SALINAS	6	3229	f	1	\N	\N
14151	ESTANCIA SAN JOSE	6	3206	f	1	\N	\N
14152	COLONIA SAN ROQUE	13	3005	f	1	\N	\N
14153	EL CEIBO	13	3005	f	1	\N	\N
14154	COLONIA SANTA ELVIRA	21	6365	f	1	\N	\N
14155	EL GUSANO	13	3005	f	1	\N	\N
14156	EL PARA	13	3005	f	1	\N	\N
14157	FLORIDA	6	3229	f	1	\N	\N
14158	OMBU NORTE	13	3005	f	1	\N	\N
14159	FORTUNA	6	3183	f	1	\N	\N
14160	FRONTERAS	6	3185	f	1	\N	\N
14161	ASUNCION MARIA	13	3040	f	1	\N	\N
14162	COLONIA LOS PIOJOS	21	8201	f	1	\N	\N
14163	COLONIA SAN IGNACIO	21	8201	f	1	\N	\N
14164	GUARACO	21	8201	f	1	\N	\N
14165	EL SOMBRERERO	13	3046	f	1	\N	\N
14166	KILOMETRO 37	6	3204	f	1	\N	\N
14167	KILOMETRO 44	6	3204	f	1	\N	\N
14168	ESTANCIA LA CONSTANCIA	13	3040	f	1	\N	\N
14169	KILOMETRO 47	6	3206	f	1	\N	\N
14170	ESTANCIA PRUSIA	13	3040	f	1	\N	\N
14171	KILOMETRO 51	6	3206	f	1	\N	\N
14172	AGUSTONI	21	6361	f	1	\N	\N
14173	LA CAPILLA	13	3040	f	1	\N	\N
14174	DORILA	21	6365	f	1	\N	\N
14175	EL EUCALIPTO	21	6361	f	1	\N	\N
14176	KILOMETRO 84	6	3228	f	1	\N	\N
14177	EL SAUCE	21	6361	f	1	\N	\N
14178	MASCIAS	13	3041	f	1	\N	\N
14179	LA ELSA	21	6331	f	1	\N	\N
14180	LA MARIA	21	6361	f	1	\N	\N
14181	LA VERDE	21	6331	f	1	\N	\N
14182	TREBOLARES	21	6361	f	1	\N	\N
14183	LA BLANQUEADA	6	3224	f	1	\N	\N
14184	SCHIFFNER	13	2451	f	1	\N	\N
14185	LOTE 48 COLONIA MIXTA	16	3514	f	1	\N	\N
14186	LA SELVA	6	3185	f	1	\N	\N
14187	ALLENDE	13	3550	f	1	\N	\N
14188	LA SOLEDAD	6	3229	f	1	\N	\N
14189	LOS PARAISOS	6	3228	f	1	\N	\N
14190	CERRITO	13	3550	f	1	\N	\N
14191	MANDISOVI	6	3228	f	1	\N	\N
14192	LOTE 53 COLONIA MIXTA	16	3514	f	1	\N	\N
14193	MONTE CHICO	6	3206	f	1	\N	\N
14194	EL 38	13	3550	f	1	\N	\N
14195	MONTE VERDE	6	3228	f	1	\N	\N
14196	EL 44	13	3550	f	1	\N	\N
14197	NUEVA VIZCAYA	6	3212	f	1	\N	\N
14198	EL CINCUENTA	13	3550	f	1	\N	\N
14199	PUERTO ALGARROBO	6	3206	f	1	\N	\N
14200	EL BONETE	13	3550	f	1	\N	\N
14201	ESTANCIA LAS ISLETAS	2	8148	f	1	\N	\N
14202	LA FRATERNIDAD Y SANTA JUANA	6	3228	f	1	\N	\N
14203	PARAJE KILOMETRO 12	13	3550	f	1	\N	\N
14204	SURST	6	3228	f	1	\N	\N
14205	PUEBLO GOLONDRINA	13	3551	f	1	\N	\N
14206	BAJO HONDO	16	3705	f	1	\N	\N
14207	LA PASTORIL	21	6323	f	1	\N	\N
14208	ALVAREZ JONTE	2	1921	f	1	\N	\N
14209	LAS TAHONAS	2	1921	f	1	\N	\N
14210	LUIS CHICO	2	1917	f	1	\N	\N
14211	PANCHO DIAZ	2	1921	f	1	\N	\N
14212	BAJO VERDE	16	3705	f	1	\N	\N
14213	BERLIN	16	3705	f	1	\N	\N
14214	BOLSA GRANDE	16	3705	f	1	\N	\N
14215	CALIFORNIA	16	3705	f	1	\N	\N
14216	CAMPO EL AIBAL	16	3705	f	1	\N	\N
14217	CAMPO EL ONZA	16	3705	f	1	\N	\N
14218	CAMPO GRANDE	16	3705	f	1	\N	\N
14219	CAMPO OVEROS	16	3705	f	1	\N	\N
14220	BARRIO LAGUNA	22	8520	f	1	\N	\N
14221	COLONIA CABEZA DE BUEY	16	3705	f	1	\N	\N
14222	COLONIA EL ALAZAN	16	3705	f	1	\N	\N
14223	COLONIA ESPERANZA	16	3705	f	1	\N	\N
14224	COLONIA FORTUNI	16	3705	f	1	\N	\N
14225	COLONIA INDIGENA	16	3705	f	1	\N	\N
14226	COLONIA JUAN JOSE CASTELLI	16	3705	f	1	\N	\N
14227	COLONIA LA FLORIDA CHICA	16	3705	f	1	\N	\N
14228	COLONIA LA FLORIDA GRANDE	16	3705	f	1	\N	\N
14229	COLONIA MONTE QUEMADO	16	3705	f	1	\N	\N
14230	COLONIA SAN ANTONIO	16	3705	f	1	\N	\N
14231	COMANDANCIA FRIAS	16	3705	f	1	\N	\N
14232	CORRALITO	16	3705	f	1	\N	\N
14233	PICHI MERICO	21	6321	f	1	\N	\N
14234	DO	16	3705	f	1	\N	\N
14235	EL 15	16	3705	f	1	\N	\N
14236	EL AIBAL	16	3705	f	1	\N	\N
14237	EL ASUSTADO	16	3705	f	1	\N	\N
14238	EL DESIERTO	16	3705	f	1	\N	\N
14239	EL RECREO	16	3705	f	1	\N	\N
14240	EL SAUZAL	16	3705	f	1	\N	\N
14241	COLONIA 17 DE AGOSTO	21	8204	f	1	\N	\N
14242	EL SIMBOLAR	16	3705	f	1	\N	\N
14243	COLONIA LAS TRES PIEDRAS	21	8204	f	1	\N	\N
14244	DOS CHA	21	8204	f	1	\N	\N
14245	GERVASIO ORTIZ DE ROSAS	21	8204	f	1	\N	\N
14246	LA ESPERANZA	21	8204	f	1	\N	\N
14247	LOTE 11 BERNASCONI	21	8212	f	1	\N	\N
14248	LOTE 12	21	8204	f	1	\N	\N
14249	MARIA	21	8204	f	1	\N	\N
14250	NARCISO LEVEN	21	8204	f	1	\N	\N
14251	SAN BERNARDO	21	8204	f	1	\N	\N
14252	SAN FERNANDO	21	8204	f	1	\N	\N
14253	SAN JOSE	21	8204	f	1	\N	\N
14254	EL VISCACHERAL	16	3705	f	1	\N	\N
14255	ESTANCIA LOMA ALTA	16	3705	f	1	\N	\N
14256	EX FORTIN ZELAYA	16	3705	f	1	\N	\N
14257	EX FORTIN ARENALES	16	3705	f	1	\N	\N
14258	EX FORTIN COMANDANTE FRIAS	16	3705	f	1	\N	\N
14259	EX FORTIN LAVALLE	16	3705	f	1	\N	\N
14260	EX FORTIN PEREZ MILLAN	16	3705	f	1	\N	\N
14261	EX FORTIN WILDE	16	3705	f	1	\N	\N
14262	EX FORTIN ZELAVA	16	3705	f	1	\N	\N
14263	LA ARMONIA	16	3705	f	1	\N	\N
14264	LA CA	16	3705	f	1	\N	\N
14265	LA COSTOSA	16	3705	f	1	\N	\N
14266	LA ENTRADA	16	3705	f	1	\N	\N
14267	LA ESPERANZA	16	3705	f	1	\N	\N
14268	CAMPO DE LOS TOROS	21	6311	f	1	\N	\N
14269	LA ESTACION	16	3705	f	1	\N	\N
14270	LA FIDELIDAD	16	3705	f	1	\N	\N
14271	LA FLOJERA	16	3705	f	1	\N	\N
14272	LA GRINGA	16	3705	f	1	\N	\N
14273	LA INVERNADA	16	3705	f	1	\N	\N
14274	LA MEDIA LUNA	16	3705	f	1	\N	\N
14275	LA MORA	16	3705	f	1	\N	\N
14276	LA RINCONADA	16	3705	f	1	\N	\N
14277	LA SALTARINA	16	3705	f	1	\N	\N
14278	LA SOLEDAD	16	3705	f	1	\N	\N
14279	COLONIA LA CHISPA	21	6309	f	1	\N	\N
14280	LA ZANJA	16	3705	f	1	\N	\N
14281	COLONIA LAS VIZCACHERAS	21	6309	f	1	\N	\N
14282	COLONIA LOS TOROS	21	6311	f	1	\N	\N
14283	LAS BLANCAS	16	3705	f	1	\N	\N
14284	COLONIA SANTA ANA	21	6309	f	1	\N	\N
14285	LAS FLORES	16	3705	f	1	\N	\N
14286	LAS HACHERAS	16	3705	f	1	\N	\N
14287	LAS MARAVILLAS	16	3705	f	1	\N	\N
14288	LAS VERTIENTES	16	3705	f	1	\N	\N
14289	LOS BARRILES	16	3705	f	1	\N	\N
14290	LOS PORONGOS	16	3705	f	1	\N	\N
14291	LOS QUIRQUINCHOS	16	3705	f	1	\N	\N
14292	LOS TUNALES	16	3705	f	1	\N	\N
14293	LOTE OCHO	16	3705	f	1	\N	\N
14294	MIRAMAR	16	3705	f	1	\N	\N
14295	MISION ANGELICANA	16	3705	f	1	\N	\N
14296	LAS PIEDRAS	22	8134	f	1	\N	\N
14297	MOLLE MARCADO	16	3705	f	1	\N	\N
14298	MONTE CASEROS	16	3705	f	1	\N	\N
14299	RIO SALADO	22	8134	f	1	\N	\N
14300	NUEVA UNION	16	3705	f	1	\N	\N
14301	PRIMER DISTRITO	6	2840	f	1	\N	\N
14302	PALO MARCADO	16	3705	f	1	\N	\N
14303	PAMPA CASTRO	16	3705	f	1	\N	\N
14304	SEPTIMO DISTRITO	6	2840	f	1	\N	\N
14305	COLONIA EL DESTINO	21	6381	f	1	\N	\N
14306	PAMPA EL SILENCIO	16	3705	f	1	\N	\N
14307	LOTE 25 CONHELO	21	6381	f	1	\N	\N
14308	PAMPA LOS BEDOGNI	16	3705	f	1	\N	\N
14309	LOTE 25 ESCUELA 146	21	6381	f	1	\N	\N
14310	PAMPA MACHETE	16	3705	f	1	\N	\N
14311	TTE GRAL EMILIO MITRE	21	6381	f	1	\N	\N
14312	MEDANOS NEGROS	22	8134	f	1	\N	\N
14313	PAMPA TOLOSA CHICA	16	3705	f	1	\N	\N
14314	PAMPA TOLOSA GRANDE	16	3705	f	1	\N	\N
14315	PARAJE EL COLCHON	16	3705	f	1	\N	\N
14316	BUENA VISTA PARAJE	6	2840	f	1	\N	\N
14317	PASO DE LOS LIBRES	16	3705	f	1	\N	\N
14318	PARAJE EL COLORADO	16	3705	f	1	\N	\N
14319	CUATRO BOCAS	6	2840	f	1	\N	\N
14320	KILOMETRO 40	16	3705	f	1	\N	\N
14321	KILOMETRO 290	6	2841	f	1	\N	\N
14322	POZO DE LA LINEA	16	3705	f	1	\N	\N
14323	POZO DE LA MULA	16	3705	f	1	\N	\N
14324	POZO DE LA PAVA	16	3705	f	1	\N	\N
14325	KILOMETRO 303	6	2841	f	1	\N	\N
14326	POZO DE LA TUNA	16	3705	f	1	\N	\N
14327	KILOMETRO 306	6	2840	f	1	\N	\N
14328	POZO DE LOS SURIS	16	3705	f	1	\N	\N
14329	POZO DEL CINCUENTA	16	3705	f	1	\N	\N
14330	PUENTE PELLEGRINI	6	2840	f	1	\N	\N
14331	POZO DEL GATO	16	3705	f	1	\N	\N
14332	PUERTO BARRILES	6	2840	f	1	\N	\N
14333	POZO DEL GRIS	16	3705	f	1	\N	\N
14334	POZO DEL MOLLE	16	3705	f	1	\N	\N
14335	COLONIA TREQUEN	21	6220	f	1	\N	\N
14336	POZO DEL NEGRO	16	3705	f	1	\N	\N
14337	POZO DEL TALA	16	3705	f	1	\N	\N
14338	LA JUANITA	21	6212	f	1	\N	\N
14339	POZO DEL TIGRE	16	3705	f	1	\N	\N
14340	MALVINAS ARGENTINAS	21	6228	f	1	\N	\N
14341	RINCON DEL NOGOYA SUR	6	2840	f	1	\N	\N
14342	PUEBLO ALASSA	21	6212	f	1	\N	\N
14343	CUESTA DEL TERNERO	22	9210	f	1	\N	\N
14344	SAN HILARIO	21	6212	f	1	\N	\N
14345	POZO LA BREA	16	3705	f	1	\N	\N
14346	POZO LA OSCA	16	3705	f	1	\N	\N
14347	PUERTO LAVALLE	16	3705	f	1	\N	\N
14348	REDUCCION DE LA CANGAYE	16	3705	f	1	\N	\N
14349	REDUCC SAN BERNARDO DE VERTIZ	16	3705	f	1	\N	\N
14350	SEXTO DISTRITO	6	3155	f	1	\N	\N
14351	ROSALES	16	3705	f	1	\N	\N
14352	SAN AGUSTIN	16	3705	f	1	\N	\N
14353	SAN JUANCITO	16	3705	f	1	\N	\N
14354	SAN LORENZO	16	3705	f	1	\N	\N
14355	SANTA RITA	16	3705	f	1	\N	\N
14356	SANTO DOMINGO	16	3705	f	1	\N	\N
14357	SOL DE MAYO	16	3705	f	1	\N	\N
14358	ARBOL SOLO	21	6323	f	1	\N	\N
14359	TARTAGAL	16	3705	f	1	\N	\N
14360	BUTALO	21	6323	f	1	\N	\N
14361	TOLDERIAS	16	3705	f	1	\N	\N
14362	LA ESPERANZA	21	6323	f	1	\N	\N
14363	TRES POZOS	16	3705	f	1	\N	\N
14364	LA PU	21	6323	f	1	\N	\N
14365	LOS TURCOS	21	6323	f	1	\N	\N
14366	MEDANOS NEGROS	21	6323	f	1	\N	\N
14367	AERO CLUB CANAL	6	2823	f	1	\N	\N
14368	SAN FRANCISCO DE LA RAMADA	21	6323	f	1	\N	\N
14369	RIO AGUILA	6	2805	f	1	\N	\N
14370	ALDEA SAN JUAN	6	2826	f	1	\N	\N
14371	ALDEA SANTA CELIA	6	2826	f	1	\N	\N
14372	ARROYO BALTAZAR	6	1647	f	1	\N	\N
14373	ARROYO BALTAZAR CHICO	6	1647	f	1	\N	\N
14374	ARROYO BICHO FEO	6	1649	f	1	\N	\N
14375	ARROYO BOCA FALSA	6	1647	f	1	\N	\N
14376	ARROYO BRASILERO	6	2805	f	1	\N	\N
14377	ARROYO BRAVO GUTIERREZ	6	1647	f	1	\N	\N
14378	TUNQUELEN	22	8409	f	1	\N	\N
14379	ARROYO BRAZO CHICO	6	1647	f	1	\N	\N
14380	ARROYO BRAZO DE LA TINTA	6	1647	f	1	\N	\N
14381	ARROYO BUEN PASTOR	6	2823	f	1	\N	\N
14382	ARROYO CABALLO	6	2823	f	1	\N	\N
14383	ARROYO CARBON	6	1647	f	1	\N	\N
14384	ARROYO CARBONCITO	6	1647	f	1	\N	\N
14385	ARROYO CARPINCHO	6	1647	f	1	\N	\N
14386	ARROYO CEIBITO	6	1649	f	1	\N	\N
14387	ARTURO ALMARAZ	21	6330	f	1	\N	\N
14388	ARROYO CORRENTOSO	6	1647	f	1	\N	\N
14389	SAN JOAQUIN	21	6341	f	1	\N	\N
14390	ARROYO CUCHARAS	6	1649	f	1	\N	\N
14391	ARROYO CUZCO	6	1647	f	1	\N	\N
14392	COLONIA LA GAVIOTA	21	6354	f	1	\N	\N
14393	LA FORTUNA	21	6300	f	1	\N	\N
14394	LA MALVINA	21	6300	f	1	\N	\N
14395	ARROYO DE LA ROSA	6	1647	f	1	\N	\N
14396	LA GRANJA	22	8501	f	1	\N	\N
14397	LA ROSA	21	8133	f	1	\N	\N
14398	ARROYO DESAGUAD DEL GUTIERREZ	6	1647	f	1	\N	\N
14399	LA TOSCA	21	8138	f	1	\N	\N
14400	LOTE 17	21	8138	f	1	\N	\N
14401	ARROYO DESAGUADERO DEL SAUCE	6	1647	f	1	\N	\N
14402	LOTE 18	21	8138	f	1	\N	\N
14403	LOTE 19 COLONIA N LEVEN	21	8138	f	1	\N	\N
14404	ARROYO GARCETE	6	1649	f	1	\N	\N
14405	LOTE 22	21	8138	f	1	\N	\N
14406	LOTE 23	21	8138	f	1	\N	\N
14407	LOTE 24	21	8138	f	1	\N	\N
14408	ARROYO GUTIERREZ CHICO	6	1647	f	1	\N	\N
14409	LOTE 6	21	8138	f	1	\N	\N
14410	LOTE 7	21	8138	f	1	\N	\N
14411	LOTE 8	21	8138	f	1	\N	\N
14412	ARROYO IBICUYCITO	6	2805	f	1	\N	\N
14413	ARROYO LA PACIENCIA	6	2805	f	1	\N	\N
14414	LOTE 8 ESCUELA 179	21	8206	f	1	\N	\N
14415	SALINAS	21	8138	f	1	\N	\N
14416	ARROYO LA TINTA	6	1647	f	1	\N	\N
14417	ARROYO LARA	6	1649	f	1	\N	\N
14418	ARROYO LAS ANIMAS	6	1649	f	1	\N	\N
14419	ARROYO LLORONES	6	1649	f	1	\N	\N
14420	ARROYO LOS PLATOS	6	2805	f	1	\N	\N
14421	ARROYO MALAMBO	6	1647	f	1	\N	\N
14422	ARROYO MANZANO	6	1649	f	1	\N	\N
14423	ARROYO MERLO	6	1649	f	1	\N	\N
14424	ARROYO MOSQUITO	6	1649	f	1	\N	\N
14425	SANTA STELLA	21	6305	f	1	\N	\N
14426	ARROYO 	6	1647	f	1	\N	\N
14427	ARROYO NEGRO	6	1647	f	1	\N	\N
14428	ARROYO PACIENCIA CHICO	6	1647	f	1	\N	\N
14429	ARROYO PACIENCIA GRANDE	6	1647	f	1	\N	\N
14430	ARROYO PELADO	6	1647	f	1	\N	\N
14431	ARROYO PERDIDO CEIBO	6	1647	f	1	\N	\N
14432	ARROYO PERDIDO MOSQUITO	6	1647	f	1	\N	\N
14433	ARROYO PEREYRA	6	1649	f	1	\N	\N
14434	ARROYO PIEDRAS	6	1647	f	1	\N	\N
14435	ARROYO PITO	6	1649	f	1	\N	\N
14436	AMARFIL	11	5443	f	1	\N	\N
14437	CHA	11	5443	f	1	\N	\N
14438	ARROYO PLATITOS	6	1649	f	1	\N	\N
14439	CRUZ DE SAN PEDRO	11	5443	f	1	\N	\N
14440	ARROYO PRINCIPAL	6	2823	f	1	\N	\N
14441	DIAZ VELEZ	11	5443	f	1	\N	\N
14442	ARROYO SAGASTUME CHICO	6	1647	f	1	\N	\N
14443	LA RINCONADA	11	5443	f	1	\N	\N
14444	LAS HIGUERITAS	11	5443	f	1	\N	\N
14445	VALLECITO	11	5443	f	1	\N	\N
14446	ARROYO SALADO	6	2823	f	1	\N	\N
14447	AEROPUERTO SAN JUAN	11	5417	f	1	\N	\N
14448	COLONIA FIORITO	11	5417	f	1	\N	\N
14449	ARROYO SANCHEZ CHICO	6	2823	f	1	\N	\N
14450	ARROYO SANCHEZ GRANDE	6	2823	f	1	\N	\N
14451	EST ALBARDON	11	5419	f	1	\N	\N
14452	BA	11	5419	f	1	\N	\N
14453	CERRO BOLA	11	5419	f	1	\N	\N
14454	ARROYO SANTOS CHICO	6	1647	f	1	\N	\N
14455	ARROYO SANTOS GRANDE	6	1647	f	1	\N	\N
14456	POZO EL CHA	16	3705	f	1	\N	\N
14457	ARROYO TIROLES	6	1647	f	1	\N	\N
14458	CERRO VILLICUN	11	5419	f	1	\N	\N
14459	ARROYO VENERATO	6	2821	f	1	\N	\N
14460	TIERRA ADENTRO	11	5419	f	1	\N	\N
14461	ARROYO ZAPALLO	6	2823	f	1	\N	\N
14462	LA CA	11	5415	f	1	\N	\N
14463	RANCHOS DE FAMACOA	11	5415	f	1	\N	\N
14464	AGUA Y ENERGIA	11	5405	f	1	\N	\N
14465	BARREALES	11	5405	f	1	\N	\N
14466	CANAL NUEVO	6	1647	f	1	\N	\N
14467	BARRIALITOS	11	5403	f	1	\N	\N
14468	CAMPO DEL LEONCITO	11	5405	f	1	\N	\N
14469	CASTA	11	5405	f	1	\N	\N
14470	CERRO BAYO	11	5405	f	1	\N	\N
14471	CANAL PRINCIPAL	6	2823	f	1	\N	\N
14472	CERRO BLANCO	11	5405	f	1	\N	\N
14473	CERRO BONETE	11	5405	f	1	\N	\N
14474	CERRO BRAMADERO	11	5405	f	1	\N	\N
14475	CANAL SAN MARTIN	6	1647	f	1	\N	\N
14476	CERRO CHIQUERO	11	5405	f	1	\N	\N
14477	CERRO CORTADERA	11	5405	f	1	\N	\N
14478	CERRO DE LAS VACAS	11	5405	f	1	\N	\N
14479	POZO DEL TORO	16	3705	f	1	\N	\N
14480	CERRO DEL TOME	11	5405	f	1	\N	\N
14481	COLONIA EL POTRERO	6	2820	f	1	\N	\N
14482	CERRO GRANDE	11	5405	f	1	\N	\N
14483	CERRO GUANAQUERO	11	5405	f	1	\N	\N
14484	CERRO HORNITO	11	5405	f	1	\N	\N
14485	CERRO LA FORTUNA	11	5405	f	1	\N	\N
14486	COLONIA STAUWER	6	2820	f	1	\N	\N
14487	CERRO LAS MULAS	11	5405	f	1	\N	\N
14488	CERRO LOS PATOS	11	5405	f	1	\N	\N
14489	CERRO MERCEDARIO	11	5405	f	1	\N	\N
14490	CERRO MUDADERO	11	5405	f	1	\N	\N
14491	COSTA URUGUAY SUR	6	2821	f	1	\N	\N
14492	CERRO PANTEON	11	5405	f	1	\N	\N
14493	CERRO PICHEREGUAS	11	5405	f	1	\N	\N
14494	CERRO PUNTUDO	11	5405	f	1	\N	\N
14495	LA CUCHILLA	16	3716	f	1	\N	\N
14496	CUATRO BOCAS PARAJE	6	2820	f	1	\N	\N
14497	CERRO AMARILLO	11	5405	f	1	\N	\N
14498	LA FLECHA	16	3716	f	1	\N	\N
14499	CERRO DE LOS POZOS	11	5405	f	1	\N	\N
14500	LOTE 34	16	3706	f	1	\N	\N
14501	EL NUEVO RINCON	6	2820	f	1	\N	\N
14502	EL SAUCE	6	2823	f	1	\N	\N
14503	ESTANCIA EL TOTORAL	11	5405	f	1	\N	\N
14504	ESTANCIA LA PUNTILLA	11	5405	f	1	\N	\N
14505	ESTANCIA LEONCITO	11	5405	f	1	\N	\N
14506	EL LEONCITO	11	5405	f	1	\N	\N
14507	ESTANCIA CASA RIO BLANCO	11	5405	f	1	\N	\N
14508	ESTABLECIMIENTO SAN MARTIN	6	2823	f	1	\N	\N
14509	GENDARMERIA NACIONAL	11	5405	f	1	\N	\N
14510	LA ALUMBRERA	11	5405	f	1	\N	\N
14511	LA CAPILLA	11	5405	f	1	\N	\N
14512	LAS HORNILLAS	11	5405	f	1	\N	\N
14513	MANANTIALES	11	5405	f	1	\N	\N
14514	PACHACO	11	5405	f	1	\N	\N
14515	FEBRE	6	3151	f	1	\N	\N
14516	PE	11	5405	f	1	\N	\N
14517	MICHI HONOCA	22	8333	f	1	\N	\N
14518	LA CAPILLA	6	3246	f	1	\N	\N
14519	LA CHILENA CANAL	6	1647	f	1	\N	\N
14520	ZANJA LA CHILENA	6	1647	f	1	\N	\N
14521	PO DE BARAHONA	11	5405	f	1	\N	\N
14522	PO DE LAS LLARETAS	11	5405	f	1	\N	\N
14523	PO DE LAS OJOTAS	11	5405	f	1	\N	\N
14524	PO DE LOS PIUQUENES	11	5405	f	1	\N	\N
14525	PO DE LOS TEATINOS	11	5405	f	1	\N	\N
14526	PO DEL PORTILLO	11	5405	f	1	\N	\N
14527	PO DE LA GUARDIA	11	5405	f	1	\N	\N
14528	PORT DE LONGOMICHE	11	5405	f	1	\N	\N
14529	POTRERILLOS	11	5405	f	1	\N	\N
14530	PTO SANTA ROSA DE ABAJO	11	5405	f	1	\N	\N
14531	TIRA LARGA	11	5405	f	1	\N	\N
14532	TONTAL	11	5405	f	1	\N	\N
14533	YACIMIENTO DE COBRE EL PACHON	11	5405	f	1	\N	\N
14534	COLONIA BERMEJO	16	3509	f	1	\N	\N
14535	ZONDA	11	5401	f	1	\N	\N
14536	COLONIA EL CIERVO	16	3509	f	1	\N	\N
14537	COLONIA EL FISCAL	16	3509	f	1	\N	\N
14538	COLONIA ESPERANZA	16	3509	f	1	\N	\N
14539	COLONIA LA FILOMENA	16	3509	f	1	\N	\N
14540	COLONIA SABINA	16	3509	f	1	\N	\N
14541	COLONIA SAN ANTONIO	16	3509	f	1	\N	\N
14542	COLONIA TRES LAGUNAS	16	3509	f	1	\N	\N
14543	EL 15	16	3509	f	1	\N	\N
14544	EL PERDIDO	16	3509	f	1	\N	\N
14545	CHACRAS DE ALLEN	22	8328	f	1	\N	\N
14546	KILOMETRO 62	16	3509	f	1	\N	\N
14547	LOMA ALTA	16	3509	f	1	\N	\N
14548	LOMA FLORIDA	16	3509	f	1	\N	\N
14549	PAMPA CHICA	16	3509	f	1	\N	\N
14550	PAMPA LARGA	16	3509	f	1	\N	\N
14551	PARAJE LAS TABLAS	16	3509	f	1	\N	\N
14552	VILLA DOS	16	3509	f	1	\N	\N
14553	ZAPARINQUI	16	3705	f	1	\N	\N
14554	LOBOS ARROYO	6	1649	f	1	\N	\N
14555	BALDE DEL LUCERO	11	5446	f	1	\N	\N
14556	CERRO TIGRE	11	5442	f	1	\N	\N
14557	EL POZO DEL 20	11	5442	f	1	\N	\N
14558	GUAYAGUAS	11	5442	f	1	\N	\N
14559	KILOMETRO 810	11	5442	f	1	\N	\N
14560	LAS LIEBRES	11	5442	f	1	\N	\N
14561	LUCIENVILLE 1	6	2828	f	1	\N	\N
14562	LOS MELLIZOS	11	5442	f	1	\N	\N
14563	PUERTO ALEGRE	11	5442	f	1	\N	\N
14564	LUCIENVILLE 2	6	2828	f	1	\N	\N
14565	PUERTO TAPONES DE MAYA	11	5442	f	1	\N	\N
14566	LUCIENVILLE 3	6	2828	f	1	\N	\N
14567	APEADERO LAS CHIMBAS	11	5413	f	1	\N	\N
14568	LUCIENVILLE 4	6	2828	f	1	\N	\N
14569	LOS VI	11	5413	f	1	\N	\N
14570	EL MOGOTE CHIMBAS	11	5413	f	1	\N	\N
14571	VILLA P A DE SARMIENTO	11	5413	f	1	\N	\N
14572	PARAJE PALAVEROI	6	2805	f	1	\N	\N
14573	ACERILLOS	11	5467	f	1	\N	\N
14574	AGUA DE LA ZANJA	11	5467	f	1	\N	\N
14575	ARREQUINTIN	11	5467	f	1	\N	\N
14576	BA	11	5467	f	1	\N	\N
14577	BA	11	5467	f	1	\N	\N
14578	CAJON DE LOS TAMBILLOS	11	5467	f	1	\N	\N
14579	COLONIA CODUTTI	16	3513	f	1	\N	\N
14580	RIO PARANACITO	6	1647	f	1	\N	\N
14581	CARRIZALITO	11	5467	f	1	\N	\N
14582	COLONIA LUCINDA	16	3513	f	1	\N	\N
14583	CACHO ANCHO	11	5467	f	1	\N	\N
14584	CHAMPONES	11	5467	f	1	\N	\N
14585	CHAPARRO	11	5467	f	1	\N	\N
14586	CHIGUA DE ABAJO	11	5467	f	1	\N	\N
14587	CIENAGUILLOS	11	5467	f	1	\N	\N
14588	KILOMETRO 523	16	3505	f	1	\N	\N
14589	CERRO LAS YEGUAS	11	5467	f	1	\N	\N
14590	LA LUCINDA	16	3513	f	1	\N	\N
14591	CERRO BOLEADORA	11	5467	f	1	\N	\N
14592	LA NEGRA	16	3513	f	1	\N	\N
14593	CERRO BRAVO	11	5467	f	1	\N	\N
14594	LA RAQUEL	16	3513	f	1	\N	\N
14595	CERRO CORTADERA	11	5467	f	1	\N	\N
14596	RIO PASAJE AL AGUILA	6	2805	f	1	\N	\N
14597	CERRO D L BA	11	5467	f	1	\N	\N
14598	CERRO DE CONCONTA	11	5467	f	1	\N	\N
14599	CERRO DE DOLORES	11	5467	f	1	\N	\N
14600	CERRO DE LA CUESTA DEL VIENTO	11	5467	f	1	\N	\N
14601	PASAJE TALAVERA	6	2804	f	1	\N	\N
14602	CERRO DE LOS BURROS	11	5467	f	1	\N	\N
14603	CERRO DEL AGUA DE LAS VACAS	11	5467	f	1	\N	\N
14604	CERRO DEL ALUMBRE	11	5467	f	1	\N	\N
14605	CERRO DEL CACHIYUYAL	11	5467	f	1	\N	\N
14606	CERRO DEL COQUIMBITO	11	5467	f	1	\N	\N
14607	CERRO DEL GUANACO	11	5467	f	1	\N	\N
14608	CERRO DEL SALADO	11	5467	f	1	\N	\N
14609	KILOMETRO 519	16	3513	f	1	\N	\N
14610	CERRO EL BRONCE	11	5467	f	1	\N	\N
14611	CERRO EL CEPO	11	5467	f	1	\N	\N
14612	CERRO EL FRANCES	11	5467	f	1	\N	\N
14613	CERRO ESPANTAJO	11	5467	f	1	\N	\N
14614	CERRO HEDIONDO	11	5467	f	1	\N	\N
14615	PESQUERIA DIAMANTINO	6	2820	f	1	\N	\N
14616	CERRO IMAN	11	5467	f	1	\N	\N
14617	CERRO JOAQUIN	11	5467	f	1	\N	\N
14618	CERRO LA BOLSA	11	5467	f	1	\N	\N
14619	CERRO LA ORTIGA	11	5467	f	1	\N	\N
14620	CERRO LAS MULITAS	11	5467	f	1	\N	\N
14621	CERRO LAVADEROS	11	5467	f	1	\N	\N
14622	CERRO LOS MOGOTES	11	5467	f	1	\N	\N
14623	PUENTE 	6	2823	f	1	\N	\N
14624	CABA	16	3703	f	1	\N	\N
14625	COLONIA ALELAY	16	3703	f	1	\N	\N
14626	EL DESTIERRO	16	3703	f	1	\N	\N
14627	KILOMETRO 855 ESTACION	16	3703	f	1	\N	\N
14628	CERRO NEGRO DE CHITA	11	5467	f	1	\N	\N
14629	LA MATANZA	16	3703	f	1	\N	\N
14630	CERRO NICO	11	5467	f	1	\N	\N
14631	CERRO OCUCAROS	11	5467	f	1	\N	\N
14632	CERRO PATA DE INDIO	11	5467	f	1	\N	\N
14633	CERRO PINTADO	11	5467	f	1	\N	\N
14634	CERRO POTRERITO DE AGUA BLANCO	11	5467	f	1	\N	\N
14635	RINCON DEL CINTO	6	2826	f	1	\N	\N
14636	CERRO SENDA AZUL	11	5467	f	1	\N	\N
14637	NTRA SE	16	3703	f	1	\N	\N
14638	CERRO SILVO	11	5467	f	1	\N	\N
14639	PAMPA ALELAI	16	3703	f	1	\N	\N
14640	PAMPA EL 11	16	3703	f	1	\N	\N
14641	PAMPA EL 12	16	3703	f	1	\N	\N
14642	TRES NACIONES	16	3703	f	1	\N	\N
14643	CERRO ALTO DEL DESCUBRIMIENTO	11	5467	f	1	\N	\N
14644	CERRO AMARILLO	11	5467	f	1	\N	\N
14645	CERRO CABALLO BAYO	11	5467	f	1	\N	\N
14646	CERRO COLORADO	11	5467	f	1	\N	\N
14647	RIO ALFEREZ NELSON PAGE	6	2805	f	1	\N	\N
14648	RIO CEIBO	6	2805	f	1	\N	\N
14649	CERRO DE LA SEPULTURA	11	5467	f	1	\N	\N
14650	CERRO LAGUNITA	11	5467	f	1	\N	\N
14651	CERRO LAS RAICES	11	5467	f	1	\N	\N
14652	CERRO LOS POZOS	11	5467	f	1	\N	\N
14653	CERRO SILVIO	11	5467	f	1	\N	\N
14654	RIO PARANA GUAZU	6	2805	f	1	\N	\N
14655	CONCOTA	11	5467	f	1	\N	\N
14656	DIVISADERO DE LA MUJER HELADA	11	5467	f	1	\N	\N
14657	RIO SAUCE	6	2805	f	1	\N	\N
14658	EL RETIRO	11	5467	f	1	\N	\N
14659	EL SALADO	11	5467	f	1	\N	\N
14660	FIERRO	11	5467	f	1	\N	\N
14661	FIERRO NUEVO	11	5467	f	1	\N	\N
14662	FIERRO VIEJO	11	5467	f	1	\N	\N
14663	RIO TALAVERA	6	2805	f	1	\N	\N
14664	FINCA EL TORO	11	5467	f	1	\N	\N
14665	HACHANGO	11	5467	f	1	\N	\N
14666	SAGASTUME	6	2823	f	1	\N	\N
14667	HUA	11	5467	f	1	\N	\N
14668	HUESO QUEBRADO	11	5467	f	1	\N	\N
14669	JAGUELITO	11	5467	f	1	\N	\N
14670	JARILLITO	11	5467	f	1	\N	\N
14671	JUNTA DE SANTA ROSA	11	5467	f	1	\N	\N
14672	EL CUARENTA Y SEIS	16	3703	f	1	\N	\N
14673	JUNTAS DE LA JARILLA	11	5467	f	1	\N	\N
14674	JUNTAS DE LA SAL	11	5467	f	1	\N	\N
14675	JUNTAS DEL FRIO	11	5467	f	1	\N	\N
14676	LA ANGOSTURA	11	5467	f	1	\N	\N
14677	LA CA	11	5465	f	1	\N	\N
14678	LA ESTRECHURA	11	5467	f	1	\N	\N
14679	LAS CASITAS	11	5467	f	1	\N	\N
14680	SAUCE RIO	6	1649	f	1	\N	\N
14681	LAS CUEVAS	11	5467	f	1	\N	\N
14682	LAS HIGUERAS	11	5467	f	1	\N	\N
14683	LAS PE	11	5467	f	1	\N	\N
14684	LA SUIZA	16	3540	f	1	\N	\N
14685	LOMAS BLANCAS	11	5467	f	1	\N	\N
14686	LOTE 10	16	3540	f	1	\N	\N
14687	LOS COGOTES	11	5467	f	1	\N	\N
14688	LOTE 12	16	3543	f	1	\N	\N
14689	LOS LOROS	11	5467	f	1	\N	\N
14690	LOS PENITENTES	11	5467	f	1	\N	\N
14691	TRES ESQUINAS	6	2820	f	1	\N	\N
14692	COLONIA LOTE 10	16	3540	f	1	\N	\N
14693	LOS SAPITOS	11	5467	f	1	\N	\N
14694	COLONIA LOTE 12	16	3543	f	1	\N	\N
14695	MAIPIRINQUI	11	5467	f	1	\N	\N
14696	COLONIA LOTE 3	16	3543	f	1	\N	\N
14697	MAJADITA	11	5449	f	1	\N	\N
14698	MALIMAN ARRIBA	11	5467	f	1	\N	\N
14699	MALIMAN DE ABAJO	11	5467	f	1	\N	\N
14700	COLONIA LA AVANZADA	16	3540	f	1	\N	\N
14701	MINA DE LAS CARACHAS	11	5467	f	1	\N	\N
14702	MONDACA	11	5467	f	1	\N	\N
14703	COLONIA LAS AVISPAS	16	3540	f	1	\N	\N
14704	OJOS DE AGUA	11	5467	f	1	\N	\N
14705	LA MANUELA	16	3540	f	1	\N	\N
14706	LA TAPERA	16	3540	f	1	\N	\N
14707	PASO DEL AGUA NEGRA	11	5467	f	1	\N	\N
14708	LA VIRUELA	16	3540	f	1	\N	\N
14709	LAS GOLONDRINAS SUR	16	3540	f	1	\N	\N
14710	PE	11	5467	f	1	\N	\N
14711	LAS MORERAS	16	3540	f	1	\N	\N
14712	PE	11	5467	f	1	\N	\N
14713	VILLA ELEONORA	6	2820	f	1	\N	\N
14714	TRES BOLICHES	16	3540	f	1	\N	\N
14715	PIEDRAS BLANCAS	11	5467	f	1	\N	\N
14716	COLONIA LOS GANZOS	16	3540	f	1	\N	\N
14717	PIRCAS BLANCAS	11	5467	f	1	\N	\N
14718	PIRCAS NEGRAS	11	5467	f	1	\N	\N
14719	LAS GOLONDRINAS	16	3540	f	1	\N	\N
14720	PISMANIA	11	5467	f	1	\N	\N
14721	PO CAJON DE LA BREA	11	5467	f	1	\N	\N
14722	PO DEL CHOLLAY	11	5467	f	1	\N	\N
14723	PO DEL INCA	11	5467	f	1	\N	\N
14724	PO LAS TORTOLAS	11	5467	f	1	\N	\N
14725	PORT SAN GUILLERMO	11	5467	f	1	\N	\N
14726	PORT DE LA PUNILLA	11	5467	f	1	\N	\N
14727	PORT LAS CARACACHAS	11	5467	f	1	\N	\N
14728	PORT SANTA ROSA	11	5467	f	1	\N	\N
14729	POTREROS LOS AMADORES	11	5467	f	1	\N	\N
14730	PTO GEN	11	5467	f	1	\N	\N
14731	EL EMPALME PARAJE	6	2846	f	1	\N	\N
14732	PUERTA DEL INFIERNILLO	11	5467	f	1	\N	\N
14733	QUILINQUIL	11	5467	f	1	\N	\N
14734	REFUGIO	11	5467	f	1	\N	\N
14735	LIBERTADOR GRAL SAN MARTIN	6	2846	f	1	\N	\N
14736	RINCON DE LA BREA	11	5467	f	1	\N	\N
14737	RINCON DE LA OLLITA	11	5467	f	1	\N	\N
14738	PUERTO IBICUY	6	2846	f	1	\N	\N
14739	RINCON DE LOS CHINCHILLEROS	11	5467	f	1	\N	\N
14740	ANAHI	6	2846	f	1	\N	\N
14741	RUINAS INDIGENAS	11	5467	f	1	\N	\N
14742	TAMBERIAS	11	5467	f	1	\N	\N
14743	ARROYO MARTINEZ	6	1647	f	1	\N	\N
14744	TERMAS CENTENARIO	11	5467	f	1	\N	\N
14745	TOCOTA	11	5467	f	1	\N	\N
14746	TRES QUEBRADITAS	11	5467	f	1	\N	\N
14747	TUTIANCA	11	5467	f	1	\N	\N
14748	ARROYO SAGASTUME GRANDE	6	1647	f	1	\N	\N
14749	VALLE DEL CURA	11	5467	f	1	\N	\N
14750	VENILLO	11	5467	f	1	\N	\N
14751	PUERTO MARQUEZ	6	3190	f	1	\N	\N
14752	CABRAL	5	3196	f	1	\N	\N
14753	EL CARMEN	5	3196	f	1	\N	\N
14754	ESTANCIA CAFFERATTA	5	3196	f	1	\N	\N
14755	AGUA DE LA ZORRA	11	5460	f	1	\N	\N
14756	ESTANCIA EL CARMEN	5	3196	f	1	\N	\N
14757	ARROYO CEIBO	6	3191	f	1	\N	\N
14758	ALGARROBO DEL CURA	11	5460	f	1	\N	\N
14759	ESTANCIA LAGUNA LIMPIA	5	3196	f	1	\N	\N
14760	ALMIRANTE BROWN	16	3701	f	1	\N	\N
14761	ARROYO HONDO	6	3190	f	1	\N	\N
14762	ASCHICHUSCA	11	5460	f	1	\N	\N
14763	BARRANCA DE LOS LOROS	11	5460	f	1	\N	\N
14764	ESTANCIA MARQUEZ LUI	5	3196	f	1	\N	\N
14765	BARRANCAS BLANCAS	11	5460	f	1	\N	\N
14766	LA CHACO	16	3701	f	1	\N	\N
14767	CAMPO LOS POZOS	11	5460	f	1	\N	\N
14768	LA CASUALIDAD	5	3196	f	1	\N	\N
14769	LAS CUATRO BOCAS	16	3701	f	1	\N	\N
14770	CASA VIEJA	11	5460	f	1	\N	\N
14771	LOTE 10	16	3701	f	1	\N	\N
14772	BA	6	3137	f	1	\N	\N
14773	CHA	11	5460	f	1	\N	\N
14774	LOTE 11	16	3701	f	1	\N	\N
14775	CHEPICAL	11	5460	f	1	\N	\N
14776	MALEZAL	5	3196	f	1	\N	\N
14777	PAMPA DE LAS FLORES	16	3701	f	1	\N	\N
14778	CERRO ASPERO	11	5460	f	1	\N	\N
14779	CERRO DE LOS CABALLOS	11	5460	f	1	\N	\N
14780	CERRO LA CA	11	5460	f	1	\N	\N
14781	MALVINAS NORTE	5	3196	f	1	\N	\N
14782	MALVINAS SUR	5	3199	f	1	\N	\N
14783	CERRO LAJITAS	11	5460	f	1	\N	\N
14784	FORTIN TOTORALITA LUGAR HISTOR	16	3701	f	1	\N	\N
14785	CERRO NEGRO DEL CORRAL	11	5460	f	1	\N	\N
14786	CERRO POTRERO	11	5460	f	1	\N	\N
14787	CERRO CABALLO ANCA	11	5460	f	1	\N	\N
14788	CERRO COLORADO	11	5460	f	1	\N	\N
14789	CERRO EL DURAZNO	11	5460	f	1	\N	\N
14790	CERRO IMAN	11	5460	f	1	\N	\N
14791	DIQUE CAUQUENES	11	5460	f	1	\N	\N
14792	BOCAS	16	3536	f	1	\N	\N
14793	EL CHACRERO	11	5460	f	1	\N	\N
14794	EL RAIGONAL	16	3536	f	1	\N	\N
14795	EL CHAMIZUDO	11	5460	f	1	\N	\N
14796	LOTE 4 COLONIA PASTORIL	16	3536	f	1	\N	\N
14797	EL CORRALITO	11	5460	f	1	\N	\N
14798	EL JABONCITO	11	5460	f	1	\N	\N
14799	CURANDU	16	3532	f	1	\N	\N
14800	EL MEDANO	11	5460	f	1	\N	\N
14801	EL PALMAR	16	3536	f	1	\N	\N
14802	EL QUEMADO	11	5460	f	1	\N	\N
14803	EL SALITRE	11	5460	f	1	\N	\N
14804	EL TAPON	11	5460	f	1	\N	\N
14805	EL TREINTA	11	5460	f	1	\N	\N
14806	EST NIQUIVIL	11	5460	f	1	\N	\N
14807	CENTENARIO LA PAZ	6	3263	f	1	\N	\N
14808	GUACHIPAMPA	11	5460	f	1	\N	\N
14809	HOSTERIA EL BALDE	11	5460	f	1	\N	\N
14810	INDIO MUERTO	11	5460	f	1	\N	\N
14811	LA CIENAGA DE CUMILLANGO	11	5460	f	1	\N	\N
14812	LA ESQUINA	11	5460	f	1	\N	\N
14813	LA ESTACA	11	5460	f	1	\N	\N
14814	LA LEGUA	11	5460	f	1	\N	\N
14815	LA TOMA	11	5460	f	1	\N	\N
14816	LA VALENTINA	11	5460	f	1	\N	\N
14817	COLONIA CARRASCO	6	3190	f	1	\N	\N
14818	LAS CIENAGAS VERDES	11	5460	f	1	\N	\N
14819	LAS ESPINAS	11	5460	f	1	\N	\N
14820	LAS PUESTAS	11	5460	f	1	\N	\N
14821	LOMA NEGRA	11	5460	f	1	\N	\N
14822	LOS PUESTOS	11	5460	f	1	\N	\N
14823	LOS TERREMOTOS	11	5460	f	1	\N	\N
14824	MINA DE GUACHI	11	5460	f	1	\N	\N
14825	MINA EL ALGARROBO	11	5460	f	1	\N	\N
14826	MINA EL PESCADO	11	5460	f	1	\N	\N
14827	MINA ESCONDIDA	11	5460	f	1	\N	\N
14828	ESTANCIA LA LOMA	5	3344	f	1	\N	\N
14829	MINA GENERAL BELGRANO	11	5460	f	1	\N	\N
14830	MINA LA ABUNDANCIA	11	5460	f	1	\N	\N
14831	COLONIA LAS GAMAS	6	3190	f	1	\N	\N
14832	MINA LA DELFINA	11	5460	f	1	\N	\N
14833	ESTANCIA LAS MAGNOLIAS	5	3344	f	1	\N	\N
14834	MINA LA ESPERANZA	11	5460	f	1	\N	\N
14835	ESTANCIA LAS TUNAS	5	3344	f	1	\N	\N
14836	COLONIA MAXIMO CASTRO	6	3190	f	1	\N	\N
14837	ALDEA FORESTAL	16	3530	f	1	\N	\N
14838	MINA LA SALAMANTA	11	5460	f	1	\N	\N
14839	COLONIA EL PARAISAL	16	3530	f	1	\N	\N
14840	MINA LOS CABALLOS	11	5460	f	1	\N	\N
14841	CUATRO BOCAS	16	3530	f	1	\N	\N
14842	MINA MONTOSA	11	5460	f	1	\N	\N
14843	MINA SAN ANTONIO	11	5460	f	1	\N	\N
14844	OJOS DE AGUA	11	5461	f	1	\N	\N
14845	EL PALMAR	16	3531	f	1	\N	\N
14846	PASLEAM	11	5460	f	1	\N	\N
14847	PASO DE OTAROLA	11	5460	f	1	\N	\N
14848	EL TACURUZAL	16	3530	f	1	\N	\N
14849	LA LOMA	5	3344	f	1	\N	\N
14850	PIEDRA PARADA	11	5460	f	1	\N	\N
14851	EL ZANJON	16	3530	f	1	\N	\N
14852	PO DE USNO	11	5460	f	1	\N	\N
14853	LA MAGNOLIA	5	3344	f	1	\N	\N
14854	PORTON GRANDE	11	5460	f	1	\N	\N
14855	LOTE 4 QUITILIPI	16	3530	f	1	\N	\N
14856	LAS MERCEDES	5	3344	f	1	\N	\N
14857	LAS PALMAS	5	3344	f	1	\N	\N
14858	COLONIA OFICIAL N 11	6	3190	f	1	\N	\N
14859	PTO AG DEL BURRO	11	5460	f	1	\N	\N
14860	LAS PALMITAS	5	3344	f	1	\N	\N
14861	PTO AGUADITA	11	5460	f	1	\N	\N
14862	PTO AGUADITA DE ABAJO	11	5460	f	1	\N	\N
14863	PAMPA LA PELIGROSA	16	3530	f	1	\N	\N
14864	PTO DURAZNO	11	5460	f	1	\N	\N
14865	PAMPA LEGUA CUATRO	16	3530	f	1	\N	\N
14866	PTO LA ESPINA	11	5460	f	1	\N	\N
14867	PTO LA REPRESA	11	5460	f	1	\N	\N
14868	PTO LA VIRGENCITA	11	5460	f	1	\N	\N
14869	PTO LOS ALAMOS	11	5460	f	1	\N	\N
14870	LAS PALMIRAS	5	3344	f	1	\N	\N
14871	PTO PAJARITO	11	5460	f	1	\N	\N
14872	PTO POTRERILLO	11	5460	f	1	\N	\N
14873	LOS ARBOLES	5	3344	f	1	\N	\N
14874	PTO TRAPICHE	11	5460	f	1	\N	\N
14875	MALEZAL	5	3344	f	1	\N	\N
14876	PTO CUMILLANGO	11	5460	f	1	\N	\N
14877	MIRA FLORES	5	3344	f	1	\N	\N
14878	PTO EL ARBOL LIGUDO	11	5460	f	1	\N	\N
14879	PTO EL SARCO	11	5460	f	1	\N	\N
14880	PTO EL TORO	11	5460	f	1	\N	\N
14881	PTO FIGUEROA	11	5460	f	1	\N	\N
14882	PARAJE SAN ISIDRO	5	3454	f	1	\N	\N
14883	PTO LA CHILCA	11	5460	f	1	\N	\N
14884	PTO MAJADITA	11	5460	f	1	\N	\N
14885	PTO PANTANITO	11	5460	f	1	\N	\N
14886	PTO PESCADO	11	5460	f	1	\N	\N
14887	PTO PIMPA	11	5460	f	1	\N	\N
14888	PTO PUNILLA	11	5460	f	1	\N	\N
14889	PTO SABATO	11	5460	f	1	\N	\N
14890	LOTE 43 ESCUELA 250	16	3530	f	1	\N	\N
14891	PTO SEGOVIA	11	5460	f	1	\N	\N
14892	PTO VALLECITO	11	5460	f	1	\N	\N
14893	PTO VAREJON	11	5460	f	1	\N	\N
14894	PTO ANJULIO	11	5460	f	1	\N	\N
14895	PTO LA CORTADERA	11	5460	f	1	\N	\N
14896	PTO LA TUNA	11	5460	f	1	\N	\N
14897	PTO LOS POZOS	11	5460	f	1	\N	\N
14898	PTO PERICO	11	5460	f	1	\N	\N
14899	PTO PORTEZUELO HONDO	11	5460	f	1	\N	\N
14900	PTO RECREO	11	5460	f	1	\N	\N
14901	RINCON COLORADO	11	5460	f	1	\N	\N
14902	RINCON DEL GATO	11	5460	f	1	\N	\N
14903	SAN ISIDRO	11	5461	f	1	\N	\N
14904	TAP GALLARDO	11	5460	f	1	\N	\N
14905	CA	5	3405	f	1	\N	\N
14906	TERMAS AGUA HEDIONDA	11	5460	f	1	\N	\N
14907	TERMAS DE AGUA NEGRA	11	5460	f	1	\N	\N
14908	TRAVESIA DE MOGNA	11	5460	f	1	\N	\N
14909	TUMINICO	11	5460	f	1	\N	\N
14910	CHIRCAL	5	3407	f	1	\N	\N
14911	COLONIA AMADEI	5	3407	f	1	\N	\N
14912	COLONIA DANUZZO	5	3407	f	1	\N	\N
14913	COLONIA DURAZNO	5	3407	f	1	\N	\N
14914	VALLE DE LAS LE	8	5612	f	1	\N	\N
14915	ESTANCIA CHACAICO	8	5621	f	1	\N	\N
14916	LAS COMPUERTAS NEGRAS	8	5632	f	1	\N	\N
14917	MOJON OCHO	8	5636	f	1	\N	\N
14918	OCHENTA Y CUATRO	8	5633	f	1	\N	\N
14919	PASO DE LOS GAUCHOS	8	5636	f	1	\N	\N
14920	POSTA DE HIERRO	8	5621	f	1	\N	\N
14921	PUESTO DE LA CORONA	8	5636	f	1	\N	\N
14922	PUESTO DEL BUEN PASTOR	8	5636	f	1	\N	\N
14923	PUESTO LA CALDENADA	8	5621	f	1	\N	\N
14924	PUESTO LA SE	8	5636	f	1	\N	\N
14925	PUESTO LUNINA	8	5621	f	1	\N	\N
14926	PUESTO VUELTA DEL ZANJON	8	5636	f	1	\N	\N
14927	EL DIECISIETE	6	3190	f	1	\N	\N
14928	SANTA ELENA	8	5634	f	1	\N	\N
14929	LOS CORRALITOS	8	5527	f	1	\N	\N
14930	ESTANCIA SAN JUAN	6	3190	f	1	\N	\N
14931	ISLA LA PAZ	6	3190	f	1	\N	\N
14932	ISLAS ALCARAZ	6	3190	f	1	\N	\N
14933	EL JUME	8	5572	f	1	\N	\N
14934	COLONIA FLORENCIA	5	3407	f	1	\N	\N
14935	COLONIA JUAN PUJOL	5	3405	f	1	\N	\N
14936	COLONIA PUCHETA	5	3450	f	1	\N	\N
14937	COLONIA SAN MARTIN	5	3407	f	1	\N	\N
14938	COLONIA FLORENCIA	16	3500	f	1	\N	\N
14939	COLONIA PALMIRA	16	3500	f	1	\N	\N
14940	COLONIA TACUARALITO	5	3407	f	1	\N	\N
14941	APEADERO QUIROGA	11	5427	f	1	\N	\N
14942	ESTANCIA LA AURORA	16	3516	f	1	\N	\N
14943	COLONIA CANTONI	11	5427	f	1	\N	\N
14944	COLONIA CASTRO PADIN	11	5427	f	1	\N	\N
14945	LAS MERCEDES	16	3516	f	1	\N	\N
14946	COLONIA MOYA	11	5427	f	1	\N	\N
14947	COSTA SANTA LUCIA	5	3405	f	1	\N	\N
14948	PASO GARIBALDI	6	3192	f	1	\N	\N
14949	PUESTO RETIRO	11	5431	f	1	\N	\N
14950	COSTAS	5	3407	f	1	\N	\N
14951	VILLA PARANACITO	16	3500	f	1	\N	\N
14952	PASO MEDINA	6	3190	f	1	\N	\N
14953	VILLA SANTA ANITA	11	5423	f	1	\N	\N
14954	EL SALVADOR	5	3407	f	1	\N	\N
14955	PASO POTRILLO	6	3127	f	1	\N	\N
14956	VILLA GENERAL ACHA	11	5425	f	1	\N	\N
14957	LAS MAQUINAS	22	8520	f	1	\N	\N
14958	PASO PUERTO AUGUSTO	6	3190	f	1	\N	\N
14959	FERNANDEZ	5	3405	f	1	\N	\N
14960	FRONTERA	5	3405	f	1	\N	\N
14961	MANCHA BLANCA	22	8520	f	1	\N	\N
14962	GENERAL PAZ	5	3407	f	1	\N	\N
14963	VILLA DOMINGUITO	11	5439	f	1	\N	\N
14964	POZO MORO	22	8520	f	1	\N	\N
14965	KILOMETRO 151	5	3405	f	1	\N	\N
14966	PASO TELEGRAFO	6	3194	f	1	\N	\N
14967	LA FLECHA	5	3405	f	1	\N	\N
14968	LA JAULA	5	3407	f	1	\N	\N
14969	CALLECITA	11	5438	f	1	\N	\N
14970	VILLA GENERAL LAS HERAS	11	5411	f	1	\N	\N
14971	LA PARADA	5	3405	f	1	\N	\N
14972	VILLA BERMEJITO	11	5411	f	1	\N	\N
14973	LOMA ALTA	5	3405	f	1	\N	\N
14974	VILLA ESTEVEZ	11	5411	f	1	\N	\N
14975	VILLA MU	11	5411	f	1	\N	\N
14976	LOMA VILLANUEVA	5	3407	f	1	\N	\N
14977	VILLA SARGENTO CABRAL	11	5411	f	1	\N	\N
14978	LOMAS DE VERGARA	5	3405	f	1	\N	\N
14979	VILLA PUEYRREDON	11	5411	f	1	\N	\N
14980	LOMAS RAMIREZ	5	3405	f	1	\N	\N
14981	VILLA 20 DE JUNIO	11	5411	f	1	\N	\N
14982	PUERTO ALGARROBO	6	3127	f	1	\N	\N
14983	LOMAS REDONDAS	5	3407	f	1	\N	\N
14984	VILLA GOBERNADOR CHAVEZ	11	5411	f	1	\N	\N
14985	LOTE 17	16	3543	f	1	\N	\N
14986	LOMAS VAZQUEZ	5	3405	f	1	\N	\N
14987	LOTE 24	16	3543	f	1	\N	\N
14988	VILLA J C SARMIENTO	11	5411	f	1	\N	\N
14989	LOTE 25	16	3543	f	1	\N	\N
14990	PUERTO CADENAS	6	3192	f	1	\N	\N
14991	VILLA LUZ DEL MUNDO	11	5411	f	1	\N	\N
14992	LOS VENCES	5	3405	f	1	\N	\N
14993	LOTE 7	16	3543	f	1	\N	\N
14994	LOTE 8	16	3543	f	1	\N	\N
14995	MALOYITA	5	3405	f	1	\N	\N
14996	PUERTO LA ESMERALDA	6	3190	f	1	\N	\N
14997	VILLA PATRICIAS SANJUANINAS	11	5411	f	1	\N	\N
14998	NARANJATY	5	3405	f	1	\N	\N
14999	VILLA RIZZO	11	5411	f	1	\N	\N
15000	VILLA RUFINO GOMEZ	11	5411	f	1	\N	\N
15001	OBRAJE CUE	5	3405	f	1	\N	\N
15002	VILLA N LARRAIN	11	5411	f	1	\N	\N
15003	PUERTO YUNQUE	6	3190	f	1	\N	\N
15004	OMBU LOMAS	5	3405	f	1	\N	\N
15005	PASO GALLEGO	5	3407	f	1	\N	\N
15006	PASO SALDA	5	3407	f	1	\N	\N
15007	PUESTO LATA	5	3480	f	1	\N	\N
15008	PUNTA GRANDE	5	3427	f	1	\N	\N
15009	RINCON DE VENCES	5	3407	f	1	\N	\N
15010	RINCON ZALAZAR	5	3405	f	1	\N	\N
15011	RODEITO	5	3405	f	1	\N	\N
15012	APEADERO GUANACACHE	11	5431	f	1	\N	\N
15013	ROSADITO	5	3407	f	1	\N	\N
15014	KILOMETRO 10650	11	5431	f	1	\N	\N
15015	BA	11	5431	f	1	\N	\N
15016	BODEGA SAN ANTONIO	11	5431	f	1	\N	\N
15017	TIMBO CORA	5	3407	f	1	\N	\N
15018	CARBOMETAL	11	5431	f	1	\N	\N
15019	SANTA INES	6	3191	f	1	\N	\N
15020	VILLA SAN RAMON	5	3407	f	1	\N	\N
15021	CIENAGUITA	11	5431	f	1	\N	\N
15022	CERRO DE LOS BURROS	11	5431	f	1	\N	\N
15023	CERRO DEL MEDIO	11	5431	f	1	\N	\N
15024	ZAPALLOS	5	3407	f	1	\N	\N
15025	CERRO HEDIONDO	11	5431	f	1	\N	\N
15026	CERRO RIQUILIPONCHE	11	5431	f	1	\N	\N
15027	BATELITO	5	3451	f	1	\N	\N
15028	CERRO LOS POZOS	11	5431	f	1	\N	\N
15029	DIQUE LAS CRUCECITAS	11	5431	f	1	\N	\N
15030	COLONIA LA CARMEN	5	3451	f	1	\N	\N
15031	EL INFIERNO	11	5431	f	1	\N	\N
15032	COLONIA MERCEDES COSSIO	5	3450	f	1	\N	\N
15033	ESTANCIA ACEQUION	11	5431	f	1	\N	\N
15034	ESTANCIA EL DURAZNO	11	5431	f	1	\N	\N
15035	LA CHILCA	11	5431	f	1	\N	\N
15036	COLONIA PORVENIR	5	3451	f	1	\N	\N
15037	LOMAS DEL AGUADITAS	11	5431	f	1	\N	\N
15038	COLONIA ROLON COSSIO	5	3450	f	1	\N	\N
15039	LOS NOGALES	11	5431	f	1	\N	\N
15040	POTRANCA	11	5431	f	1	\N	\N
15041	COLONIA SAUCE	5	3450	f	1	\N	\N
15042	CORONA	5	3450	f	1	\N	\N
15043	CURTIEMBRE	5	3450	f	1	\N	\N
15044	YESO OESTE	6	3190	f	1	\N	\N
15045	PUESTO LA CHILCA DE ABAJO	11	5431	f	1	\N	\N
15046	EL ROSARIO	5	3450	f	1	\N	\N
15047	PUNTA DEL MEDANO	11	5435	f	1	\N	\N
15048	SANTA CLARA	11	5431	f	1	\N	\N
15049	EL TATARE	5	3454	f	1	\N	\N
15050	VILLA GENERAL SARMIENTO	11	5431	f	1	\N	\N
15051	EL TRANSITO	5	3454	f	1	\N	\N
15052	FANEGAS	5	3454	f	1	\N	\N
15053	GRANJA AMELIA	5	3450	f	1	\N	\N
15054	ISLA SOLA	5	3450	f	1	\N	\N
15055	AURORA	11	5409	f	1	\N	\N
15056	ITA CURUBI	5	3450	f	1	\N	\N
15057	BARRIO AGUA Y ENERGIA	11	5409	f	1	\N	\N
15058	BARRIO COLON	11	5409	f	1	\N	\N
15059	LA CARLINA	5	3454	f	1	\N	\N
15060	CAMP D P V LA CIENAGA	11	5409	f	1	\N	\N
15061	LA CELIA	5	3454	f	1	\N	\N
15062	CASTA	11	5409	f	1	\N	\N
15063	CIENAGUITA	11	5409	f	1	\N	\N
15064	LA CRUZ	5	3454	f	1	\N	\N
15065	CERRO LA VENTANITA	11	5409	f	1	\N	\N
15066	CERRO TAMBOLAR	11	5409	f	1	\N	\N
15067	LA DIANA	5	3454	f	1	\N	\N
15068	CERRO VILLA LONCITO	11	5409	f	1	\N	\N
15069	LA ELVIRA	5	3454	f	1	\N	\N
15070	LAGUNA PUCU	5	3450	f	1	\N	\N
15071	EL CHILOTE	11	5409	f	1	\N	\N
15072	LOS CEIBOS	5	3454	f	1	\N	\N
15073	IMSA	11	5409	f	1	\N	\N
15074	ISLA DEL SAUCE	11	5409	f	1	\N	\N
15075	MANCHITA	5	3453	f	1	\N	\N
15076	MINA GUALILAN	11	5409	f	1	\N	\N
15077	MARUCHITAS	5	3450	f	1	\N	\N
15078	PORT DEL COLORADO	11	5409	f	1	\N	\N
15079	REFUGIO D P V	11	5409	f	1	\N	\N
15080	CUARTO DISTRITO	6	3150	f	1	\N	\N
15081	MASDEU ESCUELA 197	5	3453	f	1	\N	\N
15082	REFUGIO LOS GAUCHOS	11	5409	f	1	\N	\N
15083	SEPTIMO DISTRITO	6	3150	f	1	\N	\N
15084	ALDEA SAN MIGUEL	6	3116	f	1	\N	\N
15085		5	3453	f	1	\N	\N
15086	8 DE DICIEMBRE	5	3450	f	1	\N	\N
15087	ALDEA SANTA MARIA	6	3123	f	1	\N	\N
15088	PASO BANDERA	5	3454	f	1	\N	\N
15089	PASO CORONEL	5	3450	f	1	\N	\N
15090	EL TUPI KILOMETRO 474	16	3513	f	1	\N	\N
15091	AGUA CERCADA	11	5447	f	1	\N	\N
15092	ALGARROBITOS 1RO	6	3150	f	1	\N	\N
15093	INVERNADA	16	3543	f	1	\N	\N
15094	PASO LOS ANGELES	5	3454	f	1	\N	\N
15095	KILOMETRO 474	16	3513	f	1	\N	\N
15096	PUENTE MACHUCA	5	3454	f	1	\N	\N
15097	BALDE PLUMERITO	11	5447	f	1	\N	\N
15098	LOTE 1	16	3543	f	1	\N	\N
15099	BALDE SAN CARLOS	11	5447	f	1	\N	\N
15100	ALMIRANTE IGLESIAS	6	3150	f	1	\N	\N
15101	PUNTA IFRAN	5	3453	f	1	\N	\N
15102	LOTE 23 SAMUHU	16	3543	f	1	\N	\N
15103	RANEGAS	5	3450	f	1	\N	\N
15104	LOTE 15 LA SABANA	16	3513	f	1	\N	\N
15105	LOTE 9	16	3513	f	1	\N	\N
15106	REMANSO	5	3450	f	1	\N	\N
15107	PUESTO COCHERI	16	3513	f	1	\N	\N
15108	RINCON DE GOMEZ	5	3450	f	1	\N	\N
15109	PUESTO MENDIZABAL	16	3513	f	1	\N	\N
15110	ESTANCIA EL SABALO	16	3513	f	1	\N	\N
15111	RINCON DE PAGO	5	3451	f	1	\N	\N
15112	KILOMETRO 53	16	3543	f	1	\N	\N
15113	BARRANCA COLORADA	11	5447	f	1	\N	\N
15114	ROLON JACINTO	5	3450	f	1	\N	\N
15115	CA	11	5447	f	1	\N	\N
15116	CA	11	5447	f	1	\N	\N
15117	SAN DIONISIO	5	3450	f	1	\N	\N
15118	CASA DE JAVIER	11	5447	f	1	\N	\N
15119	SAN GREGORIO	5	3450	f	1	\N	\N
15120	CHANCHOS	11	5447	f	1	\N	\N
15121	CHICA NEGRA	11	5447	f	1	\N	\N
15122	BOCA DEL TIGRE	6	3150	f	1	\N	\N
15123	CIENAGA	11	5447	f	1	\N	\N
15124	SAN PEDRO	5	3451	f	1	\N	\N
15125	CERRO ASILAN	11	5447	f	1	\N	\N
15126	SOLEDAD	5	3450	f	1	\N	\N
15127	CERRO LA COLORADA	11	5447	f	1	\N	\N
15128	CERRO TRES PUNTAS	11	5447	f	1	\N	\N
15129	TARTARIA	5	3450	f	1	\N	\N
15130	CONDOR MUERTO	11	5447	f	1	\N	\N
15131	CAMPO ESCALES	6	3156	f	1	\N	\N
15132	CORRAL DE PIRCA	11	5447	f	1	\N	\N
15133	CUESTA VIEJO	11	5447	f	1	\N	\N
15134	CULEBRA	11	5447	f	1	\N	\N
15135	CAMPS	6	3150	f	1	\N	\N
15136	DOS MOJONES	11	5447	f	1	\N	\N
15137	VILLA ROLON	5	3451	f	1	\N	\N
15138	CHILECITO	5	3412	f	1	\N	\N
15139	CORSA CUE	5	3414	f	1	\N	\N
15140	LA PALMIRA	5	3414	f	1	\N	\N
15141	MBALGUIAPU	5	3414	f	1	\N	\N
15142	PARAJE IRIBU CUA	5	3412	f	1	\N	\N
15143	SAN FRANCISCO CUE	5	3414	f	1	\N	\N
15144	SAN ISIDRO	5	3414	f	1	\N	\N
15145	SAN JOSE	5	3414	f	1	\N	\N
15146	SAN SALVADOR	5	3414	f	1	\N	\N
15147	CRUCESITAS URQUIZA	6	3150	f	1	\N	\N
15148	YAGUA ROCAU	5	3414	f	1	\N	\N
15149	EL BARRIALITO	11	5447	f	1	\N	\N
15150	EL LECHUZO	11	5447	f	1	\N	\N
15151	EL PLUMERITO	11	5447	f	1	\N	\N
15152	EL RINCON	11	5447	f	1	\N	\N
15153	EL SALTO	11	5447	f	1	\N	\N
15154	CENTINELA	5	3302	f	1	\N	\N
15155	DISTRITO EL SAUCE	6	3150	f	1	\N	\N
15156	EST DE HERRERA VEGAS	11	5447	f	1	\N	\N
15157	EST MARAYES	11	5447	f	1	\N	\N
15158	COLONIA SAN ANTONIO	5	3302	f	1	\N	\N
15159	FILO DEL MOCHO	11	5447	f	1	\N	\N
15160	COLONIA URDANIZ	5	3302	f	1	\N	\N
15161	FINCA DEL JAPONES	11	5447	f	1	\N	\N
15162	COSTA GUAZU	5	3302	f	1	\N	\N
15163	ICHIGUALASTO	11	5447	f	1	\N	\N
15164	ISCHIGUALASTO	11	5447	f	1	\N	\N
15165	EL CENTINELA	5	3302	f	1	\N	\N
15166	JARILLA CHICA	11	5447	f	1	\N	\N
15167	EMPEDRADO LIMPIO	5	3302	f	1	\N	\N
15168	JUNTAS DEL GUANDACOL	11	5447	f	1	\N	\N
15169	ESTANCIA SAN JAVIER	5	3302	f	1	\N	\N
15170	LA CARPA	11	5447	f	1	\N	\N
15171	LA CERCADA	11	5447	f	1	\N	\N
15172	FLORIDA	5	3302	f	1	\N	\N
15173	LA CIENAGUITA	11	5447	f	1	\N	\N
15174	LA CRUZ	11	5447	f	1	\N	\N
15175	GARCITAS	5	3302	f	1	\N	\N
15176	LA ESQUINA	11	5447	f	1	\N	\N
15177	LA MAJADITA	11	5449	f	1	\N	\N
15178	IBIRITANGAY	5	3302	f	1	\N	\N
15179	LA ORQUETA	11	5447	f	1	\N	\N
15180	LA PENCA	11	5447	f	1	\N	\N
15181	LA RIPIERA	11	5447	f	1	\N	\N
15182	LA ROSITA	11	5447	f	1	\N	\N
15183	LA CELESTE	5	3302	f	1	\N	\N
15184	LA SAL	11	5447	f	1	\N	\N
15185	LAPRIDA	11	5447	f	1	\N	\N
15186	LAS HERMANAS	11	5447	f	1	\N	\N
15187	LAS JUNTAS	11	5447	f	1	\N	\N
15188	LAS RAMADITAS	11	5447	f	1	\N	\N
15189	LA HILEORICA	5	3302	f	1	\N	\N
15190	EL TROPEZON	6	3150	f	1	\N	\N
15191	LAS YEGUAS	11	5447	f	1	\N	\N
15192	LOMA ANCHA	11	5447	f	1	\N	\N
15193	LOMA DE COCHO	11	5447	f	1	\N	\N
15194	LAS ANIMAS	5	3302	f	1	\N	\N
15195	LOMA LEONES	11	5447	f	1	\N	\N
15196	LOS LAGARES	11	5447	f	1	\N	\N
15197	LAS DELICIAS	5	3302	f	1	\N	\N
15198	LAS TRES HERMANAS	5	3302	f	1	\N	\N
15199	LOS TRES HERMANOS	5	3302	f	1	\N	\N
15200	PASO TIRANTE	5	3302	f	1	\N	\N
15201	KILOMETRO 148	6	3151	f	1	\N	\N
15202	PUERTO NARANJITO	5	3302	f	1	\N	\N
15203	LA CORVINA	6	3150	f	1	\N	\N
15204	PUNTA MERCEDES	5	3302	f	1	\N	\N
15205	LOS PORONGOS	11	5447	f	1	\N	\N
15206	LOS SANCHEZ	11	5447	f	1	\N	\N
15207	RINCON CHICO	5	3302	f	1	\N	\N
15208	MESADA AGUADA	11	5447	f	1	\N	\N
15209	MICA	11	5447	f	1	\N	\N
15210	RINCON DEL ROSARIO	5	3302	f	1	\N	\N
15211	SALINAS	5	3302	f	1	\N	\N
15212	SAN ISIDRO	5	3302	f	1	\N	\N
15213	LA FLORENCIA	6	3151	f	1	\N	\N
15214	SAN JAVIER	5	3302	f	1	\N	\N
15215	SAN JERONIMO	5	3302	f	1	\N	\N
15216	LA ILUSION	6	3150	f	1	\N	\N
15217	SAN JUAN	5	3302	f	1	\N	\N
15218	SAN JULIAN	5	3302	f	1	\N	\N
15219	SAN PEDRO	5	3302	f	1	\N	\N
15220	LA LOMA	6	3151	f	1	\N	\N
15221	SANGARA	5	3302	f	1	\N	\N
15222	SANTA ANA	5	3302	f	1	\N	\N
15223	SANTA MARIA	5	3302	f	1	\N	\N
15224	SANTO DOMINGO	5	3302	f	1	\N	\N
15225	TRES ARBOLES	5	3302	f	1	\N	\N
15226	MILAGRO	11	5447	f	1	\N	\N
15227	MORTERITO	11	5447	f	1	\N	\N
15228	ULAJAY	5	3302	f	1	\N	\N
15229	NAQUERA	11	5447	f	1	\N	\N
15230	URIBURU	5	3302	f	1	\N	\N
15231	PAMPA DE LOS CABALLOS	11	5447	f	1	\N	\N
15232	VILLA P ARGENTINA	5	3302	f	1	\N	\N
15233	PAMPA GRANDE	11	5447	f	1	\N	\N
15234	VIZCAINO	5	3302	f	1	\N	\N
15235	PASO DE FERREIRA	11	5447	f	1	\N	\N
15236	PASO DE LAMAS	11	5447	f	1	\N	\N
15237	PIEDRA BLANCA	11	5447	f	1	\N	\N
15238	COLONIA GENERAL URIBURU	5	3302	f	1	\N	\N
15239	PIEDRA RAJADA	11	5447	f	1	\N	\N
15240	PILA DE MACHO	11	5447	f	1	\N	\N
15241	LOS CATUTOS	20	8340	f	1	\N	\N
15242	PORT LAS CHILCAS	11	5447	f	1	\N	\N
15243	PORT LAS FRANCAS	11	5447	f	1	\N	\N
15244	POZO DE AGUADITA	11	5447	f	1	\N	\N
15245	PTO CHANQUIA	11	5447	f	1	\N	\N
15246	PTO GORDILLO	11	5447	f	1	\N	\N
15247	PTO LIMA	11	5447	f	1	\N	\N
15248	PTO ROMERO	11	5447	f	1	\N	\N
15249	PTO SAN ISIDRO	11	5447	f	1	\N	\N
15250	BATAL	5	3445	f	1	\N	\N
15251	PTO VEGA	11	5447	f	1	\N	\N
15252	PTO CHAVEZ	11	5447	f	1	\N	\N
15253	PTO HUASI	11	5447	f	1	\N	\N
15254	BONETE	5	3445	f	1	\N	\N
15255	PUERTA DE LA CHILCA	11	5447	f	1	\N	\N
15256	PUNTA BLANCA	11	5447	f	1	\N	\N
15257	PUNTA NORTE	11	5447	f	1	\N	\N
15258	REFUGIO	11	5447	f	1	\N	\N
15259	CABANA	5	3445	f	1	\N	\N
15260	RICHARD	11	5447	f	1	\N	\N
15261	RINCON CHICO	11	5447	f	1	\N	\N
15262	RINCON GRANDE	11	5447	f	1	\N	\N
15263	SANJUANINO	11	5447	f	1	\N	\N
15264	CERRITO	5	3445	f	1	\N	\N
15265	SANTO DOMINGO	11	5447	f	1	\N	\N
15266	SARMIENTO	11	5447	f	1	\N	\N
15267	TAMBERIAS	11	5447	f	1	\N	\N
15268	COLONIA LUJAN	5	3440	f	1	\N	\N
15269	SAN AGUSTIN DEL VALLE FERTIL	11	5449	f	1	\N	\N
15270	YERBA BUENA	11	5447	f	1	\N	\N
15271	COLONIA SAN EUGENIO	5	3440	f	1	\N	\N
15272	COLONIA SAN JOSE	5	3440	f	1	\N	\N
15273	EL COLORADO	8	5595	f	1	\N	\N
15274	COLONIA VEDOYA	5	3445	f	1	\N	\N
15275	ALCETE	6	3127	f	1	\N	\N
15276	CERRO AGUADITAS	11	5401	f	1	\N	\N
15277	EL GIGANTILLO	8	5591	f	1	\N	\N
15278	CERRO AGUILA	11	5401	f	1	\N	\N
15279	COSTA BATEL	5	3445	f	1	\N	\N
15280	ALDEA CHALECO	6	3116	f	1	\N	\N
15281	CERRO BLANCO	11	5401	f	1	\N	\N
15282	CERRO CASA DE PIEDRA	11	5401	f	1	\N	\N
15283	CRUCECITAS	5	3445	f	1	\N	\N
15284	CERRO DIVISADERO	11	5401	f	1	\N	\N
15285	CERRO INFIERNILLO	11	5401	f	1	\N	\N
15286	ALDEA CUESTA	6	3116	f	1	\N	\N
15287	CERRO JAGUEL	11	5401	f	1	\N	\N
15288	CERRO LA FLECHA	11	5401	f	1	\N	\N
15289	ESTANCIA LA SALCEDINA	8	5590	f	1	\N	\N
15290	CERRO LA JARILLA	11	5401	f	1	\N	\N
15291	FERRO	5	3440	f	1	\N	\N
15292	CERRO LAS BARRANCAS	11	5401	f	1	\N	\N
15293	ALDEA EIGENFELD	6	3116	f	1	\N	\N
15294	CERRO LAS PLACETAS	11	5401	f	1	\N	\N
15295	CERRO NEGRO	11	5401	f	1	\N	\N
15296	CERRO PACHACO	11	5401	f	1	\N	\N
15297	KILOMETRO 410	5	3445	f	1	\N	\N
15298	CERRO PIRCAS	11	5401	f	1	\N	\N
15299	CERRO SANTA ROSA	11	5401	f	1	\N	\N
15300	CERRO SASITO	11	5401	f	1	\N	\N
15301	FLORENCIO GARRO	8	5590	f	1	\N	\N
15302	CERRO TAMBOLAR	11	5401	f	1	\N	\N
15303	COLONIA MEROU	6	3116	f	1	\N	\N
15304	CERRO TRES MOGOTES	11	5401	f	1	\N	\N
15305	KILOMETRO 416	5	3445	f	1	\N	\N
15306	CERRO LA CIENAGA	11	5401	f	1	\N	\N
15307	CERRO LA RINCONADA	11	5401	f	1	\N	\N
15308	LA FAVORITA	8	5591	f	1	\N	\N
15309	ALDEA SAN JOSE	6	3116	f	1	\N	\N
15310	DIQUE SOLDANO	11	5401	f	1	\N	\N
15311	HUAICOS	11	5401	f	1	\N	\N
15312	LOS PARAMILLOS	11	5401	f	1	\N	\N
15313	LA CELIA	5	3445	f	1	\N	\N
15314	BARRIO EL TONTAL	11	5401	f	1	\N	\N
15315	LA PASTORIL	5	3440	f	1	\N	\N
15316	PORT DE LOS SOMBREROS	11	5401	f	1	\N	\N
15317	PTO LAS CUEVAS	11	5401	f	1	\N	\N
15318	PTO CORDOVA	11	5401	f	1	\N	\N
15319	LAGUNA SIRENA	5	3445	f	1	\N	\N
15320	PTO DEL AGUA DE PINTO	11	5401	f	1	\N	\N
15321	PTO EL MOLLE	11	5401	f	1	\N	\N
15322	ALDEA SANTA ROSA	6	3116	f	1	\N	\N
15323	PTO LOS PAPAGALLOS	11	5401	f	1	\N	\N
15324	VILLA MEDIA AGUA	11	5401	f	1	\N	\N
15325	LA JACINTITA	8	5591	f	1	\N	\N
15326	LA PORTE	8	5591	f	1	\N	\N
15327	LOS ANGELES DEL BATEL	5	3445	f	1	\N	\N
15328	ARROYO BURGOS	6	3133	f	1	\N	\N
15329	MONTE FLORIDO	5	3440	f	1	\N	\N
15330	LAS TOTORITAS	8	5591	f	1	\N	\N
15331	NARANJITO	5	3440	f	1	\N	\N
15332	ARROYO MARIA	6	3133	f	1	\N	\N
15333	PUENTE BATEL	5	3445	f	1	\N	\N
15334	PUERTA IFRAN	5	3445	f	1	\N	\N
15335	ARROYO PANCHO	6	3111	f	1	\N	\N
15336	LAS VIZCACHAS	8	5590	f	1	\N	\N
15337	BA	6	3100	f	1	\N	\N
15338	CAMPO FERNANDEZ	5	3427	f	1	\N	\N
15339	ALTO GRANDE	8	5543	f	1	\N	\N
15340	ARENALES	8	5539	f	1	\N	\N
15341	BARREAL DE LA PAMPA SECA	8	5539	f	1	\N	\N
15342	CARDOZO PHI	5	3427	f	1	\N	\N
15343	BARREAL PAJARO MUERTO	8	5539	f	1	\N	\N
15344	BUITRERA	8	5539	f	1	\N	\N
15345	CHACRAS	5	3427	f	1	\N	\N
15346	BOCA DEL TIGRE APEADERO FCGU	6	3116	f	1	\N	\N
15347	CA DEL DIABLO	8	5539	f	1	\N	\N
15348	CHAMORRO	5	3427	f	1	\N	\N
15349	CARACOLES	8	5557	f	1	\N	\N
15350	CASILLA	8	5539	f	1	\N	\N
15351	COSTA	5	3427	f	1	\N	\N
15352	CA	8	5621	f	1	\N	\N
15353	COSTA SAN LORENZO	5	3427	f	1	\N	\N
15354	CAMINO A DIAMANTE KM 1	6	3100	f	1	\N	\N
15355	EL PAGO	5	3427	f	1	\N	\N
15356	CERRILLOS NEGROS	8	5539	f	1	\N	\N
15357	CERRO CUPULA	8	5539	f	1	\N	\N
15358	FRANCISCO GAUNA	5	3427	f	1	\N	\N
15359	CERRO LOS DIENTITOS	8	5539	f	1	\N	\N
15360	LA HERMINIA	5	3427	f	1	\N	\N
15361	CERRO POZO	8	5539	f	1	\N	\N
15362	CERRO YALGUARAS	8	5621	f	1	\N	\N
15363	CERRO PELADO	8	5549	f	1	\N	\N
15364	ORATORIO	5	3427	f	1	\N	\N
15365	CERRO ACONCAGUA	8	5500	f	1	\N	\N
15366	CERRO AGUA SALADA	8	5539	f	1	\N	\N
15367	PASITO	5	3427	f	1	\N	\N
15368	CERRO AGUADITA	8	5539	f	1	\N	\N
15369	CA	6	3111	f	1	\N	\N
15370	POTRERO GRANDE	5	3427	f	1	\N	\N
15371	PUNTA GRANDE	5	3405	f	1	\N	\N
15372	SAN ANTONIO	5	3427	f	1	\N	\N
15373	ARROYO GRANDE	5	3470	f	1	\N	\N
15374	CERRO ALOJAMIENTO	8	5539	f	1	\N	\N
15375	CERRO ANGOSTURA	8	5539	f	1	\N	\N
15376	CERRO ASPERO	8	5539	f	1	\N	\N
15377	CALLEJON	5	3470	f	1	\N	\N
15378	CERRO BARAUCA	8	5539	f	1	\N	\N
15379	CAPI VARI	5	3470	f	1	\N	\N
15380	CERRO BAY	8	5539	f	1	\N	\N
15381	CAPIGUARI	5	3470	f	1	\N	\N
15382	CERRO BLANCO	8	5539	f	1	\N	\N
15383	CERRO BONETE	8	5545	f	1	\N	\N
15384	CERRO BRAVO	8	5539	f	1	\N	\N
15385	CERRO CATEDRAL	8	5539	f	1	\N	\N
15386	CERRO CHIQUERO	8	5539	f	1	\N	\N
15387	CERRO CIELO	8	5539	f	1	\N	\N
15388	CERRO CLEMENTINO	8	5539	f	1	\N	\N
15389	ESTANCIA AGUACEROS	5	3470	f	1	\N	\N
15390	CERRO COLOR	8	5539	f	1	\N	\N
15391	CERRO CORTADERAS	8	5539	f	1	\N	\N
15392	CERRO CUERNO	8	5539	f	1	\N	\N
15393	ESTANCIA CERRO VERDE	5	3470	f	1	\N	\N
15394	ESTANCIA GONZALEZ CRUZ	5	3470	f	1	\N	\N
15395	COLONIA LA GAMA	6	3136	f	1	\N	\N
15396	ESTANCIA ITA CAABO	5	3470	f	1	\N	\N
15397	ESTANCIA LA CALERA	5	3470	f	1	\N	\N
15398	ESTANCIA LA MARIA	5	3470	f	1	\N	\N
15399	ESTANCIA MANDURE	5	3470	f	1	\N	\N
15400	ESTANCIA ROSARIO	5	3470	f	1	\N	\N
15401	ESTANCIA SANTA CRUZ	5	3470	f	1	\N	\N
15402	ESTANCIA TUNAS	5	3470	f	1	\N	\N
15403	IBIRA PITA	5	3470	f	1	\N	\N
15404	CERRO DE LAS LE	8	5539	f	1	\N	\N
15405	CERRO DE LOS BURROS	8	5539	f	1	\N	\N
15406	CERRO DE LOS DEDOS	8	5539	f	1	\N	\N
15407	JUSTINO SOLARI	5	3476	f	1	\N	\N
15408	CERRO DE LOS POTRERILLOS	8	5500	f	1	\N	\N
15409	CERRO DEL CHACAY	8	5621	f	1	\N	\N
15410	CERRO DEL MEDIO	8	5539	f	1	\N	\N
15411	CERRO DEL RINCON BAYO	8	5539	f	1	\N	\N
15412	KILOMETRO 287 FCGU	5	3470	f	1	\N	\N
15413	CERRO DURAZNO	8	5539	f	1	\N	\N
15414	CERRO EL GUANACO	8	5539	f	1	\N	\N
15415	KILOMETRO 296	5	3470	f	1	\N	\N
15416	CERRO FUNDICION	8	5539	f	1	\N	\N
15417	CERRO GRANDE	8	5539	f	1	\N	\N
15418	CERRO HORQUETA	8	5539	f	1	\N	\N
15419	LA ESTRELLA	5	3476	f	1	\N	\N
15420	CERRO INVERNADA	8	5539	f	1	\N	\N
15421	CERRO JUAN POBRE	8	5539	f	1	\N	\N
15422	MARIA DEL CARMEN	5	3476	f	1	\N	\N
15423	CERRO L CORRALES	8	5539	f	1	\N	\N
15424	MARIA IDALINA	5	3476	f	1	\N	\N
15425	CERRO LA MANO	8	5539	f	1	\N	\N
15426	NARANJITO	5	3472	f	1	\N	\N
15427	PAIMBRE	5	3472	f	1	\N	\N
15428	PASAJE SANTA JUANA	5	3470	f	1	\N	\N
15429	PASO MESA	5	3470	f	1	\N	\N
15430	LAS CORTADERAS	20	8353	f	1	\N	\N
15431	PASO PUCHETA	5	3472	f	1	\N	\N
15432	PIEDRA ITA PUCU	5	3470	f	1	\N	\N
15433	CERRO LAGA	8	5539	f	1	\N	\N
15434	CERRO MANANTIAL	8	5539	f	1	\N	\N
15435	CERRO MASILLAS	8	5539	f	1	\N	\N
15436	RINCON TRANQUERA GENERAL	5	3470	f	1	\N	\N
15437	SALTO ITA JHASE	5	3470	f	1	\N	\N
15438	SAN CARLOS	5	3472	f	1	\N	\N
15439	SAN EDUARDO	5	3472	f	1	\N	\N
15440	EL PORTON	20	8353	f	1	\N	\N
15441	SAN NICOLAS	5	3472	f	1	\N	\N
15442	EST SOLARI	5	3476	f	1	\N	\N
15443	LAS CHACRAS	20	8353	f	1	\N	\N
15444	TACURAL	5	3470	f	1	\N	\N
15445	CERRO MELOCOTON	8	5539	f	1	\N	\N
15446	CERRO MEXICO	8	5539	f	1	\N	\N
15447	CERRO MONTURA	8	5539	f	1	\N	\N
15448	CERRO NEVADO	8	5621	f	1	\N	\N
15449	TARANGULLO	5	3472	f	1	\N	\N
15450	CERRO PAMPA SECA	8	5539	f	1	\N	\N
15451	CERRO PAN DE AZUCAR	8	5539	f	1	\N	\N
15452	TATARE	5	3472	f	1	\N	\N
15453	CERRO PANTA	8	5539	f	1	\N	\N
15454	CERRO PONDERADO	8	5539	f	1	\N	\N
15455	ARROYO HORQUETA	5	3466	f	1	\N	\N
15456	CERRO PUNTA DE AGUA	8	5539	f	1	\N	\N
15457	CERRO PUNTILLA NEGRA	8	5539	f	1	\N	\N
15458	COLONIA BARRIENTES	5	3220	f	1	\N	\N
15459	CERRO PUNTUDO	8	5539	f	1	\N	\N
15460	CUATRO BOCAS	5	3220	f	1	\N	\N
15461	CERRO PUQUIOS	8	5539	f	1	\N	\N
15462	RANQUIL VEGA	20	8353	f	1	\N	\N
15463	KILOMETRO 120	5	3222	f	1	\N	\N
15464	CERRO RIQUITIPANCHE	8	5539	f	1	\N	\N
15465	CERRO SAN LORENZO	8	5539	f	1	\N	\N
15466	CERRO SANTA MARIA	8	5539	f	1	\N	\N
15467	CERRO SAPO	8	5539	f	1	\N	\N
15468	CERRO TIGRE	8	5539	f	1	\N	\N
15469	CERRO TOLOSA	8	5539	f	1	\N	\N
15470	ESPINILLO NORTE	6	3116	f	1	\N	\N
15471	CERRO TUNDUQUERA	8	5539	f	1	\N	\N
15472	CERRO YARETA	8	5539	f	1	\N	\N
15473	COLON SANDALHO	8	5545	f	1	\N	\N
15474	CERROS COLORADOS	8	5539	f	1	\N	\N
15475	ESTABLECIMIENTO EL CIMARRON	6	3114	f	1	\N	\N
15476	CTO DEL TIGRE	8	5539	f	1	\N	\N
15477	ESTANCIA VILLAVICENCIO	8	5539	f	1	\N	\N
15478	ESTANCIA CASA DE PIEDRA	8	5539	f	1	\N	\N
15479	ESTABLECIMIENTO EL TALA	6	3118	f	1	\N	\N
15480	ESTANCIA CUEVA DEL TORO	8	5539	f	1	\N	\N
15481	ESTANCIA EL CARRIZAL	8	5539	f	1	\N	\N
15482	ESTANCIA SAN MARTIN	8	5539	f	1	\N	\N
15483	ESTANCIA USPALLATA	8	5545	f	1	\N	\N
15484	ESTANCIA LA GAMA	6	3138	f	1	\N	\N
15485	ESTANCIA YALGUARAZ	8	5539	f	1	\N	\N
15486	EL CHA	8	5435	f	1	\N	\N
15487	EL INFIERNO	8	5539	f	1	\N	\N
15488	EL PUESTITO	8	5539	f	1	\N	\N
15489	ESTANCIA JOCOLI	8	5539	f	1	\N	\N
15490	MOYANO	8	5543	f	1	\N	\N
15491	LA BLANCA	5	3466	f	1	\N	\N
15492	GARGANTA DEL LEON	8	5539	f	1	\N	\N
15493	LA ANGOSTURA	8	5539	f	1	\N	\N
15494	LA BOVEDA	8	5539	f	1	\N	\N
15495	LA FLORESTA	5	3466	f	1	\N	\N
15496	LA CASA DEL TIGRE	8	5539	f	1	\N	\N
15497	RICHOIQUE	20	8349	f	1	\N	\N
15498	LA CORTADERA	8	5545	f	1	\N	\N
15499	LA FUNDICION	8	5539	f	1	\N	\N
15500	LA HORQUETA	8	5539	f	1	\N	\N
15501	MOTA PIEDRITAS	5	3220	f	1	\N	\N
15502	LA HULLERA	8	5549	f	1	\N	\N
15503	LA JAULA	8	5539	f	1	\N	\N
15504	LAS CORTADERAS	8	5545	f	1	\N	\N
15505	LAS CANTERAS	8	5539	f	1	\N	\N
15506	LOMA COLORADA	8	5539	f	1	\N	\N
15507	PASO ESTERITO	5	3220	f	1	\N	\N
15508	LOMA DE LOS BURROS	8	5539	f	1	\N	\N
15509	ISLA LYNCH	6	3100	f	1	\N	\N
15510	LOMA SOLA	8	5539	f	1	\N	\N
15511	PASO VALLEJOS	5	3220	f	1	\N	\N
15512	LOMAS BAYAS	8	5539	f	1	\N	\N
15513	SAENZ VALIENTE	5	3222	f	1	\N	\N
15514	LOS CHACAYES	8	5539	f	1	\N	\N
15515	KILOMETRO 116	6	3132	f	1	\N	\N
15516	MINAS SALAGASTA	8	5545	f	1	\N	\N
15517	MONTE BAYO	8	5539	f	1	\N	\N
15518	SAN FRANCISCO	5	3220	f	1	\N	\N
15519	KILOMETRO 131	6	3118	f	1	\N	\N
15520	MONUMENTO AL EJERCITO DE LOS A	8	5539	f	1	\N	\N
15521	SAN VICENTE	5	3466	f	1	\N	\N
15522	KILOMETRO 147	6	3118	f	1	\N	\N
15523	P SAN IGNACIO	8	5539	f	1	\N	\N
15524	SANTA JUANA	5	3466	f	1	\N	\N
15525	KILOMETRO 28	6	3114	f	1	\N	\N
15526	PAMPA YALGUARAZ	8	5539	f	1	\N	\N
15527	PARAMILLO DE LAS VACAS	8	5500	f	1	\N	\N
15528	PLAZA DE MULAS	8	5500	f	1	\N	\N
15529	KILOMETRO 45	6	3116	f	1	\N	\N
15530	SIETE ARBOLES	5	3460	f	1	\N	\N
15531	TEBLENARI	5	3476	f	1	\N	\N
15532	TRES BOCAS	5	3220	f	1	\N	\N
15533	PO DE CONTRABANDISTA	8	5539	f	1	\N	\N
15534	PO DE LA CUMBRE	8	5539	f	1	\N	\N
15535	PO DE LA QUEBRADA HONDA	8	5539	f	1	\N	\N
15536	PO DEL RUBIO	8	5539	f	1	\N	\N
15537	LA BALSA PARANA	6	3113	f	1	\N	\N
15538	CABRED	5	3232	f	1	\N	\N
15539	ESTANCIA LOMATORA	5	3230	f	1	\N	\N
15540	PO VALLE HERMOSO	8	5539	f	1	\N	\N
15541	ESTANCIA LA CAROLINA	5	3230	f	1	\N	\N
15542	POLVAREDAS	8	5551	f	1	\N	\N
15543		5	3230	f	1	\N	\N
15544	PORTILLO DE LOMAS COLORADAS	8	5539	f	1	\N	\N
15545	PASO ROSARIO	5	3230	f	1	\N	\N
15546	RINCON DE YAGUARY	5	3234	f	1	\N	\N
15547	PORTILLO QUEMADO	8	5539	f	1	\N	\N
15548	PORTILLO DE INDIO	8	5539	f	1	\N	\N
15549	SAN ISIDRO	5	3234	f	1	\N	\N
15550	PORTILLO DE LA LAGRIMA VIVA	8	5539	f	1	\N	\N
15551	PORTILLO LA PAMPA	8	5539	f	1	\N	\N
15552	PORTILLO DE LAS VACAS	8	5539	f	1	\N	\N
15553	PORTILLO DEL MEDIO	8	5539	f	1	\N	\N
15554	PORTILLO DEL NORTE	8	5539	f	1	\N	\N
15555	PORTILLO DEL TIGRE	8	5539	f	1	\N	\N
15556	ACU	5	3420	f	1	\N	\N
15557	PUESTO ESCONDIDO	8	5539	f	1	\N	\N
15558	PUESTO EL PERAL	8	5539	f	1	\N	\N
15559	ANGUA	5	3420	f	1	\N	\N
15560	PUESTO SANTA CLARA DE ARRIBA	8	5539	f	1	\N	\N
15561	PUESTO CARRIZALITO	8	5539	f	1	\N	\N
15562	ARROYO CEIBAL	5	3416	f	1	\N	\N
15563	PUESTO AGUA DE ZANJON	8	5539	f	1	\N	\N
15564	PUESTO CHAMBON	8	5539	f	1	\N	\N
15565	CARMAN	5	3420	f	1	\N	\N
15566	PUESTO EL TOTORAL	8	5539	f	1	\N	\N
15567	PUESTO GUAMPARITO	8	5539	f	1	\N	\N
15568	CASUARINAS	5	3420	f	1	\N	\N
15569	PUESTO LOS PAJARITOS	8	5539	f	1	\N	\N
15570	PUESTO LA GRUTA	8	5539	f	1	\N	\N
15571	PUESTO LA MOJADA	8	5539	f	1	\N	\N
15572	PUESTO LAS HIGUERAS	8	5539	f	1	\N	\N
15573	COSTA DE ARROYO SAN LORENZO	5	3416	f	1	\N	\N
15574	PUESTO LOS ALOJAMIENTOS	8	5539	f	1	\N	\N
15575	COLONIA ZABALA	11	5425	f	1	\N	\N
15576	DOS OMBUES	5	3416	f	1	\N	\N
15577	EL CARMEN	5	3420	f	1	\N	\N
15578	KM 425	5	3420	f	1	\N	\N
15579	PUESTO RIQUITIPANCHE	8	5539	f	1	\N	\N
15580	RODEO GRANDE	8	5539	f	1	\N	\N
15581	GUAZU CORA	5	3420	f	1	\N	\N
15582	JARDIN FLORIDO	5	3420	f	1	\N	\N
15583	LA QUERENCIA	5	3420	f	1	\N	\N
15584	LAGO ARIAS	5	3420	f	1	\N	\N
15585	SAN IGNACIO	8	5539	f	1	\N	\N
15586	LAURETTI	5	3420	f	1	\N	\N
15587	SANTA ELENA	8	5539	f	1	\N	\N
15588	LOMAS	5	3420	f	1	\N	\N
15589	LOMAS SALADAS	5	3420	f	1	\N	\N
15590	VALLE DE USPALLATA	8	5545	f	1	\N	\N
15591	LOS LIRIOS	5	3420	f	1	\N	\N
15592	VEGA DE LOS BURROS	8	5539	f	1	\N	\N
15593	MEDIODIA	5	3420	f	1	\N	\N
15594	VEGAS DE LOS CORRALES DE ARAYA	8	5539	f	1	\N	\N
15595	MIRA FLORES	5	3420	f	1	\N	\N
15596	VILLAVICENCIO	8	5539	f	1	\N	\N
15597	MUCHAS ISLAS	5	3420	f	1	\N	\N
15598	VRA DE LAS VACAS	8	5539	f	1	\N	\N
15599	PAGO ARIAS	5	3420	f	1	\N	\N
15600	ALGARROBITO	8	5537	f	1	\N	\N
15601	ALTO AMARILLO	8	5537	f	1	\N	\N
15602	PARAJE AUGUA	5	3420	f	1	\N	\N
15603	PASO NARANJITO	5	3420	f	1	\N	\N
15604	PASTORES	5	3420	f	1	\N	\N
15605	PASO DE LA ARENA	6	3118	f	1	\N	\N
15606	REAL CUE	5	3416	f	1	\N	\N
15607	CRUZ BLANCA	8	5537	f	1	\N	\N
15608	RINCON DE SAN LORENZO	5	3416	f	1	\N	\N
15609	PASO DE LA BALZA	6	3113	f	1	\N	\N
15610	RINCON SAN PEDRO	5	3420	f	1	\N	\N
15611	PASO DE LAS PIEDRAS	6	3118	f	1	\N	\N
15612	SAN EMILIO	5	3420	f	1	\N	\N
15613	SAN FRANCISCO	5	3420	f	1	\N	\N
15614	ANGACO SUD	11	5417	f	1	\N	\N
15615	SAN NICOLAS	5	3420	f	1	\N	\N
15616	SANTO DOMINGO	5	3420	f	1	\N	\N
15617	SOLEDAD	5	3420	f	1	\N	\N
15618	SOSA CUE	5	3420	f	1	\N	\N
15619	ALBARDON	5	3412	f	1	\N	\N
15620	ARROYO PELON	5	3401	f	1	\N	\N
15621	BUENA VISTA	5	3412	f	1	\N	\N
15622	COLONIA ALVAREZ	5	3401	f	1	\N	\N
15623	COLONIA MARIA ESTHER	5	3401	f	1	\N	\N
15624	PUENTE CARMONA	6	3118	f	1	\N	\N
15625	COLONIA MATILDE	5	3401	f	1	\N	\N
15626	COSTA	5	3401	f	1	\N	\N
15627	PUENTE DEL CHA	6	3111	f	1	\N	\N
15628	PUERTO VIBORAS	6	3129	f	1	\N	\N
15629	COSTA RIO PARANA	5	3401	f	1	\N	\N
15630	PUERTO VIEJO	6	3100	f	1	\N	\N
15631	DESAGUADERO	5	3403	f	1	\N	\N
15632	PUERTO VILLARRUEL	6	3127	f	1	\N	\N
15633	ENSENADA GRANDE	5	3412	f	1	\N	\N
15634	ENSENADITA	5	3412	f	1	\N	\N
15635	QUEBRACHO	6	3109	f	1	\N	\N
15636	INGENIO PRIMER CORRENTINO	5	3401	f	1	\N	\N
15637	ISLA IBATAY	5	3401	f	1	\N	\N
15638	JUAN RAMON VIDAL	5	3401	f	1	\N	\N
15639	MANDINGA	5	3412	f	1	\N	\N
15640	PUERTO GONZALEZ	5	3409	f	1	\N	\N
15641	SAN JOSE	5	3401	f	1	\N	\N
15642	TALA CORA	5	3401	f	1	\N	\N
15643	VILLA CUE	5	3412	f	1	\N	\N
15644	RUTA 138 KILOMETRO 1	6	3100	f	1	\N	\N
15645	AGUIRRE CUE	5	3403	f	1	\N	\N
15646	AGUIRRE LOMAS	5	3403	f	1	\N	\N
15647	CERRO CIENAGA	8	5539	f	1	\N	\N
15648	ALBARDONES	5	3403	f	1	\N	\N
15649	ALTA MORA	5	3403	f	1	\N	\N
15650	SAN MARTIN	6	3113	f	1	\N	\N
15651	ARROYO PONTON	5	3401	f	1	\N	\N
15652	BARGONE	5	3403	f	1	\N	\N
15653	ESTANCIA LA POSTA	11	5431	f	1	\N	\N
15654	BROJA CUE	5	3403	f	1	\N	\N
15655	BREGAIN CUE	5	3403	f	1	\N	\N
15656	BRIGANIS	5	3403	f	1	\N	\N
15657	RINCON CHICO	20	8401	f	1	\N	\N
15658	CAMPO GRANDE	5	3403	f	1	\N	\N
15659	CA	5	3403	f	1	\N	\N
15660	CARABAJAL	5	3403	f	1	\N	\N
15661	PUESTO ANGOSTURA	11	5431	f	1	\N	\N
15662	CARUSO APEADERO FCGU	5	3403	f	1	\N	\N
15663	SANTA MARIA	20	8401	f	1	\N	\N
15664	CAVIA CUE	5	3403	f	1	\N	\N
15665	PUESTO DE ARRIBA	11	5431	f	1	\N	\N
15666	COLONIA LLANO	5	3403	f	1	\N	\N
15667	PUESTO OLGUIN	11	5431	f	1	\N	\N
15668	EL PONTON	5	3403	f	1	\N	\N
15669	EL VASCO	5	3403	f	1	\N	\N
15670	PUESTO SANTA ROSA	11	5431	f	1	\N	\N
15671	EMPEDRADO LIMPIO	5	3403	f	1	\N	\N
15672	ESQUIVEL CUE	5	3403	f	1	\N	\N
15673	GARABATA	5	3403	f	1	\N	\N
15674	ARROYO RANQUILCO	20	8347	f	1	\N	\N
15675	GARRIDO	5	3403	f	1	\N	\N
15676	GDOR JUAN EUSEBIO TORREN	5	3403	f	1	\N	\N
15677	KILOMETRO 31	5	3403	f	1	\N	\N
15678	KILOMETRO 42	5	3403	f	1	\N	\N
15679	KILOMETRO 49	5	3403	f	1	\N	\N
15680	EST LA CIENAGA DE GUALILA	11	5409	f	1	\N	\N
15681	KILOMETRO 55	5	3403	f	1	\N	\N
15682	KILOMETRO 57	5	3403	f	1	\N	\N
15683	KILOMETRO 61	5	3403	f	1	\N	\N
15684	KILOMETRO 76	5	3403	f	1	\N	\N
15685	KILOMETRO 84	5	3403	f	1	\N	\N
15686	KILOMETRO 89	5	3403	f	1	\N	\N
15687	KILOMETRO 95	5	3403	f	1	\N	\N
15688	ESTANCIA BAJO DE LAS TUMANAS	11	5447	f	1	\N	\N
15689	LA ELOISA	5	3403	f	1	\N	\N
15690	LAGUNA ALFONSO	5	3403	f	1	\N	\N
15691	LAS PALMITAS	5	3403	f	1	\N	\N
15692	ESTANCIA EL CHA	11	5447	f	1	\N	\N
15693	LOMAS DE GALARZA	5	3403	f	1	\N	\N
15694	ANTONIO TOMAS	6	3125	f	1	\N	\N
15695	ESTANCIA EL JUMEAL	11	5447	f	1	\N	\N
15696	ESTANCIA EL MOLINO	11	5447	f	1	\N	\N
15697	LOMAS ESQUIVEL	5	3403	f	1	\N	\N
15698	MALOYA	5	3403	f	1	\N	\N
15699	MONTE GRANDE	5	3403	f	1	\N	\N
15700	ORATORIO	5	3403	f	1	\N	\N
15701	PUEBLITO ESPINOSA	5	3403	f	1	\N	\N
15702	RALERA SUD	5	3401	f	1	\N	\N
15703	ESTANCIA LA ESCALERA	11	5447	f	1	\N	\N
15704	ESTANCIA LA FLORIDA	11	5447	f	1	\N	\N
15705	ESTANCIA LA LATA	11	5447	f	1	\N	\N
15706	RIACHUELITO	5	3403	f	1	\N	\N
15707	ESTANCIA QUIROGA	11	5447	f	1	\N	\N
15708	RIACHUELO BARDECI	5	3403	f	1	\N	\N
15709	ALTAMIRANO NORTE	6	3177	f	1	\N	\N
15710	ESTANCIA RIO VERDE	11	5447	f	1	\N	\N
15711	RINCON DE LAS MERCEDES	5	3403	f	1	\N	\N
15712	ESTANCIA SAN ROQUE	11	5447	f	1	\N	\N
15713	SANTA TERESA	5	3403	f	1	\N	\N
15714	ALTAMIRANO SUD	6	3174	f	1	\N	\N
15715	SANTOS LUGARES	5	3403	f	1	\N	\N
15716	SOMBRERO	5	3403	f	1	\N	\N
15717	TIQUINO	5	3403	f	1	\N	\N
15718	ARROYO OBISPO	6	3174	f	1	\N	\N
15719	TRES CRUCES	5	3403	f	1	\N	\N
15720	TRIPOLI	5	3403	f	1	\N	\N
15721	VECINDAD	5	3403	f	1	\N	\N
15722	BACACAY	5	3346	f	1	\N	\N
15723	COSTA GUAVIRAVI	5	3346	f	1	\N	\N
15724	ESTANCIA EL POLEAR	11	5447	f	1	\N	\N
15725	ESTANCIA ELIZONDO	11	5447	f	1	\N	\N
15726	CUATRO BOCAS	6	3174	f	1	\N	\N
15727	EL CHAJA	6	3174	f	1	\N	\N
15728	ESTABLECIMIENTO SAN EDUARDO	6	3177	f	1	\N	\N
15729	ESTABLECIMIENTO SAN EUSEBIO	6	3177	f	1	\N	\N
15730	ESTABLECIMIENTO SAN FRANCISCO	6	3177	f	1	\N	\N
15731	HIPODROMO	6	3174	f	1	\N	\N
15732	KILOMETRO 183	6	3176	f	1	\N	\N
15733	KILOMETRO 220	6	3174	f	1	\N	\N
15734	MOLINO BOB	6	3174	f	1	\N	\N
15735	PRIMER CUARTEL	6	3174	f	1	\N	\N
15736	PUENTE OBISPO	6	3174	f	1	\N	\N
15737	DIST RAICES AL NORTE	6	3177	f	1	\N	\N
15738	SAUCE NORTE	6	3174	f	1	\N	\N
15739	SEGUNDO CUARTEL	6	3174	f	1	\N	\N
15740	SOLA	6	3176	f	1	\N	\N
15741	ESTACION SOLA	6	3176	f	1	\N	\N
15742	KILOMETRO 180	6	3174	f	1	\N	\N
15743	KILOMETRO 189	6	3174	f	1	\N	\N
15744	KILOMETRO 192	6	3174	f	1	\N	\N
15745	KILOMETRO 200	6	3177	f	1	\N	\N
15746	QUITA QUINA	20	8370	f	1	\N	\N
15747	ESTANCIA LA ARBOLEDA	5	3231	f	1	\N	\N
15748	ESTANCIA EL PORVENIR	5	3231	f	1	\N	\N
15749	ESTANCIA LA LOMA ALTA	5	3231	f	1	\N	\N
15750	ESTANCIA LOS MILAGROS	5	3231	f	1	\N	\N
15751	ESTANCIA POZO CUADRADO	5	3231	f	1	\N	\N
15752	ESTANCIA SAN JUAN	5	3231	f	1	\N	\N
15753	ESTANCIA SAN SOLANO	5	3231	f	1	\N	\N
15754	ESTANCIA SOLEDAD	5	3231	f	1	\N	\N
15755	ESTINGANA	5	3346	f	1	\N	\N
15756	LA OLLITA	6	3174	f	1	\N	\N
15757	SAN MIGUEL	5	3231	f	1	\N	\N
15758	ARROYO BALMACEDA	5	3483	f	1	\N	\N
15759	BASTIDORES	5	3483	f	1	\N	\N
15760	CARANDAITI	5	3485	f	1	\N	\N
15761	CARRETA PASO	5	3485	f	1	\N	\N
15762	RINCON DE LAS GUACHAS	6	3174	f	1	\N	\N
15763	CASUALIDAD	5	3483	f	1	\N	\N
15764	COLONIA	5	3485	f	1	\N	\N
15765	COLONIA LA UNION	5	3485	f	1	\N	\N
15766	COLONIA MADARIAGA	5	3485	f	1	\N	\N
15767	ARROYO MOLINO	6	3260	f	1	\N	\N
15768	CURUPAYTI	5	3485	f	1	\N	\N
15769	CURUZU LAUREL	5	3485	f	1	\N	\N
15770	IPACARAPA	5	3485	f	1	\N	\N
15771	LOS SAUCES	5	3485	f	1	\N	\N
15772	MBOI CUA	5	3485	f	1	\N	\N
15773	MONTA	5	3485	f	1	\N	\N
15774	ESTANCIA MARADONA	11	5401	f	1	\N	\N
15775	CATALAN CUE	5	3483	f	1	\N	\N
15776	OBRAJE DEL VASCO	5	3403	f	1	\N	\N
15777	BALENGO	5	3448	f	1	\N	\N
15778	CAFARRE	5	3445	f	1	\N	\N
15779	COSTA SANTA LUCIA	5	3445	f	1	\N	\N
15780	CAPITA MINI	5	3448	f	1	\N	\N
15781	EL SOCORRO	5	3445	f	1	\N	\N
15782	ESTANCIA DEL MEDIO	5	3474	f	1	\N	\N
15783	COLONIA BELGA AMERICANA	6	3244	f	1	\N	\N
15784	ESTERO PIRU	5	3474	f	1	\N	\N
15785	ISLA ALTA	5	3448	f	1	\N	\N
15786	KILOMETRO 382	5	3448	f	1	\N	\N
15787	CAMPO LAS LIEBRES	11	5460	f	1	\N	\N
15788	LA ARMONIA	5	3446	f	1	\N	\N
15789	LA CELINA	5	3474	f	1	\N	\N
15790	LA LOLITA	5	3446	f	1	\N	\N
15791	LA MATILDE	5	3445	f	1	\N	\N
15792	LAGUNA AVALOS	5	3448	f	1	\N	\N
15793	LAS LAGUNAS	5	3446	f	1	\N	\N
15794	LAS MATRERAS	5	3445	f	1	\N	\N
15795	LAUREL	5	3448	f	1	\N	\N
15796	COLONIA LEVEN	6	3244	f	1	\N	\N
15797	LEON CUA	5	3445	f	1	\N	\N
15798	LOMAS FLORIDAS	5	3445	f	1	\N	\N
15799	LUIS GOMEZ	5	3445	f	1	\N	\N
15800	MANANTIALES	5	3448	f	1	\N	\N
15801	MATRERA	5	3448	f	1	\N	\N
15802	MOJON	5	3448	f	1	\N	\N
15803	PASO CHA	5	3474	f	1	\N	\N
15804	PIRRA PUY	5	3448	f	1	\N	\N
15805	AGUADITAS	11	5461	f	1	\N	\N
15806	ROSADO GRANDE	5	3448	f	1	\N	\N
15807	SALDANA	5	3405	f	1	\N	\N
15808	SALINAS GANDES	5	3448	f	1	\N	\N
15809	SAN GUILLERMO	5	3474	f	1	\N	\N
15810	SAN JUAN	5	3448	f	1	\N	\N
15811	SANTA IRENE	5	3474	f	1	\N	\N
15812	SERIANO CUE	5	3446	f	1	\N	\N
15813	TACUARITAS	5	3474	f	1	\N	\N
15814	YAPUCA	5	3474	f	1	\N	\N
15815	YATAY CORA	5	3474	f	1	\N	\N
15816	PIEDRA COLORADA	11	5447	f	1	\N	\N
15817	COLONIA UBAJAY	6	3260	f	1	\N	\N
15818	ALGARROBO PARAJE	5	3445	f	1	\N	\N
15819	PALMIRA	5	3448	f	1	\N	\N
15820	PUEBLO DE JULIO	5	3445	f	1	\N	\N
15821	SAN ANTONIO	5	3474	f	1	\N	\N
15822	EL POTRERO	6	2821	f	1	\N	\N
15823	BOQUERON	5	3340	f	1	\N	\N
15824	CAMBAL	5	3340	f	1	\N	\N
15825	COLONIA SAN MATEO	5	3340	f	1	\N	\N
15826	RAMBLON	8	5435	f	1	\N	\N
15827	COLONIA GOBERNADOR RUIZ	5	3340	f	1	\N	\N
15828	SIERRA ANSILTA	8	5539	f	1	\N	\N
15829	SIERRA DE LAS HIGUERAS	8	5545	f	1	\N	\N
15830	CUAY CHICO	5	3340	f	1	\N	\N
15831	SIERRA DEL TONTAL	8	5539	f	1	\N	\N
15832	DON MAXIMO	5	3340	f	1	\N	\N
15833	ESTANCIA BUENA VISTA	5	3340	f	1	\N	\N
15834	ESTANCIA CASURINA	5	3340	f	1	\N	\N
15835	ESTANCIA BELLA VISTA	6	3272	f	1	\N	\N
15836	ESTANCIA DURRUTI	5	3340	f	1	\N	\N
15837	ESTANCIA EL OMBU	5	3340	f	1	\N	\N
15838	ESTANCIA SAN MATEO	5	3340	f	1	\N	\N
15839	ESTANCIA SAN MIGUEL	5	3340	f	1	\N	\N
15840	ESTANCIA COLONIA EL OMBU	6	3272	f	1	\N	\N
15841	GOBERNADOR RUIZ	5	3340	f	1	\N	\N
15842	GUAY GRANDE	5	3340	f	1	\N	\N
15843	ISLA SAN MATEO	5	3340	f	1	\N	\N
15844	KILOMETRO 891	9	5313	f	1	\N	\N
15845	ESTANCIA COLONIA EL TOROPI	6	3272	f	1	\N	\N
15846	ITA CUA	5	3340	f	1	\N	\N
15847	KILOMETRO 921	9	5313	f	1	\N	\N
15848	LOS BRETES	5	3340	f	1	\N	\N
15849	NUEVO PARAISO	5	3340	f	1	\N	\N
15850	ESTANCIA CNIA LA PRIMAVERA	6	3272	f	1	\N	\N
15851	ESTANCIA COLONIA LA TAPERA	6	3272	f	1	\N	\N
15852	ESTANCIA COLONIA PERIBEBUY	6	3272	f	1	\N	\N
15853	ALGARROBO	8	5533	f	1	\N	\N
15854	ESTANCIA COLONIA SAN PEDRO	6	3272	f	1	\N	\N
15855	PASO CONCEPCION	5	3340	f	1	\N	\N
15856	PUERTO LAS LAJAS	5	3340	f	1	\N	\N
15857	ESTANCIA CNIA SANTA ELENA	6	3272	f	1	\N	\N
15858	LAS TUSCAS	9	5310	f	1	\N	\N
15859	ESTANCIA COLONIA SANTA ELOISA	6	3272	f	1	\N	\N
15860	SE	9	5310	f	1	\N	\N
15861	PUERTO LAS TACUARITAS	5	3340	f	1	\N	\N
15862	PUERTO PIEDRA	5	3340	f	1	\N	\N
15863	ESTANCIA COLONIA SANTA JUANA	6	3272	f	1	\N	\N
15864	SAN ANTONIO	5	3340	f	1	\N	\N
15865	ESTANCIA CNIA STA TERESA	6	3272	f	1	\N	\N
15866	SAN FRANCISCO	5	3340	f	1	\N	\N
15867	SAN GABRIEL	5	3340	f	1	\N	\N
15868	NOGUEIRA	20	8315	f	1	\N	\N
15869	ESTANCIA EL TOROPI	6	3272	f	1	\N	\N
15870	TABLADA	5	3340	f	1	\N	\N
15871	RINCON MERCEDES ESTANCIA	5	3340	f	1	\N	\N
15872	ESTANCIA LOS VASCOS	6	3272	f	1	\N	\N
15873	TOPADOR	5	3340	f	1	\N	\N
15874	TRES TAPERAS	5	3340	f	1	\N	\N
15875	GERIBEBUY	6	3248	f	1	\N	\N
15876	ARISTIA	5	3463	f	1	\N	\N
15877	GOBERNADOR URQUIZA	6	3248	f	1	\N	\N
15878	ARROYO SECO	5	3463	f	1	\N	\N
15879	BARRANCAS	5	3463	f	1	\N	\N
15880	BUENA VENTURA	5	3463	f	1	\N	\N
15881	BUENA VISTA	5	3463	f	1	\N	\N
15882	CAMPO MAIDANA	5	3463	f	1	\N	\N
15883	CAMPO POY	5	3463	f	1	\N	\N
15884	GRUPO PARRERO	6	3244	f	1	\N	\N
15885	CAVI POY	5	3463	f	1	\N	\N
15886	DOS HERMANAS	5	3463	f	1	\N	\N
15887	EL TESORO	5	3463	f	1	\N	\N
15888	EL TIGRE	5	3463	f	1	\N	\N
15889	ESTANCIA RINCON GRANDE	5	3463	f	1	\N	\N
15890	FERRET	5	3463	f	1	\N	\N
15891	LA CONCEPCION	5	3463	f	1	\N	\N
15892	KILOMETRO 108	6	3260	f	1	\N	\N
15893	LA DELICIA	5	3463	f	1	\N	\N
15894	LA ESTRELLA	5	3463	f	1	\N	\N
15895	LA FE	5	3463	f	1	\N	\N
15896	LA GARCIA	5	3463	f	1	\N	\N
15897	KILOMETRO 112	6	3260	f	1	\N	\N
15898	LA LEONOR	5	3463	f	1	\N	\N
15899	LA PORTE	5	3463	f	1	\N	\N
15900	KILOMETRO 115	6	3260	f	1	\N	\N
15901	LAS TAPERAS	5	3463	f	1	\N	\N
15902	LIMAS CUE	5	3463	f	1	\N	\N
15903	KILOMETRO 208	6	3172	f	1	\N	\N
15904	LOMA ALTA	5	3463	f	1	\N	\N
15905	MARTIN GARCIA	5	3463	f	1	\N	\N
15906	KILOMETRO 231	6	3170	f	1	\N	\N
15907	PASO BERMUDEZ	5	3463	f	1	\N	\N
15908	PASO DE MULA	5	3463	f	1	\N	\N
15909	KILOMETRO 242	6	3272	f	1	\N	\N
15910	PUJOL BEDOYA	5	3463	f	1	\N	\N
15911	PUNTAS DE FRANCISCO GOMEZ	5	3463	f	1	\N	\N
15912	PUNTAS DEL TIGRE	5	3463	f	1	\N	\N
15913	KILOMETRO 244	6	3272	f	1	\N	\N
15914	RINCON DE ANIMAS	5	3463	f	1	\N	\N
15915	RINCON DEL TIGRE	5	3463	f	1	\N	\N
15916	KILOMETRO 253	6	3272	f	1	\N	\N
15917	SAN JOSE	5	3463	f	1	\N	\N
15918	SAN LUIS CUE	5	3463	f	1	\N	\N
15919	LOS SAUCES	8	5537	f	1	\N	\N
15920	SANTA ROSA	5	3463	f	1	\N	\N
15921	SANTA TERESA	5	3463	f	1	\N	\N
15922	EL TROMEN	20	8353	f	1	\N	\N
15923	KILOMETRO 268	6	3263	f	1	\N	\N
15924	SAUCESITO	5	3463	f	1	\N	\N
15925	TULUMAYA	8	5533	f	1	\N	\N
15926	SOTO	5	3463	f	1	\N	\N
15927	VILLA ORTIZ	5	3463	f	1	\N	\N
15928	SAN MARTIN	5	3463	f	1	\N	\N
15929	KILOMETRO 270	6	3261	f	1	\N	\N
15930	VILLA SOTO	5	3463	f	1	\N	\N
15931	VILLA TESARO	5	3463	f	1	\N	\N
15932	KILOMETRO 283	6	3263	f	1	\N	\N
15933	CERRILLOS AL SUD	8	5501	f	1	\N	\N
15934	KILOMETRO 293	6	3263	f	1	\N	\N
15935	COLONIA FUNES	8	5509	f	1	\N	\N
15936	DIQUE RIO MENDOZA	8	5507	f	1	\N	\N
15937	EL CARRIZAL DE ABAJO	8	5509	f	1	\N	\N
15938	LA AMIGUITA	6	3244	f	1	\N	\N
15939	EL SALTO	8	5549	f	1	\N	\N
15940	GLACIARES DEL RIO BLANCO	8	5549	f	1	\N	\N
15941	LOS FILTROS	8	5505	f	1	\N	\N
15942	PUESTO LA JARILLA	8	5507	f	1	\N	\N
15943	LA BARRACA	6	3260	f	1	\N	\N
15944	LUIN COCO	20	8353	f	1	\N	\N
15945	VILLA LUJAN	5	3481	f	1	\N	\N
15946	LA GOYA	6	3260	f	1	\N	\N
15947	LA SESTEADA	6	3260	f	1	\N	\N
15948	PALAU	20	8353	f	1	\N	\N
15949	ALTO DEL PLOMO	8	5549	f	1	\N	\N
15950	CA	20	8375	f	1	\N	\N
15951	LAS CARDITAS	8	5549	f	1	\N	\N
15952	ESTANCIA EL CARMEN	5	3460	f	1	\N	\N
15953	LAS COLONIAS	8	5509	f	1	\N	\N
15954	PASO ANCHO	5	3460	f	1	\N	\N
15955	ADOLFO E CARRANZA	9	5263	f	1	\N	\N
15956	AMPATA	9	5300	f	1	\N	\N
15957	CARRIZAL	9	5306	f	1	\N	\N
15958	CARRIZAL ESTACION FCGB	9	5300	f	1	\N	\N
15959	CHUMBICHA	9	5300	f	1	\N	\N
15960	EL BARRIAL	9	5301	f	1	\N	\N
15961	LINEA 19	6	3244	f	1	\N	\N
15962	EL CANTADERO	9	5300	f	1	\N	\N
15963	LINEA 20	6	3244	f	1	\N	\N
15964	FINCA LOS ALAMOS	8	5531	f	1	\N	\N
15965	EL MEDANO	9	5263	f	1	\N	\N
15966	EL PLUMERILLO	9	5300	f	1	\N	\N
15967	EL QUEBRACHO	9	5301	f	1	\N	\N
15968	LINEA 24	6	3170	f	1	\N	\N
15969	ESTACION 69	9	5300	f	1	\N	\N
15970	FLAMENCO	9	5300	f	1	\N	\N
15971	JESUS MARIA	9	5300	f	1	\N	\N
15972	LINEA 25	6	3170	f	1	\N	\N
15973	KILOMETRO 861	9	5300	f	1	\N	\N
15974	KILOMETRO 875	9	5300	f	1	\N	\N
15975	LA FLOR	9	5300	f	1	\N	\N
15976	LA LANCHA	9	5300	f	1	\N	\N
15977	LIONEL	6	3244	f	1	\N	\N
15978	LA LATA	9	5300	f	1	\N	\N
15979	LAS CA	9	5300	f	1	\N	\N
15980	AGUA DE DIAZ	8	5545	f	1	\N	\N
15981	LAS HIGUERILLAS	9	5300	f	1	\N	\N
15982	BARRA BONITA	19	3357	f	1	\N	\N
15983	LAS PADERCITAS	9	5300	f	1	\N	\N
15984	QUININELIU	20	8341	f	1	\N	\N
15985	POZO ESCONDIDO	9	5300	f	1	\N	\N
15986	CAMPOS SALLES	19	3363	f	1	\N	\N
15987	SAN AGUSTIN	9	5300	f	1	\N	\N
15988	SAN GUILLERMO	9	5300	f	1	\N	\N
15989	FILEMON POSE	19	3363	f	1	\N	\N
15990	SAN JAVIER	9	5300	f	1	\N	\N
15991	SAN JUAN	9	5300	f	1	\N	\N
15992	SANTA ROSA	9	5300	f	1	\N	\N
15993	SANTO DOMINGO	9	5300	f	1	\N	\N
15994	AGUA RICA	8	5611	f	1	\N	\N
15995	COLONIA AZARA	19	3350	f	1	\N	\N
15996	NOVIBUCO PRIMERO	6	3170	f	1	\N	\N
15997	SIERRA BRAVA	9	5301	f	1	\N	\N
15998	BARREAL JOSE LUIS	8	5613	f	1	\N	\N
15999	BA	8	5611	f	1	\N	\N
16000	PUERTO AZARA	19	3350	f	1	\N	\N
16001	LOTE 117	19	3317	f	1	\N	\N
16002	ARROYO	19	3300	f	1	\N	\N
16003	PASO DEL MOLINO	6	3260	f	1	\N	\N
16004	DON HORACIO	19	3300	f	1	\N	\N
16005	EL REPOSO	19	3300	f	1	\N	\N
16006	EL TROPEZON	19	3300	f	1	\N	\N
16007	ESTANCIA ITAEMBE	19	3300	f	1	\N	\N
16008	ITAEMBE MINI	19	3300	f	1	\N	\N
16009	CHARCO VACAS	8	5613	f	1	\N	\N
16010	COIHUECO NORTE	8	5611	f	1	\N	\N
16011	EL CENIZO	8	5645	f	1	\N	\N
16012	KILOMETRO 595	19	3300	f	1	\N	\N
16013	EL MOLLAR	8	5611	f	1	\N	\N
16014	LA MILAGROSA	19	3300	f	1	\N	\N
16015	EX FORTIN MALARGUE	8	5611	f	1	\N	\N
16016	PUEBLO NUEVO	6	3170	f	1	\N	\N
16017	LA DIVISORIA	8	5549	f	1	\N	\N
16018	LAS VERTIENTES	19	3300	f	1	\N	\N
16019	LA VALENCIANA	8	5611	f	1	\N	\N
16020	PEDRO NU	19	3300	f	1	\N	\N
16021	PUERTO RINCON ESCALONA	8	5613	f	1	\N	\N
16022	PUERTO CAMPINCHUELO	6	3261	f	1	\N	\N
16023	PUESTO AGUA DE LA MERINA	8	5613	f	1	\N	\N
16024	SANTA CATALINA	5	3196	f	1	\N	\N
16025	PUESTO GENTILE	8	5611	f	1	\N	\N
16026	PUERTO VIEJO	6	3260	f	1	\N	\N
16027	REFUGIO MILITAR GRAL ALVARADO	8	5613	f	1	\N	\N
16028	SAN JOSE CAACATI	5	3407	f	1	\N	\N
16029	TAPERA DE LOS VIEJOS	8	5613	f	1	\N	\N
16030	LAS TAGUAS	8	5613	f	1	\N	\N
16031	LOMA JAGUEL DEL GAUCHO	8	5613	f	1	\N	\N
16032	LOS ARROYOS	8	5611	f	1	\N	\N
16033	ALGARROBAL PUISOYE	5	3405	f	1	\N	\N
16034	PUERTO LUJAN	19	3300	f	1	\N	\N
16035	LUANCO	8	5611	f	1	\N	\N
16036	OJO DE AGUA	8	5611	f	1	\N	\N
16037	LA ROTONDA	19	3300	f	1	\N	\N
16038	VILLA EMILIA	19	3300	f	1	\N	\N
16039	TRES ALDEAS	6	3170	f	1	\N	\N
16040	LA LOMA TORRENT	5	3344	f	1	\N	\N
16041	SANTA CRUZ	9	5301	f	1	\N	\N
16042	COLONIA CUNCI	19	3382	f	1	\N	\N
16043	COLONIA DELICIA	19	3382	f	1	\N	\N
16044	COLONIA DURAN	19	3382	f	1	\N	\N
16045	PUERTO MADO	19	3382	f	1	\N	\N
16046	PUERTO PATICAA	19	3382	f	1	\N	\N
16047	VILLA SAN JUSTO	6	3262	f	1	\N	\N
16048	PUERTO EL DORADO	19	3382	f	1	\N	\N
16049	CAMPI	19	3366	f	1	\N	\N
16050	PARAJE ESTELINA	19	3366	f	1	\N	\N
16051	PARAJE DOS HERMANAS	19	3360	f	1	\N	\N
16052	PARAJE GRANADO	19	3366	f	1	\N	\N
16053	PARAJE INTERCONTINENTAL	19	3366	f	1	\N	\N
16054	CAMPO ALEGRE	19	3366	f	1	\N	\N
16055	COLONIA EL PESADO	19	3366	f	1	\N	\N
16056	INVERNADA	5	3454	f	1	\N	\N
16057	COLONIA TRES MARIAS	19	3366	f	1	\N	\N
16058	PARAJE AZOPARDO	19	3366	f	1	\N	\N
16059	HOTEL PORTEZUELO DEL VIENTO	8	5613	f	1	\N	\N
16060	PARAJE VILLA UNION	19	3366	f	1	\N	\N
16061	ARROYO JACINTO	6	3101	f	1	\N	\N
16062	ALTA UNION	19	3364	f	1	\N	\N
16063	COLONIA CHAFARIZ	19	3364	f	1	\N	\N
16064	COLONIA PRIMAVERA	19	3364	f	1	\N	\N
16065	PALO LABRADO	9	5380	f	1	\N	\N
16066	CRUCE LONDERO	19	3364	f	1	\N	\N
16067	GUAIBICHU	19	3364	f	1	\N	\N
16068	LAS MERCEDES	19	3364	f	1	\N	\N
16069	MESA REDONDA	19	3364	f	1	\N	\N
16070	MIGUEL GUEMES	19	3364	f	1	\N	\N
16071	MOCONA	19	3364	f	1	\N	\N
16072	PUERTO PARAISO	19	3364	f	1	\N	\N
16073	RIO YABOTAY	19	3364	f	1	\N	\N
16074	ESTABLECIMIENTO PUNTA ALTA	6	3155	f	1	\N	\N
16075	CU	19	3364	f	1	\N	\N
16076	EL SOCORRO	19	3364	f	1	\N	\N
16077	CAA CARAI	5	3302	f	1	\N	\N
16078	KILOMETRO 286	19	3364	f	1	\N	\N
16079	LUJAN	19	3364	f	1	\N	\N
16080	LOS CORRALES	8	5621	f	1	\N	\N
16081	PARAISO	19	3364	f	1	\N	\N
16082	PUERTO LIBERTAD	19	3370	f	1	\N	\N
16083	SEGUNDA ZONA	19	3374	f	1	\N	\N
16084	PLANCHADA BANDERITA	19	3370	f	1	\N	\N
16085	PUERTO CANOAS	19	3370	f	1	\N	\N
16086	PUERTO PAULITO	19	3370	f	1	\N	\N
16087	LA PUPI	5	3358	f	1	\N	\N
16088	PUERTO YACUY	19	3370	f	1	\N	\N
16089	VILLA FLOR	19	3370	f	1	\N	\N
16090	PUERTO WANDA	19	3370	f	1	\N	\N
16091	TIRICA	19	3370	f	1	\N	\N
16092	LIBERTAD	5	3302	f	1	\N	\N
16093	LOMA ALTA	5	3302	f	1	\N	\N
16094	LOMA NEGRA	5	3302	f	1	\N	\N
16095	LOMA POY	5	3302	f	1	\N	\N
16096	LOS GEMELOS	5	3302	f	1	\N	\N
16097	PUESTO LA CACHACA	8	5613	f	1	\N	\N
16098	PUESTO LA NEGRITA	8	5613	f	1	\N	\N
16099	PUESTO LA NIEBLA	8	5613	f	1	\N	\N
16100	PUESTO LA PORTE	8	5613	f	1	\N	\N
16101	COLONIA TARANCO	19	3315	f	1	\N	\N
16102	KILOMETRO 26	19	3315	f	1	\N	\N
16103	PUESTO LA SUIZA	8	5613	f	1	\N	\N
16104	CITRUS	19	3384	f	1	\N	\N
16105	COLONIA SANTA TERESA	19	3384	f	1	\N	\N
16106	ESTANCIA SANTA RITA	19	3384	f	1	\N	\N
16107	KILOMETRO 34	19	3384	f	1	\N	\N
16108	PUESTO MARFIL	8	5611	f	1	\N	\N
16109	KILOMETRO 60	19	3384	f	1	\N	\N
16110	PUESTO RINCON DEL SAUCE	8	5613	f	1	\N	\N
16111	LA MISIONERA	19	3384	f	1	\N	\N
16112	PUESTO LA INVERNADA	8	5613	f	1	\N	\N
16113	LA POSTA	19	3384	f	1	\N	\N
16114	PUESTO MALO	8	5613	f	1	\N	\N
16115	MACACA	19	3384	f	1	\N	\N
16116	MACACO	19	3384	f	1	\N	\N
16117	VILLA OJO DE AGUA	19	3384	f	1	\N	\N
16118	KILMETRO 165	6	3153	f	1	\N	\N
16119	CRUCECITAS SANTA LUCIA	5	3440	f	1	\N	\N
16120	DO	19	3360	f	1	\N	\N
16121	VILLA SARUBBI	19	3360	f	1	\N	\N
16122	VILLA UNION	19	3384	f	1	\N	\N
16123	COLONIA FLORIDA	19	3384	f	1	\N	\N
16124	SIERRA DE ORO	19	3360	f	1	\N	\N
16125	PUERTO NUEVO	19	3322	f	1	\N	\N
16126	TACUARA	19	3322	f	1	\N	\N
16127	SANTA LUCIA 9 DE JULIO	5	3445	f	1	\N	\N
16128	INVERNADA DE ITACARUARE	19	3353	f	1	\N	\N
16129	ASERRADERO ECHEVERRIA	19	3364	f	1	\N	\N
16130	ASERRADERO PI	19	3364	f	1	\N	\N
16131	COLONIA FORTALEZA	19	3364	f	1	\N	\N
16132	COLONIA GRAMADO	19	3364	f	1	\N	\N
16133	COLONIA JUANITA	19	3364	f	1	\N	\N
16134	PASO DEL ABRA	6	3153	f	1	\N	\N
16135	COLONIA LA CHILLITA	19	3364	f	1	\N	\N
16136	COLONIA LA GRUTA	19	3364	f	1	\N	\N
16137	COLONIA LA POLACA	19	3364	f	1	\N	\N
16138	COLONIA MONDORI	19	3364	f	1	\N	\N
16139	COLONIA PADUAN	19	3364	f	1	\N	\N
16140	PUERTO ESQUINA	6	3155	f	1	\N	\N
16141	COLONIA PALMERA	19	3364	f	1	\N	\N
16142	COLONIA PUERTO ROSALES	19	3364	f	1	\N	\N
16143	COLONIA SIETE ESTRELLAS	19	3364	f	1	\N	\N
16144	PUERTO LOPEZ	6	3101	f	1	\N	\N
16145	SANTA ROSA	19	3364	f	1	\N	\N
16146	VILLA DON BOSCO	19	3364	f	1	\N	\N
16147	QUEBRACHITOS	6	3153	f	1	\N	\N
16148	RINCON DE CORREA	8	5611	f	1	\N	\N
16149	ESTANCIA LA ARGENTINA	8	5577	f	1	\N	\N
16150	RINCON DE NOGOYA	6	3155	f	1	\N	\N
16151	BAJADA DEL SAUCE	8	5569	f	1	\N	\N
16152	CEPILLO VIEJO	8	5569	f	1	\N	\N
16153	COLONIA CHATO	8	5569	f	1	\N	\N
16154	DIVISADERO NEGRO	8	5569	f	1	\N	\N
16155	JAUCHA	8	5569	f	1	\N	\N
16156	LOS TOSCALES	8	5569	f	1	\N	\N
16157	VILLA ANGELICA	6	2000	f	1	\N	\N
16158	VILLA LIBERTAD	6	3228	f	1	\N	\N
16159	ALDEA SAN GREGORIO	6	3287	f	1	\N	\N
16160	ALDEA SAN JORGE	6	3252	f	1	\N	\N
16161	SAN FRANCISCO GUAVIRARI	5	3232	f	1	\N	\N
16162	CAMPO DE VILLAMIL	6	3241	f	1	\N	\N
16163	PORTILLO DE LA YESERA	8	5569	f	1	\N	\N
16164	PORTILLO DE LAS CABEZAS	8	5569	f	1	\N	\N
16165	PORTILLO DEL PAPAL	8	5569	f	1	\N	\N
16166	PORTILLO DEL VIENTO	8	5569	f	1	\N	\N
16167	PORTILLO OCCIDENTAL DEL BAYO	8	5569	f	1	\N	\N
16168	PORTILLO PEDERNALES	8	5569	f	1	\N	\N
16169	LA CIENAGA	9	5350	f	1	\N	\N
16170	PUESTO CANALES	8	5569	f	1	\N	\N
16171	PUESTO EL CARRIZALITO	8	5569	f	1	\N	\N
16172	PUESTO J CASTRO	8	5569	f	1	\N	\N
16173	SAN JOSE	9	5350	f	1	\N	\N
16174	PUESTO LUFFI	8	5569	f	1	\N	\N
16175	PUESTO LUNA	8	5569	f	1	\N	\N
16176	PUESTO MALLIN	8	5569	f	1	\N	\N
16177	PUESTO OJO DE AGUA	8	5569	f	1	\N	\N
16178	PUESTO P MONTRIEL	8	5569	f	1	\N	\N
16179	PUESTO RINCON DE LA PAMPA	8	5569	f	1	\N	\N
16180	PUESTO SECO	8	5569	f	1	\N	\N
16181	PUESTO SOSA	8	5569	f	1	\N	\N
16182	PUESTO VIUDA DE ESTRELLA	8	5569	f	1	\N	\N
16183	COLONIA GAIMAN	5	3485	f	1	\N	\N
16184	COLONIA EGIDO	6	3240	f	1	\N	\N
16185	COLONIA ESPINDOLA	6	3252	f	1	\N	\N
16186	NARANJITO SAN ROQUE	5	3448	f	1	\N	\N
16187	COLONIA FEIMBERG	6	3252	f	1	\N	\N
16188	COLONIA GUIBURG	6	3252	f	1	\N	\N
16189	SALDANA 9 DE JULIO	5	3445	f	1	\N	\N
16190	COLONIA LA BLANQUITA	6	3254	f	1	\N	\N
16191	LAGUNA DE VACAS	17	9121	f	1	\N	\N
16192	COLONIA ATUEL	8	5623	f	1	\N	\N
16193	COLONIA LA MORENITA	6	3254	f	1	\N	\N
16194	COM NAC DE ENERGIA ATOMICA	8	5600	f	1	\N	\N
16195	COLONIA LA PAMPA	6	3254	f	1	\N	\N
16196	CUPILES	8	5595	f	1	\N	\N
16197	CARRIZALILLO	9	5385	f	1	\N	\N
16198	CASAGATE	9	5385	f	1	\N	\N
16199	EL CARRIZAL	9	5475	f	1	\N	\N
16200	EL ALGARROBO	8	5595	f	1	\N	\N
16201	LA AGUADITA	9	5385	f	1	\N	\N
16202	LAS BARRANCAS	9	5471	f	1	\N	\N
16203	EL VILTEGUINO	8	5594	f	1	\N	\N
16204	ESTANCIA LAS CHILCAS	8	5595	f	1	\N	\N
16205	LA LATA	8	5600	f	1	\N	\N
16206	LAGUNITA	8	5527	f	1	\N	\N
16207	FRONTERA DE RIO PICO	17	9225	f	1	\N	\N
16208	NEGRO QUEMADO	8	5623	f	1	\N	\N
16209	NIHUIL	8	5605	f	1	\N	\N
16210	LAGO PAZ	17	9225	f	1	\N	\N
16211	COLONIA VILLAGUAYCITO	6	3241	f	1	\N	\N
16212	CURUPI	6	3240	f	1	\N	\N
16213	EL CARBALINO	8	5592	f	1	\N	\N
16214	LA BANDERA	8	5592	f	1	\N	\N
16215	LOMA LARGA	9	5385	f	1	\N	\N
16216	EMPALME NEILD	6	3240	f	1	\N	\N
16217	PULUCHAN	9	5385	f	1	\N	\N
16218	SAN PEDRO	9	5385	f	1	\N	\N
16219	SAN RAMON	9	5385	f	1	\N	\N
16220	CASA DE LAS PE	8	5560	f	1	\N	\N
16221	SAN ROQUE	9	5385	f	1	\N	\N
16222	COLONIA DE LAS MULAS	8	5560	f	1	\N	\N
16223	COLONIA DEL DIABLO	8	5560	f	1	\N	\N
16224	COLONIA FARO	8	5560	f	1	\N	\N
16225	COLONIA LA ESCONDIDA	8	5560	f	1	\N	\N
16226	COLONIA LA TORRECILLA	8	5560	f	1	\N	\N
16227	COLONIA LOS OSCUROS	8	5560	f	1	\N	\N
16228	COLONIA LOS TAPONES	8	5560	f	1	\N	\N
16229	DIQUE DEL VALLE DE UCO	8	5560	f	1	\N	\N
16230	EL PORTILLO	8	5560	f	1	\N	\N
16231	KILOMETRO 160	6	3142	f	1	\N	\N
16232	EL TOPON	8	5560	f	1	\N	\N
16233	EL TOSCAL	8	5560	f	1	\N	\N
16234	ESTANCIA MALLEA	8	5560	f	1	\N	\N
16235	ESTANCIA AVEIRO	8	5560	f	1	\N	\N
16236	ESTANCIA BELLA VISTA	8	5560	f	1	\N	\N
16237	KILOMETRO 279	6	3240	f	1	\N	\N
16238	ESTANCIA CORREA	8	5560	f	1	\N	\N
16239	ESTANCIA EL CARRIZALITO	8	5560	f	1	\N	\N
16240	ESTANCIA GUINAZU	8	5560	f	1	\N	\N
16241	KILOMETRO 284	6	3240	f	1	\N	\N
16242	ESTANCIA LA ROSA	8	5560	f	1	\N	\N
16243	ESTANCIA LAS HIGUERAS	8	5560	f	1	\N	\N
16244	ESTANCIA LOS CHACAYES	8	5560	f	1	\N	\N
16245	KILOMETRO 285	6	3240	f	1	\N	\N
16246	ESTANCIA SILVA	8	5560	f	1	\N	\N
16247	LAS PINTADAS	8	5560	f	1	\N	\N
16248	LOMA CHATA	8	5560	f	1	\N	\N
16249	LOS COMETIERRAS	8	5560	f	1	\N	\N
16250	KILOMETRO 288	6	3240	f	1	\N	\N
16251	PASO LOS PALOS	8	5560	f	1	\N	\N
16252	PORTILLO DE PINQUENES	8	5560	f	1	\N	\N
16253	PORTILLO DEL DIABLO	8	5560	f	1	\N	\N
16254	POTRERO SAN PABLO	8	5560	f	1	\N	\N
16255	KILOMETRO 306	6	3252	f	1	\N	\N
16256	PUESTO EL MANZANO	8	5560	f	1	\N	\N
16257	PUESTO LA TOSCA	8	5560	f	1	\N	\N
16258	PUESTO MANZANITO	8	5560	f	1	\N	\N
16259	KILOMETRO 325	6	3254	f	1	\N	\N
16260	PUESTO MIRONDA	8	5560	f	1	\N	\N
16261	PUESTO SANTA MARIA	8	5560	f	1	\N	\N
16262	LA JOYA	6	3244	f	1	\N	\N
16263	EL ZAMPAL	8	5561	f	1	\N	\N
16264	GUALTALLARY	8	5561	f	1	\N	\N
16265	LA ARBOLEDA	8	5561	f	1	\N	\N
16266	PUESTO ALFARFA	8	5561	f	1	\N	\N
16267	PUESTO LA JERILLA	8	5561	f	1	\N	\N
16268	LAGUNA LARGA	6	3241	f	1	\N	\N
16269	SANTA CLARA	8	5561	f	1	\N	\N
16270	LAS PAJITAS	6	3240	f	1	\N	\N
16271	LUCAS NORTE	6	3241	f	1	\N	\N
16272	MIGUEL J PERLIZA	6	3246	f	1	\N	\N
16273	MOJONES NORTE	6	3241	f	1	\N	\N
16274	CHA	9	5361	f	1	\N	\N
16275	MOJONES SUR PRIMERO	6	3241	f	1	\N	\N
16276	EL POTRERILLO	9	5361	f	1	\N	\N
16277	LA HIGUERA	9	5361	f	1	\N	\N
16278	MOJONES SUR SEGUNDO	6	3241	f	1	\N	\N
16279	SANTO DOMINGO FAMATINA	9	5361	f	1	\N	\N
16280	PASO DE LA LAGUNA	6	3241	f	1	\N	\N
16281	PASO DE LA LEGUA	6	3240	f	1	\N	\N
16282	PUEBLO DOMINGUEZ	6	3246	f	1	\N	\N
16283	PUENTE DE LUCAS	6	3216	f	1	\N	\N
16284	RACHEL	6	3246	f	1	\N	\N
16285	DIST RAICES AL SUD	6	3177	f	1	\N	\N
16286	RINCON LUCAS NORTE	6	3241	f	1	\N	\N
16287	RINCON LUCAS SUD	6	3241	f	1	\N	\N
16288	EL GARABATO	9	5380	f	1	\N	\N
16289	EL QUEMADO	9	5380	f	1	\N	\N
16290	GOBERNADOR GORDILLO	9	5380	f	1	\N	\N
16291	LA INVERNADA	9	5380	f	1	\N	\N
16292	POZO DE LA ORILLA	9	5380	f	1	\N	\N
16293	QUEBRACHO HERRADO	9	5380	f	1	\N	\N
16294	ZENON ROCA	6	3240	f	1	\N	\N
16295	PARECITAS	9	5355	f	1	\N	\N
16296	PASTOS LARGOS	9	5355	f	1	\N	\N
16297	PUNTA DE AGUA	9	5355	f	1	\N	\N
16298	ARBOL NEGRO	14	2356	f	1	\N	\N
16299	AZUCENA	14	2356	f	1	\N	\N
16300	CAMPO RAMON LAPLACE	14	2356	f	1	\N	\N
16301	CAPILLA	14	2356	f	1	\N	\N
16302	CLEVELAND	14	2356	f	1	\N	\N
16303	ALGARROBO GRANDE	9	5473	f	1	\N	\N
16304	BAJO HONDO	9	5473	f	1	\N	\N
16305	BALDE DEL QUEBRACHO	9	5473	f	1	\N	\N
16306	CORTADERAS EMBARCADERO FCGB	9	5474	f	1	\N	\N
16307	EL ABRA	9	5473	f	1	\N	\N
16308	EL VALDECITO	9	5473	f	1	\N	\N
16309	KILOMETRO 732	9	5717	f	1	\N	\N
16310	KILOMETRO 682	9	5275	f	1	\N	\N
16311	LA AMERICA	9	5473	f	1	\N	\N
16312	LA CHILCA	9	5473	f	1	\N	\N
16313	LA ENVIDIA	9	5473	f	1	\N	\N
16314	LA ESQUINA	9	5473	f	1	\N	\N
16315	LA LIBERTAD	9	5473	f	1	\N	\N
16316	LA REPRESA	9	5471	f	1	\N	\N
16317	AGUA COLORADA	15	4119	f	1	\N	\N
16318	POZO DE PIEDRA	9	5473	f	1	\N	\N
16319	SAN NICOLAS	9	5473	f	1	\N	\N
16320	SAN SOLANO	9	5473	f	1	\N	\N
16321	BAJO CORRAL DE ISAAC	9	5473	f	1	\N	\N
16322	AGUAS BLANCAS	15	4119	f	1	\N	\N
16323	ALTO DE MEDINA	15	4117	f	1	\N	\N
16324	ALTO VERDE	15	4119	f	1	\N	\N
16325	COLONIA ERMELINDA	14	2356	f	1	\N	\N
16326	COLONIA PAULA	14	2356	f	1	\N	\N
16327	DO	14	2356	f	1	\N	\N
16328	EL DESTINO	14	2356	f	1	\N	\N
16329	ANTU MAPU	15	4119	f	1	\N	\N
16330	ASNA YACO	15	4119	f	1	\N	\N
16331	BENJAMIN ARAOZ	15	4119	f	1	\N	\N
16332	BENJAMIN PAZ	15	4119	f	1	\N	\N
16333	BURRUYACU	15	4119	f	1	\N	\N
16334	CALERA ACONQUIJA	15	4119	f	1	\N	\N
16335	CALIFORNIA	15	4119	f	1	\N	\N
16336	CA	15	4119	f	1	\N	\N
16337	CA	15	4119	f	1	\N	\N
16338	CASA DEL ALTO	15	4119	f	1	\N	\N
16339	CASALES	15	4119	f	1	\N	\N
16340	CHAMICO	15	4119	f	1	\N	\N
16341	EL CHALET	17	9207	f	1	\N	\N
16342	CHORRILLOS	15	4119	f	1	\N	\N
16343	COLONIA SARMIENTO	15	4101	f	1	\N	\N
16344	CONCEPCION	15	4119	f	1	\N	\N
16345	COOPERATIVA AGRONOMICA	15	4119	f	1	\N	\N
16346	COROMAMA	15	4119	f	1	\N	\N
16347	EL ALTO	9	5383	f	1	\N	\N
16348	EL BORDO	9	5276	f	1	\N	\N
16349	CRUZ DE ABAJO	15	4119	f	1	\N	\N
16350	EL QUEBRACHAL	9	5383	f	1	\N	\N
16351	KILOMETRO 645	9	5276	f	1	\N	\N
16352	LA CHIMENEA	9	5383	f	1	\N	\N
16353	LA CIENAGA	9	5381	f	1	\N	\N
16354	DESCANSO	15	4119	f	1	\N	\N
16355	MONTE GRANDE	9	5383	f	1	\N	\N
16356	SAN RAMON	9	5383	f	1	\N	\N
16357	DESMONTE	15	4119	f	1	\N	\N
16358	TRES CRUCES	9	5383	f	1	\N	\N
16359	EL ASERRADERO	15	4119	f	1	\N	\N
16360	EL ATACAL	15	4119	f	1	\N	\N
16361	EL AZUL	15	4119	f	1	\N	\N
16362	EL CASTORAL	15	4119	f	1	\N	\N
16363	EL CHURQUI	15	4119	f	1	\N	\N
16364	EL CRUCE	15	4119	f	1	\N	\N
16365	EL ESTABLO	15	4119	f	1	\N	\N
16366	EL FRASQUILLO	15	4119	f	1	\N	\N
16367	EL GUAYACAN	15	4178	f	1	\N	\N
16368	EL INTERES	15	4119	f	1	\N	\N
16369	EL JARDIN	15	4119	f	1	\N	\N
16370	EL MATAL	15	4119	f	1	\N	\N
16371	LAGUNA RINCON DEL MORO	17	9207	f	1	\N	\N
16372	EL MORADO	15	4119	f	1	\N	\N
16373	EL NARANJITO	15	4119	f	1	\N	\N
16374	EL ONCE	15	4119	f	1	\N	\N
16375	EL PALOMAR	15	4187	f	1	\N	\N
16376	EL PORVENIR	15	4119	f	1	\N	\N
16377	BALDE SALADO	9	5274	f	1	\N	\N
16378	CUATRO ESQUINAS	9	5274	f	1	\N	\N
16379	EL CONSUELO	9	5274	f	1	\N	\N
16380	EL MEDANITO	9	5272	f	1	\N	\N
16381	HUNQUILLAL	9	5274	f	1	\N	\N
16382	KILOMETRO 619	9	5272	f	1	\N	\N
16383	LOS BARRIALITOS	9	5274	f	1	\N	\N
16384	EL SINQUIAL	15	4119	f	1	\N	\N
16385	EL SUNCHAL	15	4119	f	1	\N	\N
16386	EL TIPAL	15	4119	f	1	\N	\N
16387	EL TRIUNFO	15	4119	f	1	\N	\N
16388	GUALJAINA	17	9201	f	1	\N	\N
16389	ESCUELA 112	15	4187	f	1	\N	\N
16390	ESCUELA 118	15	4187	f	1	\N	\N
16391	ESCUELA 149	15	4187	f	1	\N	\N
16392	ESCUELA 150	15	4187	f	1	\N	\N
16393	ESCUELA 152	15	4187	f	1	\N	\N
16394	ESCUELA 166	15	4187	f	1	\N	\N
16395	ESCUELA 167	15	4187	f	1	\N	\N
16396	ESCUELA 173	15	4187	f	1	\N	\N
16397	ESCUELA 177	15	4187	f	1	\N	\N
16398	ESCUELA 205	15	4187	f	1	\N	\N
16399	ESCUELA 208	15	4187	f	1	\N	\N
16400	ESCUELA 211	15	4187	f	1	\N	\N
16401	ESCUELA 242	15	4187	f	1	\N	\N
16402	ESCUELA 246	15	4187	f	1	\N	\N
16403	ESCUELA 250	15	4187	f	1	\N	\N
16404	ESCUELA 262	15	4187	f	1	\N	\N
16405	ESCUELA 275	15	4187	f	1	\N	\N
16406	ESCUELA 276	15	4187	f	1	\N	\N
16407	BAJO DE GALLO	9	5386	f	1	\N	\N
16408	ESCUELA 278	15	4187	f	1	\N	\N
16409	ESCUELA 292	15	4187	f	1	\N	\N
16410	ESCUELA 30	15	4187	f	1	\N	\N
16411	CUEVA DEL CHACHO	9	5386	f	1	\N	\N
16412	ESCUELA 310	15	4187	f	1	\N	\N
16413	EL CHIFLON	9	5386	f	1	\N	\N
16414	ESCUELA 313	15	4187	f	1	\N	\N
16415	GUAYAPA	9	5386	f	1	\N	\N
16416	LOS BALDECITOS	9	5386	f	1	\N	\N
16417	ESCUELA 314	15	4187	f	1	\N	\N
16418	ESCUELA 326	15	4187	f	1	\N	\N
16419	LOS MOGOTES COLORADOS	9	5386	f	1	\N	\N
16420	ESCUELA 331	15	4187	f	1	\N	\N
16421	PUESTO TALITA	9	5386	f	1	\N	\N
16422	REPRESA DE LA PUNTA	9	5386	f	1	\N	\N
16423	TERMAS	9	5386	f	1	\N	\N
16424	ESCUELA 339	15	4187	f	1	\N	\N
16425	ESCUELA 34	15	4187	f	1	\N	\N
16426	ESCUELA 344	15	4187	f	1	\N	\N
16427	BALDE SAN ISIDRO	9	5386	f	1	\N	\N
16428	ESCUELA 347	15	4187	f	1	\N	\N
16429	ESCUELA 353	15	4187	f	1	\N	\N
16430	ESCUELA 366	15	4187	f	1	\N	\N
16431	ESCUELA 368	15	4187	f	1	\N	\N
16432	ESCUELA 369	15	4187	f	1	\N	\N
16433	ESCUELA 375	15	4187	f	1	\N	\N
16434	ESCUELA 386	15	4187	f	1	\N	\N
16435	ESCUELA 4	15	4187	f	1	\N	\N
16436	ESCUELA 5	15	4187	f	1	\N	\N
16437	LAS PADERCITAS	9	5355	f	1	\N	\N
16438	ESCUELA 57	15	4187	f	1	\N	\N
16439	ESCUELA 60	15	4187	f	1	\N	\N
16440	ESCUELA 61	15	4187	f	1	\N	\N
16441	ESCUELA 62	15	4187	f	1	\N	\N
16442	ESCUELA 7	15	4187	f	1	\N	\N
16443	ESCUELA 83	15	4187	f	1	\N	\N
16444	ESCUELA 91	15	4187	f	1	\N	\N
16445	ESCUELA ADOLFO ALSINA	15	4187	f	1	\N	\N
16446	ESCUELA ALBERTO SOLDATI	15	4187	f	1	\N	\N
16447	ESCUELA ALVAREZ CONDARCO	15	4187	f	1	\N	\N
16448	LA ESPERANZA	10	4448	f	1	\N	\N
16449	ESCUELA CAMPAMENTO EL PLUMERIL	15	4187	f	1	\N	\N
16450	LA LOMITA	10	4448	f	1	\N	\N
16451	ESCUELA CAP CANDELARIA	15	4187	f	1	\N	\N
16452	ESCUELA CAUPOLICAN MOLINA	15	4187	f	1	\N	\N
16453	LAGUNITA	10	4446	f	1	\N	\N
16454	LAS CA	10	4434	f	1	\N	\N
16455	ESCUELA DIEGO DE VILLAFA	15	4187	f	1	\N	\N
16456	LAS FLECHAS	10	4448	f	1	\N	\N
16457	ESCUELA LEO HUASI	15	4187	f	1	\N	\N
16458	LAS HECHERAS	10	4434	f	1	\N	\N
16459	ESCUELA MANUEL COSSIO	15	4187	f	1	\N	\N
16460	LAS VATEAS	10	4449	f	1	\N	\N
16461	ESCUELA MARIANO SALAS	15	4187	f	1	\N	\N
16462	LOS MOLLINEDOS	10	4448	f	1	\N	\N
16463	ESCUELA PEDRO ARAOZ	15	4187	f	1	\N	\N
16464	MIRAFLORES	10	4448	f	1	\N	\N
16465	ESCUELA PUESTITO DE ARRIBA	15	4187	f	1	\N	\N
16466	PALO A PIQUE	10	4449	f	1	\N	\N
16467	ESCUELA SALVADOR ALONSO	15	4187	f	1	\N	\N
16468	POSO DE ALGARROBO	10	4448	f	1	\N	\N
16469	PASO LA CRUZ	10	4446	f	1	\N	\N
16470	POZO CANTADO	10	4448	f	1	\N	\N
16471	ESQUINA	15	4176	f	1	\N	\N
16472	POZO DEL GREAL	10	4448	f	1	\N	\N
16473	PUERTA BLANCA	10	4448	f	1	\N	\N
16474	SALADILLO DE JUAREZ	10	4448	f	1	\N	\N
16475	SALTA FORESTAL KILOMETRO 50	10	4449	f	1	\N	\N
16476	SAN FERNANDO	10	4448	f	1	\N	\N
16477	SAN IGNACIO	10	4448	f	1	\N	\N
16478	ESTANCIA EL DIAMANTE	15	4119	f	1	\N	\N
16479	SAN JORGE	10	4448	f	1	\N	\N
16480	SANTA ANA	10	4448	f	1	\N	\N
16481	FINCA ANCHORENA	15	4119	f	1	\N	\N
16482	FINCA CRISTINA	15	4119	f	1	\N	\N
16483	SANTA TERESA	10	4190	f	1	\N	\N
16484	FINCA PIEDRA BLANCA	15	4119	f	1	\N	\N
16485	SANTO DOMINGO ANTA	10	4449	f	1	\N	\N
16486	SAPO QUEMADO	10	4448	f	1	\N	\N
16487	SAUZAL	10	4446	f	1	\N	\N
16488	SIMBOLITO	10	4448	f	1	\N	\N
16489	TALA MUYO	10	4446	f	1	\N	\N
16490	GRAMILLA	15	4119	f	1	\N	\N
16491	SANTA VICTORIA	10	4128	f	1	\N	\N
16492	VIEJA POZO	10	4448	f	1	\N	\N
16493	JULIANA	15	4119	f	1	\N	\N
16494	VINALITO	10	4452	f	1	\N	\N
16495	WEISBURG	10	4448	f	1	\N	\N
16496	KILOMETRO 80	15	4119	f	1	\N	\N
16497	KILOMETRO 94	15	4119	f	1	\N	\N
16498	LA AGUITA	15	4119	f	1	\N	\N
16499	LA BANDA	15	4119	f	1	\N	\N
16500	LA CALERA	15	4119	f	1	\N	\N
16501	MAR DEL PLATA	2	7600	t	1	\N	\N
16502	LA CAUTIVA	15	4119	f	1	\N	\N
16503	LA CORZUELA	15	4119	f	1	\N	\N
16504	BUENA VISTA	10	4415	f	1	\N	\N
16505	CACHI ADENTRO	10	4417	f	1	\N	\N
16506	EL POTRERO	10	4415	f	1	\N	\N
16507	LA CRUZ DE ARRIBA	15	4119	f	1	\N	\N
16508	ESCALCHI	10	4417	f	1	\N	\N
16509	LA ESPERANZA	15	4187	f	1	\N	\N
16510	LAS CORTADERAS	10	4415	f	1	\N	\N
16511	LAS PAILAS	10	4417	f	1	\N	\N
16512	PIUL	10	4415	f	1	\N	\N
16513	BAYO MUERTO	9	5470	f	1	\N	\N
16514	CHELCOS	9	5475	f	1	\N	\N
16515	LA FORTUNA	15	4119	f	1	\N	\N
16516	POTRERO	10	4415	f	1	\N	\N
16517	CHEPES VIEJOS	9	5470	f	1	\N	\N
16518	EL BARRIAL	9	5471	f	1	\N	\N
16519	LA JUNTA	15	4119	f	1	\N	\N
16520	RUMIHUASI	10	4417	f	1	\N	\N
16521	LA LOMA	15	4119	f	1	\N	\N
16522	EL POTRERILLO R V PE	9	5475	f	1	\N	\N
16523	LA MARTA	15	4119	f	1	\N	\N
16524	EL RODEO	9	5471	f	1	\N	\N
16525	ILLISCA	9	5471	f	1	\N	\N
16526	LA CARRIZANA	9	5470	f	1	\N	\N
16527	LA POLA	15	4119	f	1	\N	\N
16528	LA ESCONDIDA	9	5471	f	1	\N	\N
16529	LOS OLMOS	9	5470	f	1	\N	\N
16530	LA PUERTA DE LUCA	15	4119	f	1	\N	\N
16531	REPRESA DEL MONTE	9	5470	f	1	\N	\N
16532	SAN ANTONIO	9	5470	f	1	\N	\N
16533	SAN VICENTE	9	5470	f	1	\N	\N
16534	LA RUDA	15	4119	f	1	\N	\N
16535	LA SOLEDAD	15	4119	f	1	\N	\N
16536	FINCA LA ROSA	10	4427	f	1	\N	\N
16537	LA TALA	15	4178	f	1	\N	\N
16538	LA TOMA	15	4119	f	1	\N	\N
16539	LA CIENEGUITA	10	4141	f	1	\N	\N
16540	LA TUNA	15	4149	f	1	\N	\N
16541	LOS ALAMOS	10	4427	f	1	\N	\N
16542	LA UNION	15	4119	f	1	\N	\N
16543	MACHO RASTROJO	10	4141	f	1	\N	\N
16544	QUISCA GRANDE	10	4141	f	1	\N	\N
16545	LA VERDE	15	4119	f	1	\N	\N
16546	SAN ISIDRO	10	4427	f	1	\N	\N
16547	YANCHUYA	10	4427	f	1	\N	\N
16548	LAS CHACRAS	15	4119	f	1	\N	\N
16549	ROSARIO	13	2000	f	1	\N	\N
16550	LAS TRANCAS TRANQUITAS	15	4101	f	1	\N	\N
16551	LOMA NEGRA	15	4119	f	1	\N	\N
16552	LOS EUCALIPTOS	15	4119	f	1	\N	\N
16553	LOS GONZALES	15	4119	f	1	\N	\N
16554	CAPIHUAS	9	5327	f	1	\N	\N
16555	CERRO NEGRO	9	5327	f	1	\N	\N
16556	CORDOBITA	9	5327	f	1	\N	\N
16557	EL PUEBLITO	9	5327	f	1	\N	\N
16558	LOS PEDRAZA	15	4119	f	1	\N	\N
16559	LOS PINOS B	15	4000	f	1	\N	\N
16560	LAS PE	9	5301	f	1	\N	\N
16561	MOLLE CHATO	15	4119	f	1	\N	\N
16562	MONTE REDOMON	15	4162	f	1	\N	\N
16563	ANTONIO ALICE	10	4401	f	1	\N	\N
16564	NIO EL PUESTITO	15	4119	f	1	\N	\N
16565	CALDERA	10	4401	f	1	\N	\N
16566	CALDERILLA	10	4401	f	1	\N	\N
16567	BUENA VISTA	9	5359	f	1	\N	\N
16568	CURUZU	10	4401	f	1	\N	\N
16569	LA PAMPA	9	5359	f	1	\N	\N
16570	EL GALLINATO	10	4401	f	1	\N	\N
16571	PACARA	15	4119	f	1	\N	\N
16572	KILOMETRO 1125	10	4401	f	1	\N	\N
16573	LESSER	10	4401	f	1	\N	\N
16574	LOS MERCADOS	10	4401	f	1	\N	\N
16575	LOS PE	10	4401	f	1	\N	\N
16576	DIQUE LOS SAUCES	9	5300	f	1	\N	\N
16577	LOS SAUCES	10	4401	f	1	\N	\N
16578	MAYO TORITO	10	4401	f	1	\N	\N
16579	MONTE	10	4401	f	1	\N	\N
16580	POTRERO DE CASTILLA	10	4401	f	1	\N	\N
16581	SAN ALEJO	10	4401	f	1	\N	\N
16582	SANTA RUFINA	10	4401	f	1	\N	\N
16583	BOCA DE LA QUEBRADA	9	5359	f	1	\N	\N
16584	LA ARMONIA	9	5359	f	1	\N	\N
16585	VAQUEROS	10	4401	f	1	\N	\N
16586	VELARDES	10	4401	f	1	\N	\N
16587	VILLA SAN JOSE DE VINCHINA	9	5359	f	1	\N	\N
16588	YACONES	10	4401	f	1	\N	\N
16589	EL GALPON	14	2356	f	1	\N	\N
16590	EL SOLITARIO	14	2356	f	1	\N	\N
16591	GUARDIA VIEJA	14	2356	f	1	\N	\N
16592	LA CASIMIRA	14	2356	f	1	\N	\N
16593	LAS ABRAS DE SAN ANTONIO	14	2356	f	1	\N	\N
16594	LAS ALMAS	14	2356	f	1	\N	\N
16595	LAS DELICIAS	14	2356	f	1	\N	\N
16596	LIBERTAD	14	2356	f	1	\N	\N
16597	ALEM	10	4126	f	1	\N	\N
16598	LOS MILAGROS	14	2356	f	1	\N	\N
16599	MARTIN PASO	14	2356	f	1	\N	\N
16600	BARADERO	10	4126	f	1	\N	\N
16601	MONTE CRECIDO	14	2356	f	1	\N	\N
16602	CEIBAL	10	4126	f	1	\N	\N
16603	EL BRETE	10	4126	f	1	\N	\N
16604	PUNTA DEL GARABATO	14	2356	f	1	\N	\N
16605	PUNTA DEL MONTE	14	2356	f	1	\N	\N
16606	EL CUIBAL	10	4126	f	1	\N	\N
16607	QUEBRACHITOS	14	2356	f	1	\N	\N
16608	SAN AGUSTIN	14	2356	f	1	\N	\N
16609	SAN JOSE	14	2356	f	1	\N	\N
16610	SAN RUFINO	14	2356	f	1	\N	\N
16611	TOME Y TRAIGA	14	2356	f	1	\N	\N
16612	EL NARANJO	10	4126	f	1	\N	\N
16613	EL SUNCHAL	10	4126	f	1	\N	\N
16614	LA ASUNCION	10	4126	f	1	\N	\N
16615	AIBALITO	14	3747	f	1	\N	\N
16616	ALBERDI	14	3747	f	1	\N	\N
16617	LA CANDELARIA	10	4126	f	1	\N	\N
16618	EL SIMBOLAR	14	3474	f	1	\N	\N
16619	ESTANCIA LA AGUSTINA	14	3747	f	1	\N	\N
16620	LA MARAVILLA	10	4126	f	1	\N	\N
16621	KILOMETRO 20	14	3747	f	1	\N	\N
16622	LA POBLACION	10	4126	f	1	\N	\N
16623	LOS MOGOTES	10	4126	f	1	\N	\N
16624	MIRAFLORES	10	4126	f	1	\N	\N
16625	LA FLORIDA	14	4301	f	1	\N	\N
16626	OVEJERO	10	4126	f	1	\N	\N
16627	POTRERILLOS	10	4126	f	1	\N	\N
16628	SAN RAMON	14	4301	f	1	\N	\N
16629	RUIZ DE LOS LLANOS	10	4126	f	1	\N	\N
16630	PUNTA RIELES	14	3712	f	1	\N	\N
16631	SALAZAR	10	4126	f	1	\N	\N
16632	SAN PEDRO DE ARANDA	10	4126	f	1	\N	\N
16633	PACARA PINTADO	15	4119	f	1	\N	\N
16634	EL TALA EST R DE LOS LLANOS	10	4126	f	1	\N	\N
16635	BURRO POZO	14	4317	f	1	\N	\N
16636	CARBON POZO	14	4317	f	1	\N	\N
16637	CHILQUITAS	14	4317	f	1	\N	\N
16638	CHU	14	4208	f	1	\N	\N
16639	PASO DE LAS LANZAS	15	4119	f	1	\N	\N
16640	COLLERA HUIRCUNA	14	4315	f	1	\N	\N
16641	EL PERU	14	4317	f	1	\N	\N
16642	ESCALERA	14	4317	f	1	\N	\N
16643	ESPERANZA	14	4317	f	1	\N	\N
16644	HIGUERILLAS	14	4317	f	1	\N	\N
16645	HORNILLOS	14	4317	f	1	\N	\N
16646	JUANILLO	14	4317	f	1	\N	\N
16647	LOS SAUCES	14	4317	f	1	\N	\N
16648	ATOCHA	10	4401	f	1	\N	\N
16649	PAMPALLAJTA	14	4317	f	1	\N	\N
16650	PIEDRA TENDIDA	15	4119	f	1	\N	\N
16651	BELGRANO	10	4400	f	1	\N	\N
16652	PUEBLITO	14	4317	f	1	\N	\N
16653	PUNTA POZO	14	4317	f	1	\N	\N
16654	BUENA VISTA	10	4400	f	1	\N	\N
16655	SALINAS	14	4317	f	1	\N	\N
16656	SAN GREGORIO	14	4317	f	1	\N	\N
16657	POTRERILLO	15	4101	f	1	\N	\N
16658	SAUCEN	14	4317	f	1	\N	\N
16659	SAUCIOJ	14	4317	f	1	\N	\N
16660	VENTURA PAMPA	14	4317	f	1	\N	\N
16661	CHA	14	4328	f	1	\N	\N
16662	COLONIA ISLA	14	4328	f	1	\N	\N
16663	EL TRECE	14	4328	f	1	\N	\N
16664	GUA	14	4328	f	1	\N	\N
16665	LUJAN	14	4328	f	1	\N	\N
16666	CAMPO CASEROS	10	4400	f	1	\N	\N
16667	MALLIN VIEJO	14	4328	f	1	\N	\N
16668	CASTELLANOS	10	4401	f	1	\N	\N
16669	MOCONZA	14	4328	f	1	\N	\N
16670	REPRESA	14	4328	f	1	\N	\N
16671	EREZCANO	2	2903	f	1	\N	\N
16672	GENERAL CONESA	2	2907	f	1	\N	\N
16673	SAN NICOLAS DE LOS ARROYOS	2	2900	f	1	\N	\N
16674	CHAMICAL	10	4400	f	1	\N	\N
16675	RINCON DE LA ESPERANZA	14	4328	f	1	\N	\N
16676	COBAS	10	4400	f	1	\N	\N
16677	SALVIAIOJ GAITAN	14	4328	f	1	\N	\N
16678	EL AYBAL	10	4400	f	1	\N	\N
16679	SAN ANTONIO DE COPO	14	4328	f	1	\N	\N
16680	EL PRADO	10	4400	f	1	\N	\N
16681	SAN PEDRO	14	4328	f	1	\N	\N
16682	SAN RAMON	14	4328	f	1	\N	\N
16683	TALA	14	4328	f	1	\N	\N
16684	LA COSTA	14	4334	f	1	\N	\N
16685	PUERTA DE PALAVECINO	15	4101	f	1	\N	\N
16686	ESTOLA	10	4400	f	1	\N	\N
16687	LAGO MUYOJ	14	4334	f	1	\N	\N
16688	MAL PASO	14	4334	f	1	\N	\N
16689	ORO PAMPA	14	4334	f	1	\N	\N
16690	GENERAL ALVARADO	10	4401	f	1	\N	\N
16691	PUERTA QUEMADA	15	4119	f	1	\N	\N
16692	POZO CABADO	14	4334	f	1	\N	\N
16693	HIGUERILLAS	10	4400	f	1	\N	\N
16694	TIESTITUYOS	14	4334	f	1	\N	\N
16695	TORO PAMPA	14	4334	f	1	\N	\N
16696	KILOMETRO 1129	10	4400	f	1	\N	\N
16697	TRONCO BLANCO	14	4334	f	1	\N	\N
16698	LA CRUZ	10	4400	f	1	\N	\N
16699	YACASNIOJ	14	4334	f	1	\N	\N
16700	LA ISLA	10	4401	f	1	\N	\N
16701	LA LAGUNILLA	10	4400	f	1	\N	\N
16702	CHU	14	4326	f	1	\N	\N
16703	CODO POZO	14	4326	f	1	\N	\N
16704	LA MONTA	10	4400	f	1	\N	\N
16705	CONCHAYOS	14	4326	f	1	\N	\N
16706	PUESTO DE AVILA	15	4117	f	1	\N	\N
16707	CONSUL	14	4326	f	1	\N	\N
16708	LA PEDRERA	10	4400	f	1	\N	\N
16709	CRUZ POZO	14	4326	f	1	\N	\N
16710	LA QUESERA	10	4400	f	1	\N	\N
16711	GUARDIA	14	4326	f	1	\N	\N
16712	GUI	14	4326	f	1	\N	\N
16713	PUESTITO DE ARRIBA	15	4119	f	1	\N	\N
16714	LA TROJA	10	4400	f	1	\N	\N
16715	NOVILLO	14	4326	f	1	\N	\N
16716	PAAJ RODEO	14	4326	f	1	\N	\N
16717	LA UNION	10	4401	f	1	\N	\N
16718	PUNTA POZO	14	4326	f	1	\N	\N
16719	PUESTO CEVIL CON AGUA	15	4119	f	1	\N	\N
16720	LAS COSTAS	10	4401	f	1	\N	\N
16721	SAN ISIDRO	14	4326	f	1	\N	\N
16722	LIMACHE	10	4400	f	1	\N	\N
16723	SAN LUIS	14	4326	f	1	\N	\N
16724	LOS ALAMOS	10	4401	f	1	\N	\N
16725	SAN ROQUE	14	4326	f	1	\N	\N
16726	LOS NOQUES	10	4400	f	1	\N	\N
16727	SANTO DOMINGO	14	4326	f	1	\N	\N
16728	SAUCE BAJADA	14	4326	f	1	\N	\N
16729	PAREDES	10	4401	f	1	\N	\N
16730	ZAPI POZO	14	4326	f	1	\N	\N
16731	PE	10	4401	f	1	\N	\N
16732	RIO ANCHO	10	4400	f	1	\N	\N
16733	PUESTO VILLAGRA	15	4119	f	1	\N	\N
16734	SAN PEDRO	14	4326	f	1	\N	\N
16735	SAN JOSE	14	4326	f	1	\N	\N
16736	SAN LORENZO	10	4193	f	1	\N	\N
16737	PUNTA DEL AGUA	15	4119	f	1	\N	\N
16738	BAJO GRANDE	14	4338	f	1	\N	\N
16739	BAYO MUERTO	14	4338	f	1	\N	\N
16740	CONDOR HUASI	14	4338	f	1	\N	\N
16741	EL FAVORITO	14	4338	f	1	\N	\N
16742	FAVORITA	14	4338	f	1	\N	\N
16743	KILOMETRO 629	14	4338	f	1	\N	\N
16744	LAGUNA LARGA	14	4338	f	1	\N	\N
16745	LAS CHACRAS	14	4338	f	1	\N	\N
16746	NEGRA MUERTA	14	4338	f	1	\N	\N
16747	PALMARES	14	4338	f	1	\N	\N
16748	PALMITAS	14	4338	f	1	\N	\N
16749	RUMIOS	14	4338	f	1	\N	\N
16750	SAN FELIPE	14	4338	f	1	\N	\N
16751	SAN FRANCISCO LAVALLE	14	4338	f	1	\N	\N
16752	SAN JAVIER	14	4338	f	1	\N	\N
16753	SANTA ROSA DE VITERVO	14	4338	f	1	\N	\N
16754	SANTO DOMINGO	14	4338	f	1	\N	\N
16755	AHI VEREMOS	14	4300	f	1	\N	\N
16756	EL CRUCE KILOMETRO 659	14	4300	f	1	\N	\N
16757	JUMIALITO	14	4300	f	1	\N	\N
16758	KILOMETRO 1033	14	4300	f	1	\N	\N
16759	KILOMETRO 659	14	4300	f	1	\N	\N
16760	LA CAPILLA	14	4300	f	1	\N	\N
16761	LA GRANJA	14	4300	f	1	\N	\N
16762	COLONIA ALSINA	14	3064	f	1	\N	\N
16763	CAMPO BELGRANO	14	3062	f	1	\N	\N
16764	DESVIO POZO DULCE	14	3062	f	1	\N	\N
16765	EL CA	14	3062	f	1	\N	\N
16766	EL CRUCERO	14	3062	f	1	\N	\N
16767	EL JARDIN	14	3062	f	1	\N	\N
16768	EL ONCE	14	3062	f	1	\N	\N
16769	SAN GERONIMO	15	4119	f	1	\N	\N
16770	COLON	10	4403	f	1	\N	\N
16771	SAN JOSE DE SAN MARTIN	15	4119	f	1	\N	\N
16772	EL COLEGIO	10	4403	f	1	\N	\N
16773	EL HUAICO	10	4403	f	1	\N	\N
16774	SAN LORENZO	15	4119	f	1	\N	\N
16775	HUMAITA	10	4401	f	1	\N	\N
16776	LA CANDELARIA	10	4126	f	1	\N	\N
16777	LA FALDA	10	4403	f	1	\N	\N
16778	LA ISLA	10	4400	f	1	\N	\N
16779	LAS BLANCAS	10	4403	f	1	\N	\N
16780	LAS PALMAS	10	4403	f	1	\N	\N
16781	LOS ALAMOS	10	4403	f	1	\N	\N
16782	SAN AGUSTIN	10	4421	f	1	\N	\N
16783	SAN CLEMENTE	10	4403	f	1	\N	\N
16784	SANTA LUCIA	15	4119	f	1	\N	\N
16785	ZANJON	10	4403	f	1	\N	\N
16786	SANTOS LUGARES	15	4119	f	1	\N	\N
16787	SORAIRE	15	4119	f	1	\N	\N
16788	TALA PAMPA	15	4119	f	1	\N	\N
16789	TIERRAS BLANCAS	15	4119	f	1	\N	\N
16790	TOQUELLO	15	4119	f	1	\N	\N
16791	TOTORILLA	15	4141	f	1	\N	\N
16792	AMPATA	10	4415	f	1	\N	\N
16793	ATUDILLO	10	4415	f	1	\N	\N
16794	CERRO MAL CANTO	10	4415	f	1	\N	\N
16795	CHORRO BLANCO	10	4415	f	1	\N	\N
16796	COLONIA EL FUERTE	10	4421	f	1	\N	\N
16797	CUESTA CHICA	10	4415	f	1	\N	\N
16798	EL MOLLAR	10	4405	f	1	\N	\N
16799	TRINIDAD	15	4151	f	1	\N	\N
16800	EL NOGALAR	10	4415	f	1	\N	\N
16801	EL POTRERO DE DIAZ	10	4421	f	1	\N	\N
16802	EL RODEO	10	4415	f	1	\N	\N
16803	TUNALITO	15	4119	f	1	\N	\N
16804	EL SIMBOLAR	10	4421	f	1	\N	\N
16805	EL SUNCHAL	10	4415	f	1	\N	\N
16806	ESCOIPE	10	4421	f	1	\N	\N
16807	ESTACION ZUVIRIA	10	4421	f	1	\N	\N
16808	TUSCA PAMPA	15	4119	f	1	\N	\N
16809	HUAYRA HUASY	10	4415	f	1	\N	\N
16810	LA HERRADURA	10	4415	f	1	\N	\N
16811	LA YESERA	10	4415	f	1	\N	\N
16812	LOS LAURELES	10	4415	f	1	\N	\N
16813	MAL CANTE	10	4415	f	1	\N	\N
16814	MOLINO DE GONGORA	10	4415	f	1	\N	\N
16815	PIE DE LA CUESTA	10	4415	f	1	\N	\N
16816	PIEDRA DEL MOLINO	10	4421	f	1	\N	\N
16817	TORO YACO	10	4415	f	1	\N	\N
16818	VALLE ENCANTADO	10	4415	f	1	\N	\N
16819	VILLA LA COLMENA	15	4103	f	1	\N	\N
16820	ZAPALLAR	15	4242	f	1	\N	\N
16821	CERRO ALEMANIA	10	4425	f	1	\N	\N
16822	EL FRAILE	10	4425	f	1	\N	\N
16823	EL OBELISCO	10	4425	f	1	\N	\N
16824	EL SAPO	10	4425	f	1	\N	\N
16825	LAS JUNTAS DE ALEMANIA	10	4425	f	1	\N	\N
16826	LOS CASTILLOS	10	4425	f	1	\N	\N
16827	MORALES	10	4425	f	1	\N	\N
16828	POTRERILLOS	10	4425	f	1	\N	\N
16829	VAQUERIA	10	4191	f	1	\N	\N
16830	VAQUERIA LOS SAUCES	10	4425	f	1	\N	\N
16831	ALTOS HORNOS GUEMES	10	4432	f	1	\N	\N
16832	COLONIA SANTA ROSA DE LIMA	10	4432	f	1	\N	\N
16833	DIQUE EMBALSE CAMPO ALEGRE	10	4432	f	1	\N	\N
16834	EST EL BORDO	10	4430	f	1	\N	\N
16835	EL CEIBAL	10	4430	f	1	\N	\N
16836	EL PRADO	10	4432	f	1	\N	\N
16837	EL SALTO	10	4434	f	1	\N	\N
16838	EL ZAPALLAR	10	4430	f	1	\N	\N
16839	LA DEFENSA	10	4430	f	1	\N	\N
16840	RIO LAVALLEN	10	4432	f	1	\N	\N
16841	SANTA LUCIA	10	4432	f	1	\N	\N
16842	SANTA RITA	10	4430	f	1	\N	\N
16843	AGUAS BLANCAS	10	4530	f	1	\N	\N
16844	CHACAR	10	4633	f	1	\N	\N
16845	COLORADO	10	4633	f	1	\N	\N
16846	CORTADERAS	10	4411	f	1	\N	\N
16847	EL TAPIAL	10	4633	f	1	\N	\N
16848	JUNTAS DE SAN ANTONIO	10	4530	f	1	\N	\N
16849	LAS CA	10	4633	f	1	\N	\N
16850	LIMONCITO	10	4530	f	1	\N	\N
16851	PUEBLO VIEJO	10	4633	f	1	\N	\N
16852	SOLAZUTI	10	4530	f	1	\N	\N
16853	TITICOITE	10	4633	f	1	\N	\N
16854	TRES MORROS	10	4633	f	1	\N	\N
16855	UCHUYOC	10	4633	f	1	\N	\N
16856	VALLE DELGADO	10	4633	f	1	\N	\N
16857	CANGREJILLOS	10	4415	f	1	\N	\N
16858	EL MOLINO	10	4415	f	1	\N	\N
16859	EL POTRERO	10	4415	f	1	\N	\N
16860	LA ESPERANZA	10	4415	f	1	\N	\N
16861	LOS PATOS	10	4411	f	1	\N	\N
16862	POMPEYA	10	4415	f	1	\N	\N
16863	PUEBLO NUEVO	10	4415	f	1	\N	\N
16864	20 DE FEBRERO	10	4425	f	1	\N	\N
16865	EL CRESTON	10	4425	f	1	\N	\N
16866	FINCA EL CARMEN	10	4425	f	1	\N	\N
16867	LA BODEGUITA	10	4421	f	1	\N	\N
16868	LA REPRESA	10	4425	f	1	\N	\N
16869	LAS MERCEDES	10	4421	f	1	\N	\N
16870	SAN ROQUE	10	4425	f	1	\N	\N
16871	SANTA MARIA	10	4421	f	1	\N	\N
16872	AGUADITAS	12	5707	f	1	\N	\N
16873	BALDE DE ESCUDERO	12	5715	f	1	\N	\N
16874	BALDE DE LA LINEA	12	5713	f	1	\N	\N
16875	BA	12	5709	f	1	\N	\N
16876	BECERRA	12	5711	f	1	\N	\N
16877	BELLA VISTA BOTIJAS	12	5707	f	1	\N	\N
16878	CHACRAS DEL CANTARO	12	5719	f	1	\N	\N
16879	CHARLONES	12	5719	f	1	\N	\N
16880	EL CHARABON	12	5719	f	1	\N	\N
16881	EL QUEBRACHO	12	5711	f	1	\N	\N
16882	EL RETAMO	12	5711	f	1	\N	\N
16883	ESTANCIA LA BLANCA	12	5711	f	1	\N	\N
16884	ESTANCIA LA UNION	12	5711	f	1	\N	\N
16885	GUALTARAN	12	5719	f	1	\N	\N
16886	LA JUANITA	12	5719	f	1	\N	\N
16887	LA MERCED	12	5719	f	1	\N	\N
16888	LA REPRESITA	12	5711	f	1	\N	\N
16889	LAS CLARITAS	12	5711	f	1	\N	\N
16890	LOS CHENAS	12	5711	f	1	\N	\N
16891	MOYARCITO	12	5719	f	1	\N	\N
16892	POZO SANTIAGO	12	5703	f	1	\N	\N
16893	PUERTO ALEGRE	12	5719	f	1	\N	\N
16894	RECONQUISTA	12	5707	f	1	\N	\N
16895	SAN JORGE	12	5715	f	1	\N	\N
16896	SAN ROQUE	12	5719	f	1	\N	\N
16897	SANTA ROSA	12	5719	f	1	\N	\N
16898	SANTA VICTORIA	12	5707	f	1	\N	\N
16899	SERAFINA	12	5707	f	1	\N	\N
16900	SOL DE ABRIL	12	5707	f	1	\N	\N
16901	AHI VEREMOS	12	5703	f	1	\N	\N
16902	BALDE DE AMIRA	12	5703	f	1	\N	\N
16903	BALDE DEL ROSARIO	12	5703	f	1	\N	\N
16904	EL DICHOSO	12	5719	f	1	\N	\N
16905	ESTANCIA EL MEDANO	12	5719	f	1	\N	\N
16906	LA CHA	12	5719	f	1	\N	\N
16907	LA QUEBRADA	12	5703	f	1	\N	\N
16908	LA SALUD	12	5703	f	1	\N	\N
16909	POZO SIMON	12	5703	f	1	\N	\N
16910	RETIRO	12	5703	f	1	\N	\N
16911	SAN JOSE	12	5719	f	1	\N	\N
16912	ALTO NEGRO	12	5719	f	1	\N	\N
16913	EL CALDEN	12	5719	f	1	\N	\N
16914	EL MOLLE	12	5719	f	1	\N	\N
16915	EL ALGARROBAL	12	5775	f	1	\N	\N
16916	BAJO GRANDE	12	5775	f	1	\N	\N
16917	CUATRO ESQUINAS	12	5773	f	1	\N	\N
16918	LA ESCONDIDA	12	5775	f	1	\N	\N
16919	CAUCHARI	10	4413	f	1	\N	\N
16920	MOLLECITO	12	5759	f	1	\N	\N
16921	PISCOYACO	12	5775	f	1	\N	\N
16922	CHACHAS	10	4413	f	1	\N	\N
16923	SAN ANTONIO	12	5835	f	1	\N	\N
16924	SAN RAMON SUD	12	5775	f	1	\N	\N
16925	CHUCULAQUI	10	4413	f	1	\N	\N
16926	VALLE SAN AGUSTIN	12	5775	f	1	\N	\N
16927	VALLE SAN JOSE	12	5775	f	1	\N	\N
16928	GRANDES PASTOS	10	4411	f	1	\N	\N
16929	BOCA DE LA QUEBRADA	12	6216	f	1	\N	\N
16930	INCACHULI	10	4413	f	1	\N	\N
16931	EL ESPINILLO	12	6279	f	1	\N	\N
16932	EL PIGUE	12	6216	f	1	\N	\N
16933	FAVELLI	12	5636	f	1	\N	\N
16934	LA CHERINDU	12	6216	f	1	\N	\N
16935	LA COLONIA	12	6216	f	1	\N	\N
16936	JUNCALITO	10	4413	f	1	\N	\N
16937	LA LECHUGA	12	5637	f	1	\N	\N
16938	KILOMETRO 1369	10	4413	f	1	\N	\N
16939	LA RESERVA	12	6216	f	1	\N	\N
16940	LOS DUEROS	12	6216	f	1	\N	\N
16941	KILOMETRO 1373	10	4413	f	1	\N	\N
16942	NUEVA CONSTITUCION	12	5636	f	1	\N	\N
16943	KILOMETRO 1424	10	4413	f	1	\N	\N
16944	SANTA TERESA	12	6279	f	1	\N	\N
16945	MINA LA CASUALIDAD	10	4413	f	1	\N	\N
16946	EL PLUMERITO	12	5637	f	1	\N	\N
16947	EL RECUERDO	12	6279	f	1	\N	\N
16948	LA CA	12	5637	f	1	\N	\N
16949	LAS CARRETAS	12	6279	f	1	\N	\N
16950	LAGUNA SECA	10	4413	f	1	\N	\N
16951	PLUMERITO	12	5637	f	1	\N	\N
16952	TOSCAL	12	5636	f	1	\N	\N
16953	30 DE OCTUBRE	12	5637	f	1	\N	\N
16954	LOS COLORADOS	10	4413	f	1	\N	\N
16955	USIYAL	12	5637	f	1	\N	\N
16956	MINA JULIO	10	4411	f	1	\N	\N
16957	MINA TINCALAYA	10	4413	f	1	\N	\N
16958	MU	10	4411	f	1	\N	\N
16959	OLACAPATO CHICO	10	4413	f	1	\N	\N
16960	OLACAPATO GRANDE	10	4413	f	1	\N	\N
16961	POTRERILLOS	10	4411	f	1	\N	\N
16962	POTRERO DE POYOGASTA	10	4411	f	1	\N	\N
16963	QUEBRADA DEL AGUA	10	4413	f	1	\N	\N
16964	20 DE FEBRERO	12	5730	f	1	\N	\N
16965	9 DE JULIO	12	5831	f	1	\N	\N
16966	SALAR DE POCITOS	10	4413	f	1	\N	\N
16967	AGUADA	12	5831	f	1	\N	\N
16968	BAJOS HONDOS	12	5741	f	1	\N	\N
16969	CAPELEN	12	5741	f	1	\N	\N
16970	STA ROSA DE LOS PASTOS GRANDES	10	4411	f	1	\N	\N
16971	CHACRA LA PRIMAVERA	12	5730	f	1	\N	\N
16972	SOCOMPA	10	4413	f	1	\N	\N
16973	TACA TACA ESTACION FCGB	10	4413	f	1	\N	\N
16974	TOLAR CHICO	10	4413	f	1	\N	\N
16975	TOLAR GRANDE	10	4413	f	1	\N	\N
16976	EL CALDEN	12	5741	f	1	\N	\N
16977	ESTANCIA EL CHAMICO	12	5730	f	1	\N	\N
16978	ESTANCIA EL DIVISADERO	12	5730	f	1	\N	\N
16979	UNQUILLAL EMBARCADERO FCGB	10	4413	f	1	\N	\N
16980	ESTANCIA EL QUEBRACHAL	12	5730	f	1	\N	\N
16981	ESTANCIA EL SAUCECITO	12	5730	f	1	\N	\N
16982	ESTANCIA LA GUARDIA	12	5730	f	1	\N	\N
16983	ESTANCIA LA GUILLERMINA	12	5731	f	1	\N	\N
16984	VEGA DE ARIZARO	10	4413	f	1	\N	\N
16985	ESTANCIA LA MORENA	12	5731	f	1	\N	\N
16986	ESTANCIA LA RESERVA	12	5730	f	1	\N	\N
16987	ESTANCIA LA ZULEMITA	12	5730	f	1	\N	\N
16988	ESTANCIA LAS BEBIDAS	12	5730	f	1	\N	\N
16989	ESTANCIA LOS HERMANOS	12	5730	f	1	\N	\N
16990	ESTANCIA LOS NOGALES	12	5730	f	1	\N	\N
16991	ESTANCIA SAN ALBERTO	12	5730	f	1	\N	\N
16992	ESTANCIA SAN ANTONIO	12	5731	f	1	\N	\N
16993	ESTANCIA SAN FRANCISCO	12	5730	f	1	\N	\N
16994	JUANTE	12	5731	f	1	\N	\N
16995	LA ELISA	12	5741	f	1	\N	\N
16996	LA FLECHA	12	5741	f	1	\N	\N
16997	LA ISABEL	12	5743	f	1	\N	\N
16998	LA JOSEFINA	12	5741	f	1	\N	\N
16999	LA PALMIRA	12	5741	f	1	\N	\N
17000	LA PRIMAVERA	12	5730	f	1	\N	\N
17001	LA REALIDAD	12	5741	f	1	\N	\N
17002	LA SILESIA	12	5741	f	1	\N	\N
17003	LAGUNA CAPELEN	12	5741	f	1	\N	\N
17004	LAGUNA SAYAPE	12	5741	f	1	\N	\N
17005	MEDANO CHICO	12	5730	f	1	\N	\N
17006	MEDANO GRANDE	12	5730	f	1	\N	\N
17007	NOSSAR	12	5741	f	1	\N	\N
17008	PORTADA DEL SAUCE	12	5741	f	1	\N	\N
17009	AGUA DEL PORTEZUELO	12	5730	f	1	\N	\N
17010	PUESTO BELLA VISTA	12	5730	f	1	\N	\N
17011	PUESTO EL TALA	12	5730	f	1	\N	\N
17012	SAN ALBERTO	12	5831	f	1	\N	\N
17013	SAN CAMILO	12	5743	f	1	\N	\N
17014	SAN JOSE DEL DURAZNO	12	5741	f	1	\N	\N
17015	13 DE ENERO	12	5741	f	1	\N	\N
17016	VILLA SANTIAGO	12	5730	f	1	\N	\N
17017	ESTANCIA TRES ARBOLES	12	5881	f	1	\N	\N
17018	LA CELIA	12	5873	f	1	\N	\N
17019	LA FINCA	12	5871	f	1	\N	\N
17020	LAS CHILCAS	12	5777	f	1	\N	\N
17021	LOS MOLLES	12	5883	f	1	\N	\N
17022	REPRESA DEL MONTE	12	5711	f	1	\N	\N
17023	LA CUMBRE	12	5883	f	1	\N	\N
17024	VACAS MUERTAS	12	5721	f	1	\N	\N
17025	ACASAPE	12	5722	f	1	\N	\N
17026	ALTO BLANCO	12	5700	f	1	\N	\N
17027	ALTO DEL LEON	12	5722	f	1	\N	\N
17028	ALTO DEL VALLE	12	5721	f	1	\N	\N
17029	BALDA	12	5722	f	1	\N	\N
17030	BELLA VISTA	12	5724	f	1	\N	\N
17031	CUCHI CORRAL	12	5701	f	1	\N	\N
17032	CAMPO DE SAN PEDRO	12	5722	f	1	\N	\N
17033	COLONIA SANTA VIRGINIA	12	5721	f	1	\N	\N
17034	CORTADERAS	12	5700	f	1	\N	\N
17035	EL NEGRO	12	5724	f	1	\N	\N
17036	FORTIN SALTO	12	5721	f	1	\N	\N
17037	JUAN W GEZ	12	5722	f	1	\N	\N
17038	LA AGUA NUEVA	12	5721	f	1	\N	\N
17039	LA AMARGA	12	5721	f	1	\N	\N
17040	LA BREA	12	5724	f	1	\N	\N
17041	LA CORTADERA	12	5700	f	1	\N	\N
17042	LA COSTA	12	5721	f	1	\N	\N
17043	LA DULCE	12	5721	f	1	\N	\N
17044	LA ESPESURA	12	5700	f	1	\N	\N
17045	LA JERGA	12	5721	f	1	\N	\N
17046	LA NELIDA	12	5700	f	1	\N	\N
17047	LA REFORMA	12	5724	f	1	\N	\N
17048	LA TOTORA	12	5721	f	1	\N	\N
17049	LAS CA	12	5722	f	1	\N	\N
17050	LAS CHACRAS DE SAN MARTIN	12	5701	f	1	\N	\N
17051	POSADAS	19	3300	f	1	\N	\N
17052	LAS PIEDRITAS	12	5721	f	1	\N	\N
17053	LINCE	12	5722	f	1	\N	\N
17054	LOS CLAVELES	12	5721	f	1	\N	\N
17055	LOS COROS	12	5721	f	1	\N	\N
17056	MATACO	12	5724	f	1	\N	\N
17057	PALOMAR	12	5724	f	1	\N	\N
17058	PASO DE LA TIERRA	12	5721	f	1	\N	\N
17059	PESCADORES	12	5700	f	1	\N	\N
17060	POZO ESCONDIDO	12	5700	f	1	\N	\N
17061	PUENTE LA ORQUETA	12	5721	f	1	\N	\N
17062	PUERTA DE LA ISLA	12	5721	f	1	\N	\N
17063	PUNTOS DE AGUA	12	5721	f	1	\N	\N
17064	REFORMA CHICA	12	5724	f	1	\N	\N
17065	SAN GERONIMO	12	5721	f	1	\N	\N
17066	SANTA DIONISIA	12	5722	f	1	\N	\N
17067	SANTA ISABEL	12	5721	f	1	\N	\N
17068	NECOCHEA	2	7630	f	1	\N	\N
17069	SANTA TERESA	12	5700	f	1	\N	\N
17070	SANTO DOMINGO	12	5700	f	1	\N	\N
17071	TAMASCANES	12	5721	f	1	\N	\N
17072	TRANSVAL	12	5721	f	1	\N	\N
17073	EL QUEBRACHO	12	5700	f	1	\N	\N
17074	ALGARROBAL VIEJO	10	4446	f	1	\N	\N
17075	ESTANCIA RIVADAVIA	12	5719	f	1	\N	\N
17076	TRES MARIAS	12	5700	f	1	\N	\N
17077	BAJO GRANDE DESVIO FCGB	10	4444	f	1	\N	\N
17078	CORRAL QUEMADO	10	4446	f	1	\N	\N
17079	EL VALLECITO	10	4440	f	1	\N	\N
17080	ALTO DE LA LE	12	5750	f	1	\N	\N
17081	FOGUISTA J F JUAREZ	10	4444	f	1	\N	\N
17082	ALTO GRANDE	12	5722	f	1	\N	\N
17083	ARBOLEDA	12	5750	f	1	\N	\N
17084	HOSTERIA JURAMENTO	10	4440	f	1	\N	\N
17085	CA	12	5750	f	1	\N	\N
17086	LA COSTOSA	10	4440	f	1	\N	\N
17087	CUATRO ESQUINAS	12	5750	f	1	\N	\N
17088	DIQUE LA FLORIDA	12	5750	f	1	\N	\N
17089	LOS BA	10	4440	f	1	\N	\N
17090	EL SALADO	12	5750	f	1	\N	\N
17091	EL TALA	12	5701	f	1	\N	\N
17092	EL VALLECITO	12	5750	f	1	\N	\N
17093	PASO DE BALDERRAMA	10	4440	f	1	\N	\N
17094	PIQUETE DE ANTA	10	4434	f	1	\N	\N
17095	POBLACION	10	4446	f	1	\N	\N
17096	ESTANCIA EL SALADO	12	5750	f	1	\N	\N
17097	LA ADELA	12	5736	f	1	\N	\N
17098	LA ATALAYA	12	5750	f	1	\N	\N
17099	RIO PIEDRAS	10	4434	f	1	\N	\N
17100	LA DELIA	12	5722	f	1	\N	\N
17101	LA MARIA	12	5722	f	1	\N	\N
17102	SAN JAVIER	10	4440	f	1	\N	\N
17103	LA PROVIDENCIA	12	5750	f	1	\N	\N
17104	LA YERBA BUENA	12	5722	f	1	\N	\N
17105	LAS HIGUERAS	12	5722	f	1	\N	\N
17106	LOMA DEL MEDIO	12	5750	f	1	\N	\N
17107	EL BORDO	10	4432	f	1	\N	\N
17108	MINA CAROLINA	12	5701	f	1	\N	\N
17109	OJO DE AGUA	12	5750	f	1	\N	\N
17110	PAINES	12	5736	f	1	\N	\N
17111	PAMPA DE LOS GOBERNADORES	12	5701	f	1	\N	\N
17112	MIRAFLORES M	10	4444	f	1	\N	\N
17113	SAN LORENZO	12	5757	f	1	\N	\N
17114	SANTA CLARA	12	5751	f	1	\N	\N
17115	EL PANTANO	12	5753	f	1	\N	\N
17116	EL SALADO DE AMAYA	12	5771	f	1	\N	\N
17117	EL SALTO	12	5753	f	1	\N	\N
17118	PIEDRAS BLANCAS	12	5750	f	1	\N	\N
17119	RIECITO	12	5750	f	1	\N	\N
17120	SOLOLOSTA	12	5750	f	1	\N	\N
17121	TAMBOREO	12	5750	f	1	\N	\N
17122	EL HORNITO	12	5755	f	1	\N	\N
17123	EL RINCON	12	5755	f	1	\N	\N
17124	LA CRUCESITA	12	5773	f	1	\N	\N
17125	LA MESILLA	12	5773	f	1	\N	\N
17126	LA MINA	12	5755	f	1	\N	\N
17127	AMAICHA	10	4419	f	1	\N	\N
17128	LAGUNA DE PATOS	12	5771	f	1	\N	\N
17129	CHICOANA	10	4419	f	1	\N	\N
17130	LAS RAICES	12	5773	f	1	\N	\N
17131	COLOME	10	4419	f	1	\N	\N
17132	CUCHIYACO	10	4419	f	1	\N	\N
17133	LOS SAUCES	12	5753	f	1	\N	\N
17134	EL CARMEN	10	4419	f	1	\N	\N
17135	GUALFIN	10	4419	f	1	\N	\N
17136	PIEDRAS ANCHAS	12	5755	f	1	\N	\N
17137	LA PUERTA	10	4419	f	1	\N	\N
17138	MONTE GRANDE	10	4419	f	1	\N	\N
17139	SAN MARTIN	10	4419	f	1	\N	\N
17140	POZO FRIO	12	5773	f	1	\N	\N
17141	SANTA CLARA	12	5701	f	1	\N	\N
17142	SANTA MARIA	12	5773	f	1	\N	\N
17143	VIEJA ESTANCIA	12	5773	f	1	\N	\N
17144	9 DE JULIO	12	5701	f	1	\N	\N
17145	ABRA GRANDE	10	4530	f	1	\N	\N
17146	COLONIA A	10	4530	f	1	\N	\N
17147	COLONIA AGRICOLA SAN AGUSTIN	10	4530	f	1	\N	\N
17148	COLONIA D	10	4530	f	1	\N	\N
17149	COLONIA SANTA MARIA	10	4530	f	1	\N	\N
17150	EL CARMEN	10	4530	f	1	\N	\N
17151	EL DESMONTE	10	4538	f	1	\N	\N
17152	EL QUEMADO	10	4530	f	1	\N	\N
17153	FINCA LA TOMA	10	4538	f	1	\N	\N
17154	FINCA MISION ZENTA	10	4530	f	1	\N	\N
17155	FORTIN BELGRANO	10	4530	f	1	\N	\N
17156	LA TOMA	10	4530	f	1	\N	\N
17157	LAS CORTADERAS	10	4530	f	1	\N	\N
17158	LAS MARAVILLAS	10	4538	f	1	\N	\N
17159	LOMAS DE OLMEDO	10	4530	f	1	\N	\N
17160	LOTE JOSEFINA	10	4530	f	1	\N	\N
17161	LOTE LUCRECIA	10	4530	f	1	\N	\N
17162	LOTE MARCELA	10	4530	f	1	\N	\N
17163	LOTE SARITA	10	4530	f	1	\N	\N
17164	MARIA JOSE	10	4530	f	1	\N	\N
17165	MARTINEZ DEL TINCO	10	4537	f	1	\N	\N
17166	MINAS YPF	10	4530	f	1	\N	\N
17167	POZO DE LA PIEDRA	10	4530	f	1	\N	\N
17168	POZO PRINGLES	10	4530	f	1	\N	\N
17169	PUESTO DE MOTIJO	10	4530	f	1	\N	\N
17170	QUE	10	4530	f	1	\N	\N
17171	POSTA DEL PORTEZUELO	12	5705	f	1	\N	\N
17172	SAN IGNACIO DE LOYOLA	10	4530	f	1	\N	\N
17173	VADO HONDO	10	4530	f	1	\N	\N
17174	AGUA VERDE	10	4561	f	1	\N	\N
17175	BALBUENA	10	4561	f	1	\N	\N
17176	BUENA FE	10	4561	f	1	\N	\N
17177	CAMPO LARGO	10	4554	f	1	\N	\N
17178	CHIRETE	10	4554	f	1	\N	\N
17179	CIERVO CANSADO	10	4535	f	1	\N	\N
17180	COLONIA BUENAVENTURA	10	4561	f	1	\N	\N
17181	DOS YUCHANES	10	4554	f	1	\N	\N
17182	EL BREAL	10	4535	f	1	\N	\N
17183	EL COLGADO	10	4430	f	1	\N	\N
17184	EL ESPINILLO	10	4430	f	1	\N	\N
17185	EL MIRADOR	10	4535	f	1	\N	\N
17186	EL 	10	4561	f	1	\N	\N
17187	EL PERTIGO	10	4554	f	1	\N	\N
17188	EL TALAR	10	4554	f	1	\N	\N
17189	EL TARTAGAL	10	4554	f	1	\N	\N
17190	EL YACON	10	4535	f	1	\N	\N
17191	EL ZAPALLO	10	4534	f	1	\N	\N
17192	LA CURVA	10	4554	f	1	\N	\N
17193	LA ENTRADA	10	4554	f	1	\N	\N
17194	LA ESPERANZA	10	4535	f	1	\N	\N
17195	LA MORA	10	4554	f	1	\N	\N
17196	LAS HORQUETAS	10	4554	f	1	\N	\N
17197	MADREJON	10	4554	f	1	\N	\N
17198	MISION SANTA LUCIA	10	4561	f	1	\N	\N
17199	MISIONES	10	4554	f	1	\N	\N
17200	PALO SANTO	10	4554	f	1	\N	\N
17201	PARAMAMAYA	10	4430	f	1	\N	\N
17202	PLUMA DEL PATO	10	4554	f	1	\N	\N
17203	POZO CERCADO	10	3636	f	1	\N	\N
17204	POZO DEL CHA	10	4554	f	1	\N	\N
17205	POZO DEL CUICO	10	4554	f	1	\N	\N
17206	POZO DEL SAUCE	10	4535	f	1	\N	\N
17207	POZO EL ALGARROBO	10	4430	f	1	\N	\N
17208	POZO HONDO	10	4554	f	1	\N	\N
17209	PUERTO DE DIAZ	10	4430	f	1	\N	\N
17210	PUESTO DEL PA	10	4554	f	1	\N	\N
17211	SAN AGUSTIN	10	4193	f	1	\N	\N
17212	SAN MIGUEL	10	4535	f	1	\N	\N
17213	SANTA ROSA	10	4535	f	1	\N	\N
17214	SANTOS LUGARES	10	4535	f	1	\N	\N
17215	SARGENTO CRISTOBAL	10	4430	f	1	\N	\N
17216	TRES YUCHANES	10	4430	f	1	\N	\N
17217	VUELTA DE LAS TOBAS	10	4554	f	1	\N	\N
17218	SAN VICENTE	10	4190	f	1	\N	\N
17219	PALOMAR	10	4190	f	1	\N	\N
17220	PASO VERDE	10	4198	f	1	\N	\N
17221	POTRERO	10	4195	f	1	\N	\N
17222	ROSARIO FUNCA	10	4190	f	1	\N	\N
17223	SAN JUAN	10	4193	f	1	\N	\N
17224	LAS MOJARRITAS	10	4195	f	1	\N	\N
17225	LOS CANTEROS	10	4195	f	1	\N	\N
17226	SAN PEDRO DE LOS CORRALES	10	4191	f	1	\N	\N
17227	AGUAS CALIENTES	10	4190	f	1	\N	\N
17228	ALMIRANTE BROWN	10	4193	f	1	\N	\N
17229	ARENAL	10	4198	f	1	\N	\N
17230	ARJUNTAS	10	4430	f	1	\N	\N
17231	BAJADA	10	4190	f	1	\N	\N
17232	BAJADA DE GAVI	10	4198	f	1	\N	\N
17233	BAJADA GRANDE	10	4198	f	1	\N	\N
17234	BALBOA	10	4193	f	1	\N	\N
17235	BA	10	4190	f	1	\N	\N
17236	BELLA VISTA	10	4193	f	1	\N	\N
17237	CAMARA	10	4198	f	1	\N	\N
17238	CONDOR	10	4193	f	1	\N	\N
17239	COPO QUILE	10	4193	f	1	\N	\N
17240	COSME	10	4190	f	1	\N	\N
17241	DIAMANTE	10	4198	f	1	\N	\N
17242	DURAZNITO	10	4190	f	1	\N	\N
17243	EL BORDO	10	4193	f	1	\N	\N
17244	EL CONDOR	10	4193	f	1	\N	\N
17245	EL CORRAL VIEJO	10	4198	f	1	\N	\N
17246	EL MORANILLO	10	4430	f	1	\N	\N
17247	EL NARANJO	10	4191	f	1	\N	\N
17248	EL OJITO	10	4198	f	1	\N	\N
17249	EL PORTEZUELO	10	4190	f	1	\N	\N
17250	EL POTRERO	10	4193	f	1	\N	\N
17251	EL PUESTITO	10	4198	f	1	\N	\N
17252	EL QUEMADO	10	4198	f	1	\N	\N
17253	EL TANDIL	10	4198	f	1	\N	\N
17254	FEDERACION	10	4198	f	1	\N	\N
17255	FUERTE QUEMADO	10	4430	f	1	\N	\N
17256	HORCONES	10	4198	f	1	\N	\N
17257	LA BANDA	10	4190	f	1	\N	\N
17258	LA CIENAGA	10	4193	f	1	\N	\N
17259	LA HOYADA	10	4198	f	1	\N	\N
17260	LA MATILDE	10	4190	f	1	\N	\N
17261	LA PALATA	10	4198	f	1	\N	\N
17262	LA PLATA	10	4198	f	1	\N	\N
17263	LAS MOJARRAS	10	4198	f	1	\N	\N
17264	LAS PIEDRITAS	10	4190	f	1	\N	\N
17265	LAS VENTANAS	10	4198	f	1	\N	\N
17266	LOS BA	10	4193	f	1	\N	\N
17267	LOS CHURQUIS	10	4198	f	1	\N	\N
17268	LOS ROSALES	10	4193	f	1	\N	\N
17269	LOS ZANJONES	10	4198	f	1	\N	\N
17270	MADARIAGA	10	4193	f	1	\N	\N
17271	MORENILLO	10	4193	f	1	\N	\N
17272	OJO DE AGUA	10	4190	f	1	\N	\N
17273	OVANDO	10	4190	f	1	\N	\N
17274	OVEJERIA	10	4198	f	1	\N	\N
17275	POTRERILLO	10	4190	f	1	\N	\N
17276	POZO VERDE	10	4198	f	1	\N	\N
17277	POZOS LARGOS	10	4198	f	1	\N	\N
17278	PUENTE DE PLATA	10	4193	f	1	\N	\N
17279	RIO URUE	10	4193	f	1	\N	\N
17280	SAN ESTEBAN	10	4190	f	1	\N	\N
17281	SAN FELIPE	10	4198	f	1	\N	\N
17282	SAN LORENZO HORCONES	10	4198	f	1	\N	\N
17283	SAN LUIS	10	4193	f	1	\N	\N
17284	SANTA ANA	10	4430	f	1	\N	\N
17285	SANTA CRUZ	10	4430	f	1	\N	\N
17286	SANTA ROSA	10	4198	f	1	\N	\N
17287	SIMBOL YACO	10	4430	f	1	\N	\N
17288	TAMAS CORTADAS	10	4198	f	1	\N	\N
17289	VAQUERIA	10	4430	f	1	\N	\N
17290	VIADUCTO EL MU	10	4190	f	1	\N	\N
17291	VILLA AURELIA	10	4190	f	1	\N	\N
17292	LOS POCITOS	10	4190	f	1	\N	\N
17293	CARAPACHAY	2	1605	f	1	\N	\N
17294	FLORIDA	2	1602	f	1	\N	\N
17295	FLORIDA OESTE	2	1602	f	1	\N	\N
17296	LA LUCILA	2	1636	f	1	\N	\N
17297	MUNRO	2	1605	f	1	\N	\N
17298	OLIVOS	2	1636	f	1	\N	\N
17299	VICENTE LOPEZ	2	1638	f	1	\N	\N
17300	VILLA MARTELLI	2	1603	f	1	\N	\N
17301	ALEJO DE ALBERRO	10	4407	f	1	\N	\N
17302	ALFARCITO	10	4409	f	1	\N	\N
17303	BALLENAL	10	4405	f	1	\N	\N
17304	CAMARA	10	4405	f	1	\N	\N
17305	CARABAJAL	10	4405	f	1	\N	\N
17306	CERRO BAYO	10	4409	f	1	\N	\N
17307	CERRO NEGRO	10	4190	f	1	\N	\N
17308	CHORRILLITOS	10	4409	f	1	\N	\N
17309	CHORRILLOS	10	4409	f	1	\N	\N
17310	DAMIAN M TORINO	10	4409	f	1	\N	\N
17311	DIEGO DE ALMAGRO	10	4409	f	1	\N	\N
17312	DOCTOR FACUNDO ZUVIRIA	10	4421	f	1	\N	\N
17313	EL ALFREDITO	10	4409	f	1	\N	\N
17314	EL ALISAL	10	4409	f	1	\N	\N
17315	EL CARMEN	10	4405	f	1	\N	\N
17316	EL CORRALITO	10	4405	f	1	\N	\N
17317	EL DORADO	10	4405	f	1	\N	\N
17318	EL ENCON	10	4407	f	1	\N	\N
17319	EL GOLGOTA	10	4409	f	1	\N	\N
17320	EL MANZANO	10	4405	f	1	\N	\N
17321	EL MOLLAR	10	4405	f	1	\N	\N
17322	EL PORVENIR	10	4405	f	1	\N	\N
17323	EL PUCARA	10	4405	f	1	\N	\N
17324	EL PUYIL	10	4405	f	1	\N	\N
17325	EL ROSAL	10	4405	f	1	\N	\N
17326	EL TIMBO	10	4405	f	1	\N	\N
17327	EL TORO	10	4409	f	1	\N	\N
17328	ELTUNAL	10	4407	f	1	\N	\N
17329	ENCRUCIJADA	10	4409	f	1	\N	\N
17330	ENCRUCIJADA DE TASTIL	10	4409	f	1	\N	\N
17331	GOBERNADOR MANUEL SOLA	10	4409	f	1	\N	\N
17332	GOBERNADOR SARAVIA	10	4409	f	1	\N	\N
17333	HUAICONDO	10	4409	f	1	\N	\N
17334	INCAHUASI	10	4409	f	1	\N	\N
17335	INCAMAYO	10	4409	f	1	\N	\N
17336	INGENIERO MAURY	10	4409	f	1	\N	\N
17337	KILOMETRO 1172	10	4407	f	1	\N	\N
17338	LA ESTELA	10	4405	f	1	\N	\N
17339	LAS ARCAS	10	4407	f	1	\N	\N
17340	LAS ARENAS	10	4405	f	1	\N	\N
17341	LAS CAPILLAS	10	4409	f	1	\N	\N
17342	LAS CEBADAS	10	4409	f	1	\N	\N
17343	LAS CUEVAS	10	4409	f	1	\N	\N
17344	LAS MESADAS	10	4405	f	1	\N	\N
17345	LAS ROSAS	10	4405	f	1	\N	\N
17346	MEDIA LUNA	10	4405	f	1	\N	\N
17347	MERCED DE ARRIBA	10	4405	f	1	\N	\N
17348	MESETA	10	4409	f	1	\N	\N
17349	MINA CAROLINA	10	4409	f	1	\N	\N
17350	PASCHA	10	4405	f	1	\N	\N
17351	PIE DE LA CUESTA	10	4405	f	1	\N	\N
17352	POTRERO DE LINARES	10	4407	f	1	\N	\N
17353	POTRERO DE URIBURU	10	4407	f	1	\N	\N
17354	PUERTA DE TASTIL	10	4409	f	1	\N	\N
17355	QUEBRADA DEL TORO	10	4409	f	1	\N	\N
17356	QUEBRADA MU	10	4409	f	1	\N	\N
17357	SANTA ROSA DE TASTIL	10	4409	f	1	\N	\N
17358	TACUARA	10	4409	f	1	\N	\N
17359	TORO	10	4409	f	1	\N	\N
17360	TRES CRUCES	10	4409	f	1	\N	\N
17361	VILLA SOLA	10	4409	f	1	\N	\N
17362	VIRREY TOLEDO	10	4407	f	1	\N	\N
17363	ANGOSTURA	10	4415	f	1	\N	\N
17364	ISONZA	10	4427	f	1	\N	\N
17365	LA CABA	10	4427	f	1	\N	\N
17366	LA MERCED	10	4427	f	1	\N	\N
17367	LAS VI	10	4427	f	1	\N	\N
17368	MINA DON OTTO	10	4425	f	1	\N	\N
17369	PALO PINTADO	10	4427	f	1	\N	\N
17370	RUMIUARCO	10	4427	f	1	\N	\N
17371	ANGOSTURA	10	4560	f	1	\N	\N
17372	BARRIO SAN CAYETANO	10	4400	f	1	\N	\N
17373	CAPIAZUTTI	10	4560	f	1	\N	\N
17374	CARAPARI	10	4560	f	1	\N	\N
17375	COLONIA ZANJA DEL TIGRE	10	4560	f	1	\N	\N
17376	DIQUE ITIRUYO	10	4568	f	1	\N	\N
17377	EL CHORRO	10	4560	f	1	\N	\N
17378	EL CIENAGO	10	4554	f	1	\N	\N
17379	FRONTERA TRES	10	4560	f	1	\N	\N
17380	FRONTERA 4	10	4560	f	1	\N	\N
17381	FRONTERA 5	10	4560	f	1	\N	\N
17382	BARRIO LA LOMA	10	4400	f	1	\N	\N
17383	LA SOLEDAD	10	4560	f	1	\N	\N
17384	LOTE 27	10	4560	f	1	\N	\N
17385	MISION FRANCISCANA	10	4560	f	1	\N	\N
17386	PARAJE CAMPO LARGO	10	4560	f	1	\N	\N
17387	LA PORCELANA	10	4560	f	1	\N	\N
17388	POZO BERMEJO	10	4560	f	1	\N	\N
17389	PUERTO BAULES	10	4552	f	1	\N	\N
17390	RIO SECO	10	4552	f	1	\N	\N
17391	S JOLLIN	10	4560	f	1	\N	\N
17392	SAN LAURENCIO	10	4560	f	1	\N	\N
17393	TUYUNTI	10	4560	f	1	\N	\N
17394	VILLA GENERAL GUEMES	10	4560	f	1	\N	\N
17395	BARRIO SAN ANTONIO	10	4560	f	1	\N	\N
17396	YACAY	10	4560	f	1	\N	\N
17397	YACIMIENTO TONONO	10	4560	f	1	\N	\N
17398	ZANJA HONDA	10	4560	f	1	\N	\N
17399	ANGOSTO PESCADO	10	4651	f	1	\N	\N
17400	CAPILLA FUERTE	10	4651	f	1	\N	\N
17401	CONDADO	10	4651	f	1	\N	\N
17402	CUESTA AZUL	10	4651	f	1	\N	\N
17403	EL AGUILAR	10	4651	f	1	\N	\N
17404	HUERTA	10	4651	f	1	\N	\N
17405	LIPEO	10	4651	f	1	\N	\N
17406	MECOYITA	10	4651	f	1	\N	\N
17407	POSCAYA	10	4651	f	1	\N	\N
17408	PUNCO VISCANA	10	4651	f	1	\N	\N
17409	SAN MARCOS	10	4651	f	1	\N	\N
17410	SANTO DOMINGO SANTA VICTORIA	10	4449	f	1	\N	\N
17411	SOLEDANI	10	4651	f	1	\N	\N
17412	TRUSUCA	10	4651	f	1	\N	\N
17413	VISCACHANI	10	4651	f	1	\N	\N
17414	ANCHUMBIL	9	5361	f	1	\N	\N
17415	EL CHUSCHIN	9	5361	f	1	\N	\N
17416	ESTANCIA DE MAIZ	9	5361	f	1	\N	\N
17417	KILOMETRO 180	15	4000	f	1	\N	\N
17418	LAS TUCUMANESAS	9	5361	f	1	\N	\N
17419	PIEDRA PINTADA	9	5361	f	1	\N	\N
17420	PIEDRA DE TALAMPAYA	9	5361	f	1	\N	\N
17421	VILLA ANGELINA	15	4105	f	1	\N	\N
17422	SALINAS DEL LEONCITO	9	5361	f	1	\N	\N
17423	EL PORTEZUELO	17	9201	f	1	\N	\N
17424	TRES CERROS	9	5361	f	1	\N	\N
17425	ALTO LAS LECHUZAS	15	4147	f	1	\N	\N
17426	AROCAS	15	4174	f	1	\N	\N
17427	BARRIO TEXTIL	15	4146	f	1	\N	\N
17428	CALERA DE CHIRIMAYO	15	4146	f	1	\N	\N
17429	CAMPO SOLCO LOS COCHAMOLLES	15	4146	f	1	\N	\N
17430	COCHAMOLLE	15	4146	f	1	\N	\N
17431	SANTA ELENA	9	5361	f	1	\N	\N
17432	COSTA DEL RIO SECO	15	4149	f	1	\N	\N
17433	EL PUESTO	15	4149	f	1	\N	\N
17434	ENSENADA	15	4174	f	1	\N	\N
17435	ESCUELA 115	15	4146	f	1	\N	\N
17436	ESCUELA 168	15	4146	f	1	\N	\N
17437	ESCUELA 17	15	4146	f	1	\N	\N
17438	CACHEL	17	9201	f	1	\N	\N
17439	ESCUELA 18	15	4146	f	1	\N	\N
17440	ESCUELA 118	15	4146	f	1	\N	\N
17441	ESCUELA 186	15	4146	f	1	\N	\N
17442	ESCUELA 19	15	4146	f	1	\N	\N
17443	ESCUELA 234	15	4146	f	1	\N	\N
17444	ESCUELA 239	15	4146	f	1	\N	\N
17445	ESCUELA 268	15	4146	f	1	\N	\N
17446	ESCUELA 365	15	4146	f	1	\N	\N
17447	ESCUELA 387	15	4146	f	1	\N	\N
17448	ESCUELA 6	15	4146	f	1	\N	\N
17449	ESCUELA 65	15	4146	f	1	\N	\N
17450	ESCUELA 85	15	4146	f	1	\N	\N
17451	ESCUELA ALMIRANTE BROWN	15	4146	f	1	\N	\N
17452	ESCUELA FLORENCIO VARELA	15	4146	f	1	\N	\N
17453	ESCUELA GREGORIA LAMADRID	15	4146	f	1	\N	\N
17454	ESCUELA MANUEL DOMINGO BASSAIL	15	4146	f	1	\N	\N
17455	ESCUELA MERCEDES PACHECO	15	4146	f	1	\N	\N
17456	ISCHILLON	15	4146	f	1	\N	\N
17457	LA BANDERITA	15	4132	f	1	\N	\N
17458	LAS CUEVAS	15	4146	f	1	\N	\N
17459	LAS GUCHAS LOS GUCHEA	15	4151	f	1	\N	\N
17460	LAS LENGUAS LAS LEGUAS	15	4149	f	1	\N	\N
17461	LAS PAVAS	15	4146	f	1	\N	\N
17462	LA AIDA	14	3062	f	1	\N	\N
17463	LA DELIA	14	3062	f	1	\N	\N
17464	LA DORA	14	3062	f	1	\N	\N
17465	LA FELICIANA	14	3062	f	1	\N	\N
17466	LOS AGUEROS	15	4174	f	1	\N	\N
17467	LA ISLETA	14	3062	f	1	\N	\N
17468	LA LIBIA	14	3062	f	1	\N	\N
17469	LA MAGDALENA	14	3062	f	1	\N	\N
17470	LOS AGUIRRE	15	4174	f	1	\N	\N
17471	LA SANTAFECINA	14	3062	f	1	\N	\N
17472	LAS CHILCAS	14	3062	f	1	\N	\N
17473	LAS ISLETAS	14	3062	f	1	\N	\N
17474	LAS MOCHAS	14	3062	f	1	\N	\N
17475	LAS TERESAS	14	3062	f	1	\N	\N
17476	SAN GERMAN	14	3062	f	1	\N	\N
17477	LOS LESCANOS	15	4174	f	1	\N	\N
17478	LOS TIMBOS	15	4101	f	1	\N	\N
17479	ALEJITO	14	4350	f	1	\N	\N
17480	AZOGASTA	14	4350	f	1	\N	\N
17481	AMPA	14	4350	f	1	\N	\N
17482	CARRETERO	14	4350	f	1	\N	\N
17483	CORRAL GRANDE	14	4350	f	1	\N	\N
17484	CRUZ CHULA	14	4350	f	1	\N	\N
17485	CRUZ LOMA	14	4350	f	1	\N	\N
17486	DOLORES	14	4350	f	1	\N	\N
17487	DOS HERMANOS	14	4350	f	1	\N	\N
17488	EL QUEMADO	14	4350	f	1	\N	\N
17489	EL SAUCE	14	4350	f	1	\N	\N
17490	GUAYPE	14	4350	f	1	\N	\N
17491	MUYO	15	4146	f	1	\N	\N
17492	IUCHAN	14	4350	f	1	\N	\N
17493	JUMI POZO	14	4350	f	1	\N	\N
17494	PIEDRA GRANDE	15	4146	f	1	\N	\N
17495	LA REDUCCION	14	4350	f	1	\N	\N
17496	LASPA	14	4350	f	1	\N	\N
17497	LAURELES	14	4350	f	1	\N	\N
17498	NUEVA GRANADA	14	4350	f	1	\N	\N
17499	LA CASTELLANA	17	9111	f	1	\N	\N
17500	RIEGASTA	15	4174	f	1	\N	\N
17501	PADUA	14	4350	f	1	\N	\N
17502	PAMPA POZO	14	4350	f	1	\N	\N
17503	POZO GRANDE	14	4350	f	1	\N	\N
17504	PUENTE RIO SALADO	14	4350	f	1	\N	\N
17505	REPECHO DIAZ	14	4350	f	1	\N	\N
17506	REPECHO MONTENEGRO	14	4350	f	1	\N	\N
17507	BARRIO ASTRA	17	9003	f	1	\N	\N
17508	RODEO BAJADA	14	4350	f	1	\N	\N
17509	SAN ANTONIO	14	4350	f	1	\N	\N
17510	SAN FRANCISCO	14	4350	f	1	\N	\N
17511	SAN PEDRO	14	4350	f	1	\N	\N
17512	SAN RAMON	14	4350	f	1	\N	\N
17513	SAN SIMON	14	4350	f	1	\N	\N
17514	CALETA CORDOVA	17	9003	f	1	\N	\N
17515	SANTA MARIA	14	4350	f	1	\N	\N
17516	SIN DESCANSO	14	4350	f	1	\N	\N
17517	SURI	14	4350	f	1	\N	\N
17518	TRES HERMANAS	14	4350	f	1	\N	\N
17519	SAN ANTONIO	15	4174	f	1	\N	\N
17520	CONTRERAS ESTABLECIMIENTO	14	4200	f	1	\N	\N
17521	EL PUESTITO	14	4200	f	1	\N	\N
17522	SAN CARLOS	15	4146	f	1	\N	\N
17523	EL VINALAR	14	4200	f	1	\N	\N
17524	MERCEDES	14	4200	f	1	\N	\N
17525	PUESTO DEL MEDIO	14	4200	f	1	\N	\N
17526	VILLA CONSTANTINA	14	4200	f	1	\N	\N
17527	VILLA GRIMANESA	14	4200	f	1	\N	\N
17528	SAN RAMON	15	4149	f	1	\N	\N
17529	25 DE MAYO	14	4231	f	1	\N	\N
17530	ARBOL SOLO	14	4205	f	1	\N	\N
17531	BELLA VISTA	14	4230	f	1	\N	\N
17532	SANTA ROSA	15	4242	f	1	\N	\N
17533	BELTRAN LORETO	14	4230	f	1	\N	\N
17534	CAMPO DE AMOR	14	4230	f	1	\N	\N
17535	CHAVES	14	4205	f	1	\N	\N
17536	EL NERIO	14	4205	f	1	\N	\N
17537	EL SE	14	4205	f	1	\N	\N
17538	ENVIDIA	14	4230	f	1	\N	\N
17539	LA BLANCA	14	4205	f	1	\N	\N
17540	LA CORTADERA	14	4205	f	1	\N	\N
17541	LA LAURA	14	4230	f	1	\N	\N
17542	LA MELADA	14	4205	f	1	\N	\N
17543	LA POLVAREDA	14	4205	f	1	\N	\N
17544	LA PROVIDENCIA	14	4205	f	1	\N	\N
17545	VILLA DEVOTO	15	4146	f	1	\N	\N
17546	LA VIUDA	14	4205	f	1	\N	\N
17547	INGENIERO ENRIQUE H FAURE	18	3636	f	1	\N	\N
17548	LAS DOS FLORES	14	4230	f	1	\N	\N
17549	LOS CERRILLOS	14	4205	f	1	\N	\N
17550	YUNCA SUMA	15	4146	f	1	\N	\N
17551	PAMPA POZO	14	4230	f	1	\N	\N
17552	PORONGAL	14	4230	f	1	\N	\N
17553	SAN AGUSTIN	14	4205	f	1	\N	\N
17554	SAN BENITO	14	4205	f	1	\N	\N
17555	SAN IGNACIO	14	4230	f	1	\N	\N
17556	SAN LUIS	14	4230	f	1	\N	\N
17557	SAN MANUEL	14	4205	f	1	\N	\N
17558	SAN PASTOR	14	4205	f	1	\N	\N
17559	SAN RAMON	14	4205	f	1	\N	\N
17560	SAN ROQUE	14	4205	f	1	\N	\N
17561	SANTA ANA	14	4205	f	1	\N	\N
17562	SANTA ROSA DE CORONEL	14	4230	f	1	\N	\N
17563	SANTA ROSA	14	4230	f	1	\N	\N
17564	TRES BAJADAS	14	4230	f	1	\N	\N
17565	KILOMETRO 11	17	9000	f	1	\N	\N
17566	ATAHUALPA	14	3714	f	1	\N	\N
17567	COLOMBIA	14	3714	f	1	\N	\N
17568	EL CERRITO	14	4301	f	1	\N	\N
17569	EL PALMAR	14	3714	f	1	\N	\N
17570	EL PALOMAR	14	3714	f	1	\N	\N
17571	FIERRO	14	3714	f	1	\N	\N
17572	GENERAL FRANCISCO B BOSCH	18	3632	f	1	\N	\N
17573	OBRAJE LOS TIGRES	14	3714	f	1	\N	\N
17574	AGUADITA	15	4178	f	1	\N	\N
17575	CAMPO LA ANGELITA	14	3712	f	1	\N	\N
17576	COLONIA EL PELIGRO	14	3712	f	1	\N	\N
17577	EL AEROLITO	14	3712	f	1	\N	\N
17578	EL PERSEGUIDO	14	3712	f	1	\N	\N
17579	EL SILENCIO	14	3712	f	1	\N	\N
17580	ESTADOS UNIDOS	14	3712	f	1	\N	\N
17581	ALABAMA NUEVA	15	4178	f	1	\N	\N
17582	KILOMETRO 1297	14	3712	f	1	\N	\N
17583	LA ANGELITA	14	3712	f	1	\N	\N
17584	LA ARMONIA	14	3712	f	1	\N	\N
17585	LA GRANJA	14	3712	f	1	\N	\N
17586	LAS PERFORACIONES	14	3714	f	1	\N	\N
17587	LAVALLE	14	3712	f	1	\N	\N
17588	PINEDO	14	3712	f	1	\N	\N
17589	POZO VIL	14	3712	f	1	\N	\N
17590	PUESTO DEL MEDIO	14	3712	f	1	\N	\N
17591	ALTO LAS LECHUZAS	15	4178	f	1	\N	\N
17592	SAN PEDRO	14	3712	f	1	\N	\N
17593	URUNDEL	14	3712	f	1	\N	\N
17594	ANCHORIGA	14	4313	f	1	\N	\N
17595	ASPA SINCHI	14	4313	f	1	\N	\N
17596	BARRANCAS	14	4313	f	1	\N	\N
17597	BOQUERON	14	4313	f	1	\N	\N
17598	ANDRES FERREYRA	15	4178	f	1	\N	\N
17599	CHARQUINA	14	4313	f	1	\N	\N
17600	CHILPA MAYO	14	4313	f	1	\N	\N
17601	EL DORADO	14	4313	f	1	\N	\N
17602	GARCEANO	14	4313	f	1	\N	\N
17603	BAJO GRANDE	15	4111	f	1	\N	\N
17604	ISLA VERDE	14	4313	f	1	\N	\N
17605	BELLO HORIZONTE	15	4178	f	1	\N	\N
17606	KILOMETRO 437	14	4313	f	1	\N	\N
17607	KILOMETRO 473	14	4313	f	1	\N	\N
17608	BRACHO VIEJO	15	4178	f	1	\N	\N
17609	BUSTAMANTE	15	4184	f	1	\N	\N
17610	LA BLANCA	14	4313	f	1	\N	\N
17611	RESERVA NATURAL FORMOSA	18	3634	f	1	\N	\N
17612	LAGUNA BLANCA	14	4313	f	1	\N	\N
17613	RIO MUERTO	18	3634	f	1	\N	\N
17614	LINTON	14	4313	f	1	\N	\N
17615	SAN ANTONIO	18	3634	f	1	\N	\N
17616	MAJADAS	14	4313	f	1	\N	\N
17617	SAN CAMILO	18	3606	f	1	\N	\N
17618	PAMPA ATUN	14	4313	f	1	\N	\N
17619	MAJADAS SUD	14	4313	f	1	\N	\N
17620	PUESTO DEL ROSARIO	14	4313	f	1	\N	\N
17621	SAN ISIDRO	18	3634	f	1	\N	\N
17622	SUNCHO POZO	14	4613	f	1	\N	\N
17623	TIO CHACRA	14	4313	f	1	\N	\N
17624	TRES POZOS	18	3634	f	1	\N	\N
17625	TULUN	14	4313	f	1	\N	\N
17626	TTE CNEL GASPAR CAMPOS	18	3630	f	1	\N	\N
17627	CAMPO LA FLOR LOS RALOS	15	4182	f	1	\N	\N
17628	VILLA ELENA	14	4313	f	1	\N	\N
17629	VACA PERDIDA	18	3636	f	1	\N	\N
17630	VEINTIOCHO DE MARZO	14	3760	f	1	\N	\N
17631	BINAL ESQUINA	14	3760	f	1	\N	\N
17632	EL MATACO	14	3760	f	1	\N	\N
17633	KILOMETRO 515	14	3760	f	1	\N	\N
17634	LA ENCALADA	14	3760	f	1	\N	\N
17635	LA ESTANCIA	14	3760	f	1	\N	\N
17636	SUNCHO POZO	14	3760	f	1	\N	\N
17637	TINAP JERAYOJ	14	3760	f	1	\N	\N
17638	BOCA DEL TIGRE	14	4184	f	1	\N	\N
17639	CERCO CUATRO	15	4178	f	1	\N	\N
17640	CACHICO	14	4306	f	1	\N	\N
17641	CHARCO VIEJO	14	4184	f	1	\N	\N
17642	EL A	14	4306	f	1	\N	\N
17643	EL GUAYACAN	14	4306	f	1	\N	\N
17644	LAS ABRAS	14	4306	f	1	\N	\N
17645	POLEO POZO	14	4184	f	1	\N	\N
17646	TORO POZO	14	4306	f	1	\N	\N
17647	A	14	4184	f	1	\N	\N
17648	ANIMAS	14	4184	f	1	\N	\N
17649	ARBOLITOS	14	4184	f	1	\N	\N
17650	COLONIA EL PUESTO	15	4178	f	1	\N	\N
17651	BAJO HONDO	14	4184	f	1	\N	\N
17652	BELLA VISTA	14	4184	f	1	\N	\N
17653	CEJA POZO	14	4184	f	1	\N	\N
17654	COLONIA EL TARCO	15	4178	f	1	\N	\N
17655	DON BARTOLO	14	4184	f	1	\N	\N
17656	EL CAMBIADO	14	4184	f	1	\N	\N
17657	COLONIA LA BONARIA	15	4178	f	1	\N	\N
17658	EL MOLAR	14	4184	f	1	\N	\N
17659	EL PARANA	14	4184	f	1	\N	\N
17660	GASPAR SUAREZ	14	4184	f	1	\N	\N
17661	LA LANCHA	17	9200	f	1	\N	\N
17662	HUMAITA	14	4184	f	1	\N	\N
17663	LA ESPERANZA	14	4184	f	1	\N	\N
17664	LOS RALOS	14	4184	f	1	\N	\N
17665	COLONIA LA ORTIZ	15	4178	f	1	\N	\N
17666	POZO LERDO	14	4184	f	1	\N	\N
17667	POZO LINDO	14	4184	f	1	\N	\N
17668	COLONIA LA ROCA	15	4178	f	1	\N	\N
17669	LAGO CARLOS PELLEGRINI	17	9217	f	1	\N	\N
17670	PUERTA GRANDE	14	4184	f	1	\N	\N
17671	RETIRO	14	4184	f	1	\N	\N
17672	SUNCHO PUJIO	14	4184	f	1	\N	\N
17673	TENENE	14	4184	f	1	\N	\N
17674	TUSCA POZO	14	4184	f	1	\N	\N
17675	UCLAR	14	4184	f	1	\N	\N
17676	UTRUNJOS	14	4184	f	1	\N	\N
17677	VITEACA	14	4184	f	1	\N	\N
17678	COLONIA MERCEDES	15	4178	f	1	\N	\N
17679	COLONIA MISTOL	15	4178	f	1	\N	\N
17680	COLONIA MONTEROS	15	4178	f	1	\N	\N
17681	COLONIA SAN LUIS	15	4178	f	1	\N	\N
17682	COLONIA SAN MIGUEL	15	4178	f	1	\N	\N
17683	ALBARDON	14	4208	f	1	\N	\N
17684	COLONIA SANTA RITA	15	4178	f	1	\N	\N
17685	BURRA HUA	14	4208	f	1	\N	\N
17686	CRUZ ALTA	15	4178	f	1	\N	\N
17687	LA DORMIDA	14	4208	f	1	\N	\N
17688	LA RAMADITA	14	4208	f	1	\N	\N
17689	SANTA BARBARA	14	4208	f	1	\N	\N
17690	SAUCE SOLO	14	4208	f	1	\N	\N
17691	ANCHILO	14	3740	f	1	\N	\N
17692	TINAJERALOJ	14	3740	f	1	\N	\N
17693	PARAJE EL PRADO	14	3740	f	1	\N	\N
17694	PARAJE LA PAMPA	14	3740	f	1	\N	\N
17695	EL CARBON	15	4184	f	1	\N	\N
17696	PARAJE LILO VIEJO	14	3740	f	1	\N	\N
17697	PARAJE MILAGRO	14	3740	f	1	\N	\N
17698	EL CARDENAL	15	4178	f	1	\N	\N
17699	PARAJE OBRAJE MARIA ANGELICA	14	3740	f	1	\N	\N
17700	PARAJE VILLA YOLANDA	14	3740	f	1	\N	\N
17701	EL CARMEN PUENTE ALTO	15	4178	f	1	\N	\N
17702	PROVIRU	14	3740	f	1	\N	\N
17703	BOCA DEL RIACHO DE PILAGA	18	3600	f	1	\N	\N
17704	CA	18	3600	f	1	\N	\N
17705	AGUA BLANCA	14	5250	f	1	\N	\N
17706	CAPILLA SAN ANTONIO	18	3600	f	1	\N	\N
17707	ANTUCO	14	5250	f	1	\N	\N
17708	ARBOLITOS	14	5250	f	1	\N	\N
17709	COLONIA PUENTE PUCU	18	3600	f	1	\N	\N
17710	BALBUENA	14	5250	f	1	\N	\N
17711	BUENA VISTA	14	5250	f	1	\N	\N
17712	CALERAS	14	5250	f	1	\N	\N
17713	COLONIA PUENTE URIBURU	18	3600	f	1	\N	\N
17714	GUAYCOLEC	18	3600	f	1	\N	\N
17715	HOSPITAL RURAL	18	3600	f	1	\N	\N
17716	ISLA 9 DE JULIO	18	3600	f	1	\N	\N
17717	ISLA OCA	18	3600	f	1	\N	\N
17718	LA COLONIA	18	3600	f	1	\N	\N
17719	LA FLORIDA	18	3600	f	1	\N	\N
17720	LOTE 4	18	3600	f	1	\N	\N
17721	EL CEVILAR	15	4178	f	1	\N	\N
17722	MONTE AGUDO	18	3600	f	1	\N	\N
17723	MONTE LINDO	18	3600	f	1	\N	\N
17724	MONTEAGUDO	18	3600	f	1	\N	\N
17725	EL CORTE	15	4178	f	1	\N	\N
17726	EL CRUCE	15	4178	f	1	\N	\N
17727	PQUE BOT FORESTAL L TORTORELLI	18	3600	f	1	\N	\N
17728	EL CUADRO	15	4178	f	1	\N	\N
17729	COSTA DEL TAMBO	4	5801	f	1	\N	\N
17730	PRESIDENTE YRIGOYEN	18	3601	f	1	\N	\N
17731	PUERTO DALMACIA	18	3600	f	1	\N	\N
17732	SANTA CATALINA	18	3600	f	1	\N	\N
17733	TIMBO PORA	18	3600	f	1	\N	\N
17734	TRES MARIAS	18	3600	f	1	\N	\N
17735	EL PAJAL	15	4178	f	1	\N	\N
17736	VILLA EMILIA	18	3600	f	1	\N	\N
17737	COLONIA DALMACIA	18	3600	f	1	\N	\N
17738	EL PALOMAR	15	4186	f	1	\N	\N
17739	COLONIA ISLA ALVAREZ	18	3600	f	1	\N	\N
17740	COLONIA ISLA DE ORO	18	3600	f	1	\N	\N
17741	EL PRADO	15	4184	f	1	\N	\N
17742	EL TALAR	15	4178	f	1	\N	\N
17743	CA	14	5250	f	1	\N	\N
17744	CANTAMAMPA	14	5250	f	1	\N	\N
17745	ESCUELA BLAS PARERA	15	4178	f	1	\N	\N
17746	CARANCHI YACO	14	5250	f	1	\N	\N
17747	ESCUELA 106	15	4178	f	1	\N	\N
17748	SIERRA CHICA	17	9121	f	1	\N	\N
17749	CARRERA VIEJA	14	5250	f	1	\N	\N
17750	ESCUELA 108	15	4178	f	1	\N	\N
17751	CHA	14	5250	f	1	\N	\N
17752	ESCUELA 109	15	4178	f	1	\N	\N
17753	ESCUELA 110	15	4178	f	1	\N	\N
17754	CHA	14	5251	f	1	\N	\N
17755	ESCUELA 111	15	4178	f	1	\N	\N
17756	CORTADERAS	14	5250	f	1	\N	\N
17757	EL DIVISADERO	14	5250	f	1	\N	\N
17758	ESCUELA 12 DE OCTUBRE	15	4178	f	1	\N	\N
17759	EL PUESTO	14	5250	f	1	\N	\N
17760	EL RETIRO	14	5251	f	1	\N	\N
17761	ESCUELA 141	15	4178	f	1	\N	\N
17762	EL SAUCE	14	5250	f	1	\N	\N
17763	ESCUELA 142	15	4178	f	1	\N	\N
17764	EL SEGUNDO	14	5250	f	1	\N	\N
17765	ESPERANZA	14	5250	f	1	\N	\N
17766	ESCUELA 220	15	4178	f	1	\N	\N
17767	ESPINILLO	14	5250	f	1	\N	\N
17768	JUME	14	5250	f	1	\N	\N
17769	ESCUELA 225	15	4178	f	1	\N	\N
17770	LA CA	14	5250	f	1	\N	\N
17771	ESCUELA 228	15	4178	f	1	\N	\N
17772	LA CLEMIRA	14	5250	f	1	\N	\N
17773	LA CRUZ	14	5250	f	1	\N	\N
17774	ESCUELA 270	15	4178	f	1	\N	\N
17775	LA PRIMAVERA	14	5250	f	1	\N	\N
17776	ESCUELA 277	15	4178	f	1	\N	\N
17777	LA RESBALOSA	14	5250	f	1	\N	\N
17778	LA RINCONADA	14	5250	f	1	\N	\N
17779	ESCUELA 283	15	4178	f	1	\N	\N
17780	ESCUELA 284	15	4178	f	1	\N	\N
17781	ESCUELA 291	15	4178	f	1	\N	\N
17782	LA TOTORILLA	14	5250	f	1	\N	\N
17783	ESCUELA 3	15	4178	f	1	\N	\N
17784	LA VERDE	14	5250	f	1	\N	\N
17785	ESCUELA 308	15	4178	f	1	\N	\N
17786	LAS AGUILAS	14	5250	f	1	\N	\N
17787	LAS CHACRAS	14	5250	f	1	\N	\N
17788	ESCUELA 312	15	4178	f	1	\N	\N
17789	LAS HORQUETAS	14	5250	f	1	\N	\N
17790	LAS TALAS	14	5250	f	1	\N	\N
17791	ESCUELA 327	15	4178	f	1	\N	\N
17792	ESCUELA 329	15	4178	f	1	\N	\N
17793	LESCANO	14	5250	f	1	\N	\N
17794	LLAMA PAMPA	14	5250	f	1	\N	\N
17795	ESCUELA 330	15	4178	f	1	\N	\N
17796	LOMA COLORADA	14	5250	f	1	\N	\N
17797	ESCUELA 334	15	4178	f	1	\N	\N
17798	LOS ALGARROBOS	14	5250	f	1	\N	\N
17799	ESCUELA 335	15	4178	f	1	\N	\N
17800	LOS CHA	14	5250	f	1	\N	\N
17801	ESCUELA 56	15	4178	f	1	\N	\N
17802	LOS SUNCHOS	14	5250	f	1	\N	\N
17803	ESCUELA 76	15	4178	f	1	\N	\N
17804	MANFLOA	14	5250	f	1	\N	\N
17805	ESCUELA 86	15	4178	f	1	\N	\N
17806	MOLLE POZO	14	5250	f	1	\N	\N
17807	ESCUELA 9	15	4178	f	1	\N	\N
17808	POZO CABADO	14	5250	f	1	\N	\N
17809	POZO DEL CHA	14	5250	f	1	\N	\N
17810	POZO DEL MACHO	14	5250	f	1	\N	\N
17811	POZO ESCONDIDO	14	5250	f	1	\N	\N
17812	POZO REDONDO	14	5250	f	1	\N	\N
17813	SAN LORENZO	14	5250	f	1	\N	\N
17814	ESCUELA ALMAFUERTE	15	4178	f	1	\N	\N
17815	SAN PEDRO	14	5250	f	1	\N	\N
17816	SOLEDAD	14	5250	f	1	\N	\N
17817	ESCUELA ARENALES	15	4178	f	1	\N	\N
17818	TACO MISQUI	14	5250	f	1	\N	\N
17819	TALA YACU	14	5250	f	1	\N	\N
17820	ESCUELA CORONEL ROCA	15	4178	f	1	\N	\N
17821	TIGRE MUERTO	14	5250	f	1	\N	\N
17822	ESCUELA E DE LUCAS	15	4178	f	1	\N	\N
17823	YLUMAMPA	14	5250	f	1	\N	\N
17824	ESCUELA G DE VEGA	15	4178	f	1	\N	\N
17825	ARBOL SOLO	14	5253	f	1	\N	\N
17826	ESCUELA GUIDO SPANO	15	4178	f	1	\N	\N
17827	CA	14	5253	f	1	\N	\N
17828	ESCUELA INGENIERO BASCARY	15	4178	f	1	\N	\N
17829	CASA DE DIOS	14	5253	f	1	\N	\N
17830	COSTA VIEJA	14	5253	f	1	\N	\N
17831	ESCUELA JOSE COLOMBRES	15	4178	f	1	\N	\N
17832	EL BAJO	14	5253	f	1	\N	\N
17833	EL MOLLE	14	5253	f	1	\N	\N
17834	ESCUELA JOSE POSSE	15	4178	f	1	\N	\N
17835	EL NARANJO	14	5251	f	1	\N	\N
17836	ESCUELA JUANA MANSO	15	4178	f	1	\N	\N
17837	EL PALOMAR	14	5253	f	1	\N	\N
17838	EL VENTICINCO	14	4233	f	1	\N	\N
17839	ESCUELA N VERGARA	15	4178	f	1	\N	\N
17840	LA BELLA CRIOLLA	14	5253	f	1	\N	\N
17841	LA COLINA	14	5253	f	1	\N	\N
17842	LA PORFIA	14	5253	f	1	\N	\N
17843	LAS FLORES	14	5253	f	1	\N	\N
17844	ESCUELA R J FREYRE	15	4178	f	1	\N	\N
17845	LOS PAREDONES	14	5253	f	1	\N	\N
17846	MEDANOS	14	5253	f	1	\N	\N
17847	ESCUELA SANTIAGO GALLO	15	4178	f	1	\N	\N
17848	PAJARO BLANCO	14	5253	f	1	\N	\N
17849	PALOMAR	14	5253	f	1	\N	\N
17850	POZO DEL CHA	14	5253	f	1	\N	\N
17851	POZO VERDE	14	5253	f	1	\N	\N
17852	PUNITA NORTE	14	5253	f	1	\N	\N
17853	ESCUELA SARGENTO CABRAL	15	4178	f	1	\N	\N
17854	PUNITA SUD	14	5253	f	1	\N	\N
17855	ESCUELA W POSSE	15	4178	f	1	\N	\N
17856	SAN CARLOS	14	5253	f	1	\N	\N
17857	SAN JAVIER	14	5253	f	1	\N	\N
17858	SAN MATEO	14	5253	f	1	\N	\N
17859	ALTA GRACIA	14	4220	f	1	\N	\N
17860	ESCUELA 57	14	4220	f	1	\N	\N
17861	ESCUELA 1080	14	4220	f	1	\N	\N
17862	ESCUELA 109	14	4220	f	1	\N	\N
17863	FINCA EL CEIBO	15	4178	f	1	\N	\N
17864	POSTA SANITARIA POCITOS	14	4220	f	1	\N	\N
17865	FINCA LEILA	15	4178	f	1	\N	\N
17866	FINCA LOPEZ	15	4117	f	1	\N	\N
17867	LA COLORADA	4	5831	f	1	\N	\N
17868	FINCA SAN LUIS	15	4132	f	1	\N	\N
17869	LA CUMBRE	4	5801	f	1	\N	\N
17870	LA DORMIDA	4	5817	f	1	\N	\N
17871	LA ESQUINA	4	5801	f	1	\N	\N
17872	INGENIO ESPERANZA	15	4187	f	1	\N	\N
17873	CHA	14	2354	f	1	\N	\N
17874	INGENIO LOS RALOS	15	4182	f	1	\N	\N
17875	COLONIA LA VICTORIA	14	2354	f	1	\N	\N
17876	KILOMETRO 781	15	4184	f	1	\N	\N
17877	EL ASPIRANTE	14	2354	f	1	\N	\N
17878	KILOMETRO 784	15	4184	f	1	\N	\N
17879	KILOMETRO 794	15	4184	f	1	\N	\N
17880	EL ARENAL	15	4166	f	1	\N	\N
17881	GRAL IGNACIO H FOTHERINGHAM	18	3526	f	1	\N	\N
17882	KILOMETRO 1270	15	4178	f	1	\N	\N
17883	EL CHARABON	14	2354	f	1	\N	\N
17884	KILOMETRO 34	15	4178	f	1	\N	\N
17885	KILOMETRO 771	15	4178	f	1	\N	\N
17886	EL OSO	14	2354	f	1	\N	\N
17887	EL UCLE	14	2354	f	1	\N	\N
17888	EL INDIO	15	4142	f	1	\N	\N
17889	FORTIN LA VIUDA	14	2354	f	1	\N	\N
17890	LA CANTINA	15	4178	f	1	\N	\N
17891	EL NARANJAL	15	4142	f	1	\N	\N
17892	LA CORNELIA	15	4178	f	1	\N	\N
17893	KILOMETRO 735	14	2354	f	1	\N	\N
17894	LA BLANCA	14	2354	f	1	\N	\N
17895	LA ERCILIA	15	4178	f	1	\N	\N
17896	LA CAROLINA	14	2354	f	1	\N	\N
17897	LA CENTELLA	14	2354	f	1	\N	\N
17898	LA ESMERALDA	14	2354	f	1	\N	\N
17899	LA RECOMPENSA	14	2354	f	1	\N	\N
17900	LA ROMELIA	14	2354	f	1	\N	\N
17901	LA UNION	14	2354	f	1	\N	\N
17902	LA VICTORIA	14	2354	f	1	\N	\N
17903	EL PALCARA	15	4151	f	1	\N	\N
17904	LAS PALMAS	14	2354	f	1	\N	\N
17905	LOS ENCANTOS	14	2354	f	1	\N	\N
17906	ESCUELA	15	4142	f	1	\N	\N
17907	ESCUELA 101	15	4142	f	1	\N	\N
17908	LA GUILLERMINA	15	4178	f	1	\N	\N
17909	ESCUELA 121	15	4142	f	1	\N	\N
17910	ESCUELA 13	15	4142	f	1	\N	\N
17911	ESCUELA 135	15	4142	f	1	\N	\N
17912	ESCUELA 139	15	4142	f	1	\N	\N
17913	ESCUELA 14	15	4142	f	1	\N	\N
17914	ESCUELA 143	15	4142	f	1	\N	\N
17915	ESCUELA 144	15	4142	f	1	\N	\N
17916	LA MEDIA AGUA	15	4178	f	1	\N	\N
17917	ESCUELA 148	15	4142	f	1	\N	\N
17918	ESCUELA 165	15	4142	f	1	\N	\N
17919	MARAVILLA	14	2354	f	1	\N	\N
17920	ESCUELA 202	15	4142	f	1	\N	\N
17921	NUEVA TRINIDAD	14	2354	f	1	\N	\N
17922	ESCUELA 236	15	4142	f	1	\N	\N
17923	ESCUELA 258	15	4142	f	1	\N	\N
17924	ESCUELA 281	15	4142	f	1	\N	\N
17925	ESCUELA 285	15	4142	f	1	\N	\N
17926	ESCUELA 29	15	4142	f	1	\N	\N
17927	ESCUELA 290	15	4142	f	1	\N	\N
17928	ESCUELA 297	15	4142	f	1	\N	\N
17929	ESCUELA 315	15	4142	f	1	\N	\N
17930	ESCUELA 319	15	4142	f	1	\N	\N
17931	ESCUELA 35	15	4142	f	1	\N	\N
17932	ESCUELA 361	15	4142	f	1	\N	\N
17933	ESCUELA 53	15	4142	f	1	\N	\N
17934	SAN JOSE	14	2354	f	1	\N	\N
17935	SAN SEBASTIAN	14	2354	f	1	\N	\N
17936	LOLITA NUEVA	15	4182	f	1	\N	\N
17937	ESCUELA FRAY M ESQUIU	15	4142	f	1	\N	\N
17938	SANTA ANA	14	2354	f	1	\N	\N
17939	ESCUELA IBATIN	15	4142	f	1	\N	\N
17940	TRES POZOS	14	2354	f	1	\N	\N
17941	LOPEZ DOMINGUEZ	15	4184	f	1	\N	\N
17942	ESCUELA J CASTELLANO	15	4142	f	1	\N	\N
17943	ASPA SINCHI	14	4322	f	1	\N	\N
17944	ESCUELA M ARIZA	15	4142	f	1	\N	\N
17945	CHAGUAR PUNCU	14	4322	f	1	\N	\N
17946	LOS BULACIO	15	4111	f	1	\N	\N
17947	ESCUELA MANUEL BORDA	15	4142	f	1	\N	\N
17948	ESCUELA TAMBOR DE TACUARI	15	4142	f	1	\N	\N
17949	NUEVA INDUSTRIA	14	4322	f	1	\N	\N
17950	ESCUELA 380	15	4142	f	1	\N	\N
17951	MARIA DELICIA	14	4322	f	1	\N	\N
17952	FIN DEL MUNDO	15	4142	f	1	\N	\N
17953	SAN JAVIER	14	4322	f	1	\N	\N
17954	IBATIN	15	4142	f	1	\N	\N
17955	TRES LAGUNAS	18	3601	f	1	\N	\N
17956	SOLDADO EDMUNDO SOSA	18	3603	f	1	\N	\N
17957	RIACHO LINDO	18	3601	f	1	\N	\N
17958	POTRERO DE LOS CABALLOS	18	3526	f	1	\N	\N
17959	INGENIO SANTA LUCIA	15	4135	f	1	\N	\N
17960	LA ESPERANZA	18	3606	f	1	\N	\N
17961	SAN RAMON	14	4322	f	1	\N	\N
17962	KILOMETRO 100	18	3526	f	1	\N	\N
17963	MARTA	15	4178	f	1	\N	\N
17964	MORELLO	14	4312	f	1	\N	\N
17965	ISLA SAN JOSE SUD	15	4142	f	1	\N	\N
17966	KILOMETRO 128	18	3608	f	1	\N	\N
17967	COLONIA SAN ISIDRO	18	3526	f	1	\N	\N
17968	COLONIA CANO	18	3601	f	1	\N	\N
17969	KILOMETRO 1213	15	4172	f	1	\N	\N
17970	NARANJITO	15	4115	f	1	\N	\N
17971	KILOMETRO 1500	15	4142	f	1	\N	\N
17972	KILOMETRO 93	15	4142	f	1	\N	\N
17973	OVERO POZO	15	4178	f	1	\N	\N
17974	P G MENDEZ	15	4117	f	1	\N	\N
17975	LA HELADERA	15	4142	f	1	\N	\N
17976	LA QUINTA	15	4142	f	1	\N	\N
17977	LUIS PASTEUR	15	4178	f	1	\N	\N
17978	PEREYRA NORTE	15	4178	f	1	\N	\N
17979	LA INVERNADA	4	5801	f	1	\N	\N
17980	LAS PAMPITAS	15	4142	f	1	\N	\N
17981	ANCA	14	4321	f	1	\N	\N
17982	LAS TALITAS	15	4242	f	1	\N	\N
17983	PEREYRA SUR	15	4178	f	1	\N	\N
17984	CERRILLOS	14	4321	f	1	\N	\N
17985	EL CINCUENTA	14	4321	f	1	\N	\N
17986	LA MERCANTIL	4	5841	f	1	\N	\N
17987	HUTCU CHACRA	14	4321	f	1	\N	\N
17988	LAS LOMAS	14	4321	f	1	\N	\N
17989	PASO DEL SALADILLO	14	4321	f	1	\N	\N
17990	LA MESADA	4	5801	f	1	\N	\N
17991	SAN FERNANDO	14	4321	f	1	\N	\N
17992	TACO ISLA	14	4321	f	1	\N	\N
17993	TRONCAL	14	4321	f	1	\N	\N
17994	LA RAMONCITA	4	5813	f	1	\N	\N
17995	POTRERO DE LOS ALAMOS	15	4178	f	1	\N	\N
17996	CARBON POZO	14	4324	f	1	\N	\N
17997	LA SIERRITA	4	5813	f	1	\N	\N
17998	CAZADORES	14	4324	f	1	\N	\N
17999	COLLUJLIOJ	14	4324	f	1	\N	\N
18000	POZO ALTO	15	4111	f	1	\N	\N
18001	CORASPINO	14	4324	f	1	\N	\N
18002	LA VERONICA	4	5801	f	1	\N	\N
18003	DIASPA	14	4324	f	1	\N	\N
18004	EL BAJO	14	4324	f	1	\N	\N
18005	EL JUNCAL	14	4324	f	1	\N	\N
18006	LAGUNA CLARA	4	5813	f	1	\N	\N
18007	POZO DEL ALTO	15	4184	f	1	\N	\N
18008	GUAIPI	14	4324	f	1	\N	\N
18009	HORNILLOS	14	4324	f	1	\N	\N
18010	LA BLANCA	14	4324	f	1	\N	\N
18011	LA CRUZ	14	4324	f	1	\N	\N
18012	LAGUNA OSCURA	4	6144	f	1	\N	\N
18013	LA FALDA	14	4324	f	1	\N	\N
18014	LA OVERA	14	4324	f	1	\N	\N
18015	LAPA	14	4324	f	1	\N	\N
18016	MOLLE	14	4324	f	1	\N	\N
18017	NUEVE MISTOLES	14	4324	f	1	\N	\N
18018	LAGUNA SECA	4	5829	f	1	\N	\N
18019	POZO	14	4324	f	1	\N	\N
18020	POZO MORO	14	4324	f	1	\N	\N
18021	POZO MOSOJ	14	4324	f	1	\N	\N
18022	MONTEROS VIEJO	15	4142	f	1	\N	\N
18023	QUIMILLOJ	14	4324	f	1	\N	\N
18024	LAS ABAHACAS	4	5801	f	1	\N	\N
18025	ROSIYULLOJ	14	4324	f	1	\N	\N
18026	SAN JOSE	14	4324	f	1	\N	\N
18027	MOTHE	15	4172	f	1	\N	\N
18028	SAN PEDRO	14	4324	f	1	\N	\N
18029	TACO HUACO	14	4324	f	1	\N	\N
18030	TACO SUYO	14	4324	f	1	\N	\N
18031	QUINTEROS 1	15	4144	f	1	\N	\N
18032	TORO POZO	14	4324	f	1	\N	\N
18033	YACANO	14	4324	f	1	\N	\N
18034	LAS CALECITAS	4	5801	f	1	\N	\N
18035	YALAN	14	4324	f	1	\N	\N
18036	QUINTEROS 2	15	4144	f	1	\N	\N
18037	BUEY RODEO	14	4206	f	1	\N	\N
18038	CAMPO ALEGRE	14	4206	f	1	\N	\N
18039	RAFAELA POZO	15	4115	f	1	\N	\N
18040	CAMPO GRANDE	14	4206	f	1	\N	\N
18041	LAS CA	4	5801	f	1	\N	\N
18042	CAMPO NUEVO	14	4206	f	1	\N	\N
18043	CHA	14	4206	f	1	\N	\N
18044	CRUZ POZO	14	4206	f	1	\N	\N
18045	LAS CINCO CUADRAS	4	5841	f	1	\N	\N
18046	LAS ENSENADAS	4	5825	f	1	\N	\N
18047	EL MARNE	14	4206	f	1	\N	\N
18048	EL MOJON	14	4206	f	1	\N	\N
18049	LAS GAMAS	4	5819	f	1	\N	\N
18050	ESTABLECIMIENTO 14 DE SETIEMBR	14	4206	f	1	\N	\N
18051	RUTA NACIONAL 9	15	4178	f	1	\N	\N
18052	RUTA PROVINCIAL 302	15	4178	f	1	\N	\N
18053	PIEDRAS COLORADAS	15	4142	f	1	\N	\N
18054	LAS GUINDAS	4	5801	f	1	\N	\N
18055	RUTA PROVINCIAL 303	15	4178	f	1	\N	\N
18056	KILOMETRO 135	14	4206	f	1	\N	\N
18057	EZCURRA	14	4206	f	1	\N	\N
18058	LAS MORAS	4	5801	f	1	\N	\N
18059	RUTA PROVINCIAL 304	15	4178	f	1	\N	\N
18060	KILOMETRO 153	14	4206	f	1	\N	\N
18061	RUTA PROVINCIAL 306	15	4178	f	1	\N	\N
18062	LA ABRITA	14	4206	f	1	\N	\N
18063	LAS PE	4	5817	f	1	\N	\N
18064	LA ESPERANZA	14	4206	f	1	\N	\N
18065	RUTA PROVINCIAL 319	15	4178	f	1	\N	\N
18066	LA PORTE	14	4206	f	1	\N	\N
18067	PLAYA LARGA	15	4142	f	1	\N	\N
18068	LA SARITA	14	4206	f	1	\N	\N
18069	LAS PE	4	5819	f	1	\N	\N
18070	LAS FLORES	14	4206	f	1	\N	\N
18071	MACO	14	4206	f	1	\N	\N
18072	MAQUITO	14	4206	f	1	\N	\N
18073	MONTE RICO	14	4206	f	1	\N	\N
18074	RUTA PROVINCIAL 335	15	4178	f	1	\N	\N
18075	PUEBLO NUEVO	14	4206	f	1	\N	\N
18076	PUESTITO DE SAN ANTONIO	14	4206	f	1	\N	\N
18077	SAN AGUSTIN	14	4206	f	1	\N	\N
18078	RANCHO DE CASCADA	15	4142	f	1	\N	\N
18079	SAN ANDRES	14	4206	f	1	\N	\N
18080	LAS TAPIAS	4	5801	f	1	\N	\N
18081	SAN BENITO	14	4206	f	1	\N	\N
18082	LOS JAGUELES	4	5839	f	1	\N	\N
18083	RINCON GRANDE	15	4142	f	1	\N	\N
18084	LOS MEDANOS	4	5815	f	1	\N	\N
18085	SAN IGNACIO	14	4206	f	1	\N	\N
18086	SAN ISIDRO	14	4201	f	1	\N	\N
18087	SAN PEDRO	14	4206	f	1	\N	\N
18088	LOS TRES POZOS	4	5851	f	1	\N	\N
18089	SAN SEBASTIAN	14	4206	f	1	\N	\N
18090	SANTA ROSA	14	4206	f	1	\N	\N
18091	SANTO DOMINGO	14	4206	f	1	\N	\N
18092	TROZO POZO	14	4206	f	1	\N	\N
18093	RUTA NACIONAL 38	15	4142	f	1	\N	\N
18094	EL MISTOLAR	18	3636	f	1	\N	\N
18095	MONTE LA INVERNADA	4	5801	f	1	\N	\N
18096	UPIANITA	14	4206	f	1	\N	\N
18097	EL POTRERITO	18	3636	f	1	\N	\N
18098	VUELTA DE LA BARRANCA	14	4206	f	1	\N	\N
18099	EL TOTORAL	18	3636	f	1	\N	\N
18100	YANDA	14	4206	f	1	\N	\N
18101	LA FLORENCIA	18	3636	f	1	\N	\N
18102	PASO CABRAL	4	5817	f	1	\N	\N
18103	LA JUNTA	18	3636	f	1	\N	\N
18104	LAS CA	18	3636	f	1	\N	\N
18105	SANTA TERESA	18	3636	f	1	\N	\N
18106	SAN ANDRES	15	4111	f	1	\N	\N
18107	PASO DEL DURAZNO	4	5803	f	1	\N	\N
18108	TTE GRAL ROSENDO N FRA	18	3636	f	1	\N	\N
18109	PERMANENTES	4	5801	f	1	\N	\N
18110	PIEDRA BLANCA	4	5801	f	1	\N	\N
18111	PRETOT FREYRE	4	6140	f	1	\N	\N
18112	PUEBLO ALBERDI	4	5800	f	1	\N	\N
18113	ATHOS PAMPA	4	5194	f	1	\N	\N
18114	PUENTE LOS MOLLES	4	5809	f	1	\N	\N
18115	ALTO DEL TALA	4	5295	f	1	\N	\N
18116	PUERTA COLORADA	4	5817	f	1	\N	\N
18117	AMBOY	4	5199	f	1	\N	\N
18118	PUNTA DEL AGUA	4	5839	f	1	\N	\N
18119	RIO SECO	4	5801	f	1	\N	\N
18120	ARROYO SAN ANTONIO	4	5859	f	1	\N	\N
18121	RODEO VIEJO	4	5801	f	1	\N	\N
18122	SAN AMBROSIO	4	5848	f	1	\N	\N
18123	ARROYO SANTANA	4	5819	f	1	\N	\N
18124	SAN BARTOLOME	4	5801	f	1	\N	\N
18125	ESQUINITAS	18	3636	f	1	\N	\N
18126	SAN BERNARDO	4	5848	f	1	\N	\N
18127	ARROYO SECO	4	5196	f	1	\N	\N
18128	SAN LUCAS NORTE	4	5837	f	1	\N	\N
18129	SANTA RITA	15	4178	f	1	\N	\N
18130	SORIA	4	5829	f	1	\N	\N
18131	ARROYO TOLEDO	4	5819	f	1	\N	\N
18132	SINQUIAL	15	4178	f	1	\N	\N
18133	SUCO	4	5837	f	1	\N	\N
18134	TAMBOR DE TACUARI	15	4117	f	1	\N	\N
18135	TEGUA	4	5813	f	1	\N	\N
18136	VA RECASTE	15	4178	f	1	\N	\N
18137	ATUMI PAMPA	4	5196	f	1	\N	\N
18138	VILLA EL CHACAY	4	5801	f	1	\N	\N
18139	SAN JOSE	15	4186	f	1	\N	\N
18140	SANTO DOMINGO	15	4142	f	1	\N	\N
18141	VILLA SANTA RITA	4	5801	f	1	\N	\N
18142	BAJO DEL CARMEN	4	5189	f	1	\N	\N
18143	VILLA BRAVA	15	4142	f	1	\N	\N
18144	YONOPONGO SUD	15	4142	f	1	\N	\N
18145	YATAY	4	5841	f	1	\N	\N
18146	CALMAYO	4	5191	f	1	\N	\N
18147	ZANJON MASCIO	15	4172	f	1	\N	\N
18148	ZAVALIA	15	4142	f	1	\N	\N
18149	ZAPOLOCO	4	5839	f	1	\N	\N
18150	AGUA BLANCA	15	4132	f	1	\N	\N
18151	CAMPO SAN ANTONIO	4	5821	f	1	\N	\N
18152	BAJADA NUEVA	4	5813	f	1	\N	\N
18153	CA	4	5819	f	1	\N	\N
18154	BARRANCAS COLORADAS	15	4132	f	1	\N	\N
18155	LA CAROLINA	4	5841	f	1	\N	\N
18156	LA GILDA	4	5848	f	1	\N	\N
18157	CA	4	5199	f	1	\N	\N
18158	CA	4	5196	f	1	\N	\N
18159	CAMPO REDONDO	15	4168	f	1	\N	\N
18160	CA	4	5817	f	1	\N	\N
18161	CA	4	5859	f	1	\N	\N
18162	COLONIA ACEVEDO	15	4132	f	1	\N	\N
18163	CARAHUASI	4	5196	f	1	\N	\N
18164	COLONIA BASCARY	15	4132	f	1	\N	\N
18165	CERRO BLANCO	4	5191	f	1	\N	\N
18166	CERRO COLORADO	4	5821	f	1	\N	\N
18167	CERRO SAN LORENZO	4	5821	f	1	\N	\N
18168	COLONIA PACARA	15	4132	f	1	\N	\N
18169	CERROS ASPEROS	4	5859	f	1	\N	\N
18170	COLONIA NUEVA TRINIDAD	15	4152	f	1	\N	\N
18171	CUESTA DE LA CHILCA	15	4153	f	1	\N	\N
18172	COLONIA SANTA LUCIA	15	4132	f	1	\N	\N
18173	EL CEBIL	15	4152	f	1	\N	\N
18174	COLONIA SANTA RITA	15	4132	f	1	\N	\N
18175	ESCUELA 137	15	4152	f	1	\N	\N
18176	ESCUELA 140	15	4152	f	1	\N	\N
18177	EL MATADERO	15	4132	f	1	\N	\N
18178	ESCUELA 176	15	4152	f	1	\N	\N
18179	ESCUELA 21	15	4152	f	1	\N	\N
18180	ESCUELA 264	15	4152	f	1	\N	\N
18181	COLONIA ALEMANA	4	5196	f	1	\N	\N
18182	ESCUELA 274	15	4152	f	1	\N	\N
18183	ESCUELA 279	15	4152	f	1	\N	\N
18184	EL TROPEZON	15	4132	f	1	\N	\N
18185	ESCUELA 280	15	4152	f	1	\N	\N
18186	ESCUELA 287	15	4152	f	1	\N	\N
18187	ESCUELA 288	15	4152	f	1	\N	\N
18188	ESCUELA 289	15	4152	f	1	\N	\N
18189	ESCUELA 100	15	4132	f	1	\N	\N
18190	ESCUELA 124	15	4132	f	1	\N	\N
18191	ESCUELA 320	15	4152	f	1	\N	\N
18192	ESCUELA 64	15	4152	f	1	\N	\N
18193	ESCUELA 66	15	4152	f	1	\N	\N
18194	ESCUELA 154	15	4132	f	1	\N	\N
18195	ESCUELA 160	15	4132	f	1	\N	\N
18196	ESCUELA 67	15	4152	f	1	\N	\N
18197	COLONIA LA CALLE	4	5196	f	1	\N	\N
18198	ESCUELA 197	15	4132	f	1	\N	\N
18199	ESCUELA ALFONSINA STORNI	15	4152	f	1	\N	\N
18200	ESCUELA CARLOS PELLEGRINI	15	4152	f	1	\N	\N
18201	ESCUELA 200	15	4132	f	1	\N	\N
18202	ESCUELA DOMINGO GARCIA	15	4152	f	1	\N	\N
18203	ESCUELA 206	15	4132	f	1	\N	\N
18204	CNIA VACACIONES DE EMPLEADO	4	5857	f	1	\N	\N
18205	ESCUELA 257	15	4132	f	1	\N	\N
18206	ESCUELA LUIS GIANNEO	15	4152	f	1	\N	\N
18207	ESCUELA 261	15	4132	f	1	\N	\N
18208	ESCUELA 298	15	4132	f	1	\N	\N
18209	ESCUELA 321	15	4132	f	1	\N	\N
18210	DOS ARROYOS	4	5189	f	1	\N	\N
18211	ESCUELA 356	15	4132	f	1	\N	\N
18212	ESCUELA 373	15	4132	f	1	\N	\N
18213	ESCUELA 63	15	4132	f	1	\N	\N
18214	ESCUELA 88	15	4132	f	1	\N	\N
18215	EL CARMEN	4	5197	f	1	\N	\N
18216	ESCUELA CONGRESALES TUCUMANOS	15	4132	f	1	\N	\N
18217	EL MANANTIAL	4	5819	f	1	\N	\N
18218	ESCUELA GUILLERMINA MOREIRA	15	4132	f	1	\N	\N
18219	BAJO DE FERNANDEZ	4	5101	f	1	\N	\N
18220	ESCUELA MONTE GRANDE	15	4132	f	1	\N	\N
18221	EL PARADOR DE LA MONTA	4	5197	f	1	\N	\N
18222	ESCUELA VELEZ SARSFIELD	15	4132	f	1	\N	\N
18223	BALNEARIO GUGLIERI	4	5137	f	1	\N	\N
18224	ESQUINA NORTE	15	4132	f	1	\N	\N
18225	BUEY MUERTO	4	5135	f	1	\N	\N
18226	EL PORTEZUELO	4	5196	f	1	\N	\N
18227	CAMPO RAMALLO	4	5225	f	1	\N	\N
18228	FINCA ARAOZ	15	4168	f	1	\N	\N
18229	EL QUEBRACHO	4	5854	f	1	\N	\N
18230	EL SAUCE	4	5196	f	1	\N	\N
18231	CA	4	5135	f	1	\N	\N
18232	EL TORREON	4	5864	f	1	\N	\N
18233	CA	4	5101	f	1	\N	\N
18234	INGENIO LA FRONTERITA	15	4132	f	1	\N	\N
18235	FABRICA MILITAR	4	5189	f	1	\N	\N
18236	CA	4	5961	f	1	\N	\N
18237	CA	4	5227	f	1	\N	\N
18238	FALDA DE LOS REARTES	4	5189	f	1	\N	\N
18239	CAPILLA DE DOLORES	4	5125	f	1	\N	\N
18240	KILOMETRO 1240	15	4168	f	1	\N	\N
18241	LA CALERA	4	5819	f	1	\N	\N
18242	KILOMETRO 1244	15	4168	f	1	\N	\N
18243	LA CASCADA	4	5854	f	1	\N	\N
18244	CAPILLA LA ESPERANZA	4	5129	f	1	\N	\N
18245	CASTELLANOS	4	5135	f	1	\N	\N
18246	LA CHOZA	4	5196	f	1	\N	\N
18247	CHARCAS NORTE	4	5127	f	1	\N	\N
18248	CHALACEA	4	5229	f	1	\N	\N
18249	LA CUMBRECITA	4	5194	f	1	\N	\N
18250	COLONIA CA	4	5137	f	1	\N	\N
18251	LAS BAJADAS	4	5851	f	1	\N	\N
18252	COLONIA LA ARGENTINA	4	5137	f	1	\N	\N
18253	LAS CALERAS	4	5819	f	1	\N	\N
18254	LAS HIGUERITAS	4	5199	f	1	\N	\N
18255	COLONIA LAS CUATRO ESQUINAS	4	5135	f	1	\N	\N
18256	COLONIA SAGRADA FAMILIA	4	5125	f	1	\N	\N
18257	LAS SIERRITAS	4	5199	f	1	\N	\N
18258	COLONIA SAN IGNACIO	4	5189	f	1	\N	\N
18259	LOMA REDONDA	4	5299	f	1	\N	\N
18260	COLONIA YARETA	4	5137	f	1	\N	\N
18261	CONSTITUCION	4	5125	f	1	\N	\N
18262	CORRAL DE GOMEZ	4	5135	f	1	\N	\N
18263	COSTA DEL CASTA	4	5137	f	1	\N	\N
18264	MAYOR MARCELO T ROJAS	18	3620	f	1	\N	\N
18265	KILOMETRO 108	15	4132	f	1	\N	\N
18266	LA AGUADA	15	4111	f	1	\N	\N
18267	LA PINTA Y LA CUARENTA	15	4132	f	1	\N	\N
18268	LAS RATAS	15	4132	f	1	\N	\N
18269	LAS TRES FLORES	15	4132	f	1	\N	\N
18270	INGENIO SANTA ANA	15	4155	f	1	\N	\N
18271	KILOMETRO 1455	15	4152	f	1	\N	\N
18272	LAS TUSCAS TUSCAL	15	4155	f	1	\N	\N
18273	LOS OCHO CUARTOS	15	4152	f	1	\N	\N
18274	LAURELES NORTE	15	4132	f	1	\N	\N
18275	MORAS MINUCAS	15	4152	f	1	\N	\N
18276	POTRERO DE LAS CABRAS	15	4152	f	1	\N	\N
18277	LAURELES SUR	15	4132	f	1	\N	\N
18278	VILLA VIEJA SANTA ANA	15	4155	f	1	\N	\N
18279	LOS SIFONES	15	4132	f	1	\N	\N
18280	DESVIO CHALACEA	4	5229	f	1	\N	\N
18281	EL ALCALDE	4	5131	f	1	\N	\N
18282	EL BAGUAL	4	5137	f	1	\N	\N
18283	LOS CERROS NEGROS	4	5821	f	1	\N	\N
18284	LOS REARTES	4	5194	f	1	\N	\N
18285	EL CARRIZAL	4	5135	f	1	\N	\N
18286	LUTTI	4	5859	f	1	\N	\N
18287	MAR AZUL	4	5199	f	1	\N	\N
18288	MONSALVO	4	5851	f	1	\N	\N
18289	PASO SANDIALITO	4	5819	f	1	\N	\N
18290	PERMANENTES	4	5821	f	1	\N	\N
18291	EL CRISPIN	4	5129	f	1	\N	\N
18292	POTRERO DE LUJAN	4	5191	f	1	\N	\N
18293	PUESTO MULITA	4	5189	f	1	\N	\N
18294	EL ESPINAL	4	5133	f	1	\N	\N
18295	EL QUEBRACHO	4	5101	f	1	\N	\N
18296	RINCON DE LUNA	4	5197	f	1	\N	\N
18297	EL TOSTADO	4	5137	f	1	\N	\N
18298	ESCUELA DE ARTILLERIA	4	5101	f	1	\N	\N
18299	ESPERANZA	4	5131	f	1	\N	\N
18300	RIO DEL DURAZNO	4	5197	f	1	\N	\N
18301	RUTA NACIONAL 157	15	4132	f	1	\N	\N
18302	RUTA NACIONAL 38	15	4132	f	1	\N	\N
18303	ESPINILLO	4	5129	f	1	\N	\N
18304	RIO GRANDE AMBOY	4	5199	f	1	\N	\N
18305	RUTA PROVINCIAL 322	15	4132	f	1	\N	\N
18306	RUTA PROVINCIAL 334	15	4132	f	1	\N	\N
18307	RODEO LAS YEGUAS	4	5821	f	1	\N	\N
18308	GENERAL LAS HERAS	4	5101	f	1	\N	\N
18309	RUTA PROVINCIAL 380	15	4132	f	1	\N	\N
18310	SAN IGNACIO	4	5199	f	1	\N	\N
18311	ISLA DEL CERRO	4	5129	f	1	\N	\N
18312	ISLA LARGA	4	5129	f	1	\N	\N
18313	SAN ROQUE	4	5199	f	1	\N	\N
18314	ISLA VERDE	4	5225	f	1	\N	\N
18315	ANDRES FLORES	18	3620	f	1	\N	\N
18316	CAMPO ALEGRE	18	3630	f	1	\N	\N
18317	SANTA MONICA	4	5197	f	1	\N	\N
18318	CAMPO OSWALD	18	3608	f	1	\N	\N
18319	KILOMETRO 271	4	5139	f	1	\N	\N
18320	CAMPO REDONDO	18	3630	f	1	\N	\N
18321	KILOMETRO 294	4	5137	f	1	\N	\N
18322	COLONIA SANTA CATALINA	18	3630	f	1	\N	\N
18323	SARLACO	4	5196	f	1	\N	\N
18324	COLONIA 8 DE SEPTIEMBRE	18	3630	f	1	\N	\N
18325	KILOMETRO 316	4	5137	f	1	\N	\N
18326	SAUCE PARTIDO	15	4132	f	1	\N	\N
18327	SEGUNDA USINA	4	5857	f	1	\N	\N
18328	CNIA ABORIGEN BME DE LAS CASAS	18	3630	f	1	\N	\N
18329	COLONIA ALTO TIGRE	18	3620	f	1	\N	\N
18330	KILOMETRO 658	4	5125	f	1	\N	\N
18331	SIERRA BLANCA	4	5819	f	1	\N	\N
18332	COLONIA LOS TRES REYES	18	3630	f	1	\N	\N
18333	KILOMETRO 691	4	5125	f	1	\N	\N
18334	SIERRAS MORENAS	4	5189	f	1	\N	\N
18335	COLONIA SAN BERNARDO	18	3630	f	1	\N	\N
18336	SOCONCHO	4	5191	f	1	\N	\N
18337	COLONIA SAN PABLO	18	3630	f	1	\N	\N
18338	LA BUENA PARADA	4	5129	f	1	\N	\N
18339	COLONIA SANTORO	18	3630	f	1	\N	\N
18340	SOLAR LOS MOLINOS	4	5189	f	1	\N	\N
18341	LA CA	4	5101	f	1	\N	\N
18342	TALA CRUZ	4	5859	f	1	\N	\N
18343	LA CELINA	4	5125	f	1	\N	\N
18344	TERCERA	4	5189	f	1	\N	\N
18345	COLONIA SIETE QUEBRADOS	18	3624	f	1	\N	\N
18346	ALTO DEL PUESTO	15	4176	f	1	\N	\N
18347	TIGRE MUERTO	4	5859	f	1	\N	\N
18348	COLONIA VILLA RICA	18	3630	f	1	\N	\N
18349	LA CIENAGA	4	5133	f	1	\N	\N
18350	ALTO VERDE	15	4176	f	1	\N	\N
18351	EL COATI	18	3630	f	1	\N	\N
18352	USINA NUCLEAR EMBALSE	4	5859	f	1	\N	\N
18353	EL CORREDERO	18	3630	f	1	\N	\N
18354	AMIMPA	15	4176	f	1	\N	\N
18355	EL MIRADOR	18	3630	f	1	\N	\N
18356	LA ESTRELLA	4	5129	f	1	\N	\N
18357	VALLE DORADO	4	5864	f	1	\N	\N
18358	LA MOSTAZA	4	5137	f	1	\N	\N
18359	EL 	18	3608	f	1	\N	\N
18360	EL PERDIDO	18	3630	f	1	\N	\N
18361	VILLA AGUADA DE LOS REYES	4	5857	f	1	\N	\N
18362	ANIMAS	15	4176	f	1	\N	\N
18363	LA POSTA	4	5227	f	1	\N	\N
18364	VILLA ALPINA	4	5194	f	1	\N	\N
18365	EL QUEBRACHO	18	3630	f	1	\N	\N
18366	LA QUINTA	4	5135	f	1	\N	\N
18367	EL TACURUZAL	18	3630	f	1	\N	\N
18368	VILLA AMANCAY	4	5199	f	1	\N	\N
18369	ARBOLES VERDES	15	4176	f	1	\N	\N
18370	EL TOTORAL	18	3630	f	1	\N	\N
18371	EL YACARE	18	3630	f	1	\N	\N
18372	LAS ACACIAS	4	5129	f	1	\N	\N
18373	VILLA DEL PARQUE	4	5864	f	1	\N	\N
18374	ESPINILLO	18	3630	f	1	\N	\N
18375	BARRANQUERAS	15	4176	f	1	\N	\N
18376	LAS BANDURRIAS NORTE	4	5225	f	1	\N	\N
18377	FORTIN MEDIA LUNA	18	3634	f	1	\N	\N
18378	VILLA DEL TALA	4	5859	f	1	\N	\N
18379	BARROSA	15	4176	f	1	\N	\N
18380	GABRIELA MISTRAL	18	3626	f	1	\N	\N
18381	GENERAL MANUEL BELGRANO	18	3615	f	1	\N	\N
18382	VILLA EL TORREON	4	5199	f	1	\N	\N
18383	LAS CABRAS	4	5127	f	1	\N	\N
18384	KILOMETRO 15	18	3630	f	1	\N	\N
18385	VILLA LA COBA	4	5819	f	1	\N	\N
18386	CAJAS VIEJAS	15	4162	f	1	\N	\N
18387	KILOMETRO 1695	18	3632	f	1	\N	\N
18388	VILLA LAGO AZUL	4	5199	f	1	\N	\N
18389	CAMPO ALEGRE	15	4176	f	1	\N	\N
18390	KILOMETRO 525	18	3630	f	1	\N	\N
18391	CA	15	4176	f	1	\N	\N
18392	BALDERRAMA SUR	15	4174	f	1	\N	\N
18393	VILLA NATURALEZA	4	5864	f	1	\N	\N
18394	BUENA YERBA	15	4174	f	1	\N	\N
18395	CORONA	15	4174	f	1	\N	\N
18396	EL DURAZNO	15	4174	f	1	\N	\N
18397	CASA SANTA	15	4176	f	1	\N	\N
18398	LAS GRAMILLAS	4	5135	f	1	\N	\N
18399	EL MOLLAR	15	4174	f	1	\N	\N
18400	VILLA QUILLINZO	4	5859	f	1	\N	\N
18401	EL RODEO	15	4174	f	1	\N	\N
18402	LA SOLEDAD	18	3630	f	1	\N	\N
18403	ENTRE RIOS	15	4174	f	1	\N	\N
18404	LAS HERAS	4	5101	f	1	\N	\N
18405	LAS DELICIAS	18	3630	f	1	\N	\N
18406	ESCUELA 116	15	4172	f	1	\N	\N
18407	VILLA SAN JAVIER	4	5199	f	1	\N	\N
18408	LOS BALDES	18	3630	f	1	\N	\N
18409	ESCUELA 126	15	4172	f	1	\N	\N
18410	LOS CLAVELES	18	3630	f	1	\N	\N
18411	LAS HIGUERILLAS	4	5131	f	1	\N	\N
18412	LOS SUSPIROS	18	3630	f	1	\N	\N
18413	VILLA SIERRAS DEL LAGO	4	5857	f	1	\N	\N
18414	CHA	15	4176	f	1	\N	\N
18415	LOS TRES REYES	18	3630	f	1	\N	\N
18416	LAS HILERAS	4	5137	f	1	\N	\N
18417	ESCUELA 129	15	4172	f	1	\N	\N
18418	CHA	15	4242	f	1	\N	\N
18419	VISTA ALEGRE	4	5197	f	1	\N	\N
18420	ESCUELA 131	15	4172	f	1	\N	\N
18421	PASO NALTE	18	3630	f	1	\N	\N
18422	PAVAO	18	3630	f	1	\N	\N
18423	ESCUELA 133	15	4172	f	1	\N	\N
18424	LAS PALMITAS	4	5227	f	1	\N	\N
18425	LAS PE	4	5823	f	1	\N	\N
18426	POSTA SAN MARTIN 1	18	3628	f	1	\N	\N
18427	POSTA SAN MARTIN 2	18	3621	f	1	\N	\N
18428	LAS PIGUAS	4	5129	f	1	\N	\N
18429	LOS COCOS	4	5821	f	1	\N	\N
18430	POZO DE LOS CHANCHOS	18	3630	f	1	\N	\N
18431	LOMAS DEL TROZO	4	5137	f	1	\N	\N
18432	POZO EL LECHERON	18	3630	f	1	\N	\N
18433	LOS ALGARROBITOS	4	5225	f	1	\N	\N
18434	POZO HONDO	18	3630	f	1	\N	\N
18435	POZO LA CHINA	18	3630	f	1	\N	\N
18436	PUERTO RAMONA	18	3630	f	1	\N	\N
18437	PUESTO AGUARA	18	3630	f	1	\N	\N
18438	LOS ALVAREZ	4	5133	f	1	\N	\N
18439	REDUCCION CACIQUE COQUENA	18	3630	f	1	\N	\N
18440	RINCON 	18	3608	f	1	\N	\N
18441	MODESTO ACU	4	5823	f	1	\N	\N
18442	RIO CUE	18	3630	f	1	\N	\N
18443	LOS AVILES	4	5137	f	1	\N	\N
18444	SAN ISIDRO	18	3630	f	1	\N	\N
18445	RODEO DE LOS CABALLOS	4	5821	f	1	\N	\N
18446	SAN MARTIN 1	18	3630	f	1	\N	\N
18447	LOS CASTA	4	5137	f	1	\N	\N
18448	SAN MIGUEL	18	3630	f	1	\N	\N
18449	SAN RAMON	18	3630	f	1	\N	\N
18450	SANTA ROSA	18	3630	f	1	\N	\N
18451	VILLA EL CORCOVADO	4	5199	f	1	\N	\N
18452	LOS CERROS	4	5137	f	1	\N	\N
18453	LOS CHA	4	5133	f	1	\N	\N
18454	LOS GUINDOS	4	5127	f	1	\N	\N
18455	TATU PIRE	18	3630	f	1	\N	\N
18456	LOS MANSILLAS	4	5127	f	1	\N	\N
18457	LOS MIGUELITOS	4	5137	f	1	\N	\N
18458	LOS POZOS	4	5225	f	1	\N	\N
18459	FORTIN CABO 1RO CHAVEZ	18	3630	f	1	\N	\N
18460	CONSIMO	15	4174	f	1	\N	\N
18461	MAQUINISTA GALLINI	4	5227	f	1	\N	\N
18462	DOS POZOS	15	4176	f	1	\N	\N
18463	MIGUELITO	4	5225	f	1	\N	\N
18464	MONTE DE TORO PUJIO	4	5135	f	1	\N	\N
18465	NUEVA ANDALUCIA	4	5101	f	1	\N	\N
18466	EL BA	15	4176	f	1	\N	\N
18467	PASO DEL SAUCE	4	5101	f	1	\N	\N
18468	EL BARRANQUERO	15	4176	f	1	\N	\N
18469	PEDRO E VIVAS	4	5127	f	1	\N	\N
18470	ESCUELA 134	15	4172	f	1	\N	\N
18471	ESCUELA 15	15	4172	f	1	\N	\N
18472	EL CAMPO	15	4176	f	1	\N	\N
18473	ESCUELA 16	15	4172	f	1	\N	\N
18474	ESCUELA 162	15	4172	f	1	\N	\N
18475	EL ESPINAL	15	4137	f	1	\N	\N
18476	ESCUELA 183	15	4172	f	1	\N	\N
18477	ESCUELA 193	15	4172	f	1	\N	\N
18478	ESCUELA 198	15	4172	f	1	\N	\N
18479	ESCUELA 199	15	4172	f	1	\N	\N
18480	ESCUELA 20	15	4172	f	1	\N	\N
18481	ESCUELA 201	15	4172	f	1	\N	\N
18482	EL MISTOL	15	4176	f	1	\N	\N
18483	ESCUELA 203	15	4172	f	1	\N	\N
18484	PLAZA DE MERCEDES	4	5137	f	1	\N	\N
18485	ESCUELA 237	15	4172	f	1	\N	\N
18486	ESCUELA 241	15	4172	f	1	\N	\N
18487	EL MOJON	15	4117	f	1	\N	\N
18488	ESCUELA 266	15	4172	f	1	\N	\N
18489	ESCUELA 269	15	4172	f	1	\N	\N
18490	POZO DE LA ESQUINA	4	5133	f	1	\N	\N
18491	ESCUELA 286	15	4172	f	1	\N	\N
18492	EL NIAL	15	4176	f	1	\N	\N
18493	ESCUELA 297	15	4172	f	1	\N	\N
18494	ESCUELA 317	15	4172	f	1	\N	\N
18495	ESCUELA 322	15	4172	f	1	\N	\N
18496	ESCUELA 332	15	4172	f	1	\N	\N
18497	EL PALANCHO	15	4176	f	1	\N	\N
18498	ESCUELA 345	15	4172	f	1	\N	\N
18499	POZO DE LA LOMA	4	5125	f	1	\N	\N
18500	ESCUELA 36	15	4172	f	1	\N	\N
18501	POZO DE LOS TRONCOS	4	5137	f	1	\N	\N
18502	ESCUELA 391	15	4172	f	1	\N	\N
18503	ESCUELA 41	15	4172	f	1	\N	\N
18504	ESCUELA 43	15	4172	f	1	\N	\N
18505	POZO DEL MORO	4	5225	f	1	\N	\N
18506	ESCUELA 55	15	4172	f	1	\N	\N
18507	ESCUELA 68	15	4172	f	1	\N	\N
18508	BAJO CHICO BAJO GRANDE	4	5101	f	1	\N	\N
18509	ESCUELA 84	15	4172	f	1	\N	\N
18510	POZO LA PIEDRA	4	5135	f	1	\N	\N
18511	ESCUELA 93	15	4172	f	1	\N	\N
18512	ESCUELA 94	15	4172	f	1	\N	\N
18513	ESCUELA 95	15	4172	f	1	\N	\N
18514	EL RODEO	15	4176	f	1	\N	\N
18515	ESCUELA 97	15	4172	f	1	\N	\N
18516	PUEBLO PIANELLI	4	5131	f	1	\N	\N
18517	ESCUELA 99	15	4172	f	1	\N	\N
18518	EL SAUZAL	15	4176	f	1	\N	\N
18519	PUESTO DE AFUERA	4	5131	f	1	\N	\N
18520	ESCUELA AGUEDA DE POSSE	15	4172	f	1	\N	\N
18521	ESCUELA ARAOZ ALFARO	15	4172	f	1	\N	\N
18522	PUESTO DE FIERRO	4	5227	f	1	\N	\N
18523	ESCUELA CNEL GERONIMO HELGUERA	15	4172	f	1	\N	\N
18524	PUESTO DE PUCHETA	4	5225	f	1	\N	\N
18525	ESCUELA CORNELIO SAAVEDRA	15	4172	f	1	\N	\N
18526	ESCUELA GOMEZ	15	4172	f	1	\N	\N
18527	ESCUELA LOPEZ MA	15	4172	f	1	\N	\N
18528	EL VALLECITO	15	4176	f	1	\N	\N
18529	ESCUELA LOPEZ Y PLANES	15	4172	f	1	\N	\N
18530	PUNTA DEL AGUA	4	5129	f	1	\N	\N
18531	ESCUELA LUGONES	15	4172	f	1	\N	\N
18532	ESCUELA MATIENZO	15	4172	f	1	\N	\N
18533	ESTANCIA SURI YACO	15	4174	f	1	\N	\N
18534	QUEBRACHOS	4	5131	f	1	\N	\N
18535	EMBALSE RIO HONDO	15	4176	f	1	\N	\N
18536	FINCA PACARA	15	4111	f	1	\N	\N
18537	GRAMAJOS	15	4159	f	1	\N	\N
18538	RAMALLO	4	5225	f	1	\N	\N
18539	INGAS	15	4174	f	1	\N	\N
18540	KILOMETRO 1213	15	4172	f	1	\N	\N
18541	LA FLORIDA	15	4174	f	1	\N	\N
18542	RANGEL	4	5131	f	1	\N	\N
18543	LA LOMA	15	4174	f	1	\N	\N
18544	LA PLANTA	15	4174	f	1	\N	\N
18545	LA REINA	15	4174	f	1	\N	\N
18546	LA TUNA	15	4174	f	1	\N	\N
18547	SAN RAMON	4	5137	f	1	\N	\N
18548	LOMA GRANDE	15	4174	f	1	\N	\N
18549	ESCUELA 151	15	4176	f	1	\N	\N
18550	LOS TRES BAJOS	15	4161	f	1	\N	\N
18551	LOVAR	15	4174	f	1	\N	\N
18552	ESCUELA 158	15	4176	f	1	\N	\N
18553	SAN SALVADOR	4	5227	f	1	\N	\N
18554	MASCIO PILCO	15	4172	f	1	\N	\N
18555	ESCUELA 172	15	4176	f	1	\N	\N
18556	SOLEDAD	4	5137	f	1	\N	\N
18557	ESCUELA 178	15	4176	f	1	\N	\N
18558	ESCUELA 179	15	4176	f	1	\N	\N
18559	TALA NORTE	4	5131	f	1	\N	\N
18560	ESCUELA 180	15	4176	f	1	\N	\N
18561	ESCUELA 182	15	4176	f	1	\N	\N
18562	CASEROS ESTE	4	5123	f	1	\N	\N
18563	TALA SUD	4	5127	f	1	\N	\N
18564	ESCUELA 184	15	4176	f	1	\N	\N
18565	ESCUELA 187	15	4176	f	1	\N	\N
18566	TORDILLA NORTE	4	5135	f	1	\N	\N
18567	ESCUELA 189	15	4176	f	1	\N	\N
18568	CNIA HOGAR VELEZ SARSFIELD	4	5119	f	1	\N	\N
18569	ESCUELA 191	15	4176	f	1	\N	\N
18570	TOTORAL	4	5229	f	1	\N	\N
18571	ESCUELA 245	15	4176	f	1	\N	\N
18572	ESCUELA 302	15	4176	f	1	\N	\N
18573	ESCUELA 303	15	4176	f	1	\N	\N
18574	VILLA MAR CHIQUITA	4	5137	f	1	\N	\N
18575	ESCUELA 306	15	4176	f	1	\N	\N
18576	ESCUELA 316	15	4176	f	1	\N	\N
18577	HIGUERILLAS	4	5125	f	1	\N	\N
18578	ESCUELA 343	15	4176	f	1	\N	\N
18579	ESCUELA 346	15	4176	f	1	\N	\N
18580	ESCUELA 72	15	4176	f	1	\N	\N
18581	ESCUELA 74	15	4176	f	1	\N	\N
18582	ESCUELA 75	15	4176	f	1	\N	\N
18583	KILOMETRO 1185	15	4174	f	1	\N	\N
18584	ESCUELA 90	15	4176	f	1	\N	\N
18585	ESCUELA 92	15	4176	f	1	\N	\N
18586	ESCUELA 96	15	4176	f	1	\N	\N
18587	PAMPA MAYO	15	4172	f	1	\N	\N
18588	PLANTA COMPRESORA YPF	15	4174	f	1	\N	\N
18589	ESCUELA CAP DIEGO FCO PEREYRA	15	4176	f	1	\N	\N
18590	POLIAR	15	4174	f	1	\N	\N
18591	ESCUELA CRISTOBAL COLON	15	4176	f	1	\N	\N
18592	ESCUELA 123	15	4176	f	1	\N	\N
18593	ESQUINA	15	4176	f	1	\N	\N
18594	SAN CARLOS	15	4174	f	1	\N	\N
18595	SAN PEDRO MARTIR	15	4172	f	1	\N	\N
18596	SANTA CRUZ	15	4149	f	1	\N	\N
18597	SUELDO	15	4111	f	1	\N	\N
18598	IGUANA	15	4242	f	1	\N	\N
18599	KILOMETRO 12	15	4176	f	1	\N	\N
18600	AGUA DE ORO	4	5248	f	1	\N	\N
18601	KM 12	15	4159	f	1	\N	\N
18602	AROMITO	4	2341	f	1	\N	\N
18603	LA BRAMA	15	4176	f	1	\N	\N
18604	BAJO HONDO	4	5231	f	1	\N	\N
18605	BALBUENA	4	5248	f	1	\N	\N
18606	LA CONCEPCION	15	4176	f	1	\N	\N
18607	LA COSTA PALAMPA	15	4176	f	1	\N	\N
18608	LA ESPERANZA	15	4176	f	1	\N	\N
18609	LA ESTRELLA	15	4176	f	1	\N	\N
18610	KILOMETRO 642	18	3630	f	1	\N	\N
18611	LA LOMA	15	4176	f	1	\N	\N
18612	LA SOLEDAD	15	4176	f	1	\N	\N
18613	BA	4	5248	f	1	\N	\N
18614	PASO LA CRUZ	18	3630	f	1	\N	\N
18615	BARRETO	4	5246	f	1	\N	\N
18616	BUENA VISTA	4	5249	f	1	\N	\N
18617	CAMOATI	4	5231	f	1	\N	\N
18618	CAMPO GRANDE	4	5231	f	1	\N	\N
18619	CA	4	5248	f	1	\N	\N
18620	CA	4	5249	f	1	\N	\N
18621	EL CARMEN GUI	4	5145	f	1	\N	\N
18622	VILLA CANDELARIA NORTE	4	5249	f	1	\N	\N
18623	EL CHINGOLO	4	5145	f	1	\N	\N
18624	LAGUNA LARGA	15	4176	f	1	\N	\N
18625	EL OCHENTA	4	5123	f	1	\N	\N
18626	EST CANDELARIA NORTE	4	5235	f	1	\N	\N
18627	EL QUEBRACHAL	4	5101	f	1	\N	\N
18628	PEDANIA CANDELARIA SUD	4	5233	f	1	\N	\N
18629	POZO DE NAVAGAN	18	3630	f	1	\N	\N
18630	EMPALME BARRIO FLORES	4	5103	f	1	\N	\N
18631	CARNERO YACO	4	5246	f	1	\N	\N
18632	ABRA BAYA	15	4137	f	1	\N	\N
18633	ABRA DE LA PICAZA	15	4137	f	1	\N	\N
18634	ABRA DE YARETA	15	4137	f	1	\N	\N
18635	CASAS VEJAS	4	5246	f	1	\N	\N
18636	ABRA DEL INFIERNILLO	15	4137	f	1	\N	\N
18637	AGUA SALADA	15	4141	f	1	\N	\N
18638	AGUADA	15	4137	f	1	\N	\N
18639	CHA	4	5246	f	1	\N	\N
18640	HARAS SANTA MARTHA	4	5123	f	1	\N	\N
18641	ALTO CAZADERA	15	4137	f	1	\N	\N
18642	ALTO DE LOS REALES	15	4137	f	1	\N	\N
18643	ALTO DEL HUASCHO	15	4137	f	1	\N	\N
18644	LAS PARRITAS	15	4176	f	1	\N	\N
18645	KILOMETRO 25 LA CARBONADA	4	5123	f	1	\N	\N
18646	ALTO DEL LAMPAZO	15	4137	f	1	\N	\N
18647	CHILE CORRAL AL AGUADA	4	5246	f	1	\N	\N
18648	ALTO LOS CARDONES	15	4137	f	1	\N	\N
18649	AMPIMPA	15	4137	f	1	\N	\N
18650	ANTIGUO QUILMES	15	4137	f	1	\N	\N
18651	CHILLI CORRAL	4	5246	f	1	\N	\N
18652	BANDA	15	4137	f	1	\N	\N
18653	LAS ZANJITAS	15	4176	f	1	\N	\N
18654	CAMPO BLANCO	15	4137	f	1	\N	\N
18655	KILOMETRO 679	4	5123	f	1	\N	\N
18656	CAMPO DE LAS GALLINAS	15	4137	f	1	\N	\N
18657	CAMPO DE LOS CARDONES	15	4137	f	1	\N	\N
18658	CORRAL DEL REY	4	5249	f	1	\N	\N
18659	CAMPO DE LOS CHA	15	4137	f	1	\N	\N
18660	KILOMETRO 680 RUTA 9	4	5123	f	1	\N	\N
18661	CAMPO ZAUZAL	15	4137	f	1	\N	\N
18662	CORRAL VIEJO	4	5246	f	1	\N	\N
18663	CARAPUNCO	15	4137	f	1	\N	\N
18664	CASA DE CAMPO	15	4137	f	1	\N	\N
18665	KILOMETRO 692	4	5123	f	1	\N	\N
18666	EL ALGARROBAL	4	5249	f	1	\N	\N
18667	CASA DE PIEDRAS	15	4158	f	1	\N	\N
18668	CASA DE ZINC	15	4137	f	1	\N	\N
18669	CHILCAS	15	4119	f	1	\N	\N
18670	CIENAGUITA	15	4137	f	1	\N	\N
18671	CORRAL BLANCO	15	4137	f	1	\N	\N
18672	CORRAL GRANDE	15	4137	f	1	\N	\N
18673	EL ANTIGAL	15	4137	f	1	\N	\N
18674	EL ARBOLITO	15	4187	f	1	\N	\N
18675	EL ARQUEAL	15	4137	f	1	\N	\N
18676	EL CARMEN	15	4137	f	1	\N	\N
18677	LOS MISTOLES	15	4162	f	1	\N	\N
18678	LOS PANCHILLOS	15	4176	f	1	\N	\N
18679	LOS RUIZ	15	4176	f	1	\N	\N
18680	LOS SARACHO	15	4176	f	1	\N	\N
18681	LOS SORAIRE	15	4176	f	1	\N	\N
18682	EL BA	4	5248	f	1	\N	\N
18683	LOS SOTELO	15	4176	f	1	\N	\N
18684	LOS VAZQUEZ	15	4105	f	1	\N	\N
18685	KILOMETRO 730	4	5145	f	1	\N	\N
18686	EL CORO	4	5248	f	1	\N	\N
18687	LA ARABIA	4	5123	f	1	\N	\N
18688	EL DURAZNO	4	5249	f	1	\N	\N
18689	MOLLES	15	4242	f	1	\N	\N
18690	LA PORFIA	4	5119	f	1	\N	\N
18691	EL GABINO	4	5248	f	1	\N	\N
18692	LAS SESENTA CUADRAS	4	5119	f	1	\N	\N
18693	EL GALLEGO	4	5249	f	1	\N	\N
18694	EL GUANACO	4	5231	f	1	\N	\N
18695	PALO SECO	15	4176	f	1	\N	\N
18696	EL JORDAN	4	5248	f	1	\N	\N
18697	MARIA LASTENIA	4	5145	f	1	\N	\N
18698	EL LAUREL	4	5248	f	1	\N	\N
18699	PALOS QUEMADOS	15	4176	f	1	\N	\N
18700	EL YUCHAN	18	3630	f	1	\N	\N
18701	EL MANGRULLO	4	5249	f	1	\N	\N
18702	EL PANTANILLO	4	5246	f	1	\N	\N
18703	RECREO VICTORIA	4	5144	f	1	\N	\N
18704	PAMPA MAYO	15	4172	f	1	\N	\N
18705	EL POZO	4	5233	f	1	\N	\N
18706	PAMPA MUYO	15	4176	f	1	\N	\N
18707	EL PRADO	4	5248	f	1	\N	\N
18708	EL PUESTO	4	5249	f	1	\N	\N
18709	PAMPA ROSA	15	4176	f	1	\N	\N
18710	EL QUEBRACHO	4	5249	f	1	\N	\N
18711	PASO DE LOS NIEVAS	15	4176	f	1	\N	\N
18712	EL RODEO	4	5249	f	1	\N	\N
18713	PASO GRANDE	15	4176	f	1	\N	\N
18714	EL SILVERIO	4	5248	f	1	\N	\N
18715	POZO EL QUEBRACHO	15	4176	f	1	\N	\N
18716	EL SIMBOL	4	5249	f	1	\N	\N
18717	EL TULE	4	5249	f	1	\N	\N
18718	POZO VERDE	15	4176	f	1	\N	\N
18719	EL VISMAL	4	5233	f	1	\N	\N
18720	PUEBLO NUEVO	15	4164	f	1	\N	\N
18721	EL ZAPALLAR	4	5233	f	1	\N	\N
18722	ENCRUCIJADA	4	5231	f	1	\N	\N
18723	VILLA CORAZON DE MARIA	4	5101	f	1	\N	\N
18724	ESTANCIA PATI	4	5249	f	1	\N	\N
18725	PUESTO BELEN	15	4176	f	1	\N	\N
18726	VILLA ESQUIU	4	5101	f	1	\N	\N
18727	EUFRASIO LOZA	4	5248	f	1	\N	\N
18728	PUESTO DE GALVANES	15	4176	f	1	\N	\N
18729	VILLA MIREA	4	5123	f	1	\N	\N
18730	LA BANDA	4	5249	f	1	\N	\N
18731	PUESTO DEL MEDIO	15	4187	f	1	\N	\N
18732	LA BARRANCA	4	5248	f	1	\N	\N
18733	VILLA POSSE	4	5123	f	1	\N	\N
18734	LA CA	4	5231	f	1	\N	\N
18735	LA CHICHARRA	4	5249	f	1	\N	\N
18736	LA COSTA	4	5249	f	1	\N	\N
18737	PUESTO LOS BARRAZA	15	4176	f	1	\N	\N
18738	LA CRUZ	4	5249	f	1	\N	\N
18739	LA ESTANCIA	4	5249	f	1	\N	\N
18740	LA MAZA	4	5231	f	1	\N	\N
18741	LA OSCURIDAD	4	5255	f	1	\N	\N
18742	PUESTO LOS GALVEZ	15	4176	f	1	\N	\N
18743	LA PALMA	4	5231	f	1	\N	\N
18744	LA PENCA	4	5231	f	1	\N	\N
18745	PUESTO LOS ROBLES	15	4142	f	1	\N	\N
18746	LA PIEDRA BLANCA	4	5246	f	1	\N	\N
18747	LA PINTADA	4	5248	f	1	\N	\N
18748	LA QUINTANA	4	5249	f	1	\N	\N
18749	LA RINCONADA	4	5233	f	1	\N	\N
18750	RIO HONDITO	15	4176	f	1	\N	\N
18751	LA RINCONADA CANDELARIA	4	5249	f	1	\N	\N
18752	RUMI COCHA	15	4176	f	1	\N	\N
18753	LA SOLEDAD	4	5249	f	1	\N	\N
18754	RUTA NACIONAL 157	15	4176	f	1	\N	\N
18755	AYUDANTE PAREDES	18	3611	f	1	\N	\N
18756	CHAGADAY	18	3615	f	1	\N	\N
18757	LAS CA	4	5246	f	1	\N	\N
18758	RUTA PROVINCIAL 333	15	4176	f	1	\N	\N
18759	COLONIA 25 DE MAYO	18	3615	f	1	\N	\N
18760	RUTA PROVINCIAL 334	15	4176	f	1	\N	\N
18761	LAS CARDAS	4	5248	f	1	\N	\N
18762	COLONIA SANTA ROSA	18	3615	f	1	\N	\N
18763	EL POMBERO	18	3611	f	1	\N	\N
18764	LAS CHACRAS	4	5249	f	1	\N	\N
18765	FLORENTINO AMEGHINO	18	3611	f	1	\N	\N
18766	ISLA CARAYA	18	3611	f	1	\N	\N
18767	LAS CORTADERAS	4	5249	f	1	\N	\N
18768	MONTE CLARO	18	3611	f	1	\N	\N
18769	SAN ANDRES	15	4111	f	1	\N	\N
18770	PIGO	18	3611	f	1	\N	\N
18771	LAS FLORES	4	5249	f	1	\N	\N
18772	PUERTO SAN CARLOS	18	3615	f	1	\N	\N
18773	PUNTA PORA	18	3611	f	1	\N	\N
18774	LAS GRAMILLAS	4	5246	f	1	\N	\N
18775	RODEO TAPITI	18	3611	f	1	\N	\N
18776	ROZADITO	18	3611	f	1	\N	\N
18777	LAS MERCEDES	4	5249	f	1	\N	\N
18778	SAN ANTONIO	18	3611	f	1	\N	\N
18779	TRES LAGUNAS	18	3620	f	1	\N	\N
18780	LAS TRANCAS	4	5246	f	1	\N	\N
18781	TTE CNEL GASPAR CAMPOS	18	3615	f	1	\N	\N
18782	VILLA HERMOSA	18	3615	f	1	\N	\N
18783	LO MACHADO	4	5246	f	1	\N	\N
18784	LOS CAJONES	4	5246	f	1	\N	\N
18785	LOS CERRILLOS	4	5246	f	1	\N	\N
18786	SANTA CLARA SUD	15	4168	f	1	\N	\N
18787	EL CASIAL	15	4137	f	1	\N	\N
18788	EL CASIALITO	15	4137	f	1	\N	\N
18789	EL CHORRO	15	4124	f	1	\N	\N
18790	EL INFIERNILLO	15	4137	f	1	\N	\N
18791	EL LAMEDERO	15	4137	f	1	\N	\N
18792	EL LAMPARAZO	15	4137	f	1	\N	\N
18793	EL MOLLE	15	4137	f	1	\N	\N
18794	EL MOLLE VIEJO	15	4137	f	1	\N	\N
18795	EL PAYANAL	15	4137	f	1	\N	\N
18796	LOS COCOS	4	5246	f	1	\N	\N
18797	LOS HOYOS	4	5249	f	1	\N	\N
18798	LOS JUSTES	4	5249	f	1	\N	\N
18799	TRISTAN NARVAJA	4	5149	f	1	\N	\N
18800	LOS POCITOS	4	5249	f	1	\N	\N
18801	EL PORTEZUELO	15	4117	f	1	\N	\N
18802	EL POTRERILLO	15	4137	f	1	\N	\N
18803	EL POZO	15	4137	f	1	\N	\N
18804	EL REMATE	15	4195	f	1	\N	\N
18805	EL TORO	15	4137	f	1	\N	\N
18806	ESCUELA 213	15	4137	f	1	\N	\N
18807	ESCUELA 217	15	4137	f	1	\N	\N
18808	ESCUELA 22	15	4137	f	1	\N	\N
18809	ESCUELA 23	15	4137	f	1	\N	\N
18810	ESCUELA 28	15	4137	f	1	\N	\N
18811	ESCUELA 325	15	4137	f	1	\N	\N
18812	ESCUELA 33	15	4137	f	1	\N	\N
18813	ESCUELA 336	15	4137	f	1	\N	\N
18814	ESCUELA 337	15	4137	f	1	\N	\N
18815	ESCUELA 338	15	4137	f	1	\N	\N
18816	SESTEADERO	15	4242	f	1	\N	\N
18817	ESCUELA 340	15	4137	f	1	\N	\N
18818	ESCUELA 342	15	4137	f	1	\N	\N
18819	ESCUELA 357	15	4137	f	1	\N	\N
18820	ESCUELA 37	15	4137	f	1	\N	\N
18821	ESCUELA 371	15	4137	f	1	\N	\N
18822	ABBURRA	4	5220	f	1	\N	\N
18823	ESCUELA 374	15	4137	f	1	\N	\N
18824	ESCUELA 379	15	4137	f	1	\N	\N
18825	SUNCHO PUNTA	15	4164	f	1	\N	\N
18826	ESCUELA 38	15	4137	f	1	\N	\N
18827	ESCUELA 390	15	4137	f	1	\N	\N
18828	ESCUELA 50	15	4137	f	1	\N	\N
18829	ESCUELA CNEL IGNACIO MURGA	15	4137	f	1	\N	\N
18830	ESCUELA GOB JOSE MANUEL SILVA	15	4137	f	1	\N	\N
18831	ESCUELA MANUELA PEDRAZA	15	4137	f	1	\N	\N
18832	ESPIADERO	15	4137	f	1	\N	\N
18833	ESQUINA DEL VALLE	15	4137	f	1	\N	\N
18834	FUERTE QUEMADO	15	4137	f	1	\N	\N
18835	IGLESIAS	15	4107	f	1	\N	\N
18836	KILOMETRO 1025	15	4137	f	1	\N	\N
18837	TALA SACHA	15	4176	f	1	\N	\N
18838	KILOMETRO 1041	15	4137	f	1	\N	\N
18839	KILOMETRO 118	15	4137	f	1	\N	\N
18840	LOS POZOS	4	5249	f	1	\N	\N
18841	KILOMETRO 52	15	4137	f	1	\N	\N
18842	KILOMETRO 62	15	4137	f	1	\N	\N
18843	LA BOLSA	15	4137	f	1	\N	\N
18844	LA COMBADA	15	4137	f	1	\N	\N
18845	LOS QUEBRACHOS	4	5246	f	1	\N	\N
18846	LA FALDA	15	4103	f	1	\N	\N
18847	LA MARAVILLA	15	4137	f	1	\N	\N
18848	TOSTADO	15	4242	f	1	\N	\N
18849	BARRIO 9 DE JULIO	7	4600	f	1	\N	\N
18850	LOS TAJAMARES	4	5233	f	1	\N	\N
18851	BARRIO ALTO LA VI	7	4600	f	1	\N	\N
18852	BARRIO BAJO LA VI	7	4600	f	1	\N	\N
18853	LOS TRONCOS	4	5246	f	1	\N	\N
18854	BARRIO ALTO LA LOMA	7	4600	f	1	\N	\N
18855	PASO DEL SILVERIO	4	5246	f	1	\N	\N
18856	BARRIO PARQUE 19 DE ABRIL	7	4600	f	1	\N	\N
18857	VILLA PUJIO	15	4176	f	1	\N	\N
18858	CERROS ZAPLA	7	4612	f	1	\N	\N
18859	POCITO DEL CAMPO	4	5248	f	1	\N	\N
18860	CHA	7	4616	f	1	\N	\N
18861	BARRIO CHIJRA	7	4600	f	1	\N	\N
18862	CHUQUINA	7	4600	f	1	\N	\N
18863	CORRAL DE PIEDRAS	7	4601	f	1	\N	\N
18864	EL ALGARROBAL	7	4600	f	1	\N	\N
18865	POZO DE JUANCHO	4	5246	f	1	\N	\N
18866	YUMILLURA	15	4242	f	1	\N	\N
18867	EL AMANCAY	7	4600	f	1	\N	\N
18868	EL ARENAL	7	4601	f	1	\N	\N
18869	EL CUCHO	7	4600	f	1	\N	\N
18870	EL REMATE	7	4612	f	1	\N	\N
18871	ITUAICOCHICO	7	4601	f	1	\N	\N
18872	POZO DE LAS OLLAS	4	5249	f	1	\N	\N
18873	JUAN GALAN	7	4600	f	1	\N	\N
18874	JUAN MANUEL DE ROSAS	7	4612	f	1	\N	\N
18875	LA ALMONA	7	4600	f	1	\N	\N
18876	POZO DE LOS ARBOLES	4	5249	f	1	\N	\N
18877	LA CUESTA	7	4600	f	1	\N	\N
18878	EL PABELLON	15	4137	f	1	\N	\N
18879	EL CHURQUI	15	4158	f	1	\N	\N
18880	LAGUNAS DE YALA	7	4616	f	1	\N	\N
18881	POZO DE MOLINA	4	5249	f	1	\N	\N
18882	LAS CAPILLAS	7	4600	f	1	\N	\N
18883	LAS ESCALERAS	7	4600	f	1	\N	\N
18884	EL DIVISADERO	15	4158	f	1	\N	\N
18885	POZO DEL SIMBOL	4	5249	f	1	\N	\N
18886	LAS HIGUERILLAS	7	4600	f	1	\N	\N
18887	LEON	7	4616	f	1	\N	\N
18888	EL LAMEDERO	15	4158	f	1	\N	\N
18889	LOS ALISOS	7	4600	f	1	\N	\N
18890	LOS BLANCOS	7	4600	f	1	\N	\N
18891	MINA 9 DE OCTUBRE	7	4612	f	1	\N	\N
18892	NAZARENO	7	4600	f	1	\N	\N
18893	ESCABA DE ABAJO	15	4158	f	1	\N	\N
18894	PALPALA	7	4612	f	1	\N	\N
18895	ESCABA DE ARRIBA	15	4158	f	1	\N	\N
18896	ESCUELA 138	15	4158	f	1	\N	\N
18897	ESCUELA 190	15	4158	f	1	\N	\N
18898	ESCUELA 26	15	4158	f	1	\N	\N
18899	ESCUELA 263	15	4158	f	1	\N	\N
18900	PASTOS CHICOS	7	4641	f	1	\N	\N
18901	ESCUELA 267	15	4158	f	1	\N	\N
18902	PAYO	7	4600	f	1	\N	\N
18903	ESCUELA 307	15	4158	f	1	\N	\N
18904	PUERTA DE SALAS	7	4612	f	1	\N	\N
18905	VILLA JARDIN DE REYES	7	4600	f	1	\N	\N
18906	ESCUELA 318	15	4158	f	1	\N	\N
18907	RIO BLANCO	7	4601	f	1	\N	\N
18908	ESCUELA 328	15	4158	f	1	\N	\N
18909	ESCUELA 352	15	4158	f	1	\N	\N
18910	ESCUELA 376	15	4158	f	1	\N	\N
18911	ESCUELA 69	15	4158	f	1	\N	\N
18912	SAN PABLO DE REYES	7	4600	f	1	\N	\N
18913	TESORERO	7	4600	f	1	\N	\N
18914	ZAPLA	7	4612	f	1	\N	\N
18915	ESCUELA V GENERALA	15	4158	f	1	\N	\N
18916	FUERTE ALTO	15	4158	f	1	\N	\N
18917	AGUA DE CASTILLA	7	4640	f	1	\N	\N
18918	PUESTO DE CASTRO	4	5233	f	1	\N	\N
18919	CHULIN O INCA NUEVA	7	4640	f	1	\N	\N
18920	LA CALERA	15	4158	f	1	\N	\N
18921	COCHAGATE	7	4640	f	1	\N	\N
18922	EL POTRERO DE LA PUNA	7	4641	f	1	\N	\N
18923	LA BANDA	7	4640	f	1	\N	\N
18924	LAS TABLITAS	15	4158	f	1	\N	\N
18925	LLAMERIA	7	4644	f	1	\N	\N
18926	PUESTO DE LOS ALAMOS	4	5249	f	1	\N	\N
18927	ANGOSTURA	18	3611	f	1	\N	\N
18928	MAYILTE	7	4644	f	1	\N	\N
18929	LOS ALAMITOS	15	4158	f	1	\N	\N
18930	MOCORAITE	7	4644	f	1	\N	\N
18931	PUESTO DE LUNA	4	5233	f	1	\N	\N
18932	BARRIO SAN MARTIN	18	3610	f	1	\N	\N
18933	PUNTA DE AGUA	7	4644	f	1	\N	\N
18934	QUEBRALE	7	4640	f	1	\N	\N
18935	BARRIO SUD AMERICA	18	3610	f	1	\N	\N
18936	QUENTI TACO	7	4644	f	1	\N	\N
18937	BOCARIN	18	3611	f	1	\N	\N
18938	PUNTA DEL MONTE	4	5249	f	1	\N	\N
18939	RAMALLO	7	4640	f	1	\N	\N
18940	RUTA NACIONAL 38	15	4158	f	1	\N	\N
18941	BRIGADIER GENERAL PUEYRREDON	18	3610	f	1	\N	\N
18942	RACEDO	4	5249	f	1	\N	\N
18943	RUTA PROVINCIAL 308	15	4158	f	1	\N	\N
18944	CEIBO TRECE	18	3610	f	1	\N	\N
18945	RAYO CORTADO	4	5246	f	1	\N	\N
18946	CURTIEMBRE CUE	18	3611	f	1	\N	\N
18947	SAN BERNARDO B	15	4000	f	1	\N	\N
18948	RIO DULCE	4	5249	f	1	\N	\N
18949	SORCUYO	7	4640	f	1	\N	\N
18950	RIO PEDRO	4	5246	f	1	\N	\N
18951	TUITE	7	4644	f	1	\N	\N
18952	UCUCHACRA	15	4158	f	1	\N	\N
18953	CADILLA	7	4608	f	1	\N	\N
18954	EL MOLLAR	7	4608	f	1	\N	\N
18955	ESTANCIA LAS HORQUETAS	18	3610	f	1	\N	\N
18956	ENTRE RIOS	7	4608	f	1	\N	\N
18957	FINCA LEACH	7	4504	f	1	\N	\N
18958	ISLA APANDO	18	3611	f	1	\N	\N
18959	RIO SAN MIGUEL	4	5249	f	1	\N	\N
18960	HORNILLOS	7	4608	f	1	\N	\N
18961	IRIARTE	7	4608	f	1	\N	\N
18962	JOSE CANCIO	18	3620	f	1	\N	\N
18963	LA OLLADA	7	4603	f	1	\N	\N
18964	LOMA HERMOSA	18	3610	f	1	\N	\N
18965	RIO VIEJO	4	5249	f	1	\N	\N
18966	LA UNION	7	4608	f	1	\N	\N
18967	LUCERO CUE	18	3611	f	1	\N	\N
18968	SAN BARTOLO	4	5249	f	1	\N	\N
18969	LAGUNILLA EL CARMEN	7	4608	f	1	\N	\N
18970	PERICO SAN JUAN	7	4603	f	1	\N	\N
18971	POZO DE LAS AVISPAS	7	4608	f	1	\N	\N
18972	PARQUE NACIONAL	18	3610	f	1	\N	\N
18973	PRESIDENTE AVELLANEDA	18	3611	f	1	\N	\N
18974	SAN IGNACIO	4	5248	f	1	\N	\N
18975	SAN GABRIEL	7	4608	f	1	\N	\N
18976	PRIMAVERA	18	3610	f	1	\N	\N
18977	SAN JUANCITO	4	5249	f	1	\N	\N
18978	SAN JUANCITO	7	4608	f	1	\N	\N
18979	CAMPO DE TALAMAYO	15	4158	f	1	\N	\N
18980	PUNTA GUIA	18	3610	f	1	\N	\N
18981	SAN RAFAEL	7	4608	f	1	\N	\N
18982	SANTA RITA	7	4608	f	1	\N	\N
18983	SAN MARTIN	4	5249	f	1	\N	\N
18984	RIACHO NEGRO	18	3610	f	1	\N	\N
18985	DIQUE ESCABA	15	4158	f	1	\N	\N
18986	VENECIAS ARGENTINAS	7	4608	f	1	\N	\N
18987	VILLA ARGENTINA	7	4608	f	1	\N	\N
18988	SAN PEDRO	4	5249	f	1	\N	\N
18989	SOL DE MAYO	18	3610	f	1	\N	\N
18990	SAN RAMON	4	5249	f	1	\N	\N
18991	TTE GRAL JUAN C SANCHEZ	18	3611	f	1	\N	\N
18992	LAS HIGUERILLAS	15	4144	f	1	\N	\N
18993	VIRASOL	18	3610	f	1	\N	\N
18994	ANTUMPA	7	4632	f	1	\N	\N
18995	BALLIAZO	7	4630	f	1	\N	\N
18996	SANTA CATALINA	4	5248	f	1	\N	\N
18997	CALETE	7	4630	f	1	\N	\N
18998	CAPLA	7	4626	f	1	\N	\N
18999	CASA GRANDE	7	4634	f	1	\N	\N
19000	CASAYOCK	7	4632	f	1	\N	\N
19001	CASILLA	7	4632	f	1	\N	\N
19002	CHORRILLOS	7	4630	f	1	\N	\N
19003	SANTA ELENA	4	5246	f	1	\N	\N
19004	ESQUINAS BLANCAS	7	4634	f	1	\N	\N
19005	GALETA	7	4630	f	1	\N	\N
19006	SANTA ISABEL	4	5249	f	1	\N	\N
19007	KILOMETRO 1289	7	4630	f	1	\N	\N
19008	VILLA ALBERDI ESTACION	15	4158	f	1	\N	\N
19009	KILOMETRO 1321	7	4634	f	1	\N	\N
19010	LA CUEVA	7	4632	f	1	\N	\N
19011	MOLINOS	7	4616	f	1	\N	\N
19012	SANTANILLA	4	5248	f	1	\N	\N
19013	PISUNGO	7	4632	f	1	\N	\N
19014	QUIMAZO	7	4630	f	1	\N	\N
19015	RIO GRANDE	7	4634	f	1	\N	\N
19016	TACO POZO	4	5249	f	1	\N	\N
19017	TAJAMARES	4	5233	f	1	\N	\N
19018	BATIRUANA	15	4162	f	1	\N	\N
19019	SAN ANDRES	7	4630	f	1	\N	\N
19020	VANGUARDIA	4	5246	f	1	\N	\N
19021	AGUASACHA	4	5221	f	1	\N	\N
19022	SAN PEDRO DE IRUYA	7	4633	f	1	\N	\N
19023	YANACATO	4	5248	f	1	\N	\N
19024	BOCA DE LA QUEBRADA	15	4162	f	1	\N	\N
19025	VICU	7	4634	f	1	\N	\N
19026	ALTO DE CASTILLO	4	5145	f	1	\N	\N
19027	VOLCAN HIGUERA	7	4633	f	1	\N	\N
19028	EL PROGRESO	4	5249	f	1	\N	\N
19029	YACORAITE	7	4634	f	1	\N	\N
19030	ANIMI	4	5107	f	1	\N	\N
19031	AGUA NEGRA	7	4512	f	1	\N	\N
19032	ALGARROBAL	7	4600	f	1	\N	\N
19033	ASCOCHINGA	4	5117	f	1	\N	\N
19034	ANIMAS	7	4512	f	1	\N	\N
19035	APAREJO	7	4512	f	1	\N	\N
19036	BATEAS	7	4512	f	1	\N	\N
19037	BELLA VISTA	7	4512	f	1	\N	\N
19038	AUGUSTO VANDERSANDE	4	5145	f	1	\N	\N
19039	CAMPO BAJO	7	4512	f	1	\N	\N
19040	BARRIO LOZA	4	5111	f	1	\N	\N
19041	LA MESADA	15	4137	f	1	\N	\N
19042	LA PUNTILLA	15	4137	f	1	\N	\N
19043	LA QUESERIA	15	4137	f	1	\N	\N
19044	LA SALA	15	4137	f	1	\N	\N
19045	LA SALAMANCA	15	4137	f	1	\N	\N
19046	LA SILLA	15	4137	f	1	\N	\N
19047	LA TRANCA	15	4137	f	1	\N	\N
19048	LA VI	15	4137	f	1	\N	\N
19049	LACAVERA	15	4103	f	1	\N	\N
19050	LAMPARCITO	15	4137	f	1	\N	\N
19051	LAS BOLSAS	15	4137	f	1	\N	\N
19052	LAS MELLIZAS	15	4107	f	1	\N	\N
19053	LOMA REDONDA	15	4137	f	1	\N	\N
19054	CAMPO COLORADO	7	4512	f	1	\N	\N
19055	CANDELARIA	7	4512	f	1	\N	\N
19056	CEVILAR	7	4512	f	1	\N	\N
19057	CHA	7	4516	f	1	\N	\N
19058	CHA	7	4516	f	1	\N	\N
19059	LOS POCITOS	15	4137	f	1	\N	\N
19060	CIENAGA	7	4512	f	1	\N	\N
19061	CORTADERAS	7	4512	f	1	\N	\N
19062	MACHO HUA	15	4137	f	1	\N	\N
19063	DON JORGE	7	4512	f	1	\N	\N
19064	EL COLCOLAR	15	4162	f	1	\N	\N
19065	MESADA DE ENCIMA	15	4137	f	1	\N	\N
19066	MOLLE DE ABAJO	15	4137	f	1	\N	\N
19067	MOLLE YACO	15	4137	f	1	\N	\N
19068	DURAZNAL	7	4512	f	1	\N	\N
19069	NOGALITA	15	4137	f	1	\N	\N
19070	EL AIBAL	7	4512	f	1	\N	\N
19071	EL DURAZNITO	15	4162	f	1	\N	\N
19072	PALO GACHO	15	4137	f	1	\N	\N
19073	EL BANANAL	7	4512	f	1	\N	\N
19074	PE	15	4137	f	1	\N	\N
19075	EL CAULARIO	7	4512	f	1	\N	\N
19076	PE	15	4137	f	1	\N	\N
19077	EL MANANTIAL	7	4512	f	1	\N	\N
19078	PIEDRA BLANCA	15	4119	f	1	\N	\N
19079	EL NARANJO	7	4512	f	1	\N	\N
19080	PIEDRAS BLANCAS	15	4137	f	1	\N	\N
19081	EL RIO NEGRO	7	4504	f	1	\N	\N
19082	PORT DE LAS ANIMAS	15	4137	f	1	\N	\N
19083	EL JARDIN	15	4162	f	1	\N	\N
19084	EL SAUCE	7	4512	f	1	\N	\N
19085	PORT DE TOMAS	15	4137	f	1	\N	\N
19086	ESQUINA	7	4512	f	1	\N	\N
19087	FALDA DEL QUEBRACHAL	7	4512	f	1	\N	\N
19088	PUERTA DE JULIPAO	15	4141	f	1	\N	\N
19089	FALDA MOJON	7	4512	f	1	\N	\N
19090	PUERTO COCHUCHO	15	4105	f	1	\N	\N
19091	PUESTO DE JULIPAO	15	4141	f	1	\N	\N
19092	FALDA MONTOSA	7	4512	f	1	\N	\N
19093	PUESTO DE ALUMBRE	15	4137	f	1	\N	\N
19094	EL PILA	15	4162	f	1	\N	\N
19095	PUESTO DE ZARZO	15	4137	f	1	\N	\N
19096	FINCA AGUA SALADA	7	4516	f	1	\N	\N
19097	PUESTO DE ENCALILLO	15	4137	f	1	\N	\N
19098	FINCA AGUA TAPADA	7	4516	f	1	\N	\N
19099	PUESTO LA RAMADITA	15	4135	f	1	\N	\N
19100	BELEN	4	5220	f	1	\N	\N
19101	PUESTO VIEJO	15	4137	f	1	\N	\N
19102	FINCA LA LUCRECIA	7	4516	f	1	\N	\N
19103	REARTE	15	4137	f	1	\N	\N
19104	FINCA LA REALIDAD	7	4516	f	1	\N	\N
19105	RINCON DE LAS TACANAS	15	4178	f	1	\N	\N
19106	RINCON DE QUILMES	15	4141	f	1	\N	\N
19107	FINCA SANTA CORNELIA	7	4516	f	1	\N	\N
19108	RIO BLANCO	15	4137	f	1	\N	\N
19109	BLAS DE ROSALES	4	5125	f	1	\N	\N
19110	FLORENCIA	7	4512	f	1	\N	\N
19111	ESCUELA 125	15	4162	f	1	\N	\N
19112	GUACHAN	7	4512	f	1	\N	\N
19113	ESCUELA 159	15	4162	f	1	\N	\N
19114	HIGUERITAS	7	4512	f	1	\N	\N
19115	ESCUELA 188	15	4162	f	1	\N	\N
19116	JARAMILLO	7	4504	f	1	\N	\N
19117	ESCUELA 24	15	4162	f	1	\N	\N
19118	LA CALERA	7	4512	f	1	\N	\N
19119	ESCUELA 244	15	4162	f	1	\N	\N
19120	LA PUERTA	7	4512	f	1	\N	\N
19121	ESCUELA 25	15	4162	f	1	\N	\N
19122	CAMPAMENTO MINNETTI	4	5149	f	1	\N	\N
19123	LAGUNILLA LEDESMA	7	4608	f	1	\N	\N
19124	ESCUELA 282	15	4162	f	1	\N	\N
19125	LAPACHAL LEDESMA	7	4501	f	1	\N	\N
19126	ESCUELA 294	15	4162	f	1	\N	\N
19127	LAS HIGUERITAS	7	4512	f	1	\N	\N
19128	LAS QUINTAS	7	4512	f	1	\N	\N
19129	LECHERIA	7	4514	f	1	\N	\N
19130	LEDESMA	7	4512	f	1	\N	\N
19131	ESCUELA 355	15	4162	f	1	\N	\N
19132	LOMA DEL MEDIO	7	4512	f	1	\N	\N
19133	ESCUELA 363	15	4162	f	1	\N	\N
19134	LOS BA	7	4516	f	1	\N	\N
19135	ESCUELA 73	15	4162	f	1	\N	\N
19136	CAMPO BOURDICHON	4	5149	f	1	\N	\N
19137	LOS CATRES	7	4512	f	1	\N	\N
19138	ESCUELA 89	15	4162	f	1	\N	\N
19139	LOTE PREDILIANA	7	4512	f	1	\N	\N
19140	LOTE ZORA	7	4504	f	1	\N	\N
19141	CA	4	5131	f	1	\N	\N
19142	MAL PASO	7	4512	f	1	\N	\N
19143	MARTA	7	4512	f	1	\N	\N
19144	ESCUELA JOAQUIN V GONZALEZ	15	4162	f	1	\N	\N
19145	MOJON AZUCENA	7	4512	f	1	\N	\N
19146	CANDONGA	4	5111	f	1	\N	\N
19147	MOLULAR	7	4512	f	1	\N	\N
19148	ESCUELA MARIO BRAVO	15	4162	f	1	\N	\N
19149	NARANJITO	7	4512	f	1	\N	\N
19150	PALO A PIQUE	7	4512	f	1	\N	\N
19151	CANTERAS EL MANZANO	4	5107	f	1	\N	\N
19152	PAMPA LARGA	7	4512	f	1	\N	\N
19153	PAULETE	7	4512	f	1	\N	\N
19154	ESCUELA OLEGARIO ANDRADE	15	4162	f	1	\N	\N
19155	PAULINA	7	4512	f	1	\N	\N
19156	PIEDRA BLANCA	7	4512	f	1	\N	\N
19157	ESCUELA PEDRO MEDRANO	15	4162	f	1	\N	\N
19158	CANTERAS LA CALERA	4	5151	f	1	\N	\N
19159	CAROYA	4	5223	f	1	\N	\N
19160	HUACRA	15	4162	f	1	\N	\N
19161	POSTA GDAPARQUE NAC CALILEGUA	7	4514	f	1	\N	\N
19162	CASA BAMBA	4	5151	f	1	\N	\N
19163	POTRERO	7	4640	f	1	\N	\N
19164	POTRERO ALEGRE	7	4512	f	1	\N	\N
19165	COLONIA HOLANDESA	4	5131	f	1	\N	\N
19166	POZO CAVADO	7	4512	f	1	\N	\N
19167	HUASA PAMPA SUR	15	4162	f	1	\N	\N
19168	POZO VERDE	7	4512	f	1	\N	\N
19169	COLONIA TIROLESA	4	5101	f	1	\N	\N
19170	PREDILIANA	7	4512	f	1	\N	\N
19171	PUEBLO NUEVO	7	4512	f	1	\N	\N
19172	PUERTA VIEJA	7	4512	f	1	\N	\N
19173	RAMADA	7	4512	f	1	\N	\N
19174	RASTROJOS	7	4504	f	1	\N	\N
19175	RIO SECO	7	4512	f	1	\N	\N
19176	COLONIA VICENTE AGUERO	4	5221	f	1	\N	\N
19177	SALADILLO LEDESMA	7	4522	f	1	\N	\N
19178	SAN ANTONIO	7	4503	f	1	\N	\N
19179	SAN LORENZO	7	4514	f	1	\N	\N
19180	COLUMBO	4	5220	f	1	\N	\N
19181	SANTILLO	7	4512	f	1	\N	\N
19182	SAUZAL	7	4501	f	1	\N	\N
19183	LOS BATEONES	15	4137	f	1	\N	\N
19184	SAUZALITO	7	4512	f	1	\N	\N
19185	SEPULTURA	7	4512	f	1	\N	\N
19186	TERCER CUERPO DEL EJERCITO	4	5101	f	1	\N	\N
19187	SOCABON	7	4512	f	1	\N	\N
19188	SOLEDAD	7	4512	f	1	\N	\N
19189	TARIJITA	7	4512	f	1	\N	\N
19190	TOBA	7	4606	f	1	\N	\N
19191	TOQUILLERA	7	4512	f	1	\N	\N
19192	DOLORES NU	4	5131	f	1	\N	\N
19193	TREMENTINAL	7	4512	f	1	\N	\N
19194	TUCUMANCITO	7	4512	f	1	\N	\N
19195	YERBA BUENA LEDESMA	7	4622	f	1	\N	\N
19196	EL ALGODONAL	4	5107	f	1	\N	\N
19197	OBRAJE SAN JOSE	7	4516	f	1	\N	\N
19198	EL ESPINILLO	4	5131	f	1	\N	\N
19199	EL GATEADO	4	5101	f	1	\N	\N
19200	EL MOLINO	4	5220	f	1	\N	\N
19201	SAN JOSE DE LA RINCONADA	7	4643	f	1	\N	\N
19202	EL PASTOR	4	5151	f	1	\N	\N
19203	ANTIGUYOS	7	4643	f	1	\N	\N
19204	EL PAYADOR	4	5151	f	1	\N	\N
19205	KILOMETRO 1402	15	4162	f	1	\N	\N
19206	EL QUEBRACHITO	4	5109	f	1	\N	\N
19207	BAJO DE GOMEZ	4	5961	f	1	\N	\N
19208	KILOMETRO 1412	15	4162	f	1	\N	\N
19209	EL REYMUNDO	4	5220	f	1	\N	\N
19210	KILOMETRO 1438	15	4162	f	1	\N	\N
19211	BAJO GALINDEZ	4	5961	f	1	\N	\N
19212	KILOMETRO 19	15	4162	f	1	\N	\N
19213	EL TALAR	4	5107	f	1	\N	\N
19214	CAMPO AMBROGGIO	4	5915	f	1	\N	\N
19215	EL TOMILLO	4	5149	f	1	\N	\N
19216	CA	4	5963	f	1	\N	\N
19217	LA HUERTA	15	4162	f	1	\N	\N
19218	EL ZAINO	4	5149	f	1	\N	\N
19219	CAPILLA DEL CARMEN	4	5963	f	1	\N	\N
19220	CERRO REDONDO	7	4643	f	1	\N	\N
19221	ESPINILLO NU	4	5131	f	1	\N	\N
19222	CINCEL	7	4643	f	1	\N	\N
19223	COLONIA VIDELA	4	5865	f	1	\N	\N
19224	FARILLON	7	4643	f	1	\N	\N
19225	LA LAGUNITA	15	4137	f	1	\N	\N
19226	GRANADAS	7	4643	f	1	\N	\N
19227	COSTA ALEGRE	4	5963	f	1	\N	\N
19228	ESTACION CAROYA	4	5220	f	1	\N	\N
19229	LA VETA	7	4643	f	1	\N	\N
19230	LAGUNILLAS	7	4640	f	1	\N	\N
19231	EL CARRIZAL	4	5963	f	1	\N	\N
19232	ESTACION COLONIA TIROLESA	4	5131	f	1	\N	\N
19233	MINA AJEDREZ	7	4643	f	1	\N	\N
19234	MINIAIO	7	4643	f	1	\N	\N
19235	EL CARRILITO	4	5963	f	1	\N	\N
19236	PE	7	4632	f	1	\N	\N
19237	QUERA	7	4643	f	1	\N	\N
19238	ESTANCIA EL CARMEN	4	5131	f	1	\N	\N
19239	ESTACION CALCHIN	4	5969	f	1	\N	\N
19240	ESTANCIA LAS CA	4	5131	f	1	\N	\N
19241	ESTANCIA LOS MATORRALES	4	5987	f	1	\N	\N
19242	GENERAL ORTIZ DE OCAMPO	4	5151	f	1	\N	\N
19243	SALITRE	7	4643	f	1	\N	\N
19244	LOA DIAZ	15	4162	f	1	\N	\N
19245	TIO MAYO	7	4643	f	1	\N	\N
19246	GALPON CHICO	4	5967	f	1	\N	\N
19247	HIGUERIAS	4	5131	f	1	\N	\N
19248	ALISOS DE ARRIBA	7	4605	f	1	\N	\N
19249	ATALAYA	7	4600	f	1	\N	\N
19250	EL OLLERO	7	4605	f	1	\N	\N
19251	LA BLANCA	18	3606	f	1	\N	\N
19252	IMPIRA	4	5987	f	1	\N	\N
19253	RIO BLANCO	7	4605	f	1	\N	\N
19254	9 DE JULIO	18	3606	f	1	\N	\N
19255	INDEPENDENCIA	4	5988	f	1	\N	\N
19256	EST JUAREZ CELMAN	4	5145	f	1	\N	\N
19257	KILOMETRO 25	4	5107	f	1	\N	\N
19258	AGENTE ARGENTINO ALEGRE	18	3608	f	1	\N	\N
19259	LA ISLETA	4	5963	f	1	\N	\N
19260	BARRIO LA PROVIDENCIA	7	4500	f	1	\N	\N
19261	PONZACON	15	4162	f	1	\N	\N
19262	BALLON	18	3620	f	1	\N	\N
19263	EL ACHERAL	7	4500	f	1	\N	\N
19264	EL BA	18	3606	f	1	\N	\N
19265	ENSENADA	7	4500	f	1	\N	\N
19266	POTRERILLOS	15	4162	f	1	\N	\N
19267	ESQUINA DE QUISTO	7	4500	f	1	\N	\N
19268	LA PALMERINA	4	5913	f	1	\N	\N
19269	INGENIO LA ESPERANZA	7	4503	f	1	\N	\N
19270	MORALITO	7	4500	f	1	\N	\N
19271	LA ZARA	4	5913	f	1	\N	\N
19272	RIO GRANDE	7	4522	f	1	\N	\N
19273	CABO NORO	18	3606	f	1	\N	\N
19274	COLONIA HARDY	18	3606	f	1	\N	\N
19275	CAMPO RIGONATO	18	3606	f	1	\N	\N
19276	CASCO CUE	18	3606	f	1	\N	\N
19277	LA ZARITA	4	5913	f	1	\N	\N
19278	COLONIA 5 DE OCTUBRE	18	3606	f	1	\N	\N
19279	ABRA DEL TRIGO	7	4501	f	1	\N	\N
19280	COLONIA CORONEL DORREGO	18	3620	f	1	\N	\N
19281	PUESTO LOS ROBLES	15	4162	f	1	\N	\N
19282	LAGUNA LARGA SUD	4	5988	f	1	\N	\N
19283	AGUAS BLANCAS	7	4501	f	1	\N	\N
19284	COLONIA EL ALBA	18	3606	f	1	\N	\N
19285	ARROYO DEL MEDIO	7	4501	f	1	\N	\N
19286	BELLA VISTA	7	4501	f	1	\N	\N
19287	KILOMETRO 711	4	5125	f	1	\N	\N
19288	CACHI PUNCO	7	4501	f	1	\N	\N
19289	LAGUNILLA	4	5972	f	1	\N	\N
19290	COLONIA EL OLVIDO	18	3606	f	1	\N	\N
19291	COLONIA EL ZAPALLITO	18	3606	f	1	\N	\N
19292	QUEBRACHITO	15	4242	f	1	\N	\N
19293	KILOMETRO 745	4	5220	f	1	\N	\N
19294	COLONIA LA DISCIPLINA	18	3606	f	1	\N	\N
19295	COLONIA PALMAR GRANDE	18	3606	f	1	\N	\N
19296	COLONIA SABINA	18	3606	f	1	\N	\N
19297	RUTA NACIONAL 38	15	4162	f	1	\N	\N
19298	RUTA NACIONAL 64	15	4162	f	1	\N	\N
19299	RUTA PROVINCIAL 334	15	4162	f	1	\N	\N
19300	CMTE PRINCIPAL ISMAEL ST	18	3628	f	1	\N	\N
19301	LA COTITA	4	5220	f	1	\N	\N
19302	CORONEL JOSE I WARNES	18	3606	f	1	\N	\N
19303	COSTA SALADO	18	3606	f	1	\N	\N
19304	LA ESTANCITA	4	5111	f	1	\N	\N
19305	19 DE MARZO	18	3630	f	1	\N	\N
19306	EL ALGARROBO	18	3606	f	1	\N	\N
19307	LA QUEBRADA	4	5107	f	1	\N	\N
19308	EL GUAJHO	18	3606	f	1	\N	\N
19309	EL PALMAR	18	3606	f	1	\N	\N
19310	EL POI	18	3606	f	1	\N	\N
19311	LA REDENCION	4	5105	f	1	\N	\N
19312	SAN JOSE DE LA COCHA	15	4163	f	1	\N	\N
19313	EL QUEBRANTO	18	3606	f	1	\N	\N
19314	EL MISTOL	7	4501	f	1	\N	\N
19315	EL OLVIDO	7	4501	f	1	\N	\N
19316	EL RESGUARDO	18	3606	f	1	\N	\N
19317	EL SUNCHAL	7	4501	f	1	\N	\N
19318	LA REDUCCION	4	5105	f	1	\N	\N
19319	ESTANCIA EL CIERVO	18	3606	f	1	\N	\N
19320	ESTERO GRANDE	18	3608	f	1	\N	\N
19321	LA TUNA TINOCO	4	5131	f	1	\N	\N
19322	EL TIPAL	7	4501	f	1	\N	\N
19323	ESTERO PATI	18	3608	f	1	\N	\N
19324	GOBERNADOR OVEJERO	7	4501	f	1	\N	\N
19325	FORTIN FONTANA	18	3620	f	1	\N	\N
19326	LA OLLADA	7	4501	f	1	\N	\N
19327	TALITA POZO	15	4119	f	1	\N	\N
19328	LA QUINTA	7	4501	f	1	\N	\N
19329	GENDARME VIVIANO GARCETE	18	3606	f	1	\N	\N
19330	LA RONDA	7	4501	f	1	\N	\N
19331	LA VERTIENTE	7	4501	f	1	\N	\N
19332	TATA YACU	15	4162	f	1	\N	\N
19333	GENERAL PABLO RICCHIERI	18	3603	f	1	\N	\N
19334	LAGUNA SAN MIGUEL	7	4501	f	1	\N	\N
19335	LAGUNA TOTORILLAS	7	4501	f	1	\N	\N
19336	LA VIRGINIA	4	5220	f	1	\N	\N
19337	HIPOLITO VIEYTES	18	3603	f	1	\N	\N
19338	YANIMA	15	4158	f	1	\N	\N
19339	ISLA TOLDO	18	3606	f	1	\N	\N
19340	LAPACHAL SANTA BARBARA	7	4501	f	1	\N	\N
19341	LAS ASTILLAS	4	5220	f	1	\N	\N
19342	LOMA PELADA	7	4501	f	1	\N	\N
19343	JOSE HERNANDEZ	18	3606	f	1	\N	\N
19344	LOS MATOS	7	4501	f	1	\N	\N
19345	MILAN	7	4501	f	1	\N	\N
19346	KILOMETRO 109	18	3606	f	1	\N	\N
19347	PIE DE LA CUESTA	7	4501	f	1	\N	\N
19348	LAS CA	4	5101	f	1	\N	\N
19349	PUNTA DEL AGUA	7	4644	f	1	\N	\N
19350	KILOMETRO 193	18	3603	f	1	\N	\N
19351	SANTA RITA	7	4501	f	1	\N	\N
19352	KILOMETRO 213	18	3603	f	1	\N	\N
19353	CALAHOYO	7	4655	f	1	\N	\N
19354	KILOMETRO 224	18	3621	f	1	\N	\N
19355	CANCHUELA	7	4655	f	1	\N	\N
19356	CORRAL BLANCO	7	4655	f	1	\N	\N
19357	GUAYATAYOC	7	4653	f	1	\N	\N
19358	LA CIENAGA	7	4618	f	1	\N	\N
19359	KILOMETRO 254	18	3511	f	1	\N	\N
19360	MERCO	7	4655	f	1	\N	\N
19361	LA SIRENA	18	3606	f	1	\N	\N
19362	MINAS AZULES	7	4655	f	1	\N	\N
19363	LAGUNA MURUA	18	3608	f	1	\N	\N
19364	MIRES	7	4655	f	1	\N	\N
19365	MORRO	7	4655	f	1	\N	\N
19366	ORNILLO	7	4653	f	1	\N	\N
19367	LOMA SENES	18	3606	f	1	\N	\N
19368	PE	7	4655	f	1	\N	\N
19369	POTRERO	7	4653	f	1	\N	\N
19370	COLONIA CAMPO VILLAFA	18	3601	f	1	\N	\N
19371	NICORA	18	3620	f	1	\N	\N
19372	NUEVA ITALIA	18	3620	f	1	\N	\N
19373	SAN JUAN	7	4655	f	1	\N	\N
19374	SAN JUAN DE OROS	7	4655	f	1	\N	\N
19375	TIO MAYO	7	4653	f	1	\N	\N
19376	PALMAR CHICO	18	3606	f	1	\N	\N
19377	CAUCHARI	7	4641	f	1	\N	\N
19378	EL PORVENIR	7	4641	f	1	\N	\N
19379	PILAGA III	18	3606	f	1	\N	\N
19380	OLACAPATO	7	4643	f	1	\N	\N
19381	RINCON 	18	3606	f	1	\N	\N
19382	SALADILLO	18	3620	f	1	\N	\N
19383	KILOMETRO 1369	7	4641	f	1	\N	\N
19384	SALADO	18	3620	f	1	\N	\N
19385	OLAROZ GRANDE	7	4641	f	1	\N	\N
19386	SAN JACINTO	18	3606	f	1	\N	\N
19387	PAIRIQUE CHICO	7	4643	f	1	\N	\N
19388	PAIRIQUE GRANDE	7	4643	f	1	\N	\N
19389	VILLA MERCEDES	18	3624	f	1	\N	\N
19390	YUNCA	18	3620	f	1	\N	\N
19391	SIJES	7	4641	f	1	\N	\N
19392	ZORRILLA CUE	18	3606	f	1	\N	\N
19393	SOYSOLAYTE	7	4643	f	1	\N	\N
19394	COSTA RIO NEGRO	18	3603	f	1	\N	\N
19395	TANQUES	7	4641	f	1	\N	\N
19396	TOCOL	7	4643	f	1	\N	\N
19397	TURILARI	7	4641	f	1	\N	\N
19398	TURU TARI	7	4641	f	1	\N	\N
19399	ANGOSTO DEL PERCHEL	7	4626	f	1	\N	\N
19400	BELLA VISTA	7	4622	f	1	\N	\N
19401	CACHIHUAICO	7	4622	f	1	\N	\N
19402	CA	7	4624	f	1	\N	\N
19403	EL CALLEJON	7	4622	f	1	\N	\N
19404	LAS CHICAPENAS	7	4622	f	1	\N	\N
19405	PUESTO	7	4624	f	1	\N	\N
19406	PUNTA DEL CAMPO	7	4622	f	1	\N	\N
19407	TACTA	7	4622	f	1	\N	\N
19408	YERBA BUENA TILCARA	7	4622	f	1	\N	\N
19409	ABRA DE PIVES	7	4618	f	1	\N	\N
19410	ACHACAMAYOC	7	4618	f	1	\N	\N
19411	AGUA BENDITA	7	4618	f	1	\N	\N
19412	AGUA CHICA	7	4640	f	1	\N	\N
19413	AGUA PALOMAR	7	4618	f	1	\N	\N
19414	ALTO DE CASA	7	4618	f	1	\N	\N
19415	ALTO DE LOZANO	7	4618	f	1	\N	\N
19416	ALTO DE MOJON	7	4618	f	1	\N	\N
19417	ALTO DEL ANGOSTO	7	4618	f	1	\N	\N
19418	ALTO DEL SALADILLO	7	4522	f	1	\N	\N
19419	ALTO HUANCAR	7	4618	f	1	\N	\N
19420	ALTO MINERO	7	4618	f	1	\N	\N
19421	ALTO POTRERILLO	7	4618	f	1	\N	\N
19422	ALTO QUEMADO	7	4618	f	1	\N	\N
19423	ALTO QUIRQUINCHO	7	4618	f	1	\N	\N
19424	BOLETERIA	7	4618	f	1	\N	\N
19425	CAMPO OCULTO	7	4618	f	1	\N	\N
19426	CANCHAHUASI	7	4618	f	1	\N	\N
19427	CAPACHACRA	7	4618	f	1	\N	\N
19428	CARCEL	7	4618	f	1	\N	\N
19429	CASA NEGRA	7	4618	f	1	\N	\N
19430	CASA VIEJA	7	4618	f	1	\N	\N
19431	CHA	7	4618	f	1	\N	\N
19432	CHA	7	4618	f	1	\N	\N
19433	CHILCAR	7	4618	f	1	\N	\N
19434	CHORRILLO	7	4618	f	1	\N	\N
19435	CIENAGA GRANDE	7	4643	f	1	\N	\N
19436	COIRURO	7	4618	f	1	\N	\N
19437	CONDOR	7	4618	f	1	\N	\N
19438	CORTADERAS	7	4618	f	1	\N	\N
19439	COSTILLAR	7	4618	f	1	\N	\N
19440	CRUZ NIDO	7	4618	f	1	\N	\N
19441	EL COLORADO	7	4618	f	1	\N	\N
19442	EL MOLINO	7	4618	f	1	\N	\N
19443	EL MORRO	7	4618	f	1	\N	\N
19444	ENCRUCIJADA	7	4618	f	1	\N	\N
19445	ESQUINA DE HUANCAR	7	4618	f	1	\N	\N
19446	ESQUINA GRANDE	7	4618	f	1	\N	\N
19447	ESTANCIA GRANDE	7	4618	f	1	\N	\N
19448	HIGUERITAS	7	4618	f	1	\N	\N
19449	HUANCAR	7	4618	f	1	\N	\N
19450	INCA HUASI	7	4618	f	1	\N	\N
19451	LA PUERTA	7	4618	f	1	\N	\N
19452	LAGUNAS	7	4618	f	1	\N	\N
19453	LINDERO	7	4618	f	1	\N	\N
19454	LIPAN	7	4618	f	1	\N	\N
19455	LOMA LARGA	7	4618	f	1	\N	\N
19456	MINAS DE BORATO	7	4618	f	1	\N	\N
19457	MOLLI PUNCO	7	4618	f	1	\N	\N
19458	MORENO CHICO	7	4618	f	1	\N	\N
19459	MORRITO	7	4618	f	1	\N	\N
19460	PIEDRA CHOTA	7	4618	f	1	\N	\N
19461	PIEDRAS AMONTONADAS	7	4618	f	1	\N	\N
19462	PIEDRAS BLANCAS	7	4618	f	1	\N	\N
19463	PORVENIR	7	4618	f	1	\N	\N
19464	POSTA DE HORNILLOS	7	4622	f	1	\N	\N
19465	POZO BRAVO	7	4618	f	1	\N	\N
19466	POZO COLORADO	7	4618	f	1	\N	\N
19467	PUEBLO PLA	7	4618	f	1	\N	\N
19468	PUERTA DE COLORADOS	7	4618	f	1	\N	\N
19469	PUERTA PATACAL	7	4618	f	1	\N	\N
19470	PUNTA CANAL	7	4618	f	1	\N	\N
19471	PUNTAS DE COLORADOS	7	4618	f	1	\N	\N
19472	QUISQUINE	7	4618	f	1	\N	\N
19473	RECEPTORIA	7	4618	f	1	\N	\N
19474	RIVERITO	7	4618	f	1	\N	\N
19475	SALA	7	4618	f	1	\N	\N
19476	SAN JAVIER	7	4618	f	1	\N	\N
19477	SANTA ROSA TUMBAYA	7	4618	f	1	\N	\N
19478	SUSUYACO	7	4618	f	1	\N	\N
19479	TALA GRUSA	7	4618	f	1	\N	\N
19480	TOTORITO	7	4618	f	1	\N	\N
19481	TRIUNVIRATO	7	4618	f	1	\N	\N
19482	TUMBAYA GRANDE	7	4618	f	1	\N	\N
19483	ANTIGUO	7	4631	f	1	\N	\N
19484	CHILCAR	7	4631	f	1	\N	\N
19485	CORTADERAS	7	4631	f	1	\N	\N
19486	FUNDICIONES	7	4513	f	1	\N	\N
19487	GOBERNADOR TELLO	7	4513	f	1	\N	\N
19488	PISCUNO	7	4651	f	1	\N	\N
19489	POTRERILLO	7	4631	f	1	\N	\N
19490	PUERTO TOLAVA	7	4513	f	1	\N	\N
19491	RAMADA	7	4631	f	1	\N	\N
19492	SANTA CLARA	7	4513	f	1	\N	\N
19493	SANTA ROSA VALLE GRANDE	7	4618	f	1	\N	\N
19494	SOLEDAD	7	4631	f	1	\N	\N
19495	TABLON	7	4631	f	1	\N	\N
19496	TORO MUERTO	7	4631	f	1	\N	\N
19497	TRANCAS	7	4631	f	1	\N	\N
19498	VIZACACHAL	7	4631	f	1	\N	\N
19499	CAJAS	7	4651	f	1	\N	\N
19500	CERRILLOS	7	4653	f	1	\N	\N
19501	CONDOR	7	4630	f	1	\N	\N
19502	CORRAL BLANCO	7	4655	f	1	\N	\N
19503	CORRALITO	7	4650	f	1	\N	\N
19504	KILOMETRO 1397	7	4644	f	1	\N	\N
19505	LA INTERMEDIA	7	4650	f	1	\N	\N
19506	MINA SOL DE MAYO	7	4644	f	1	\N	\N
19507	MULLI PUNCO	7	4650	f	1	\N	\N
19508	RODEO	7	4651	f	1	\N	\N
19509	SAN SIMON	18	3606	f	1	\N	\N
19510	SAN CARLITOS	15	4137	f	1	\N	\N
19511	SAN FRANCISCO	15	4137	f	1	\N	\N
19512	TORO YACO	15	4137	f	1	\N	\N
19513	YACO	15	4122	f	1	\N	\N
19514	LOS CHA	4	5125	f	1	\N	\N
19515	LOS PANTANILLOS	4	5125	f	1	\N	\N
19516	MONTE REDONDO	4	5963	f	1	\N	\N
19517	ORATORIO DE PERALTA	4	5125	f	1	\N	\N
19518	LAS CHACRAS RUTA 111 KILOMETRO	4	5101	f	1	\N	\N
19519	PALO NEGRO	4	5961	f	1	\N	\N
19520	EL ALAMBRADO	18	3636	f	1	\N	\N
19521	EL DESMONTE	18	3636	f	1	\N	\N
19522	EL ROSADO	18	3636	f	1	\N	\N
19523	MEDIA LUNA	18	3636	f	1	\N	\N
19524	MISTOL MARCADO	18	3636	f	1	\N	\N
19525	PASO DE VELEZ	4	5972	f	1	\N	\N
19526	PALMAR LARGO	18	3636	f	1	\N	\N
19527	ANGOSTURA	15	4124	f	1	\N	\N
19528	PALMARCITO	18	3636	f	1	\N	\N
19529	BAJO DE RACO	15	4103	f	1	\N	\N
19530	EL CADILLAL	15	4103	f	1	\N	\N
19531	PLAZA MINETTI	4	5967	f	1	\N	\N
19532	POZO DE LOS CHANCHOS	18	3636	f	1	\N	\N
19533	EL PELADO	15	4103	f	1	\N	\N
19534	SAN ISIDRO	18	3636	f	1	\N	\N
19535	ESCUELA 107	15	4101	f	1	\N	\N
19536	PLAZA RODRIGUEZ	4	5987	f	1	\N	\N
19537	ESCUELA 163	15	4101	f	1	\N	\N
19538	ESCUELA 164	15	4101	f	1	\N	\N
19539	POZO DE LAS YEGUAS	4	5125	f	1	\N	\N
19540	ESCUELA 210	15	4101	f	1	\N	\N
19541	LAS CUSENADAS	4	5109	f	1	\N	\N
19542	ESCUELA 215	15	4101	f	1	\N	\N
19543	ESCUELA 218	15	4101	f	1	\N	\N
19544	RINCON	4	5961	f	1	\N	\N
19545	ESCUELA 219	15	4101	f	1	\N	\N
19546	ESCUELA 256	15	4101	f	1	\N	\N
19547	ESCUELA 299	15	4101	f	1	\N	\N
19548	LAS ENCADENADAS	4	5109	f	1	\N	\N
19549	ESCUELA 300 LA PICADA	15	4101	f	1	\N	\N
19550	ESCUELA 350	15	4101	f	1	\N	\N
19551	ESCUELA 393	15	4101	f	1	\N	\N
19552	RINCON CASA GRANDE	4	5162	f	1	\N	\N
19553	ESCUELA 48	15	4101	f	1	\N	\N
19554	ESCUELA 59	15	4101	f	1	\N	\N
19555	SAN JERONIMO	4	5963	f	1	\N	\N
19556	ESCUELA 70	15	4101	f	1	\N	\N
19557	LAS VERTIENTES DE LA GRANJA	4	5107	f	1	\N	\N
19558	ESCUELA CAPITAN GASPAR DE MEDI	15	4101	f	1	\N	\N
19559	ESCUELA EE UU	15	4101	f	1	\N	\N
19560	SAN JOSE	4	5961	f	1	\N	\N
19561	LOS CALLEJONES	4	5220	f	1	\N	\N
19562	ESCUELA FORTUNATA GARCIA	15	4101	f	1	\N	\N
19563	ESCUELA MIGUEL AZCUENAGA	15	4101	f	1	\N	\N
19564	SAN RAFAEL	4	5960	f	1	\N	\N
19565	ESCUELA MIGUEL CERVANTES	15	4101	f	1	\N	\N
19566	LOS CHA	4	5220	f	1	\N	\N
19567	ESCUELA RAMON CARRILLO	15	4101	f	1	\N	\N
19568	TRES POZOS	4	5972	f	1	\N	\N
19569	ESCUELA 255	15	4101	f	1	\N	\N
19570	LOS CIGARRALES	4	5107	f	1	\N	\N
19571	VILLA MU	15	4000	f	1	\N	\N
19572	GRAL ANSELMO ROJO	15	4103	f	1	\N	\N
19573	KILOMETRO 925	15	4103	f	1	\N	\N
19574	LA BANDA	15	4124	f	1	\N	\N
19575	LOS POCITOS	4	5145	f	1	\N	\N
19576	LA HOYADA	15	4105	f	1	\N	\N
19577	LA MANGA	15	4103	f	1	\N	\N
19578	LA RAMADA	15	4103	f	1	\N	\N
19579	LA SALA	15	4119	f	1	\N	\N
19580	LAGUNA GRANDE	15	4103	f	1	\N	\N
19581	LOS QUEBRACHITOS	4	5221	f	1	\N	\N
19582	LAS CA	15	4103	f	1	\N	\N
19583	LOS VAZQUEZ	4	5125	f	1	\N	\N
19584	MEDIA LUNA	4	5125	f	1	\N	\N
19585	MULA MUERTA	4	5221	f	1	\N	\N
19586	NINTES	4	5220	f	1	\N	\N
19587		4	5111	f	1	\N	\N
19588	NU	4	5131	f	1	\N	\N
19589	OJO DE AGUA	4	5220	f	1	\N	\N
19590	PAJAS BLANCAS	4	5111	f	1	\N	\N
19591	PASO CASTELLANOS	4	5145	f	1	\N	\N
19592	POZO DEL TIGRE	4	5145	f	1	\N	\N
19593	PUESTO DE LA OVEJA	4	5131	f	1	\N	\N
19594	RIO CHICO	4	5221	f	1	\N	\N
19595	RUTA 111 KILOMETRO 14	4	5101	f	1	\N	\N
19596	RUTA 19 KILOMETRO 317	4	5125	f	1	\N	\N
19597	SAN CRISTOBAL	4	5107	f	1	\N	\N
19598	ALGARROBAL	4	5885	f	1	\N	\N
19599	ALTAUTINA	4	5871	f	1	\N	\N
19600	ALTO GRANDE	4	5893	f	1	\N	\N
19601	AMBUL	4	5299	f	1	\N	\N
19602	SAN ISIDRO	4	5220	f	1	\N	\N
19603	ARROYO	4	5297	f	1	\N	\N
19604	SAN PABLO	4	5220	f	1	\N	\N
19605	ARROYO LA HIGUERA	4	5889	f	1	\N	\N
19606	SANTA ELENA	4	5131	f	1	\N	\N
19607	ARROYO LOS PATOS	4	5889	f	1	\N	\N
19608	SANTA TERESA	4	5221	f	1	\N	\N
19609	BAJO EL MOLINO	4	5887	f	1	\N	\N
19610	LOS ZARAGOZA	15	4103	f	1	\N	\N
19611	SANTO TOMAS	4	5220	f	1	\N	\N
19612	LUZ Y FUERZA	15	4103	f	1	\N	\N
19613	BALDE DE LA MORA	4	5871	f	1	\N	\N
19614	PORTEZUELO	15	4117	f	1	\N	\N
19615	TEJEDA	4	5125	f	1	\N	\N
19616	PUESTO CIENAGA AMARILLA	15	4103	f	1	\N	\N
19617	BALDE LINDO	4	5871	f	1	\N	\N
19618	BA	4	5871	f	1	\N	\N
19619	TINOCO	4	5131	f	1	\N	\N
19620	SANTA LUCIA	15	4135	f	1	\N	\N
19621	BUENA VISTA	4	5297	f	1	\N	\N
19622	SAUCE YACO	15	4162	f	1	\N	\N
19623	TRONCO POZO	4	5223	f	1	\N	\N
19624	CA	4	5297	f	1	\N	\N
19625	VALLE VERDE	4	5115	f	1	\N	\N
19626	CA	4	5891	f	1	\N	\N
19627	VILLA DEL LAGO	4	5152	f	1	\N	\N
19628	CA	4	5889	f	1	\N	\N
19629	CARRIZAL	4	5299	f	1	\N	\N
19630	VILLA DIAZ	4	5109	f	1	\N	\N
19631	CASA DE PIEDRA	4	5891	f	1	\N	\N
19632	VILLA LEONOR	4	5109	f	1	\N	\N
19633	VILLA LOS ALTOS	4	5111	f	1	\N	\N
19634	MONASTERIO	15	4103	f	1	\N	\N
19635	VILLA MARIA	4	5220	f	1	\N	\N
19636	CERRO NEGRO	4	5297	f	1	\N	\N
19637	VILLA SAN MIGUEL	4	5111	f	1	\N	\N
19638	CHUA	4	5871	f	1	\N	\N
19639	CIENAGA DE ALLENDE	4	5891	f	1	\N	\N
19640	VILLA TORTOSA	4	5109	f	1	\N	\N
19641	ABRA RICA	15	4178	f	1	\N	\N
19642	LOS DOS RIOS	4	5220	f	1	\N	\N
19643	COMECHINGONES	4	5153	f	1	\N	\N
19644	LOS DURAZNOS	4	5220	f	1	\N	\N
19645	CONCEPCION	4	5871	f	1	\N	\N
19646	AGUA AZUL	15	4115	f	1	\N	\N
19647	CONDOR HUASI	4	5871	f	1	\N	\N
19648	VALLE DEL SOL	4	5107	f	1	\N	\N
19649	DOS RIOS	4	5297	f	1	\N	\N
19650	VILLA LAS MERCEDES	4	5107	f	1	\N	\N
19651	AGUA DULCE	15	4168	f	1	\N	\N
19652	CALERA CENTRAL	4	5151	f	1	\N	\N
19653	EL ALGADOBAL	4	5885	f	1	\N	\N
19654	EL ALTO	4	5887	f	1	\N	\N
19655	AGUA SALADA	15	4168	f	1	\N	\N
19656	EL BAJO	4	5889	f	1	\N	\N
19657	EL BORDO	4	5871	f	1	\N	\N
19658	EL CORTE	4	5889	f	1	\N	\N
19659	EL MIRADOR	4	5891	f	1	\N	\N
19660	EL PANTANILLO	4	5885	f	1	\N	\N
19661	ANEGADOS	15	4168	f	1	\N	\N
19662	PIEDRA BLANCA	4	5285	f	1	\N	\N
19663	EL PASO DE LA PAMPA	4	5871	f	1	\N	\N
19664	ARAOZ	15	4178	f	1	\N	\N
19665	EL PERCHEL	4	5885	f	1	\N	\N
19666	EL SAUZAL	4	5887	f	1	\N	\N
19667	EL TAJAMAR	4	5885	f	1	\N	\N
19668	HUCLE	4	5887	f	1	\N	\N
19669	ISLA VERDE	4	5893	f	1	\N	\N
19670	JUAN BAUTISTA ALBERDI	4	5891	f	1	\N	\N
19671	BILCA POZO	15	4111	f	1	\N	\N
19672	LA AGUADITA	4	5887	f	1	\N	\N
19673	LA COCHA	4	5893	f	1	\N	\N
19674	BUENA VISTA OESTE	15	4168	f	1	\N	\N
19675	ABRA EL CANDADO	15	4124	f	1	\N	\N
19676	AGUA EL SIMBO	15	4124	f	1	\N	\N
19677	AGUADA DE JORGE	15	4124	f	1	\N	\N
19678	ALIZAL	15	4122	f	1	\N	\N
19679	ALTO DE LA ANGOSTURA	15	4124	f	1	\N	\N
19680	LA COMPASION	4	5871	f	1	\N	\N
19681	ALTO DE LOS GIMENEZ	15	4124	f	1	\N	\N
19682	CACHI HUASI	15	4113	f	1	\N	\N
19683	ALTO LA TOTORA	15	4124	f	1	\N	\N
19684	ALURRALDE	15	4122	f	1	\N	\N
19685	ANTA	15	4434	f	1	\N	\N
19686	ARAGON	15	4122	f	1	\N	\N
19687	CACHI YACO	15	4178	f	1	\N	\N
19688	BOBA YACU	15	4124	f	1	\N	\N
19689	LA CONCEPCION	4	5870	f	1	\N	\N
19690	CACHI YACO	15	4124	f	1	\N	\N
19691	CAMPO REDONDO	15	4124	f	1	\N	\N
19692	CAPILLA	15	4124	f	1	\N	\N
19693	CASAS VIEJAS	15	4124	f	1	\N	\N
19694	LA CORTADERA	4	5871	f	1	\N	\N
19695	CERVALITO	15	4124	f	1	\N	\N
19696	CRIOLLAS	15	4122	f	1	\N	\N
19697	CACHI YACO APEADERO FCGB	15	4113	f	1	\N	\N
19698	LA COSTA	4	5885	f	1	\N	\N
19699	EL ALPIZAR	15	4124	f	1	\N	\N
19700	EL ARENAL	15	4124	f	1	\N	\N
19701	EL ASERRADERO	15	4117	f	1	\N	\N
19702	EL BOYERO	15	4124	f	1	\N	\N
19703	LA GUARDIA	4	5891	f	1	\N	\N
19704	EL BRETE	15	4126	f	1	\N	\N
19705	EL CADILLAL	15	4124	f	1	\N	\N
19706	EL JUNQUILLAR	15	4124	f	1	\N	\N
19707	EL MILAGRO	15	4124	f	1	\N	\N
19708	LA LINEA	4	5871	f	1	\N	\N
19709	EL MOLINO	15	4124	f	1	\N	\N
19710	EL MOLLAR	15	4124	f	1	\N	\N
19711	LA MAJADA	4	5887	f	1	\N	\N
19712	EL PELADO	15	4124	f	1	\N	\N
19713	CACHIYACO	15	4168	f	1	\N	\N
19714	EL PELADO DE PARANILLO	15	4124	f	1	\N	\N
19715	EL PORVENIR	15	4124	f	1	\N	\N
19716	LA QUEBRADA	4	5297	f	1	\N	\N
19717	CAMAS AMONTONADAS	15	4115	f	1	\N	\N
19718	LA QUINTA	4	5887	f	1	\N	\N
19719	CAMPANA	15	4111	f	1	\N	\N
19720	CAMPO AZUL	15	4115	f	1	\N	\N
19721	LA TRAMPA	4	5871	f	1	\N	\N
19722	CAMPO EL LUISITO	15	4178	f	1	\N	\N
19723	LAS CALLES	4	5885	f	1	\N	\N
19724	LAS CEBOLLAS	4	5885	f	1	\N	\N
19725	CAMPO EL MOLLAR	15	4178	f	1	\N	\N
19726	LAS CONANITAS	4	5885	f	1	\N	\N
19727	CA	15	4178	f	1	\N	\N
19728	CA	15	4124	f	1	\N	\N
19729	LAS ENSENADAS	4	5153	f	1	\N	\N
19730	CANDELILLAL	15	4111	f	1	\N	\N
19731	LAS PALMITAS	4	5889	f	1	\N	\N
19732	CARANCHO POZO	15	4168	f	1	\N	\N
19733	LAS RABONAS	4	5885	f	1	\N	\N
19734	CEVILARCITO	15	4111	f	1	\N	\N
19735	LAS TOSCAS	4	5871	f	1	\N	\N
19736	LOS ALGARROBOS	4	5887	f	1	\N	\N
19737	CHA	15	4168	f	1	\N	\N
19738	CHA	15	4168	f	1	\N	\N
19739	LOS CALLEJONES	4	5871	f	1	\N	\N
19740	CHA	15	4168	f	1	\N	\N
19741	LOS HUESOS	4	5153	f	1	\N	\N
19742	LOS MOLLES	4	5887	f	1	\N	\N
19743	MESILLAS	4	5153	f	1	\N	\N
19744	MINA ARAUJO	4	5297	f	1	\N	\N
19745	CHILCAL	15	4111	f	1	\N	\N
19746	MONTE REDONDO	4	5889	f	1	\N	\N
19747	MUSSI	4	5299	f	1	\N	\N
19748	NIDO DEL AGUILA	4	5889	f	1	\N	\N
19749	NI	4	5889	f	1	\N	\N
19750	COLONIA SOBRECASA	15	4168	f	1	\N	\N
19751	OJO DE AGUA	4	5887	f	1	\N	\N
19752	PACHANGO	4	5893	f	1	\N	\N
19753	AGUA DE CRESPIN	4	5285	f	1	\N	\N
19754	PAMPA DE ACHALA	4	5153	f	1	\N	\N
19755	ALTO DE LOS QUEBRACHOS	4	5281	f	1	\N	\N
19756	BAJO LINDO	4	5270	f	1	\N	\N
19757	BA	4	5285	f	1	\N	\N
19758	EL AGUILAR	15	4168	f	1	\N	\N
19759	BARRIALITOS	4	5284	f	1	\N	\N
19760	PANAHOLMA	4	5893	f	1	\N	\N
19761	EL ATACAT	15	4168	f	1	\N	\N
19762	PASO LAS TROPAS	4	5887	f	1	\N	\N
19763	BELLA VISTA	4	5284	f	1	\N	\N
19764	EL BAGUAL	15	4178	f	1	\N	\N
19765	CACHIYULLO	4	5284	f	1	\N	\N
19766	POZO DE LA PAMPA	4	5871	f	1	\N	\N
19767	PUERTA DE LA QUEBRADA	4	5297	f	1	\N	\N
19768	CA	4	5280	f	1	\N	\N
19769	PUESTO GUZMAN	4	5153	f	1	\N	\N
19770	CANTERAS QUILPO	4	5281	f	1	\N	\N
19771	QUEBRACHO SOLO	4	5871	f	1	\N	\N
19772	EL CASTORAL	15	4168	f	1	\N	\N
19773	CANTERAS IGUAZU	4	5285	f	1	\N	\N
19774	QUEBRADA DEL HORNO	4	5889	f	1	\N	\N
19775	EL CEIBAL	15	4168	f	1	\N	\N
19776	CANDELARIA	4	5287	f	1	\N	\N
19777	RIO ARRIBA	4	5887	f	1	\N	\N
19778	CARRIZAL	4	5285	f	1	\N	\N
19779	SAN LORENZO	4	5893	f	1	\N	\N
19780	SAN RAFAEL	4	5871	f	1	\N	\N
19781	CASAS VIEJAS	4	5285	f	1	\N	\N
19782	CHACRAS	4	5284	f	1	\N	\N
19783	SAN SEBASTIAN	4	5889	f	1	\N	\N
19784	SAN VICENTE	4	5871	f	1	\N	\N
19785	CHACRAS DEL POTRERO	4	5284	f	1	\N	\N
19786	SANTA RITA	4	5893	f	1	\N	\N
19787	CHARACATO	4	5287	f	1	\N	\N
19788	SANTO DOMINGO	4	5871	f	1	\N	\N
19789	DESAGUADERO	4	5284	f	1	\N	\N
19790	TARUCA PAMPA	4	5299	f	1	\N	\N
19791	TASMA	4	5893	f	1	\N	\N
19792	EL BARRIAL	4	5285	f	1	\N	\N
19793	EL CALLEJON	4	5172	f	1	\N	\N
19794	VILLA ANGELICA	4	5885	f	1	\N	\N
19795	EL CARACOL	4	5284	f	1	\N	\N
19796	VILLA CLODOMIRA	4	5885	f	1	\N	\N
19797	EL FRANCES	4	5282	f	1	\N	\N
19798	VILLA RAFAEL BENEGAS	4	5885	f	1	\N	\N
19799	EL GUAICO	4	5285	f	1	\N	\N
19800	ARCOYO	4	5297	f	1	\N	\N
19801	ESCUELA 1	15	4168	f	1	\N	\N
19802	EL PUESTO	4	5284	f	1	\N	\N
19803	PIEDRA BLANCA	4	5887	f	1	\N	\N
19804	ESCUELA 102	15	4168	f	1	\N	\N
19805	ESCUELA 103	15	4168	f	1	\N	\N
19806	ESCUELA 104	15	4168	f	1	\N	\N
19807	EL QUICHO	4	5270	f	1	\N	\N
19808	SANTA MARIA	4	5889	f	1	\N	\N
19809	ESCUELA 105	15	4168	f	1	\N	\N
19810	ESCUELA 11	15	4168	f	1	\N	\N
19811	ESCUELA 114	15	4168	f	1	\N	\N
19812	EL RINCON	4	5282	f	1	\N	\N
19813	ESCUELA 122	15	4168	f	1	\N	\N
19814	EL SIMBOLAR	4	5281	f	1	\N	\N
19815	EL VALLECITO	4	5172	f	1	\N	\N
19816	ESCUELA 132	15	4168	f	1	\N	\N
19817	ESCUELA 145	15	4168	f	1	\N	\N
19818	ESQUINA DEL ALAMBRE	4	5281	f	1	\N	\N
19819	ESCUELA 146	15	4168	f	1	\N	\N
19820	ESCUELA 147	15	4168	f	1	\N	\N
19821	ESCUELA 153	15	4168	f	1	\N	\N
19822	ESCUELA 156	15	4168	f	1	\N	\N
19823	ESTACION SOTO	4	5284	f	1	\N	\N
19824	ESCUELA 157	15	4168	f	1	\N	\N
19825	ESCUELA 174	15	4168	f	1	\N	\N
19826	ESCUELA 175	15	4168	f	1	\N	\N
19827	GUANACO MUERTO	4	5281	f	1	\N	\N
19828	ESCUELA 185	15	4168	f	1	\N	\N
19829	ESCUELA 192	15	4168	f	1	\N	\N
19830	HUASCHA	4	5218	f	1	\N	\N
19831	ESCUELA 194	15	4168	f	1	\N	\N
19832	ESCUELA 195	15	4168	f	1	\N	\N
19833	ESCUELA 1 JUNTA	15	4168	f	1	\N	\N
19834	IGLESIA VIEJA	4	5270	f	1	\N	\N
19835	ESCUELA 207	15	4168	f	1	\N	\N
19836	ESCUELA 209	15	4168	f	1	\N	\N
19837	KILOMETRO 505	4	5280	f	1	\N	\N
19838	ESCUELA 224	15	4168	f	1	\N	\N
19839	EL POTRERO	15	4124	f	1	\N	\N
19840	ESCUELA 226	15	4168	f	1	\N	\N
19841	EL POZO	15	4124	f	1	\N	\N
19842	EL PUESTITO	15	4124	f	1	\N	\N
19843	ESCUELA 227	15	4168	f	1	\N	\N
19844	EL SUNCAL	15	4124	f	1	\N	\N
19845	KILOMETRO 541	4	5284	f	1	\N	\N
19846	EL TALAR	15	4124	f	1	\N	\N
19847	ESCUELA 229	15	4168	f	1	\N	\N
19848	EL ZAUZAL	15	4124	f	1	\N	\N
19849	ESCUELA 231	15	4168	f	1	\N	\N
19850	ESCUELA 128	15	4124	f	1	\N	\N
19851	ESCUELA 232	15	4168	f	1	\N	\N
19852	LA ABRA	4	5281	f	1	\N	\N
19853	ESCUELA 170	15	4124	f	1	\N	\N
19854	ESCUELA 235	15	4168	f	1	\N	\N
19855	ESCUELA 171	15	4124	f	1	\N	\N
19856	ESCUELA 204	15	4124	f	1	\N	\N
19857	ESCUELA 238	15	4168	f	1	\N	\N
19858	ESCUELA 214	15	4124	f	1	\N	\N
19859	ESCUELA 221	15	4124	f	1	\N	\N
19860	ESCUELA 25 DE MAYO	15	4168	f	1	\N	\N
19861	LA AGUADA	4	5285	f	1	\N	\N
19862	ESCUELA 233	15	4124	f	1	\N	\N
19863	ESCUELA 27	15	4168	f	1	\N	\N
19864	ESCUELA 265	15	4124	f	1	\N	\N
19865	ESCUELA 272	15	4168	f	1	\N	\N
19866	ESCUELA 309	15	4124	f	1	\N	\N
19867	LA BATEA	4	5270	f	1	\N	\N
19868	ESCUELA 273	15	4168	f	1	\N	\N
19869	ESCUELA 293	15	4168	f	1	\N	\N
19870	ESCUELA 31	15	4124	f	1	\N	\N
19871	ESCUELA 341	15	4124	f	1	\N	\N
19872	ESCUELA 323	15	4168	f	1	\N	\N
19873	LA CARBONERA	4	5280	f	1	\N	\N
19874	ESCUELA 349	15	4124	f	1	\N	\N
19875	ESCUELA 354	15	4168	f	1	\N	\N
19876	ESCUELA 356	15	4124	f	1	\N	\N
19877	ESCUELA 364	15	4168	f	1	\N	\N
19878	ESCUELA 362	15	4124	f	1	\N	\N
19879	ESCUELA 385	15	4124	f	1	\N	\N
19880	LA FLORIDA	4	5281	f	1	\N	\N
19881	ESCUELA 370	15	4168	f	1	\N	\N
19882	ESCUELA 389	15	4124	f	1	\N	\N
19883	ESCUELA 392	15	4124	f	1	\N	\N
19884	ESCUELA 52	15	4168	f	1	\N	\N
19885	ESCUELA 42	15	4124	f	1	\N	\N
19886	ESCUELA 77	15	4168	f	1	\N	\N
19887	ESCUELA 44	15	4124	f	1	\N	\N
19888	LA FRONDA	4	5282	f	1	\N	\N
19889	ESCUELA 45	15	4124	f	1	\N	\N
19890	ESCUELA 78	15	4168	f	1	\N	\N
19891	ESCUELA 47	15	4124	f	1	\N	\N
19892	ESCUELA 79	15	4168	f	1	\N	\N
19893	ESCUELA GDOR LOPEZ	15	4124	f	1	\N	\N
19894	LA GRAMILLA	4	5282	f	1	\N	\N
19895	ESCUELA HERNAN MIRAVAL	15	4124	f	1	\N	\N
19896	ESCUELA 80	15	4168	f	1	\N	\N
19897	ESCUELA 81	15	4168	f	1	\N	\N
19898	ESCUELA J J THAMES	15	4124	f	1	\N	\N
19899	ESCUELA 82	15	4168	f	1	\N	\N
19900	LA LILIA	4	5281	f	1	\N	\N
19901	ESCUELA JUAN JOSE PASO	15	4124	f	1	\N	\N
19902	ESCUELA 216	15	4124	f	1	\N	\N
19903	ESCUELA ALEJANDRO HEREDIA	15	4168	f	1	\N	\N
19904	ESCUELA ANGEL PADILLA	15	4168	f	1	\N	\N
19905	ESTANQUE	15	4124	f	1	\N	\N
19906	LA MESILLA	4	5285	f	1	\N	\N
19907	HUALINCHAY	15	4124	f	1	\N	\N
19908	ESCUELA BATALLA DE TUCUMAN	15	4168	f	1	\N	\N
19909	HUASAMAYO	15	4122	f	1	\N	\N
19910	HUASAMAYO SUD	15	4122	f	1	\N	\N
19911	INDIA MUERTA	15	4124	f	1	\N	\N
19912	ESCUELA CACIQUE MANAMICO	15	4168	f	1	\N	\N
19913	KILOMETRO 1340	15	4124	f	1	\N	\N
19914	LA PRIMAVERA	4	5139	f	1	\N	\N
19915	KILOMETRO 847	15	4124	f	1	\N	\N
19916	LA AGUADA	15	4124	f	1	\N	\N
19917	LA CIENAGA	15	4101	f	1	\N	\N
19918	ESCUELA ESTANISLAO ZEBALLOS	15	4168	f	1	\N	\N
19919	LA PUERTA	4	5281	f	1	\N	\N
19920	LA COLONIA	15	4115	f	1	\N	\N
19921	LA CUEVA	15	4126	f	1	\N	\N
19922	LA ESPERANZA	15	4151	f	1	\N	\N
19923	LA ESQUINA	15	4124	f	1	\N	\N
19924	LA LAGUNA	15	4124	f	1	\N	\N
19925	LAS BOTIJAS	15	4124	f	1	\N	\N
19926	LAS BURRAS	15	4124	f	1	\N	\N
19927	LAS CA	15	4124	f	1	\N	\N
19928	LAS JUNTAS	15	4122	f	1	\N	\N
19929	LAS PIRCAS	15	4124	f	1	\N	\N
19930	LOS ANGELES	15	4178	f	1	\N	\N
19931	LOS BORDOS	15	4124	f	1	\N	\N
19932	ESCUELA GOBERNADOR MIGUEL NOGU	15	4168	f	1	\N	\N
19933	LA TOMA	4	5280	f	1	\N	\N
19934	ESCUELA GRANILLO	15	4168	f	1	\N	\N
19935	ESCUELA IGNACIO BAS	15	4168	f	1	\N	\N
19936	ESCUELA LA ASUNCION	15	4168	f	1	\N	\N
19937	ESCUELA M DE PUEYRREDON	15	4168	f	1	\N	\N
19938	ESCUELA P DE MENDOZA	15	4168	f	1	\N	\N
19939	LA VIRGINIA	4	5281	f	1	\N	\N
19940	ESCUELA PEDRO ECHEVERRY	15	4168	f	1	\N	\N
19941	ESCUELA R ROJAS	15	4168	f	1	\N	\N
19942	LAS ALERAS	4	5270	f	1	\N	\N
19943	LAS CA	4	5284	f	1	\N	\N
19944	LAS LOMAS	4	5284	f	1	\N	\N
19945	LAS PIEDRITAS	4	5281	f	1	\N	\N
19946	LAS PLAYAS	4	5285	f	1	\N	\N
19947	ESQUINA	15	4111	f	1	\N	\N
19948	LAS TAPIAS	4	5281	f	1	\N	\N
19949	ESTABLECIMIENTO LAS COLONIAS	15	4115	f	1	\N	\N
19950	LAS TINAJERAS	4	5284	f	1	\N	\N
19951	LAS TOTORITAS	4	5285	f	1	\N	\N
19952	LOS ALGARROBITOS	4	5281	f	1	\N	\N
19953	ACHIRAS	4	5875	f	1	\N	\N
19954	ESTACION DE ZOOTECNIA B	15	4000	f	1	\N	\N
19955	ALTO DE LAS MULAS	4	5875	f	1	\N	\N
19956	LOS CHA	4	5281	f	1	\N	\N
19957	ESTANCIA LA PRINCESA	15	4168	f	1	\N	\N
19958	ALTO RESBALOSO	4	5885	f	1	\N	\N
19959	LOS ESLABONES	4	5270	f	1	\N	\N
19960	FINCA TINTA	15	4168	f	1	\N	\N
19961	FINCA LOS LLANOS	15	4168	f	1	\N	\N
19962	ARBOLES BLANCOS	4	5873	f	1	\N	\N
19963	BANDA DE VARELA	4	5875	f	1	\N	\N
19964	BARRIO LA FERIA	4	5870	f	1	\N	\N
19965	BOCA DEL RIO	4	5885	f	1	\N	\N
19966	CA	4	5873	f	1	\N	\N
19967	CAPILLA DE ROMERO	4	5873	f	1	\N	\N
19968	CARTABEROL	4	5871	f	1	\N	\N
19969	CHAQUINCHUNA	4	5870	f	1	\N	\N
19970	CHUCHIRAS	4	5875	f	1	\N	\N
19971	COLONIA MONTES NEGROS	4	5875	f	1	\N	\N
19972	COME TIERRA	4	5875	f	1	\N	\N
19973	CONLARA	4	5873	f	1	\N	\N
19974	CORRALITO SAN JAVIER	4	5879	f	1	\N	\N
19975	DIQUE LA VI	4	5885	f	1	\N	\N
19976	EL ALTO	4	5885	f	1	\N	\N
19977	EL BALDECITO	4	5870	f	1	\N	\N
19978	KILOMETRO 1231	15	4168	f	1	\N	\N
19979	EL CERRO	4	5875	f	1	\N	\N
19980	LOS HORMIGUEROS	4	5281	f	1	\N	\N
19981	EL MANANTIAL	4	5873	f	1	\N	\N
19982	EL PUEBLITO	4	5875	f	1	\N	\N
19983	LOS MISTOLES	4	5281	f	1	\N	\N
19984	GUANACO BOLEADO	4	5875	f	1	\N	\N
19985	LOS PANTALLES	4	5284	f	1	\N	\N
19986	HORNILLOS	4	5885	f	1	\N	\N
19987	LOS PIQUILLINES	4	5201	f	1	\N	\N
19988	HUASTA	4	5875	f	1	\N	\N
19989	LOS SAUCES	4	5282	f	1	\N	\N
19990	LA CA	4	5870	f	1	\N	\N
19991	LA FUENTE	4	5879	f	1	\N	\N
19992	LOS VALDES	4	5270	f	1	\N	\N
19993	LA POBLACION	4	5875	f	1	\N	\N
19994	LA SIENA	4	5875	f	1	\N	\N
19995	MAJADA DE SANTIAGO	4	5287	f	1	\N	\N
19996	LA TRAVESIA	4	5875	f	1	\N	\N
19997	MANDALA	4	5284	f	1	\N	\N
19998	LA VENTANA	4	5870	f	1	\N	\N
19999	LAS CA	4	5870	f	1	\N	\N
20000	MEDIA NARANJA	4	5281	f	1	\N	\N
20001	LAS ENCRUCIJADAS	4	5871	f	1	\N	\N
20002	LAS PALOMAS	4	5870	f	1	\N	\N
20003	MESA DE MARIANO	4	5285	f	1	\N	\N
20004	NEGRO HUASI	4	5280	f	1	\N	\N
20005	LAS TRES PIEDRAS	4	5879	f	1	\N	\N
20006	LOMA BOLA	4	5879	f	1	\N	\N
20007	LOMITAS	4	5875	f	1	\N	\N
20008	LOS CHA	4	5873	f	1	\N	\N
20009	LOS CHA	4	5873	f	1	\N	\N
20010	LOS MANGUITOS	4	5873	f	1	\N	\N
20011	LOS MOLLES	4	5885	f	1	\N	\N
20012	LOS POZOS	4	5870	f	1	\N	\N
20013	MANGUITAS	4	5873	f	1	\N	\N
20014	NICHO	4	5870	f	1	\N	\N
20015	POZO DEL MOLLE	4	5873	f	1	\N	\N
20016	QUEBRADA DE LOS POZOS	4	5885	f	1	\N	\N
20017	RIO DE JAIME	4	5875	f	1	\N	\N
20018	RIO HONDO	4	5875	f	1	\N	\N
20019	RODEO DE PIEDRA	4	5875	f	1	\N	\N
20020	SAGRADA FAMILIA	4	5875	f	1	\N	\N
20021	SALTO	4	5873	f	1	\N	\N
20022	LOS PUESTOS	15	4124	f	1	\N	\N
20023	SAN ANTONIO	4	5870	f	1	\N	\N
20024	MIMILLO	15	4124	f	1	\N	\N
20025	MOLLE YACO	15	4124	f	1	\N	\N
20026	SAN ISIDRO	4	5875	f	1	\N	\N
20027	SAN JAVIER	4	5875	f	1	\N	\N
20028		15	4122	f	1	\N	\N
20029	PANTANILLO	15	4124	f	1	\N	\N
20030	PORTEZUELO	15	4124	f	1	\N	\N
20031	POSTA VIEJA	15	4122	f	1	\N	\N
20032	POTRERO GRANDE	15	4168	f	1	\N	\N
20033	POTRO YACO	15	4122	f	1	\N	\N
20034	CHANCANI	4	5871	f	1	\N	\N
20035	POZO SUNCHO	15	4124	f	1	\N	\N
20036	PRADERA ALEGRE	15	4124	f	1	\N	\N
20037	PUESTO VARELA	15	4124	f	1	\N	\N
20038	REARTE	15	4124	f	1	\N	\N
20039	RODEO	15	4122	f	1	\N	\N
20040	SAN MIGUEL SAN VICENTE	4	5871	f	1	\N	\N
20041	SAN NICOLAS	4	5871	f	1	\N	\N
20042	SAN CARLOS	15	4124	f	1	\N	\N
20043	SANTA RITA	15	4124	f	1	\N	\N
20044	TACANAS	15	4124	f	1	\N	\N
20045	TACO LLANO	15	4124	f	1	\N	\N
20046	SAN ROQUE	4	5870	f	1	\N	\N
20047	TACO PUNCO	15	4124	f	1	\N	\N
20048	TACO YACO	15	4124	f	1	\N	\N
20049	TIPA MAYO	15	4124	f	1	\N	\N
20050	TABANILLO	4	5870	f	1	\N	\N
20051	TIPAS	15	4105	f	1	\N	\N
20052	TRANCAS	15	4124	f	1	\N	\N
20053	VESUBIO	15	4122	f	1	\N	\N
20054	TILQUICHO	4	5873	f	1	\N	\N
20055	VILLA GLORIA	15	4124	f	1	\N	\N
20056	VILLA RITA	15	4124	f	1	\N	\N
20057	VILLA VIEJA	15	4124	f	1	\N	\N
20058	ZAPATA	4	5873	f	1	\N	\N
20059	CORRAL DE CABALLOS	4	5870	f	1	\N	\N
20060	DIEZ RIOS	4	5875	f	1	\N	\N
20061	POZO DEL CHA	4	5873	f	1	\N	\N
20062	NUEVA ESPERANZA	4	5280	f	1	\N	\N
20063	ORO GRUESO	4	5287	f	1	\N	\N
20064	PALO CORTADO	4	5280	f	1	\N	\N
20065	PALO LABRADO	4	5281	f	1	\N	\N
20066	PALO PARADO	4	5281	f	1	\N	\N
20067	PALO QUEMADO	4	5284	f	1	\N	\N
20068	PALOMA POZO	4	5284	f	1	\N	\N
20069	PASO DE MONTOYA	4	5284	f	1	\N	\N
20070	PICHANAS	4	5284	f	1	\N	\N
20071	PIEDRAS AMONTONADAS	4	5284	f	1	\N	\N
20072	PIEDRAS ANCHAS	4	5284	f	1	\N	\N
20073	POZO DEL SIMBOL	4	5281	f	1	\N	\N
20074	PUESTO DEL GALLO	4	5281	f	1	\N	\N
20075	QUILMES	4	5270	f	1	\N	\N
20076	YARAMI	15	4124	f	1	\N	\N
20077	RAMBLON	4	5284	f	1	\N	\N
20078	YUCHACO	15	4124	f	1	\N	\N
20079	REPRESA DE MORALES	4	5285	f	1	\N	\N
20080	RIO DE LA POBLACION	4	5280	f	1	\N	\N
20081	RIO SECO	4	5284	f	1	\N	\N
20082	SAN ANTONIO	4	5281	f	1	\N	\N
20083	SAN ISIDRO	4	5281	f	1	\N	\N
20084	SAN JOSE	4	5281	f	1	\N	\N
20085	SANTA ANA	4	5284	f	1	\N	\N
20086	SENDAS GRANDES	4	5284	f	1	\N	\N
20087	SIMBOLAR	4	5281	f	1	\N	\N
20088	TABAQUILLO	4	5281	f	1	\N	\N
20089	TALA DEL RIO SECO	4	5284	f	1	\N	\N
20090	TRES ARBOLES	4	5285	f	1	\N	\N
20091	VILLA LOS LEONES	4	5281	f	1	\N	\N
20092	ESCUELA	15	4105	f	1	\N	\N
20093	ESCUELA 113	15	4105	f	1	\N	\N
20094	ESCUELA 311	15	4105	f	1	\N	\N
20095	BARRIAL	4	5281	f	1	\N	\N
20096	ESCUELA ANTONIO MEDINA	15	4105	f	1	\N	\N
20097	ESCUELA GRANADEROS DE SAN MART	15	4105	f	1	\N	\N
20098	LAS ABRAS	4	5270	f	1	\N	\N
20099	ESCUELA OTILDE DE TORO	15	4105	f	1	\N	\N
20100	HORCO MOLLE	15	4105	f	1	\N	\N
20101	LA SALA	15	4105	f	1	\N	\N
20102	LOMAS DE IMBAUD	15	4105	f	1	\N	\N
20103	RUTA PROVINCIAL 338	15	4105	f	1	\N	\N
20104	VILLA SAN JAVIER	15	4105	f	1	\N	\N
20105	OLIVARES SAN NICOLAS	4	5280	f	1	\N	\N
20106	ARBOL CHATO	4	2432	f	1	\N	\N
20107	ARROYO DE ALVAREZ	4	2434	f	1	\N	\N
20108	BARRIO MULLER	4	5143	f	1	\N	\N
20109	CAMPO BANDILLO	4	5943	f	1	\N	\N
20110	CAMPO BEIRO	4	2421	f	1	\N	\N
20111	CAMPO BOERO	4	2426	f	1	\N	\N
20112	CAMPO CALVO	4	2423	f	1	\N	\N
20113	CAMPO COYUNDA	4	5139	f	1	\N	\N
20114	CAMPO LA LUISA	4	2423	f	1	\N	\N
20115	CAPILLA SAN ANTONIO	4	2432	f	1	\N	\N
20116	CAPILLA SANTA ROSA	4	2415	f	1	\N	\N
20117	COLONIA ANGELITA	4	5941	f	1	\N	\N
20118	COLONIA ANITA	4	2413	f	1	\N	\N
20119	COLONIA ARROYO DE ALVAREZ	4	2436	f	1	\N	\N
20120	COLONIA BEIRO	4	2421	f	1	\N	\N
20121	COLONIA BOTTURI	4	2419	f	1	\N	\N
20122	ANTONIO CATALANO	4	6271	f	1	\N	\N
20123	COLONIA CEFERINA	4	2415	f	1	\N	\N
20124	COLONIA CORTADERA	4	2436	f	1	\N	\N
20125	BURMEISTER	4	6225	f	1	\N	\N
20126	COLONIA COYUNDA	4	2435	f	1	\N	\N
20127	CAMPO SAN JUAN	4	6271	f	1	\N	\N
20128	COLONIA CRISTINA	4	2424	f	1	\N	\N
20129	CA	4	6275	f	1	\N	\N
20130	COLONIA DEL BANCO NACION	4	2428	f	1	\N	\N
20131	COLONIA DOS HERMANOS	4	2421	f	1	\N	\N
20132	COLONIA BOERO	4	6270	f	1	\N	\N
20133	COLONIA DOROTEA	4	6270	f	1	\N	\N
20134	COLONIA EL MILAGRO	4	2424	f	1	\N	\N
20135	COLONIA EL TRABAJO	4	2424	f	1	\N	\N
20136	COSTA DEL RIO QUINTO	4	6271	f	1	\N	\N
20137	DE LA SERNA	4	6271	f	1	\N	\N
20138	COLONIA EUGENIA	4	2413	f	1	\N	\N
20139	EL ARBOL	4	6127	f	1	\N	\N
20140	EL NOY	4	6127	f	1	\N	\N
20141	COLONIA GORCHS	4	2415	f	1	\N	\N
20142	COLONIA GENERAL DEHEZA	4	5945	f	1	\N	\N
20143	EL PAMPERO	4	6273	f	1	\N	\N
20144	COLONIA ITURRASPE	4	2413	f	1	\N	\N
20145	SANTA MAGDALENA	4	6127	f	1	\N	\N
20146	COLONIA LA MOROCHA	4	2423	f	1	\N	\N
20147	LA LUZ	4	6271	f	1	\N	\N
20148	COLONIA LA TORDILLA	4	2435	f	1	\N	\N
20149	COLONIA LA TRINCHERA	4	2417	f	1	\N	\N
20150	LA NACIONAL	4	6275	f	1	\N	\N
20151	LA PENCA	4	6279	f	1	\N	\N
20152	COLONIA LAVARELLO	4	2415	f	1	\N	\N
20153	LA PERLITA	4	6271	f	1	\N	\N
20154	COLONIA MAUNIER	4	2349	f	1	\N	\N
20155	LARSEN	4	6275	f	1	\N	\N
20156	COLONIA MILESSI	4	2349	f	1	\N	\N
20157	LECUEDER	4	6273	f	1	\N	\N
20158	COLONIA NUEVO PIAMONTE	4	2415	f	1	\N	\N
20159	COLONIA PALO LABRADO	4	2415	f	1	\N	\N
20160	LOS ALFALFARES	4	6275	f	1	\N	\N
20161	COLONIA PRODAMONTE	4	2413	f	1	\N	\N
20162	COLONIA SAN PEDRO	4	2421	f	1	\N	\N
20163	LOS GAUCHOS DE GUEMES	4	6127	f	1	\N	\N
20164	COLONIA SANTA MARIA	4	2423	f	1	\N	\N
20165	MELIDEO	4	6270	f	1	\N	\N
20166	COLONIA SANTA RITA	4	2411	f	1	\N	\N
20167	MODESTINO PIZARRO	4	6273	f	1	\N	\N
20168	COLONIA TACURALES	4	2421	f	1	\N	\N
20169	NAZCA	4	6270	f	1	\N	\N
20170	PINCEN	4	6271	f	1	\N	\N
20171	COLONIA TORO PUJIO	4	5139	f	1	\N	\N
20172	RANQUELES	4	6271	f	1	\N	\N
20173	COLONIA UDINE	4	2417	f	1	\N	\N
20174	COLONIAS	4	2436	f	1	\N	\N
20175	TOMAS ECHENIQUE	4	6271	f	1	\N	\N
20176	CORRAL DE GOMEZ	4	5139	f	1	\N	\N
20177	VILLA MODERNA	4	6275	f	1	\N	\N
20178	CORRAL DE GUARDIA	4	5940	f	1	\N	\N
20179	CORRAL DE MULAS	4	5945	f	1	\N	\N
20180	VILLA SARMIENTO	4	6273	f	1	\N	\N
20181	COTAGAITA	4	2419	f	1	\N	\N
20182	WATT	4	6270	f	1	\N	\N
20183	CRISTINA	4	2424	f	1	\N	\N
20184	DOS ROSAS	4	2349	f	1	\N	\N
20185	EL FUERTECITO	4	2428	f	1	\N	\N
20186	EL JUMIAL	4	5947	f	1	\N	\N
20187	EL TRABAJO	4	2424	f	1	\N	\N
20188	ESTANCIA EL CHA	4	2428	f	1	\N	\N
20189	ESTANCIA LA CHIQUITA	4	2428	f	1	\N	\N
20190	ESTANCIA LA MOROCHA	4	2428	f	1	\N	\N
20191	INDIA MUERTA	4	5909	f	1	\N	\N
20192	JEANMAIRE	4	2424	f	1	\N	\N
20193	JERONIMO CORTES	4	5141	f	1	\N	\N
20194	KILOMETRO 531	4	2424	f	1	\N	\N
20195	KILOMETRO 581	4	2428	f	1	\N	\N
20196	LA CURVA	4	2434	f	1	\N	\N
20197	EL FLORIDA	4	2432	f	1	\N	\N
20198	LA FRONTERA	4	2433	f	1	\N	\N
20199	LA MILKA	4	2400	f	1	\N	\N
20200	LA POBLADORA	4	5945	f	1	\N	\N
20201	PRIMAVERA	4	5139	f	1	\N	\N
20202	LA REPRESA	4	2436	f	1	\N	\N
20203	LA TRINCHERA	4	2417	f	1	\N	\N
20204	LA UDINE	4	2413	f	1	\N	\N
20205	LA VICENTA	4	2417	f	1	\N	\N
20206	LAS CA	4	2428	f	1	\N	\N
20207	LAS DELICIAS	4	2433	f	1	\N	\N
20208	LOS ALGARROBITOS	4	2432	f	1	\N	\N
20209	LOS DESAGUES	4	2421	f	1	\N	\N
20210	LUIS SAUZE	4	2423	f	1	\N	\N
20211	MAUNIER	4	2421	f	1	\N	\N
20212	MONTE GRANDE	4	2417	f	1	\N	\N
20213	MONTE REDONDO	4	2423	f	1	\N	\N
20214	ARROYO DEL PINO	4	5901	f	1	\N	\N
20215	PASO DE LOS GALLEGOS	4	2433	f	1	\N	\N
20216	PLAYA GRANDE	4	5139	f	1	\N	\N
20217	AMERICA UNIDA	2	1862	f	1	\N	\N
20218	GUERNICA	2	1862	f	1	\N	\N
20219	VILLA NUMANCIA	2	1858	f	1	\N	\N
20220	PLAZA BRUNO	4	2436	f	1	\N	\N
20221	PLAZA SAN FRANCISCO	4	2401	f	1	\N	\N
20222	PLUJUNTA	4	5141	f	1	\N	\N
20223	POZO DEL AVESTRUZ	4	5947	f	1	\N	\N
20224	POZO DEL CHAJA	4	2433	f	1	\N	\N
20225	POZO DEL CHA	4	2435	f	1	\N	\N
20226	PUENTE RIO PLUJUNTA	4	5139	f	1	\N	\N
20227	QUEBRACHITOS	4	2436	f	1	\N	\N
20228	TORO PUJIO	4	5139	f	1	\N	\N
20229	TRINCHERA	4	5909	f	1	\N	\N
20230	VACAS BLANCAS	4	5143	f	1	\N	\N
20231	CAPILLA SAN ANTONIO DE YUCAT	4	5936	f	1	\N	\N
20232	VILLA SAN ESTEBAN	4	5947	f	1	\N	\N
20233	CARLOMAGNO	4	5925	f	1	\N	\N
20234	VILLA VAUDAGNA	4	2435	f	1	\N	\N
20235	CAYUQUEO	4	5901	f	1	\N	\N
20236	VILLA VIEJA	4	2426	f	1	\N	\N
20237	COLONIA SANTA RITA	4	5936	f	1	\N	\N
20238	COLONIA YUCAT SUD	4	5917	f	1	\N	\N
20239	FABRICA MILITAR	4	5900	f	1	\N	\N
20240	COLONIA SAN RAFAEL	4	2433	f	1	\N	\N
20241	FERREYRA	4	5925	f	1	\N	\N
20242	KILOMETRO 267	4	5901	f	1	\N	\N
20243	LA HERRADURA	4	5900	f	1	\N	\N
20244	SAN RAFAEL	4	5139	f	1	\N	\N
20245	SANTA RITA	4	2413	f	1	\N	\N
20246	LA REINA	4	5925	f	1	\N	\N
20247	LAS CUATRO ESQUINAS	4	5900	f	1	\N	\N
20248	LAS MOJARRAS	4	5909	f	1	\N	\N
20249	LAS PICHANAS	4	5900	f	1	\N	\N
20250	LOS REYUNOS	4	5925	f	1	\N	\N
20251	MARIA	4	5925	f	1	\N	\N
20252	MONTE DE LOS LAZOS	4	5900	f	1	\N	\N
20253	PAUNERO	4	5738	f	1	\N	\N
20254	RAMON J CARCANO	4	5900	f	1	\N	\N
20255	SAN ANTONIO DE YUCAT	4	5936	f	1	\N	\N
20256	SANABRIA	4	5901	f	1	\N	\N
20257	SANTA ROSA	4	5909	f	1	\N	\N
20258	SANTA VICTORIA	4	2675	f	1	\N	\N
20259	SARMICA	4	5925	f	1	\N	\N
20260	VILLA AURORA	4	5900	f	1	\N	\N
20261	VILLA DEL PARQUE	4	5903	f	1	\N	\N
20262	VILLA EMILIA	4	5900	f	1	\N	\N
20263	AGUA PINTADA	4	5212	f	1	\N	\N
20264	ALGARROBO	4	5221	f	1	\N	\N
20265	AVELLANEDA	4	5212	f	1	\N	\N
20266	BAJO DE OLMOS	4	5221	f	1	\N	\N
20267	KILOMETRO 1260	15	4168	f	1	\N	\N
20268	BARRANCA YACO	4	5212	f	1	\N	\N
20269	KILOMETRO 35	15	4168	f	1	\N	\N
20270	CA	4	5221	f	1	\N	\N
20271	CA	4	5218	f	1	\N	\N
20272	LA BOLSA	15	4128	f	1	\N	\N
20273	LA DONOSA	15	4168	f	1	\N	\N
20274	CA	4	5221	f	1	\N	\N
20275	CANTERA LOS VIERAS	4	5212	f	1	\N	\N
20276	LA ENCANTADA	15	4111	f	1	\N	\N
20277	ALTO ALEGRE	4	5121	f	1	\N	\N
20278	CANTERAS KILOMETRO 428	4	5200	f	1	\N	\N
20279	CERRO DE LA CRUZ	4	5200	f	1	\N	\N
20280	ALTO DE FIERRO	4	5119	f	1	\N	\N
20281	LA ISLA	15	4168	f	1	\N	\N
20282	CERRO NEGRO	4	5221	f	1	\N	\N
20283	LA PRINCESA	15	4168	f	1	\N	\N
20284	BAJO CHICO	4	5189	f	1	\N	\N
20285	CORIMAYO	4	5184	f	1	\N	\N
20286	CORITO	4	5200	f	1	\N	\N
20287	ALTO DEL DURAZNO	4	5119	f	1	\N	\N
20288	CRUZ MOJADA	4	5212	f	1	\N	\N
20289	BAJO GRANDE	4	5101	f	1	\N	\N
20290	EL ALGARROBO	4	5221	f	1	\N	\N
20291	BARRIO DEAN FUNES	4	5123	f	1	\N	\N
20292	LAS BARRANCAS	15	4168	f	1	\N	\N
20293	EL BA	4	5214	f	1	\N	\N
20294	BUENA VISTA	4	5121	f	1	\N	\N
20295	EL CHANCHITO	4	5218	f	1	\N	\N
20296	CAMINO A PUNTA DEL AGUA	4	5101	f	1	\N	\N
20297	EL CORO	4	5212	f	1	\N	\N
20298	EL DIVISADERO	4	5212	f	1	\N	\N
20299	CANTERAS ALTA GRACIA	4	5186	f	1	\N	\N
20300	EL ESTANQUE	4	5212	f	1	\N	\N
20301	CAPILLA DE COSME	4	5101	f	1	\N	\N
20302	EL IALITA	4	5212	f	1	\N	\N
20303	LAS CUATRO ESQUINAS	15	4168	f	1	\N	\N
20304	EL JUME	4	5218	f	1	\N	\N
20305	COLONIA COSME SUD	4	5101	f	1	\N	\N
20306	EL MOJONCITO	4	5218	f	1	\N	\N
20307	COLONIA SAN ISIDRO	4	5189	f	1	\N	\N
20308	COLONIA SANTA CATALINA	4	5851	f	1	\N	\N
20309	LAS JUNTAS	15	4168	f	1	\N	\N
20310	EL MOLINO	4	5214	f	1	\N	\N
20311	EL PARAISO	4	5218	f	1	\N	\N
20312	DIQUE LOS MOLINOS	4	5192	f	1	\N	\N
20313	EL PORTILLO	4	5200	f	1	\N	\N
20314	DUARTE QUIROS	4	5119	f	1	\N	\N
20315	EL PUESTO LOS CABRERA	4	5218	f	1	\N	\N
20316	LAS PIRVAS	15	4168	f	1	\N	\N
20317	ESTANCIA LA PUNTA DEL AGUA	4	5187	f	1	\N	\N
20318	EL QUEBRACHO	4	5218	f	1	\N	\N
20319	LAS TALAS	15	4178	f	1	\N	\N
20320	GOLPE DE AGUA	4	5187	f	1	\N	\N
20321	JOSE DE LA QUINTANA	4	5189	f	1	\N	\N
20322	EL RANCHITO	4	5218	f	1	\N	\N
20323	LA BETANIA	4	5189	f	1	\N	\N
20324	EL TALA	4	5201	f	1	\N	\N
20325	LEALES	15	4113	f	1	\N	\N
20326	EL TALITA	4	5212	f	1	\N	\N
20327	LA COCHA	4	5101	f	1	\N	\N
20328	LOS AGUDOS	15	4168	f	1	\N	\N
20329	FALDA DEL CARMEN	4	5187	f	1	\N	\N
20330	EL TAMBERO	4	5212	f	1	\N	\N
20331	LA GRANADILLA	4	5187	f	1	\N	\N
20332	EL VEINTICINCO	4	5214	f	1	\N	\N
20333	LA ISOLINA	4	5186	f	1	\N	\N
20334	ESTANCIA GOROSITO	4	5212	f	1	\N	\N
20335	LA LAGUNILLA	4	5119	f	1	\N	\N
20336	INGENIERO BERTINI	4	5200	f	1	\N	\N
20337	ISCHILIN	4	5201	f	1	\N	\N
20338	LA PAISANITA	4	5186	f	1	\N	\N
20339	JAIME PETER	4	5218	f	1	\N	\N
20340	LOS DECIMA	15	4168	f	1	\N	\N
20341	JUAN GARCIA	4	5212	f	1	\N	\N
20342	KILOMETRO 430	4	5200	f	1	\N	\N
20343	KILOMETRO 450	4	5218	f	1	\N	\N
20344	LAGUNILLA	4	5101	f	1	\N	\N
20345	KILOMETRO 784	4	5212	f	1	\N	\N
20346	LOS GRAMAJO	15	4159	f	1	\N	\N
20347	LAS HIGUERITAS	4	5186	f	1	\N	\N
20348	KILOMETRO 807	4	5212	f	1	\N	\N
20349	LAS PLAYAS LOZADA	4	5101	f	1	\N	\N
20350	KILOMETRO 827	4	5212	f	1	\N	\N
20351	LOS ALGARROBOS	4	5189	f	1	\N	\N
20352	KILOMETRO 832	4	5200	f	1	\N	\N
20353	LOS CERRILLOS	4	5101	f	1	\N	\N
20354	LOS POCITOS	15	4168	f	1	\N	\N
20355	KILOMETRO 859	4	5214	f	1	\N	\N
20356	LOS OLIVARES	4	5101	f	1	\N	\N
20357	KILOMETRO 865	4	5214	f	1	\N	\N
20358	LOS PARAISOS	4	5187	f	1	\N	\N
20359	KILOMETRO 881	4	5214	f	1	\N	\N
20360	MI VALLE	4	5101	f	1	\N	\N
20361	LA AGUADA	4	5212	f	1	\N	\N
20362	MONTE GRANDE RAFAEL GARCIA	4	5119	f	1	\N	\N
20363	LA AURA	4	5218	f	1	\N	\N
20364	OBREGON	4	5189	f	1	\N	\N
20365	LA BARRANCA	4	5214	f	1	\N	\N
20366	POTRERO DE FUNES	4	5189	f	1	\N	\N
20367	LOS VALDES	15	4168	f	1	\N	\N
20368	LA BATALLA	4	5201	f	1	\N	\N
20369	LOS VILLAGRA	15	4178	f	1	\N	\N
20370	POTRERO DE GARAY	4	5189	f	1	\N	\N
20371	POTRERO DE TUTZER	4	5186	f	1	\N	\N
20372	RIO LOS MOLINOS	4	5189	f	1	\N	\N
20373	MASCIO SUR	15	4172	f	1	\N	\N
20374	SAN ANTONIO	4	5121	f	1	\N	\N
20375	LA BOTIJA	4	5214	f	1	\N	\N
20376	MANCOPA CHICO	15	4115	f	1	\N	\N
20377	LA CALERA	4	5218	f	1	\N	\N
20378	SAN ANTONIO NORTE	4	5119	f	1	\N	\N
20379	LA CA	4	5218	f	1	\N	\N
20380	ESCUELA 324	15	4128	f	1	\N	\N
20381	ESCUELA 333	15	4128	f	1	\N	\N
20382	ESCUELA 348	15	4128	f	1	\N	\N
20383	ESCUELA 39	15	4128	f	1	\N	\N
20384	ESCUELA 51	15	4128	f	1	\N	\N
20385	LA CHACRA	4	5212	f	1	\N	\N
20386	ESCUELA DE MANUALIDADES	15	4128	f	1	\N	\N
20387	ESCUELA DE MANUALIDADES OUANTA	15	4128	f	1	\N	\N
20388	ESCUELA DEAN SALCEDO	15	4128	f	1	\N	\N
20389	ESCUELA E CANTON	15	4128	f	1	\N	\N
20390	MOLLE POZO	15	4168	f	1	\N	\N
20391	ESCUELA F NOGUES	15	4128	f	1	\N	\N
20392	SANTA RITA	4	5189	f	1	\N	\N
20393	ESCUELA F N LAPRIDA	15	4128	f	1	\N	\N
20394	LA COLONIA	4	5201	f	1	\N	\N
20395	ESCUELA IGNACIO COLOMBRES	15	4128	f	1	\N	\N
20396	LA ESTACADA	4	5212	f	1	\N	\N
20397	ESCUELA ING BERTRE	15	4128	f	1	\N	\N
20398	VILLA CARLOS PELLEGRINI	4	5186	f	1	\N	\N
20399	ESCUELA L BLANCO	15	4128	f	1	\N	\N
20400	VILLA CIUDAD DE AMERICA	4	5189	f	1	\N	\N
20401	ESCUELA MALVINAS	15	4128	f	1	\N	\N
20402	LA FLORIDA	4	5214	f	1	\N	\N
20403	ESCUELA MANUEL SAVIO	15	4128	f	1	\N	\N
20404	FAGSA	15	4105	f	1	\N	\N
20405	FINCA TINA	15	4105	f	1	\N	\N
20406	HITACHI	15	4105	f	1	\N	\N
20407	VILLA LA RANCHERITA	4	5189	f	1	\N	\N
20408	LA HIGUERITA	4	5201	f	1	\N	\N
20409	ING MERCEDES	15	4152	f	1	\N	\N
20410	JAVA	15	4149	f	1	\N	\N
20411	LA BOMBA	15	4105	f	1	\N	\N
20412	LAS JUNTAS	15	4105	f	1	\N	\N
20413	LOS ALAMOS	15	4105	f	1	\N	\N
20414	LOS CHAMICOS	15	4105	f	1	\N	\N
20415	MISKY	15	4105	f	1	\N	\N
20416	LA ISABELA	4	5200	f	1	\N	\N
20417	VILLA LOS AROMOS	4	5186	f	1	\N	\N
20418	MUNDO NUEVO	15	4105	f	1	\N	\N
20419	POTRERILLO	15	4105	f	1	\N	\N
20420	LA MAJADA	4	5212	f	1	\N	\N
20421	RUTA NACIONAL 157	15	4128	f	1	\N	\N
20422	VILLA SATYTA	4	5189	f	1	\N	\N
20423	RUTA NACIONAL 38	15	4128	f	1	\N	\N
20424	PAJA BLANCA	15	4168	f	1	\N	\N
20425	RUTA PROVINCIAL 301	15	4128	f	1	\N	\N
20426	LA ISLA	4	5186	f	1	\N	\N
20427	LA MESADA	4	5200	f	1	\N	\N
20428	RUTA PROVINCIAL 338	15	4128	f	1	\N	\N
20429	RUTA PROVINCIAL 380	15	4128	f	1	\N	\N
20430	LA RUDA	4	5214	f	1	\N	\N
20431	SAN MIGUEL	15	4105	f	1	\N	\N
20432	LA SELVA	4	5212	f	1	\N	\N
20433	TECOTEX	15	4105	f	1	\N	\N
20434	YERBA HUASI	15	4105	f	1	\N	\N
20435	LA TUNA	4	5212	f	1	\N	\N
20436	LAS CA	4	5201	f	1	\N	\N
20437	PAMPA MAYO NOROESTE	15	4172	f	1	\N	\N
20438	LAS CANTERAS	4	5218	f	1	\N	\N
20439	LAS CHACRAS	4	5214	f	1	\N	\N
20440	PLANTA DE BOMBEO DE YPF	15	4168	f	1	\N	\N
20441	AGUADA DEL MONTE	4	5209	f	1	\N	\N
20442	LAS CRUCECITAS	4	5201	f	1	\N	\N
20443	PORVENIR	15	4178	f	1	\N	\N
20444	AGUADITA	4	5209	f	1	\N	\N
20445	LAS DELICIAS	4	5212	f	1	\N	\N
20446	BORDO DE LOS ESPINOSA	4	5209	f	1	\N	\N
20447	LAS LOMITAS	4	5212	f	1	\N	\N
20448	CACHI YACO	4	5209	f	1	\N	\N
20449	CALASUYA	4	5201	f	1	\N	\N
20450	LAS MANZANAS	4	5212	f	1	\N	\N
20451	CAMPO ALEGRE	4	5209	f	1	\N	\N
20452	CA	4	5244	f	1	\N	\N
20453	LAS PALMAS	4	5201	f	1	\N	\N
20454	CASPICHUMA	4	5209	f	1	\N	\N
20455	LAS PALMITAS	4	5221	f	1	\N	\N
20456	CHACRAS DEL SAUCE	4	5244	f	1	\N	\N
20457	LAS PALOMITAS	4	5201	f	1	\N	\N
20458	CHU	4	5201	f	1	\N	\N
20459	LAS PENCAS	4	5200	f	1	\N	\N
20460	COPACABANA	4	5201	f	1	\N	\N
20461	LAS PIEDRAS ANCHAS	4	5212	f	1	\N	\N
20462	LAS SIERRAS	4	5212	f	1	\N	\N
20463	EL CARRIZAL CHU	4	5201	f	1	\N	\N
20464	LAS TOSCAS	4	5214	f	1	\N	\N
20465	EL PANTANO	4	5244	f	1	\N	\N
20466	LAS TUSCAS	4	5218	f	1	\N	\N
20467	EL PERTIGO	4	5201	f	1	\N	\N
20468	LOBERA	4	5201	f	1	\N	\N
20469	EL RODEITO	4	5201	f	1	\N	\N
20470	GRACIELA	4	5209	f	1	\N	\N
20471	LOS BRINZES	4	5201	f	1	\N	\N
20472	INVERNADA	4	5209	f	1	\N	\N
20473	LOS CADILLOS	4	5214	f	1	\N	\N
20474	JARILLAS	4	5209	f	1	\N	\N
20475	PUNTA DE RIELES	15	4115	f	1	\N	\N
20476	LOS CEJAS	4	5201	f	1	\N	\N
20477	JUME	4	5209	f	1	\N	\N
20478	LA ESPERANZA	4	5209	f	1	\N	\N
20479	LOS CHA	4	5212	f	1	\N	\N
20480	LA PLAZA	4	5244	f	1	\N	\N
20481	ALTO DE LEIVA	15	4142	f	1	\N	\N
20482	ALTO VERDE	15	4142	f	1	\N	\N
20483	LOS COQUITOS	4	5201	f	1	\N	\N
20484	LA POSTA CHU	4	5201	f	1	\N	\N
20485	APARADERO MILITAR GRAL MU	15	4142	f	1	\N	\N
20486	ARANILLA	15	4134	f	1	\N	\N
20487	LOS MIQUILES	4	5221	f	1	\N	\N
20488	B ZORRILLA	15	4142	f	1	\N	\N
20489	LA QUINTA	4	5209	f	1	\N	\N
20490	CAPITAN CACERES	15	4142	f	1	\N	\N
20491	CASPICHANGO VIEJO	15	4142	f	1	\N	\N
20492	LA TOTORILLA	4	5209	f	1	\N	\N
20493	LOS MORTEROS	4	5214	f	1	\N	\N
20494	CASTILLAS	15	4172	f	1	\N	\N
20495	CHILCAR	15	4172	f	1	\N	\N
20496	LOS PEDERNALES	4	5212	f	1	\N	\N
20497	COLONIA SANTA MARINA	15	4142	f	1	\N	\N
20498	LA ZANJA	4	5201	f	1	\N	\N
20499	LOS POZOS	4	5212	f	1	\N	\N
20500	LAS AGUADITAS	4	5201	f	1	\N	\N
20501	LOS PUESTITOS	4	5200	f	1	\N	\N
20502	LAS JARILLAS	4	5209	f	1	\N	\N
20503	RUTA NACIONAL 157	15	4168	f	1	\N	\N
20504	LOMA BLANCA	4	5209	f	1	\N	\N
20505	RUTA NACIONAL 9	15	4168	f	1	\N	\N
20506	LOMITAS	4	5209	f	1	\N	\N
20507	RUTA PROVINCIAL 302	15	4168	f	1	\N	\N
20508	LOS RUICES	4	5201	f	1	\N	\N
20509	LOS BORDOS	4	5209	f	1	\N	\N
20510	RUTA PROVINCIAL 306	15	4168	f	1	\N	\N
20511	LOS CERRILLOS	4	5209	f	1	\N	\N
20512	COLONIA 6	15	4142	f	1	\N	\N
20513	MAJADILLA	4	5209	f	1	\N	\N
20514	MANANTIALES	4	5209	f	1	\N	\N
20515	LOS SOCABONES	4	5214	f	1	\N	\N
20516	RUTA PROVINCIAL 320	15	4168	f	1	\N	\N
20517	RUTA PROVINCIAL 323	15	4168	f	1	\N	\N
20518	MOVADO	4	5209	f	1	\N	\N
20519	RUTA PROVINCIAL 366	15	4168	f	1	\N	\N
20520	LOS TARTAGOS	4	5218	f	1	\N	\N
20521	NAVARRO	4	5209	f	1	\N	\N
20522	POZO DEL TIGRE	4	5209	f	1	\N	\N
20523	MIQUILOS	4	5221	f	1	\N	\N
20524	PUESTO NUEVO	4	5209	f	1	\N	\N
20525	MOLINOS	4	5212	f	1	\N	\N
20526	RUTA PROVINCIAL 374	15	4168	f	1	\N	\N
20527	RODEITO	4	5209	f	1	\N	\N
20528	SAN LUIS	4	5209	f	1	\N	\N
20529	ONGAMIRA	4	5184	f	1	\N	\N
20530	SAN PABLO	4	5209	f	1	\N	\N
20531	ORCOSUNI	4	5214	f	1	\N	\N
20532	RUTA PROVINCIAL 375	15	4168	f	1	\N	\N
20533	SANTA ANA	4	5209	f	1	\N	\N
20534	SANTA MARIA DE SOBREMONTE	4	5209	f	1	\N	\N
20535	SANTO DOMINGO	4	5209	f	1	\N	\N
20536	SOCORRO	4	5209	f	1	\N	\N
20537	SAN CARLOS	15	4186	f	1	\N	\N
20538	TOTRILLA	4	5201	f	1	\N	\N
20539	PUESTO DE ARRIBA	4	5214	f	1	\N	\N
20540	CASPICUCHANA	4	5209	f	1	\N	\N
20541	PUESTO DE BATALLA	4	5218	f	1	\N	\N
20542	PUESTO DE LOS RODRIGUEZ	4	5200	f	1	\N	\N
20543	PUESTO DE CERRO	4	5200	f	1	\N	\N
20544	PUESTO DEL MEDIO	4	5117	f	1	\N	\N
20545	QUEBRADA DE NONA	4	5184	f	1	\N	\N
20546	RIO DE LAS MANZANAS	4	5212	f	1	\N	\N
20547	TALILAR	15	4168	f	1	\N	\N
20548	VICLOS	15	4178	f	1	\N	\N
20549	VIZCACHERA	15	4168	f	1	\N	\N
20550	YACUCHIRI	15	4174	f	1	\N	\N
20551	YANGALLO	15	4168	f	1	\N	\N
20552	BARRIO DEL LIBERTADOR	4	5850	f	1	\N	\N
20553	CAMPO ROSSIANO	4	5987	f	1	\N	\N
20554	COLONIA ALMADA	4	5987	f	1	\N	\N
20555	COLONIA GARZON	4	5987	f	1	\N	\N
20556	COLONIA HAMBURGO	4	5933	f	1	\N	\N
20557	COLONIA LA PRIMAVERA	4	5933	f	1	\N	\N
20558	COLONIA LUQUE	4	5850	f	1	\N	\N
20559	COLONIA SANTA MARGARITA	4	5933	f	1	\N	\N
20560	EL PORTE	4	5933	f	1	\N	\N
20561	EL SALTO NORTE	4	5854	f	1	\N	\N
20562	ABRA DEL TAFI	15	4105	f	1	\N	\N
20563	FABRICA MILITAR RIO TERCERO	4	5850	f	1	\N	\N
20564	CALIMAYO	15	4105	f	1	\N	\N
20565	CAMPO REDONDO	15	4105	f	1	\N	\N
20566	COLONIA FELIPE	15	4105	f	1	\N	\N
20567	LAS ISLETILLAS	4	5931	f	1	\N	\N
20568	COLONIA LOS CHASALES	15	4105	f	1	\N	\N
20569	LOS POTREROS	4	5850	f	1	\N	\N
20570	MONTE DEL FRAYLE	4	5931	f	1	\N	\N
20571	COLONIA TACAPUNCO	15	4105	f	1	\N	\N
20572	PUNTA DEL AGUA	4	5931	f	1	\N	\N
20573	EL CARMEN	15	4128	f	1	\N	\N
20574	EL DURAZNILLO	15	4105	f	1	\N	\N
20575	ESCUELA 12	15	4128	f	1	\N	\N
20576	ESCUELA 130	15	4128	f	1	\N	\N
20577	ESCUELA 212	15	4128	f	1	\N	\N
20578	ESCUELA 222	15	4128	f	1	\N	\N
20579	ESCUELA 243	15	4128	f	1	\N	\N
20580	ESCUELA 247	15	4128	f	1	\N	\N
20581	ESCUELA 251	15	4128	f	1	\N	\N
20582	ESCUELA 253	15	4128	f	1	\N	\N
20583	ESCUELA 254	15	4128	f	1	\N	\N
20584	ESCUELA 260	15	4128	f	1	\N	\N
20585	RIO DE LOS TALAS	4	5221	f	1	\N	\N
20586	RIO PINTO	4	5221	f	1	\N	\N
20587	SAJON	4	5200	f	1	\N	\N
20588	SAN BERNARDO	4	5201	f	1	\N	\N
20589	SAN CARLOS	4	5212	f	1	\N	\N
20590	SAN MIGUEL	4	5212	f	1	\N	\N
20591	SAN NICOLAS	4	5281	f	1	\N	\N
20592	SAN PEDRO DE TOYOS	4	5201	f	1	\N	\N
20593	SAN VICENTE	4	5200	f	1	\N	\N
20594	SANTA RITA	4	5200	f	1	\N	\N
20595	SAUCE CHIQUITO	4	5200	f	1	\N	\N
20596	SAUCE PUNCO	4	5200	f	1	\N	\N
20597	TODOS LOS SANTOS	4	5201	f	1	\N	\N
20598	TORO MUERTO	4	5200	f	1	\N	\N
20599	VILLA ALBERTINA	4	5221	f	1	\N	\N
20600	VILLA CERRO NEGRO	4	5221	f	1	\N	\N
20601	AGUA DE LAS PIEDRAS	4	5221	f	1	\N	\N
20602	VILLA COLIMBA	4	5201	f	1	\N	\N
20603	CABINDO	4	5221	f	1	\N	\N
20604	CAMPO ALEGRE	4	5221	f	1	\N	\N
20605	VILLA GUTIERREZ	4	5212	f	1	\N	\N
20606	CAMPO ALVAREZ	4	5229	f	1	\N	\N
20607	YERBA BUENA	4	5200	f	1	\N	\N
20608	CAMPO DE LAS PIEDRAS	4	5236	f	1	\N	\N
20609	CA	4	5200	f	1	\N	\N
20610	CAMPO LA PIEDRA	4	5221	f	1	\N	\N
20611	CA	4	5221	f	1	\N	\N
20612	CA	4	5221	f	1	\N	\N
20613	CANDELARIA SUD	4	5221	f	1	\N	\N
20614	CANTERAS LOS MORALES	4	5238	f	1	\N	\N
20615	CAPILLA DE SITON	4	5231	f	1	\N	\N
20616	CASAS VIEJAS	4	5236	f	1	\N	\N
20617	CHACRAS VIEJAS	4	5242	f	1	\N	\N
20618	CORRAL DE BARRANCA	4	5221	f	1	\N	\N
20619	CRUZ DEL QUEMADO	4	5221	f	1	\N	\N
20620	DOCTOR NICASIO SALAS ORO	4	5221	f	1	\N	\N
20621	EL BOSQUE	4	5229	f	1	\N	\N
20622	EL PEDACITO	4	5236	f	1	\N	\N
20623	EL RINCON	4	5231	f	1	\N	\N
20624	EL TALITA VILLA GRAL MITRE	4	5236	f	1	\N	\N
20625	ESPINILLO	4	5221	f	1	\N	\N
20626	ESTANCIA BOTTARO	4	5229	f	1	\N	\N
20627	ESTANCIA EL TACO	4	5229	f	1	\N	\N
20628	ESTANCIA LAS MERCEDES	4	5229	f	1	\N	\N
20629	ESTANCIA LAS ROSAS	4	5229	f	1	\N	\N
20630	ASSUNTA	4	2671	f	1	\N	\N
20631	BARRETO	4	2671	f	1	\N	\N
20632	HARAS SAN ANTONIO	4	5236	f	1	\N	\N
20633	COLONIA DOLORES	4	5809	f	1	\N	\N
20634	KILOMETRO 364	4	5229	f	1	\N	\N
20635	COLONIA MAIPU	4	2684	f	1	\N	\N
20636	KILOMETRO 394	4	5238	f	1	\N	\N
20637	LA AGUADA	4	5211	f	1	\N	\N
20638	COLONIA SANTA PAULA	4	5805	f	1	\N	\N
20639	COLONIA VALLE GRANDE	4	6121	f	1	\N	\N
20640	DEMARCHI	4	2684	f	1	\N	\N
20641	LA DORA	4	5229	f	1	\N	\N
20642	EL RASTREADOR	4	6121	f	1	\N	\N
20643	ESTANCIA LAS MARGARITAS	4	2671	f	1	\N	\N
20644	LA PAMPA	4	5117	f	1	\N	\N
20645	LA PAZ	4	5117	f	1	\N	\N
20646	HUANCHILLA SUD	4	6121	f	1	\N	\N
20647	LA PORTE	4	5221	f	1	\N	\N
20648	LA CA	4	5803	f	1	\N	\N
20649	LAS BANDURRIAS	4	5236	f	1	\N	\N
20650	LOS COMETIERRA	4	5221	f	1	\N	\N
20651	LOS MISTOLES	4	5229	f	1	\N	\N
20652	LAGUNILLAS	4	5807	f	1	\N	\N
20653	MACHA	4	5211	f	1	\N	\N
20654	LOS CISNES	4	2684	f	1	\N	\N
20655	POZO CONCA	4	5221	f	1	\N	\N
20656	POZO CORREA	4	5221	f	1	\N	\N
20657	MANANTIALES	4	2671	f	1	\N	\N
20658	PUESTO DEL ROSARIO	4	5236	f	1	\N	\N
20659	PUESTO SAN JOSE	4	5242	f	1	\N	\N
20660	OLMOS	4	2684	f	1	\N	\N
20661	QUISCASACATE	4	5221	f	1	\N	\N
20662	PASTOS ALTOS	4	5807	f	1	\N	\N
20663	RIO DE LOS SAUCES	4	5221	f	1	\N	\N
20664	SAN ANTONIO DE BELLA VISTA	4	5236	f	1	\N	\N
20665	PAVIN	4	6121	f	1	\N	\N
20666	SAN JORGE	4	5117	f	1	\N	\N
20667	SAN JOSE	4	5242	f	1	\N	\N
20668	SAN LORENZO	4	5221	f	1	\N	\N
20669	SAN MIGUEL	4	5117	f	1	\N	\N
20670	SAN PELLEGRINO	4	5221	f	1	\N	\N
20671	SANTA LUCIA	4	5229	f	1	\N	\N
20672	SANTA MARIA	4	5236	f	1	\N	\N
20673	SANTA SABINA	4	5221	f	1	\N	\N
20674	SIMBOLAR	4	5242	f	1	\N	\N
20675	PEDRO E FUNES	4	2671	f	1	\N	\N
20676	TINTIZACO	4	5229	f	1	\N	\N
20677	VILLA GENERAL MITRE	4	5236	f	1	\N	\N
20678	CABEZA DE BUEY	4	5229	f	1	\N	\N
20679	EL CRESTON DE PIEDRA	4	5236	f	1	\N	\N
20680	ACOLLARADO	4	5216	f	1	\N	\N
20681	AGUA DEL TALA	4	5243	f	1	\N	\N
20682	AGUA HEDIONDA	4	5216	f	1	\N	\N
20683	ALTO DE FLORES	4	5203	f	1	\N	\N
20684	ALTO VERDE	4	5205	f	1	\N	\N
20685	ARBOL BLANCO	4	5216	f	1	\N	\N
20686	BEUCE	4	5244	f	1	\N	\N
20687	CAMARONES	4	5205	f	1	\N	\N
20688	CHIPITIN	4	5244	f	1	\N	\N
20689	CHURQUI CA	4	5246	f	1	\N	\N
20690	DURAZNO	4	5244	f	1	\N	\N
20691	EL CERRITO	4	5205	f	1	\N	\N
20692	EL DESMONTE	4	5205	f	1	\N	\N
20693	EL DURAZNO	4	5231	f	1	\N	\N
20694	EL GUINDO	4	5244	f	1	\N	\N
20695	EL OJO DE AGUA	4	5203	f	1	\N	\N
20696	EL PASO	4	5203	f	1	\N	\N
20697	EL PERCHEL	4	5244	f	1	\N	\N
20698	EL RODEO	4	5246	f	1	\N	\N
20699	EL ROSARIO	4	5205	f	1	\N	\N
20700	EL SEBIL	4	5244	f	1	\N	\N
20701	EL TUSCAL	4	5216	f	1	\N	\N
20702	EL VENCE	4	5231	f	1	\N	\N
20703	ESPINILLO	4	5203	f	1	\N	\N
20704	ESTANCIA EL NACIONAL	4	5244	f	1	\N	\N
20705	GUALLASCATE	4	5244	f	1	\N	\N
20706	ISLA DE SAN ANTONIO	4	5214	f	1	\N	\N
20707	ITI HUASI	4	5203	f	1	\N	\N
20708	KILOMETRO 907	4	5216	f	1	\N	\N
20709	KILOMETRO 931	4	5216	f	1	\N	\N
20710	LA CA	4	5201	f	1	\N	\N
20711	LA COSTA	4	5244	f	1	\N	\N
20712	LA ESPERANZA	4	5231	f	1	\N	\N
20713	LA HIGUERITA	4	5244	f	1	\N	\N
20714	LA LAGUNA	4	5205	f	1	\N	\N
20715	LA PROVIDENCIA	4	5231	f	1	\N	\N
20716	LADERA YACUS	4	5246	f	1	\N	\N
20717	LAGUNA BRAVA	4	5244	f	1	\N	\N
20718	LAGUNA DE GOMEZ	4	5244	f	1	\N	\N
20719	BAJO DEL BURRO	4	2662	f	1	\N	\N
20720	LAS AROMAS	4	5231	f	1	\N	\N
20721	LAS CA	4	5216	f	1	\N	\N
20722	BARRIO LA FORTUNA	4	2594	f	1	\N	\N
20723	LAS HORQUETAS	4	5244	f	1	\N	\N
20724	LAS JUNTAS	4	5203	f	1	\N	\N
20725	LAS LOMITAS	4	5244	f	1	\N	\N
20726	LAS MASITAS	4	5231	f	1	\N	\N
20727	LAS PALMAS	4	5231	f	1	\N	\N
20728	LAS QUINTAS	4	5244	f	1	\N	\N
20729	LOMA DE PIEDRA	4	5244	f	1	\N	\N
20730	COLONIA 25 LOS SURGENTES	4	2581	f	1	\N	\N
20731	LOS ALAMOS	4	5244	f	1	\N	\N
20732	LOS POZOS	4	5244	f	1	\N	\N
20733	COLONIA BALLESTEROS	4	2662	f	1	\N	\N
20734	COLONIA BARGE	4	2659	f	1	\N	\N
20735	MAJADILLA	4	5203	f	1	\N	\N
20736	MIRAFLORES	4	5244	f	1	\N	\N
20737	COLONIA CALCHAQUI	4	2580	f	1	\N	\N
20738	PISCO HUASI	4	5244	f	1	\N	\N
20739	POZO SOLO	4	5244	f	1	\N	\N
20740	COLONIA EL CHAJA	4	2594	f	1	\N	\N
20741	PROVIDENCIA	4	5231	f	1	\N	\N
20742	COLONIA LA MURIUCHA	4	2580	f	1	\N	\N
20743	PUESTO VIEJO	4	5244	f	1	\N	\N
20744	ROJAS	4	5246	f	1	\N	\N
20745	SAN GABRIEL	4	5244	f	1	\N	\N
20746	COLONIA LA PALESTINA	4	2645	f	1	\N	\N
20747	SAN GERONIMO	4	5297	f	1	\N	\N
20748	COLONIA LEDESMA	4	2662	f	1	\N	\N
20749	SAN JOSE	4	5216	f	1	\N	\N
20750	COLONIA LOS VASCOS	4	2189	f	1	\N	\N
20751	SAN ROQUE LAS ARRIAS	4	5231	f	1	\N	\N
20752	SANTA CRUZ	4	5201	f	1	\N	\N
20753	COLONIA PROGRESO	4	2645	f	1	\N	\N
20754	SEVILLA	4	5205	f	1	\N	\N
20755	COLONIA VEINTICINCO	4	2592	f	1	\N	\N
20756	TOTORALEJOS	4	5216	f	1	\N	\N
20757	CORTADERAS	4	2661	f	1	\N	\N
20758	VILLA ROSARIO DEL SALADILLO	4	5233	f	1	\N	\N
20759	EL PANAL	4	2580	f	1	\N	\N
20760	SAN ROQUE	4	5227	f	1	\N	\N
20761	ENFERMERA KELLY	4	2587	f	1	\N	\N
20762	TUSCAL	4	5216	f	1	\N	\N
20763	FLORA	4	2525	f	1	\N	\N
20764	KILEGRUMAN	4	2625	f	1	\N	\N
20765	KILOMETRO 57	4	2619	f	1	\N	\N
20766	LA REDUCCION	4	2594	f	1	\N	\N
20767	LATAN HALL	4	2625	f	1	\N	\N
20768	PIEDRAS ANCHAS	4	2645	f	1	\N	\N
20769	PUEBLO ARGENTINO	4	2580	f	1	\N	\N
20770	PUEBLO CARLOS SAUVERAN	4	2581	f	1	\N	\N
20771	PUEBLO GAMBANDE	4	2627	f	1	\N	\N
20772	PUEBLO RIO TERCERO	4	2581	f	1	\N	\N
20773	SAN JOSE DEL SALTE	4	2563	f	1	\N	\N
20774	DESVIO KILOMETRO 57	4	2625	f	1	\N	\N
20775	ANA ZUMARAN	4	5905	f	1	\N	\N
20776	BARRIO BELGRANO	4	2550	f	1	\N	\N
20777	CAMPO GENERAL PAZ	4	2555	f	1	\N	\N
20778	CAMPO SOL DE MAYO	4	2679	f	1	\N	\N
20779	CAPILLA DE SAN ANTONIO	4	2559	f	1	\N	\N
20780	COLONIA BREMEN	4	2651	f	1	\N	\N
20781	COLONIA LA LEONCITA	4	2559	f	1	\N	\N
20782	COLONIA LA LOLA	4	2650	f	1	\N	\N
20783	COLONIA MASCHI	4	2559	f	1	\N	\N
20784	CORRAL DEL BAJO	4	5913	f	1	\N	\N
20785	CUATRO CAMINOS	4	2551	f	1	\N	\N
20786	EL PORVENIR	4	2651	f	1	\N	\N
20787	EL CARMEN	4	2550	f	1	\N	\N
20788	EL DORADO	4	2651	f	1	\N	\N
20789	EL FLORENTINO	4	5951	f	1	\N	\N
20790	EL OVERO	4	2563	f	1	\N	\N
20791	EL PARAISO	4	2559	f	1	\N	\N
20792	EL TRIANGULO	4	2572	f	1	\N	\N
20793	ESTACION BELL VILLE	4	2550	f	1	\N	\N
20794	GENERAL VIAMONTE	4	2671	f	1	\N	\N
20795	ISLETA NEGRA	4	2559	f	1	\N	\N
20796	LA CAJUELA	4	2563	f	1	\N	\N
20797	LA ITALIANA	4	2651	f	1	\N	\N
20798	LA ROSARINA	4	5951	f	1	\N	\N
20799	LA TIGRA	4	5949	f	1	\N	\N
20800	LAS LAGUNITAS	4	2568	f	1	\N	\N
20801	LAS MERCEDITAS	4	2572	f	1	\N	\N
20802	LAS OVERIAS	4	2559	f	1	\N	\N
20803	LAS PALMERAS	4	2559	f	1	\N	\N
20804	LOS MOLLES	4	2561	f	1	\N	\N
20805	LOS TASIS	4	2559	f	1	\N	\N
20806	LOS UCLES	4	2559	f	1	\N	\N
20807	MATACOS	4	2659	f	1	\N	\N
20808	MONTE CASTILLO	4	2563	f	1	\N	\N
20809	MONTE LE	4	2564	f	1	\N	\N
20810	OVERA NEGRA	4	5951	f	1	\N	\N
20811	PUEBLO VIEJO	4	2555	f	1	\N	\N
20812	SAN CARLOS	4	2572	f	1	\N	\N
20813	SAN JOSE	4	2563	f	1	\N	\N
20814	SAN MELITON	4	2664	f	1	\N	\N
20815	SAN PEDRO	4	2559	f	1	\N	\N
20816	SAN VICENTE	4	2550	f	1	\N	\N
20817	SANTA MARIA	4	2651	f	1	\N	\N
20818	SANTA ROSA	4	5913	f	1	\N	\N
20819	ATAHONA	4	5225	f	1	\N	\N
20820	COLONIA LA PIEDRA	4	5801	f	1	\N	\N
20821	MIRAMAR	4	5143	f	1	\N	\N
20822	PINAS	4	2572	f	1	\N	\N
20823	LA BARRANQUITA	4	5833	f	1	\N	\N
20824	LA BRIANZA	4	5848	f	1	\N	\N
20825	LA CALERA	4	5813	f	1	\N	\N
20826	9 DE JULIO	4	5272	f	1	\N	\N
20827	SAUCE DE LOS QUEVEDOS	4	5297	f	1	\N	\N
20828	AGUAS DE RAMON	4	5284	f	1	\N	\N
20829	TALA CA	4	5297	f	1	\N	\N
20830	TORO MUERTO	4	5295	f	1	\N	\N
20831	TRES CHA	4	5295	f	1	\N	\N
20832	CA	4	5291	f	1	\N	\N
20833	CERRO BOLA	4	5293	f	1	\N	\N
20834	VILLA TANINGA	4	5295	f	1	\N	\N
20835	VISO	4	5295	f	1	\N	\N
20836	CHA	4	5291	f	1	\N	\N
20837	CIENAGA DEL CORO	4	5289	f	1	\N	\N
20838	EL BARREAL	4	5270	f	1	\N	\N
20839	EL CHACHO	4	5272	f	1	\N	\N
20840	EL DURAZNO	4	5293	f	1	\N	\N
20841	EL MOYANO	4	5272	f	1	\N	\N
20842	EL RIO	4	5285	f	1	\N	\N
20843	EL RODEO	4	5291	f	1	\N	\N
20844	EL SAUCE	4	5289	f	1	\N	\N
20845	EL SUNCHAL	4	5291	f	1	\N	\N
20846	EL VALLESITO	4	5291	f	1	\N	\N
20847	ESTANCIA DE GUADALUPE	4	5291	f	1	\N	\N
20848	COLONIA LA MAGDALENA DE ORO	4	6132	f	1	\N	\N
20849	GUASAPAMPA	4	5285	f	1	\N	\N
20850	COLONIA LA PROVIDENCIA	4	6134	f	1	\N	\N
20851	LA ARGENTINA	4	5293	f	1	\N	\N
20852	COLONIA SANTA ANA	4	6123	f	1	\N	\N
20853	LA BISMUTINA	4	5291	f	1	\N	\N
20854	CURAPALIGUE	4	6120	f	1	\N	\N
20855	FRAY CAYETANO RODRIGUEZ	4	6120	f	1	\N	\N
20856	LA ESTANCIA	4	5291	f	1	\N	\N
20857	GAVILAN	4	6132	f	1	\N	\N
20858	LA PINTADA	4	5271	f	1	\N	\N
20859	GUARDIA VIEJA	4	6120	f	1	\N	\N
20860	LA PLAYA	4	5285	f	1	\N	\N
20861	JULIO ARGENTINO ROCA	4	6134	f	1	\N	\N
20862	LA RAMADA	4	6123	f	1	\N	\N
20863	LAS CHACRAS	4	5284	f	1	\N	\N
20864	LEGUIZAMON	4	6128	f	1	\N	\N
20865	LAS CORTADERAS	4	5293	f	1	\N	\N
20866	MIGUEL SALAS	4	6128	f	1	\N	\N
20867	LAS LATAS	4	5272	f	1	\N	\N
20868	RUIZ DIAZ DE GUZMAN	4	6120	f	1	\N	\N
20869	SALGUERO	4	6120	f	1	\N	\N
20870	LOS BARRIALES	4	5291	f	1	\N	\N
20871	SAN JOAQUIN	4	6123	f	1	\N	\N
20872	SANTA CLARA	4	6123	f	1	\N	\N
20873	OJO DE AGUA DE TOTOX	4	5293	f	1	\N	\N
20874	SANTA CRISTINA	4	6134	f	1	\N	\N
20875	MINA LA BISMUTINA	4	5291	f	1	\N	\N
20876	MIRAFLORES	4	5272	f	1	\N	\N
20877	MOGOTE VERDE	4	5291	f	1	\N	\N
20878	TACUREL	4	6123	f	1	\N	\N
20879	NINALQUIN	4	5291	f	1	\N	\N
20880	VIVERO	4	6128	f	1	\N	\N
20881	OJO DE AGUA	4	5293	f	1	\N	\N
20882	PAJONAL	4	5291	f	1	\N	\N
20883	PASO GRANDE	4	5291	f	1	\N	\N
20884	PIEDRAS ANCHAS	4	5291	f	1	\N	\N
20885	PIEDRITA BLANCA	4	5271	f	1	\N	\N
20886	POTRERO DE MARQUES	4	5297	f	1	\N	\N
20887	POZO DEL BARRIAL	4	5272	f	1	\N	\N
20888	POZO SECO	4	5285	f	1	\N	\N
20889	PUESTO DE VERA	4	5271	f	1	\N	\N
20890	RAMIREZ	4	5289	f	1	\N	\N
20891	RARA FORTUNA	4	5287	f	1	\N	\N
20892	AGUA DE TALA	4	5155	f	1	\N	\N
20893	RUMIACO	4	5289	f	1	\N	\N
20894	ALTO CASTRO	4	5182	f	1	\N	\N
20895	RUMIHUASI	4	5285	f	1	\N	\N
20896	ALTO DE SAN PEDRO	4	5174	f	1	\N	\N
20897	ANGOSTURA	4	5155	f	1	\N	\N
20898	EL SALTO	4	5282	f	1	\N	\N
20899	BATAN	4	5155	f	1	\N	\N
20900	SAPANSOTO	4	5291	f	1	\N	\N
20901	BOSQUE ALEGRE	4	5187	f	1	\N	\N
20902	BUEN RETIRO	4	5155	f	1	\N	\N
20903	LA CUCHILLA	16	3734	f	1	\N	\N
20904	CAJON DEL RIO	4	5184	f	1	\N	\N
20905	SIERRA DE ABREGU	4	5291	f	1	\N	\N
20906	CALABALUMBA	4	5282	f	1	\N	\N
20907	SIERRA DE LAS PAREDES	4	5291	f	1	\N	\N
20908	SUNCHAL	4	5291	f	1	\N	\N
20909	TALAINI	4	5291	f	1	\N	\N
20910	CA	4	5184	f	1	\N	\N
20911	TASACUNA	4	5284	f	1	\N	\N
20912	CASA NUEVA	4	5155	f	1	\N	\N
20913	TOSNO	4	5289	f	1	\N	\N
20914	CASA SERRANA HUERTA GRANDE	4	5175	f	1	\N	\N
20915	TOTORA GUASI	4	5284	f	1	\N	\N
20916	CASCADAS	4	5178	f	1	\N	\N
20917	TOTORITAS	4	5291	f	1	\N	\N
20918	TRES ESQUINAS	4	5291	f	1	\N	\N
20919	TRES LOMAS	4	5291	f	1	\N	\N
20920	CASSAFFOUSTH ESTACION FCGB	4	5149	f	1	\N	\N
20921	CHACHA DEL REY	4	5282	f	1	\N	\N
20922	CHARBONIER	4	5282	f	1	\N	\N
20923	COLONIA BANCO PCIA BS AS	4	5155	f	1	\N	\N
20924	COPINA	4	5153	f	1	\N	\N
20925	CUCHILLA NEVADA	4	5155	f	1	\N	\N
20926	ACOSTILLA	4	5871	f	1	\N	\N
20927	DIQUE LAS VAQUERIAS	4	5168	f	1	\N	\N
20928	BALDE DE LA ORILLA	4	5871	f	1	\N	\N
20929	DIQUE SAN ROQUE	4	5149	f	1	\N	\N
20930	DOLORES SAN ESTEBAN	4	5182	f	1	\N	\N
20931	BUENA VISTA	4	5295	f	1	\N	\N
20932	DOMINGO FUNES	4	5164	f	1	\N	\N
20933	CA	4	5299	f	1	\N	\N
20934	CA	4	5299	f	1	\N	\N
20935	DOS RIOS	4	5155	f	1	\N	\N
20936	EL AGUILA BLANCA	4	5184	f	1	\N	\N
20937	CASA BLANCA	4	5299	f	1	\N	\N
20938	EL CARRIZAL	4	5282	f	1	\N	\N
20939	CHAMICO	4	5299	f	1	\N	\N
20940	EL CUADRADO	4	5172	f	1	\N	\N
20941	CUCHILLO YACO	4	5295	f	1	\N	\N
20942	EL DURAZNO	4	5155	f	1	\N	\N
20943	EL PERCHEL	4	5166	f	1	\N	\N
20944	EL CARRIZAL	4	5299	f	1	\N	\N
20945	EL PERUEL	4	5155	f	1	\N	\N
20946	EL POTRERO	4	5295	f	1	\N	\N
20947	EL PILCADO	4	5155	f	1	\N	\N
20948	EL RINCON	4	5871	f	1	\N	\N
20949	EL PINGO	4	5178	f	1	\N	\N
20950	LA AGUADITA	4	5299	f	1	\N	\N
20951	EL POTRERO	4	5155	f	1	\N	\N
20952	EL PUENTE	4	5172	f	1	\N	\N
20953	EL VERGEL	4	5155	f	1	\N	\N
20954	LA CALERA	4	5297	f	1	\N	\N
20955	EL ZAPATO	4	5184	f	1	\N	\N
20956	ESCOBAS	4	5282	f	1	\N	\N
20957	ESTANCIA DOS RIOS	4	5155	f	1	\N	\N
20958	LA ESQUINA	4	5295	f	1	\N	\N
20959	GRUTA DE SAN ANTONIO	4	5172	f	1	\N	\N
20960	GUASTA	4	5155	f	1	\N	\N
20961	LA JARILLA	4	5871	f	1	\N	\N
20962	IRIGOYEN	4	5168	f	1	\N	\N
20963	KILOMETRO 579	4	5168	f	1	\N	\N
20964	LA MUDANA	4	5299	f	1	\N	\N
20965	KILOMETRO 592	4	5166	f	1	\N	\N
20966	KILOMETRO 608	4	5149	f	1	\N	\N
20967	LA CA	4	5155	f	1	\N	\N
20968	LA CANTERA	4	5168	f	1	\N	\N
20969	LA COSTA	4	5282	f	1	\N	\N
20970	LA PIEDRA MOVEDIZA	4	5184	f	1	\N	\N
20971	LA QUEBRADA	4	5172	f	1	\N	\N
20972	LA USINA	4	5168	f	1	\N	\N
20973	LAS CASITAS	4	5158	f	1	\N	\N
20974	LAS GEMELAS	4	5184	f	1	\N	\N
20975	LAS PAMPILLAS	4	5182	f	1	\N	\N
20976	LAS PLAYAS	4	5172	f	1	\N	\N
20977	LAS VAQUERIAS	4	5184	f	1	\N	\N
20978	LOS GIGANTES	4	5155	f	1	\N	\N
20979	LOS GUEVARA	4	5282	f	1	\N	\N
20980	LOS HELECHOS	4	5168	f	1	\N	\N
20981	LOS MOGOTES	4	5182	f	1	\N	\N
20982	LOS PAREDONES	4	5282	f	1	\N	\N
20983	LOS PUENTES	4	5158	f	1	\N	\N
20984	LOS TERRONES	4	5184	f	1	\N	\N
20985	MALLIN	4	5155	f	1	\N	\N
20986	MOLINARI	4	5166	f	1	\N	\N
20987	PAMPA DE OLAEN	4	5166	f	1	\N	\N
20988	PARQUE SIQUIMAN	4	5158	f	1	\N	\N
20989	PIEDRA GRANDE	4	5168	f	1	\N	\N
20990	PIEDRA MOVEDIZA	4	5174	f	1	\N	\N
20991	PIEDRAS BLANCAS	4	5174	f	1	\N	\N
20992	PIEDRAS GRANDES	4	5172	f	1	\N	\N
20993	PUNILLA	4	5184	f	1	\N	\N
20994	QUEBRADA DE LUNA	4	5282	f	1	\N	\N
20995	RIO GRANDE	4	5172	f	1	\N	\N
20996	SAN BUENAVENTURA	4	5164	f	1	\N	\N
20997	SAN IGNACIO	4	5182	f	1	\N	\N
20998	SAN JOSE	4	5166	f	1	\N	\N
20999	SAN ROQUE	4	5149	f	1	\N	\N
21000	SAN SALVADOR	4	5282	f	1	\N	\N
21001	LA PATRIA	4	5871	f	1	\N	\N
21002	LA SIERRITA	4	5297	f	1	\N	\N
21003	LA TABLADA	4	5299	f	1	\N	\N
21004	LAS CHACRAS	4	5297	f	1	\N	\N
21005	LAS CORTADERAS	4	5295	f	1	\N	\N
21006	SANTA ISABEL	4	5282	f	1	\N	\N
21007	SANTA ROSA	4	5166	f	1	\N	\N
21008	LAS OSCURAS	4	5871	f	1	\N	\N
21009	SANTA ROSA HUERTA GRANDE	4	5174	f	1	\N	\N
21010	LAS PALMAS	4	5299	f	1	\N	\N
21011	SAUCE ARRIBA	4	5182	f	1	\N	\N
21012	LAS ROSAS	4	5295	f	1	\N	\N
21013	SUNCHO HUICO	4	5184	f	1	\N	\N
21014	TANTI LOMAS	4	5155	f	1	\N	\N
21015	LOS DOS POZOS	4	5871	f	1	\N	\N
21016	TANTI NUEVO	4	5155	f	1	\N	\N
21017	URITORCO	4	5184	f	1	\N	\N
21018	LOS MEDANITOS	4	5871	f	1	\N	\N
21019	VILLA AHORA	4	5166	f	1	\N	\N
21020	MOGIGASTA	4	5891	f	1	\N	\N
21021	VILLA BUSTOS	4	5164	f	1	\N	\N
21022	PIEDRITAS ROSADAS	4	5295	f	1	\N	\N
21023	VILLA CAEIRO	4	5164	f	1	\N	\N
21024	PITOA	4	5295	f	1	\N	\N
21025	VILLA COSTA AZUL	4	5153	f	1	\N	\N
21026	POCHO	4	5299	f	1	\N	\N
21027	VILLA FLOR SERRANA	4	5155	f	1	\N	\N
21028	PUSISUNA	4	5299	f	1	\N	\N
21029	VILLA GRACIA	4	5153	f	1	\N	\N
21030	RIO HONDO	4	5297	f	1	\N	\N
21031	SAGRADA FAMILIA	4	5297	f	1	\N	\N
21032	VILLA INDEPENDENCIA	4	5153	f	1	\N	\N
21033	VILLA SUIZA ARGENTINA	4	5156	f	1	\N	\N
21034	EL VADO	4	5182	f	1	\N	\N
21035	VILLA CUESTA BLANCA	4	5153	f	1	\N	\N
21036	HOSPITAL FLIA DOMINGO FUNES	4	5165	f	1	\N	\N
21037	ALPA CORRAL	4	5801	f	1	\N	\N
21038	ALPAPUCA	4	5813	f	1	\N	\N
21039	ARROYO SANTA CATALINA	4	5825	f	1	\N	\N
21040	ARSENAL JOSE MARIA ROJAS	4	5825	f	1	\N	\N
21041	CAMPO DE LA TORRE	4	5801	f	1	\N	\N
21042	CAPILLA DE TEGUA	4	5813	f	1	\N	\N
21043	CHA	4	5829	f	1	\N	\N
21044	COLONIA LA ARGENTINA	4	6140	f	1	\N	\N
21045	COLONIA DEAN FUNES	4	5847	f	1	\N	\N
21046	COLONIA EL CARMEN PARAJE	4	5801	f	1	\N	\N
21047	COLONIA LA CARMENSITA	4	6141	f	1	\N	\N
21048	COLONIA LA CELESTINA	4	5847	f	1	\N	\N
21049	COLONIA ORCOVI	4	5841	f	1	\N	\N
21050	COLONIA PASO CARRIL	4	5801	f	1	\N	\N
21051	CUATRO VIENTOS	4	5801	f	1	\N	\N
21052	DOS LAGUNAS	4	5813	f	1	\N	\N
21053	EL BARREAL	4	5813	f	1	\N	\N
21054	EL BA	4	5801	f	1	\N	\N
21055	EL CANO	4	5821	f	1	\N	\N
21056	EL CHIQUILLAN	4	5813	f	1	\N	\N
21057	EL DURAZNITO	4	5801	f	1	\N	\N
21058	EL ESPINILLAL	4	5813	f	1	\N	\N
21059	EL POTOSI	4	5801	f	1	\N	\N
21060	EL TAMBO	4	5801	f	1	\N	\N
21061	ESPINILLO	4	5811	f	1	\N	\N
21062	ESTACION ACHIRAS	4	5831	f	1	\N	\N
21063	ESTACION PUNTA DE AGUA	4	5839	f	1	\N	\N
21064	FRAGUEYRO	4	5847	f	1	\N	\N
21065	GENERAL PUEYRREDON	4	6140	f	1	\N	\N
21066	GENERAL SOLER	4	6142	f	1	\N	\N
21067	GLORIALDO FERNANDEZ	4	5837	f	1	\N	\N
21068	GUINDAS	4	5821	f	1	\N	\N
21069	HOLMBERG	4	5825	f	1	\N	\N
21070	LA AGUADA	4	5801	f	1	\N	\N
21071	KILOMETRO 545	4	6142	f	1	\N	\N
21072	SANTA CATALINA	4	5221	f	1	\N	\N
21073	KILOMETRO 55	4	6121	f	1	\N	\N
21074	EL BALDECITO	4	5182	f	1	\N	\N
21075	LA PUERTA VILLA DE SOTO	4	5284	f	1	\N	\N
21076	SAN EUSEBIO	4	2561	f	1	\N	\N
21077	SANTA CECILIA	4	2561	f	1	\N	\N
21078	TRELEW	17	9100	f	1	\N	\N
21079	GENERAL RODRIGUEZ	2	1748	f	1	\N	\N
21080	LA FRATERNIDAD	2	1748	f	1	\N	\N
21081	LAS MALVINAS	2	1748	f	1	\N	\N
21082	EL GUADAL	23	9300	f	1	\N	\N
21083	AGUADA A PIQUE	23	9051	f	1	\N	\N
21084	AGUADA LA OVEJA	23	9051	f	1	\N	\N
21085	CERRO REDONDO	23	9051	f	1	\N	\N
21086	EL CHARA	23	9051	f	1	\N	\N
21087	LA AGUADA	23	9051	f	1	\N	\N
21088	LA ESTELA	23	9051	f	1	\N	\N
21089	LA VICTORIA	23	9051	f	1	\N	\N
21090	TRES PUNTAS	23	9051	f	1	\N	\N
21091	LEANDRO NICEFORO ALEM	23	9017	f	1	\N	\N
21092	LAGO BUENOS AIRES	23	9017	f	1	\N	\N
21093	CUEVA DE LAS MANOS	23	9017	f	1	\N	\N
21094	KILOMETRO 8	23	9050	f	1	\N	\N
21095	EL LORO	23	9051	f	1	\N	\N
21096	LA FECUNDIDAD	23	9051	f	1	\N	\N
21097	DESAMPARADOS	23	9053	f	1	\N	\N
21098	AGUADA ALEGRE	23	9310	f	1	\N	\N
21099	BAHIA LAURA	23	9310	f	1	\N	\N
21100	INGENIERO ATILIO CAPPA	23	9400	f	1	\N	\N
21101	CAMPAMENTO DOROTEA	23	9407	f	1	\N	\N
21102	ROSPENTEK AIKE	23	9407	f	1	\N	\N
21103	RIO CALAFATE	23	9405	f	1	\N	\N
21104	RIO MITRE	23	9405	f	1	\N	\N
21105	RIO FENIX	23	9040	f	1	\N	\N
21106	BAJO FUEGO	23	9310	f	1	\N	\N
21107	CA	23	9310	f	1	\N	\N
21108	PASO GREGORES	23	9050	f	1	\N	\N
21109	LAGO PUEYRREDON	23	9310	f	1	\N	\N
21110	LA PENINSULA	23	9311	f	1	\N	\N
21111	CA	23	9311	f	1	\N	\N
21112	CERRILLO	14	4336	f	1	\N	\N
21113	EL DIAMANTE	14	4336	f	1	\N	\N
21114	LOS HERRERAS	14	4336	f	1	\N	\N
21115	LOS MARCOS	14	4336	f	1	\N	\N
21116	SAN FELIX	14	4336	f	1	\N	\N
21117	SAN NICOLAS	14	4336	f	1	\N	\N
21118	SAN PEDRO	14	4336	f	1	\N	\N
21119	KILOMETRO 443	14	4350	f	1	\N	\N
21120	LA BALANZA	14	4350	f	1	\N	\N
21121	LA RECONQUISTA	14	4350	f	1	\N	\N
21122	LOTE 15	14	4350	f	1	\N	\N
21123	EL MISTOL	14	3752	f	1	\N	\N
21124	POZO COLORADO	14	3752	f	1	\N	\N
21125	QUEBRACHO PINTADO	14	3752	f	1	\N	\N
21126	CHA	14	4452	f	1	\N	\N
21127	CRUZ BAJADA	14	4452	f	1	\N	\N
21128	GUAYACAN	14	4452	f	1	\N	\N
21129	LAS PUERTAS	14	4452	f	1	\N	\N
21130	LOS COLORADOS	14	4452	f	1	\N	\N
21131	MERCEDES	14	4452	f	1	\N	\N
21132	MISTOLITO	14	4452	f	1	\N	\N
21133	PICOS DE AMOR	14	4452	f	1	\N	\N
21134	PICOS DE ARROZ	14	4452	f	1	\N	\N
21135	PLATERO	14	4452	f	1	\N	\N
21136	ROMA	14	4452	f	1	\N	\N
21137	SAN ISIDRO	14	4452	f	1	\N	\N
21138	TACIOJ	14	4452	f	1	\N	\N
21139	TACO ESQUINA	14	4452	f	1	\N	\N
21140	VINAL MACHO	14	4452	f	1	\N	\N
21141	VINALITO	14	4452	f	1	\N	\N
21142	AGUA DULCE	14	3766	f	1	\N	\N
21143	GUALAMBA	14	3766	f	1	\N	\N
21144	LA ESMERALDA	14	3760	f	1	\N	\N
21145	LAS FLORES	14	3766	f	1	\N	\N
21146	LOS POCITOS	14	3766	f	1	\N	\N
21147	LOTE 27 ESCUELA 286	14	3766	f	1	\N	\N
21148	KILOMETRO 450	14	3763	f	1	\N	\N
21149	OBRAJE MAILIN	14	3763	f	1	\N	\N
21150	BAJADITA	14	4208	f	1	\N	\N
21151	CODO	14	4208	f	1	\N	\N
21152	COLLERA HURCUNA	14	4208	f	1	\N	\N
21153	LOS ANGELES	14	4208	f	1	\N	\N
21154	PAAJ MUYO	14	4208	f	1	\N	\N
21155	PIRUITAS	14	4315	f	1	\N	\N
21156	SAN LUIS	14	4205	f	1	\N	\N
21157	SANTA ISABEL	14	4208	f	1	\N	\N
21158	SAUCES	14	4315	f	1	\N	\N
21159	SOL DE MAYO	14	4208	f	1	\N	\N
21160	TACO POZO	14	4208	f	1	\N	\N
21161	YACUCHIRI	14	4208	f	1	\N	\N
21162	ANCHANGA	14	4201	f	1	\N	\N
21163	ARAGONES	14	4201	f	1	\N	\N
21164	ARBOL SOLO	14	4201	f	1	\N	\N
21165	BREA PU	14	4201	f	1	\N	\N
21166	CANCINOS	14	4201	f	1	\N	\N
21167	CANDELARIA	14	4201	f	1	\N	\N
21168	CHUIQUI	14	4317	f	1	\N	\N
21169	COROPAMPA	14	4317	f	1	\N	\N
21170	EL CARMEN	14	4317	f	1	\N	\N
21171	EL DEAN	14	4317	f	1	\N	\N
21172	HOYON	14	4317	f	1	\N	\N
21173	HUACHANA	14	4317	f	1	\N	\N
21174	ISLA DE ARAGONES	14	4317	f	1	\N	\N
21175	KENTI TACO	14	4317	f	1	\N	\N
21176	LA DARSENA	14	4317	f	1	\N	\N
21177	LA ESQUINA	14	4317	f	1	\N	\N
21178	LA PERLITA	14	4317	f	1	\N	\N
21179	LEIVA	14	4317	f	1	\N	\N
21180	LEZCANOS	14	4317	f	1	\N	\N
21181	LOMITAS	14	4317	f	1	\N	\N
21182	LOS QUIROGA	14	4317	f	1	\N	\N
21183	MANOGASTA	14	4317	f	1	\N	\N
21184	MIRANDAS	14	4317	f	1	\N	\N
21185	POZO CERCADO	14	4317	f	1	\N	\N
21186	POZO GRANDE	14	4317	f	1	\N	\N
21187	PUENTE DEL SALADO	14	4317	f	1	\N	\N
21188	PUESTO DE DIAZ	14	4317	f	1	\N	\N
21189	RAMADITAS	14	4317	f	1	\N	\N
21190	RODEO DE SORIA	14	4317	f	1	\N	\N
21191	RODEO DE VALDEZ	14	4317	f	1	\N	\N
21192	SAN ANTONIO	14	4317	f	1	\N	\N
21193	SAN ANTONIO DE LOS CACERES	14	4317	f	1	\N	\N
21194	SAN CARLOS	14	4317	f	1	\N	\N
21195	SAN DIONISIO	14	4201	f	1	\N	\N
21196	SAN ISIDRO	14	4317	f	1	\N	\N
21197	SAN MARTIN	14	4317	f	1	\N	\N
21198	SANTA MARIA	14	4317	f	1	\N	\N
21199	SAUZAL	14	4317	f	1	\N	\N
21200	SIMBOL POZO	14	4201	f	1	\N	\N
21201	SOL DE MAYO	14	4315	f	1	\N	\N
21202	TIPIRO	14	4317	f	1	\N	\N
21203	EL DURAZNO	14	4187	f	1	\N	\N
21204	EL GRAMILLAR	14	4197	f	1	\N	\N
21205	ENSENADA	14	4197	f	1	\N	\N
21206	ISLA MOTA	14	4197	f	1	\N	\N
21207	LA LUNA	14	4187	f	1	\N	\N
21208	LA MARAVILLA	14	4197	f	1	\N	\N
21209	LA MELADA	14	4197	f	1	\N	\N
21210	LAS CHACRAS	14	4187	f	1	\N	\N
21211	LAS PUERTAS	14	4187	f	1	\N	\N
21212	MONTE POTRERO	14	4195	f	1	\N	\N
21213	MONTESINO	14	4187	f	1	\N	\N
21214	PIEDRA BUENA	14	4197	f	1	\N	\N
21215	SANTO DOMINGO	14	4197	f	1	\N	\N
21216	TRASLADO	14	4187	f	1	\N	\N
21217	QUEMADITO	14	4195	f	1	\N	\N
21218	KILOMETRO 645	14	4197	f	1	\N	\N
21219	KILOMETRO 651	14	4197	f	1	\N	\N
21220	SAN NICOLAS	14	4197	f	1	\N	\N
21221	SANTA ROSA	14	4197	f	1	\N	\N
21222	SE	14	4197	f	1	\N	\N
21223	LA FORTUNA	14	4220	f	1	\N	\N
21224	LAS ORELLANAS	14	4220	f	1	\N	\N
21225	LAS TIGRERAS	14	4220	f	1	\N	\N
21226	LOS QUEBRACHOS	14	4220	f	1	\N	\N
21227	LOS ROBLES	14	4220	f	1	\N	\N
21228	SALADILLO	14	4304	f	1	\N	\N
21229	SOTELOS	14	4304	f	1	\N	\N
21230	TUNALES	14	4220	f	1	\N	\N
21231	BANDERA BAJADA	14	4308	f	1	\N	\N
21232	BLANCA	14	4308	f	1	\N	\N
21233	CASILLA DEL MEDIO	14	4308	f	1	\N	\N
21234	EL CRECE	14	4308	f	1	\N	\N
21235	EL SALADILLO	14	4308	f	1	\N	\N
21236	HIGUERA CHAQUI	14	4308	f	1	\N	\N
21237	JANTA	14	4308	f	1	\N	\N
21238	LA BARROSA	14	4308	f	1	\N	\N
21239	LA FLORIDA	14	4308	f	1	\N	\N
21240	LA INVERNADA	14	4308	f	1	\N	\N
21241	LAS COLINAS	14	4308	f	1	\N	\N
21242	MIRCA	14	4308	f	1	\N	\N
21243	MORCILLO	14	4308	f	1	\N	\N
21244	PUMITAYOJ	14	4308	f	1	\N	\N
21245	SAN GUILLERMO	14	4308	f	1	\N	\N
21246	SAN IGNACIO	14	4308	f	1	\N	\N
21247	SAN PASCUAL	14	4308	f	1	\N	\N
21248	SAN SALVADOR	14	4308	f	1	\N	\N
21249	SANTA INES	14	4308	f	1	\N	\N
21250	TACO PUJIO	14	4308	f	1	\N	\N
21251	TOTORILLA NUEVO	14	4308	f	1	\N	\N
21252	TRAMO VEINTISEIS	14	4308	f	1	\N	\N
21253	TUSCA POZO	14	4308	f	1	\N	\N
21254	YANTA	14	4308	f	1	\N	\N
21255	MACO	14	4322	f	1	\N	\N
21256	MADERAS	14	4322	f	1	\N	\N
21257	REMANSITO	14	4322	f	1	\N	\N
21258	RIO DE GALLO	14	4322	f	1	\N	\N
21259	SAN CAYETANO	14	4322	f	1	\N	\N
21260	SAN VICENTE	14	4322	f	1	\N	\N
21261	SANTA ROSA	14	4322	f	1	\N	\N
21262	SEPULTURAS	14	4322	f	1	\N	\N
21263	TRANCAS	14	4322	f	1	\N	\N
21264	TRES CHA	14	4322	f	1	\N	\N
21265	VILA ISLA	14	4322	f	1	\N	\N
21266	ALTO POZO	14	4322	f	1	\N	\N
21267	ARDILES DE LA COSTA	14	4302	f	1	\N	\N
21268	COLONIAS	14	4322	f	1	\N	\N
21269	CORVALANES	14	4322	f	1	\N	\N
21270	EL CEBOLLIN	14	4322	f	1	\N	\N
21271	EL OJO DE AGUA	14	4322	f	1	\N	\N
21272	EL PUENTE	14	4322	f	1	\N	\N
21273	KISKA HURMANA	14	4322	f	1	\N	\N
21274	LA CA	14	4322	f	1	\N	\N
21275	LA COLONIA	14	4322	f	1	\N	\N
21276	LA CUARTEADA	14	4322	f	1	\N	\N
21277	LA FALDA	14	4322	f	1	\N	\N
21278	LA GERMANIA	14	4322	f	1	\N	\N
21279	LOMA NEGRA	14	4322	f	1	\N	\N
21280	LOS ALDERETE	14	4322	f	1	\N	\N
21281	LOS DIAZ	14	4322	f	1	\N	\N
21282	LOS DOCE QUEBRACHOS	14	4322	f	1	\N	\N
21283	LOS GALLARDOS	14	4322	f	1	\N	\N
21284	LOS GUERREROS	14	4322	f	1	\N	\N
21285	LOS HERREROS	14	4322	f	1	\N	\N
21286	LOS PUESTOS	14	4322	f	1	\N	\N
21287	LOS PUNTOS	14	4322	f	1	\N	\N
21288	PALERMO	14	4322	f	1	\N	\N
21289	QUISHCA	14	4322	f	1	\N	\N
21290	QUITA PUNCO	14	4322	f	1	\N	\N
21291	SAN ANDRES	14	4302	f	1	\N	\N
21292	SAN LORENZO	14	4322	f	1	\N	\N
21293	SAN MARTIN	14	4322	f	1	\N	\N
21294	SAN ROQUE	14	4322	f	1	\N	\N
21295	SANTA CRUZ	14	4322	f	1	\N	\N
21296	SANTA RITA	14	4322	f	1	\N	\N
21297	SAINQUEN PUNCO	14	4322	f	1	\N	\N
21298	SURI POZO	14	4322	f	1	\N	\N
21299	TAPERAS	14	4322	f	1	\N	\N
21300	ARBOLITOS	14	4322	f	1	\N	\N
21301	BUENA VISTA	14	4322	f	1	\N	\N
21302	CACHI	14	4322	f	1	\N	\N
21303	CAMPO VERDE	14	4322	f	1	\N	\N
21304	CANDELARIA	14	4322	f	1	\N	\N
21305	CAVADITO	14	4322	f	1	\N	\N
21306	CAVADO	14	4322	f	1	\N	\N
21307	EL AIBAL	14	4322	f	1	\N	\N
21308	EL CUELLO	14	4322	f	1	\N	\N
21309	EL VIZCACHERAL	14	4322	f	1	\N	\N
21310	JUME ESQUINA	14	4322	f	1	\N	\N
21311	LA BOTA	14	4322	f	1	\N	\N
21312	LA CRUZ	14	4322	f	1	\N	\N
21313	LA ESPERANZA	14	4322	f	1	\N	\N
21314	LA LOMA	14	4322	f	1	\N	\N
21315	LA PETRONILA	14	4322	f	1	\N	\N
21316	LA PRIMITIVA	14	4322	f	1	\N	\N
21317	LA RAMADA	14	4322	f	1	\N	\N
21318	LOMITAS	14	4322	f	1	\N	\N
21319	CA	14	4319	f	1	\N	\N
21320	CHILENO	14	4319	f	1	\N	\N
21321	GUERRA	14	4319	f	1	\N	\N
21322	LA PALOMA	14	4319	f	1	\N	\N
21323	LECHUZAS	14	4319	f	1	\N	\N
21324	MAL PASO	14	4319	f	1	\N	\N
21325	MISTOL POZO	14	4319	f	1	\N	\N
21326	PERALTA	14	4319	f	1	\N	\N
21327	SALADILLO	14	4319	f	1	\N	\N
21328	SANTA LUCIA	14	4319	f	1	\N	\N
21329	TACO TOTARAYOL	14	4319	f	1	\N	\N
21330	TAGAN	14	4319	f	1	\N	\N
21331	TIO ALTO	14	4319	f	1	\N	\N
21332	TOLOZAS	14	4319	f	1	\N	\N
21333	TOROPAN	14	4319	f	1	\N	\N
21334	TOTORA	14	4319	f	1	\N	\N
21335	VARAS CUCHUNA	14	4319	f	1	\N	\N
21336	VERON	14	4319	f	1	\N	\N
21337	CARDAJAL	14	4321	f	1	\N	\N
21338	CHA	14	5257	f	1	\N	\N
21339	EL PUEBLITO	14	4321	f	1	\N	\N
21340	LA GOLONDRINA	14	4321	f	1	\N	\N
21341	LA GRINGA	14	4321	f	1	\N	\N
21342	LA GRITERIA	14	5257	f	1	\N	\N
21343	LA PAMPA	14	4321	f	1	\N	\N
21344	LA PROTEGIDA	14	4321	f	1	\N	\N
21345	LA PUERTA DEL MONTE	14	4321	f	1	\N	\N
21346	LOS CA	14	4321	f	1	\N	\N
21347	MANCHIN	14	4321	f	1	\N	\N
21348	NAVARRO	14	5257	f	1	\N	\N
21349	PALO A PIQUE	14	5257	f	1	\N	\N
21350	POLVAREDA	14	4319	f	1	\N	\N
21351	PORTALIS	14	4321	f	1	\N	\N
21352	POZO DEL MONTE	14	4321	f	1	\N	\N
21353	PUESTO DEL MEDIO	14	4321	f	1	\N	\N
21354	RAMA PASO	14	5257	f	1	\N	\N
21355	RAMADITA	14	4321	f	1	\N	\N
21356	RAMI YACU	14	4321	f	1	\N	\N
21357	REMANSOS	14	4321	f	1	\N	\N
21358	RUMI JACO	14	4321	f	1	\N	\N
21359	SAN NICOLAS	14	5257	f	1	\N	\N
21360	SANTA BRIGIDA	14	4321	f	1	\N	\N
21361	SANTA MARIA	14	4321	f	1	\N	\N
21362	AGUA CALIENTE	14	5251	f	1	\N	\N
21363	AGUA TURBIA	14	5251	f	1	\N	\N
21364	AGUADITA	14	5251	f	1	\N	\N
21365	AHI VEREMOS	14	5251	f	1	\N	\N
21366	ALPAPUCA	14	5251	f	1	\N	\N
21367	ANCOCHE	14	5251	f	1	\N	\N
21368	BAJO LAS PIEDRAS	14	5250	f	1	\N	\N
21369	CAJON	14	5250	f	1	\N	\N
21370	CAMPO ALEGRE	14	5251	f	1	\N	\N
21371	CHACRAS	14	5250	f	1	\N	\N
21372	CHILCA	14	5251	f	1	\N	\N
21373	CHUCHI	14	5251	f	1	\N	\N
21374	CORRALITO	14	5251	f	1	\N	\N
21375	EL ABRA	14	5251	f	1	\N	\N
21376	EL BAJO	14	5251	f	1	\N	\N
21377	EL CERRO	14	5251	f	1	\N	\N
21378	EL RODEO	14	5251	f	1	\N	\N
21379	GIBIALTO	14	5251	f	1	\N	\N
21380	GRAMILLAL	14	5251	f	1	\N	\N
21381	GUARDIA DE LA ESQUINA	14	5251	f	1	\N	\N
21382	HILUMAMPA	14	5251	f	1	\N	\N
21383	HORCOS TUCUCUNA	14	5250	f	1	\N	\N
21384	HUASCAN	14	5251	f	1	\N	\N
21385	JACIMAMPA	14	5250	f	1	\N	\N
21386	LA CALERA	14	5251	f	1	\N	\N
21387	LA CAPILLA	14	5251	f	1	\N	\N
21388	LA CUESTA	14	5251	f	1	\N	\N
21389	LA ESPERANZA	14	5251	f	1	\N	\N
21390	LA FLORIDA	14	5251	f	1	\N	\N
21391	LA PINTADA	14	5251	f	1	\N	\N
21392	LA PUERTA	14	5251	f	1	\N	\N
21393	LAS CIENAGAS	14	5251	f	1	\N	\N
21394	LAS COLONIAS	14	5250	f	1	\N	\N
21395	LAS FLORES	14	5251	f	1	\N	\N
21396	LAS LOMAS	14	5251	f	1	\N	\N
21397	LAS LOMITAS	14	5251	f	1	\N	\N
21398	LAS PARVAS	14	5251	f	1	\N	\N
21399	LAS ROSAS	14	5251	f	1	\N	\N
21400	LOMITAS	14	5251	f	1	\N	\N
21401	MISTOLES	14	5251	f	1	\N	\N
21402	MOLLES	14	5251	f	1	\N	\N
21403	NARANJITOS	14	5251	f	1	\N	\N
21404	PALERMO	14	5251	f	1	\N	\N
21405	PORTEZUELO	14	5251	f	1	\N	\N
21406	PUESTO	14	5251	f	1	\N	\N
21407	QUEBRACHITO	14	5251	f	1	\N	\N
21408	REMANSO	14	5251	f	1	\N	\N
21409	RETIRO	14	5251	f	1	\N	\N
21410	RINCON	14	5251	f	1	\N	\N
21411	ROSADA	14	5251	f	1	\N	\N
21412	RUMI HUASI	14	5251	f	1	\N	\N
21413	SAN LUIS	14	5251	f	1	\N	\N
21414	SANTA ANA	14	5250	f	1	\N	\N
21415	CORDOBA	4	5000	t	1	\N	\N
21416	SANTA MARIA	14	5251	f	1	\N	\N
21417	SANTA ROSA	14	5251	f	1	\N	\N
21418	SANTO DOMINGO CHICO	14	5251	f	1	\N	\N
21419	SIMBOLAR	14	5251	f	1	\N	\N
21420	WI	14	5250	f	1	\N	\N
21421	YUMAMPA	14	5251	f	1	\N	\N
21422	9 DE JULIO	14	5255	f	1	\N	\N
21423	BUENA ESPERANZA	14	5255	f	1	\N	\N
21424	CAMPO RICO	14	5250	f	1	\N	\N
21425	CHA	14	5250	f	1	\N	\N
21426	COLONIA MERCEDES	14	5255	f	1	\N	\N
21427	CORRAL DE CARCOS	14	5250	f	1	\N	\N
21428	CORRAL DEL REY	14	5250	f	1	\N	\N
21429	CUCHI CORRAL	14	5250	f	1	\N	\N
21430	EL AGUILA	14	5250	f	1	\N	\N
21431	EL ALGARROBO	14	5255	f	1	\N	\N
21432	EL ARBOL DE PIEDRA	14	5250	f	1	\N	\N
21433	EL ARBOLITO	14	5250	f	1	\N	\N
21434	EL BORDITO	14	5255	f	1	\N	\N
21435	EL CARMEN	14	5255	f	1	\N	\N
21436	EL DIAMANTE	14	5255	f	1	\N	\N
21437	EL FUERTE	14	5250	f	1	\N	\N
21438	EL PILAR	14	5250	f	1	\N	\N
21439	EL PORVENIR	14	5250	f	1	\N	\N
21440	EL UNCO	14	5250	f	1	\N	\N
21441	EL VI	14	5255	f	1	\N	\N
21442	LA CHILCA	14	5251	f	1	\N	\N
21443	LA GRANA	14	5255	f	1	\N	\N
21444	LA GRANADA	14	5255	f	1	\N	\N
21445	LA PALMA	14	5255	f	1	\N	\N
21446	LA PAMPA	14	5255	f	1	\N	\N
21447	LA SELVA	14	5255	f	1	\N	\N
21448	LA SOLEDAD	14	5250	f	1	\N	\N
21449	LA TRAMPA	14	5250	f	1	\N	\N
21450	LA TUSCA	14	5250	f	1	\N	\N
21451	LAGUNA DEL SUNCHO	14	5250	f	1	\N	\N
21452	LAGUNITAS	14	5255	f	1	\N	\N
21453	LAS CA	14	5250	f	1	\N	\N
21454	LAS CRUCES	14	5255	f	1	\N	\N
21455	LOS ARBOLITOS	14	5250	f	1	\N	\N
21456	LOS MOLLES	14	5250	f	1	\N	\N
21457	LOS REMANSOS	14	5250	f	1	\N	\N
21458	MANCHIN	14	5255	f	1	\N	\N
21459	MILAGRO	14	5255	f	1	\N	\N
21460	MIRAMONTE	14	5250	f	1	\N	\N
21461	MISTOL LOMA	14	5250	f	1	\N	\N
21462	MONTE VERDE	14	5255	f	1	\N	\N
21463	POZO DEL ALGARROBO	14	5255	f	1	\N	\N
21464	POZO DEL GARABATO	14	5255	f	1	\N	\N
21465	PRIMAVERA	14	5250	f	1	\N	\N
21466	PROGRESO DE JUME	14	5250	f	1	\N	\N
21467	PUESTO DE ARRIBA	14	5255	f	1	\N	\N
21468	PUESTO DEL MEDIO	14	5255	f	1	\N	\N
21469	PUNTA DEL AGUA	14	5255	f	1	\N	\N
21470	QUENTI TACO	14	5255	f	1	\N	\N
21471	REY VIEJO	14	5250	f	1	\N	\N
21472	SAN ANDRES	14	5250	f	1	\N	\N
21473	SAN FRANCISCO	14	5258	f	1	\N	\N
21474	SAN ISIDRO	14	5255	f	1	\N	\N
21475	SAN JORGE	14	5250	f	1	\N	\N
21476	SAN RAMON	14	5255	f	1	\N	\N
21477	SANTA ELENA	14	5250	f	1	\N	\N
21478	NEGRA MUERTA	14	5258	f	1	\N	\N
21479	SAN JAVIER	14	5258	f	1	\N	\N
21480	SAN PEDRO KILOMETRO 49	14	5258	f	1	\N	\N
21481	AIBAL	14	3740	f	1	\N	\N
21482	ALZA NUEVA	14	4353	f	1	\N	\N
21483	BELLA VISTA	14	3740	f	1	\N	\N
21484	CAMPO LIMPIO	14	3740	f	1	\N	\N
21485	CA	14	3740	f	1	\N	\N
21486	CARTAVIO	14	3740	f	1	\N	\N
21487	CELESTINA	14	4353	f	1	\N	\N
21488	COLONIA MEDIA	14	3740	f	1	\N	\N
21489	DOLORES	14	3740	f	1	\N	\N
21490	DOLORES CENTRAL	14	4353	f	1	\N	\N
21491	DOS HERMANAS	14	3740	f	1	\N	\N
21492	EL AIBALITO	14	3740	f	1	\N	\N
21493	EL BRAGADO	14	4353	f	1	\N	\N
21494	EL CRUCERO	14	3740	f	1	\N	\N
21495	EL DESCANSO	14	3740	f	1	\N	\N
21496	EL ROSARIO	14	4353	f	1	\N	\N
21497	JUNCAL GRANDE	14	3740	f	1	\N	\N
21498	LA LOMA	14	3740	f	1	\N	\N
21499	LOS PUENTES	14	3740	f	1	\N	\N
21500	MARAVILLA	14	3740	f	1	\N	\N
21501	MARIA	14	3740	f	1	\N	\N
21502	MERCEDES	14	4353	f	1	\N	\N
21503	MINERVA	14	3740	f	1	\N	\N
21504	NOGALES	14	3740	f	1	\N	\N
21505	NUEVA ALZA	14	4353	f	1	\N	\N
21506	PACIENCIA	14	4353	f	1	\N	\N
21507	PALOMAR	14	4353	f	1	\N	\N
21508	PAMPA POZO	14	4353	f	1	\N	\N
21509	PIRHUAS	14	3740	f	1	\N	\N
21510	PUESTO DE MENA	14	3740	f	1	\N	\N
21511	QUIS	14	4353	f	1	\N	\N
21512	REMANSITO	14	4353	f	1	\N	\N
21513	ROSARIO	14	4353	f	1	\N	\N
21514	RUMI	14	3740	f	1	\N	\N
21515	SAN FELIPE	14	4353	f	1	\N	\N
21516	SAN FRANCISCO	14	4353	f	1	\N	\N
21517	SAN ISIDRO	14	4353	f	1	\N	\N
21518	SAN JOSE	14	3740	f	1	\N	\N
21519	SAN LUIS	14	4353	f	1	\N	\N
21520	SAN MARTIN	14	4353	f	1	\N	\N
21521	SAN NICOLAS	14	3740	f	1	\N	\N
21522	SAN PEDRO	14	4353	f	1	\N	\N
21523	SAN RAMON	14	4353	f	1	\N	\N
21524	SAN ROQUE	14	4353	f	1	\N	\N
21525	SANTA LUCIA	14	4353	f	1	\N	\N
21526	SANTA MARIA	14	4353	f	1	\N	\N
21527	SANTA RITA	14	4353	f	1	\N	\N
21528	SANTO DOMINGO	14	4353	f	1	\N	\N
21529	TRINIDAD	14	4353	f	1	\N	\N
21530	UTURUNCO	14	4353	f	1	\N	\N
21531	VILLA GUA	14	3740	f	1	\N	\N
21532	DOS EULACIAS	14	3740	f	1	\N	\N
21533	EL FISCO	14	3740	f	1	\N	\N
21534	EL NOVENTA	14	3740	f	1	\N	\N
21535	EL TANQUE	14	3741	f	1	\N	\N
21536	GENOVEVA	14	3741	f	1	\N	\N
21537	KILOMETRO 719	14	3741	f	1	\N	\N
21538	LA CURVA	14	3741	f	1	\N	\N
21539	LA MARTA	14	3741	f	1	\N	\N
21540	LAS PORTE	14	3741	f	1	\N	\N
21541	LOS GATOS	14	3741	f	1	\N	\N
21542	LOS PECARIEL	14	3741	f	1	\N	\N
21543	LOS PORTE	14	3741	f	1	\N	\N
21544	LOTE F	14	3741	f	1	\N	\N
21545	MORAYOS	14	3741	f	1	\N	\N
21546	OCTAVIA	14	3741	f	1	\N	\N
21547	SAN ALBERTO	14	3741	f	1	\N	\N
21548	SAN MIGUEL	14	3741	f	1	\N	\N
21549	SANTA ELENA	14	3741	f	1	\N	\N
21550	AGUA SALADA	14	3736	f	1	\N	\N
21551	CALDERON	14	3736	f	1	\N	\N
21552	CAMPO DEL INFIERNO	14	3736	f	1	\N	\N
21553	CAMPO EL ROSARIO	14	3736	f	1	\N	\N
21554	DOS REPRESAS	14	3736	f	1	\N	\N
21555	EL URUNDAY	14	3736	f	1	\N	\N
21556	EL VEINTE	14	3736	f	1	\N	\N
21557	ESTANCIA NUEVA ESPERANZA	14	3736	f	1	\N	\N
21558	HUCHUPAYANA	14	3736	f	1	\N	\N
21559	TACO FURA	14	3736	f	1	\N	\N
21560	CAMPO VERDE	14	4351	f	1	\N	\N
21561	EL CARMEN	14	4351	f	1	\N	\N
21562	EL PALOMAR	14	4351	f	1	\N	\N
21563	FLORESTA	14	4351	f	1	\N	\N
21564	HUACANITAS	14	4351	f	1	\N	\N
21565	KISKA LORO	14	4351	f	1	\N	\N
21566	LA POTOCHA	14	4351	f	1	\N	\N
21567	LOTE S	14	4351	f	1	\N	\N
21568	PUNTA DE RIELES	14	4351	f	1	\N	\N
21569	SEGUNDO POZO	14	4351	f	1	\N	\N
21570	SIMBOLAR	14	4351	f	1	\N	\N
21571	TABEANITA	14	4351	f	1	\N	\N
21572	TABIANA	14	4351	f	1	\N	\N
21573	VILLA FANNY	14	4351	f	1	\N	\N
21574	JUNIN	2	6000	f	1	\N	\N
21575	RIO GALLEGOS	23	9400	f	1	\N	\N
21576	VILLA SANTA ROSA	4	5133	f	1	\N	\N
21577	PARAJE MONTE GRANDE	9	5276	f	1	\N	\N
21578	BUTALON	20	8353	f	1	\N	\N
21579	FORTIN GUA	20	8353	f	1	\N	\N
21580	HUARACO	20	8353	f	1	\N	\N
21581	LOS CHACALES	20	8353	f	1	\N	\N
21582	LOS BOLILLOS	20	8353	f	1	\N	\N
21583	MANZANO AMARGO	20	8353	f	1	\N	\N
21584	FUERTE ALTO	10	4417	f	1	\N	\N
21585	LAS ARCAS	10	4417	f	1	\N	\N
21586	LAS TRANCAS	10	4417	f	1	\N	\N
21587	BARRIO PARABOLICA	10	4417	f	1	\N	\N
21588	FINCA BELGRANO	10	4415	f	1	\N	\N
21589	OJO DE AGUA	10	4415	f	1	\N	\N
21590	TONCO	10	4415	f	1	\N	\N
21591	VILLA MARIA	4	5900	f	1	\N	\N
21592	PILAR	2	1629	f	1	\N	\N
21593	ADROGUE	2	1846	f	1	\N	\N
21594	BURZACO	2	1852	f	1	\N	\N
21595	CLAYPOLE	2	1849	f	1	\N	\N
21596	GLEW	2	1856	f	1	\N	\N
21597	JOSE MARMOL	2	1846	f	1	\N	\N
21598	LONGCHAMPS	2	1854	f	1	\N	\N
21599	MALVINAS ARGENTINAS	2	1846	f	1	\N	\N
21600	MINISTRO RIVADAVIA	2	1852	f	1	\N	\N
21601	RAFAEL CALZADA	2	1847	f	1	\N	\N
21602	SAN JOSE	2	1846	f	1	\N	\N
21603	SAN FRANCISCO SOLANO	2	1846	f	1	\N	\N
21604	LUJAN	2	6700	f	1	\N	\N
21605	RIO CUARTO	4	5800	f	1	\N	\N
21606	INGENIERO WHITE	2	8103	f	1	\N	\N
21607	SAN PEDRO	14	5255	f	1	\N	\N
21608	BOCA DEL TIGRE	14	4306	f	1	\N	\N
21609	CASHICO	14	4306	f	1	\N	\N
21610	LA PLATA	2	1900	f	1	\N	\N
21611	CASILLA DEL MEDIO	14	4306	f	1	\N	\N
21612	ALARCON	14	2356	f	1	\N	\N
21613	CASARES	14	2354	f	1	\N	\N
21614	ARGENTINA	14	2354	f	1	\N	\N
21615	CHA	14	2354	f	1	\N	\N
21616	EL AIBAL	14	2354	f	1	\N	\N
21617	EL ASPIRANTE	14	2354	f	1	\N	\N
21618	EL OSO	14	2354	f	1	\N	\N
21619	EL UCLE	14	2354	f	1	\N	\N
21620	FORTIN LA VIUDA	14	2354	f	1	\N	\N
21621	KILOMETRO 735	14	2354	f	1	\N	\N
21622	KILOMETRO 764	14	2356	f	1	\N	\N
21623	LA BLANCA	14	2354	f	1	\N	\N
21624	LA CAROLINA	14	2354	f	1	\N	\N
21625	LA CENTELLA	14	2354	f	1	\N	\N
21626	LA ESMERALDA	14	2354	f	1	\N	\N
21627	LA RECOMPENSA	14	2354	f	1	\N	\N
21628	LAS PALMAS	14	2354	f	1	\N	\N
21629	MARAVILLA	14	2354	f	1	\N	\N
21630	NUEVA TRINIDAD	14	2354	f	1	\N	\N
21631	PALMAS	14	2354	f	1	\N	\N
21632	SAN SEBASTIAN	14	2354	f	1	\N	\N
21633	SANTA ANA	14	2354	f	1	\N	\N
21634	TRES LAGUNAS	14	2354	f	1	\N	\N
21635	TRES POZOS	14	2354	f	1	\N	\N
21636	AGUA BLANCA	14	3749	f	1	\N	\N
21637	AGUSTINA LIBARONA	14	3741	f	1	\N	\N
21638	CAMPO ALEGRE	14	3749	f	1	\N	\N
21639	CENTRAL DOLORES	14	3745	f	1	\N	\N
21640	CORONEL MANUEL LEONCIO RICO	14	3712	f	1	\N	\N
21641	CUQUERO	14	3749	f	1	\N	\N
21642	DOBLE TERO	14	3741	f	1	\N	\N
21643	DONADEU	14	3741	f	1	\N	\N
21644	DOS EULALIAS	14	3741	f	1	\N	\N
21645	EL CAMBIADO	14	3749	f	1	\N	\N
21646	EL COLMENAR	14	3749	f	1	\N	\N
21647	EL FISCO	14	3741	f	1	\N	\N
21648	EL NOVENTA	14	3741	f	1	\N	\N
21649	EL OSCURO	14	3749	f	1	\N	\N
21650	EL SETENTA	14	3062	f	1	\N	\N
21651	EL SIMBOL	14	3749	f	1	\N	\N
21652	EL TRASLADO	14	3749	f	1	\N	\N
21653	FLORIDA	14	3747	f	1	\N	\N
21654	VILLA HAZAN	14	3749	f	1	\N	\N
21655	KILOMETRO 1362	14	3712	f	1	\N	\N
21656	KILOMETRO 1380	14	3712	f	1	\N	\N
21657	KILOMETRO 1391	14	3712	f	1	\N	\N
21658	LA AMERICA	14	3747	f	1	\N	\N
21659	LA ARGENTINA	14	3749	f	1	\N	\N
21660	LA ARMONIA	14	3749	f	1	\N	\N
21661	LA FORTUNA	14	3747	f	1	\N	\N
21662	LA MANGA	14	4301	f	1	\N	\N
21663	LAS AGUILAS	14	3749	f	1	\N	\N
21664	LAS CARPAS	14	3747	f	1	\N	\N
21665	LAS PERFORACIONES	14	3712	f	1	\N	\N
21666	LOS CARRIZOS	14	3749	f	1	\N	\N
21667	MAIDANA	14	3749	f	1	\N	\N
21668	MOJON	14	4197	f	1	\N	\N
21669	MONTE VERDE	14	3747	f	1	\N	\N
21670	NUEVO LIBANO	14	3749	f	1	\N	\N
21671	NUEVO LUJAN	14	3749	f	1	\N	\N
21672	OBRAJE IRIONDO	14	3747	f	1	\N	\N
21673	POZO MUERTO	14	3747	f	1	\N	\N
21674	POZO SALADO	14	3747	f	1	\N	\N
21675	RIVADAVIA	14	3749	f	1	\N	\N
21676	CHANCHILLOS	14	4201	f	1	\N	\N
21677	SALADILLO	14	4301	f	1	\N	\N
21678	CHILQUITA I	14	4201	f	1	\N	\N
21679	LA CANCHA	17	9200	f	1	\N	\N
21680	SAN ANTONIO	14	3747	f	1	\N	\N
21681	CHUIQUI	14	4201	f	1	\N	\N
21682	NEGRA MUERTA	14	4201	f	1	\N	\N
21683	CORO ABRA	14	4336	f	1	\N	\N
21684	SAN ENRIQUE	14	4324	f	1	\N	\N
21685	COROPAMPA	14	4201	f	1	\N	\N
21686	PAAJ MUYO	14	4315	f	1	\N	\N
21687	SEPULTURA	14	4301	f	1	\N	\N
21688	YUNTA POZO	14	3747	f	1	\N	\N
21689	EL OJO DE AGUA	14	4302	f	1	\N	\N
21690	PINEDA	14	4317	f	1	\N	\N
21691	ZANJA	14	4301	f	1	\N	\N
21692	HUYAMAMPA	14	4336	f	1	\N	\N
21693	PUESTO DEL ROSARIO	14	4313	f	1	\N	\N
21694	JUMI POZO	14	4338	f	1	\N	\N
21695	ABRITA CHICA	14	4201	f	1	\N	\N
21696	KILOMETRO 645	14	4339	f	1	\N	\N
21697	REMANSITO	14	4317	f	1	\N	\N
21698	KILOMETRO 651	14	4339	f	1	\N	\N
21699	ABRITA GRANDE	14	4201	f	1	\N	\N
21700	LA AURORA	14	4336	f	1	\N	\N
21701	ANCOCHA	14	4201	f	1	\N	\N
21702	SAN LUIS	14	4315	f	1	\N	\N
21703	LA COLONIA	14	4302	f	1	\N	\N
21704	BAJADITA	14	4315	f	1	\N	\N
21705	LAS SALINAS	14	4300	f	1	\N	\N
21706	SANTA ISABEL	14	4315	f	1	\N	\N
21707	BOQUERON	14	4313	f	1	\N	\N
21708	LAS ZANJAS	14	4300	f	1	\N	\N
21709	SOCONCHO	14	4317	f	1	\N	\N
21710	LOMA NEGRA	14	4302	f	1	\N	\N
21711	BUENA VISTA	14	4201	f	1	\N	\N
21712	LOS GUERREROS	14	4302	f	1	\N	\N
21713	TACO POZO	14	4315	f	1	\N	\N
21714	MEDIA FLOR	14	4302	f	1	\N	\N
21715	CANEINOS	14	4201	f	1	\N	\N
21716	PALOS QUEMADOS	14	4336	f	1	\N	\N
21717	CHAUCHILLAS	14	4201	f	1	\N	\N
21718	PAMPA MAYO	14	4336	f	1	\N	\N
21719	CHILCA ALBARDON	14	4317	f	1	\N	\N
21720	PUESTO LOS MARCOS	14	4336	f	1	\N	\N
21721	CHILCAS LA LOMA	14	4201	f	1	\N	\N
21722	RUTA NACIONAL 34	14	4326	f	1	\N	\N
21723	CHILQUITA	14	4317	f	1	\N	\N
21724	TULUM	14	4313	f	1	\N	\N
21725	RUTA PROVINCIAL 11	14	4326	f	1	\N	\N
21726	RUTA PROVINCIAL 130	14	4326	f	1	\N	\N
21727	RUTA PROVINCIAL 17	14	4326	f	1	\N	\N
21728	YACUCHIRI	14	4315	f	1	\N	\N
21729	RUTA PROVINCIAL 40	14	4326	f	1	\N	\N
21730	CODO	14	4315	f	1	\N	\N
21731	RUTA PROVINCIAL 5	14	4326	f	1	\N	\N
21732	RUTA PROVINCIAL 8	14	4326	f	1	\N	\N
21733	CODO VIEJO	14	4315	f	1	\N	\N
21734	SAN ISIDRO	14	4338	f	1	\N	\N
21735	BAHIA LAPATAIA	24	9410	f	1	\N	\N
21736	COLLERA HUIRI	14	4317	f	1	\N	\N
21737	SAN NICOLAS	14	4339	f	1	\N	\N
21738	ESTANCIA HARBERTON	24	9410	f	1	\N	\N
21739	SAN PABLO	14	4338	f	1	\N	\N
21740	KILOMETRO 436	14	4317	f	1	\N	\N
21741	EL DORADO	14	4313	f	1	\N	\N
21742	SANTA ROSA	14	4339	f	1	\N	\N
21743	ESTACION ATAMISQUI	14	4315	f	1	\N	\N
21744	SE	14	4339	f	1	\N	\N
21745	GUANACO SOMBRIANA	14	4212	f	1	\N	\N
21746	HUAJIA	14	4318	f	1	\N	\N
21747	SIMBOL CA	14	4336	f	1	\N	\N
21748	LAGUNA	14	4203	f	1	\N	\N
21749	KILOMETRO 437	14	4313	f	1	\N	\N
21750	EL CABURE	14	3712	f	1	\N	\N
21751	TRAMO 20	14	4300	f	1	\N	\N
21752	DOLORES	14	4353	f	1	\N	\N
21753	DOS HERMANAS	14	4353	f	1	\N	\N
21754	EL 21	14	3745	f	1	\N	\N
21755	EL AIBAL	14	4354	f	1	\N	\N
21756	VALDIVIA	14	4300	f	1	\N	\N
21757	EL AIBALITO	14	4353	f	1	\N	\N
21758	EL CRUCERO	14	4353	f	1	\N	\N
21759	LA NORIA	14	4315	f	1	\N	\N
21760	EL NEGRITO	14	4353	f	1	\N	\N
21761	EL VIZCACHERAL	14	4354	f	1	\N	\N
21762	ESTANCIA LA INVERNADA	14	4353	f	1	\N	\N
21763	DON PIETRO	14	3064	f	1	\N	\N
21764	HUALO CANCANA	14	3745	f	1	\N	\N
21765	LA RESBALOSA	14	5250	f	1	\N	\N
21766	MACO YANDA	14	4206	f	1	\N	\N
21767	HUILLA CATINA	14	3745	f	1	\N	\N
21768	JUME ESQUINA	14	4354	f	1	\N	\N
21769	EL AGRICULTOR	14	3064	f	1	\N	\N
21770	MAGUITO	14	4206	f	1	\N	\N
21771	JUMIAL GRANDE	14	4353	f	1	\N	\N
21772	JUMIALITO	14	4353	f	1	\N	\N
21773	JUNCAL GRANDE	14	4353	f	1	\N	\N
21774	MAQUITA	14	4206	f	1	\N	\N
21775	LOS ANGELES	14	4315	f	1	\N	\N
21776	EL CANDELERO	14	3064	f	1	\N	\N
21777	KILOMETRO 613	14	4354	f	1	\N	\N
21778	LA BOTA	14	4354	f	1	\N	\N
21779	EL CERRITO MONTE QUEMADO	14	3714	f	1	\N	\N
21780	EL SIMBOL	14	3062	f	1	\N	\N
21781	LA CA	14	4354	f	1	\N	\N
21782	MAQUITIS	14	4206	f	1	\N	\N
21783	LA CHEJCHILLA	14	3745	f	1	\N	\N
21784	LOS MOLLARES	14	4317	f	1	\N	\N
21785	NANDA	14	4206	f	1	\N	\N
21786	LA CONCEPCION	14	4354	f	1	\N	\N
21787	EL CORRIDO	14	3749	f	1	\N	\N
21788	ISLA BAJA	14	3064	f	1	\N	\N
21789	NAQUITO	14	4206	f	1	\N	\N
21790	MEDELLIN	14	4313	f	1	\N	\N
21791	EL ROSARIO	14	3749	f	1	\N	\N
21792	PAMPA MUYOJ	14	4203	f	1	\N	\N
21793	HOSTERIA KAIKEN	24	9410	f	1	\N	\N
21794	LA ALEMANA	14	3064	f	1	\N	\N
21795	POZO NUEVO	14	5209	f	1	\N	\N
21796	LA DOLORES	14	3064	f	1	\N	\N
21797	EL VALLE	14	3749	f	1	\N	\N
21798	PUESTITO	14	4313	f	1	\N	\N
21799	EL VALLE DE ORIENTE	14	3749	f	1	\N	\N
21800	ASERRADERO ARROYO	24	9420	f	1	\N	\N
21801	GUARCAN	14	4301	f	1	\N	\N
21802	CABA	24	9420	f	1	\N	\N
21803	KILOMETRO 1210	14	3714	f	1	\N	\N
21804	AVE MARIA	14	4326	f	1	\N	\N
21805	PUESTO NUEVO	14	4203	f	1	\N	\N
21806	KILOMETRO 1255	14	3714	f	1	\N	\N
21807	BLANCA POZO	14	4332	f	1	\N	\N
21808	QUEBRACHO HERRADO	14	4206	f	1	\N	\N
21809	KILOMETRO 1314	14	3712	f	1	\N	\N
21810	REMES	14	4203	f	1	\N	\N
21811	CABO SAN PABLO	24	9420	f	1	\N	\N
21812	CAMPAMENTO CENTRAL YPF	24	9420	f	1	\N	\N
21813	KILOMETRO 1338	14	3712	f	1	\N	\N
21814	CAMPAMENTO LOS CHORRILLOS	24	9420	f	1	\N	\N
21815	COMISARIA RADMAN	24	9420	f	1	\N	\N
21816	BRACHO	14	4332	f	1	\N	\N
21817	LA CA	14	3749	f	1	\N	\N
21818	LAS PALOMITAS	14	4230	f	1	\N	\N
21819	LA ESPERANZA	14	3064	f	1	\N	\N
21820	BREALOJ	14	4328	f	1	\N	\N
21821	CALOJ	14	4326	f	1	\N	\N
21822	LAS TEJAS	14	4230	f	1	\N	\N
21823	LA EULALIA	14	3064	f	1	\N	\N
21824	LA DEFENSA	14	3749	f	1	\N	\N
21825	ESTACION AERONAVAL	24	9411	f	1	\N	\N
21826	LAS TRINCHERAS	14	4230	f	1	\N	\N
21827	CATORCE QUEBRACHOS	14	4201	f	1	\N	\N
21828	LA FRANCISCA	14	3064	f	1	\N	\N
21829	ESTACION OSN	24	9420	f	1	\N	\N
21830	LA ESPERANZA	14	3749	f	1	\N	\N
21831	COLLUN LIOJ	14	4324	f	1	\N	\N
21832	LOMITAS	14	4233	f	1	\N	\N
21833	LA HIEDRA	14	3064	f	1	\N	\N
21834	LA ESPERANZA	14	4354	f	1	\N	\N
21835	LA GUARDIA	14	4301	f	1	\N	\N
21836	LA INVERNADA	14	4353	f	1	\N	\N
21837	ESTANCIA AURELIA	24	9420	f	1	\N	\N
21838	LA ESMERALDA	14	3766	f	1	\N	\N
21839	LA LOMA	14	4301	f	1	\N	\N
21840	SAN ISIDRO	14	4206	f	1	\N	\N
21841	LA HUERTA	14	3064	f	1	\N	\N
21842	LA FIRMEZA	14	3714	f	1	\N	\N
21843	LA PRIMITIVA	14	4354	f	1	\N	\N
21844	LA RAMADA	14	4354	f	1	\N	\N
21845	ESTANCIA BUENOS AIRES	24	9420	f	1	\N	\N
21846	SAN LORENZO	14	4203	f	1	\N	\N
21847	LA PAMPA	14	3064	f	1	\N	\N
21848	ESTANCIA CARMEN	24	9420	f	1	\N	\N
21849	LA TAPA	14	4354	f	1	\N	\N
21850	LA UNION	14	3749	f	1	\N	\N
21851	LUJAN	14	4230	f	1	\N	\N
21852	ESTANCIA CAUCHICO	24	9420	f	1	\N	\N
21853	LIBANESA	14	4332	f	1	\N	\N
21854	LOMITAS	14	4354	f	1	\N	\N
21855	ESTANCIA COSTANCIA	24	9420	f	1	\N	\N
21856	SAN PEDRO	14	4206	f	1	\N	\N
21857	LOS PUENTES	14	4353	f	1	\N	\N
21858	ESTANCIA CULLEN	24	9420	f	1	\N	\N
21859	MACO	14	4354	f	1	\N	\N
21860	LA PANCHITA	14	3064	f	1	\N	\N
21861	ESTANCIA DOS HEMANAS	24	9420	f	1	\N	\N
21862	MADERAS	14	4354	f	1	\N	\N
21863	LA VIRTUD	14	3714	f	1	\N	\N
21864	MARAVILLA	14	4353	f	1	\N	\N
21865	ESTANCIA EL ROBLE	24	9420	f	1	\N	\N
21866	MAQUIJATA	14	4203	f	1	\N	\N
21867	MARIA	14	4353	f	1	\N	\N
21868	MAILIN	14	4328	f	1	\N	\N
21869	SANTA MARIA	14	4206	f	1	\N	\N
21870	ESTANCIA EL RODEO	24	9420	f	1	\N	\N
21871	MINERVA	14	4353	f	1	\N	\N
21872	NOGALES	14	4353	f	1	\N	\N
21873	ESTANCIA EL SALVADOR	24	9420	f	1	\N	\N
21874	LA ROSILLA	14	3064	f	1	\N	\N
21875	LOS MORTEROS	14	3712	f	1	\N	\N
21876	PIRHUAS	14	4353	f	1	\N	\N
21877	ESTANCIA GUAZU CUE	24	9420	f	1	\N	\N
21878	MARAVILLA	14	4203	f	1	\N	\N
21879	PASO GRANDE	14	4326	f	1	\N	\N
21880	SANTA ROSA	14	4206	f	1	\N	\N
21881	POZO CASTA	14	3745	f	1	\N	\N
21882	ESTANCIA HERMINITA	24	9420	f	1	\N	\N
21883	ESTANCIA INES	24	9420	f	1	\N	\N
21884	PUESTO DE MENA	14	4353	f	1	\N	\N
21885	ESTANCIA JOSE MENENDEZ	24	9420	f	1	\N	\N
21886	LA SIMONA	14	3064	f	1	\N	\N
21887	LOS PIRPINTOS	14	3712	f	1	\N	\N
21888	PUESTO DEL MEDIO	14	3745	f	1	\N	\N
21889	ESTANCIA LA CRIOLLA	24	9420	f	1	\N	\N
21890	MATE PAMPA	14	4203	f	1	\N	\N
21891	PASO MOSOJ	14	4324	f	1	\N	\N
21892	QUIMILIOJ	14	4353	f	1	\N	\N
21893	REMANSITO	14	4354	f	1	\N	\N
21894	RUMI	14	4353	f	1	\N	\N
21895	LA SUSANA	14	3064	f	1	\N	\N
21896	PERCAS	14	4324	f	1	\N	\N
21897	ESTANCIA LA FUEGUINA	24	9420	f	1	\N	\N
21898	LA TERESA	14	3064	f	1	\N	\N
21899	MONTE REDONDO	14	4230	f	1	\N	\N
21900	ESTANCIA LA INDIANA	24	9420	f	1	\N	\N
21901	ESTANCIA LA PORTE	24	9420	f	1	\N	\N
21902	LOS TIGRES	14	3712	f	1	\N	\N
21903	ESTANCIA LAS HIJAS	24	9420	f	1	\N	\N
21904	SANTA ROSA ARRAGA	14	4206	f	1	\N	\N
21905	ESTANCIA LAS VIOLETAS	24	9420	f	1	\N	\N
21906	LAS AGUADAS	14	3064	f	1	\N	\N
21907	ESTANCIA LAURA	24	9420	f	1	\N	\N
21908	MONTEAGUDO	14	4230	f	1	\N	\N
21909	POZO MARCADO	14	4326	f	1	\N	\N
21910	MARAVILLA	14	3749	f	1	\N	\N
21911	ESTANCIA LIBERTAD	24	9420	f	1	\N	\N
21912	SANTO DOMINGO	14	4206	f	1	\N	\N
21913	ESTANCIA LOS CERROS	24	9420	f	1	\N	\N
21914	ESTANCIA LOS FLAMENCOS	24	9420	f	1	\N	\N
21915	PUENTE NEGRO	14	4332	f	1	\N	\N
21916	ESTANCIA MARIA BEHETY	24	9420	f	1	\N	\N
21917	NUEVA ESPERANZA	14	3714	f	1	\N	\N
21918	ESTANCIA MARIA CRISTINA	24	9420	f	1	\N	\N
21919	SALADILLO	14	3745	f	1	\N	\N
21920	TALA POZO	14	4200	f	1	\N	\N
21921	SAN FELIPE	14	4353	f	1	\N	\N
21922	ONCAJAN	14	4233	f	1	\N	\N
21923	ESTANCIA MARIA LUISA	24	9420	f	1	\N	\N
21924	PUNTA CORRAL	14	4326	f	1	\N	\N
21925	UPIANITA	14	4200	f	1	\N	\N
21926	PAAJ POZO	14	3714	f	1	\N	\N
21927	SAN NICOLAS	14	4353	f	1	\N	\N
21928	SAN SALVADOR	14	4354	f	1	\N	\N
21929	ESTANCIA MARINA	24	9420	f	1	\N	\N
21930	SANTA MARIA	14	4353	f	1	\N	\N
21931	LAS GAMAS	14	3064	f	1	\N	\N
21932	ESTANCIA MIRAMONTE	24	9420	f	1	\N	\N
21933	PALERMO	14	3749	f	1	\N	\N
21934	ESTANCIA PIRINAICA	24	9420	f	1	\N	\N
21935	PALO LINDO	14	4230	f	1	\N	\N
21936	SANTO DOMINGO	14	4353	f	1	\N	\N
21937	SEPULTURAS	14	4354	f	1	\N	\N
21938	PARANA	14	3749	f	1	\N	\N
21939	ESTANCIA POLICARPO	24	9420	f	1	\N	\N
21940	TRANCAS	14	4354	f	1	\N	\N
21941	VILLA DE LA BARRANCA	14	4206	f	1	\N	\N
21942	ESTANCIA RIO CLARO	24	9420	f	1	\N	\N
21943	LOS PARAISOS	14	3064	f	1	\N	\N
21944	TRES CHA	14	4354	f	1	\N	\N
21945	TUSCA POZO	14	4353	f	1	\N	\N
21946	ESTANCIA RIO EWAN	24	9420	f	1	\N	\N
21947	ESTANCIA RIO IRIGOYEN	24	9420	f	1	\N	\N
21948	VILLA FIGUEROA	14	4353	f	1	\N	\N
21949	PUESTO CORDOBA	14	3712	f	1	\N	\N
21950	LOS TABLEROS	14	3062	f	1	\N	\N
21951	ESTANCIA RIVADAVIA	24	9420	f	1	\N	\N
21952	VILLA HUA	14	4301	f	1	\N	\N
21953	VILLA ZANJON	14	4206	f	1	\N	\N
21954	ESTANCIA ROLITO	24	9420	f	1	\N	\N
21955	VILLA TOLOJNA	14	4354	f	1	\N	\N
21956	ESTANCIA ROSITA	24	9420	f	1	\N	\N
21957	ESTANCIA RUBY	24	9420	f	1	\N	\N
21958	YACU HICHACUNA	14	4353	f	1	\N	\N
21959	NUEVA AURORA	14	3064	f	1	\N	\N
21960	SAN ANTONIO	14	4326	f	1	\N	\N
21961	YACU HURMANA	14	4354	f	1	\N	\N
21962	YANDA	14	4206	f	1	\N	\N
21963	SAN CARLOS	14	3749	f	1	\N	\N
21964	POZO DULCE	14	3062	f	1	\N	\N
21965	SAN JOSE DE FLORES	14	4324	f	1	\N	\N
21966	ESTANCIA SAN JOSE	24	9420	f	1	\N	\N
21967	SAN HORACIO	14	3712	f	1	\N	\N
21968	ESTANCIA SAN JULIO	24	9420	f	1	\N	\N
21969	LOS ROBLES	14	4304	f	1	\N	\N
21970	SAN JUAN	14	3749	f	1	\N	\N
21971	PALO PARADO	14	4230	f	1	\N	\N
21972	ESTANCIA SAN JUSTO	24	9420	f	1	\N	\N
21973	ESTANCIA SAN MARTIN	24	9420	f	1	\N	\N
21974	ESTANCIA SAN PABLO	24	9420	f	1	\N	\N
21975	ABRAS DEL MEDIO	14	4233	f	1	\N	\N
21976	ESTANCIA SANTA ANA	24	9420	f	1	\N	\N
21977	PARANA	14	5266	f	1	\N	\N
21978	ESTANCIA SARA	24	9420	f	1	\N	\N
21979	ESTANCIA TEPI	24	9420	f	1	\N	\N
21980	SANTA CATALINA	14	3064	f	1	\N	\N
21981	ESTANCIA VIAMONTE	24	9420	f	1	\N	\N
21982	MONTE POTRERO	14	4187	f	1	\N	\N
21983	ALTO ALEGRE	14	4233	f	1	\N	\N
21984	ESTANCIA DESPEDIDA	24	9420	f	1	\N	\N
21985	FRIGORIFICO CAP	24	9421	f	1	\N	\N
21986	LAGO KHAMI	24	9420	f	1	\N	\N
21987	SANTA CRUZ	14	4301	f	1	\N	\N
21988	ALTO BELLO	14	4203	f	1	\N	\N
21989	PUNTA MARIA	24	9420	f	1	\N	\N
21990	SUNCHITUYOJ	14	4332	f	1	\N	\N
21991	SELVA BLANCA	14	3064	f	1	\N	\N
21992	SECCION AVILES ESTANCIA SAN J	24	9420	f	1	\N	\N
21993	BAJO HONDO	14	4230	f	1	\N	\N
21994	PIEDRA BUENA	14	4187	f	1	\N	\N
21995	TRES LAGUNAS	14	3062	f	1	\N	\N
21996	POCITO DE LA LOMA	14	4233	f	1	\N	\N
21997	BUENOS AIRES	14	4230	f	1	\N	\N
21998	POZANCONES	14	4230	f	1	\N	\N
21999	TACO ATUN	14	4328	f	1	\N	\N
22000	POZO CERCADO	14	4203	f	1	\N	\N
22001	CA	14	4203	f	1	\N	\N
22002	TACON ESQUINA	14	4332	f	1	\N	\N
22003	CANARIO	14	4233	f	1	\N	\N
22004	POZO DEL CAMPO	14	4233	f	1	\N	\N
22005	CERRILLOS DE SAN ISIDRO	14	4230	f	1	\N	\N
22006	SANTA MARIA	14	3712	f	1	\N	\N
22007	PUEDA SER	14	4233	f	1	\N	\N
22008	BARRIO VILLA COHESA	14	4200	f	1	\N	\N
22009	PUERTA DEL CIELO	14	4203	f	1	\N	\N
22010	CAMPO GRANDE	14	4206	f	1	\N	\N
22011	PUESTO	14	4233	f	1	\N	\N
22012	CHA	14	4203	f	1	\N	\N
22013	CARDOZOS	14	4201	f	1	\N	\N
22014	QUEBRACHOS	14	4203	f	1	\N	\N
22015	SANTA ROSA COPO	14	3714	f	1	\N	\N
22016	LAS RAMADITAS	14	2357	f	1	\N	\N
22017	COSTA RICA	14	4206	f	1	\N	\N
22018	RODEITO	14	4233	f	1	\N	\N
22019	SAN FELIX	14	4187	f	1	\N	\N
22020	RODEO	14	4203	f	1	\N	\N
22021	TORO PAMPA	14	4452	f	1	\N	\N
22022	CHOYA	14	4233	f	1	\N	\N
22023	DIQUE LOS QUIROGA	14	4201	f	1	\N	\N
22024	SAN JAVIER	14	4184	f	1	\N	\N
22025	URUTAU	14	3714	f	1	\N	\N
22026	CORTADERA	14	4203	f	1	\N	\N
22027	VILLA MATOQUE	14	4452	f	1	\N	\N
22028	VINAL POZO	14	3749	f	1	\N	\N
22029	CUICHICA	14	4203	f	1	\N	\N
22030	DIVISADERO	14	4233	f	1	\N	\N
22031	EL BAJO	14	4233	f	1	\N	\N
22032	SAN PEDRO	14	4184	f	1	\N	\N
22033	SANTO DOMINGO	14	4187	f	1	\N	\N
22034	SAN ANTONIO DE LAS FLORES	14	4233	f	1	\N	\N
22035	SAN CARLOS	14	4230	f	1	\N	\N
22036	SAN DELFIN	14	4233	f	1	\N	\N
22037	SUPERINTENDENTE LEDESMA	14	4184	f	1	\N	\N
22038	EL CARMEN	14	4201	f	1	\N	\N
22039	TACANAS	14	4184	f	1	\N	\N
22040	LAS VIBORITAS	14	2354	f	1	\N	\N
22041	EL DEAN	14	4201	f	1	\N	\N
22042	TRES CRUCES	14	4306	f	1	\N	\N
22043	MARTINEZ	14	2357	f	1	\N	\N
22044	INGENIERO EZCURRA	14	4206	f	1	\N	\N
22045	TRES FLORES	14	4184	f	1	\N	\N
22046	RETIRO	14	2357	f	1	\N	\N
22047	KILOMETRO 153	14	4206	f	1	\N	\N
22048	LA ESPERANZA	14	4206	f	1	\N	\N
22049	TUNALES	14	4304	f	1	\N	\N
22050	LA PORTE	14	4206	f	1	\N	\N
22051	SAN JUSTO	14	4203	f	1	\N	\N
22052	LA VUELTA	14	4206	f	1	\N	\N
22053	LAS FLORES	14	4206	f	1	\N	\N
22054	SAN MIGUEL	14	4233	f	1	\N	\N
22055	LOS QUIROGA	14	4206	f	1	\N	\N
22056	SAN PATRICIO	14	4230	f	1	\N	\N
22057	SANTA PAULA	14	2356	f	1	\N	\N
22058	YACO MISQUI	14	2357	f	1	\N	\N
22059	SAN JOSE DTO FIGUEROA	14	4353	f	1	\N	\N
22060	25 DE MAYO	14	4353	f	1	\N	\N
22061	SANTA MARIA DTO FIGUEROA	14	4354	f	1	\N	\N
22062	AEROLITO	14	3741	f	1	\N	\N
22063	SAN ROMANO	14	4233	f	1	\N	\N
22064	EL RAJO	14	4233	f	1	\N	\N
22065	SANTA LUCIA	14	4233	f	1	\N	\N
22066	BELLA VISTA	14	4205	f	1	\N	\N
22067	EL CHA	14	5260	f	1	\N	\N
22068	AIBAL	14	4353	f	1	\N	\N
22069	SAYACO	14	4203	f	1	\N	\N
22070	EL ESCONDIDO	14	4230	f	1	\N	\N
22071	ARBOL BLANCO	14	3731	f	1	\N	\N
22072	SERRANO MUERTO	14	4230	f	1	\N	\N
22073	ARBOLITOS	14	4354	f	1	\N	\N
22074	BELTRAN LORETO	14	4205	f	1	\N	\N
22075	BELLA VISTA	14	4353	f	1	\N	\N
22076	SHISHI POZO	14	4205	f	1	\N	\N
22077	CAMPO DE AMOR	14	4205	f	1	\N	\N
22078	BUENA VISTA	14	4354	f	1	\N	\N
22079	CAMPO LIMPIO	14	4353	f	1	\N	\N
22080	SINCHI CA	14	4203	f	1	\N	\N
22081	CHIMPA MACHO	14	4313	f	1	\N	\N
22082	CAMPO VERDE	14	4354	f	1	\N	\N
22083	SOL DE MAYO	14	4203	f	1	\N	\N
22084	CA	14	4353	f	1	\N	\N
22085	ENVIDIA	14	4205	f	1	\N	\N
22086	SUNCHO POZO	14	4230	f	1	\N	\N
22087	QUILUMPA	14	3745	f	1	\N	\N
22088	CARTAVIO	14	4353	f	1	\N	\N
22089	SUNCHO PUJIO	14	4230	f	1	\N	\N
22090	ISLA VERDE	14	4313	f	1	\N	\N
22091	TACO QUINKA	14	4230	f	1	\N	\N
22092	ROVERSI	14	3736	f	1	\N	\N
22093	TRONCOS QUEMADOS	14	4230	f	1	\N	\N
22094	LA LAURA	14	4205	f	1	\N	\N
22095	25 DE MAYO DE BARNEGAS	14	4205	f	1	\N	\N
22096	CAVADITO	14	4354	f	1	\N	\N
22097	LAGUNA BLANCA	14	4313	f	1	\N	\N
22098	VILLA ADELA	14	4230	f	1	\N	\N
22099	VILLA ELVIRA	14	4203	f	1	\N	\N
22100	CAVADO	14	4354	f	1	\N	\N
22101	LAS DOS FLORES	14	4205	f	1	\N	\N
22102	YESO ALTO	14	4203	f	1	\N	\N
22103	COLONIA MEDIA	14	4353	f	1	\N	\N
22104	EL MILAGRO	14	4230	f	1	\N	\N
22105	LINTON	14	4313	f	1	\N	\N
22106	COLONIA SAN JUAN	14	4353	f	1	\N	\N
22107	CRUZ GRANDE	14	4354	f	1	\N	\N
22108	LOS RALOS	14	4205	f	1	\N	\N
22109	BARRIO OBRERO	14	3740	f	1	\N	\N
22110	SALDIVAR	14	3740	f	1	\N	\N
22111	PAMPA POZO	14	4205	f	1	\N	\N
22112	CEJOLAO	14	3741	f	1	\N	\N
22113	SAN ANTONIO	14	4353	f	1	\N	\N
22114	COLONIA ESPA	14	3740	f	1	\N	\N
22115	PORONGAL	14	4205	f	1	\N	\N
22116	RIO NAMBI	14	4208	f	1	\N	\N
22117	SAN CARLOS	14	4353	f	1	\N	\N
22118	SAN PABLO	14	4353	f	1	\N	\N
22119	EL ARBOLITO	14	3734	f	1	\N	\N
22120	ALTA GRACIA	14	4203	f	1	\N	\N
22121	SANTA JUSTINA	14	3740	f	1	\N	\N
22122	ARROYO TALA	14	4203	f	1	\N	\N
22123	BELGRANO	14	4203	f	1	\N	\N
22124	CABRA	14	4203	f	1	\N	\N
22125	EL BRAVO	14	3734	f	1	\N	\N
22126	CERRILLOS	14	4203	f	1	\N	\N
22127	CONZO	14	4203	f	1	\N	\N
22128	SANTA ROSA	14	4351	f	1	\N	\N
22129	ESCUELA 1050	14	4203	f	1	\N	\N
22130	SAN IGNACIO	14	4205	f	1	\N	\N
22131	EL HOYO	14	3745	f	1	\N	\N
22132	ESCUELA 20	14	4203	f	1	\N	\N
22133	ESCUELA 665	14	4203	f	1	\N	\N
22134	ESCUELA 708	14	4203	f	1	\N	\N
22135	STAYLE	14	4351	f	1	\N	\N
22136	FAMATINA	14	4203	f	1	\N	\N
22137	LA CALERA	14	4203	f	1	\N	\N
22138	LA ENSENADA	14	4203	f	1	\N	\N
22139	EL OJO DE AGUA	14	3740	f	1	\N	\N
22140	LAS CHACRAS	14	4203	f	1	\N	\N
22141	LAVALLE	14	4234	f	1	\N	\N
22142	SANTA ROSA DE CORONEL	14	4205	f	1	\N	\N
22143	SURIHUAYA	14	4351	f	1	\N	\N
22144	LUJAN	14	4203	f	1	\N	\N
22145	PALMA FLOR	14	4203	f	1	\N	\N
22146	PARANA	14	4203	f	1	\N	\N
22147	PIEDRITAS	14	4203	f	1	\N	\N
22148	PUERTA CHIQUITA	14	4203	f	1	\N	\N
22149	TRES MOJONES	14	3736	f	1	\N	\N
22150	SANTA CATALINA	14	4203	f	1	\N	\N
22151	SANTA ROSA	14	4203	f	1	\N	\N
22152	TIO POZO	14	4315	f	1	\N	\N
22153	SANTOS LUGARES	14	4203	f	1	\N	\N
22154	TRONCO JURAS	14	4203	f	1	\N	\N
22155	VILLA LA PUNTA	14	4203	f	1	\N	\N
22156	TRES POZOS	14	4351	f	1	\N	\N
22157	VILLA MERCEDES	14	4189	f	1	\N	\N
22158	VIZCACHERAL	14	4203	f	1	\N	\N
22159	TRES BAJADAS	14	4205	f	1	\N	\N
22160	VILLA BRANA	14	4351	f	1	\N	\N
22161	VILLA MATILDE	14	3740	f	1	\N	\N
22162	EL PERTIGO	14	4351	f	1	\N	\N
22163	EL HUAICO	14	2357	f	1	\N	\N
22164	VILLA YOLANDA	14	3743	f	1	\N	\N
22165	EL PRADO	14	3743	f	1	\N	\N
22166	ALGARROBO	14	5251	f	1	\N	\N
22167	ESTANCIA EL CARMEN	14	2357	f	1	\N	\N
22168	EL VEINTISIETE	14	3743	f	1	\N	\N
22169	ARGENTINA	14	3749	f	1	\N	\N
22170	LAS MOSTAZAS	14	2357	f	1	\N	\N
22171	AMBARGASTA	14	5251	f	1	\N	\N
22172	BAHIA BLANCA	14	3749	f	1	\N	\N
22173	ESTACION PAMPA MUYOJ	14	3743	f	1	\N	\N
22174	AMIMAN	14	5251	f	1	\N	\N
22175	BAJO GRANDE	14	4301	f	1	\N	\N
22176	EL RECREO	14	4230	f	1	\N	\N
22177	BELGICA	14	3712	f	1	\N	\N
22178	ESTANCIA LA ELSITA	14	3740	f	1	\N	\N
22179	AMOLADERAS	14	5255	f	1	\N	\N
22180	RIO SALADILLO	14	5250	f	1	\N	\N
22181	EL RINCON	14	4203	f	1	\N	\N
22182	BOTIJA	14	4452	f	1	\N	\N
22183	EL RODEO	14	4230	f	1	\N	\N
22184	EL ROSARIO	14	4230	f	1	\N	\N
22185	BAEZ	14	5255	f	1	\N	\N
22186	CAMPO ALEGRE	14	3749	f	1	\N	\N
22187	GRANADERO GATICA	14	3741	f	1	\N	\N
22188	EL TACIAL	14	4233	f	1	\N	\N
22189	CAMPO DEL AGUILA	14	3749	f	1	\N	\N
22190	BARRIALITO	14	5251	f	1	\N	\N
22191	EL TALA	14	4203	f	1	\N	\N
22192	CAMPO VERDE	14	3749	f	1	\N	\N
22193	HAASE	14	3741	f	1	\N	\N
22194	EL VEINTICINCO DE MAYO	14	4233	f	1	\N	\N
22195	CERRITO	14	5258	f	1	\N	\N
22196	ESCUELA 879	14	4230	f	1	\N	\N
22197	ESPERANZA	14	4233	f	1	\N	\N
22198	CHAINIMA	14	3749	f	1	\N	\N
22199	FAROL	14	4203	f	1	\N	\N
22200	HERNAN MEJIA MIRAVAL	14	3741	f	1	\N	\N
22201	FAVORINA	14	4203	f	1	\N	\N
22202	CHA	14	3749	f	1	\N	\N
22203	EL BARRIAL	14	5249	f	1	\N	\N
22204	SALINAS	14	5250	f	1	\N	\N
22205	JARDIN DE LAS DELICIAS	14	3740	f	1	\N	\N
22206	GUARDIA DEL NORTE	14	4203	f	1	\N	\N
22207	DESVIO KILOMETRO 1342	14	3712	f	1	\N	\N
22208	EL CACHI	14	5251	f	1	\N	\N
22209	ICHAGON	14	4203	f	1	\N	\N
22210	EL JUME	14	5250	f	1	\N	\N
22211	DOS VARONES	14	3749	f	1	\N	\N
22212	INTI HUASI	14	4230	f	1	\N	\N
22213	SAN JUAN	14	5258	f	1	\N	\N
22214	FIVIALTOS	14	5250	f	1	\N	\N
22215	KILOMETRO 606	14	3741	f	1	\N	\N
22216	EL CAJON	14	5250	f	1	\N	\N
22217	JUMEAL O JUMIAL	14	4230	f	1	\N	\N
22218	KILOMETRO 55	14	4205	f	1	\N	\N
22219	INTI HUASI	14	5250	f	1	\N	\N
22220	SANTO DOMINGO	14	5251	f	1	\N	\N
22221	KILOMETRO 10	14	4233	f	1	\N	\N
22222	KILOMETRO 694	14	3745	f	1	\N	\N
22223	EL CUARENTA Y NUEVE	14	5250	f	1	\N	\N
22224	LA ABRA	14	4237	f	1	\N	\N
22225	KILOMETRO 301	14	5255	f	1	\N	\N
22226	KILOMETRO 48	14	3740	f	1	\N	\N
22227	LA PUNTA	14	4203	f	1	\N	\N
22228	LA ABRA	14	5251	f	1	\N	\N
22229	LA AGUADITA	14	5251	f	1	\N	\N
22230	LA ARGENTINA	14	5251	f	1	\N	\N
22231	LA PALOMA	14	3736	f	1	\N	\N
22232	COLONIA ALPINA	14	2341	f	1	\N	\N
22233	LA PAMPA	14	3743	f	1	\N	\N
22234	SURI POZO	14	5251	f	1	\N	\N
22235	COLONIA GERALDINA	14	2341	f	1	\N	\N
22236	LAGUNA BAYA	14	3740	f	1	\N	\N
22237	COLONIA MACKINLAY	14	2354	f	1	\N	\N
22238	LAS RANDAS	14	4351	f	1	\N	\N
22239	CHILCA	14	5255	f	1	\N	\N
22240	LA GERALDINA	14	2341	f	1	\N	\N
22241	AGUA AMARGA	14	4197	f	1	\N	\N
22242	PALO NEGRO	14	2354	f	1	\N	\N
22243	AGUA AZUL	14	4189	f	1	\N	\N
22244	LAS LOMITAS	14	5255	f	1	\N	\N
22245	LOMITAS BLANCAS	14	5251	f	1	\N	\N
22246	LOS PORONGOS	14	2344	f	1	\N	\N
22247	AHI VEREMOS	14	4197	f	1	\N	\N
22248	LAS TINAJAS	14	4351	f	1	\N	\N
22249	LOS CRUCES	14	5255	f	1	\N	\N
22250	PORONGOS	14	4308	f	1	\N	\N
22251	LILO VIEJO	14	3745	f	1	\N	\N
22252	LOS PAREDONES	14	5253	f	1	\N	\N
22253	LINCHO	14	4350	f	1	\N	\N
22254	ALGARROBAL VIEJO	14	4197	f	1	\N	\N
22255	LOS POZOS	14	5250	f	1	\N	\N
22256	ARMONIA	14	4353	f	1	\N	\N
22257	OJO DE AGUA	14	5255	f	1	\N	\N
22258	LOS MILAGROS	14	3741	f	1	\N	\N
22259	OJO DE AGUA	14	5250	f	1	\N	\N
22260	BAGUAL MUERTO	14	4197	f	1	\N	\N
22261	LOS PENSAMIENTOS	14	3740	f	1	\N	\N
22262	ONCAN	14	5251	f	1	\N	\N
22263	LUJAN	14	4353	f	1	\N	\N
22264	BELGRANO	14	4197	f	1	\N	\N
22265	PAMPA GRANDE	14	5251	f	1	\N	\N
22266	BUEY MUERTO	14	4308	f	1	\N	\N
22267	MAGDALENA	14	3741	f	1	\N	\N
22268	BRANDAN	14	4197	f	1	\N	\N
22269	EL ROSARIO	14	4322	f	1	\N	\N
22270	PASO REDUCIDO	14	5250	f	1	\N	\N
22271	PARADA KILOMETRO 101	14	5250	f	1	\N	\N
22272	BUEN LUGAR	14	4197	f	1	\N	\N
22273	MILAGRO	14	3743	f	1	\N	\N
22274	HURITU HUASI	14	4354	f	1	\N	\N
22275	CAMPO AMARILLO	14	4189	f	1	\N	\N
22276	PIEDRA BLANCA	14	5258	f	1	\N	\N
22277	POZO GRANDE	14	5251	f	1	\N	\N
22278	INDUSTRIA NUEVA	14	4322	f	1	\N	\N
22279	MISTOL PAMPA	14	4351	f	1	\N	\N
22280	PUERTA DE LOS RIOS	14	5249	f	1	\N	\N
22281	JIMENEZ	14	4322	f	1	\N	\N
22282	MONTE ALTO	14	3743	f	1	\N	\N
22283	QUEBRACHAL	14	5251	f	1	\N	\N
22284	CHA	14	4197	f	1	\N	\N
22285	LA BREA	14	4354	f	1	\N	\N
22286	OBRAJE MARIA ANGELICA	14	3743	f	1	\N	\N
22287	OTUMPA	14	3741	f	1	\N	\N
22288	MILI	14	4312	f	1	\N	\N
22289	BAJO HONDO	14	4356	f	1	\N	\N
22290	CAMPO DEL CIELO	14	3736	f	1	\N	\N
22291	CASA ALTA	14	4356	f	1	\N	\N
22292	PALERMO	14	4350	f	1	\N	\N
22293	CHURQUI ESQUINA	14	4301	f	1	\N	\N
22294	CODO BAJADA	14	4350	f	1	\N	\N
22295	PAMPA MUYOJ	14	4351	f	1	\N	\N
22296	COLONIA PAZ	14	4356	f	1	\N	\N
22297	EL AIBAL	14	4356	f	1	\N	\N
22298	EL CANAL	14	4356	f	1	\N	\N
22299	EL CHINCHILLAR	14	4356	f	1	\N	\N
22300	EL COLORADO	14	3741	f	1	\N	\N
22301	COPO VIEJO	14	4189	f	1	\N	\N
22302	RIVADAVIA	14	4322	f	1	\N	\N
22303	EL DESCANSO	14	4353	f	1	\N	\N
22304	EL SALADILLO	14	4356	f	1	\N	\N
22305	PARAJE GAUNA	14	3740	f	1	\N	\N
22306	KILOMETRO 546	14	4350	f	1	\N	\N
22307	CORRAL QUEMADO	14	4197	f	1	\N	\N
22308	KILOMETRO 494	14	4356	f	1	\N	\N
22309	LA CRUZ	14	4354	f	1	\N	\N
22310	LAGUNILLA	14	4356	f	1	\N	\N
22311	LEDESMA	14	4356	f	1	\N	\N
22312	PATAY	14	3745	f	1	\N	\N
22313	LLAJTA MAUCA	14	4356	f	1	\N	\N
22314	LOJLO	14	4350	f	1	\N	\N
22315	LOTE 29	14	4356	f	1	\N	\N
22316	EL BALDE	14	4197	f	1	\N	\N
22317	MELERO	14	4356	f	1	\N	\N
22318	NASALO	14	3752	f	1	\N	\N
22319	PUMA	14	3740	f	1	\N	\N
22320	NOGE	14	3752	f	1	\N	\N
22321	NUEVA COLONIA	14	4353	f	1	\N	\N
22322	POZO DEL TOBA	14	3741	f	1	\N	\N
22323	TUSCA POZO	14	4322	f	1	\N	\N
22324	PUENTE BAJADA	14	4356	f	1	\N	\N
22325	PUNCO	14	4350	f	1	\N	\N
22326	EL BALDECITO	14	4197	f	1	\N	\N
22327	PUNA	14	3752	f	1	\N	\N
22328	RINCON ESPERANZA	14	4356	f	1	\N	\N
22329	ROLDAN	14	4356	f	1	\N	\N
22330	RUMIARCO	14	4415	f	1	\N	\N
22331	EL CAJON	14	4189	f	1	\N	\N
22332	SAN CARLOS	14	4350	f	1	\N	\N
22333	VILLA ROBLES	14	4301	f	1	\N	\N
22334	SAN LUIS	14	4351	f	1	\N	\N
22335	SAN MIGUEL DEL MATARA	14	4356	f	1	\N	\N
22336	SOLEDAD	14	4356	f	1	\N	\N
22337	TARUY	14	4356	f	1	\N	\N
22338	TIUN PUNCO	14	4356	f	1	\N	\N
22339	YASO	14	4322	f	1	\N	\N
22340	VILLA ESQUINA	14	4356	f	1	\N	\N
22341	YUCHAN	14	4351	f	1	\N	\N
22342	EL CAMBIADO	14	4187	f	1	\N	\N
22343	ANGA	14	4321	f	1	\N	\N
22344	BORDO PAMPA	14	4321	f	1	\N	\N
22345	LOMA GRANDE	14	4197	f	1	\N	\N
22346	EL DIABLO	14	4197	f	1	\N	\N
22347	JACIMAMPA	14	5251	f	1	\N	\N
22348	LOMAS BLANCAS	14	4197	f	1	\N	\N
22349	LOS CERROS	14	4189	f	1	\N	\N
22350	EL FLORIDO	14	4197	f	1	\N	\N
22351	LOS MOLLES	14	4189	f	1	\N	\N
22352	EL POTRERO	14	4197	f	1	\N	\N
22353	LOS MOYAS	14	4189	f	1	\N	\N
22354	MARAVILLA	14	4197	f	1	\N	\N
22355	EL QUEMADO	14	4197	f	1	\N	\N
22356	JUME	14	5253	f	1	\N	\N
22357	EL REAL	14	4197	f	1	\N	\N
22358	MASUMPA	14	4197	f	1	\N	\N
22359	KENTI TACKO	14	5253	f	1	\N	\N
22360	EL ROSARIO	14	4197	f	1	\N	\N
22361	MEDIA LUNA	14	4197	f	1	\N	\N
22362	MOLLEOJ	14	4197	f	1	\N	\N
22363	EL SALADILLO	14	4197	f	1	\N	\N
22364	MONTE QUEMADO	14	4195	f	1	\N	\N
22365	KILOMETRO 364	14	4321	f	1	\N	\N
22366	EL SAUCE	14	4197	f	1	\N	\N
22367	PALMA POZO	14	4301	f	1	\N	\N
22368	PAMPA POZO	14	4189	f	1	\N	\N
22369	LA CLEMIRA	14	5250	f	1	\N	\N
22370	GUANACUYOJ	14	4189	f	1	\N	\N
22371	PELUDO WARCUNA	14	4197	f	1	\N	\N
22372	LA GOLONDRINA	14	5257	f	1	\N	\N
22373	POZO BETBEDER	14	4189	f	1	\N	\N
22374	HAHUANCUYOS	14	4197	f	1	\N	\N
22375	LA GRINGA	14	5257	f	1	\N	\N
22376	CHARCO VIEJO	14	4306	f	1	\N	\N
22377	PUESTO DEL MEDIO	14	4197	f	1	\N	\N
22378	LA PAMPA	14	5257	f	1	\N	\N
22379	PUESTO DEL SIMBOL	14	4197	f	1	\N	\N
22380	PUESTO NUEVO	14	4197	f	1	\N	\N
22381	JUNALITO	14	4197	f	1	\N	\N
22382	LA AGUADA	14	4197	f	1	\N	\N
22383	QUEBRACHO COTO	14	4195	f	1	\N	\N
22384	EL ARBOLITO	14	4176	f	1	\N	\N
22385	LA ALOJA	14	4189	f	1	\N	\N
22386	LA PROTEGIDA	14	5257	f	1	\N	\N
22387	EL BAGUAL	14	4178	f	1	\N	\N
22388	LA BLANCA	14	4189	f	1	\N	\N
22389	EL BARRIAL	14	4301	f	1	\N	\N
22390	QUEBRADA ESQUINA	14	4197	f	1	\N	\N
22391	LA PUERTA DEL MONTE	14	5257	f	1	\N	\N
22392	LA CODICIA	14	4197	f	1	\N	\N
22393	EL FRAILE	14	4201	f	1	\N	\N
22394	RAPELLI	14	4189	f	1	\N	\N
22395	LA SOLEDAD	14	5255	f	1	\N	\N
22396	LA TRAMPA	14	5255	f	1	\N	\N
22397	EL PACARA	14	4178	f	1	\N	\N
22398	LA COSTOSA	14	4187	f	1	\N	\N
22399	LA TUSCA	14	5255	f	1	\N	\N
22400	LA FLORIDA	14	4197	f	1	\N	\N
22401	EL PERAL	14	4201	f	1	\N	\N
22402	LA YERBA	14	5253	f	1	\N	\N
22403	SAN CRISTOBAL	14	4197	f	1	\N	\N
22404	SAN GREGORIO	14	4197	f	1	\N	\N
22405	LA FRAGUA	14	4197	f	1	\N	\N
22406	HOYO CON AGUA	14	4201	f	1	\N	\N
22407	LAGUNA DEL SUNCHO	14	5255	f	1	\N	\N
22408	SAN ISIDRO	14	4197	f	1	\N	\N
22409	LA JULIANA	14	4189	f	1	\N	\N
22410	LAS CA	14	5255	f	1	\N	\N
22411	HOYON	14	4201	f	1	\N	\N
22412	LAS COLONIAS	14	5251	f	1	\N	\N
22413	HUACHANA	14	4201	f	1	\N	\N
22414	SANSIOJ	14	4197	f	1	\N	\N
22415	SANTA CRUZ	14	4197	f	1	\N	\N
22416	ISLA DE ARAGONES	14	4201	f	1	\N	\N
22417	LAS ISLAS	14	5255	f	1	\N	\N
22418	LA MESADA	14	4197	f	1	\N	\N
22419	SANTA FELISA	14	4197	f	1	\N	\N
22420	KENTI TACO	14	4201	f	1	\N	\N
22421	LAS TALAS	14	5250	f	1	\N	\N
22422	SANTA MARIA DE LAS CHACRAS	14	4189	f	1	\N	\N
22423	LIMACHE	14	5255	f	1	\N	\N
22424	LA TALA	14	4189	f	1	\N	\N
22425	LA DARSENA	14	4201	f	1	\N	\N
22426	LOS ARBOLITOS	14	5255	f	1	\N	\N
22427	SESTEADERO	14	4187	f	1	\N	\N
22428	LA DONOSA	14	4221	f	1	\N	\N
22429	SIETE ARBOLES	14	4197	f	1	\N	\N
22430	LOS CA	14	5257	f	1	\N	\N
22431	LA ESQUINA	14	4201	f	1	\N	\N
22432	LAS DELICIAS	14	4189	f	1	\N	\N
22433	7 DE ABRIL	14	4197	f	1	\N	\N
22434	LOS MOLLES	14	5255	f	1	\N	\N
22435	SIMBOL HUASI	14	4197	f	1	\N	\N
22436	LA FLORIDA	14	4201	f	1	\N	\N
22437	LAS LAJAS	14	4189	f	1	\N	\N
22438	LOS QUEBRACHOS	14	5253	f	1	\N	\N
22439	SIMBOL POZO	14	4189	f	1	\N	\N
22440	LA GRAMA	14	4201	f	1	\N	\N
22441	SIMBOLAR	14	4189	f	1	\N	\N
22442	LOS REMANSOS	14	5255	f	1	\N	\N
22443	LAS LOMAS	14	4189	f	1	\N	\N
22444	LA PERLITA	14	4201	f	1	\N	\N
22445	MANCHIN	14	5257	f	1	\N	\N
22446	LAS CANTINAS	14	4178	f	1	\N	\N
22447	LAS QUEBRADAS	14	4197	f	1	\N	\N
22448	MIRAMONTE	14	5255	f	1	\N	\N
22449	LAS PALMERAS	14	4220	f	1	\N	\N
22450	TACO BAJADA	14	4197	f	1	\N	\N
22451	MISTOL LOMA	14	5255	f	1	\N	\N
22452	TACO PUNCO	14	4189	f	1	\N	\N
22453	LIBERTAD	14	4189	f	1	\N	\N
22454	ARENALES	14	4187	f	1	\N	\N
22455	LEIVA	14	4201	f	1	\N	\N
22456	PASO DE OSCARES	14	5257	f	1	\N	\N
22457	TRES BAJOS	14	4197	f	1	\N	\N
22458	BLANCO POZO	14	4184	f	1	\N	\N
22459	EA LA VERDE	14	4184	f	1	\N	\N
22460	EL BOBADAL	14	4187	f	1	\N	\N
22461	LESCANOS	14	4201	f	1	\N	\N
22462	TRES QUEBRACHOS	14	4197	f	1	\N	\N
22463	POLVAREDAS	14	5257	f	1	\N	\N
22464	EL CHURQUI	14	4184	f	1	\N	\N
22465	EL FISCO DE FATIMA	14	3741	f	1	\N	\N
22466	LOMITAS	14	4201	f	1	\N	\N
22467	TRES VARONES	14	4189	f	1	\N	\N
22468	EL GRAMILLAR	14	4187	f	1	\N	\N
22469	EL PALOMAR	14	4186	f	1	\N	\N
22470	EL RINCON	14	4184	f	1	\N	\N
22471	ENSENADA	14	4187	f	1	\N	\N
22472	HUTURUNGO	14	4184	f	1	\N	\N
22473	LOS NU	14	4201	f	1	\N	\N
22474	TUNAS PUNCO	14	4203	f	1	\N	\N
22475	ISCA YACU	14	4184	f	1	\N	\N
22476	LOS QUIROGA	14	4201	f	1	\N	\N
22477	PORTALIS	14	5257	f	1	\N	\N
22478	VILLA MERCEDES	14	4189	f	1	\N	\N
22479	ISLA MOTA	14	4187	f	1	\N	\N
22480	LA MARAVILLA	14	4187	f	1	\N	\N
22481	LA MELADA	14	4187	f	1	\N	\N
22482	LAS CEJAS	14	4184	f	1	\N	\N
22483	POZO DEL MONTE	14	5257	f	1	\N	\N
22484	LAS TIGRERAS	14	4304	f	1	\N	\N
22485	LOS QUEBRACHOS	14	4304	f	1	\N	\N
22486	MANOGASTA	14	4201	f	1	\N	\N
22487	PRIMAVERA	14	5255	f	1	\N	\N
22488	YUCHANCITO	14	4189	f	1	\N	\N
22489	PROGRESO DE JUME	14	5255	f	1	\N	\N
22490	MIRANDAS	14	4201	f	1	\N	\N
22491	MONTE CRISTO	14	4201	f	1	\N	\N
22492	PUESTO DEL MEDIO	14	5257	f	1	\N	\N
22493	PALMA LARGA	14	4176	f	1	\N	\N
22494	RAMADITA	14	5257	f	1	\N	\N
22495	RAMI YACU	14	5257	f	1	\N	\N
22496	POLEO POZO	14	4306	f	1	\N	\N
22497	AGUA TURBIA	14	5251	f	1	\N	\N
22498	BAJO LAS PIEDRAS	14	5251	f	1	\N	\N
22499	RAMIREZ DE VELAZCO	14	5257	f	1	\N	\N
22500	POZO DEL ARBOLITO	14	4176	f	1	\N	\N
22501	REMANSOS	14	5257	f	1	\N	\N
22502	BELGRANO	14	5253	f	1	\N	\N
22503	CHILCA JULIANA	14	4319	f	1	\N	\N
22504	RETIRO	14	5257	f	1	\N	\N
22505	BUENA VISTA	14	5253	f	1	\N	\N
22506	POZUELOS	14	4306	f	1	\N	\N
22507	REY VIEJO	14	5255	f	1	\N	\N
22508	CAJON	14	5251	f	1	\N	\N
22509	CHIRA	14	4321	f	1	\N	\N
22510	RIO VIEJO	14	5253	f	1	\N	\N
22511	SOTELILLOS	14	4304	f	1	\N	\N
22512	CAMPO RICO	14	5255	f	1	\N	\N
22513	KILOMETRO 390	14	4321	f	1	\N	\N
22514	RUMI JACO	14	5257	f	1	\N	\N
22515	TINCO COLONIA	14	4221	f	1	\N	\N
22516	CARDAJAL	14	5257	f	1	\N	\N
22517	LA PALIZA	14	4321	f	1	\N	\N
22518	VINARA	14	4223	f	1	\N	\N
22519	LOS CERRILLOS	14	4319	f	1	\N	\N
22520	CHACRAS	14	5251	f	1	\N	\N
22521	CHA	14	5255	f	1	\N	\N
22522	SAN ANDRES	14	5255	f	1	\N	\N
22523	ISCA YACU SEMAUL	14	4184	f	1	\N	\N
22524	MALOTA	14	4321	f	1	\N	\N
22525	CORONEL FERNANDEZ	14	5255	f	1	\N	\N
22526	CORRAL DE CARCOS	14	5255	f	1	\N	\N
22527	PUENTE DEL SALADILLO	14	4319	f	1	\N	\N
22528	CORRAL DEL REY	14	5255	f	1	\N	\N
22529	CUCHI CORRAL	14	5255	f	1	\N	\N
22530	SAN FRANCISCO	14	5253	f	1	\N	\N
22531	EL ABRA	14	5251	f	1	\N	\N
22532	EL AGUILA	14	5255	f	1	\N	\N
22533	SAN JORGE	14	5255	f	1	\N	\N
22534	PUERTA DEL MONTE	14	5257	f	1	\N	\N
22535	EL ARBOL DE PIEDRA	14	5255	f	1	\N	\N
22536	EL ARBOLITO	14	5255	f	1	\N	\N
22537	QUIMILI PASO	14	4321	f	1	\N	\N
22538	SAN LORENZO	14	5253	f	1	\N	\N
22539	EL FUERTE	14	5255	f	1	\N	\N
22540	EL MISTOL	14	5253	f	1	\N	\N
22541	SAN MARTIN	14	5253	f	1	\N	\N
22542	EL PARAISO	14	5255	f	1	\N	\N
22543	EL PILAR	14	5255	f	1	\N	\N
22544	SABAGASTA	14	4319	f	1	\N	\N
22545	EL PORVENIR	14	5255	f	1	\N	\N
22546	VILLA SALAVINA	14	4319	f	1	\N	\N
22547	KILOMETRO 454	14	3766	f	1	\N	\N
22548	SAN NICOLAS	14	5253	f	1	\N	\N
22549	EL PUEBLITO	14	5257	f	1	\N	\N
22550	VACA HUMAN	14	4319	f	1	\N	\N
22551	EL UNCO	14	5255	f	1	\N	\N
22552	SAN RAMON QUEBRACHOS	14	5255	f	1	\N	\N
22553	KILOMETRO 477	14	3765	f	1	\N	\N
22554	EL VEINTICINCO	14	4233	f	1	\N	\N
22555	YACU HURMANA	14	4321	f	1	\N	\N
22556	SANTA ANA	14	5251	f	1	\N	\N
22557	KILOMETRO 433	14	3766	f	1	\N	\N
22558	EL VEINTICINCO SUMAMPA	14	5253	f	1	\N	\N
22559	LA LOMA	14	4354	f	1	\N	\N
22560	LA PAZ	14	4354	f	1	\N	\N
22561	HORCOS TUCUCUNA	14	5251	f	1	\N	\N
22562	SANTA BRIGIDA	14	5257	f	1	\N	\N
22563	LA PETRONILA	14	4354	f	1	\N	\N
22564	LA BALANZA	14	3765	f	1	\N	\N
22565	RIO DE GALLO	14	4354	f	1	\N	\N
22566	SANTA ELENA	14	5255	f	1	\N	\N
22567	SAN CAYETANO	14	4354	f	1	\N	\N
22568	SAN MARCOS	14	4324	f	1	\N	\N
22569	INGENIERO CARLOS CHRISTIERNSON	14	5257	f	1	\N	\N
22570	SAN VICENTE	14	4354	f	1	\N	\N
22571	VILLA ISLA	14	4354	f	1	\N	\N
22572	SANTA MARIA	14	5257	f	1	\N	\N
22573	VILLA MATARA	14	4356	f	1	\N	\N
22574	ABRITA	14	4206	f	1	\N	\N
22575	KILOMETRO 117	14	4206	f	1	\N	\N
22576	MORALES	14	4201	f	1	\N	\N
22577	NARANJITO	14	4201	f	1	\N	\N
22578	OVEJEROS	14	4201	f	1	\N	\N
22579	POCITOS	14	4201	f	1	\N	\N
22580	POZO CERCADO	14	4201	f	1	\N	\N
22581	POZO GRANDE	14	4201	f	1	\N	\N
22582	PUENTE DEL SALADO	14	4201	f	1	\N	\N
22583	PUESTO DE DIAZ	14	4201	f	1	\N	\N
22584	RAMADITAS	14	4201	f	1	\N	\N
22585	RODEO DE SORIA	14	4201	f	1	\N	\N
22586	RODEO DE VALDEZ	14	4201	f	1	\N	\N
22587	SAN ANTONIO	14	4201	f	1	\N	\N
22588	SAN ANTONIO DE LOS CACERES	14	4201	f	1	\N	\N
22589	SAN CARLOS	14	4201	f	1	\N	\N
22590	SAN DIONISIO	14	4201	f	1	\N	\N
22591	SAN MARTIN	14	4201	f	1	\N	\N
22592	SAN VICENTE	14	4206	f	1	\N	\N
22593	SANTA MARIA	14	4201	f	1	\N	\N
22594	SAUZAL	14	4201	f	1	\N	\N
22595	SILIPICA	14	4206	f	1	\N	\N
22596	SIMBOL	14	4206	f	1	\N	\N
22597	SIMBOL POZO	14	4201	f	1	\N	\N
22598	SOL DE MAYO	14	4201	f	1	\N	\N
22599	SUMAMAO	14	4201	f	1	\N	\N
22600	TIPIRO	14	4201	f	1	\N	\N
22601	LA HIGUERA	14	4206	f	1	\N	\N
22602	PUESTO DEL MEDIO	14	4200	f	1	\N	\N
22603	TORO HUMAN	14	4201	f	1	\N	\N
22604	VILLA JIMENEZ	14	4201	f	1	\N	\N
22605	ZANJON	14	4206	f	1	\N	\N
22606	BARRIO LA LE	14	3760	f	1	\N	\N
22607	BARRIO VILLA FERNANDEZ	14	3760	f	1	\N	\N
22608	CORONEL BARROS	14	3760	f	1	\N	\N
22609	EL TOBIANO	14	3064	f	1	\N	\N
22610	KILOMETRO 443 TABOADA	14	3765	f	1	\N	\N
22611	KILOMETRO 499	14	3752	f	1	\N	\N
22612	LA NENA	14	3765	f	1	\N	\N
22613	LA RECONQUISTA	14	3765	f	1	\N	\N
22614	LA SIMONA	14	3763	f	1	\N	\N
22615	LOS LINARES	14	3761	f	1	\N	\N
22616	LOTE 15	14	3760	f	1	\N	\N
22617	LOTE 42	14	3765	f	1	\N	\N
22618	SANTA ROSA	14	5257	f	1	\N	\N
22619	MIEL DE PALO	14	3761	f	1	\N	\N
22620	POZO HERRERA	14	3761	f	1	\N	\N
22621	PUNI TAJO	14	3760	f	1	\N	\N
22622	ATOJ POZO	14	4313	f	1	\N	\N
22623	BARRANCA COLORADA	14	4313	f	1	\N	\N
22624	BARRIAL ALTO	14	4313	f	1	\N	\N
22625	SANAVIRONES	14	3064	f	1	\N	\N
22626	BREA POZO VIEJO	14	4313	f	1	\N	\N
22627	SANTA ANA	14	3760	f	1	\N	\N
22628	CAZADORES	14	4324	f	1	\N	\N
22629	SIMBOL BAJO	14	3760	f	1	\N	\N
22630	TACA	14	3766	f	1	\N	\N
22631	CORASPINO	14	4324	f	1	\N	\N
22632	TOMAS YOUNG	14	3765	f	1	\N	\N
22633	EL BAJO	14	4324	f	1	\N	\N
22634	COLONIA PINTO	14	4313	f	1	\N	\N
22635	3 DE MARZO	14	3766	f	1	\N	\N
22636	TRES POZOS	14	3763	f	1	\N	\N
22637	EL PUENTE	14	4313	f	1	\N	\N
22638	GALLEGOS	14	4313	f	1	\N	\N
22639	VILLA ABREGU	14	3760	f	1	\N	\N
22640	LA CA	14	4313	f	1	\N	\N
22641	PERCHIL BAJO	14	4313	f	1	\N	\N
22642	PENAL PROVINCIAL	14	4313	f	1	\N	\N
22643	POZO MORO	14	4324	f	1	\N	\N
22644	POZO MOSOJ	14	4324	f	1	\N	\N
22645	ROBLES	14	4313	f	1	\N	\N
22646	SIEMPRE VERDE	14	5253	f	1	\N	\N
22647	TABOADA ESTACION	14	4324	f	1	\N	\N
22648	TACO HUACO	14	4324	f	1	\N	\N
22649	TACOYOJ	14	4313	f	1	\N	\N
22650	TALA POZO	14	4313	f	1	\N	\N
22651	TRES JAZMINES	14	4313	f	1	\N	\N
22652	VILLA NUEVA	14	4313	f	1	\N	\N
22653	SUMAMPA VIEJO	14	5253	f	1	\N	\N
22654	YACANO	14	4324	f	1	\N	\N
22655	TACO PALTA	14	5253	f	1	\N	\N
22656	TACO POZO	14	5255	f	1	\N	\N
22657	TENTI TACO	14	5255	f	1	\N	\N
22658	BLANCA	14	4324	f	1	\N	\N
22659	TRONCO QUEMADO	14	5253	f	1	\N	\N
22660	CACHI	14	4354	f	1	\N	\N
22661	VILLA QUEBRACHOS	14	5251	f	1	\N	\N
22662	CAMPO DEL CISNE	14	5255	f	1	\N	\N
22663	CANDELARIA	14	4354	f	1	\N	\N
22664	WI	14	5251	f	1	\N	\N
22665	CONCEPCION	14	4324	f	1	\N	\N
22666	YLUMAMPA	14	5250	f	1	\N	\N
22667	ACOS	14	4176	f	1	\N	\N
22668	EL CUELLO	14	4354	f	1	\N	\N
22669	AMICHA	14	4225	f	1	\N	\N
22670	EL EMPACHADO	14	4324	f	1	\N	\N
22671	LAS FLORES	14	4203	f	1	\N	\N
22672	MARCOS PAZ	2	1727	f	1	\N	\N
22673	MISION FRANCISCANA	10	4530	f	1	\N	\N
22674	EL CABRAL	7	4608	f	1	\N	\N
22675	EL ALGARROBAL	10	4448	f	1	\N	\N
22676	CHIVILCOY	2	6620	f	1	\N	\N
22677	RUMIHUASI	10	4419	f	1	\N	\N
22678	FINCA LA CHINA	10	4434	f	1	\N	\N
22679	MERCEDES	2	6600	f	1	\N	\N
22680	FRIAS	14	4230	f	1	\N	\N
22681	GUAMPACHA	14	4203	f	1	\N	\N
22682	ISLA MARTIN GARCIA	2	1601	f	1	\N	\N
22683	RIOS DE LOS COLCOLES	9	5385	f	1	\N	\N
22684	RIOS DE LAS MESADAS	9	5385	f	1	\N	\N
22685	GENERAL ROJO	2	2905	f	1	\N	\N
22686	VACA PASO	5	3461	f	1	\N	\N
22687	BELGRANO	19	3313	f	1	\N	\N
22688	CUARTA SECCION LOMAS	5	3461	f	1	\N	\N
22689	VILLA INTA	19	3313	f	1	\N	\N
22690	CAMPO SAN JUAN	19	3313	f	1	\N	\N
22691	ADOLFO J POMAR	19	3337	f	1	\N	\N
22692	FRIGO	19	3337	f	1	\N	\N
22693	MILAGRO	19	3337	f	1	\N	\N
22694	DORADITO	19	3337	f	1	\N	\N
22695	LOMA PORA	19	3337	f	1	\N	\N
22696	LAS FLORES	19	3338	f	1	\N	\N
22697	2 DE ABRIL	19	3338	f	1	\N	\N
22698	MARIANO MORENO	19	3338	f	1	\N	\N
22699	MANUEL BELGRANO	19	3338	f	1	\N	\N
22700	RINCON QUIROZ	5	3461	f	1	\N	\N
22701	EL LAPACHO	19	3338	f	1	\N	\N
22702	PICADA MANDARINA	19	3338	f	1	\N	\N
22703	KM 18	19	3338	f	1	\N	\N
22704	LECHUZA	19	3338	f	1	\N	\N
22705	17 DE AGOSTO	19	3338	f	1	\N	\N
22706	FRAY LUIS BELTRAN	19	3338	f	1	\N	\N
22707	VIRGEN DE LOURDES	19	3338	f	1	\N	\N
22708	LA BONITA	19	3338	f	1	\N	\N
22709	ITA PASO	5	3483	f	1	\N	\N
22710	COSTA CENISAL	5	3483	f	1	\N	\N
22711	COLONIA MOTA	5	3226	f	1	\N	\N
22712	FRAGA CUE	19	3353	f	1	\N	\N
22713	LAS BANANERAS	19	3353	f	1	\N	\N
22714	PIEDRITAS	5	3226	f	1	\N	\N
22715	LAS MANDARINAS	19	3353	f	1	\N	\N
22716	BUENA VISTA	5	3226	f	1	\N	\N
22717	LA VENTA	5	3226	f	1	\N	\N
22718	INDUMAR	19	3337	f	1	\N	\N
22719	INTEGRACION	19	3337	f	1	\N	\N
22720	JUAN DOMINGO PERON	19	3337	f	1	\N	\N
22721	SOL NACIENTE	19	3337	f	1	\N	\N
22722	CARRIL DE ANTA	19	3337	f	1	\N	\N
22723	RINCON	5	3409	f	1	\N	\N
22724	CASCUDA	19	3337	f	1	\N	\N
22725	LAPACHO	19	3337	f	1	\N	\N
22726	SAN JUAN	5	3409	f	1	\N	\N
22727	KM1228	19	3337	f	1	\N	\N
22728	KM 1230	19	3337	f	1	\N	\N
22729	KM 1246	19	3337	f	1	\N	\N
22730	KM 1247	19	3337	f	1	\N	\N
22731	JULUMAO	3	4740	f	1	\N	\N
22732	ZONA DELTA TIGRE	2	1649	f	1	\N	\N
22733	COSTA DEL ESTE	2	7108	f	1	\N	\N
22734	FINCA LA DOROTEA	4	5012	f	1	\N	\N
22735	CORONEL OLMEDO	4	5014	f	1	\N	\N
22736	ZONA DELTA ZARATE	2	2800	f	1	\N	\N
22737	ZONA DELTA CAMPANA	2	2804	f	1	\N	\N
22738	ZONA DELTA GUALEGUAYCHU	6	2820	f	1	\N	\N
22739	PACHECO DE MELO	4	6121	f	1	\N	\N
22740	NORDELTA	2	1670	f	1	\N	\N
22741	EL CHELFORO	2	7530	f	1	\N	\N
22742	LA PUNTA	12	5710	f	1	\N	\N
22743	PARAJE LA BAJADA	14	4300	f	1	\N	\N
22744	LA RIBERA	12	5734	f	1	\N	\N
22745	ANTINACO	3	5341	f	1	\N	\N
22746	SANTA LUCIA	9	5380	f	1	\N	\N
22747	AGUA DE CASTILLA	7	4651	f	1	\N	\N
22748	BELLA VISTA	3	4715	f	1	\N	\N
22749	SAN PEDRO DE SAN ALBERTO	4	5871	f	1	\N	\N
22750	VILLA SARMIENTO	16	3514	f	1	\N	\N
22751	LOS AGUDOS	15	4152	f	1	\N	\N
22752	EL POTRILLO	18	3636	f	1	\N	\N
22753	BASE CIENTIFICA TTE JUBANY	24	9411	f	1	\N	\N
22754	BASE ORCADAS	24	9411	f	1	\N	\N
22755	BASE BELGRANO 2	24	9411	f	1	\N	\N
22756	JUAREZ CELMAN	4	5145	f	1	\N	\N
22757	ISLAS SANDWICH DEL SUR	24	9411	f	1	\N	\N
22758	RAMON M CASTRO	20	8340	f	1	\N	\N
22759	OCTAVIO PICO	20	8319	f	1	\N	\N
22760	LA REFORMA	21	8201	f	1	\N	\N
22761	LAGUNA QUIROGA	21	8201	f	1	\N	\N
22762	MINAS CAPILLITAS	3	4740	f	1	\N	\N
22763	ONAGOITY	4	6227	f	1	\N	\N
22764	COLONIA 10 DE JULIO	4	2349	f	1	\N	\N
22765	LORO HUASI	3	4139	f	1	\N	\N
22766	LAMPASITO	3	4139	f	1	\N	\N
22767	LA VICTORIA	4	5231	f	1	\N	\N
22768	SAN AGUSTIN	5	3196	f	1	\N	\N
22769	LA LAGUNILLA	4	5825	f	1	\N	\N
22770	VILLA ERRECABORDE	19	3350	f	1	\N	\N
22771	VILLA ORTIZ PEREIRA	19	3358	f	1	\N	\N
22772	LA SANGA	7	4622	f	1	\N	\N
22773	EL DESCANSO	4	2434	f	1	\N	\N
22774	LA CORTADERA	4	2434	f	1	\N	\N
22775	PALMAR	5	3481	f	1	\N	\N
22776	CARRIZAL	9	5361	f	1	\N	\N
22777	SAN JOSE	5	3407	f	1	\N	\N
22778	SAN JOSE	5	3302	f	1	\N	\N
22779	COLONIA PUEBLO VIEJO	16	3531	f	1	\N	\N
22780	PUNTA DE AGUA	3	5345	f	1	\N	\N
22781	LOS OVEJEROS	14	4220	f	1	\N	\N
22782	VILLA VENTANA	2	8160	f	1	\N	\N
22783	COLONIA TA	16	3733	f	1	\N	\N
22784	COLONIA QUEBRACHALES	16	3733	f	1	\N	\N
22785	LA LEONOR	2	1814	f	1	\N	\N
22786	PARAJE FRA PAL	2	7530	f	1	\N	\N
22787	PARAJE SANTA ANA	2	7540	f	1	\N	\N
22788	SAN JOSE	13	3016	f	1	\N	\N
22789	PI	13	2119	f	1	\N	\N
22790	CRUZ DE CA	4	5287	f	1	\N	\N
22791	CIENAGA DE BRITOS	4	5297	f	1	\N	\N
22792	PUESTO EL ABRA	4	5284	f	1	\N	\N
22793	VILLA BERNA	4	5194	f	1	\N	\N
22794	VILLA ELISA	4	2594	f	1	\N	\N
22795	LAS JARILLAS	4	5871	f	1	\N	\N
22796	EL MEDANITO	4	5871	f	1	\N	\N
22797	SAN JERONIMO	4	5297	f	1	\N	\N
22798	LAS ALBAHACAS	4	5801	f	1	\N	\N
22799	MONTE DEL ROSARIO	4	5129	f	1	\N	\N
22800	LOS TALARES	4	5299	f	1	\N	\N
22801	ESTANCIA VIEJA	4	5152	f	1	\N	\N
22802	DESVIO EL VOLCAN	4	5299	f	1	\N	\N
22803	SAUCE ARRIBA	4	5871	f	1	\N	\N
22804	LOS CEDROS	4	5101	f	1	\N	\N
22805	COLONIA LAS PICHANAS	4	2433	f	1	\N	\N
22806	LA TOMA	4	5244	f	1	\N	\N
22807	EL BA	4	5244	f	1	\N	\N
22808	POZO NUEVO	4	5209	f	1	\N	\N
22809	VILLA LOS PATOS	4	2551	f	1	\N	\N
22810	LA CONCEPCION	4	5281	f	1	\N	\N
22811	VILLA CIUDAD PQUE LOS REARTES	4	5189	f	1	\N	\N
22812	LOS AMAYA	15	4174	f	1	\N	\N
22813	EL TIMBO VIEJO	15	4101	f	1	\N	\N
22814	COLONIA 4	15	4178	f	1	\N	\N
22815	CUATRO BOCAS	14	3061	f	1	\N	\N
22816	AHI VEREMOS	14	4452	f	1	\N	\N
22817	TOTORILLAS	14	4301	f	1	\N	\N
22818	EL ARENAL	14	4187	f	1	\N	\N
22819	SAN JOSE	14	4313	f	1	\N	\N
22820	REMEDIOS DE ESCALADA	14	4313	f	1	\N	\N
22821	VILLA NUEVA	14	4313	f	1	\N	\N
22822	VILLA VIEJA	14	4313	f	1	\N	\N
22823	ALBARDON	14	5253	f	1	\N	\N
22824	LOMA BLANCA	14	4321	f	1	\N	\N
22825	NUEVO LIBANO	14	4300	f	1	\N	\N
22826	TAPSO	14	4230	f	1	\N	\N
22827	VILLA RIVADAVIA	14	4233	f	1	\N	\N
22828	PALMITAS DE JEREZ	14	4301	f	1	\N	\N
22829	TRAMO 26	14	4300	f	1	\N	\N
22830	ISOQUI	5	3346	f	1	\N	\N
22831	COLONIA JUAN B CABRAL	5	3420	f	1	\N	\N
22832	JUAN DIAZ	5	3449	f	1	\N	\N
22833	CAMPO GRANDE	5	3401	f	1	\N	\N
22834	IBIRAY	5	3414	f	1	\N	\N
22835	OBISPO ZAPATA	11	5419	f	1	\N	\N
22836	CURA CO	20	8353	f	1	\N	\N
22837	HUANTRAICO	20	8353	f	1	\N	\N
22838	MALLIN DE LOS CABALLOS	20	8340	f	1	\N	\N
22839	LA PICAZA	20	8340	f	1	\N	\N
22840	LAGO PULMARI	20	8345	f	1	\N	\N
22841	LAGO 	20	8345	f	1	\N	\N
22842	COLLON CURA	20	8375	f	1	\N	\N
22843	QUEMQUEMTREU	20	8375	f	1	\N	\N
22844	ATREUCO	20	8371	f	1	\N	\N
22845	VILLA RINCON CHICO	20	8315	f	1	\N	\N
22846	MEDIA LUNA	20	8341	f	1	\N	\N
22847	SIERRA DE LOS QUINTEROS	9	5385	f	1	\N	\N
22848	QUEBRADA DE LOS CONDORES	9	5385	f	1	\N	\N
22849	SAN RAMON	9	5385	f	1	\N	\N
22850	EL RETAMAL	9	5385	f	1	\N	\N
22851	SAN ISIDRO	9	5471	f	1	\N	\N
22852	SANTA CRUZ	9	5471	f	1	\N	\N
22853	PUERTA DE CORRAL QUEMADO	3	4751	f	1	\N	\N
22854	SAN PEDRO	3	4723	f	1	\N	\N
22855	LAGUNA BLANCA	22	8417	f	1	\N	\N
22856	CUBANEA	22	8501	f	1	\N	\N
22857	LAS ISLETAS	12	5730	f	1	\N	\N
22858	LOMAS BLANCAS	12	5719	f	1	\N	\N
22859	CHIPISCU	12	5719	f	1	\N	\N
22860	LA ESQUINA	12	5759	f	1	\N	\N
22861	SAN JOSE DEL MORRO	12	5731	f	1	\N	\N
22862	PICHI MAHUIDA	21	8214	f	1	\N	\N
22863	COSTA URUGUAY NORTE	6	2821	f	1	\N	\N
22864	COLONIA BERTOZZI	6	3192	f	1	\N	\N
22865	COLONIA LA MARTA	6	3185	f	1	\N	\N
22866	TATUTI	6	3229	f	1	\N	\N
22867	COLONIA NUEVA NORTE	6	3265	f	1	\N	\N
22868	COLONIA NUEVA SUR	6	3265	f	1	\N	\N
22869	COLONIA 1 DE MAYO	6	3265	f	1	\N	\N
22870	ESTANCIA GRANDE	6	3201	f	1	\N	\N
22871	ISLETAS	6	3164	f	1	\N	\N
22872	ISLETAS NORTE	6	3164	f	1	\N	\N
22873	CA	6	3228	f	1	\N	\N
22874	COLONIA AYLMAN	6	3228	f	1	\N	\N
22875	COLONIA SAN LORENZO	6	3181	f	1	\N	\N
22876	EL GATO	6	3180	f	1	\N	\N
22877	LAMBARE	6	2841	f	1	\N	\N
22878	LAS COLONIAS	6	3254	f	1	\N	\N
22879	PUEBLO PRIMERO	6	3174	f	1	\N	\N
22880	CORRALES	6	3151	f	1	\N	\N
22881	COLONIA ADIVINOS	6	3142	f	1	\N	\N
22882	PUEBLO ILLIA	19	3337	f	1	\N	\N
22883	CAA YARI	19	3315	f	1	\N	\N
22884	COLONIA LA NUEVA	19	3364	f	1	\N	\N
22885	LA FLOR	19	3364	f	1	\N	\N
22886	COLONIA APARECIDA	19	3363	f	1	\N	\N
22887	COLONIA GENERAL PAZ	16	3530	f	1	\N	\N
22888	COLONIA LEANDRO N ALEM	16	3534	f	1	\N	\N
22889	LOTE 18 POZO COLORADO	16	3545	f	1	\N	\N
22890	ISLA GRAL BELGRANO	18	3610	f	1	\N	\N
22891	POSTA SANTA FE	18	3630	f	1	\N	\N
22892	PUNTA DE AGUA	18	3630	f	1	\N	\N
22893	PESCADO NEGRO	18	3636	f	1	\N	\N
22894	COLONIA EL RINCON	18	3601	f	1	\N	\N
22895	COLONIA JOSE M PAZ	18	3613	f	1	\N	\N
22896	EL RECODO	18	3611	f	1	\N	\N
22897	EL TUCUMANCITO	18	3636	f	1	\N	\N
22898	MISION EL QUEBRACHO	18	3636	f	1	\N	\N
22899	LAS PAJAS	2	7150	f	1	\N	\N
22900	EL BOQUERON	2	7150	f	1	\N	\N
22901	LA VERDE	2	7214	f	1	\N	\N
22902	CUARTEL II	2	7300	f	1	\N	\N
22903	LOS CHUCAROS	2	7263	f	1	\N	\N
22904	LA UNION	2	7160	f	1	\N	\N
22905	DANTAS	2	1987	f	1	\N	\N
22906	CUARTEL VII	2	6050	f	1	\N	\N
22907	CAMPO MAIPU	2	6013	f	1	\N	\N
22908	CUARTEL IV	2	6032	f	1	\N	\N
22909	CUARTEL V	2	6000	f	1	\N	\N
22910	EL CHAGUARAL	7	4500	f	1	\N	\N
22911	EL TURBIO	17	9210	f	1	\N	\N
22912	MISION SALESIANA M	24	9420	f	1	\N	\N
22913	COLONIA 4 DE COLOMBRES	15	4178	f	1	\N	\N
22914	SAN ALBERTO	2	7620	f	1	\N	\N
22915	EL CRUCE	2	7620	f	1	\N	\N
22916	PASO MARTINEZ	5	3401	f	1	\N	\N
22917	SAN IGNACIO	14	5250	f	1	\N	\N
22918	SAN IGNACIO P BLANCA	14	5258	f	1	\N	\N
22919	EL ESPINAL	10	4126	f	1	\N	\N
22920	LA MESADA GRANDE	10	4633	f	1	\N	\N
22921	LA MESADA CHICA	10	4633	f	1	\N	\N
22922	LAS VERTIENTES	10	4561	f	1	\N	\N
22923	SAN BERNARDO DE LAS ZORRAS	10	4409	f	1	\N	\N
22924	ABRA DE ARAGUYOC	10	4633	f	1	\N	\N
22925	ALTO LOS CARDALES	2	2814	f	1	\N	\N
22926	COLONIA EL SAUZAL	21	8201	f	1	\N	\N
22927	CASA DE PIEDRA	21	8201	f	1	\N	\N
22928	COLONIA CHICA	21	8201	f	1	\N	\N
22929	CERRO AGUA CALIENTE	7	4641	f	1	\N	\N
22930	AGUAS CALIENTES	7	4518	f	1	\N	\N
22931	ZONA CANGREJALES	2	8103	f	1	\N	\N
22932	EL ESTANQUITO	9	5301	f	1	\N	\N
22933	ALDEA SAN ANTONIO	6	3117	f	1	\N	\N
22934	LOS CEIBOS	6	3261	f	1	\N	\N
22935	DIQUE CHICO	4	5189	f	1	\N	\N
22936	COLAN CONHUE	22	8418	f	1	\N	\N
22937	SANTA MARIA NORTE	13	3011	f	1	\N	\N
22938	COLONIA TUNAS	6	3185	f	1	\N	\N
22939	SAN ROQUE	6	3228	f	1	\N	\N
22940	DIEGO LOPEZ	6	3180	f	1	\N	\N
22941	LOMA LIMPIA	6	3188	f	1	\N	\N
22942	PASO DUARTE	6	3181	f	1	\N	\N
22943	SANTA LUCIA	6	3183	f	1	\N	\N
22944	LAGUNA BENITEZ	6	3183	f	1	\N	\N
22945	MULAS GRANDES	6	3187	f	1	\N	\N
22946	ARROYO CLE	6	2841	f	1	\N	\N
22947	MONTE REDONDO	6	2840	f	1	\N	\N
22948	ESTAQUITAS	6	3191	f	1	\N	\N
22949	ESTACION RAICES	6	3241	f	1	\N	\N
22950	PICADA BERON	6	3190	f	1	\N	\N
22951	ARROYO CORRALITO	6	3122	f	1	\N	\N
22952	ARROYO PALO SECO	6	3133	f	1	\N	\N
22953	ARROYO MATURRANGO	6	3133	f	1	\N	\N
22954	CORANZULI	7	4643	f	1	\N	\N
22955	GENERAL URQUIZA	19	3326	f	1	\N	\N
22956	AGUADA SAN ROQUE	20	8305	f	1	\N	\N
22957	LA POSTA	2	7153	f	1	\N	\N
22958	SAN ANDRES	2	6551	f	1	\N	\N
22959	CUARTEL IV	2	7110	f	1	\N	\N
22960	SABBI	2	7303	f	1	\N	\N
22961	COSTA DEL TOBA	13	3553	f	1	\N	\N
22962	CANDELARIA	3	4231	f	1	\N	\N
22963	LAS VEGAS	8	5549	f	1	\N	\N
\.


--
-- Data for Name: failed_jobs; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.failed_jobs (id, uuid, connection, queue, payload, exception, failed_at) FROM stdin;
\.


--
-- Data for Name: files; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.files (id, file_path, file_name, mime_type, created_at, updated_at) FROM stdin;
1	products/hotel-room-1.jpg	hotel-room-1.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
2	products/hotel-room-2.jpg	hotel-room-2.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
3	products/hotel-suite-1.jpg	hotel-suite-1.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
4	products/hotel-exterior.jpg	hotel-exterior.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
5	products/hotel-breakfast.jpg	hotel-breakfast.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
6	products/hotel-pool.jpg	hotel-pool.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
7	products/hotel-spa.jpg	hotel-spa.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
8	products/hotel-room-3.jpg	hotel-room-3.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
9	products/hotel-lobby.jpg	hotel-lobby.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
10	products/hotel-view.jpg	hotel-view.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
11	products/restaurant-dish-1.jpg	restaurant-dish-1.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
12	products/restaurant-dish-2.jpg	restaurant-dish-2.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
13	products/restaurant-parrilla.jpg	restaurant-parrilla.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
14	products/restaurant-wine.jpg	restaurant-wine.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
15	products/restaurant-dessert.jpg	restaurant-dessert.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
16	products/restaurant-ambiente.jpg	restaurant-ambiente.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
17	products/restaurant-menu.jpg	restaurant-menu.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
18	products/restaurant-dish-3.jpg	restaurant-dish-3.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
19	products/restaurant-chef.jpg	restaurant-chef.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
20	products/restaurant-terrace.jpg	restaurant-terrace.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
21	products/tour-valley-1.jpg	tour-valley-1.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
22	products/tour-rafting.jpg	tour-rafting.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
23	products/tour-volcano.jpg	tour-volcano.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
24	products/tour-trekking.jpg	tour-trekking.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
25	products/tour-mountain.jpg	tour-mountain.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
26	products/tour-lake.jpg	tour-lake.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
27	products/tour-guide.jpg	tour-guide.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
28	products/tour-group.jpg	tour-group.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
29	products/tour-sunset.jpg	tour-sunset.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
30	products/tour-adventure.jpg	tour-adventure.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
31	products/hosteria-cabin-1.jpg	hosteria-cabin-1.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
32	products/hosteria-room-family.jpg	hosteria-room-family.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
33	products/hosteria-spa.jpg	hosteria-spa.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
34	products/hosteria-garden.jpg	hosteria-garden.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
35	products/hosteria-cabin-2.jpg	hosteria-cabin-2.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
36	products/hosteria-pool.jpg	hosteria-pool.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
37	products/hosteria-fireplace.jpg	hosteria-fireplace.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
38	products/hosteria-exterior.jpg	hosteria-exterior.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
39	products/hosteria-breakfast.jpg	hosteria-breakfast.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
40	products/hosteria-view.jpg	hosteria-view.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
41	products/car-compact.jpg	car-compact.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
42	products/car-suv.jpg	car-suv.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
43	products/car-pickup.jpg	car-pickup.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
44	products/car-sedan.jpg	car-sedan.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
45	products/car-4x4.jpg	car-4x4.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
46	products/car-van.jpg	car-van.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
47	products/car-premium.jpg	car-premium.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
48	products/car-economy.jpg	car-economy.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
49	products/car-minivan.jpg	car-minivan.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
50	products/car-luxury.jpg	car-luxury.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
51	products/llaollao-room-lake.jpg	llaollao-room-lake.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
52	products/llaollao-suite.jpg	llaollao-suite.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
53	products/llaollao-package.jpg	llaollao-package.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
54	products/llaollao-restaurant.jpg	llaollao-restaurant.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
55	products/llaollao-spa-1.jpg	llaollao-spa-1.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
56	products/llaollao-golf.jpg	llaollao-golf.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
57	products/llaollao-view.jpg	llaollao-view.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
58	products/llaollao-exterior.jpg	llaollao-exterior.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
59	products/llaollao-pool.jpg	llaollao-pool.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
60	products/llaollao-jacuzzi.jpg	llaollao-jacuzzi.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
61	products/chocolate-box-1.jpg	chocolate-box-1.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
62	products/chocolate-bar.jpg	chocolate-bar.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
63	products/chocolate-gift.jpg	chocolate-gift.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
64	products/chocolate-bonbons.jpg	chocolate-bonbons.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
65	products/chocolate-alfajor.jpg	chocolate-alfajor.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
66	products/chocolate-premium.jpg	chocolate-premium.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
67	products/chocolate-assorted.jpg	chocolate-assorted.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
68	products/chocolate-dark.jpg	chocolate-dark.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
69	products/chocolate-white.jpg	chocolate-white.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
70	products/chocolate-truffle.jpg	chocolate-truffle.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
71	products/ski-equipment.jpg	ski-equipment.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
72	products/snowboard-1.jpg	snowboard-1.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
73	products/ski-premium.jpg	ski-premium.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
74	products/ski-boots.jpg	ski-boots.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
75	products/ski-helmet.jpg	ski-helmet.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
76	products/snowboard-gear.jpg	snowboard-gear.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
77	products/ski-poles.jpg	ski-poles.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
78	products/ski-goggles.jpg	ski-goggles.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
79	products/ski-jacket.jpg	ski-jacket.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
80	products/ski-package.jpg	ski-package.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
81	products/excursion-circuito.jpg	excursion-circuito.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
82	products/excursion-boat.jpg	excursion-boat.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
83	products/excursion-frey.jpg	excursion-frey.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
84	products/excursion-mountain.jpg	excursion-mountain.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
85	products/excursion-lake.jpg	excursion-lake.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
86	products/excursion-forest.jpg	excursion-forest.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
87	products/excursion-catedral.jpg	excursion-catedral.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
88	products/excursion-tronador.jpg	excursion-tronador.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
89	products/excursion-arrayanes.jpg	excursion-arrayanes.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
90	products/excursion-sunset.jpg	excursion-sunset.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
91	products/gear-jacket-1.jpg	gear-jacket-1.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
92	products/gear-backpack.jpg	gear-backpack.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
93	products/gear-camping.jpg	gear-camping.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
94	products/gear-boots.jpg	gear-boots.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
95	products/gear-tent.jpg	gear-tent.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
96	products/gear-sleeping.jpg	gear-sleeping.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
97	products/gear-pants.jpg	gear-pants.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
98	products/gear-gloves.jpg	gear-gloves.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
99	products/gear-poles.jpg	gear-poles.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
100	products/gear-kit.jpg	gear-kit.jpg	image/jpeg	2025-12-02 23:53:45	2025-12-02 23:53:45
\.


--
-- Data for Name: invitations; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.invitations (id, email, role, token, used, created_at, updated_at, alfa_module_id) FROM stdin;
\.


--
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.invoices (id, total_price, invoice_id, buyer_person_id, seller_person_id, invoice_type, total_paid, original_price, business_discount_rate, business_discount_amount, business_expected_price, platform_markup_rate, platform_markup_amount, marketplace_discount_rate, marketplace_discount_amount, business_net_amount, platform_fee_amount, status, payment_status, issue_date, due_date, paid_at, cancelled_at, refunded_at, refund_reason, external_reference, description, service_period_start, service_period_end, business_id, agency_id, plan_id, currency, subtotal, tax_rate, tax_amount, billing_city_id, service_city_id, tax_compliant, invoice_number, fiscal_document_type, sent_at, viewed_at, reminder_count, last_reminder_at, payment_reminder_enabled, created_at, updated_at) FROM stdin;
1	1500.00	PLN-R1ZMH2W8	21	1	direct_plan_purchase	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	pending	pending	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	ARS	\N	\N	\N	\N	\N	f	\N	\N	\N	\N	0	\N	t	2025-11-26 18:37:07	2025-11-26 18:37:07
\.


--
-- Data for Name: market_products; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.market_products (id, product_id, user_id, price, status, created_at, updated_at, seller_type) FROM stdin;
\.


--
-- Data for Name: mercado_pago_invoices; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.mercado_pago_invoices (id, invoice_id, payment_id, status, status_detail, payment_type_id, payment_method_id, preference_id, external_reference, created_at, updated_at) FROM stdin;
1	1	134734096461	approved	accredited	account_money	account_money	35868193453	{"user_email":"client_21@alfas.com.ar","total_price":1500,"alfa_module_id":5,"city_id":12451,"starting_date":"2025-11-26","ending_date":"2025-12-02","plan_type":"external_purchase"}	2025-11-26 18:37:07	2025-11-26 18:37:07
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.migrations (id, migration, batch) FROM stdin;
1	2014_05_01_000000_create_states_table	1
2	2014_05_02_000000_create_cities_table	1
3	2014_05_03_000000_create_agencies_table	1
4	2014_08_09_000000_create_files_table	1
5	2014_08_10_000000_create_businesses_table	1
6	2014_09_10_000000_create_people_table	1
7	2014_10_12_000000_create_users_table	1
8	2014_10_12_100000_create_password_reset_tokens_table	1
9	2016_03_10_000639_create_products_table	1
10	2019_08_19_000000_create_failed_jobs_table	1
11	2019_12_14_000001_create_personal_access_tokens_table	1
12	2025_01_09_000001_create_neighborhoods_table	1
13	2025_01_09_000002_add_district_to_neighborhoods_table	1
14	2025_03_09_000555_create_invoices_table	1
15	2025_03_10_000646_create_purchases_table	1
16	2025_04_03_124629_create_plans_table	1
17	2025_04_27_120203_create_agreements_table	1
18	2025_07_16_225309_create_invitations_table	1
19	2025_07_19_154714_create_market_products_table	1
20	2025_07_22_000003_create_mercado_pago_invoices_table	1
21	2025_08_15_214214_remove_role_from_businesses_table	1
22	2025_08_17_200814_add_token_to_agreements_table	1
23	2025_08_17_202147_make_business_id_nullable_in_agreements_table	1
24	2025_09_06_222340_create_alfa_modules_table	1
25	2025_09_06_235744_create_alfa_zone_assignments_table	1
26	2025_09_07_002505_rename_alfa_zone_assignments_to_zonables	1
27	2025_09_07_004333_rename_zonables_to_modulables	1
28	2025_09_07_014858_rename_assignable_columns_to_modulable_in_modulables_table	1
29	2025_09_12_220326_add_acquisition_method_to_plans_table	1
30	2025_09_13_115359_add_alfa_module_relationships	1
31	2025_09_16_193213_add_alfa_module_id_to_invitations_table	1
32	2025_09_16_205634_add_neighborhood_id_to_geographic_entities	1
33	2025_09_16_212605_remove_address_postal_code_from_geographic_entities	1
34	2025_09_21_184800_create_revenue_distribution_rules_table	1
35	2025_09_21_184927_create_revenue_distributions_table	1
36	2025_09_23_230104_add_geographic_fields_to_revenue_distribution_rules_table	1
37	2025_10_03_112023_add_temp_address_fields_to_plans_table	1
38	2025_10_22_155648_remove_is_global_default_from_revenue_distribution_rules	1
39	2025_10_22_162358_remove_requires_geographic_match_from_revenue_distribution_rules	1
40	2025_10_22_170000_add_withdrawn_at_to_revenue_distributions	1
41	2025_10_25_153716_add_price_to_alfa_modules_table	1
42	2025_10_25_163636_add_market_markup_to_alfa_modules_table	1
43	2025_10_26_050821_add_amount_source_to_revenue_distribution_rules_table	1
44	2025_10_26_175837_add_minimum_discount_threshold_to_alfa_modules_table	1
45	2025_10_27_150517_create_categories_table	1
46	2025_10_27_150552_create_category_product_table	1
47	2025_11_05_025938_add_reseller_markup_amount_to_alfa_modules_table	1
48	2025_11_05_213639_add_neighborhood_id_to_plans_table	1
49	2025_11_06_161602_add_seller_type_to_market_products_table	1
50	2025_11_06_191303_add_plan_foreign_key_to_invoices_table	1
51	2025_11_30_232500_restore_address_to_agencies_and_businesses	2
\.


--
-- Data for Name: modulables; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.modulables (id, alfa_module_id, modulable_type, modulable_id, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: neighborhoods; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.neighborhoods (id, name, postal_code, city_id, created_at, updated_at, district) FROM stdin;
1	Agronomía	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	15
2	Almagro	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	5
3	Balvanera	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	3
4	Barracas	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	4
5	Belgrano	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	13
6	Boedo	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	5
7	Caballito	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	6
8	Chacarita	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	15
9	Coghlan	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	12
10	Colegiales	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	13
11	Constitución	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	1
12	Flores	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	7
13	Floresta	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	10
14	La Boca	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	4
15	La Paternal	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	15
16	Liniers	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	9
17	Mataderos	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	\N
18	Monte Castro	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	10
19	Montserrat	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	1
20	Nueva Pompeya	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	4
21	Nuñez	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	13
22	Palermo	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	14
23	Parque Avellaneda	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	9
24	Parque Chacabuco	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	7
25	Parque Chas	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	15
26	Parque Patricios	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	4
27	Puerto Madero	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	1
28	Recoleta	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	2
29	Retiro	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	1
30	Saavedra	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	12
31	San Cristóbal	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	3
32	San Nicolás	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	1
33	San Telmo	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	1
34	Versalles	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	10
35	Villa Crespo	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	15
36	Villa Devoto	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	11
37	Villa General Mitre	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	11
38	Villa Lugano	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	8
39	Villa Luro	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	10
40	Villa Ortúzar	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	15
41	Villa Pueyrredón	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	12
42	Villa Real	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	10
43	Villa Riachuelo	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	8
44	Villa Santa Rita	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	11
45	Villa Soldati	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	8
46	Villa Urquiza	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	12
47	Villa del Parque	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	11
48	Vélez Sarsfield	\N	2755	2025-11-24 22:09:08	2025-11-24 22:09:08	10
\.


--
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.password_reset_tokens (email, token, created_at) FROM stdin;
\.


--
-- Data for Name: people; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.people (id, first_name, last_name, city_id, state_id, business_id, agency_id, created_at, updated_at, neighborhood_id) FROM stdin;
1	Juan	Pérez	4634	20	\N	1	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
2	María	González	4634	20	\N	2	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
3	Carlos	Rodríguez	4634	20	\N	3	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
4	Ana	Martínez	4634	20	\N	4	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
5	Laura	López	4634	20	\N	5	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
6	Diego	Fernández	12451	22	\N	6	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
7	Sofía	García	12451	22	\N	7	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
8	Pablo	Sánchez	12451	22	\N	8	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
9	Valentina	Romero	12451	22	\N	9	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
10	Martín	Torres	12451	22	\N	10	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
11	Roberto	Silva	4634	20	1	\N	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
12	Patricia	Morales	4634	20	2	\N	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
13	Fernando	Castro	4634	20	3	\N	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
14	Gabriela	Ramos	4634	20	4	\N	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
15	Miguel	Herrera	4634	20	5	\N	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
16	Andrea	Medina	12451	22	6	\N	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
17	Jorge	Navarro	12451	22	7	\N	2025-11-24 22:09:08	2025-11-24 22:09:09	\N
18	Carolina	Vega	12451	22	8	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	\N
19	Alejandro	Ortiz	12451	22	9	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	\N
20	Cecilia	Vargas	12451	22	10	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	\N
21	Lucas	Acosta	4634	20	\N	\N	2025-11-24 22:09:14	2025-11-24 22:09:14	\N
22	Camila	Benítez	4634	20	\N	\N	2025-11-24 22:09:14	2025-11-24 22:09:14	\N
23	Mateo	Campos	4634	20	\N	\N	2025-11-24 22:09:14	2025-11-24 22:09:14	\N
24	Lucía	Domínguez	4634	20	\N	\N	2025-11-24 22:09:14	2025-11-24 22:09:14	\N
25	Tomás	Espinoza	4634	20	\N	\N	2025-11-24 22:09:15	2025-11-24 22:09:15	\N
26	Florencia	Flores	4634	20	\N	\N	2025-11-24 22:09:15	2025-11-24 22:09:15	\N
27	Santiago	Gutiérrez	4634	20	\N	\N	2025-11-24 22:09:15	2025-11-24 22:09:15	\N
28	Martina	Hernández	4634	20	\N	\N	2025-11-24 22:09:15	2025-11-24 22:09:15	\N
29	Nicolás	Iglesias	4634	20	\N	\N	2025-11-24 22:09:16	2025-11-24 22:09:16	\N
30	Agustina	Juárez	4634	20	\N	\N	2025-11-24 22:09:16	2025-11-24 22:09:16	\N
31	Joaquín	Ríos	12451	22	\N	\N	2025-11-24 22:09:16	2025-11-24 22:09:16	\N
32	Milagros	Lagos	12451	22	\N	\N	2025-11-24 22:09:16	2025-11-24 22:09:16	\N
33	Emiliano	Molina	12451	22	\N	\N	2025-11-24 22:09:16	2025-11-24 22:09:16	\N
34	Catalina	Núñez	12451	22	\N	\N	2025-11-24 22:09:17	2025-11-24 22:09:17	\N
35	Facundo	Ochoa	12451	22	\N	\N	2025-11-24 22:09:17	2025-11-24 22:09:17	\N
36	Valentina	Paz	12451	22	\N	\N	2025-11-24 22:09:17	2025-11-24 22:09:17	\N
37	Benjamín	Quiroz	12451	22	\N	\N	2025-11-24 22:09:17	2025-11-24 22:09:17	\N
38	Renata	Rojas	12451	22	\N	\N	2025-11-24 22:09:18	2025-11-24 22:09:18	\N
39	Thiago	Sosa	12451	22	\N	\N	2025-11-24 22:09:18	2025-11-24 22:09:18	\N
40	Lara	Toro	12451	22	\N	\N	2025-11-24 22:09:18	2025-11-24 22:09:18	\N
41	Ignacio	Arias	16549	13	\N	\N	2025-11-24 22:09:18	2025-11-24 22:09:18	\N
42	Jazmín	Blanco	16549	13	\N	\N	2025-11-24 22:09:19	2025-11-24 22:09:19	\N
43	Bautista	Cruz	16549	13	\N	\N	2025-11-24 22:09:19	2025-11-24 22:09:19	\N
44	Delfina	Díaz	16549	13	\N	\N	2025-11-24 22:09:19	2025-11-24 22:09:19	\N
45	Lorenzo	Escobar	16549	13	\N	\N	2025-11-24 22:09:19	2025-11-24 22:09:19	\N
46	Emma	Franco	16549	13	\N	\N	2025-11-24 22:09:20	2025-11-24 22:09:20	\N
47	Santino	Gil	16549	13	\N	\N	2025-11-24 22:09:20	2025-11-24 22:09:20	\N
48	Olivia	Herrera	16549	13	\N	\N	2025-11-24 22:09:20	2025-11-24 22:09:20	\N
49	Bruno	Ibarra	16549	13	\N	\N	2025-11-24 22:09:20	2025-11-24 22:09:20	\N
50	Mora	Jiménez	16549	13	\N	\N	2025-11-24 22:09:21	2025-11-24 22:09:21	\N
51	Gael	Keller	2755	1	\N	\N	2025-11-24 22:09:21	2025-11-24 22:09:21	\N
52	Isabella	Luna	2755	1	\N	\N	2025-11-24 22:09:21	2025-11-24 22:09:21	\N
53	Marcos	Mora	2755	1	\N	\N	2025-11-24 22:09:21	2025-11-24 22:09:21	\N
54	Nina	Nieto	2755	1	\N	\N	2025-11-24 22:09:22	2025-11-24 22:09:22	\N
55	Alejo	Ortega	2755	1	\N	\N	2025-11-24 22:09:22	2025-11-24 22:09:22	\N
56	Pilar	Ponce	2755	1	\N	\N	2025-11-24 22:09:22	2025-11-24 22:09:22	\N
57	Simón	Quintana	2755	1	\N	\N	2025-11-24 22:09:22	2025-11-24 22:09:22	\N
58	Victoria	Ramos	2755	1	\N	\N	2025-11-24 22:09:23	2025-11-24 22:09:23	\N
59	Lautaro	Silva	2755	1	\N	\N	2025-11-24 22:09:23	2025-11-24 22:09:23	\N
60	Mía	Torres	2755	1	\N	\N	2025-11-24 22:09:23	2025-11-24 22:09:23	\N
61	Dante	Uribe	2755	1	\N	\N	2025-11-24 22:09:23	2025-11-24 22:09:23	7
62	Alma	Vidal	2755	1	\N	\N	2025-11-24 22:09:23	2025-11-24 22:09:23	7
63	Ian	Wilkins	2755	1	\N	\N	2025-11-24 22:09:24	2025-11-24 22:09:24	7
64	Luna	Xavier	2755	1	\N	\N	2025-11-24 22:09:24	2025-11-24 22:09:24	7
65	Felipe	Yáñez	2755	1	\N	\N	2025-11-24 22:09:24	2025-11-24 22:09:24	7
66	Zoe	Zárate	2755	1	\N	\N	2025-11-24 22:09:24	2025-11-24 22:09:24	7
67	Adrián	Aguirre	2755	1	\N	\N	2025-11-24 22:09:25	2025-11-24 22:09:25	7
68	Bianca	Barrios	2755	1	\N	\N	2025-11-24 22:09:25	2025-11-24 22:09:25	7
69	Cristian	Carrizo	2755	1	\N	\N	2025-11-24 22:09:25	2025-11-24 22:09:25	7
70	Diana	Delgado	2755	1	\N	\N	2025-11-24 22:09:25	2025-11-24 22:09:25	7
71	Eduardo	Estrada	2755	1	\N	\N	2025-11-24 22:09:26	2025-11-24 22:09:26	5
72	Fátima	Figueroa	2755	1	\N	\N	2025-11-24 22:09:26	2025-11-24 22:09:26	5
73	Gustavo	Gómez	2755	1	\N	\N	2025-11-24 22:09:26	2025-11-24 22:09:26	5
74	Helena	Hidalgo	2755	1	\N	\N	2025-11-24 22:09:26	2025-11-24 22:09:26	5
75	Iván	Iturbe	2755	1	\N	\N	2025-11-24 22:09:27	2025-11-24 22:09:27	5
76	Julia	Jurado	2755	1	\N	\N	2025-11-24 22:09:27	2025-11-24 22:09:27	5
77	Kevin	Klein	2755	1	\N	\N	2025-11-24 22:09:27	2025-11-24 22:09:27	5
78	Leticia	Ledesma	2755	1	\N	\N	2025-11-24 22:09:27	2025-11-24 22:09:27	5
79	Manuel	Mendoza	2755	1	\N	\N	2025-11-24 22:09:28	2025-11-24 22:09:28	5
80	Natalia	Navarro	2755	1	\N	\N	2025-11-24 22:09:28	2025-11-24 22:09:28	5
81	Macho	Alfa	\N	\N	\N	\N	2025-11-24 22:09:28	2025-11-24 22:09:28	\N
1000	Carlos	Rodríguez	2755	1	1000	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1001	María	González	2755	1	1001	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1002	Jorge	Martínez	2755	1	1002	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1003	Laura	Fernández	2755	1	1003	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1004	Roberto	López	2755	1	1004	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1005	Ana	Sánchez	2755	1	1005	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1006	Diego	Pérez	2755	1	1006	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1007	Gabriela	Romero	2755	1	1007	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1008	Marcelo	Torres	2755	1	1008	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1009	Valentina	Díaz	2755	1	1009	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1010	Sebastián	Morales	2755	1	1010	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1011	Carolina	Álvarez	2755	1	1011	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1012	Fernando	Castro	2755	1	1012	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1013	Sofía	Vargas	2755	1	1013	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1014	Martín	Herrera	2755	1	1014	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1015	Lucía	Medina	2755	1	1015	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1016	Pablo	Ruiz	2755	1	1016	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1017	Daniela	Ortiz	2755	1	1017	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1018	Gustavo	Silva	2755	1	1018	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1019	Florencia	Ramos	2755	1	1019	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1020	Alejandro	Benítez	2755	1	\N	1000	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1021	Camila	Navarro	2755	1	\N	1001	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1022	Lucas	Molina	2755	1	\N	1002	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1023	Juliana	Paredes	2755	1	\N	1003	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1024	Matías	Guzmán	2755	1	\N	1004	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1025	Agustina	Cabrera	2755	1	\N	1005	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1026	Nicolás	Vega	2755	1	\N	1006	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1027	Victoria	Ríos	2755	1	\N	1007	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1028	Facundo	Mendoza	2755	1	\N	1008	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1029	Micaela	Acosta	2755	1	\N	1009	2025-12-07 16:28:18	2025-12-07 16:28:18	22
1030	Rodrigo	Giménez	2755	1	\N	1010	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1031	Renata	Suárez	2755	1	\N	1011	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1032	Tomás	Luna	2755	1	\N	1012	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1033	Antonella	Ibáñez	2755	1	\N	1013	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1034	Ezequiel	Domínguez	2755	1	\N	1014	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1035	Milagros	Cortés	2755	1	\N	1015	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1036	Ignacio	Cáceres	2755	1	\N	1016	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1037	Catalina	Flores	2755	1	\N	1017	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1038	Maximiliano	Reyes	2755	1	\N	1018	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1039	Jazmín	Campos	2755	1	\N	1019	2025-12-07 16:28:18	2025-12-07 16:28:18	5
\.


--
-- Data for Name: personal_access_tokens; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.personal_access_tokens (id, tokenable_type, tokenable_id, name, token, abilities, last_used_at, expires_at, created_at, updated_at) FROM stdin;
14	App\\Models\\User	81	auth_token	fac48dea499c5799f6225ed92393a338f4a4bcc04c89f8d3cd1c602478251e4a	["*"]	\N	\N	2025-11-30 11:07:14	2025-11-30 11:07:14
15	App\\Models\\User	81	auth_token	906b50cb96bd973305852c0585bced489a545af1aca94809fede0c666b9acbbf	["*"]	\N	\N	2025-11-30 19:21:49	2025-11-30 19:21:49
16	App\\Models\\User	81	auth_token	427f79879015a733fec61a1b6be45988989307b9a298abd46ec69ed195a7b60f	["*"]	\N	\N	2025-11-30 21:07:18	2025-11-30 21:07:18
17	App\\Models\\User	81	auth_token	33dd2b4865dbdd8e49ba714b468d21c651efd1049c1c96d187c9539cb40374e2	["*"]	\N	\N	2025-12-01 21:10:38	2025-12-01 21:10:38
19	App\\Models\\User	81	auth_token	b6701df07423a232d51169140473d66ded44035b8b86387cc3891a12267b2ff9	["*"]	\N	\N	2025-12-03 21:37:56	2025-12-03 21:37:56
20	App\\Models\\User	81	auth_token	c64903f45cab646b4d964e8c001b2188a39e652e671628988f8c19d308e32a32	["*"]	\N	\N	2025-12-07 16:28:53	2025-12-07 16:28:53
21	App\\Models\\User	81	auth_token	e3d670784b351252723245d94695c80979acd2451f876b5c4ce342e02c84cb06	["*"]	\N	\N	2025-12-07 16:33:40	2025-12-07 16:33:40
22	App\\Models\\User	81	auth_token	4b2e3fa2fe5988dc71ee9ead7a49e68db55331d980b2ca9ecd3c21d6bb392349	["*"]	\N	\N	2025-12-07 16:50:49	2025-12-07 16:50:49
\.


--
-- Data for Name: plans; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.plans (id, user_email, invoice_id, file_id, city_id, token, active, starting_date, ending_date, created_at, updated_at, acquisition_method, alfa_module_id, temp_state_id, temp_city_id, temp_neighborhood_id, neighborhood_id) FROM stdin;
1	client_21@alfas.com.ar	1	\N	12451	LLYjFAvsDnxny4ENBo4Ik86fWSFtfwh1PRWO7THU9V5lnph6xoSeJEi8Nz4D3E1m	t	2025-11-26	2025-12-02	2025-11-26 18:37:07	2025-11-26 18:37:07	purchase	5	\N	\N	\N	\N
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.products (id, business_id, name, description, price, discount, file_id, created_at, updated_at, alfa_module_id) FROM stdin;
1	1	Habitación Doble Standard	Habitación doble con desayuno incluido, baño privado, TV y WiFi	180.00	15.00	1	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
2	1	Habitación Suite Junior	Suite con vista panorámica, jacuzzi y desayuno buffet	320.00	20.00	2	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
3	1	Paquete Fin de Semana	2 noches en habitación doble + desayuno + cena romántica	450.00	25.00	3	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
4	1	Habitación Triple Familiar	Habitación para 3 personas con desayuno y WiFi	240.00	12.00	4	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
5	1	Suite Presidencial	Suite de lujo con sala de estar, comedor y bar privado	650.00	30.00	5	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
6	1	Week Relax & Spa	7 noches + desayuno + acceso completo a spa y piscina	950.00	35.00	6	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
7	1	Habitación Single Ejecutiva	Habitación individual con escritorio y WiFi premium	150.00	10.00	7	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
8	1	Paquete Romántico	2 noches suite + cena + champagne + spa	580.00	28.00	8	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
9	1	Habitación Doble Superior	Habitación renovada con balcón y vista a la ciudad	220.00	18.00	9	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
10	1	Suite Master con Terraza	Suite premium con terraza privada, jacuzzi exterior	780.00	32.00	10	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
11	2	Menú Degustación Patagónico	Entrada + plato principal + postre + bebida	125.00	20.00	11	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
12	2	Parrillada para 2 Personas	Asado completo con ensaladas, papas y chimichurri	160.00	15.00	12	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
13	2	Cena Romántica VIP	Menú especial con vino premium, postre gourmet y música	220.00	30.00	13	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
14	2	Bife de Chorizo Premium	Corte argentino 400g con guarnición a elección	98.00	12.00	14	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
15	2	Parrillada Familiar 4 Personas	Asado completo para compartir en familia	280.00	25.00	15	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
16	2	Menú Infantil	Milanesa con papas fritas + postre + bebida	45.00	10.00	16	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
17	2	Cordero Patagónico	Cordero al asador con vegetales asados	185.00	22.00	17	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
18	2	Brunch Dominical	Buffet libre de desayuno y almuerzo	89.00	15.00	18	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
19	2	Tabla de Quesos y Fiambres	Selección regional con vino Malbec	75.00	18.00	19	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
20	2	Menú Ejecutivo Mediodía	Entrada + plato + postre + bebida (Lun-Vie)	68.00	20.00	20	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
21	3	Excursión Valle del Curi Leuvú	Día completo con guía, transporte y almuerzo	250.00	18.00	21	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
22	3	Rafting Río Neuquén Nivel II	Descenso guiado + equipo completo + fotos profesionales	150.00	15.00	22	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
23	3	Trekking Volcán Domuyo	Excursión de 2 días con camping y guía especializado	450.00	25.00	23	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
24	3	Cabalgata Andina Media Jornada	Paseo a caballo por senderos de montaña	120.00	12.00	24	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
25	3	Rafting Extremo Nivel IV	Adrenalina pura en rápidos clase IV	220.00	20.00	25	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
26	3	City Tour Neuquén Capital	Recorrido histórico y cultural por la ciudad	85.00	10.00	26	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
27	3	Avistaje de Cóndores	Excursión especial para observación de aves	180.00	16.00	27	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
28	3	Trekking Laguna de Varvarco	Caminata de día completo a laguna glaciar	280.00	22.00	28	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
29	3	Tour Fotográfico Atardecer	Excursión sunset con guía fotógrafo profesional	145.00	18.00	29	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
30	3	Expedición Termas de Copahue	3 días con alojamiento + termas + excursiones	650.00	30.00	30	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
31	4	Cabaña Premium 4 Personas	Cabaña equipada con cocina, parrilla y WiFi - 2 noches	280.00	20.00	31	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
32	4	Habitación Familiar Deluxe	Habitación para 5 personas con desayuno buffet	140.00	12.00	32	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
33	4	Week Relax Total	3 noches + desayuno + acceso a spa y piscina climatizada	380.00	30.00	33	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
34	4	Cabaña Romántica 2 Personas	Cabaña con jacuzzi privado y cama king	320.00	25.00	34	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
35	4	Habitación Doble Garden View	Vista al jardín con desayuno continental	110.00	10.00	35	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
36	4	Bungalow Familiar 6 Personas	2 habitaciones + cocina completa + parrilla	420.00	28.00	36	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
37	4	Suite Hidromasaje	Suite con bañera hidromasaje y chimenea	240.00	22.00	37	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
38	4	Paquete Spa Premium	2 noches + 4 tratamientos spa + masajes	480.00	32.00	38	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
39	4	Cabaña Económica 2 Personas	Cabaña básica equipada - fin de semana	160.00	15.00	39	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
40	4	Suite Luna de Miel	Suite especial con decoración romántica y champagne	350.00	28.00	40	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
41	5	Auto Compacto 3 Días	Chevrolet Onix o similar, seguro incluido	220.00	10.00	41	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
42	5	SUV 4x4 Semanal	Jeep Compass 4x4 ideal para montaña - 7 días	650.00	15.00	42	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
43	5	Camioneta Pick-up 5 Días	Toyota Hilux con GPS y seguro total	480.00	12.00	43	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
44	5	Sedan Ejecutivo Fin de Semana	Toyota Corolla con aire acondicionado	180.00	8.00	44	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
45	5	4x4 Premium Quincenal	Land Rover Discovery - 15 días todo incluido	1250.00	20.00	45	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
46	5	Van 9 Pasajeros Semanal	Mercedes Sprinter ideal para grupos	720.00	18.00	46	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
47	5	Auto Premium 3 Días	BMW Serie 3 o similar, seguro premium	550.00	15.00	47	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
48	5	Económico Mensual	Fiat Cronos - renta mensual con descuento	950.00	25.00	48	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
49	5	Minivan Familiar Semanal	Renault Kangoo para 5 + equipaje	380.00	12.00	49	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
50	5	Camioneta Lujo 4x4 Semanal	RAM 1500 Laramie full equipo	850.00	18.00	50	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
51	6	Habitación Vista al Lago Nahuel Huapi	Habitación premium con vista panorámica + desayuno	420.00	25.00	51	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
52	6	Suite Imperial Premium	Suite de lujo con jacuzzi, balcón y servicio 24hs	850.00	30.00	52	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
53	6	Paquete Aventura Patagonia	3 noches + excursiones + media pensión	1200.00	35.00	53	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
54	6	Habitación Doble Clásica	Vista al jardín con desayuno buffet gourmet	350.00	20.00	54	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
55	6	Suite Master Spa	Suite con spa privado y acceso golf	950.00	32.00	55	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
56	6	Paquete Golf & Relax	5 noches + green fee + clases + spa	1850.00	38.00	56	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
57	6	Habitación Superior Mountain View	Vista a las montañas con balcón privado	480.00	28.00	57	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
58	6	Week Luxury All Inclusive	7 noches pensión completa + actividades	2950.00	40.00	58	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
59	6	Suite Presidencial	La mejor suite del hotel con mayordomo 24hs	1850.00	35.00	59	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
60	6	Paquete Romántico Deluxe	2 noches suite + cena gourmet + champagne + spa	1250.00	33.00	60	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
61	7	Caja Bombones Premium 500g	Selección de bombones artesanales surtidos	85.00	15.00	61	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
62	7	Tabla Chocolate Artesanal 1kg	Chocolate con leche, blanco y amargo	120.00	20.00	62	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
63	7	Gift Box Patagonia	Caja regalo con alfajores, bombones y rama	150.00	25.00	63	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
64	7	Bombones Licor 250g	Bombones rellenos con licores premium	68.00	12.00	64	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
65	7	Alfajores Triple Chocolate x12	Alfajores artesanales con baño de chocolate	54.00	10.00	65	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
66	7	Mega Pack Familiar 2kg	Surtido chocolates + bombones + alfajores	250.00	30.00	66	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
67	7	Chocolate Artesanal 70% Cacao	Tabletas de chocolate amargo premium 500g	72.00	15.00	67	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
68	7	Trufas Gourmet x20 unidades	Trufas de chocolate con rellenos especiales	98.00	18.00	68	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
69	7	Box Chocolate Blanco 750g	Especialidad en chocolate blanco artesanal	115.00	22.00	69	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
70	7	Set Degustación Premium	Selección de 8 chocolates artesanales	185.00	28.00	70	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
71	8	Equipo Ski Completo 1 Día	Esquís, bastones, botas y casco	180.00	15.00	71	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
72	8	Snowboard Package 3 Días	Tabla, botas, casco y antiparras	420.00	20.00	72	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
73	8	Equipo Premium Week	Esquís de alta gama + accesorios - 7 días	950.00	30.00	73	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
74	8	Botas Ski Profesional 5 Días	Botas técnicas de alto rendimiento	250.00	12.00	74	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
75	8	Set Seguridad Completo	Casco + antiparras + protecciones - 3 días	150.00	10.00	75	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
76	8	Snowboard Pro Week	Tabla profesional Burton + boots - 7 días	780.00	25.00	76	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
77	8	Equipo Niños 3 Días	Ski o snow completo talle infantil	320.00	18.00	77	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
78	8	Bastones Profesionales 5 Días	Bastones ajustables carbono	120.00	8.00	78	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
79	8	Set Iniciación Ski Adulto	Equipo completo + clase - 2 días	480.00	22.00	79	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
80	8	Mega Pack Familiar Week	Equipos para 4 personas - 7 días	1850.00	35.00	80	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
81	9	Circuito Chico Full Day	Tour completo con guía + almuerzo + entradas	280.00	18.00	81	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
82	9	Navegación Isla Victoria	Paseo en catamarán con bosque de arrayanes	320.00	20.00	82	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
83	9	Trekking Refugio Frey	Excursión de 2 días con pernocte en refugio	550.00	25.00	83	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
84	9	Tour Cerro Tronador	Excursión día completo al glaciar Ventisquero Negro	350.00	22.00	84	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
85	9	Catamaran Puerto Blest	Navegación + cascada Los Cántaros	380.00	20.00	85	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
86	9	Cerro Catedral Verano	Teleférico + trekking + almuerzo refugio	240.00	15.00	86	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
87	9	Excursión Cerro López	Trekking día completo con guía de montaña	260.00	18.00	87	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
88	9	Tour Ruta de los 7 Lagos	Circuito completo San Martín de los Andes	420.00	24.00	88	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
89	9	Bosque de Arrayanes	Navegación + trekking Villa La Angostura	290.00	16.00	89	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
90	9	Paquete 3 Excursiones	Circuito Chico + Tronador + Catedral	750.00	30.00	90	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
91	10	Campera Técnica Impermeable	Campera de trekking marca premium Gore-Tex	950.00	20.00	91	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
92	10	Mochila 60L Trekking Pro	Mochila profesional con sistema de hidratación	480.00	15.00	92	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
93	10	Kit Camping Completo	Carpa 4 personas + bolsas + colchonetas	850.00	25.00	93	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
94	10	Botas Trekking Impermeables	Botas Salomon alta montaña	650.00	18.00	94	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
95	10	Carpa Doite 2 Personas	Carpa 4 estaciones para alta montaña	520.00	20.00	95	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
96	10	Bolsa Dormir -15°C	Bolsa de dormir pluma de ganso	380.00	15.00	96	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
97	10	Pantalón Trekking Desmontable	Pantalón térmico convertible a short	320.00	12.00	97	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
98	10	Guantes Térmicos Touch	Guantes impermeables táctiles	180.00	10.00	98	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
99	10	Bastones Trekking Carbono	Bastones ajustables ultralivianos	240.00	15.00	99	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
100	10	Mega Kit Montañista Pro	Equipo completo: mochila + carpa + bolsa + más	1850.00	30.00	100	2025-12-02 23:53:45	2025-12-02 23:53:45	\N
\.


--
-- Data for Name: purchases; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.purchases (id, user_id, product_id, invoice_id, quantity, total_price, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: revenue_distribution_rules; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.revenue_distribution_rules (id, invoice_type, alfa_module_id, receiver_role, percentage, created_at, updated_at, location_context, geographic_scope, amount_source) FROM stdin;
4	marketplace_product_purchase	2	business	100.00	2025-11-24 22:09:08	2025-11-24 22:09:08	\N	\N	business_expected_price
6	marketplace_product_purchase	2	platform	66.60	2025-11-24 22:09:08	2025-11-24 22:09:08	\N	\N	platform_markup_amount
1	marketplace_product_purchase	2	business	33.30	2025-12-01 21:21:40	2025-12-01 21:21:40	\N	\N	platform_markup_amount
2	marketplace_product_purchase	5	reseller	85.00	2025-12-01 21:27:43	2025-12-01 21:27:43	\N	\N	platform_markup_amount
3	marketplace_product_purchase	5	platform	5.00	2025-12-01 21:27:58	2025-12-01 21:27:58	\N	\N	platform_markup_amount
5	marketplace_product_purchase	5	agent	5.00	2025-12-01 21:28:42	2025-12-01 21:28:42	\N	\N	platform_markup_amount
\.


--
-- Data for Name: revenue_distributions; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.revenue_distributions (id, invoice_id, revenue_distribution_rule_id, receiver_person_id, receiver_role, percentage, amount, status, processed_at, created_at, updated_at, withdrawn_at) FROM stdin;
\.


--
-- Data for Name: states; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.states (id, name, iso31662_code, created_at, updated_at) FROM stdin;
1	CIUDAD AUTÓNOMA DE BUENOS AIRES (CABA)	AR-C	\N	\N
2	BUENOS AIRES	AR-B	\N	\N
3	CATAMARCA	AR-K	\N	\N
4	CÓRDOBA	AR-X	\N	\N
5	CORRIENTES	AR-W	\N	\N
6	ENTRE RÍOS	AR-E	\N	\N
7	JUJUY	AR-Y	\N	\N
8	MENDOZA	AR-M	\N	\N
9	LA RIOJA	AR-F	\N	\N
10	SALTA	AR-A	\N	\N
11	SAN JUAN	AR-J	\N	\N
12	SAN LUIS	AR-D	\N	\N
13	SANTA FE	AR-S	\N	\N
14	SANTIAGO DEL ESTERO	AR-G	\N	\N
15	TUCUMÁN	AR-T	\N	\N
16	CHACO	AR-H	\N	\N
17	CHUBUT	AR-U	\N	\N
18	FORMOSA	AR-P	\N	\N
19	MISIONES	AR-N	\N	\N
20	NEUQUÉN	AR-Q	\N	\N
21	LA PAMPA	AR-L	\N	\N
22	RÍO NEGRO	AR-R	\N	\N
23	SANTA CRUZ	AR-Z	\N	\N
24	TIERRA DEL FUEGO	AR-V	\N	\N
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: db
--

COPY public.users (id, username, person_id, email, password, is_new, email_verified_at, role, remember_token, created_at, updated_at, alfa_module_id) FROM stdin;
1	agency_1@alfas.com.ar	1	agency_1@alfas.com.ar	$2y$12$hBIVhk1ElSl2Gf9qWQ296.Y1AInLEgZBJTIe7M9efnUpuBhzSBIOi	f	2025-11-24 22:09:09	agency_user	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5
2	agency_2@alfas.com.ar	2	agency_2@alfas.com.ar	$2y$12$b45nSiDDQFzLzioqINQiTe3MH7EXtQjDxT4jwYBRxfSAFozqFPGkq	f	2025-11-24 22:09:09	agency_user	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5
3	agency_3@alfas.com.ar	3	agency_3@alfas.com.ar	$2y$12$ITUGrSTDowHdTicoRE.syuKEjssajahfPXmg1..Ru7eDUHyr29APq	f	2025-11-24 22:09:09	agency_user	\N	2025-11-24 22:09:09	2025-11-24 22:09:09	5
4	agency_4@alfas.com.ar	4	agency_4@alfas.com.ar	$2y$12$UyRPClJU8SWeKAwDxz1jd.1138BMZ9CkXvdCP1ow6/RbHqjFw1ZK.	f	2025-11-24 22:09:10	agency_user	\N	2025-11-24 22:09:10	2025-11-24 22:09:10	5
5	agency_5@alfas.com.ar	5	agency_5@alfas.com.ar	$2y$12$akmPvhJRA2MNjAcd.W5uke7B5jBYn.0wmYlObzzZAjkCXOY5c1RS6	f	2025-11-24 22:09:10	agency_user	\N	2025-11-24 22:09:10	2025-11-24 22:09:10	5
6	agency_6@alfas.com.ar	6	agency_6@alfas.com.ar	$2y$12$6mfb5kZNptiEH/skkEAJFu1PgRuiugEpu3P2mZt5DKUC5r212e3yK	f	2025-11-24 22:09:10	agency_user	\N	2025-11-24 22:09:10	2025-11-24 22:09:10	5
7	agency_7@alfas.com.ar	7	agency_7@alfas.com.ar	$2y$12$CRQU8ZqylnsOV8GaomMhL.cOzHgFOthmgVfuqkxWBTY67KJCaJM3m	f	2025-11-24 22:09:10	agency_user	\N	2025-11-24 22:09:10	2025-11-24 22:09:10	5
8	agency_8@alfas.com.ar	8	agency_8@alfas.com.ar	$2y$12$5Np5PZomyhV4CCoCgji4HeZSC2QXsN.QQX0/LaWLDGLfmB5mf29Iy	f	2025-11-24 22:09:11	agency_user	\N	2025-11-24 22:09:11	2025-11-24 22:09:11	5
9	agency_9@alfas.com.ar	9	agency_9@alfas.com.ar	$2y$12$tORxT1eDg67QAiGyL6EgO.UTeCzqqz.KJF4wwtis/mUUou7AWJaX2	f	2025-11-24 22:09:11	agency_user	\N	2025-11-24 22:09:11	2025-11-24 22:09:11	5
10	agency_10@alfas.com.ar	10	agency_10@alfas.com.ar	$2y$12$c0HP4.BnWNvnsBCMYyaG4uIoSQOmdQvyp4FrupvaxEsVidJPSaRQy	f	2025-11-24 22:09:11	agency_user	\N	2025-11-24 22:09:11	2025-11-24 22:09:11	5
11	business_1@alfas.com.ar	11	business_1@alfas.com.ar	$2y$12$Drwg2a0P4tn7foAazqFrDeURHd.OGC1uzzVBrsdk41YZR5cIZf08.	f	2025-11-24 22:09:11	business_user	\N	2025-11-24 22:09:11	2025-11-24 22:09:11	5
12	business_2@alfas.com.ar	12	business_2@alfas.com.ar	$2y$12$MSjaOE55xyjXMotRzOpJUO6ArugaGqEkl.QFcWx0NRCCaVWf1R1QW	f	2025-11-24 22:09:12	business_user	\N	2025-11-24 22:09:12	2025-11-24 22:09:12	5
13	business_3@alfas.com.ar	13	business_3@alfas.com.ar	$2y$12$ZBHeOlSMjWVtl7qT4FZDOeU1A9kT1LMm3Rf05eOPU40LmaG0mxTCC	f	2025-11-24 22:09:12	business_user	\N	2025-11-24 22:09:12	2025-11-24 22:09:12	5
14	business_4@alfas.com.ar	14	business_4@alfas.com.ar	$2y$12$9sm1uMuhA45bCDTT2wS1uuIDcwAwbRnTkmhRi92xBxzrLPSGXD3XS	f	2025-11-24 22:09:12	business_user	\N	2025-11-24 22:09:12	2025-11-24 22:09:12	5
15	business_5@alfas.com.ar	15	business_5@alfas.com.ar	$2y$12$fTK2NfPwh34alphas_db_8j69dxaQ8V/cu5y1kixWUExT0dXlCjfS6eZ3/VOvKfNe	f	2025-11-24 22:09:12	business_user	\N	2025-11-24 22:09:12	2025-11-24 22:09:12	5
16	business_6@alfas.com.ar	16	business_6@alfas.com.ar	$2y$12$Sqx9IP2NRliI8QEgZeqVaOXfPbc1HW3hoI3dA1V8wdrwtC3gr4EPm	f	2025-11-24 22:09:13	business_user	\N	2025-11-24 22:09:13	2025-11-24 22:09:13	5
17	business_7@alfas.com.ar	17	business_7@alfas.com.ar	$2y$12$OEsdnu68O7qzLD2M/.ZbSO8BWzT8g7tc2IYTuHhlY/ijM/eGmezjq	f	2025-11-24 22:09:13	business_user	\N	2025-11-24 22:09:13	2025-11-24 22:09:13	5
18	business_8@alfas.com.ar	18	business_8@alfas.com.ar	$2y$12$wQFa3OwSkhfZ4oZMNUycZeVpNAvkgXWcTP14Y50IuVQQHmIzwXAM2	f	2025-11-24 22:09:13	business_user	\N	2025-11-24 22:09:13	2025-11-24 22:09:13	5
19	business_9@alfas.com.ar	19	business_9@alfas.com.ar	$2y$12$Zhm42VEu4r4frOae4btU2eaRfobQepAiWcfSZDG14XAmkeQmQdqU6	f	2025-11-24 22:09:13	business_user	\N	2025-11-24 22:09:13	2025-11-24 22:09:13	5
20	business_10@alfas.com.ar	20	business_10@alfas.com.ar	$2y$12$kW1mSLkHkxkr/5q1smSgFe6RapRrEb01kTsV2LCTcc4hgpfD70Z7K	f	2025-11-24 22:09:14	business_user	\N	2025-11-24 22:09:14	2025-11-24 22:09:14	5
21	client_21@alfas.com.ar	21	client_21@alfas.com.ar	$2y$12$qyEgndwh24WO2dTgd.MaYeC.3PLvBUZTbTg2k9o7QPCeoBgie5BBW	f	2025-11-24 22:09:14	client	\N	2025-11-24 22:09:14	2025-11-24 22:09:14	5
22	client_22@alfas.com.ar	22	client_22@alfas.com.ar	$2y$12$z4GdAccW1USRR.eyiAaeOeTcuVPLg2baKV.FkjYeyfGMGh0nRYJkO	f	2025-11-24 22:09:14	client	\N	2025-11-24 22:09:14	2025-11-24 22:09:14	5
23	client_23@alfas.com.ar	23	client_23@alfas.com.ar	$2y$12$8Qunz8mCbLgMAsad7fj7m.8zNmWTsHHve5tO706SkgzObSFKTcHlK	f	2025-11-24 22:09:14	client	\N	2025-11-24 22:09:14	2025-11-24 22:09:14	5
24	client_24@alfas.com.ar	24	client_24@alfas.com.ar	$2y$12$5XFVmSY095DdTNLJqBTgLeNJPPc6JJi9S4Ctg.JPQl5goL7kDWMY2	f	2025-11-24 22:09:15	client	\N	2025-11-24 22:09:15	2025-11-24 22:09:15	5
25	client_25@alfas.com.ar	25	client_25@alfas.com.ar	$2y$12$/ABG47CedRs/nZaNPS2oj.fUgGNKx7h4eUwbcnRuRoO8rpSxstPIC	f	2025-11-24 22:09:15	client	\N	2025-11-24 22:09:15	2025-11-24 22:09:15	5
26	client_26@alfas.com.ar	26	client_26@alfas.com.ar	$2y$12$gAQHFutWclK3GabN7gTclu6TofLpi/iAvZK3JmsvGA1HBfesh6/Bm	f	2025-11-24 22:09:15	client	\N	2025-11-24 22:09:15	2025-11-24 22:09:15	5
27	client_27@alfas.com.ar	27	client_27@alfas.com.ar	$2y$12$h72uvYCVYZszNUCqwu99Y.bnSHsrHwVT55TPxUtCG5zj24ffUN/bq	f	2025-11-24 22:09:15	client	\N	2025-11-24 22:09:15	2025-11-24 22:09:15	5
28	client_28@alfas.com.ar	28	client_28@alfas.com.ar	$2y$12$ZDSUaS2Kt44.sPwvIcdipO2Julg47Ryh8Cf5dK5Ny/8S.a3Jh8JWO	f	2025-11-24 22:09:16	client	\N	2025-11-24 22:09:16	2025-11-24 22:09:16	5
29	client_29@alfas.com.ar	29	client_29@alfas.com.ar	$2y$12$g5eo7kWi5RJieIb7ztqhMuRF45Kvl4d4Trekd4aFsCx.jW.TUkDuy	f	2025-11-24 22:09:16	client	\N	2025-11-24 22:09:16	2025-11-24 22:09:16	5
30	client_30@alfas.com.ar	30	client_30@alfas.com.ar	$2y$12$EalMpQ8TLJA.5AfisLl9t.SiQFftPUkF3KuoFG31.RlkB6jlupshu	f	2025-11-24 22:09:16	client	\N	2025-11-24 22:09:16	2025-11-24 22:09:16	5
31	client_31@alfas.com.ar	31	client_31@alfas.com.ar	$2y$12$p5RDponLdpsSmfq5.0Zofe3uK6NHXAekzJF01y9YOyNqGki9wwx.S	f	2025-11-24 22:09:16	client	\N	2025-11-24 22:09:16	2025-11-24 22:09:16	5
32	client_32@alfas.com.ar	32	client_32@alfas.com.ar	$2y$12$HjiIaJZ7eb6QCnCEUYI16eTFeZo8eAw/1QxzudtkPL0AG3PFbI2Pm	f	2025-11-24 22:09:16	client	\N	2025-11-24 22:09:16	2025-11-24 22:09:16	5
33	client_33@alfas.com.ar	33	client_33@alfas.com.ar	$2y$12$OKbOTEA6Y2hM5L6PEaCTKOoN1CBpU20dWpiedJVPS/0TMVjEuU0J6	f	2025-11-24 22:09:17	client	\N	2025-11-24 22:09:17	2025-11-24 22:09:17	5
34	client_34@alfas.com.ar	34	client_34@alfas.com.ar	$2y$12$X/3HODHV5d1rLNQ81xmUIueLUia9XPE/uQwOJThRV0d5QXWJ9L2MW	f	2025-11-24 22:09:17	client	\N	2025-11-24 22:09:17	2025-11-24 22:09:17	5
35	client_35@alfas.com.ar	35	client_35@alfas.com.ar	$2y$12$3IQQR7pe7EwJx5lqEPRVFe0FgxJvLOULgDiXUw9eSSXPcw8EAeC5C	f	2025-11-24 22:09:17	client	\N	2025-11-24 22:09:17	2025-11-24 22:09:17	5
36	client_36@alfas.com.ar	36	client_36@alfas.com.ar	$2y$12$dQl4OBtEkiiwMqxq6p6J0e37UgN7H.L2IRWm8aTLtNdrV6pgNItWy	f	2025-11-24 22:09:17	client	\N	2025-11-24 22:09:17	2025-11-24 22:09:17	5
37	client_37@alfas.com.ar	37	client_37@alfas.com.ar	$2y$12$VVgNdnDDiqTt3eQBHLalphas_db_8j691u95AGD9OlomNqDTa2eI.dtgEKZcwhuZy	f	2025-11-24 22:09:18	client	\N	2025-11-24 22:09:18	2025-11-24 22:09:18	5
38	client_38@alfas.com.ar	38	client_38@alfas.com.ar	$2y$12$AXtOHKWBXei2B5StNUwWMutH6/S6pLkWv9pTuRboF5RSCKNLcqVaC	f	2025-11-24 22:09:18	client	\N	2025-11-24 22:09:18	2025-11-24 22:09:18	5
39	client_39@alfas.com.ar	39	client_39@alfas.com.ar	$2y$12$TUIRku19dRAOSbmmdEDalphas_db_8j69eO3pbaHaXzpikkCyyRacSVs3GVhU6OPS	f	2025-11-24 22:09:18	client	\N	2025-11-24 22:09:18	2025-11-24 22:09:18	5
40	client_40@alfas.com.ar	40	client_40@alfas.com.ar	$2y$12$8hztWEj.8W71bCBIfIjleO4ayCtLZS5G32SBT9ILX2q02GohHvKUS	f	2025-11-24 22:09:18	client	\N	2025-11-24 22:09:18	2025-11-24 22:09:18	5
41	client_41@alfas.com.ar	41	client_41@alfas.com.ar	$2y$12$EzW2fHk.0RLxPyBexxiefOchAcmjboojyCBXVpcaOmOQzWu4jWmGO	f	2025-11-24 22:09:19	client	\N	2025-11-24 22:09:19	2025-11-24 22:09:19	5
42	client_42@alfas.com.ar	42	client_42@alfas.com.ar	$2y$12$lTbACZHzX.CYc0zDlKXCT.uHyffDvs6JiRsLh5pGl2SmKiUbBum6q	f	2025-11-24 22:09:19	client	\N	2025-11-24 22:09:19	2025-11-24 22:09:19	5
43	client_43@alfas.com.ar	43	client_43@alfas.com.ar	$2y$12$u/bylCTYULluL/sFu4S1yu/WeEuMG0p09jLqhYDIg5tqdjNHvnUCm	f	2025-11-24 22:09:19	client	\N	2025-11-24 22:09:19	2025-11-24 22:09:19	5
44	client_44@alfas.com.ar	44	client_44@alfas.com.ar	$2y$12$vFJIEGeI8EW87mWQIREG8uSyf/v4lGSpV./4aavj6yKskae.8oSnO	f	2025-11-24 22:09:19	client	\N	2025-11-24 22:09:19	2025-11-24 22:09:19	5
45	client_45@alfas.com.ar	45	client_45@alfas.com.ar	$2y$12$1zFmG2MgtajSwqfXiNVhPOMt7LY5kVE4ivJ9PigC5FPuEB7UE9n8y	f	2025-11-24 22:09:20	client	\N	2025-11-24 22:09:20	2025-11-24 22:09:20	5
46	client_46@alfas.com.ar	46	client_46@alfas.com.ar	$2y$12$MiZdZl1URiTcmm9nHkNF1ub9ie70ufnKYGttX5lIaYZdebLWQ.axK	f	2025-11-24 22:09:20	client	\N	2025-11-24 22:09:20	2025-11-24 22:09:20	5
47	client_47@alfas.com.ar	47	client_47@alfas.com.ar	$2y$12$DCLsP4XQ0SVnrVkOPhyAiOt4lXScqg.UFLO0oA24x5lf/tHqRMZwO	f	2025-11-24 22:09:20	client	\N	2025-11-24 22:09:20	2025-11-24 22:09:20	5
48	client_48@alfas.com.ar	48	client_48@alfas.com.ar	$2y$12$fKpr4QZkEsHiog8ta84n3euc6ggYPBlqmKlJNvdd7peqtijSnobHK	f	2025-11-24 22:09:20	client	\N	2025-11-24 22:09:20	2025-11-24 22:09:20	5
49	client_49@alfas.com.ar	49	client_49@alfas.com.ar	$2y$12$504/vSQ11dL34GKm5AyBBO/XoofTYvqegWPe8RDt6UGsxLGu/pPbC	f	2025-11-24 22:09:21	client	\N	2025-11-24 22:09:21	2025-11-24 22:09:21	5
50	client_50@alfas.com.ar	50	client_50@alfas.com.ar	$2y$12$q6eEU0JjYueZnS62cu6eOeL/v5kEgRQoIfDKIxWLIeskAi.qPae7u	f	2025-11-24 22:09:21	client	\N	2025-11-24 22:09:21	2025-11-24 22:09:21	5
51	client_51@alfas.com.ar	51	client_51@alfas.com.ar	$2y$12$tAgl4T/llkgm8C7BVq/NZOQUcns357sw771X3H7LHn9yyfhzrlSlm	f	2025-11-24 22:09:21	client	\N	2025-11-24 22:09:21	2025-11-24 22:09:21	5
52	client_52@alfas.com.ar	52	client_52@alfas.com.ar	$2y$12$NUaxlVDjn0Y4eaBPQw5tsudZairBmeqhZdEOHUDCYQVVThJiIwW76	f	2025-11-24 22:09:21	client	\N	2025-11-24 22:09:21	2025-11-24 22:09:21	5
53	client_53@alfas.com.ar	53	client_53@alfas.com.ar	$2y$12$jDD7aAFwWnNQn8UccvsYieIRFXz2pFknTkWlRHAFXo6LMxtDvQ1ya	f	2025-11-24 22:09:22	client	\N	2025-11-24 22:09:22	2025-11-24 22:09:22	5
54	client_54@alfas.com.ar	54	client_54@alfas.com.ar	$2y$12$j3GrT1xM61q8mX8zW7fBJOwtMdxd44e135/2pDizqjrVrC39C5kEG	f	2025-11-24 22:09:22	client	\N	2025-11-24 22:09:22	2025-11-24 22:09:22	5
55	client_55@alfas.com.ar	55	client_55@alfas.com.ar	$2y$12$PWxOBnUxyzcoNX9DGoOjz.i9oGcc1nF3Pp6Dai62ajXalphas_db_8j69ibrWWcRK	f	2025-11-24 22:09:22	client	\N	2025-11-24 22:09:22	2025-11-24 22:09:22	5
56	client_56@alfas.com.ar	56	client_56@alfas.com.ar	$2y$12$of.dA0VSIKq.O8rr9g6MW.b9mG6GRyrdEZHsWA48KBdLEQ2EfbDDy	f	2025-11-24 22:09:22	client	\N	2025-11-24 22:09:22	2025-11-24 22:09:22	5
57	client_57@alfas.com.ar	57	client_57@alfas.com.ar	$2y$12$iIAGhqy41vdp2Riv/FNpveqrP78Zclxdfc4qeBPIE1YpQ62SlY8Te	f	2025-11-24 22:09:23	client	\N	2025-11-24 22:09:23	2025-11-24 22:09:23	5
58	client_58@alfas.com.ar	58	client_58@alfas.com.ar	$2y$12$jgkmVwbZrhQ18uBXjFVqF.rUiuX6FYjRHEiiZpjfs6qBBWerpaT3m	f	2025-11-24 22:09:23	client	\N	2025-11-24 22:09:23	2025-11-24 22:09:23	5
59	client_59@alfas.com.ar	59	client_59@alfas.com.ar	$2y$12$V1fQqdZeMOjbd4DCfcGQeuTxTfaCnhfi.dl1XqArLI2gkDvtE9DKW	f	2025-11-24 22:09:23	client	\N	2025-11-24 22:09:23	2025-11-24 22:09:23	5
60	client_60@alfas.com.ar	60	client_60@alfas.com.ar	$2y$12$M0/8Ki.XDfduoQ/TxFeO8u7yx0W2FX1F7KTV6tqahtQ/f9Im/fNTC	f	2025-11-24 22:09:23	client	\N	2025-11-24 22:09:23	2025-11-24 22:09:23	5
61	client_61@alfas.com.ar	61	client_61@alfas.com.ar	$2y$12$2oOZvQQJD2RTHPMF2crY8OCx6f.DRuATcaalphas_db_8j69nx1nF.NvnE.d4TcyW	f	2025-11-24 22:09:23	client	\N	2025-11-24 22:09:23	2025-11-24 22:09:23	5
62	client_62@alfas.com.ar	62	client_62@alfas.com.ar	$2y$12$xglBUx1HJDCUlm4DFTSf7.l7pilGKWUMphR/f3y59FSstCzRAie.K	f	2025-11-24 22:09:24	client	\N	2025-11-24 22:09:24	2025-11-24 22:09:24	5
63	client_63@alfas.com.ar	63	client_63@alfas.com.ar	$2y$12$jr.YzAC2v7zgIJsB3po7LOxEL6FKFKcb8zOIyGm40gWL9lPuasI0e	f	2025-11-24 22:09:24	client	\N	2025-11-24 22:09:24	2025-11-24 22:09:24	5
64	client_64@alfas.com.ar	64	client_64@alfas.com.ar	$2y$12$rS.r4ZqLt.gG5FDZ4IiVXOaOnQE0I/sDUuX6LIknBs8iNz4w3EBVS	f	2025-11-24 22:09:24	client	\N	2025-11-24 22:09:24	2025-11-24 22:09:24	5
65	client_65@alfas.com.ar	65	client_65@alfas.com.ar	$2y$12$1h.6i4/g9GkuDPTlEXBqpu0X0qFbar1aiwxowPLupE/slWmuykjZu	f	2025-11-24 22:09:24	client	\N	2025-11-24 22:09:24	2025-11-24 22:09:24	5
66	client_66@alfas.com.ar	66	client_66@alfas.com.ar	$2y$12$Ev/PzrwOJN4juUoA/i.i5O6pvQdtqyP6jVji08ecZnlBA0SY423Xq	f	2025-11-24 22:09:25	client	\N	2025-11-24 22:09:25	2025-11-24 22:09:25	5
67	client_67@alfas.com.ar	67	client_67@alfas.com.ar	$2y$12$UOWq9GzPHiQsabzzFJ/USuQbokS4FUqb.XTm.xkn2wqUON3wqoqGC	f	2025-11-24 22:09:25	client	\N	2025-11-24 22:09:25	2025-11-24 22:09:25	5
68	client_68@alfas.com.ar	68	client_68@alfas.com.ar	$2y$12$IAlks9CJWX6FjoNYP5h6x.eQ5UID0a8nKNNwfNc478OMTmiJMsrLm	f	2025-11-24 22:09:25	client	\N	2025-11-24 22:09:25	2025-11-24 22:09:25	5
69	client_69@alfas.com.ar	69	client_69@alfas.com.ar	$2y$12$4ZOrqOhPYn4RgGpmtrjj4ua5dwFcH29alphas_db_8j69fUL1lxncxXBzFPVJrA3y	f	2025-11-24 22:09:25	client	\N	2025-11-24 22:09:25	2025-11-24 22:09:25	5
70	client_70@alfas.com.ar	70	client_70@alfas.com.ar	$2y$12$p4bch9aRarOg4LL1TzSI3uXx2F/gGUbKJTsvXxnTRVZxF0VR9UQFS	f	2025-11-24 22:09:26	client	\N	2025-11-24 22:09:26	2025-11-24 22:09:26	5
71	client_71@alfas.com.ar	71	client_71@alfas.com.ar	$2y$12$kSos941gNZFfK5JCYHOk9eOb5mWI9V8xUjF5Go2tcVTEZ7iW8NaNi	f	2025-11-24 22:09:26	client	\N	2025-11-24 22:09:26	2025-11-24 22:09:26	5
72	client_72@alfas.com.ar	72	client_72@alfas.com.ar	$2y$12$s/whuVundU8g/IIHuqlZPOPs2yqjYJalphas_db_8j692YkTdasFh/jZ02ChZi3xa	f	2025-11-24 22:09:26	client	\N	2025-11-24 22:09:26	2025-11-24 22:09:26	5
73	client_73@alfas.com.ar	73	client_73@alfas.com.ar	$2y$12$3LQKrwgG4gNzY.m7ytWTs.26pZ1C3aNlIyeCmg0/dpPuIxNbyH38e	f	2025-11-24 22:09:26	client	\N	2025-11-24 22:09:26	2025-11-24 22:09:26	5
74	client_74@alfas.com.ar	74	client_74@alfas.com.ar	$2y$12$zmTtY5d/SJWESjSOzUPdHep5HMOJMR/K/.g91zmRCBsh4KBZ5jBAW	f	2025-11-24 22:09:27	client	\N	2025-11-24 22:09:27	2025-11-24 22:09:27	5
75	client_75@alfas.com.ar	75	client_75@alfas.com.ar	$2y$12$EDykZMAtWSqnTUeK82sbGumFxj/CpKT63DnVfSyrBK2LMqQU6Dpoe	f	2025-11-24 22:09:27	client	\N	2025-11-24 22:09:27	2025-11-24 22:09:27	5
76	client_76@alfas.com.ar	76	client_76@alfas.com.ar	$2y$12$umSZ5731MtPIO0LocIrIa.RXyeTLVzR3eHEH7bRpbAsUlD9TOMy2O	f	2025-11-24 22:09:27	client	\N	2025-11-24 22:09:27	2025-11-24 22:09:27	5
77	client_77@alfas.com.ar	77	client_77@alfas.com.ar	$2y$12$Y9IfVk2Qzbh6wjwCLOVJy.V55HezHqILFQB2cUawRqbeXvFqa8QgW	f	2025-11-24 22:09:27	client	\N	2025-11-24 22:09:27	2025-11-24 22:09:27	5
78	client_78@alfas.com.ar	78	client_78@alfas.com.ar	$2y$12$EdziTx3TvEBMpH.tRjYmxulvtYtZGj5NIIV/7ZfnEHg96BuMVvbsq	f	2025-11-24 22:09:28	client	\N	2025-11-24 22:09:28	2025-11-24 22:09:28	5
79	client_79@alfas.com.ar	79	client_79@alfas.com.ar	$2y$12$M9Z5dij4FzkCxSv7//3AeeKFDygyL2lhETIdjDTSr5tUV5sAdWTfi	f	2025-11-24 22:09:28	client	\N	2025-11-24 22:09:28	2025-11-24 22:09:28	5
80	client_80@alfas.com.ar	80	client_80@alfas.com.ar	$2y$12$UKU/yQj7qk.Qi9/fvEFLe.pvxTAYXPyrxe9pfO7KjQTHwp0TBtfQ6	f	2025-11-24 22:09:28	client	\N	2025-11-24 22:09:28	2025-11-24 22:09:28	5
81	admin@alfas.com.ar	81	admin@alfas.com.ar	$2y$12$5cRWYJbiLxgHa3JbYcNTNO9GqugYxsK6rs1DHbKGfR73M544mgSdm	f	2025-03-27 19:10:52	admin	\N	2025-11-24 22:09:28	2025-11-24 22:09:28	\N
1000	carlos.rodriguez	1000	carlos.rodriguez@palermosoho.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1001	maria.gonzalez	1001	maria.gonzalez@lacabrera.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1002	jorge.martinez	1002	jorge.martinez@tortonipalermo.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1003	laura.fernandez	1003	laura.fernandez@buenosairestours.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1004	roberto.lopez	1004	roberto.lopez@hotelfierro.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1005	ana.sanchez	1005	ana.sanchez@donjulio.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1006	diego.perez	1006	diego.perez@palermobeergarden.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1007	gabriela.romero	1007	gabriela.romero@palermozen.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1008	marcelo.torres	1008	marcelo.torres@galeriachico.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1009	valentina.diaz	1009	valentina.diaz@palermovibes.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1010	sebastian.morales	1010	sebastian.morales@belgranoplaza.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1011	carolina.alvarez	1011	carolina.alvarez@belgranogourmet.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1012	fernando.castro	1012	fernando.castro@martinez.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1013	sofia.vargas	1013	sofia.vargas@riodelaplata.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1014	martin.herrera	1014	martin.herrera@belgranohotel.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1015	lucia.medina	1015	lucia.medina@elmirasol.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1016	pablo.ruiz	1016	pablo.ruiz@antares.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1017	daniela.ortiz	1017	daniela.ortiz@belgranorelax.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1018	gustavo.silva	1018	gustavo.silva@museolarreta.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1019	florencia.ramos	1019	florencia.ramos@belgranobackpackers.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	business_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1020	alejandro.benitez	1020	alejandro.benitez@palermotravel.com.ar	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1021	camila.navarro	1021	camila.navarro@turismopalermosoho.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1022	lucas.molina	1022	lucas.molina@palermotours.com.ar	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1023	juliana.paredes	1023	juliana.paredes@palmohollywoodviajes.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1024	matias.guzman	1024	matias.guzman@destinopalermo.com.ar	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1025	agustina.cabrera	1025	agustina.cabrera@cosmospalermo.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1026	nicolas.vega	1026	nicolas.vega@turismoexpress-palermo.com.ar	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1027	victoria.rios	1027	victoria.rios@mundialpalermo.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1028	facundo.mendoza	1028	facundo.mendoza@palermochico.travel	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1029	micaela.acosta	1029	micaela.acosta@viajerospalermo.com.ar	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1030	rodrigo.gimenez	1030	rodrigo.gimenez@belgranopremier.com.ar	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1031	renata.suarez	1031	renata.suarez@belgranoeite.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1032	tomas.luna	1032	tomas.luna@belgranotravels.com.ar	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1033	antonella.ibanez	1033	antonella.ibanez@belgranomundo.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1034	ezequiel.dominguez	1034	ezequiel.dominguez@destinobelgrano.com.ar	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1035	milagros.cortes	1035	milagros.cortes@pacificobelgrano.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1036	ignacio.caceres	1036	ignacio.caceres@globalbelgrano.com.ar	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1037	catalina.flores	1037	catalina.flores@surtravelbelgrano.com	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1038	maximiliano.reyes	1038	maximiliano.reyes@belgrano-vip.travel	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
1039	jazmin.campos	1039	jazmin.campos@viajeroscnorte-belgrano.com.ar	$2y$10$elbV6DsCtaVi8U.FFoZxZuayHf/kHREPBYO8lg2mSC2FgXqaF3EAK	f	2025-12-07 16:28:18	agency_user	\N	2025-12-07 16:28:18	2025-12-07 16:28:18	5
\.


--
-- Name: agencies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.agencies_id_seq', 1020, false);


--
-- Name: agreements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.agreements_id_seq', 1, false);


--
-- Name: alfa_modules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.alfa_modules_id_seq', 1, false);


--
-- Name: alfa_zone_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.alfa_zone_assignments_id_seq', 1, false);


--
-- Name: businesses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.businesses_id_seq', 1020, false);


--
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.categories_id_seq', 1, false);


--
-- Name: category_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.category_product_id_seq', 1, false);


--
-- Name: cities_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.cities_id_seq', 1, false);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.failed_jobs_id_seq', 1, false);


--
-- Name: files_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.files_id_seq', 100, true);


--
-- Name: invitations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.invitations_id_seq', 1, false);


--
-- Name: invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.invoices_id_seq', 1, true);


--
-- Name: market_products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.market_products_id_seq', 1, false);


--
-- Name: mercado_pago_invoices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.mercado_pago_invoices_id_seq', 1, true);


--
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.migrations_id_seq', 51, true);


--
-- Name: neighborhoods_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.neighborhoods_id_seq', 48, true);


--
-- Name: people_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.people_id_seq', 1040, false);


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.personal_access_tokens_id_seq', 22, true);


--
-- Name: plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.plans_id_seq', 1, true);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.products_id_seq', 100, true);


--
-- Name: purchases_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.purchases_id_seq', 1, false);


--
-- Name: revenue_distribution_rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.revenue_distribution_rules_id_seq', 6, true);


--
-- Name: revenue_distributions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.revenue_distributions_id_seq', 1, false);


--
-- Name: states_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.states_id_seq', 24, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: db
--

SELECT pg_catalog.setval('public.users_id_seq', 1040, false);


--
-- Name: agencies agencies_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agencies
    ADD CONSTRAINT agencies_pkey PRIMARY KEY (id);


--
-- Name: agreements agreements_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agreements
    ADD CONSTRAINT agreements_pkey PRIMARY KEY (id);


--
-- Name: alfa_modules alfa_modules_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.alfa_modules
    ADD CONSTRAINT alfa_modules_pkey PRIMARY KEY (id);


--
-- Name: modulables alfa_zone_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.modulables
    ADD CONSTRAINT alfa_zone_assignments_pkey PRIMARY KEY (id);


--
-- Name: modulables alfa_zone_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.modulables
    ADD CONSTRAINT alfa_zone_unique UNIQUE (alfa_module_id, modulable_id, modulable_type);


--
-- Name: businesses businesses_logo_id_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.businesses
    ADD CONSTRAINT businesses_logo_id_unique UNIQUE (logo_id);


--
-- Name: businesses businesses_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.businesses
    ADD CONSTRAINT businesses_pkey PRIMARY KEY (id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: categories categories_slug_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_slug_unique UNIQUE (slug);


--
-- Name: category_product category_product_category_id_product_id_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.category_product
    ADD CONSTRAINT category_product_category_id_product_id_unique UNIQUE (category_id, product_id);


--
-- Name: category_product category_product_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.category_product
    ADD CONSTRAINT category_product_pkey PRIMARY KEY (id);


--
-- Name: cities cities_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.cities
    ADD CONSTRAINT cities_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);


--
-- Name: files files_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.files
    ADD CONSTRAINT files_pkey PRIMARY KEY (id);


--
-- Name: invitations invitations_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invitations
    ADD CONSTRAINT invitations_pkey PRIMARY KEY (id);


--
-- Name: invitations invitations_token_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invitations
    ADD CONSTRAINT invitations_token_unique UNIQUE (token);


--
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- Name: market_products market_products_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.market_products
    ADD CONSTRAINT market_products_pkey PRIMARY KEY (id);


--
-- Name: mercado_pago_invoices mercado_pago_invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.mercado_pago_invoices
    ADD CONSTRAINT mercado_pago_invoices_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: neighborhoods neighborhoods_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.neighborhoods
    ADD CONSTRAINT neighborhoods_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);


--
-- Name: people people_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.people
    ADD CONSTRAINT people_pkey PRIMARY KEY (id);


--
-- Name: personal_access_tokens personal_access_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_pkey PRIMARY KEY (id);


--
-- Name: personal_access_tokens personal_access_tokens_token_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_token_unique UNIQUE (token);


--
-- Name: plans plans_file_id_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_file_id_unique UNIQUE (file_id);


--
-- Name: plans plans_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_pkey PRIMARY KEY (id);


--
-- Name: plans plans_token_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_token_unique UNIQUE (token);


--
-- Name: products products_file_id_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_file_id_unique UNIQUE (file_id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: purchases purchases_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_pkey PRIMARY KEY (id);


--
-- Name: revenue_distribution_rules revenue_distribution_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.revenue_distribution_rules
    ADD CONSTRAINT revenue_distribution_rules_pkey PRIMARY KEY (id);


--
-- Name: revenue_distributions revenue_distributions_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.revenue_distributions
    ADD CONSTRAINT revenue_distributions_pkey PRIMARY KEY (id);


--
-- Name: states states_iso31662_code_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.states
    ADD CONSTRAINT states_iso31662_code_unique UNIQUE (iso31662_code);


--
-- Name: states states_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.states
    ADD CONSTRAINT states_pkey PRIMARY KEY (id);


--
-- Name: revenue_distribution_rules unique_rule_combination_geo; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.revenue_distribution_rules
    ADD CONSTRAINT unique_rule_combination_geo UNIQUE (invoice_type, alfa_module_id, receiver_role, location_context);


--
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- Name: users users_person_id_unique; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_person_id_unique UNIQUE (person_id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: alfa_zone_assignments_alfa_module_id_assignable_type_index; Type: INDEX; Schema: public; Owner: db
--

CREATE INDEX alfa_zone_assignments_alfa_module_id_assignable_type_index ON public.modulables USING btree (alfa_module_id, modulable_type);


--
-- Name: alfa_zone_assignments_assignable_type_assignable_id_index; Type: INDEX; Schema: public; Owner: db
--

CREATE INDEX alfa_zone_assignments_assignable_type_assignable_id_index ON public.modulables USING btree (modulable_type, modulable_id);


--
-- Name: neighborhoods_city_id_index; Type: INDEX; Schema: public; Owner: db
--

CREATE INDEX neighborhoods_city_id_index ON public.neighborhoods USING btree (city_id);


--
-- Name: neighborhoods_name_index; Type: INDEX; Schema: public; Owner: db
--

CREATE INDEX neighborhoods_name_index ON public.neighborhoods USING btree (name);


--
-- Name: personal_access_tokens_tokenable_type_tokenable_id_index; Type: INDEX; Schema: public; Owner: db
--

CREATE INDEX personal_access_tokens_tokenable_type_tokenable_id_index ON public.personal_access_tokens USING btree (tokenable_type, tokenable_id);


--
-- Name: revenue_distribution_rules_invoice_type_alfa_module_id_index; Type: INDEX; Schema: public; Owner: db
--

CREATE INDEX revenue_distribution_rules_invoice_type_alfa_module_id_index ON public.revenue_distribution_rules USING btree (invoice_type, alfa_module_id);


--
-- Name: revenue_distributions_invoice_id_index; Type: INDEX; Schema: public; Owner: db
--

CREATE INDEX revenue_distributions_invoice_id_index ON public.revenue_distributions USING btree (invoice_id);


--
-- Name: revenue_distributions_receiver_person_id_index; Type: INDEX; Schema: public; Owner: db
--

CREATE INDEX revenue_distributions_receiver_person_id_index ON public.revenue_distributions USING btree (receiver_person_id);


--
-- Name: revenue_distributions_receiver_person_id_withdrawn_at_index; Type: INDEX; Schema: public; Owner: db
--

CREATE INDEX revenue_distributions_receiver_person_id_withdrawn_at_index ON public.revenue_distributions USING btree (receiver_person_id, withdrawn_at);


--
-- Name: revenue_distributions_status_index; Type: INDEX; Schema: public; Owner: db
--

CREATE INDEX revenue_distributions_status_index ON public.revenue_distributions USING btree (status);


--
-- Name: agencies agencies_alfa_module_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agencies
    ADD CONSTRAINT agencies_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES public.alfa_modules(id) ON DELETE SET NULL;


--
-- Name: agencies agencies_city_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agencies
    ADD CONSTRAINT agencies_city_id_foreign FOREIGN KEY (city_id) REFERENCES public.cities(id) ON DELETE SET NULL;


--
-- Name: agencies agencies_neighborhood_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agencies
    ADD CONSTRAINT agencies_neighborhood_id_foreign FOREIGN KEY (neighborhood_id) REFERENCES public.neighborhoods(id) ON DELETE SET NULL;


--
-- Name: agencies agencies_owner_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agencies
    ADD CONSTRAINT agencies_owner_id_foreign FOREIGN KEY (owner_id) REFERENCES public.people(id) ON DELETE CASCADE;


--
-- Name: agencies agencies_state_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agencies
    ADD CONSTRAINT agencies_state_id_foreign FOREIGN KEY (state_id) REFERENCES public.states(id) ON DELETE SET NULL;


--
-- Name: agreements agreements_agency_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agreements
    ADD CONSTRAINT agreements_agency_id_foreign FOREIGN KEY (agency_id) REFERENCES public.agencies(id) ON DELETE CASCADE;


--
-- Name: agreements agreements_business_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.agreements
    ADD CONSTRAINT agreements_business_id_foreign FOREIGN KEY (business_id) REFERENCES public.businesses(id) ON DELETE CASCADE;


--
-- Name: modulables alfa_zone_assignments_alfa_module_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.modulables
    ADD CONSTRAINT alfa_zone_assignments_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES public.alfa_modules(id) ON DELETE CASCADE;


--
-- Name: businesses businesses_alfa_module_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.businesses
    ADD CONSTRAINT businesses_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES public.alfa_modules(id) ON DELETE SET NULL;


--
-- Name: businesses businesses_city_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.businesses
    ADD CONSTRAINT businesses_city_id_foreign FOREIGN KEY (city_id) REFERENCES public.cities(id) ON DELETE CASCADE;


--
-- Name: businesses businesses_logo_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.businesses
    ADD CONSTRAINT businesses_logo_id_foreign FOREIGN KEY (logo_id) REFERENCES public.files(id) ON DELETE CASCADE;


--
-- Name: businesses businesses_neighborhood_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.businesses
    ADD CONSTRAINT businesses_neighborhood_id_foreign FOREIGN KEY (neighborhood_id) REFERENCES public.neighborhoods(id) ON DELETE SET NULL;


--
-- Name: businesses businesses_state_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.businesses
    ADD CONSTRAINT businesses_state_id_foreign FOREIGN KEY (state_id) REFERENCES public.states(id) ON DELETE SET NULL;


--
-- Name: category_product category_product_category_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.category_product
    ADD CONSTRAINT category_product_category_id_foreign FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE CASCADE;


--
-- Name: category_product category_product_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.category_product
    ADD CONSTRAINT category_product_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: cities cities_state_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.cities
    ADD CONSTRAINT cities_state_id_foreign FOREIGN KEY (state_id) REFERENCES public.states(id) ON DELETE CASCADE;


--
-- Name: invitations invitations_alfa_module_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invitations
    ADD CONSTRAINT invitations_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES public.alfa_modules(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_agency_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_agency_id_foreign FOREIGN KEY (agency_id) REFERENCES public.agencies(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_billing_city_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_billing_city_id_foreign FOREIGN KEY (billing_city_id) REFERENCES public.cities(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_business_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_business_id_foreign FOREIGN KEY (business_id) REFERENCES public.businesses(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_buyer_person_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_buyer_person_id_foreign FOREIGN KEY (buyer_person_id) REFERENCES public.people(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_plan_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_plan_id_foreign FOREIGN KEY (plan_id) REFERENCES public.plans(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_seller_person_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_seller_person_id_foreign FOREIGN KEY (seller_person_id) REFERENCES public.people(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_service_city_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_service_city_id_foreign FOREIGN KEY (service_city_id) REFERENCES public.cities(id) ON DELETE SET NULL;


--
-- Name: market_products market_products_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.market_products
    ADD CONSTRAINT market_products_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: market_products market_products_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.market_products
    ADD CONSTRAINT market_products_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: mercado_pago_invoices mercado_pago_invoices_invoice_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.mercado_pago_invoices
    ADD CONSTRAINT mercado_pago_invoices_invoice_id_foreign FOREIGN KEY (invoice_id) REFERENCES public.invoices(id) ON DELETE CASCADE;


--
-- Name: neighborhoods neighborhoods_city_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.neighborhoods
    ADD CONSTRAINT neighborhoods_city_id_foreign FOREIGN KEY (city_id) REFERENCES public.cities(id) ON DELETE CASCADE;


--
-- Name: people people_agency_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.people
    ADD CONSTRAINT people_agency_id_foreign FOREIGN KEY (agency_id) REFERENCES public.agencies(id) ON DELETE SET NULL;


--
-- Name: people people_business_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.people
    ADD CONSTRAINT people_business_id_foreign FOREIGN KEY (business_id) REFERENCES public.businesses(id) ON DELETE SET NULL;


--
-- Name: people people_city_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.people
    ADD CONSTRAINT people_city_id_foreign FOREIGN KEY (city_id) REFERENCES public.cities(id) ON DELETE SET NULL;


--
-- Name: people people_neighborhood_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.people
    ADD CONSTRAINT people_neighborhood_id_foreign FOREIGN KEY (neighborhood_id) REFERENCES public.neighborhoods(id) ON DELETE SET NULL;


--
-- Name: people people_state_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.people
    ADD CONSTRAINT people_state_id_foreign FOREIGN KEY (state_id) REFERENCES public.states(id) ON DELETE SET NULL;


--
-- Name: plans plans_alfa_module_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES public.alfa_modules(id) ON DELETE SET NULL;


--
-- Name: plans plans_city_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_city_id_foreign FOREIGN KEY (city_id) REFERENCES public.cities(id) ON DELETE CASCADE;


--
-- Name: plans plans_file_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_file_id_foreign FOREIGN KEY (file_id) REFERENCES public.files(id) ON DELETE CASCADE;


--
-- Name: plans plans_invoice_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_invoice_id_foreign FOREIGN KEY (invoice_id) REFERENCES public.invoices(id) ON DELETE CASCADE;


--
-- Name: plans plans_neighborhood_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_neighborhood_id_foreign FOREIGN KEY (neighborhood_id) REFERENCES public.neighborhoods(id) ON DELETE SET NULL;


--
-- Name: plans plans_temp_city_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_temp_city_id_foreign FOREIGN KEY (temp_city_id) REFERENCES public.cities(id) ON DELETE SET NULL;


--
-- Name: plans plans_temp_neighborhood_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_temp_neighborhood_id_foreign FOREIGN KEY (temp_neighborhood_id) REFERENCES public.neighborhoods(id) ON DELETE SET NULL;


--
-- Name: plans plans_temp_state_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.plans
    ADD CONSTRAINT plans_temp_state_id_foreign FOREIGN KEY (temp_state_id) REFERENCES public.states(id) ON DELETE SET NULL;


--
-- Name: products products_alfa_module_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES public.alfa_modules(id) ON DELETE SET NULL;


--
-- Name: products products_business_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_business_id_foreign FOREIGN KEY (business_id) REFERENCES public.businesses(id) ON DELETE CASCADE;


--
-- Name: products products_file_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_file_id_foreign FOREIGN KEY (file_id) REFERENCES public.files(id) ON DELETE CASCADE;


--
-- Name: purchases purchases_invoice_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_invoice_id_foreign FOREIGN KEY (invoice_id) REFERENCES public.invoices(id) ON DELETE CASCADE;


--
-- Name: purchases purchases_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: purchases purchases_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: revenue_distribution_rules revenue_distribution_rules_alfa_module_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.revenue_distribution_rules
    ADD CONSTRAINT revenue_distribution_rules_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES public.alfa_modules(id) ON DELETE CASCADE;


--
-- Name: revenue_distributions revenue_distributions_invoice_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.revenue_distributions
    ADD CONSTRAINT revenue_distributions_invoice_id_foreign FOREIGN KEY (invoice_id) REFERENCES public.invoices(id) ON DELETE CASCADE;


--
-- Name: revenue_distributions revenue_distributions_receiver_person_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.revenue_distributions
    ADD CONSTRAINT revenue_distributions_receiver_person_id_foreign FOREIGN KEY (receiver_person_id) REFERENCES public.people(id) ON DELETE SET NULL;


--
-- Name: revenue_distributions revenue_distributions_revenue_distribution_rule_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.revenue_distributions
    ADD CONSTRAINT revenue_distributions_revenue_distribution_rule_id_foreign FOREIGN KEY (revenue_distribution_rule_id) REFERENCES public.revenue_distribution_rules(id) ON DELETE CASCADE;


--
-- Name: users users_alfa_module_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES public.alfa_modules(id) ON DELETE SET NULL;


--
-- Name: users users_person_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: db
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_person_id_foreign FOREIGN KEY (person_id) REFERENCES public.people(id) ON DELETE CASCADE;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: db
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: -; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE db GRANT ALL ON SEQUENCES TO db;


--
-- Name: DEFAULT PRIVILEGES FOR TYPES; Type: DEFAULT ACL; Schema: -; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE db GRANT ALL ON TYPES TO db;


--
-- Name: DEFAULT PRIVILEGES FOR FUNCTIONS; Type: DEFAULT ACL; Schema: -; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE db GRANT ALL ON FUNCTIONS TO db;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: -; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE db GRANT SELECT,INSERT,REFERENCES,DELETE,TRIGGER,TRUNCATE,UPDATE ON TABLES TO db;


--
-- PostgreSQL database dump complete
--

\unrestrict FmqqdanVmJu1A8sO6PNqxzIWuWIcauog3jWqdDl7zsCsCPxN9DIjCi0Hmn4ZpRm

