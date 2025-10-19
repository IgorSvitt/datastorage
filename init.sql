-- HUBS ========================================

CREATE SCHEMA IF NOT EXISTS store;

CREATE TABLE store.H_SALES (
    H_Hash_Sale VARCHAR(32) NOT NULL,
    Sale_ID UUID NOT NULL,
    H_Load_Source VARCHAR(50) NOT NULL,
    H_Load_Date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_h_sales PRIMARY KEY (H_Hash_Sale)
);

CREATE TABLE store.H_CUSTOMER (
    H_Hash_Customer VARCHAR(32) NOT NULL,
    Customer_ID UUID NOT NULL,
    H_Load_Source VARCHAR(50) NOT NULL,
    H_Load_Date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_h_customer PRIMARY KEY (H_Hash_Customer)
);

CREATE TABLE store.H_PRODUCT (
    H_Hash_Product VARCHAR(32) NOT NULL,
    Product_ID UUID NOT NULL,
    H_Load_Source VARCHAR(50) NOT NULL,
    H_Load_Date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_h_product PRIMARY KEY (H_Hash_Product)
);

CREATE TABLE store.H_SHIPMENT (
    H_Hash_Shipment VARCHAR(32) NOT NULL,
    Shipment_ID UUID NOT NULL,
    H_Load_Source VARCHAR(50) NOT NULL,
    H_Load_Date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_h_shipment PRIMARY KEY (H_Hash_Shipment)
);

-- LINKS ========================================

CREATE TABLE store.LINK_SALE_CUSTOMER (
    L_Sale_Customer_HK VARCHAR(32) NOT NULL,
    H_Sale_HK VARCHAR(32) NOT NULL,
    H_Customer_HK VARCHAR(32) NOT NULL,
    H_Load_Source VARCHAR(50) NOT NULL,
    H_Load_Date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_l_sale_customer PRIMARY KEY (L_Sale_Customer_HK),
    CONSTRAINT fk_l_sale_customer_sale FOREIGN KEY (H_Sale_HK) REFERENCES store.H_SALES(H_Hash_Sale),
    CONSTRAINT fk_l_sale_customer_customer FOREIGN KEY (H_Customer_HK) REFERENCES store.H_CUSTOMER(H_Hash_Customer)
);

CREATE TABLE store.LINK_SALE_PRODUCT (
    L_Sale_Product_HK VARCHAR(32) NOT NULL,
    H_Sale_HK VARCHAR(32) NOT NULL,
    H_Product_HK VARCHAR(32) NOT NULL,
    H_Load_Source VARCHAR(50) NOT NULL,
    H_Load_Date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_l_sale_product PRIMARY KEY (L_Sale_Product_HK),
    CONSTRAINT fk_l_sale_product_sale FOREIGN KEY (H_Sale_HK) REFERENCES store.H_SALES(H_Hash_Sale),
    CONSTRAINT fk_l_sale_product_product FOREIGN KEY (H_Product_HK) REFERENCES store.H_PRODUCT(H_Hash_Product)
);

CREATE TABLE store.LINK_SALE_SHIPMENT (
    L_Sale_Shipment_HK VARCHAR(32) NOT NULL,
    H_Sale_HK VARCHAR(32) NOT NULL,
    H_Shipment_HK VARCHAR(32) NOT NULL,
    H_Load_Source VARCHAR(50) NOT NULL,
    H_Load_Date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_l_sale_shipment PRIMARY KEY (L_Sale_Shipment_HK),
    CONSTRAINT fk_l_sale_shipment_sale FOREIGN KEY (H_Sale_HK) REFERENCES store.H_SALES(H_Hash_Sale),
    CONSTRAINT fk_l_sale_shipment_shipment FOREIGN KEY (H_Shipment_HK) REFERENCES store.H_SHIPMENT(H_Hash_Shipment)
);

-- SATELLITES ========================================

CREATE TABLE store.S_CUSTOMER_DETAILS (
    H_Customer_HK VARCHAR(32) NOT NULL,
    Load_Date TIMESTAMP NOT NULL,
    Segment TEXT,
    Country TEXT,
    City TEXT,
    State TEXT,
    Postal_Code TEXT,
    Region TEXT,
    Hash_Diff TEXT,
    Load_Source TEXT,
    CONSTRAINT pk_s_customer_details PRIMARY KEY (H_Customer_HK, Load_Date),
    CONSTRAINT fk_s_customer_details_customer FOREIGN KEY (H_Customer_HK) REFERENCES store.H_CUSTOMER(H_Hash_Customer)
) DISTRIBUTED REPLICATED;

CREATE TABLE store.S_PRODUCT_DETAILS (
    H_Product_HK VARCHAR(32) NOT NULL,
    Load_Date TIMESTAMP NOT NULL,
    Category TEXT,
    Sub_Category TEXT,
    Hash_Diff TEXT,
    Load_Source TEXT,
    CONSTRAINT pk_s_product_details PRIMARY KEY (H_Product_HK, Load_Date),
    CONSTRAINT fk_s_product_details_product FOREIGN KEY (H_Product_HK) REFERENCES store.H_PRODUCT(H_Hash_Product)
) DISTRIBUTED REPLICATED;

CREATE TABLE store.S_SHIPMENT_DETAILS (
    H_Shipment_HK VARCHAR(32) NOT NULL,
    Load_Date TIMESTAMP NOT NULL,
    Ship_Mode TEXT,
    Hash_Diff TEXT,
    Load_Source TEXT,
    CONSTRAINT pk_s_shipment_details PRIMARY KEY (H_Shipment_HK, Load_Date),
    CONSTRAINT fk_s_shipment_details_shipment FOREIGN KEY (H_Shipment_HK) REFERENCES store.H_SHIPMENT(H_Hash_Shipment)
) DISTRIBUTED REPLICATED;

CREATE TABLE store.S_SALE_METRICS (
    H_Sale_HK VARCHAR(32) NOT NULL,
    Load_Date TIMESTAMP NOT NULL,
    Sales NUMERIC,
    Quantity INT,
    Discount NUMERIC,
    Profit NUMERIC,
    Hash_Diff TEXT,
    Load_Source TEXT,
    CONSTRAINT pk_s_sale_metrics PRIMARY KEY (H_Sale_HK, Load_Date),
    CONSTRAINT fk_s_sale_metrics_sale FOREIGN KEY (H_Sale_HK) REFERENCES store.H_SALES(H_Hash_Sale)
) DISTRIBUTED REPLICATED;