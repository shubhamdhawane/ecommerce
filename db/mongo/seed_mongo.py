"""
seed_mongo.py - Insert sample product data into MongoDB
Run this after MongoDB replica set is initialized
"""

from pymongo import MongoClient
import os

# Connect to MongoDB replica set
uri = os.getenv("MONGO_URI", "mongodb://mongo1:27017,mongo2:27017,mongo3:27017/?replicaSet=rs0")
client = MongoClient(uri)
db = client["ecommerce"]
products = db["products"]

# Sample product catalog
# MongoDB is great here - products have varied attributes (flexible schema)
sample_products = [
    {
        "product_id": "PROD001",
        "name": "Wireless Headphones",
        "category": "Electronics",
        "price": 49.99,
        "stock": 150,
        "brand": "SoundMax",
        "specs": {"battery": "20hr", "connectivity": "Bluetooth 5.0"}
    },
    {
        "product_id": "PROD002",
        "name": "Running Shoes",
        "category": "Footwear",
        "price": 89.99,
        "stock": 80,
        "brand": "SwiftStride",
        "specs": {"sizes": ["7", "8", "9", "10", "11"], "color": "Blue/White"}
    },
    {
        "product_id": "PROD003",
        "name": "Coffee Maker",
        "category": "Kitchen",
        "price": 34.99,
        "stock": 60,
        "brand": "BrewMaster",
        "specs": {"capacity": "12 cups", "type": "Drip"}
    },
    {
        "product_id": "PROD004",
        "name": "Yoga Mat",
        "category": "Fitness",
        "price": 24.99,
        "stock": 200,
        "brand": "FlexFit",
        "specs": {"thickness": "6mm", "material": "TPE"}
    }
]

# Clear existing and insert fresh data
products.delete_many({})
result = products.insert_many(sample_products)
print(f"✅ Inserted {len(result.inserted_ids)} products into MongoDB")

client.close()
