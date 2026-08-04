-- Alfas database schema (structure only, no data)

-- Generated from staging dump 2026-06-26



CREATE TABLE agencies (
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

CREATE TABLE agreements (
    id bigint NOT NULL,
    business_id bigint,
    agency_id bigint NOT NULL,
    start_date date,
    end_date date,
    profit boolean NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    token character varying(64),
    host_email character varying(255),
    accepted boolean DEFAULT false NOT NULL
);

CREATE TABLE alfa_modules (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    client_price numeric(8,2) DEFAULT 29.99 CONSTRAINT alfa_modules_price_not_null NOT NULL,
    market_markup numeric(5,2) DEFAULT '50'::numeric NOT NULL,
    minimum_discount_threshold numeric(10,2) DEFAULT '20000'::numeric NOT NULL,
    agent_price numeric(8,2),
    plan_duration integer,
    marketplace_listing_duration integer,
    purchase_redemption_days integer DEFAULT 2 NOT NULL
);

CREATE TABLE modulables (
    id bigint CONSTRAINT alfa_zone_assignments_id_not_null NOT NULL,
    alfa_module_id bigint CONSTRAINT alfa_zone_assignments_alfa_module_id_not_null NOT NULL,
    modulable_type character varying(255) CONSTRAINT alfa_zone_assignments_assignable_type_not_null NOT NULL,
    modulable_id bigint CONSTRAINT alfa_zone_assignments_assignable_id_not_null NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);

CREATE TABLE alfa_zones (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    city_id bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);

CREATE TABLE businesses (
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
    address character varying(255),
    mp_access_token text,
    mp_refresh_token text,
    mp_user_id character varying(255),
    mp_public_key character varying(255),
    mp_token_expires_at timestamp(0) without time zone,
    company_email character varying(255)
);

CREATE TABLE categories (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    description text,
    color character varying(255),
    icon character varying(255),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    alfa_module_id bigint NOT NULL
);

CREATE TABLE category_product (
    id bigint NOT NULL,
    category_id bigint NOT NULL,
    product_id bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);

CREATE TABLE cities (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    state_id smallint NOT NULL,
    postal_code smallint NOT NULL,
    alfa_zone boolean DEFAULT false NOT NULL,
    nomenclature integer DEFAULT 1 NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);

CREATE TABLE failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection text NOT NULL,
    queue text NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);

CREATE TABLE files (
    id bigint NOT NULL,
    file_path character varying(255) NOT NULL,
    file_name character varying(255) NOT NULL,
    mime_type character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);

CREATE TABLE invitations (
    id bigint NOT NULL,
    email character varying(255) NOT NULL,
    role character varying(255) NOT NULL,
    token character varying(64) NOT NULL,
    used boolean DEFAULT false NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    alfa_module_id bigint,
    pays_plan boolean
);

CREATE TABLE invoices (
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
    CONSTRAINT invoices_invoice_type_check CHECK (((invoice_type)::text = ANY ((ARRAY['direct_plan_purchase'::character varying, 'local_product_purchase'::character varying, 'agency_plan_sale'::character varying, 'host_plan_sale'::character varying, 'marketplace_product_purchase'::character varying, 'platform_marketplace_sale'::character varying, 'host_marketplace_product_purchase'::character varying, 'admin_invitation_marketplace_product_purchase'::character varying])::text[]))),
    CONSTRAINT invoices_payment_status_check CHECK (((payment_status)::text = ANY (ARRAY[('pending'::character varying)::text, ('partial'::character varying)::text, ('completed'::character varying)::text, ('failed'::character varying)::text]))),
    CONSTRAINT invoices_status_check CHECK (((status)::text = ANY (ARRAY[('draft'::character varying)::text, ('pending'::character varying)::text, ('paid'::character varying)::text, ('overdue'::character varying)::text, ('cancelled'::character varying)::text, ('refunded'::character varying)::text])))
);

CREATE TABLE market_products (
    id bigint NOT NULL,
    product_id bigint NOT NULL,
    user_id bigint NOT NULL,
    status character varying(255) DEFAULT 'available'::character varying NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    seller_type character varying(255) DEFAULT 'client'::character varying NOT NULL,
    plan_id bigint,
    expires_at timestamp(0) without time zone,
    CONSTRAINT market_products_seller_type_check CHECK (((seller_type)::text = ANY (ARRAY[('client'::character varying)::text, ('platform'::character varying)::text]))),
    CONSTRAINT market_products_status_check CHECK (((status)::text = ANY (ARRAY['available'::text, 'sold'::text, 'expired'::text])))
);

