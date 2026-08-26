//qp1 create projection Order-PizzaType
CALL gds.graph.project.cypher(
  'order-pizzatype',
  '
  MATCH (o:Order) RETURN id(o) AS id
  UNION
  MATCH (pt:PizzaType) RETURN id(pt) AS id
  ',
  '
  MATCH (o:Order)-[:HAS_DETAILS]->(:OrderDetails)-[:FOR_PIZZA]->(:Pizza)-[:OF_TYPE]->(pt:PizzaType)
  RETURN id(o) AS source, id(pt) AS target
  '
)
YIELD graphName;

//qp2 details about projection
CALL gds.graph.list()

//gp3 drop projection
CALL gds.graph.drop('order-pizzatype')

//qp5 pageRank
CALL gds.pageRank.stream('order-pizzatype')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS n, score
WHERE n:PizzaType
RETURN n.pizza_type_id AS pizza_type, score
ORDER BY score DESC
LIMIT 5;

//qp6 clusters of orders
CALL gds.louvain.stream('order-pizzatype')
YIELD nodeId, communityId
WITH gds.util.asNode(nodeId) AS n, communityId
RETURN
  CASE WHEN n:Order THEN n.order_id END AS order_id,
  communityId
ORDER BY communityId
LIMIT 20;

//qp7 num of clusters of orders
CALL gds.louvain.stream('order-pizzatype')
YIELD communityId
RETURN count(DISTINCT communityId) AS number_of_communities;

//qp8 degree centrality of pizza types
CALL gds.degree.stream('order-pizzatype', { orientation: 'REVERSE' })
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS n, score
WHERE n:PizzaType
RETURN n.pizza_type_id AS pizza_type, score
ORDER BY score DESC
LIMIT 5;

call gds.louvain.stream('order-pizzatype')
yield communityId, nodeId
WITH gds.util.asNode(nodeId) AS n, communityId
RETURN
  CASE WHEN n:Order THEN n END AS order
limit 1
