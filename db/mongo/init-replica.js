// mongo-init-replica.js
// Initialize MongoDB replica set with 3 nodes
// Run this on mongo1 node after all 3 containers are up

rs.initiate({
  _id: "rs0",
  members: [
    { _id: 0, host: "mongo1:27017", priority: 2 },   // Primary (higher priority)
    { _id: 1, host: "mongo2:27017", priority: 1 },   // Secondary
    { _id: 2, host: "mongo3:27017", priority: 1 }    // Secondary
  ]
});

// Wait for election to complete
sleep(3000);

print("✅ MongoDB Replica Set initialized");
rs.status();