CREATE TABLE mercado_pago_invoices (
    id bigint NOT NULL,
    invoice_id bigint NOT NULL,
    payment_id character varying(255) NOT NULL,
    status character varying(255),
    status_detail character varying(255),
    payment_type_id character varying(255),
    payment_method_id character varying(255),
    preference_id character varying(255),
    external_reference text NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);

CREATE TABLE migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);

CREATE TABLE neighborhoods (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    postal_code character varying(255),
    city_id bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    district character varying(255),
    alfa_zone_id bigint
);

CREATE TABLE password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone
);

CREATE TABLE people (
    id bigint NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255) NOT NULL,
    city_id bigint,
    state_id smallint,
    business_id bigint,
    agency_id bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    neighborhood_id bigint,
    mp_alias character varying(255),
    tax_id character varying(20),
    cbu_cvu character varying(22)
);

CREATE TABLE personal_access_tokens (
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

CREATE TABLE plans (
    id bigint NOT NULL,
    user_email character varying(255) NOT NULL,
    invoice_id bigint,
    file_id bigint,
    city_id bigint,
    token character varying(64) NOT NULL,
    active boolean DEFAULT false NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    acquisition_method character varying(255) DEFAULT 'invitation'::character varying NOT NULL,
    alfa_module_id bigint,
    temp_state_id smallint,
    temp_city_id bigint,
    temp_neighborhood_id bigint,
    neighborhood_id bigint,
    starting_at timestamp(0) without time zone,
    ending_at timestamp(0) without time zone,
    marketplace_processed_at timestamp(0) without time zone,
    start_notified_at timestamp(0) without time zone,
    CONSTRAINT plans_acquisition_method_check CHECK (((acquisition_method)::text = ANY (ARRAY[('purchase'::character varying)::text, ('invitation'::character varying)::text, ('admin_invitation'::character varying)::text])))
);

CREATE TABLE products (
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

CREATE TABLE purchases (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    product_id bigint NOT NULL,
    invoice_id bigint,
    quantity integer NOT NULL,
    total_price numeric(10,2) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    status character varying(20) DEFAULT 'paid'::character varying NOT NULL,
    expires_at timestamp(0) without time zone
);

CREATE TABLE revenue_distribution_rules (
    id bigint NOT NULL,
    invoice_type character varying(255) NOT NULL,
    alfa_module_id bigint,
    receiver_role character varying(255) NOT NULL,
    percentage numeric(5,2) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    location_context character varying(255),
    amount_source character varying(255) DEFAULT 'total_paid'::character varying NOT NULL,
    geographic_scope character varying(255),
    CONSTRAINT revenue_distribution_rules_amount_source_check CHECK (((amount_source)::text = ANY (ARRAY[('total_paid'::character varying)::text, ('business_expected_price'::character varying)::text, ('platform_markup_amount'::character varying)::text, ('subtotal'::character varying)::text, ('tax_amount'::character varying)::text, ('business_discount_amount'::character varying)::text, ('original_price'::character varying)::text])))
);

CREATE TABLE revenue_distributions (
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
    withdrawn_at timestamp(0) without time zone,
    transfer_reference character varying(255)
);

CREATE TABLE states (
    id smallint NOT NULL,
    name character varying(50) NOT NULL,
    iso31662_code character(4) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);

CREATE TABLE users (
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
    pays_plan boolean,
    CONSTRAINT users_role_check CHECK (((role)::text = ANY (ARRAY[('admin'::character varying)::text, ('tourist'::character varying)::text, ('agency_user'::character varying)::text, ('host_user'::character varying)::text, ('business_user'::character varying)::text, ('external_user'::character varying)::text, ('client'::character varying)::text])))
);



ALTER TABLE ONLY agencies
    ADD CONSTRAINT agencies_pkey PRIMARY KEY (id);

ALTER TABLE ONLY agreements
    ADD CONSTRAINT agreements_pkey PRIMARY KEY (id);

ALTER TABLE ONLY alfa_modules
    ADD CONSTRAINT alfa_modules_pkey PRIMARY KEY (id);

ALTER TABLE ONLY modulables
    ADD CONSTRAINT alfa_zone_assignments_pkey PRIMARY KEY (id);

ALTER TABLE ONLY alfa_zones
    ADD CONSTRAINT alfa_zones_pkey PRIMARY KEY (id);

ALTER TABLE ONLY businesses
    ADD CONSTRAINT businesses_pkey PRIMARY KEY (id);

ALTER TABLE ONLY categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);

ALTER TABLE ONLY category_product
    ADD CONSTRAINT category_product_pkey PRIMARY KEY (id);

ALTER TABLE ONLY cities
    ADD CONSTRAINT cities_pkey PRIMARY KEY (id);

ALTER TABLE ONLY failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);

