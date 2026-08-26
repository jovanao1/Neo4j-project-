CALL db.schema.visualization();

LOAD CSV WITH HEADERS FROM 'file:///orders.csv' AS row
CREATE (:Order {
    order_id: row.order_id,
    date: date(row.date),
    time: time(row.time)
});

CREATE CONSTRAINT order_id_unique IF NOT EXISTS
FOR (o:Order)
REQUIRE o.order_id IS UNIQUE;

CREATE CONSTRAINT order_date_required IF NOT EXISTS
FOR (o:Order)
REQUIRE o.date IS NOT NULL;

CREATE CONSTRAINT order_time_required IF NOT EXISTS
FOR (o:Order)
REQUIRE o.time IS NOT NULL;

MATCH (o:Order)
RETURN o.order_id, o.date, o.time
LIMIT 20;

LOAD CSV WITH HEADERS FROM 'file:///pizzas.csv' AS row
WITH row
WHERE row.pizza_id IS NOT NULL AND trim(row.pizza_id) <> ''
MATCH (pt:PizzaType {pizza_type_id: row.pizza_type_id})
MERGE (p:Pizza {pizza_id: row.pizza_id})
SET p.size  = row.size,
    p.price = toFloat(row.price)
MERGE (p)-[:OF_TYPE]->(pt);

CREATE CONSTRAINT pizza_id_unique IF NOT EXISTS
FOR (p:Pizza)
REQUIRE p.pizza_id IS UNIQUE;

CREATE CONSTRAINT price_required IF NOT EXISTS
FOR (p:Pizza)
REQUIRE p.price IS NOT NULL;

MATCH (p:Pizza)-[:OF_TYPE]->(pt:PizzaType)
RETURN p.pizza_id, p.size, p.price, pt.pizza_type_id
LIMIT 20;

LOAD CSV WITH HEADERS FROM 'file:///pizza_types.csv' AS row
CREATE (:PizzaType {
    pizza_type_id: row.pizza_type_id,
    name: row.name,
    category: row.category,
    ingredients: split(row.ingredients, ', ')
});

CREATE CONSTRAINT pizza_type_id_unique IF NOT EXISTS
FOR (p:PizzaType)
REQUIRE p.pizza_type_id IS UNIQUE;

CREATE CONSTRAINT name_unique IF NOT EXISTS
FOR (p:PizzaType)
REQUIRE p.name IS UNIQUE;

CREATE CONSTRAINT name_exists IF NOT EXISTS
FOR (p:PizzaType)
REQUIRE p.name IS NOT NULL;

CREATE CONSTRAINT category_exists IF NOT EXISTS
FOR (p:PizzaType)
REQUIRE p.category IS NOT NULL;

MATCH (p:PizzaType)
RETURN p.name, p.ingredients;

LOAD CSV WITH HEADERS FROM 'file:///order_details.csv' AS row
MERGE (o:Order {order_id: row.order_id})
MERGE (p:Pizza {pizza_id: row.pizza_id})
CREATE (od:OrderDetails {
  order_details_id: row.order_details_id,
  quantity: toInteger(row.quantity)
})
MERGE (o)-[:HAS_DETAILS]->(od)
MERGE (od)-[:FOR_PIZZA]->(p);

CREATE CONSTRAINT order_details_id_unique IF NOT EXISTS
FOR (od:OrderDetails)
REQUIRE od.order_details_id IS UNIQUE;

MATCH (o:Order)-[:HAS_DETAILS]->(od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)
RETURN o.order_id, p.pizza_id, od.quantity;
