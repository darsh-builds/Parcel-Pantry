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

order1 = spark.read.json("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/orders/orders_2025_01.json")

order1.printSchema()

# COMMAND ----------

order1.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 2. CUSTOMERS

# COMMAND ----------

cust = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_customers.csv", header=True, inferSchema=True)

cust.printSchema()

# COMMAND ----------

cust.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 3. DELIVERY AGENTS

# COMMAND ----------

agents = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_delivery_agents.csv", header=True, inferSchema=True)

agents.printSchema()

# COMMAND ----------

agents.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 4. LOCATIONS

# COMMAND ----------

loc = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_locations.csv", header=True, inferSchema=True)

loc.printSchema()

# COMMAND ----------

loc.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 5. MENU ITEMS

# COMMAND ----------

items = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_menu_items.csv", header=True, inferSchema=True)

items.printSchema()

# COMMAND ----------

items.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 6. RESTAURANTS

# COMMAND ----------

restro = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_restaurants.csv", header=True, inferSchema=True)

restro.printSchema()

# COMMAND ----------

restro.limit(10).display()