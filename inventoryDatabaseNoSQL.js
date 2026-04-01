//  INVENTORY MANAGEMENT SYSTEM — NoSQL Script (MongoDB)

use inventory_db;


// SECTION 1: CREATE COLLECTIONS

db.createCollection("users", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["name", "email", "password_hash", "role", "created_at"],
      properties: {
        name:          { bsonType: "string" },
        email:         { bsonType: "string" },
        password_hash: { bsonType: "string" },
        role:          { enum: ["admin", "user"] },
        created_at:    { bsonType: "date" }
      }
    }
  }
});

db.createCollection("categories", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["name", "created_at"],
      properties: {
        name:        { bsonType: "string" },
        description: { bsonType: "string" },
        created_at:  { bsonType: "date" }
      }
    }
  }
});

db.createCollection("items", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["name", "price", "size", "stock_quantity", "category_id", "created_at"],
      properties: {
        name:           { bsonType: "string" },
        price:          { bsonType: "double" },
        size:           { enum: ["small", "medium", "large"] },
        description:    { bsonType: "string" },
        stock_quantity: { bsonType: "int" },
        category_id:    { bsonType: "objectId" },
        created_at:     { bsonType: "date" },
        updated_at:     { bsonType: "date" }
      }
    }
  }
});

db.createCollection("orders", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["user_id", "status", "items", "created_at"],
      properties: {
        user_id: { bsonType: "objectId" },
        status:  { enum: ["pending", "approved", "disapproved"] },
        notes:   { bsonType: "string" },
        items: {
          bsonType: "array",          // FIX 3: items is now an array so one order can hold many items
          items: {
            bsonType: "object",
            required: ["item_id", "quantity", "unit_price"],
            properties: {
              item_id:    { bsonType: "objectId" },
              quantity:   { bsonType: "int" },
              unit_price: { bsonType: "double" }
            }
          }
        },
        created_at: { bsonType: "date" },
        updated_at: { bsonType: "date" }
      }
    }
  }
});

db.users.createIndex({ email: 1 }, { unique: true });
db.items.createIndex({ category_id: 1 });
db.orders.createIndex({ user_id: 1 });
db.orders.createIndex({ status: 1 });


// SECTION 2: INSERT RECORDS

const userResult = db.users.insertMany([
  { name: "John Doe",    email: "john@gmail.com",  password_hash: "hashed_pw_1", role: "admin", created_at: new Date() },  // FIX 5: added password_hash and created_at
  { name: "Jane Smith",  email: "jane@gmail.com",  password_hash: "hashed_pw_2", role: "user",  created_at: new Date() },
  { name: "Emeka Nwosu", email: "emeka@gmail.com", password_hash: "hashed_pw_3", role: "user",  created_at: new Date() }
]);

const [johnId, janeId, emekaId] = Object.values(userResult.insertedIds);


const catResult = db.categories.insertMany([
  { name: "Clothing",     description: "Uniforms and branded apparel",         created_at: new Date() },
  { name: "Electronics",  description: "Gadgets, devices, and accessories",    created_at: new Date() }
]);

const [clothId, elecId] = Object.values(catResult.insertedIds);


const itemResult = db.items.insertMany([
  { name: "T-Shirt",  price: 5000.00,   size: "medium", description: "Company branded T-shirt",           stock_quantity: 50, category_id: clothId, created_at: new Date(), updated_at: new Date() },  // FIX 1: category_id now uses real ObjectId variable
  { name: "Laptop",   price: 200000.00, size: "large",  description: "14-inch laptop for office use",     stock_quantity: 10, category_id: elecId,  created_at: new Date(), updated_at: new Date() },
  { name: "Mouse",    price: 5500.00,   size: "small",  description: "Ergonomic 2.4GHz wireless mouse",   stock_quantity: 40, category_id: elecId,  created_at: new Date(), updated_at: new Date() }
]);

const [tshirtId, laptopId, mouseId] = Object.values(itemResult.insertedIds);


db.orders.insertMany([
  {
    user_id: janeId,
    status: "pending",
    notes: "Needed for new staff",
    items: [
      { item_id: tshirtId, quantity: 2, unit_price: 5000.00 },
      { item_id: mouseId,  quantity: 1, unit_price: 5500.00 }
    ],
    created_at: new Date(),
    updated_at: new Date()
  },
  {
    user_id: emekaId,
    status: "approved",
    notes: "Approved by admin John",
    items: [
      { item_id: laptopId, quantity: 1, unit_price: 200000.00 }
    ],
    created_at: new Date(),
    updated_at: new Date()
  }
]);


