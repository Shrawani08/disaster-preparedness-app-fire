import '../data/graph_data.dart';

class NavigationService {
  /// Finds the shortest path from the given startNode to the closest exit
  /// using Dijkstra's Algorithm.
  List<String> findShortestPath(String startNode, {String? targetNode}) {
    if (!graph.containsKey(startNode)) {
      throw Exception("Invalid room number");
    }

    Map<String, double> distances = {};
    Map<String, String> previous = {};
    List<String> unvisited = graph.keys.toList();

    for (var node in graph.keys) {
      distances[node] = double.infinity;
    }
    distances[startNode] = 0;

    while (unvisited.isNotEmpty) {
      unvisited.sort((a, b) => distances[a]!.compareTo(distances[b]!));
      String current = unvisited.first;

      // If the smallest distance is infinity, we can't reach any more nodes
      if (distances[current] == double.infinity) break;

      unvisited.remove(current);

      if (targetNode != null && current == targetNode) {
        break; // Found specific target
      }
      
      // If we don't have a specific target, we are looking for ANY exit.
      // Since we visit nodes in order of shortest distance, the first 'Exit' we hit is the closest!
      if (targetNode == null && current.toLowerCase().startsWith('exit')) {
        targetNode = current;
        break;
      }

      if (graph[current] != null) {
        for (var neighbor in graph[current]!.keys) {
          if (unvisited.contains(neighbor)) {
            double alt = distances[current]! + graph[current]![neighbor]!;
            if (alt < distances[neighbor]!) {
              distances[neighbor] = alt;
              previous[neighbor] = current;
            }
          }
        }
      }
    }

    // if targetNode is null, it means no exit is reachable
    if (targetNode == null || (!previous.containsKey(targetNode) && startNode != targetNode)) {
       throw Exception("No path found to exit.");
    }

    List<String> path = [];
    String? current = targetNode;
    while (current != null) {
      path.insert(0, current);
      current = previous[current];
    }

    return path;
  }
}
