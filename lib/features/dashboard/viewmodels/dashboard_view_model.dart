import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hack4delhi/core/services/pollution_service.dart';
import 'package:hack4delhi/features/dashboard/models/aqi_model.dart';

class DashboardViewModel extends ChangeNotifier {
  final _service = PollutionService();

  Timer? _timer;
  VoidCallback? _onRefreshCallback;
  
  void startAutoRefresh({
    Duration interval = const Duration(minutes: 5),
    VoidCallback? onRefresh,
  }) {
    _onRefreshCallback = onRefresh;
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) {
      if (_lastLat != null && _lastLng != null) {
        loadAqi(_lastLat!, _lastLng!);
      }
    });
  }

  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
    _onRefreshCallback = null;
  }

  double? _lastLat;
  double? _lastLng;

  AqiModel? _aqi;
  bool _loading = false;
  String? _error;

  AqiModel? get aqi => _aqi;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadAqi(double lat, double lng) async {
    _lastLat = lat;
    _lastLng = lng;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _aqi = await _service.fetchAqi(lat, lng);
      // Call the callback after successful load
      _onRefreshCallback?.call();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}