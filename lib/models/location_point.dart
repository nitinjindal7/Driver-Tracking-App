class LocationPoint {
  int? id;
  double latitude;
  double longitude;
  int timestamp;

  LocationPoint({this.id, required this.latitude, required this.longitude, required this.timestamp});

  Map<String, dynamic> toMap() => {'id': id, 'latitude': latitude, 'longitude': longitude, 'timestamp': timestamp};

  static LocationPoint fromMap(Map<String, dynamic> m) => LocationPoint(id: m['id'], latitude: m['latitude'], longitude: m['longitude'], timestamp: m['timestamp']);
}
