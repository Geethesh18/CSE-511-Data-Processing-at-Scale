from neo4j import GraphDatabase

class Interface:
    def __init__(self, uri, user, password):
        self._driver = GraphDatabase.driver(uri, auth=(user, password), encrypted=False)
        self._driver.verify_connectivity()

    def close(self):
        self._driver.close()

    def bfs(self, start_node, last_node):
        """
        Args:
        start_node (int): Starting node's id
        last_node (int): Last node's id
        Returns:
        path (list): List of nodes representing the path from start_node to last_node
        """
        with self._driver.session() as session:
            query = """
                MATCH p = (start:Location {name: $start_node})-[:TRIP*]-(end:Location {name: $last_node})
                RETURN p LIMIT 1
            """
            result = session.run(query, start_node=start_node, last_node=last_node)
            path = result.single()

            if path:
                return path["p"]
            else:
                return None

    def pagerank(self, max_iterations, weight_property):
        """
        Args:
        max_iterations (int): Maximum iterations for the PageRank algorithm
        weight_property (str): Property used as weight
        Returns:
        ranked_nodes (list): List of nodes with their PageRank scores
        """
        with self._driver.session() as session:
            query = """
                CALL gds.pageRank.stream({
                    nodeProjection: 'Location',
                    relationshipProjection: {
                        TRIP: {
                            type: 'TRIP',
                            properties: $weight_property
                        }
                    },
                    maxIterations: $max_iterations
                })
                YIELD nodeId, score
                RETURN gds.util.asNode(nodeId).name AS name, score
                ORDER BY score DESC
            """
            result = session.run(query, weight_property=weight_property, max_iterations=max_iterations)
            ranked_nodes = result.data()
            return ranked_nodes
