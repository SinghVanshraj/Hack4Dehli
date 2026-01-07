import 'dart:convert';
import 'package:hack4delhi/features/dashboard/models/aqi_model.dart';
import 'package:http/http.dart' as http;

class PollutionService {
  static const String _token = 'dd1de1693c7b1df2275b41287fdccd56beeaca7f';

  Future<AqiModel> fetchAqi(double lat, double lng) async {
    final url = Uri.parse(
      'https://api.waqi.info/feed/geo:$lat;$lng/?token=$_token',
    );

    final response = await http.get(url);
    final json = jsonDecode(response.body);

    if (json['status'] != 'ok') {
      throw Exception(json['data']);
    }

    return AqiModel.fromJson(json['data']);
  }
}