//q1: average daily num of orders
MATCH (o:Order)
WITH o.date AS date, count(o) AS orders_per_day
RETURN avg(orders_per_day) AS avg_daily_orders;

//q2: hour with most orders
MATCH (o:Order)
RETURN o.time.hour AS hour, count(o) AS orders
ORDER BY orders DESC
LIMIT 1;

//q3: quantity of pizzas in order_details
MATCH (od:OrderDetails)
RETURN od.quantity
ORDER BY od.quantity ASC

//q4 five bestseller pizzas
//through relation, OrderDetails doesnt have pizza_id attribute
MATCH (od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)
RETURN p.pizza_id AS pizza_id, sum(od.quantity) AS sold_count
ORDER BY sold_count DESC
LIMIT 5;

//q5: annual income
//going through quantity in OrderDetails over relation with Order - date and Pizza price
//price * quantity
MATCH (o:Order)-[:HAS_DETAILS]->(od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)
RETURN o.date.year AS year,
       sum(od.quantity * p.price) AS revenue
ORDER BY year;

//q6: worstseller - remove from menu
MATCH (od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)
RETURN p.pizza_id AS pizza_id,
       sum(od.quantity) AS sold_count
ORDER BY sold_count ASC
LIMIT 1;

//q7: is the cheapest pizza bestseller - id, price, lowest price
MATCH (od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)
WITH p, sum(od.quantity) AS sold_count
WITH collect({id: p.pizza_id, price: p.price, sold: sold_count}) AS pizzas
RETURN
  pizzas[0] AS best_selling,
  reduce(min = pizzas[0].price, x IN pizzas | CASE WHEN x.price < min THEN x.price ELSE min END) AS lowest_price;

//q8: most popular pizza type from orderdetails-pizza-pizzatype
MATCH (od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)-[:OF_TYPE]->(pt:PizzaType)
RETURN pt.name AS pizzaType, COUNT(*) AS numOfOrders
ORDER BY numOfOrders DESC
LIMIT 1

//q9: most used ingredient for pizza type
MATCH (pt:PizzaType)
UNWIND pt.ingredients AS ingredient
RETURN ingredient, COUNT(DISTINCT pt.pizza_type_id) AS timesUsed
ORDER BY timesUsed DESC
LIMIT 1

//q10: ingredients of pizzas
MATCH (p:Pizza)-[:OF_TYPE]->(pt:PizzaType)
RETURN p.pizza_id, pt.ingredients

//q11: num of orders for pizza
MATCH (od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza {pizza_id: "bbq_ckn_s"})
RETURN p.pizza_id AS pizzaId, COUNT(*) AS numOfOrders

//q12: num of orders for pizza type
MATCH (o:Order)-[:HAS_DETAILS]->(od:OrderDetails)
      -[:FOR_PIZZA]->(p:Pizza)
      -[:OF_TYPE]->(pt:PizzaType)
RETURN pt.pizza_type_id AS pizzaTypeId,
       pt.name AS pizzaTypeName,
       COUNT(DISTINCT o) AS num_of_orders
ORDER BY num_of_orders DESC

//q13: num of ingredients for order
MATCH (o:Order)-[:HAS_DETAILS]->(od:OrderDetails)
      -[:FOR_PIZZA]->(p:Pizza)
      -[:OF_TYPE]->(pt:PizzaType)
UNWIND pt.ingredients AS ingredient
RETURN o.order_id AS orderId,
       COUNT(ingredient) AS num_of_ingredients
ORDER BY num_of_ingredients DESC

//q14: pizzas without ingredient
MATCH (p:Pizza)-[:OF_TYPE]->(pt:PizzaType)
WHERE NOT "Barbecue Sauce" IN pt.ingredients
RETURN p.pizza_id, pt.name

//q15: orders more exspensive than
MATCH (o:Order)-[:HAS_DETAILS]->(od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)
WITH o, SUM(od.quantity * p.price) AS total, SUM(od.quantity) AS num_of_pizzas
WHERE total > 40
RETURN o.order_id AS orderId, num_of_pizzas, total
ORDER BY total ASC

//q16: income for pizza types
MATCH (o:Order)-[:HAS_DETAILS]->(od:OrderDetails)
      -[:FOR_PIZZA]->(p:Pizza)
      -[:OF_TYPE]->(pt:PizzaType)
RETURN pt.category AS category,
       SUM(od.quantity * p.price) AS totalRevenue
ORDER BY totalRevenue DESC

//q17: quantity of orders in 2015
MATCH (o:Order)-[:HAS_DETAILS]->(od:OrderDetails) 
where o.date.year = 2015
return o.order_id as order, od.quantity as quantity

//q18: orders with more than 3 pizzas
MATCH (o:Order)-[:HAS_DETAILS]->(od:OrderDetails) 
where od.quantity>=3
return o.date as date, o.time as time, od.quantity as quantity

//q19: pizzas with 8 ingredients
MATCH (p:Pizza)-[:OF_TYPE]->(pt:PizzaType)
WHERE size(pt.ingredients) = 8
RETURN p.pizza_id AS pizza_name, p.price AS price
ORDER BY price

//q20: avg income for pizza type
match (o:Order)-[:HAS_DETAILS]->(od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)-[:OF_TYPE]->(pt : PizzaType)
with sum(od.quantity*p.price) as suma, pt.name as cat
return avg(suma) as avgerage, cat 
order by avgerage desc

//q21: difference in price for s and m pizza
MATCH (p:Pizza), (p2:Pizza), (p3:Pizza)
where p.pizza_id="bbq_ckn_m" and p2.pizza_id="bbq_ckn_s" and p3.pizza_id="bbq_ckn_l"
return p.price - p2.price as MdifferenceS, p3.price - p2.price as LdifferenceM,
p3.price - p.price as LdifferenceS

//creating node
CREATE (o:Order {date:date('2015-01-01'), time: time.realtime(), order_id:8888})

//deleting node
MATCH (o:Order {order_id: 8888})
WHERE NOT (o)--()
DELETE o;

//creating relationship property
MATCH (p:Pizza)-[r:OF_TYPE]->(pt:PizzaType)
SET r.note='connecting pizza ' + p.pizza_id + 'with type ' + pt.pizza_type_id;

//deleting relationship property
MATCH ()-[r:OF_TYPE]->()
REMOVE r.note;

//getting relationship property
MATCH (p:Pizza)-[r:OF_TYPE]->(pt:PizzaType)
RETURN r.note;

//all orders with pizzas more expensive than -
MATCH (o:Order)-[:HAS_DETAILS]->(od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)
WITH o, collect(p.price) AS prices
WHERE all(price IN prices WHERE price > 10)
RETURN o.order_id;

//why order details as node
match (o:Order{order_id:'2'})-[:HAS_DETAILS]->(od:OrderDetails)-[:FOR_PIZZA]->(p:Pizza)
with od.order_details_id as details, p.pizza_id as pizza
return details, pizza
