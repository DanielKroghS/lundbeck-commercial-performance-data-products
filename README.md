# Lundbeck – CASE

## Project Overview

This project was developed as part of a Data Engineer case for Lundbeck.

The task was to build a data model for a fictional pharmaceutical company operating in Germany, France and Japan. 
Data Available: sales, CRM interactions, products and geographical information.

The goal was to clean and combine the data and make it possible to answer three questions:

1. How do units sold and local-currency sales develop over time by market and product?
2. Which products have the highest year-on-year growth or decline in units?
3. How do completed CRM interactions develop alongside sales?

The solution was built using Snowflake, dbt Cloud and GitHub.

## Data Architecture

The project is split into four layers: RAW, STAGING, INTERMEDIATE and MARTS.

```text
RAW
 |
 v
STAGING
 |
 v
INTERMEDIATE
 |
 v
MARTS
 |
 v
Business analysis
```
### RAW

The RAW layer contains the four source tables as loaded into Snowflake:

- `SALES_TRANSACTIONS`
- `CRM_INTERACTIONS`
- `PRODUCT_MASTER`
- `GEOGRAPHY_MASTER`

No transformations are applied in this layer.

### STAGING

The STAGING layer prepares the source data for further processing.

The main transformations include:
- Casting columns to the appropriate data types.
- Trimming text fields and handling blank values.
- Standardising market, currency and status values.
- Preparing date and numeric fields.

Models:
- `stg_sales_transactions`
- `stg_crm_interactions`
- `stg_products`
- `stg_geographies`

### INTERMEDIATE

The INTERMEDIATE layer contains the main transformation logic.

The models:
- Remove duplicate sales records by keeping the latest version based on `loaded_at`.
- Join sales to product and geography master data.
- Enrich CRM interactions with product and geography information.
- Identify records with missing or unmatched master data references.

Models:
- `int_sales_transactions`
- `int_sales_enriched`
- `int_crm_interactions`

### MARTS

The MARTS layer contains three tables used for the business analysis.

Models:

- `mart_sales_performance`
Description: Sales development by month, market and product
Grain: Month, market, currency, product

- `mart_product_yoy_growth`
Description: Annual unit growth by product and market
Grain: Year, market, product

- `mart_crm_sales_performance`
Description: Completed CRM interactions compared with sales
Grain: Month, market, product

All three MARTS models are defined as tables.

## Data Quality and Modelling Decisions

### Sales deduplication

The sales source contains multiple records for some `sales_id` values.

- To handle this, `int_sales_transactions` uses `ROW_NUMBER()` partitioned by `sales_id` and ordered by `loaded_at` descending. Only the latest version is kept.
This reduces the sales data from approximately 1,000,000 rows to 996,013 unique sales records.

### Master data joins

Sales and CRM records are joined to the product and geography master tables using left joins.
This was chosen to retain source records even when a master data reference is missing or cannot be matched.
Match-status columns are added to identify these records rather than excluding them from the models.
The data contains known issues, including missing product references and unmatched geography references. These are retained and made visible for further investigation.

### Currency

Sales are reported in their original currencies:

- Germany: EUR
- France: EUR
- Japan: JPY

No FX rate data was provided as part of the case. Therefore, local-currency sales are kept in their original currencies and are not aggregated across markets.

### CRM interactions

Only interactions with status `COMPLETED` are included in the CRM performance model.

Sales and CRM data are aggregated separately before joining them. This avoids multiplying records when joining.

The model uses sales as its starting point and left joins CRM data. This means that CRM activity without a corresponding sales record for the same month, market and product is not included.

## Testing

dbt tests were added across the STAGING, INTERMEDIATE and MARTS layers.

The tests cover:

- Unique transaction and interaction IDs.
- Required fields not being null.
- Expected date ranges.
- Market and currency consistency.
- Selection of the latest sales record.
- Master data references.
- Uniqueness at MARTS model grain.
- Reconciliation of sales and transaction counts.
- YoY growth calculations.
- Completed CRM interaction counts.

The latest full test run returned:

```text
PASS = 36
WARN = 1
ERROR = 0
```

The warning comes from the master data reference validation. It is intentional.

## Business Analysis

### 1. Sales development

All three markets show growth in both units and local-currency sales between 2023 and 2025.

Market: Germany
- Unit Growth: +13.08%
- Local Sales Growth: +13.05%

Market France:
- Unit Growth: +13.60%
- Local Sales Growth: +13.79%

Market: Japan
- Unit Growth: +12.81%
- Local Sales Growth: +12.76%

France has the highest growth in both units and local-currency sales.

The analysis also includes product-level sales development, allowing products to be compared within each market.

### 2. Product growth and decline

The YoY analysis compares 2025 with 2024.

Examples of products with the highest percentage growth:

Market: Germany, Product: P0488
- Change in units: +3,868
- Growth: +48.65%

Market: France, Product: P0456 
- Change in units: +4,931
- Growth: +58.91%

Market: Japan, Product: P0180
- Change in units: +4,105
- Growth: +56.57%

Examples of products with the largest percentage decline:

Market: Germany, Product: P0299
- Change in units: -2,579
- Growth: -24.42%

Market: France, Product: P0004
- Change in units: -3,196
- Growth: -28.38%

Market: Japan, Product: P0146
- Change in units: -3,242
- Growth: -30.96% |

Both percentage growth and the absolute change in units are included in the analysis.

### 3. CRM interactions and sales

Completed CRM interactions remained relatively stable between 2023 and 2025, while units sold increased in all three markets.

Market: Germany
- Unit Growth: +13.08%
- Change in completed CRM interactions: -0.23%

Market: France
- Unit Growth: +13.60%
- Change in completed CRM interactions: -0.40%

Market: Japan
- Unit Growth: +12.81%
- Change in completed CRM interactions: +0.06% 

The monthly analysis also shows very weak correlations between completed CRM interactions and units sold.

Based on this dataset, sales growth was not accompanied by a similar increase in completed CRM interactions.

This does not show whether CRM activity has an effect on sales. Other factors, such as pricing, product mix and market demand, may also influence sales.

## Project Structure

----------------------------------------------------------------------------------------------------------------
```text
models/
    staging/
        stg_sales_transactions.sql
        stg_crm_interactions.sql
        stg_products.sql
        stg_geographies.sql

    intermediate/
        int_sales_transactions.sql
        int_sales_enriched.sql
        int_crm_interactions.sql

    marts/
        mart_sales_performance.sql
        mart_product_yoy_growth.sql
        mart_crm_sales_performance.sql

tests/
    staging/
    intermediate/
    marts/

dbt_project.yml
README.md
```
----------------------------------------------------------------------------------------------------------------

## Possible Next Steps

Some areas could be extended if the solution were developed further:

- Add FX rates if sales need to be compared across markets in a common currency.
- Use incremental models for larger or more frequently updated datasets.
- Add monitoring for missing or unmatched master data.
- Extend the CRM model to include CRM interactions without corresponding sales.
- Investigate whether CRM activity has a delayed relationship with sales.