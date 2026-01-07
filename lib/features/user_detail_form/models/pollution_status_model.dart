class PollutionStatusModel {
  final double lat;
  final double lng;
  final int co;
  final int no2;
  final int so2;
  final int pm_10;
  final int pm_25;

  PollutionStatusModel({
    required this.lat,
    required this.lng,
    required this.co,
    required this.no2,
    required this.so2,
    required this.pm_10,
    required this.pm_25,
  });

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
      'CO': co,
      'NO2': no2,
      'SO2': so2,
      'pm_10': pm_10,
      'pm_25': pm_25,
    };
  }

  factory PollutionStatusModel.fromJson(Map<String, dynamic> json) {
    return PollutionStatusModel(
      lat: (json['lat'] ?? 0.0).toDouble(),
      lng: (json['lng'] ?? 0.0).toDouble(),
      co: json['CO'] ?? 0,
      no2: json['NO2'] ?? 0,
      so2: json['SO2'] ?? 0,
      pm_10: json['pm_10'] ?? 0,
      pm_25: json['pm_25'] ?? 0,
    );
  }
}