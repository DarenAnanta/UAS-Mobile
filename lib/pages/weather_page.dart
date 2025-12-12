import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({Key? key}) : super(key: key);

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final _controller = TextEditingController();
  final _weatherService = WeatherService();
  WeatherModel? _weather;
  bool _isLoading = false;
  String? _errorMessage;

  void _searchWeather() async {
    String city = _controller.text.trim();
    if (city.isEmpty) return;
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final weatherData = await _weatherService.getWeather(city);
      setState(() { _weather = weatherData; _isLoading = false; });
    } catch (e) {
      setState(() { _errorMessage = "Kota tidak ditemukan"; _isLoading = false; });
    }
  }

  Widget _buildAnalysisCard(int weatherId, double temp) {
    String title, message;
    Color color, bgColor;
    IconData icon;

    if (weatherId >= 200 && weatherId <= 531) {
      title = "Tunda Panen ⚠️";
      message = "Hujan meningkatkan kadar air. Rendemen bisa turun drastis.";
      color = Colors.orange.shade900;
      bgColor = Colors.orange.shade50;
      icon = Icons.water_drop;
    } else if (weatherId == 800 || temp > 30) {
      title = "Siap Panen ✅";
      message = "Panas optimal! Akumulasi gula maksimal. Segera giling.";
      color = Colors.green.shade900;
      bgColor = Colors.green.shade50;
      icon = Icons.sunny;
    } else {
      title = "Kondisi Normal ℹ️";
      message = "Cuaca kondusif. Cek brix manual sebelum tebang.";
      color = Colors.blue.shade900;
      bgColor = Colors.blue.shade50;
      icon = Icons.cloud;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
                const SizedBox(height: 4),
                Text(message, style: TextStyle(color: color.withOpacity(0.8), height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Agar gradient sampai atas
      appBar: AppBar(title: const Text('Dashboard Cuaca')),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade50, Colors.white], // Background Gradasi Halus
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // SEARCH BAR MODERN
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                  ),
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Cari Kota Kebun...',
                      prefixIcon: const Icon(Icons.search, color: Colors.green),
                      suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: _searchWeather),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                    onSubmitted: (_) => _searchWeather(),
                  ),
                ),
                const SizedBox(height: 30),

                if (_isLoading) const CircularProgressIndicator()
                else if (_errorMessage != null) Text(_errorMessage!, style: const TextStyle(color: Colors.red))
                else if (_weather != null) ...[
                    // WEATHER MAIN INFO
                    Column(
                      children: [
                        Text(_weather!.cityName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 10),
                        Text('${_weather!.temperature.toStringAsFixed(1)}°',
                            style: TextStyle(fontSize: 80, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: Colors.green.shade800, borderRadius: BorderRadius.circular(20)),
                          child: Text(_weather!.description.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    _buildAnalysisCard(_weather!.weatherId, _weather!.temperature),
                  ] else
                  // EMPTY STATE
                    Column(
                      children: [
                        Icon(Icons.cloud_off, size: 80, color: Colors.green.shade100),
                        const SizedBox(height: 20),
                        Text("Masukkan lokasi kebun untuk\nmelihat prediksi panen.",
                            textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}