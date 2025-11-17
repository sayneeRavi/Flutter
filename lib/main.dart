import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _indexController = TextEditingController(text: '224164H');
  double? _latitude;
  double? _longitude;
  String? _apiUrl;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Weather data
  double? _temperature;
  double? _windspeed;
  int? _weathercode;
  DateTime? _lastUpdated;
  bool _isCached = false;

  @override
  void initState() {
    super.initState();
    _indexController.addListener(_calculateCoordinates);
    _calculateCoordinates();
    _loadCachedData();
  }

  @override
  void dispose() {
    _indexController.dispose();
    super.dispose();
  }

  // Calculate latitude and longitude from student index
  void _calculateCoordinates() {
    final index = _indexController.text;
    // Strip non-digits
    final digitsOnly = index.replaceAll(RegExp(r'[^0-9]'), '');
    
    if (digitsOnly.length >= 4) {
      final firstTwo = int.tryParse(digitsOnly.substring(0, 2)) ?? 0;
      final nextTwo = int.tryParse(digitsOnly.substring(2, 4)) ?? 0;
      
      setState(() {
        _latitude = double.parse((5 + (firstTwo / 10)).toStringAsFixed(2));
        _longitude = double.parse((79 + (nextTwo / 10)).toStringAsFixed(2));
        _apiUrl = 'https://api.open-meteo.com/v1/forecast?latitude=${_latitude}&longitude=${_longitude}&current_weather=true';
      });
    } else {
      setState(() {
        _latitude = null;
        _longitude = null;
        _apiUrl = null;
      });
    }
  }

  // Load cached data from SharedPreferences
  Future<void> _loadCachedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedTemp = prefs.getDouble('cached_temperature');
      final cachedWindspeed = prefs.getDouble('cached_windspeed');
      final cachedWeathercode = prefs.getInt('cached_weathercode');
      final cachedTimestamp = prefs.getString('cached_timestamp');
      
      if (cachedTemp != null && cachedWindspeed != null && cachedWeathercode != null) {
        setState(() {
          _temperature = cachedTemp;
          _windspeed = cachedWindspeed;
          _weathercode = cachedWeathercode;
          if (cachedTimestamp != null) {
            _lastUpdated = DateTime.parse(cachedTimestamp);
          }
        });
      }
    } catch (e) {
      // Silently handle cache load errors
    }
  }

  // Save data to cache
  Future<void> _saveToCache(double temp, double wind, int code) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('cached_temperature', temp);
      await prefs.setDouble('cached_windspeed', wind);
      await prefs.setInt('cached_weathercode', code);
      await prefs.setString('cached_timestamp', DateTime.now().toIso8601String());
    } catch (e) {
      // Silently handle cache save errors
    }
  }

  // Fetch weather data from API
  Future<void> _fetchWeather() async {
    if (_apiUrl == null) {
      setState(() {
        _errorMessage = 'Please enter a valid student index';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isCached = false;
    });

    try {
      final response = await http.get(Uri.parse(_apiUrl!)).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout. Please check your internet connection.');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final currentWeather = data['current_weather'];
        
        if (currentWeather != null) {
          final temp = currentWeather['temperature']?.toDouble() ?? 0.0;
          final wind = currentWeather['windspeed']?.toDouble() ?? 0.0;
          final code = currentWeather['weathercode']?.toInt() ?? 0;
          
          // Save to cache
          await _saveToCache(temp, wind, code);
          
          setState(() {
            _temperature = temp;
            _windspeed = wind;
            _weathercode = code;
            _lastUpdated = DateTime.now();
            _isCached = false;
            _isLoading = false;
          });
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        throw Exception('Failed to fetch weather data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      // On error, try to load cached data
      await _loadCachedData();
      
      setState(() {
        _isLoading = false;
        if (_temperature != null && _windspeed != null && _weathercode != null) {
          _isCached = true;
          _errorMessage = 'Using cached data. ${e.toString()}';
        } else {
          _errorMessage = 'Failed to fetch weather data. ${e.toString()}';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Student Index Input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Student Index',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _indexController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Enter student index',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Coordinates Display
            if (_latitude != null && _longitude != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Coordinates',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Latitude: ${_latitude!.toStringAsFixed(2)}°',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Longitude: ${_longitude!.toStringAsFixed(2)}°',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            
            const SizedBox(height: 16),
            
            // API URL Display
            if (_apiUrl != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'API URL',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _apiUrl!,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            
            const SizedBox(height: 24),
            
            // Fetch Button
            ElevatedButton(
              onPressed: _isLoading ? null : _fetchWeather,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Fetch Weather',
                      style: TextStyle(fontSize: 16),
                    ),
            ),
            
            const SizedBox(height: 24),
            
            // Error Message
            if (_errorMessage != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            
            // Weather Data Display
            if (_temperature != null && _windspeed != null && _weathercode != null)
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Weather Data',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (_isCached) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                '(cached)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildWeatherRow(
                        'Temperature',
                        '${_temperature!.toStringAsFixed(1)} °C',
                        Icons.thermostat,
                      ),
                      const SizedBox(height: 12),
                      _buildWeatherRow(
                        'Windspeed',
                        '${_windspeed!.toStringAsFixed(1)} km/h',
                        Icons.air,
                      ),
                      const SizedBox(height: 12),
                      _buildWeatherRow(
                        'Weathercode',
                        _weathercode!.toString(),
                        Icons.tag,
                      ),
                      if (_lastUpdated != null) ...[
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 8),
                        _buildWeatherRow(
                          'Last Updated',
                          _formatDateTime(_lastUpdated!),
                          Icons.access_time,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blue.shade700),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }
}

