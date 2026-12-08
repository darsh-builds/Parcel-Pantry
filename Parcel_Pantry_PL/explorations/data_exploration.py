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

orders = spark.read.json("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/orders/orders_2025_01.json")

orders.printSchema()

# COMMAND ----------

orders.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 2. CUSTOMERS

# COMMAND ----------

customers = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_customers.csv", header=True, inferSchema=True)

customers.printSchema()

# COMMAND ----------

customers.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 3. DELIVERY AGENTS

# COMMAND ----------

delivery_agents = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_delivery_agents.csv", header=True, inferSchema=True)

delivery_agents.printSchema()

# COMMAND ----------

delivery_agents.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 4. LOCATIONS

# COMMAND ----------

locations = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_locations.csv", header=True, inferSchema=True)

locations.printSchema()

# COMMAND ----------

locations.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 5. MENU ITEMS

# COMMAND ----------

menu_items = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_menu_items.csv", header=True, inferSchema=True)

items.printSchema()

# COMMAND ----------

menu_items.limit(10).display()

# COMMAND ----------

# MAGIC %md
# MAGIC ### 6. RESTAURANTS

# COMMAND ----------

restaurants = spark.read.csv("/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_restaurants.csv", header=True, inferSchema=True)

restaurants.printSchema()

# COMMAND ----------

restaurants.limit(10).display()