import 'package:flutter/material.dart';
import 'package:grad_project/features/weather/presentation/screens/weather_details_screen.dart';
import '../../data/models/weather_model.dart';
import '../../data/services/weather_service.dart';

class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  WeatherModel? weather;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    final service = WeatherService();
    final result = await service.getWeather("Cairo");

    if (!mounted) return;

    setState(() {
      weather = result;
      isLoading = false;
    });
  }

  IconData _getWeatherIcon(String description) {
    final desc = description.toLowerCase();

    if (desc.contains('cloud')) return Icons.cloud;
    if (desc.contains('rain')) return Icons.water_drop;
    if (desc.contains('storm') || desc.contains('thunder')) {
      return Icons.thunderstorm;
    }
    if (desc.contains('mist') || desc.contains('fog') || desc.contains('haze')) {
      return Icons.blur_on;
    }

    return Icons.wb_sunny_rounded;
  }

  String _getPlantTip(WeatherModel weather) {
    if (weather.temperature >= 34) {
      return 'Hot day: keep seedlings away from direct sunlight.';
    }

    if (weather.humidity <= 20) {
      return 'Low humidity: check soil moisture more often.';
    }

    if (weather.windSpeed >= 8) {
      return 'Windy weather: protect small seedlings.';
    }

    return 'Good weather for plant care today.';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        width: double.infinity,
        height: 150,
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFD9E3B8),
          borderRadius: BorderRadius.circular(26),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF88A63C),
          ),
        ),
      );
    }

    if (weather == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white54,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF97B647)),
        ),
        child: const Text(
          'Failed to load weather',
          style: TextStyle(
            color: Color(0xFF6F8F2C),
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final icon = _getWeatherIcon(weather!.description);
    final tip = _getPlantTip(weather!);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const WeatherDetailsScreen(),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF97B647),
              Color(0xFF6F8F2C),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6F8F2C).withOpacity(0.28),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              top: -24,
              child: Icon(
                icon,
                size: 125,
                color: Colors.white.withOpacity(0.15),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.22),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.35),
                        ),
                      ),
                      child: Icon(
                        icon,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            weather!.cityName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            weather!.description,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${weather!.temperature.toStringAsFixed(1)}°',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.22),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _WeatherInfoItem(
                          icon: Icons.water_drop_outlined,
                          title: 'Humidity',
                          value: '${weather!.humidity}%',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: Colors.white.withOpacity(0.25),
                      ),
                      Expanded(
                        child: _WeatherInfoItem(
                          icon: Icons.air,
                          title: 'Wind',
                          value: '${weather!.windSpeed.toStringAsFixed(1)} m/s',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.eco_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tip,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.95),
                          fontSize: 13,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white.withOpacity(0.9),
                      size: 15,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherInfoItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _WeatherInfoItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
        const SizedBox(width: 7),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.white.withOpacity(0.75),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}