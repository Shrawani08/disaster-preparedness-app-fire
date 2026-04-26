import 'package:flutter/material.dart';
import '../services/navigation_service.dart';

class NavigationScreen extends StatefulWidget {
  final String startRoom;

  const NavigationScreen({super.key, required this.startRoom});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  late TextEditingController _roomController;
  List<String> _path = [];
  String _errorMessage = "";
  final NavigationService _navService = NavigationService();

  @override
  void initState() {
    super.initState();
    _roomController = TextEditingController(text: widget.startRoom);
    _calculatePath();
  }

  void _calculatePath() {
    setState(() {
      _errorMessage = "";
      _path = [];
    });

    String startRoom = _roomController.text.trim();
    if (startRoom.isEmpty) {
      setState(() {
         _errorMessage = "Please enter a room number.";
      });
      return;
    }

    try {
      _path = _navService.findShortestPath(startRoom);
      setState(() {});
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll("Exception: ", "");
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Indoor Navigation"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _roomController,
              decoration: InputDecoration(
                labelText: "Enter Room Number",
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _calculatePath,
                ),
              ),
              onSubmitted: (_) => _calculatePath(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _calculatePath,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text("Find Exit Path", style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 20),
            if (_errorMessage.isNotEmpty)
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            if (_path.isNotEmpty)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Shortest Path:",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _path.length,
                        itemBuilder: (context, index) {
                          bool isStart = index == 0;
                          bool isEnd = index == _path.length - 1;
                          String node = _path[index];

                          IconData iconData = Icons.location_on;
                          Color iconColor = Colors.blue;

                          if (isStart) {
                            iconData = Icons.my_location;
                            iconColor = Colors.green;
                          } else if (isEnd) {
                            iconData = Icons.exit_to_app;
                            iconColor = Colors.red;
                          } else if (node.toLowerCase().contains("2f") || node.toLowerCase().contains("stair")) {
                             iconData = Icons.stairs;
                             iconColor = Colors.orange;
                          }

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: Icon(iconData, color: iconColor),
                              title: Text(
                                node,
                                style: TextStyle(
                                  fontWeight: isStart || isEnd ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              trailing: !isEnd
                                  ? const Icon(Icons.arrow_downward)
                                  : const Icon(Icons.check_circle, color: Colors.green),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _roomController.dispose();
    super.dispose();
  }
}
