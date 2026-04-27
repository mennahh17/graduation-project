import 'package:flutter/material.dart';
import '../../data/models/forecast_model.dart';

class WeatherDayDetailsScreen extends StatelessWidget {
  final String dayName;
  final List<ForecastModel> dayForecast;

  const WeatherDayDetailsScreen({
    super.key,
    required this.dayName,
    required this.dayForecast,
  });

  IconData getWeatherIcon(String description) {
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

  String formatHour(DateTime dateTime) {
    final hour = dateTime.hour;
    if (hour == 0) return '12 AM';
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';
    return '${hour - 12} PM';
  }

  @override
  Widget build(BuildContext context) {
    final first = dayForecast.first;

    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF97B647), Color(0xFF6F8F2C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(36),
                    bottomRight: Radius.circular(36),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '$dayName Details',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Icon(
                      getWeatherIcon(first.description),
                      color: Colors.white,
                      size: 90,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      first.description,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${first.temperature.toStringAsFixed(1)}°C',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 56,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _InfoBox(
                            icon: Icons.water_drop_outlined,
                            title: 'Humidity',
                            value: '${first.humidity}%',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoBox(
                            icon: Icons.air,
                            title: 'Wind',
                            value: '${first.windSpeed.toStringAsFixed(1)} m/s',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const _SectionTitle(title: 'Day Forecast'),
                    const SizedBox(height: 10),

                    SizedBox(
                      height: 132,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: dayForecast.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final item = dayForecast[index];

                          return Container(
                            width: 82,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.78),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0xFFD9E3B8),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  formatHour(item.dateTime),
                                  style: const TextStyle(
                                    color: Color(0xFF6F8F2C),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Icon(
                                  getWeatherIcon(item.description),
                                  color: const Color(0xFF88A63C),
                                  size: 28,
                                ),
                                Text(
                                  '${item.temperature.toStringAsFixed(0)}°',
                                  style: const TextStyle(
                                    color: Color(0xFF6F8F2C),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9E3B8),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.eco_outlined,
                            color: Color(0xFF6F8F2C),
                            size: 32,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Check the weather during the day before watering or moving your seedlings.',
                              style: TextStyle(
                                color: Color(0xFF6F8F2C),
                                fontSize: 14,
                                height: 1.4,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoBox({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD9E3B8)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF88A63C), size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(color: Color(0xFF6F8F2C), fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF6F8F2C),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF88A63C),
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}