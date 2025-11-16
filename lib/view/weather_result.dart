import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherResultScreen extends StatefulWidget {
  final String index;

  const WeatherResultScreen({super.key, required this.index});

  @override
  State<WeatherResultScreen> createState() => _WeatherResultScreenState();
}

class _WeatherResultScreenState extends State<WeatherResultScreen> {
  WeatherModel? _weather;
  String? _url;
  bool _loading = false;
  String? _error;
  double? lat;
  double? lon;
  String? lastUpdated;
  bool _isCached = false;

  final _service = WeatherService();

  @override
  void initState() {
    super.initState();
    _deriveCoords(widget.index);
    _loadCache();
    _fetchWeather();
  }

  void _deriveCoords(String index) {
    final firstTwo = int.tryParse(index.substring(0, 2)) ?? 0;
    final nextTwo = int.tryParse(index.substring(2, 4)) ?? 0;
    lat = 5 + firstTwo / 10.0;
    lon = 79 + nextTwo / 10.0;
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final url =
        'https://api.open-meteo.com/v1/forecast?latitude=${lat!.toStringAsFixed(2)}&longitude=${lon!.toStringAsFixed(2)}&current_weather=true';
    _url = url;

    try {
      final weather = await _service.fetchWeather(lat!, lon!);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_weather', jsonEncode(weather.toJson()));
      await prefs.setString('last_updated', DateTime.now().toString());

      setState(() {
        _weather = weather;
        lastUpdated = DateTime.now().toLocal().toString();
        _isCached = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to fetch weather. Showing cached data.';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('cached_weather');
    final time = prefs.getString('last_updated');
    if (data != null) {
      setState(() {
        _weather = WeatherModel.fromJson(jsonDecode(data));
        lastUpdated = time;
        _isCached = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final cardColor = Theme.of(context).colorScheme.surface;

    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        title: const Text("Weather Details"),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 50,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _fetchWeather,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15)),
                          ),
                          child: const Text(
                            "Try Again",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white),
                          ),
                        )
                      ],
                    ),
                  ),
                )
              : _weather == null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_off,
                            color: textColor,
                            size: 50,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "No data available",
                            style: TextStyle(
                              color: textColor,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Card(
                          color: cardColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          elevation: 8,
                          shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Weather image or icon
                                Image.asset(
                                  "assets/cloud.png",
                                  height: 120,
                                ),
                                const SizedBox(height: 20),

                                Text("Index: ${widget.index}",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                        color: textColor)),
                                const SizedBox(height: 10),
                                Text("Latitude: ${lat!.toStringAsFixed(2)}",
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: textColor)),
                                Text("Longitude: ${lon!.toStringAsFixed(2)}",
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: textColor)),
                                const SizedBox(height: 20),
                                const Divider(height: 1, color: Colors.grey),
                                const SizedBox(height: 20),
                                
                                // Weather details in a more organized way
                                _buildWeatherDetail("🌡 Temperature", "${_weather!.temperature} °C", textColor),
                                const SizedBox(height: 12),
                                _buildWeatherDetail("💨 Wind Speed", "${_weather!.windSpeed} m/s", textColor),
                                const SizedBox(height: 12),
                                _buildWeatherDetail("📊 Weather Code", "${_weather!.weatherCode}", textColor),
                                
                                const SizedBox(height: 20),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        "Last updated: ${lastUpdated!.substring(0, 16)}",
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: textColor),
                                        textAlign: TextAlign.center,
                                      ),
                                      if (_isCached)
                                        Text(
                                          "(cached data)",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Theme.of(context).colorScheme.primary,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  "API URL: $_url",
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: textColor.withAlpha(150)),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: _fetchWeather,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(context).colorScheme.primary,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 30, vertical: 15),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15)),
                                    elevation: 4,
                                  ),
                                  child: const Text(
                                    "Refresh Weather",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.white),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
    );
  }

  Widget _buildWeatherDetail(String label, String value, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}