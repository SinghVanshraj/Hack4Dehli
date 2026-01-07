import 'package:flutter/material.dart';
import 'package:hack4delhi/core/services/data_base_service.dart';
import 'package:hack4delhi/core/widgets/pollution_parameter_card.dart';
import 'package:hack4delhi/features/auth/viewmodels/auth_view_model.dart';
import 'package:hack4delhi/features/dashboard/viewmodels/dashboard_view_model.dart';
import 'package:provider/provider.dart';
import '../../../utils/places.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final place = Places();
  String selectedplace = "India Gate";
  
  DashboardViewModel? _dashboardViewModel;
  final _dbService = DatabaseService();

  @override
  void initState() {
    super.initState();

    final placeMap = place.newDelhiLocations.firstWhere(
      (p) => p.keys.first == selectedplace,
    );

    final data = placeMap[selectedplace]!;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _dashboardViewModel = context.read<DashboardViewModel>();
      _dashboardViewModel?.loadAqi(data['lat'], data['lng']).then((_) {
        // Save pollution data after loading
        _savePollutionData(selectedplace, data['lat'], data['lng']);
      });
      _dashboardViewModel?.startAutoRefresh(
        onRefresh: () => _savePollutionData(selectedplace, data['lat'], data['lng']),
      );
    });
  }

  Future<void> _savePollutionData(String placeName, double lat, double lng) async {
    final authVM = context.read<AuthViewModel>();
    final dashboardVM = context.read<DashboardViewModel>();
    
    if (authVM.user == null || dashboardVM.aqi == null) return;

    await _dbService.savePollutionStatus(
      userId: authVM.user!.uid,
      placeName: placeName,
      lat: lat,
      lng: lng,
      co: dashboardVM.aqi!.co,
      no2: dashboardVM.aqi!.no2,
      so2: dashboardVM.aqi!.so2,
      pm_10: dashboardVM.aqi!.pm_10,
      pm_25: dashboardVM.aqi!.pm_25,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final pollutionstatus = context.watch<DashboardViewModel>();

    return SafeArea(
      child: Scaffold(
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(color: Colors.blue),
                child: Text(
                  'Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
              const ListTile(
                leading: Icon(Icons.home),
                title: Text('Profile'),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                onTap: () {
                  authVM.signOut();
                  Navigator.pop(context);
                },
                title: const Text('Logout'),
              ),
            ],
          ),
        ),
        appBar: AppBar(
          title: const Text('Home Dashboard'),
          elevation: 2,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: DropdownButtonFormField<String>(
                    isDense: false,
                    value: selectedplace,
                    decoration: const InputDecoration(
                      labelText: 'Select Location',
                      border: InputBorder.none,
                    ),
                    items: place.newDelhiLocations.map((placeMap) {
                      final name = placeMap.keys.first;
                      return DropdownMenuItem<String>(
                        value: name,
                        child: Text(name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      
                      final placeMap = place.newDelhiLocations.firstWhere(
                        (p) => p.keys.first == value,
                      );

                      final data = placeMap[value]!;

                      setState(() {
                        selectedplace = value;
                      });

                      pollutionstatus.loadAqi(data['lat'], data['lng']).then((_) {
                        _savePollutionData(value, data['lat'], data['lng']);
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (pollutionstatus.loading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              if (pollutionstatus.error != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    color: Colors.red[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        pollutionstatus.error!.toString(),
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                ),
              if (pollutionstatus.aqi != null) ...[
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text(
                          'Current AQI',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          selectedplace,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          pollutionstatus.aqi!.aqi.toString(),
                          style: const TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _getAqiColor(pollutionstatus.aqi!.aqi),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _getAqiLabel(pollutionstatus.aqi!.aqi),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'Pollutants Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Expanded(
                              child: PollutionParameterCard(
                                type: 'PM 2.5',
                                valueofparticle: pollutionstatus.aqi!.pm_25,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: PollutionParameterCard(
                                type: 'PM 10',
                                valueofparticle: pollutionstatus.aqi!.pm_10,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Expanded(
                              child: PollutionParameterCard(
                                type: 'NO2',
                                valueofparticle: pollutionstatus.aqi!.no2,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: PollutionParameterCard(
                                type: 'SO2',
                                valueofparticle: pollutionstatus.aqi!.so2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: PollutionParameterCard(
                                type: 'CO',
                                valueofparticle: pollutionstatus.aqi!.co,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Expanded(child: SizedBox()),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getAqiColor(int aqi) {
    if (aqi <= 50) return Colors.green;
    if (aqi <= 100) return Colors.yellow[700]!;
    if (aqi <= 150) return Colors.orange;
    if (aqi <= 200) return Colors.red;
    if (aqi <= 300) return Colors.purple;
    return Colors.brown;
  }

  String _getAqiLabel(int aqi) {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Unhealthy for Sensitive';
    if (aqi <= 200) return 'Unhealthy';
    if (aqi <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }

  @override
  void dispose() {
    _dashboardViewModel?.stopAutoRefresh();
    super.dispose();
  }
}