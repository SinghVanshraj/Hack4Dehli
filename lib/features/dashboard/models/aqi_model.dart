class AqiModel {
  final int aqi;
  final int pm_25;
  final int pm_10;
  final int no2;
  final int so2;
  final int co;
  
  AqiModel({
    required this.aqi,
    required this.pm_25,
    required this.pm_10,
    required this.no2,
    required this.so2,
    required this.co,
  });

  factory AqiModel.fromJson(Map<String, dynamic> json) {
    return AqiModel(
      aqi: json['aqi'] ?? 0,
      pm_25: (json['iaqi']?['pm25']?['v'] ?? 0).toInt(),
      pm_10: (json['iaqi']?['pm10']?['v'] ?? 0).toInt(),
      no2: (json['iaqi']?['no2']?['v'] ?? 0).toInt(),
      so2: (json['iaqi']?['so2']?['v'] ?? 0).toInt(),
      co: (json['iaqi']?['co']?['v'] ?? 0).toInt(),
    );
  }

  @override
  String toString() {
    return 'AqiModel(aqi: $aqi, pm_25: $pm_25, pm_10: $pm_10, no2: $no2, so2: $so2, co: $co)';
  }
}