// SECTION 3: GET RECORDS FROM TWO OR MORE COLLECTIONS
// $lookup queries that combine data across collections.

// 3a. Get all items with their category name
db.items.aggregate([
  {
    $lookup: {
      from:         "categories",
      localField:   "category_id",
      foreignField: "_id",
      as:           "category"
    }
  },
  { $unwind: "$category" },
  {
    $project: {
      name: 1, price: 1, size: 1, stock_quantity: 1,
      "category.name": 1
    }
  }
]).toArray();

// 3b. Get all orders with the user who placed them
db.orders.aggregate([
  {
    $lookup: {
      from:         "users",
      localField:   "user_id",
      foreignField: "_id",
      as:           "customer"
    }
  },
  { $unwind: "$customer" },
  {
    $project: {
      "customer.name":  1,
      "customer.email": 1,
      status:           1,
      created_at:       1
    }
  }
]).toArray();


// SECTION 4: UPDATE RECORDS FROM TWO OR MORE COLLECTIONS

// Promote Jane to admin
db.users.updateOne(
  { email: "jane@gmail.com" },
  { $set: { role: "admin" } }
);

// Update T-Shirt price
db.items.updateOne(
  { name: "T-Shirt" },
  { $set: { price: 6000.00, updated_at: new Date() } }
);

// Admin approves a pending order
db.orders.updateOne(
  { user_id: janeId, status: "pending" },
  { $set: { status: "approved", updated_at: new Date() } }
);

// Update a category description
db.categories.updateOne(
  { name: "Electronics" },
  { $set: { description: "Laptops, phones, and electronic accessories" } }
);

// SECTION 5: DELETE RECORDS FROM TWO OR MORE COLLECTIONS

// Remove the mouse from Jane's order (don't delete the whole order)
db.orders.updateOne(
  { user_id: janeId },
  { $pull: { items: { item_id: mouseId } } }
);

// Delete Emeka's order entirely
db.orders.deleteOne({ user_id: emekaId });

// Delete the Laptop item
db.items.deleteOne({ name: "Laptop", stock_quantity: 0 });

// Delete Jane's account
db.users.deleteOne({ email: "jane@gmail.com" });

// SECTION 6: $LOOKUP QUERIES ACROSS MULTIPLE COLLECTIONS

// 6a. Full order breakdown: customer + order status + items + category
db.orders.aggregate([
  {
    $lookup: {
      from:         "users",
      localField:   "user_id",
      foreignField: "_id",
      as:           "customer"
    }
  },
  { $unwind: "$customer" },
  { $unwind: "$items" },
  {
    $lookup: {
      from:         "items",
      localField:   "items.item_id",
      foreignField: "_id",
      as:           "item_detail"
    }
  },
  { $unwind: "$item_detail" },
  {
    $lookup: {
      from:         "categories",
      localField:   "item_detail.category_id",
      foreignField: "_id",
      as:           "category"
    }
  },
  { $unwind: "$category" },
  {
    $project: {
      "customer.name":  1,
      "customer.email": 1,
      order_status:     "$status",
      item_name:        "$item_detail.name",
      category:         "$category.name",
      quantity:         "$items.quantity",
      unit_price:       "$items.unit_price",
      line_total: {
        $multiply: ["$items.quantity", "$items.unit_price"]
      }
    }
  }
]).toArray();


// 6b. Total spend per user on approved orders
db.orders.aggregate([
  { $match: { status: "approved" } },
  { $unwind: "$items" },
  {
    $group: {
      _id:         "$user_id",
      total_spend: { $sum: { $multiply: ["$items.quantity", "$items.unit_price"] } },
      total_orders: { $addToSet: "$_id" }
    }
  },
  {
    $lookup: {
      from:         "users",
      localField:   "_id",
      foreignField: "_id",
      as:           "user"
    }
  },
  { $unwind: "$user" },
  {
    $project: {
      customer:     "$user.name",
      email:        "$user.email",
      total_orders: { $size: "$total_orders" },
      total_spend:  1
    }
  },
  { $sort: { total_spend: -1 } }
]).toArray();