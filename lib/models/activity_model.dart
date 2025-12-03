class Activity {
  final String id;
  final String timestamp;
  final double lat;
  final double lng;
  final String imagePath;

  Activity({
    required this.id,
    required this.timestamp,
    required this.lat,
    required this.lng,
    required this.imagePath
  });

  // JSON (Server Data) se Dart Object banata hai
  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id']?.toString() ?? '0', // Safety check agar ID null ho
      timestamp: json['timestamp'] ?? 'Unknown Time',
      // Lat/Lng ko double mein convert karna zaroori hai
      lat: (json['lat'] is int) ? (json['lat'] as int).toDouble() : (json['lat'] ?? 0.0),
      lng: (json['lng'] is int) ? (json['lng'] as int).toDouble() : (json['lng'] ?? 0.0),
      imagePath: json['image'] ?? '',
    );
  }

  // Dart Object ko wapis JSON banata hai (Save karne ke liye)
  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp,
    'lat': lat,
    'lng': lng,
    'image': imagePath,
  };
}