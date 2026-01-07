import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:hack4delhi/features/map/models/place_with_aqi.dart';
import 'package:hack4delhi/utils/places.dart';

class PollutionMapViewModel extends ChangeNotifier {
  final _places = Places();
  List<PlaceWithAqi> _selectedPlaces = [];
  bool _isLoading = true;

  List<PlaceWithAqi> get selectedPlaces => _selectedPlaces;
  bool get isLoading => _isLoading;

  PollutionMapViewModel() {
    _selectRandomPlaces();
  }

  void _selectRandomPlaces() {
    _isLoading = true;
    notifyListeners();

    final random = Random();
    final allLocations = _places.newDelhiLocations;
    
    // Select 5 random unique places
    final shuffled = List.from(allLocations)..shuffle(random);
    final selected = shuffled.take(5);

    _selectedPlaces = selected.map((placeMap) {
      final name = placeMap.keys.first;
      final data = placeMap[name]!;
      
      // Generate random AQI between 50 and 300
      final randomAqi = 50 + random.nextInt(251);
      
      return PlaceWithAqi(
        name: name,
        category: data['category'],
        lat: data['lat'],
        lng: data['lng'],
        aqi: randomAqi,
      );
    }).toList();

    _isLoading = false;
    notifyListeners();
  }

  void refreshPlaces() {
    _selectRandomPlaces();
  }
}