ALTER TABLE ONLY files
    ADD CONSTRAINT files_pkey PRIMARY KEY (id);

ALTER TABLE ONLY invitations
    ADD CONSTRAINT invitations_pkey PRIMARY KEY (id);

ALTER TABLE ONLY invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);

ALTER TABLE ONLY market_products
    ADD CONSTRAINT market_products_pkey PRIMARY KEY (id);

ALTER TABLE ONLY mercado_pago_invoices
    ADD CONSTRAINT mercado_pago_invoices_pkey PRIMARY KEY (id);

ALTER TABLE ONLY migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);

ALTER TABLE ONLY neighborhoods
    ADD CONSTRAINT neighborhoods_pkey PRIMARY KEY (id);

ALTER TABLE ONLY password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);

ALTER TABLE ONLY people
    ADD CONSTRAINT people_pkey PRIMARY KEY (id);

ALTER TABLE ONLY personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_pkey PRIMARY KEY (id);

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_pkey PRIMARY KEY (id);

ALTER TABLE ONLY products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);

ALTER TABLE ONLY purchases
    ADD CONSTRAINT purchases_pkey PRIMARY KEY (id);

ALTER TABLE ONLY revenue_distribution_rules
    ADD CONSTRAINT revenue_distribution_rules_pkey PRIMARY KEY (id);

ALTER TABLE ONLY revenue_distributions
    ADD CONSTRAINT revenue_distributions_pkey PRIMARY KEY (id);

ALTER TABLE ONLY states
    ADD CONSTRAINT states_pkey PRIMARY KEY (id);

ALTER TABLE ONLY users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);



ALTER TABLE ONLY modulables
    ADD CONSTRAINT alfa_zone_unique UNIQUE (alfa_module_id, modulable_id, modulable_type);

ALTER TABLE ONLY businesses
    ADD CONSTRAINT businesses_logo_id_unique UNIQUE (logo_id);

ALTER TABLE ONLY categories
    ADD CONSTRAINT categories_slug_unique UNIQUE (slug);

ALTER TABLE ONLY category_product
    ADD CONSTRAINT category_product_category_id_product_id_unique UNIQUE (category_id, product_id);

ALTER TABLE ONLY failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);

ALTER TABLE ONLY invitations
    ADD CONSTRAINT invitations_token_unique UNIQUE (token);

ALTER TABLE ONLY personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_token_unique UNIQUE (token);

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_file_id_unique UNIQUE (file_id);

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_token_unique UNIQUE (token);

ALTER TABLE ONLY products
    ADD CONSTRAINT products_file_id_unique UNIQUE (file_id);

ALTER TABLE ONLY states
    ADD CONSTRAINT states_iso31662_code_unique UNIQUE (iso31662_code);

ALTER TABLE ONLY revenue_distribution_rules
    ADD CONSTRAINT unique_rule_combination_geo UNIQUE (invoice_type, alfa_module_id, receiver_role, location_context);

ALTER TABLE ONLY users
    ADD CONSTRAINT users_email_unique UNIQUE (email);

ALTER TABLE ONLY users
    ADD CONSTRAINT users_person_id_unique UNIQUE (person_id);



ALTER TABLE ONLY agencies
    ADD CONSTRAINT agencies_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES alfa_modules(id) ON DELETE SET NULL;

ALTER TABLE ONLY agencies
    ADD CONSTRAINT agencies_city_id_foreign FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE SET NULL;

