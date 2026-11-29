# Data Dictionary for Gold Layer

## Overview

The Gold Layer is the business-level data representation, structured to support analytical and reporting use cases. It consists of dimension views and fact views designed to support business analysis and reporting.

---

## 1. gold_dim_customers

- **Purpose:** Stores customer details enriched with demographic and geographic information by combining CRM and ERP customer data.

- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| customer_key | BIGINT | Surrogate key generated using ROW_NUMBER() to uniquely identify each customer record in the dimension view. |
| customer_id | INT | Unique numerical identifier assigned to each customer. |
| customer_number | VARCHAR(50) | Customer business identifier used for tracking and referencing. |
| first_name | VARCHAR(50) | The customer's first name. |
| last_name | VARCHAR(50) | The customer's last name or family name. |
| marital_status | VARCHAR(50) | The marital status of the customer (e.g., Married, Single, n/a). |
| gender | VARCHAR(50) | The customer's gender, obtained from CRM data or ERP data when CRM gender is unavailable (e.g., Male, Female, n/a). |
| customer_create | DATE | The date when the customer record was created. |
| birthday | DATE | The customer's birth date obtained from ERP customer data. |
| country | VARCHAR(50) | The country of residence of the customer, obtained from ERP location data. |

---

## 2. gold_dim_products

- **Purpose:** Provides information about products and their attributes by combining CRM product data with ERP product category information. Only current product records are included.

- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| product_key | BIGINT | Surrogate key generated using ROW_NUMBER() to uniquely identify each product record in the dimension view. |
| product_id | INT | Unique identifier assigned to the product. |
| product_number | VARCHAR(50) | Alphanumeric product identifier used for tracking and referencing. |
| product_name | VARCHAR(50) | Descriptive name of the product. |
| category_id | VARCHAR(50) | Identifier linking the product to its product category. |
| category | VARCHAR(50) | The broader classification of the product (e.g., Bikes, Components). |
| subcategory | VARCHAR(50) | A more detailed classification of the product within its category. |
| maintenance | VARCHAR(50) | Indicates whether the product requires maintenance. |
| cost | INT | The cost of the product, measured in monetary units. |
| product_line | VARCHAR(50) | The product line or series to which the product belongs (e.g., Road, Mountain). |
| start_date | DATE | The date when the current product version became available. |

---

## 3. gold_fact_sales

- **Purpose:** Stores sales transaction details, including order information, product and customer references, order dates, shipping dates, due dates, sales amounts, quantities, and prices. It connects sales records with customer and product dimension views for analytical reporting.

- **Columns:**

| Column Name | Data Type | Description |
|---|---|---|
| order_number | INT | Unique sales order number used to identify and track a sales transaction. |
| product_key | BIGINT | Surrogate key referencing the corresponding product in the product dimension view. |
| customer_key | BIGINT | Surrogate key referencing the corresponding customer in the customer dimension view. |
| order_date | DATE | The date when the sales order was placed. |
| shipping_date | DATE | The date when the product was shipped. |
| due_date | DATE | The expected due date associated with the sales order. |
| sales_amount | INT | The total sales amount recorded for the sales transaction. |
| quantity | INT | The number of product units purchased. |
| price | INT | The price of the product recorded in the sales transaction. |

---

## Gold Layer Data Model

The Gold Layer consists of two dimension views and one fact view:

- **gold_dim_customers:** Stores customer information enriched with demographic and geographic details.
- **gold_dim_products:** Stores product information, including category and subcategory details. Only current product records are included.
- **gold_fact_sales:** Stores sales transaction information and connects sales records to customer and product dimension views.

The fact view connects to the dimension views using:

- `product_key` → `gold_dim_products.product_key`
- `customer_key` → `gold_dim_customers.customer_key`

This structure follows a Star Schema design and supports analytical reporting and business intelligence.
