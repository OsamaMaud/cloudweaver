const { Pool } = require('pg');
const { Firestore } = require('@google-cloud/firestore');
const { CosmosClient } = require('@azure/cosmos');

class PostgresDatabase {
  constructor(config) {
    this.pool = new Pool(config);
  }

  async query(sql, values) {
    const client = await this.pool.connect();
    try {
      return await client.query(sql, values);
    } finally {
      client.release();
    }
  }

  async close() {
    await this.pool.end();
  }
}

class FirestoreDatabase {
  constructor(projectId) {
    this.db = new Firestore({ projectId });
  }

  async get(collection, docId) {
    const doc = await this.db.collection(collection).doc(docId).get();
    return doc.exists ? doc.data() : null;
  }

  async set(collection, docId, data) {
    await this.db.collection(collection).doc(docId).set(data);
  }

  async update(collection, docId, data) {
    await this.db.collection(collection).doc(docId).update(data);
  }

  async delete(collection, docId) {
    await this.db.collection(collection).doc(docId).delete();
  }

  async query(collection, field, operator, value) {
    const snapshot = await this.db.collection(collection)
      .where(field, operator, value)
      .get();
    return snapshot.docs.map(doc => doc.data());
  }

  async close() {
    await this.db.terminate();
  }
}

class CosmosDatabase {
  constructor(endpoint, key, databaseId) {
    this.client = new CosmosClient({ endpoint, key });
    this.databaseId = databaseId;
  }

  async container(containerId) {
    return this.client.database(this.databaseId).container(containerId);
  }

  async create(containerId, item) {
    const container = await this.container(containerId);
    return await container.items.create(item);
  }

  async read(containerId, itemId, partitionKey) {
    const container = await this.container(containerId);
    return await container.item(itemId, partitionKey).read();
  }

  async update(containerId, itemId, partitionKey, item) {
    const container = await this.container(containerId);
    return await container.item(itemId, partitionKey).replace(item);
  }

  async delete(containerId, itemId, partitionKey) {
    const container = await this.container(containerId);
    return await container.item(itemId, partitionKey).delete();
  }

  async query(containerId, query) {
    const container = await this.container(containerId);
    return await container.items.query(query).fetchAll();
  }
}

module.exports = {
  PostgresDatabase,
  FirestoreDatabase,
  CosmosDatabase
};
