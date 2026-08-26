//cq1 change in pizza type sales over year
MATCH (order:Order)-[:HAS_DETAILS]->(details:OrderDetails)-[:FOR_PIZZA]->(pizza:Pizza)-[:OF_TYPE]->(type:PizzaType)
WHERE type.name = "The Barbecue Chicken Pizza" AND order.date >= date("2014-01-01") AND order.date < date("2025-01-01")
WITH substring(toString(order.date), 0, 7) AS month, details.quantity AS quantity
RETURN month, sum(quantity) AS total
ORDER BY month

//cq2 pizza that makes the most money
MATCH (pizza:Pizza)-[:OF_TYPE]->(type:PizzaType)
WITH pizza, pizza.size AS size, size(type.ingredients) AS ingredients, pizza.price AS price
RETURN pizza.pizza_id, price, size, ingredients
ORDER BY price DESC, ingredients ASC
LIMIT 1

//cq3 common ingredients of big pizza
MATCH (pizza:Pizza  {size: 'M'})-[:OF_TYPE]->(type:PizzaType)
UNWIND type.ingredients AS ingredient
RETURN ingredient AS ingredient, COUNT(*) AS common
ORDER BY common DESC

//cq4 bestseller pizza size on valentines
MATCH (order: Order)-[:HAS_DETAILS]->(orderDetails:OrderDetails)-[:FOR_PIZZA]->(pizza:Pizza)-[:OF_TYPE]->(type:PizzaType)
WHERE order.date = date('2015-02-14')
WITH pizza, pizza.size AS size, COUNT(*) AS sales
RETURN size, sales
ORDER BY sales DESC
LIMIT 1

//cq5 pizza types that arent sold
MATCH (pizza:Pizza)-[:OF_TYPE]->(type:PizzaType)
WHERE NOT EXISTS {
    MATCH (orderDetails:OrderDetails)-[:FOR_PIZZA]->(pizza)
}
RETURN DISTINCT type.name AS pizza_type

//cq7 time with most sold pizzas
MATCH (order : Order)-[:HAS_DETAILS]->(orderDetails:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)-[:OF_TYPE]->(pizzaType : PizzaType)
WHERE pizzaType.category = 'Supreme' and p.size='M'
WITH order.time AS time, sum(orderDetails.quantity) AS total_quantity
RETURN time, total_quantity
ORDER BY total_quantity DESC
LIMIT 1

//cq8 10 most used ingredients on date
MATCH (o:Order)-[:HAS_DETAILS]->(od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)-[:OF_TYPE]->(pt:PizzaType) 
WHERE o.date = date("2015-03-18")
UNWIND pt.ingredients as ingredient
RETURN ingredient, count(*) AS times_used
ORDER BY times_used DESC

LIMIT 10
