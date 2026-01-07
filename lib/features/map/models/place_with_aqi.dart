class PlaceWithAqi {
  final String name;
  final String category;
  final double lat;
  final double lng;
  final int aqi;

  PlaceWithAqi({
    required this.name,
    required this.category,
    required this.lat,
    required this.lng,
    required this.aqi,
  });

  String get aqiLabel {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Unhealthy';
    if (aqi <= 200) return 'Very Unhealthy';
    if (aqi <= 300) return 'Hazardous';
    return 'Severe';
  }

  int get aqiColor {
    if (aqi <= 50) return 0xFF4CAF50; // Green
    if (aqi <= 100) return 0xFFFFEB3B; // Yellow
    if (aqi <= 150) return 0xFFFF9800; // Orange
    if (aqi <= 200) return 0xFFF44336; // Red
    if (aqi <= 300) return 0xFF9C27B0; // Purple
    return 0xFF795548; // Brown
  }
}