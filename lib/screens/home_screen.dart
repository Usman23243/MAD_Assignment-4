import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'; // OSM Package
import 'package:latlong2/latlong.dart'; // OSM Coordinates
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '/services/api_service.dart';
import '/models/activity_model.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService api = ApiService();
  final MapController _mapController = MapController();

  // Default Location (Islamabad)
  LatLng currentPosition = LatLng(33.6844, 73.0479);
  List<Activity> activities = [];
  String status = "Ready";

  @override
  void initState() {
    super.initState();
    _getCurrentLocation(); // App start hotay hi location lo
    _loadHistory();        // Aur purana data bhi load karo
  }

  // 1. Get Live Location (GPS)
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    Position position = await Geolocator.getCurrentPosition();
    setState(() {
      currentPosition = LatLng(position.latitude, position.longitude);
    });

    // Map ko user ki location par move karo
    _mapController.move(currentPosition, 15);
  }

  // 2. Load Data from API
  void _loadHistory() async {
    var data = await api.fetchActivities();
    setState(() { activities = data; });
  }

  // 3. Capture & Upload
  Future<void> _addActivity() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      setState(() { status = "Syncing..."; });

      // Current location bhej rahe hain
      bool success = await api.postActivity(
          currentPosition.latitude, currentPosition.longitude, photo.path);

      setState(() { status = success ? "Uploaded!" : "Saved Offline"; });
      _loadHistory(); // List refresh karo
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("SmartTracker (OSM)")),
      body: Column(
        children: [
          // --- OPEN STREET MAP SECTION ---
          Container(
            height: 300, // Map ki height
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: currentPosition, // Start position
                initialZoom: 15.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.app',
                ),
                MarkerLayer(
                  markers: [
                    // Yeh Laal (Red) Pin hai user ki location par
                    Marker(
                      point: currentPosition,
                      width: 80,
                      height: 80,
                      child: Icon(Icons.location_pin, color: Colors.red, size: 40),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // --- CONTROLS & HISTORY ---
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Text("Status: $status", style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      icon: Icon(Icons.my_location),
                      label: Text("My Loc"),
                      onPressed: _getCurrentLocation,
                    ),
                    ElevatedButton.icon(
                      icon: Icon(Icons.camera_alt),
                      label: Text("Capture"),
                      onPressed: _addActivity,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // --- HISTORY LIST ---
          Expanded(
            child: ListView.builder(
              itemCount: activities.length,
              itemBuilder: (context, index) {
                return Card(
                  child: ListTile(
                    leading: Icon(Icons.history, color: Colors.blue),
                    title: Text(activities[index].timestamp),
                    subtitle: Text("Lat: ${activities[index].lat}"),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}