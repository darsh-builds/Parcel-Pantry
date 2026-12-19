# Databricks notebook source
# /// script
# [tool.databricks.environment]
# environment_version = "6"
# ///
# MAGIC %md
# MAGIC # DATA EXPLORATION

# COMMAND ----------

# MAGIC %md
# MAGIC ## SOURCE DATA OVERVIEW

# COMMAND ----------

# MAGIC %md
# MAGIC ### 1. ORDERS

# COMMAND ----------

orders = spark.read.json("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/orders/")

orders.printSchema()

# COMMAND ----------

orders.count()

# COMMAND ----------

orders.limit(10).display()

# COMMAND ----------

orders.filter("""
    NULLIF(TRIM(order_id), '') IS NULL
    OR
    NULLIF(TRIM(customer_id), '') IS NULL
    OR
    NULLIF(TRIM(delivery_location_id), '') IS NULL
    OR
    NULLIF(TRIM(restaurant_id), '') IS NULL
    OR
    NULLIF(TRIM(agent_id), '') IS NULL
    OR
    NULLIF(TRIM(payment_method), '') IS NULL
    OR
    NULLIF(TRIM(order_status), '') IS NULL
""").display()

# COMMAND ----------

orders.select("payment_method").distinct().display()

# COMMAND ----------

orders.select("order_status").distinct().display()

# COMMAND ----------

silver_orders = spark.read.table("projects.parcel_pantry_schema.silver_orders")

silver_orders.limit(10).display()

# COMMAND ----------

# MAGIC %sql
# MAGIC SELECT * FROM projects.parcel_pantry_schema.silver_order_items LIMIT 10;

# COMMAND ----------

gold_orders = spark.read.table("projects.parcel_pantry_schema.gold_orders")

gold_orders.display()

# COMMAND ----------

gold_orders_by_payment_method = spark.read.table("projects.parcel_pantry_schema.gold_orders_by_payment_method")

gold_orders_by_payment_method.display()

# COMMAND ----------

gold_orders_by_order_status = spark.read.table("projects.parcel_pantry_schema.gold_orders_by_order_status")

gold_orders_by_order_status.display()

# COMMAND ----------

gold_monthly_orders = spark.read.table("projects.parcel_pantry_schema.gold_monthly_orders")

gold_monthly_orders.display()

# COMMAND ----------

gold_orders_by_payment_method_and_status = spark.read.table("projects.parcel_pantry_schema.gold_orders_by_payment_method_and_status")

gold_orders_by_payment_method_and_status.display()

# COMMAND ----------

gold_orders_by_location = spark.read.table("projects.parcel_pantry_schema.gold_orders_by_location")

gold_orders_by_location.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 2. CUSTOMERS

# COMMAND ----------

customers = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_customers.csv", header=True, inferSchema=True)

customers.printSchema()

# COMMAND ----------

customers.limit(10).display()

# COMMAND ----------

from pyspark.sql import functions as F

customers.groupBy(F.trim("customer_id")).count().filter("count > 1").display()

# COMMAND ----------

silver_customers = spark.read.table("projects.parcel_pantry_schema.silver_customers")

silver_customers.limit(10).display()

# COMMAND ----------

from pyspark.sql import functions as F

silver_customers.groupBy(
    F.year("customer_signup_date").alias("year"),
    F.month("customer_signup_date").alias("month"),
).count().orderBy("year", "month").display()

# COMMAND ----------

silver_customers.count()

# COMMAND ----------

gold_customers_summary = spark.read.table("projects.parcel_pantry_schema.gold_customers_summary")

gold_customers_summary.display()

# COMMAND ----------

gold_monthly_customers = spark.read.table("projects.parcel_pantry_schema.gold_monthly_customers")

gold_monthly_customers.display()

# COMMAND ----------

gold_customers_by_location = spark.read.table("projects.parcel_pantry_schema.gold_customers_by_location")

gold_customers_by_location.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 3. DELIVERY AGENTS

# COMMAND ----------

delivery_agents = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_delivery_agents.csv", header=True, inferSchema=True)

delivery_agents.printSchema()

# COMMAND ----------

delivery_agents.limit(10).display()

# COMMAND ----------

delivery_agents.groupBy(F.trim("agent_id")).count().filter("count > 1").display()

# COMMAND ----------

silver_agents = spark.read.table("projects.parcel_pantry_schema.silver_delivery_agents")

silver_agents.limit(10).display()

# COMMAND ----------

gold_delivery_agents = spark.read.table("projects.parcel_pantry_schema.gold_delivery_agents")

gold_delivery_agents.display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 4. LOCATIONS

# COMMAND ----------

locations = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_locations.csv", header=True, inferSchema=True)

locations.printSchema()

# COMMAND ----------

locations.limit(10).display()

# COMMAND ----------

locations.groupBy(F.trim("location_id")).count().filter("count > 1").display()

# COMMAND ----------

silver_locations = spark.read.table("projects.parcel_pantry_schema.silver_locations")

silver_locations.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 5. MENU ITEMS

# COMMAND ----------

menu_items = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_menu_items.csv", header=True, inferSchema=True)

menu_items.printSchema()

# COMMAND ----------

menu_items.limit(10).display()

# COMMAND ----------

menu_items.groupBy(F.trim("item_id")).count().filter("count > 1").display()

# COMMAND ----------

menu_items.select("category").distinct().display()

# COMMAND ----------

silver_items = spark.read.table("projects.parcel_pantry_schema.silver_menu_items")

silver_items.limit(10).display()

# COMMAND ----------

silver_items.filter("menu_item_name = 'Crisp corn'").count()

# COMMAND ----------

silver_items.filter("menu_item_id = 'SYN-ITM-01-04'").count()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 6. RESTAURANTS

# COMMAND ----------

restaurants = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_restaurants.csv", header=True, inferSchema=True)

restaurants.printSchema()

# COMMAND ----------

restaurants.limit(10).display()

# COMMAND ----------

restaurants.groupBy(F.trim("restaurant_id")).count().filter("count > 1").display()

# COMMAND ----------

restaurants.filter("delivery_fee IS NULL OR delivery_fee < 0") \
    .select("restaurant_id", "delivery_fee") \
    .display()

# COMMAND ----------

silver_restaurants = spark.read.table("projects.parcel_pantry_schema.silver_restaurants")

silver_restaurants.limit(10).display()

# COMMAND ----------

gold_restaurant_performance = spark.read.table("projects.parcel_pantry_schema.gold_restaurant_performance")

gold_restaurant_performance.limit(10).display()
