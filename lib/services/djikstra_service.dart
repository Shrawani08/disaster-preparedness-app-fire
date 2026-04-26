
class DijkstraService {
  final Map<String, Map<String, double>> graph;

  DijkstraService(this.graph);

  List<String> findShortestPath(String start, String end) {
    final distances = <String, double>{};
    final previous = <String, String?>{};
    final unvisited = <String>{};

    // Initialize
    for (var node in graph.keys) {
      distances[node] = double.infinity;
      previous[node] = null;
      unvisited.add(node);
    }

    distances[start] = 0;

    while (unvisited.isNotEmpty) {
      // Get node with minimum distance
      String current = unvisited.reduce((a, b) =>
      distances[a]! < distances[b]! ? a : b);

      if (current == end) break;

      unvisited.remove(current);

      graph[current]?.forEach((neighbor, weight) {
        if (!unvisited.contains(neighbor)) return;

        double alt = distances[current]! + weight;
        if (alt < distances[neighbor]!) {
          distances[neighbor] = alt;
          previous[neighbor] = current;
        }
      });
    }

    // Reconstruct Path
    List<String> path = [];
    String? current = end;

    while (current != null) {
      path.insert(0, current);
      current = previous[current];
    }

    return path;
  }
}
