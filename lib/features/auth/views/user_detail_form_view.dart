import 'package:flutter/material.dart';
import 'package:hack4delhi/core/services/data_base_service.dart';
import 'package:hack4delhi/features/auth/viewmodels/auth_view_model.dart';
import 'package:hack4delhi/rootscreen.dart';
import 'package:hack4delhi/utils/places.dart';
import 'package:provider/provider.dart';

class UserDetailFormView extends StatefulWidget {
  const UserDetailFormView({super.key});

  @override
  State<UserDetailFormView> createState() => _UserDetailFormViewState();
}

class _UserDetailFormViewState extends State<UserDetailFormView> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _ageController = TextEditingController();
  final _pollutionSourceController = TextEditingController();
  
  String? _selectedPlace;
  String? _selectedCategory;
  bool _isLoading = false;

  final places = Places();
  final List<String> categories = [
    'Student',
    'Government Employee',
    'Private Employee',
    'Business Owner',
    'Homemaker',
    'Retired',
    'Other',
  ];

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authVM = context.read<AuthViewModel>();
    final userId = authVM.user?.uid;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not found. Please login again.')),
      );
      setState(() => _isLoading = false);
      return;
    }

    final dbService = DatabaseService();
    final result = await dbService.addNewUserDetail(
      userId: userId,
      username: _usernameController.text.trim(),
      placeName: _selectedPlace!,
      age: _ageController.text.trim(),
      category: _selectedCategory!,
      potentialPollutationSource: _pollutionSourceController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (result != null) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const Rootscreen()),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save details. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Welcome! Let\'s set up your profile',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'This helps us provide personalized air quality recommendations',
                style: TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
              // Username
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your username';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Age
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(
                  labelText: 'Age *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.cake),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your age';
                  }
                  final age = int.tryParse(value);
                  if (age == null || age < 1 || age > 120) {
                    return 'Please enter a valid age';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Category
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value);
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a category';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Place Name
              DropdownButtonFormField<String>(
                value: _selectedPlace,
                decoration: const InputDecoration(
                  labelText: 'Your Area *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                items: places.newDelhiLocations.map((placeMap) {
                  final name = placeMap.keys.first;
                  return DropdownMenuItem(
                    value: name,
                    child: Text(name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedPlace = value);
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select your area';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Pollution Source (Optional)
              TextFormField(
                controller: _pollutionSourceController,
                decoration: const InputDecoration(
                  labelText: 'Potential Pollution Source (Optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.factory),
                  hintText: 'e.g., Traffic, Construction, Factory',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              
              // Submit Button
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text(
                        'Continue',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _ageController.dispose();
    _pollutionSourceController.dispose();
    super.dispose();
  }
}