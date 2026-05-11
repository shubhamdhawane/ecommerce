#!/bin/bash
# setup.sh - Run this after git clone on a fresh Ubuntu server
# Usage: bash setup.sh

set -e

echo "======================================"
echo " E-Commerce Backend - Setup Script"
echo "======================================"

# Step 1: Install Docker if not present
if ! command -v docker &> /dev/null; then
    echo "📦 Installing Docker..."
    sudo apt-get update -y
    sudo apt-get install -y docker.io docker-compose
    sudo systemctl start docker
    sudo systemctl enable docker
    sudo usermod -aG docker $USER
    echo "✅ Docker installed"
else
    echo "✅ Docker already installed"
fi

# Step 2: Start all containers
echo ""
echo "🚀 Starting all services..."
sudo docker-compose up -d --build

# Step 3: Wait for services to be ready
echo ""
echo "⏳ Waiting 30 seconds for services to initialize..."
sleep 30

# Step 4: Initialize MongoDB Replica Set
echo ""
echo "🍃 Initializing MongoDB Replica Set..."
sudo docker exec mongo1 mongosh --eval "
  rs.initiate({
    _id: 'rs0',
    members: [
      { _id: 0, host: 'mongo1:27017' },
      { _id: 1, host: 'mongo2:27017' },
      { _id: 2, host: 'mongo3:27017' }
    ]
  })
" || echo "Replica set may already be initialized"

# Step 5: Seed MongoDB with sample products
echo ""
echo "🌱 Seeding product data into MongoDB..."
sleep 5
sudo docker exec flask-api python db/mongo/seed_mongo.py || echo "Seed may need manual run after containers settle"

# Step 6: Initialize Cassandra keyspace
echo ""
echo "💿 Initializing Cassandra keyspace..."
until sudo docker exec cassandra1 cqlsh -e "DESCRIBE KEYSPACES" &>/dev/null; do
    echo "   Waiting for Cassandra..."
    sleep 5
done
sudo docker exec -i cassandra1 cqlsh < db/cassandra/init.cql

echo ""
echo "======================================"
echo " ✅ Setup Complete!"
echo "======================================"
echo ""
echo "  Flask API   → http://$(curl -s ifconfig.me):5000"
echo "  Prometheus  → http://$(curl -s ifconfig.me):9090"
echo "  Grafana     → http://$(curl -s ifconfig.me):3000  (admin / admin123)"
echo "  Spark UI    → http://$(curl -s ifconfig.me):8080"
echo "  Solr UI     → http://$(curl -s ifconfig.me):8983/solr"
echo ""
echo "  Test the API:"
echo "  curl http://localhost:5000/products"
