import 'package:flutter/material.dart';

class PollutionParameterCard extends StatelessWidget {
  final String type;
  final int valueofparticle;
  
  const PollutionParameterCard({
    super.key, 
    required this.type, 
    required this.valueofparticle
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              type,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              valueofparticle > 99 ? valueofparticle.toString() : valueofparticle > 9 ? '0${valueofparticle.toString()}' : '00${valueofparticle.toString()}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}