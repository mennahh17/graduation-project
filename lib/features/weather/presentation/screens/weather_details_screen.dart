import 'package:flutter/material.dart';
import '../../data/models/weather_model.dart';
import '../../data/models/forecast_model.dart';
import '../../data/services/weather_service.dart';
import 'weather_day_details_screen.dart';

class WeatherDetailsScreen extends StatefulWidget {
  const WeatherDetailsScreen({super.key});

  @override
  State<WeatherDetailsScreen> createState() => _WeatherDetailsScreenState();
}

class _WeatherDetailsScreenState extends State<WeatherDetailsScreen> {
  WeatherModel? weather;
  List<ForecastModel> forecast = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchWeatherData();
  }

  Future<void> fetchWeatherData() async {
    try {
      final service = WeatherService();
      final city = await service.getCityFromLocation();
      final currentWeather = await service.getWeather(city);
      final forecastData = await service.getForecast(city);
      if (!mounted) return;
      setState(() {
        weather = currentWeather;
        forecast = forecastData;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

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

  List<_WeatherAlert> getAlerts(WeatherModel weather) {
    final alerts = <_WeatherAlert>[];

    if (weather.temperature >= 35) {
      alerts.add(
        _WeatherAlert(
          icon: Icons.local_fire_department_outlined,
          title: 'High Temperature Warning',
          message: 'Avoid direct sunlight. Move seedlings to a shaded place.',
        ),
      );
    }

    if (weather.humidity <= 20) {
      alerts.add(
        _WeatherAlert(
          icon: Icons.water_drop_outlined,
          title: 'Low Humidity Alert',
          message: 'Check soil moisture more often and water carefully.',
        ),
      );
    }

    if (weather.windSpeed >= 8) {
      alerts.add(
        _WeatherAlert(
          icon: Icons.air,
          title: 'Strong Wind Alert',
          message: 'Protect small seedlings or move pots indoors.',
        ),
      );
    }

    return alerts;
  }

  String getSeasonalTip() {
    final month = DateTime.now().month;
    if (month >= 12 || month <= 2) {
      return '❄️ Winter: Reduce watering frequency. Move sensitive plants indoors. Watch for frost damage.';
    } else if (month <= 5) {
      return '🌸 Spring: Great time to repot and fertilize! Increase watering as temperatures rise.';
    } else if (month <= 8) {
      return '☀️ Summer: Water early morning to avoid evaporation. Shade seedlings from intense midday sun.';
    } else {
      return '🍂 Autumn: Start reducing fertilizing. Prepare plants for cooler temperatures ahead.';
    }
  }

  String getPlantTip(WeatherModel weather) {
    if (weather.temperature >= 35) {
      return 'Today is very hot. Seedlings may dry quickly, so keep them away from direct sunlight and water early morning.';
    }

    if (weather.humidity <= 20) {
      return 'Humidity is low today. Check the soil before watering and avoid letting seedlings dry out.';
    }

    if (weather.windSpeed >= 8) {
      return 'Wind is strong today. Small seedlings need protection to avoid damage.';
    }

    return 'Weather looks good today. Keep checking your seedlings and maintain normal care.';
  }

  List<ForecastModel> getHourlyForecast() {
    // Return all data points for the next 48 hours (16 × 3h intervals)
    return forecast.take(16).toList();
  }

  List<ForecastModel> getDailyForecast() {
    final Map<String, ForecastModel> dailyMap = {};

    for (final item in forecast) {
      final key =
          '${item.dateTime.year}-${item.dateTime.month}-${item.dateTime.day}';

      if (!dailyMap.containsKey(key)) {
        dailyMap[key] = item;
      }
    }

    return dailyMap.values.take(5).toList();
  }

  String formatHour(DateTime dateTime) {
    final hour = dateTime.hour;

    if (hour == 0) return '12 AM';
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';

    return '${hour - 12} PM';
  }

  String formatDay(DateTime dateTime) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[dateTime.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F7EE),
      body: SafeArea(
        child: isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: const Color(0xFF52B788),
                ),
              )
            : weather == null
                ? Center(
                    child: Text(
                      'Failed to load weather',
                      style: TextStyle(
                        color: Color(0xFF2D6A4F),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : _WeatherDetailsContent(
                    weather: weather!,
                    icon: getWeatherIcon(weather!.description),
                    alerts: getAlerts(weather!),
                    plantTip: getPlantTip(weather!),
                    seasonalTip: getSeasonalTip(),
                    hourlyForecast: getHourlyForecast(),
                    dailyForecast: getDailyForecast(),
                    allForecast: forecast,
                    getWeatherIcon: getWeatherIcon,
                    formatHour: formatHour,
                    formatDay: formatDay,
                  ),
      ),
    );
  }
}

class _WeatherDetailsContent extends StatelessWidget {
  final WeatherModel weather;
  final IconData icon;
  final List<_WeatherAlert> alerts;
  final String plantTip;
  final String seasonalTip;
  final List<ForecastModel> hourlyForecast;
  final List<ForecastModel> dailyForecast;
  final List<ForecastModel> allForecast;
  final IconData Function(String description) getWeatherIcon;
  final String Function(DateTime dateTime) formatHour;
  final String Function(DateTime dateTime) formatDay;

  const _WeatherDetailsContent({
    required this.weather,
    required this.icon,
    required this.alerts,
    required this.plantTip,
    required this.seasonalTip,
    required this.hourlyForecast,
    required this.dailyForecast,
    required this.allForecast,
    required this.getWeatherIcon,
    required this.formatHour,
    required this.formatDay,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF2D6A4F),
                  Color(0xFF52B788),
                ],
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
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        splashRadius: 22,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Weather Details',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(width: 48),
                  ],
                ),
                SizedBox(height: 18),
                Icon(
                  icon,
                  size: 92,
                  color: Colors.white,
                ),
                SizedBox(height: 12),
                Text(
                  weather.cityName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  weather.description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  '${weather.temperature.toStringAsFixed(1)}°C',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 58,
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
                        value: '${weather.humidity}%',
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _InfoBox(
                        icon: Icons.air,
                        title: 'Wind',
                        value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 18),

                _PlantTipCard(tip: plantTip),

                SizedBox(height: 12),

                // ── Seasonal tip ─────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFD8F3DC)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_month_rounded,
                          color: Color(0xFF52B788), size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(seasonalTip,
                            style: TextStyle(
                                color: Color(0xFF2D6A4F),
                                fontSize: 13,
                                height: 1.45,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                const _SectionTitle(title: 'Hourly Forecast'),
                SizedBox(height: 10),
                _HourlyForecastList(
                  hourlyForecast: hourlyForecast,
                  getWeatherIcon: getWeatherIcon,
                  formatHour: formatHour,
                ),

                SizedBox(height: 20),

                const _SectionTitle(title: 'Next 5 Days'),
                SizedBox(height: 10),
                _DailyForecastList(
                  dailyForecast: dailyForecast,
                  allForecast: allForecast,
                  getWeatherIcon: getWeatherIcon,
                  formatDay: formatDay,
                ),

                SizedBox(height: 20),

                if (alerts.isNotEmpty) ...[
                  const _SectionTitle(title: 'Weather Alerts 🚨'),
                  SizedBox(height: 10),
                  ...alerts.map((alert) => _AlertCard(alert: alert)),
                ] else
                  const _NoAlertCard(),

                SizedBox(height: 20),

                const _SectionTitle(title: 'Today Care Plan'),
                SizedBox(height: 10),
                const _CarePlanCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HourlyForecastList extends StatelessWidget {
  final List<ForecastModel> hourlyForecast;
  final IconData Function(String description) getWeatherIcon;
  final String Function(DateTime dateTime) formatHour;

  const _HourlyForecastList({
    required this.hourlyForecast,
    required this.getWeatherIcon,
    required this.formatHour,
  });

  @override
  Widget build(BuildContext context) {
    if (hourlyForecast.isEmpty) {
      return const _EmptyForecastCard(text: 'Hourly forecast is not available.');
    }

    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        itemCount: hourlyForecast.length,
        separatorBuilder: (context, index) => SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = hourlyForecast[index];
          final isNow = index == 0;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 76,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: isNow ? const Color(0xFF2D6A4F) : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isNow ? const Color(0xFF2D6A4F) : const Color(0xFFD8F3DC),
              ),
              boxShadow: isNow
                  ? [BoxShadow(color: const Color(0xFF2D6A4F).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isNow ? 'Now' : formatHour(item.dateTime),
                  style: TextStyle(
                    color: isNow ? Colors.white : const Color(0xFF2D6A4F),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(
                  getWeatherIcon(item.description),
                  color: isNow ? Colors.white : const Color(0xFF52B788),
                  size: 26,
                ),
                Text(
                  '${item.temperature.toStringAsFixed(0)}°',
                  style: TextStyle(
                    color: isNow ? Colors.white : const Color(0xFF2D6A4F),
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.water_drop_outlined,
                        size: 10,
                        color: isNow ? Colors.white70 : const Color(0xFF52B788)),
                    SizedBox(width: 2),
                    Text(
                      '${item.humidity}%',
                      style: TextStyle(
                        color: isNow ? Colors.white70 : const Color(0xFF52B788),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DailyForecastList extends StatelessWidget {
  final List<ForecastModel> dailyForecast;
  final List<ForecastModel> allForecast;
  final IconData Function(String description) getWeatherIcon;
  final String Function(DateTime dateTime) formatDay;

  const _DailyForecastList({
    required this.dailyForecast,
    required this.allForecast,
    required this.getWeatherIcon,
    required this.formatDay,
  });

  @override
  Widget build(BuildContext context) {
    if (dailyForecast.isEmpty) {
      return const _EmptyForecastCard(text: 'Daily forecast is not available.');
    }

    return Column(
      children: dailyForecast.map((item) {
        final dayForecast = allForecast.where((forecastItem) {
          return forecastItem.dateTime.year == item.dateTime.year &&
              forecastItem.dateTime.month == item.dateTime.month &&
              forecastItem.dateTime.day == item.dateTime.day;
        }).toList();

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WeatherDayDetailsScreen(
                  dayName: formatDay(item.dateTime),
                  dayForecast: dayForecast,
                ),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD8F3DC)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 54,
                  child: Text(
                    formatDay(item.dateTime),
                    style: TextStyle(
                      color: Color(0xFF2D6A4F),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Icon(
                  getWeatherIcon(item.description),
                  color: const Color(0xFF52B788),
                  size: 26,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF2D6A4F),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${item.temperature.toStringAsFixed(0)}°C',
                  style: TextStyle(
                    color: Color(0xFF2D6A4F),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Color(0xFF88A63C),
                  size: 14,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _EmptyForecastCard extends StatelessWidget {
  final String text;

  const _EmptyForecastCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD8F3DC)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Color(0xFF2D6A4F),
          fontWeight: FontWeight.w600,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD8F3DC)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF52B788), size: 28),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              color: Color(0xFF2D6A4F),
              fontSize: 13,
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: Color(0xFF2D6A4F),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlantTipCard extends StatelessWidget {
  final String tip;

  const _PlantTipCard({required this.tip});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFD9E3B8),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Icon(
            Icons.eco_outlined,
            color: Color(0xFF2D6A4F),
            size: 34,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(
                color: Color(0xFF2D6A4F),
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final _WeatherAlert alert;

  const _AlertCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE8C7),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFFFA726)),
      ),
      child: Row(
        children: [
          Icon(alert.icon, color: const Color(0xFFB7791F), size: 30),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: TextStyle(
                    color: Color(0xFF8A5A12),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  alert.message,
                  style: TextStyle(
                    color: Color(0xFF8A5A12),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoAlertCard extends StatelessWidget {
  const _NoAlertCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD8F3DC)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            color: Color(0xFF88A63C),
            size: 28,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'No weather alerts right now. Conditions are safe for your seedlings.',
              style: TextStyle(
                color: Color(0xFF2D6A4F),
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarePlanCard extends StatelessWidget {
  const _CarePlanCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD8F3DC)),
      ),
      child: Column(
        children: [
          _CarePlanItem(
            icon: Icons.water_drop_outlined,
            text: 'Check soil moisture before watering.',
          ),
          SizedBox(height: 12),
          _CarePlanItem(
            icon: Icons.wb_sunny_outlined,
            text: 'Keep seedlings in soft indirect sunlight.',
          ),
          SizedBox(height: 12),
          _CarePlanItem(
            icon: Icons.photo_camera_outlined,
            text: 'Take a clear plant photo if you notice spots or color changes.',
          ),
        ],
      ),
    );
  }
}

class _CarePlanItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _CarePlanItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF52B788), size: 22),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Color(0xFF2D6A4F),
              fontSize: 13,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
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
        style: TextStyle(
          color: Color(0xFF1B3A2D),
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _WeatherAlert {
  final IconData icon;
  final String title;
  final String message;

  const _WeatherAlert({
    required this.icon,
    required this.title,
    required this.message,
  });
}