ALTER TABLE ONLY agencies
    ADD CONSTRAINT agencies_neighborhood_id_foreign FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods(id) ON DELETE SET NULL;

ALTER TABLE ONLY agencies
    ADD CONSTRAINT agencies_owner_id_foreign FOREIGN KEY (owner_id) REFERENCES people(id) ON DELETE CASCADE;

ALTER TABLE ONLY agencies
    ADD CONSTRAINT agencies_state_id_foreign FOREIGN KEY (state_id) REFERENCES states(id) ON DELETE SET NULL;

ALTER TABLE ONLY agreements
    ADD CONSTRAINT agreements_agency_id_foreign FOREIGN KEY (agency_id) REFERENCES agencies(id) ON DELETE CASCADE;

ALTER TABLE ONLY agreements
    ADD CONSTRAINT agreements_business_id_foreign FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;

ALTER TABLE ONLY modulables
    ADD CONSTRAINT alfa_zone_assignments_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES alfa_modules(id) ON DELETE CASCADE;

ALTER TABLE ONLY alfa_zones
    ADD CONSTRAINT alfa_zones_city_id_foreign FOREIGN KEY (city_id) REFERENCES cities(id);

ALTER TABLE ONLY businesses
    ADD CONSTRAINT businesses_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES alfa_modules(id) ON DELETE SET NULL;

ALTER TABLE ONLY businesses
    ADD CONSTRAINT businesses_city_id_foreign FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE CASCADE;

ALTER TABLE ONLY businesses
    ADD CONSTRAINT businesses_logo_id_foreign FOREIGN KEY (logo_id) REFERENCES files(id) ON DELETE CASCADE;

ALTER TABLE ONLY businesses
    ADD CONSTRAINT businesses_neighborhood_id_foreign FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods(id) ON DELETE SET NULL;

ALTER TABLE ONLY businesses
    ADD CONSTRAINT businesses_state_id_foreign FOREIGN KEY (state_id) REFERENCES states(id) ON DELETE SET NULL;

ALTER TABLE ONLY categories
    ADD CONSTRAINT categories_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES alfa_modules(id) ON DELETE CASCADE;

ALTER TABLE ONLY category_product
    ADD CONSTRAINT category_product_category_id_foreign FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE;

ALTER TABLE ONLY category_product
    ADD CONSTRAINT category_product_product_id_foreign FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;

ALTER TABLE ONLY cities
    ADD CONSTRAINT cities_state_id_foreign FOREIGN KEY (state_id) REFERENCES states(id) ON DELETE CASCADE;

ALTER TABLE ONLY invitations
    ADD CONSTRAINT invitations_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES alfa_modules(id) ON DELETE SET NULL;

ALTER TABLE ONLY invoices
    ADD CONSTRAINT invoices_agency_id_foreign FOREIGN KEY (agency_id) REFERENCES agencies(id) ON DELETE SET NULL;

ALTER TABLE ONLY invoices
    ADD CONSTRAINT invoices_billing_city_id_foreign FOREIGN KEY (billing_city_id) REFERENCES cities(id) ON DELETE SET NULL;

ALTER TABLE ONLY invoices
    ADD CONSTRAINT invoices_business_id_foreign FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE SET NULL;

ALTER TABLE ONLY invoices
    ADD CONSTRAINT invoices_buyer_person_id_foreign FOREIGN KEY (buyer_person_id) REFERENCES people(id) ON DELETE SET NULL;

ALTER TABLE ONLY invoices
    ADD CONSTRAINT invoices_plan_id_foreign FOREIGN KEY (plan_id) REFERENCES plans(id) ON DELETE SET NULL;

ALTER TABLE ONLY invoices
    ADD CONSTRAINT invoices_seller_person_id_foreign FOREIGN KEY (seller_person_id) REFERENCES people(id) ON DELETE SET NULL;

ALTER TABLE ONLY invoices
    ADD CONSTRAINT invoices_service_city_id_foreign FOREIGN KEY (service_city_id) REFERENCES cities(id) ON DELETE SET NULL;

ALTER TABLE ONLY market_products
    ADD CONSTRAINT market_products_plan_id_foreign FOREIGN KEY (plan_id) REFERENCES plans(id) ON DELETE SET NULL;

ALTER TABLE ONLY market_products
    ADD CONSTRAINT market_products_product_id_foreign FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;

