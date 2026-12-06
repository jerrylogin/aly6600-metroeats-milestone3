-- Jerry Sun · ALY6600 Final Project Milestone 3 · MetroEats
-- MetroEats Milestone 3 star-schema DDL (logical target).
-- The working implementation is built by dbt in metroeats/; this file is the
-- design contract with surrogate keys, natural keys, and SCD admin columns.

CREATE TABLE dim_date (
    date_key            INT PRIMARY KEY,          -- YYYYMMDD surrogate
    date_day            DATE NOT NULL,
    year_number         INT NOT NULL,
    quarter_number      INT NOT NULL,
    month_number        INT NOT NULL,
    month_name          VARCHAR(20) NOT NULL,
    day_of_month        INT NOT NULL,
    day_of_week_number  INT NOT NULL,
    day_of_week_name    VARCHAR(20) NOT NULL,
    is_weekend          BOOLEAN NOT NULL
);

CREATE TABLE dim_customer (
    customer_key          VARCHAR(64) PRIMARY KEY, -- Surrogate key (version)
    customer_natural_key  INT NOT NULL,            -- Source customer_id
    first_name            VARCHAR(50) NOT NULL,
    last_name             VARCHAR(50) NOT NULL,
    email                 VARCHAR(100),
    phone                 VARCHAR(30),
    city                  VARCHAR(50) NOT NULL,
    state_code            CHAR(2) NOT NULL,
    zip_code              CHAR(5) NOT NULL,
    loyalty_tier          VARCHAR(20) NOT NULL,
    signup_date           DATE NOT NULL,           -- Type 0
    effective_date        DATE NOT NULL,
    expiration_date       DATE NOT NULL DEFAULT '9999-12-31',
    is_current            CHAR(1) NOT NULL DEFAULT 'Y'
);

CREATE TABLE dim_restaurant (
    restaurant_key          VARCHAR(64) PRIMARY KEY,
    restaurant_natural_key  INT NOT NULL,
    restaurant_name         VARCHAR(100) NOT NULL,
    cuisine                 VARCHAR(50) NOT NULL,
    city                    VARCHAR(50) NOT NULL,
    state_code              CHAR(2) NOT NULL,
    zip_code                CHAR(5) NOT NULL,
    commission_rate         DECIMAL(5, 4) NOT NULL,
    is_active_flag          INT NOT NULL,
    active_status           VARCHAR(20) NOT NULL
);

CREATE TABLE dim_menu_item (
    item_key                 VARCHAR(64) PRIMARY KEY,
    item_natural_key         INT NOT NULL,
    item_name                VARCHAR(100) NOT NULL,
    item_category            VARCHAR(50) NOT NULL,
    base_price               DECIMAL(10, 2) NOT NULL,
    catalog_restaurant_id    INT NOT NULL,
    catalog_restaurant_name  VARCHAR(100),
    catalog_cuisine          VARCHAR(50)
);

CREATE TABLE dim_driver (
    driver_key           VARCHAR(64) PRIMARY KEY,
    driver_natural_key   INT NOT NULL,
    driver_name          VARCHAR(100) NOT NULL,
    first_name           VARCHAR(50),
    last_name            VARCHAR(50),
    vehicle_type         VARCHAR(30) NOT NULL,
    region               VARCHAR(30) NOT NULL,
    hire_date            DATE NOT NULL,
    driver_status        VARCHAR(20) NOT NULL
);

CREATE TABLE fct_order_lines (
    order_line_key               INT PRIMARY KEY,
    order_id                     INT NOT NULL,           -- DD
    line_no                      INT NOT NULL,           -- DD
    payment_method               VARCHAR(30) NOT NULL,   -- DD
    order_status                 VARCHAR(20) NOT NULL,   -- DD
    date_key                     INT NOT NULL,
    customer_key                 VARCHAR(64) NOT NULL,
    restaurant_key               VARCHAR(64) NOT NULL,
    item_key                     VARCHAR(64) NOT NULL,
    driver_key                   VARCHAR(64) NOT NULL,
    quantity                     INT NOT NULL,
    unit_price                   DECIMAL(10, 2) NOT NULL,
    discount_amount              DECIMAL(10, 2),
    line_total                   DECIMAL(12, 2) NOT NULL,
    estimated_commission         DECIMAL(12, 2),
    is_restaurant_item_conflict  BOOLEAN NOT NULL,
    CONSTRAINT fk_line_date FOREIGN KEY (date_key) REFERENCES dim_date (date_key),
    CONSTRAINT fk_line_customer FOREIGN KEY (customer_key) REFERENCES dim_customer (customer_key),
    CONSTRAINT fk_line_restaurant FOREIGN KEY (restaurant_key) REFERENCES dim_restaurant (restaurant_key),
    CONSTRAINT fk_line_item FOREIGN KEY (item_key) REFERENCES dim_menu_item (item_key),
    CONSTRAINT fk_line_driver FOREIGN KEY (driver_key) REFERENCES dim_driver (driver_key)
);

CREATE TABLE fct_orders (
    order_key               INT PRIMARY KEY,
    order_id                INT NOT NULL,             -- DD
    payment_method          VARCHAR(30) NOT NULL,     -- DD
    order_status            VARCHAR(20) NOT NULL,     -- DD
    date_key                INT NOT NULL,
    customer_key            VARCHAR(64) NOT NULL,
    restaurant_key          VARCHAR(64) NOT NULL,
    driver_key              VARCHAR(64) NOT NULL,
    tip_amount              DECIMAL(10, 2),
    line_count              INT NOT NULL,
    merchandise_total       DECIMAL(12, 2) NOT NULL,
    discount_total_known    DECIMAL(12, 2) NOT NULL,
    lines_missing_discount  INT NOT NULL,
    CONSTRAINT fk_order_date FOREIGN KEY (date_key) REFERENCES dim_date (date_key),
    CONSTRAINT fk_order_customer FOREIGN KEY (customer_key) REFERENCES dim_customer (customer_key),
    CONSTRAINT fk_order_restaurant FOREIGN KEY (restaurant_key) REFERENCES dim_restaurant (restaurant_key),
    CONSTRAINT fk_order_driver FOREIGN KEY (driver_key) REFERENCES dim_driver (driver_key)
);
