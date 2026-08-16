import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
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
    try {
      final result = await WeatherService().getWeather();
      if (!mounted) return;
      setState(() {
        weather = result;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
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
        child: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF88A63C),
          ),
        ),
      );
    }

    if (weather == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: kLightGreen),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(color: kLightGreen, shape: BoxShape.circle),
              child: Icon(Icons.cloud_off_rounded, color: kDarkGreen, size: 24),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Weather unavailable', style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 14)),
                  SizedBox(height: 2),
                  Text('Check your internet connection', style: TextStyle(color: context.appTextGrey, fontSize: 12)),
                ],
              ),
            ),
            GestureDetector(
              onTap: fetchWeather,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded, color: kDarkGreen, size: 16),
                    SizedBox(width: 4),
                    Text('Retry', style: TextStyle(color: kDarkGreen, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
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
            colors: [Color(0xFF1B5E3B), Color(0xFF52B788)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B5E3B).withOpacity(0.30),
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
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            weather!.cityName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 3),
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
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18),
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
                SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      Icons.eco_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                    SizedBox(width: 8),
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
                    SizedBox(width: 6),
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
        SizedBox(width: 7),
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
            SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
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