ALTER TABLE ONLY market_products
    ADD CONSTRAINT market_products_user_id_foreign FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE ONLY mercado_pago_invoices
    ADD CONSTRAINT mercado_pago_invoices_invoice_id_foreign FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE;

ALTER TABLE ONLY neighborhoods
    ADD CONSTRAINT neighborhoods_alfa_zone_id_foreign FOREIGN KEY (alfa_zone_id) REFERENCES alfa_zones(id) ON DELETE SET NULL;

ALTER TABLE ONLY neighborhoods
    ADD CONSTRAINT neighborhoods_city_id_foreign FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE CASCADE;

ALTER TABLE ONLY people
    ADD CONSTRAINT people_agency_id_foreign FOREIGN KEY (agency_id) REFERENCES agencies(id) ON DELETE SET NULL;

ALTER TABLE ONLY people
    ADD CONSTRAINT people_business_id_foreign FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE SET NULL;

ALTER TABLE ONLY people
    ADD CONSTRAINT people_city_id_foreign FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE SET NULL;

ALTER TABLE ONLY people
    ADD CONSTRAINT people_neighborhood_id_foreign FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods(id) ON DELETE SET NULL;

ALTER TABLE ONLY people
    ADD CONSTRAINT people_state_id_foreign FOREIGN KEY (state_id) REFERENCES states(id) ON DELETE SET NULL;

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES alfa_modules(id) ON DELETE SET NULL;

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_city_id_foreign FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE CASCADE;

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_file_id_foreign FOREIGN KEY (file_id) REFERENCES files(id) ON DELETE CASCADE;

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_invoice_id_foreign FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE;

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_neighborhood_id_foreign FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods(id) ON DELETE SET NULL;

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_temp_city_id_foreign FOREIGN KEY (temp_city_id) REFERENCES cities(id) ON DELETE SET NULL;

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_temp_neighborhood_id_foreign FOREIGN KEY (temp_neighborhood_id) REFERENCES neighborhoods(id) ON DELETE SET NULL;

ALTER TABLE ONLY plans
    ADD CONSTRAINT plans_temp_state_id_foreign FOREIGN KEY (temp_state_id) REFERENCES states(id) ON DELETE SET NULL;

ALTER TABLE ONLY products
    ADD CONSTRAINT products_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES alfa_modules(id) ON DELETE SET NULL;

ALTER TABLE ONLY products
    ADD CONSTRAINT products_business_id_foreign FOREIGN KEY (business_id) REFERENCES businesses(id) ON DELETE CASCADE;

ALTER TABLE ONLY products
    ADD CONSTRAINT products_file_id_foreign FOREIGN KEY (file_id) REFERENCES files(id) ON DELETE CASCADE;

ALTER TABLE ONLY purchases
    ADD CONSTRAINT purchases_invoice_id_foreign FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE;

ALTER TABLE ONLY purchases
    ADD CONSTRAINT purchases_product_id_foreign FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;

ALTER TABLE ONLY purchases
    ADD CONSTRAINT purchases_user_id_foreign FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

ALTER TABLE ONLY revenue_distribution_rules
    ADD CONSTRAINT revenue_distribution_rules_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES alfa_modules(id) ON DELETE CASCADE;

ALTER TABLE ONLY revenue_distributions
    ADD CONSTRAINT revenue_distributions_invoice_id_foreign FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE;

ALTER TABLE ONLY revenue_distributions
    ADD CONSTRAINT revenue_distributions_receiver_person_id_foreign FOREIGN KEY (receiver_person_id) REFERENCES people(id) ON DELETE SET NULL;

ALTER TABLE ONLY revenue_distributions
    ADD CONSTRAINT revenue_distributions_revenue_distribution_rule_id_foreign FOREIGN KEY (revenue_distribution_rule_id) REFERENCES revenue_distribution_rules(id) ON DELETE CASCADE;

ALTER TABLE ONLY users
    ADD CONSTRAINT users_alfa_module_id_foreign FOREIGN KEY (alfa_module_id) REFERENCES alfa_modules(id) ON DELETE SET NULL;

ALTER TABLE ONLY users
    ADD CONSTRAINT users_person_id_foreign FOREIGN KEY (person_id) REFERENCES people(id) ON DELETE CASCADE;
