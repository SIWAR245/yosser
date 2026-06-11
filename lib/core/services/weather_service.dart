import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;

class WeatherData {
  final double temp;
  final String city;
  final int weatherCode;

  WeatherData({
    required this.temp,
    required this.city,
    required this.weatherCode,
  });
}

class WeatherService {

  // 📍 1. GET GPS POSITION
  static Future<Position> getPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("GPS désactivé");
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception("Permission GPS refusée définitivement");
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // 🏙️ 2. GET CITY NAME (FREE)
  static Future<String> getCity(double lat, double lon) async {
    List<Placemark> placemarks =
    await placemarkFromCoordinates(lat, lon);

    return placemarks.first.locality ?? "Unknown";
  }

  // 🌤️ 3. GET WEATHER (FREE OPEN-METEO)
  static Future<WeatherData> getWeather() async {
    final pos = await getPosition();

    final city = await getCity(pos.latitude, pos.longitude);

    final url = Uri.parse(
      "https://api.open-meteo.com/v1/forecast"
          "?latitude=${pos.latitude}"
          "&longitude=${pos.longitude}"
          "&current=temperature_2m,weather_code",
    );

    final res = await http.get(url);
    final data = jsonDecode(res.body);

    return WeatherData(
      temp: data["current"]["temperature_2m"].toDouble(),
      city: city,
      weatherCode: data["current"]["weather_code"],
    );
  }
}

String weatherToText(int code) {
  if (code == 0) return "Clear sky ☀️";
  if (code <= 3) return "Partly cloudy ⛅";
  if (code <= 48) return "Fog 🌫️";
  if (code <= 67) return "Rain 🌧️";
  if (code <= 77) return "Snow ❄️";
  if (code <= 82) return "Rain showers 🌦️";
  return "Storm ⛈️";
}