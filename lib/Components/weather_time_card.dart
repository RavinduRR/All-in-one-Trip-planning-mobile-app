// components/weather_time_card.dart
import 'package:allinone/Colors/ThemeProvider.dart';
import 'package:flutter/material.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:allinone/Components/real_time_clock.dart';
import 'package:allinone/Services/weather_service.dart';
import 'package:provider/provider.dart';

class WeatherTimeCard extends StatefulWidget {
  const WeatherTimeCard({super.key});

  @override
  State<WeatherTimeCard> createState() => _WeatherTimeCardState();
}

class _WeatherTimeCardState extends State<WeatherTimeCard> {
  Map<String, dynamic>? _weatherData;
  String _errorMessage = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchWeatherData();
  }

  Future<void> _fetchWeatherData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      final weatherData = await WeatherService.getCurrentWeather();

      setState(() {
        _weatherData = weatherData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _getLocationName() {
    if (_weatherData == null) return 'Loading...';

    final city = _weatherData!['name'];
    final country = _weatherData!['sys']['country'];
    return '$city, $country';
  }

  double _getTemperature() {
    if (_weatherData == null) return 0.0;
    return _weatherData!['main']['temp']?.toDouble() ?? 0.0;
  }

  String _getWeatherCondition() {
    if (_weatherData == null) return 'Clear';

    final weather = _weatherData!['weather'][0];
    return weather['main'] ?? 'Clear';
  }

  String _getWeatherDescription() {
    if (_weatherData == null) return 'Loading...';

    final weather = _weatherData!['weather'][0];
    return weather['description'] ?? 'Clear sky';
  }

  Widget _buildWeatherIcon(String condition) {
    final iconSize = 30.0;

    switch (condition.toLowerCase()) {
      case 'clear':
        return Icon(Icons.wb_sunny, size: iconSize, color: Colors.orange);
      case 'clouds':
        return Icon(Icons.cloud, size: iconSize, color: Colors.grey);
      case 'rain':
      case 'drizzle':
        return Icon(Icons.beach_access, size: iconSize, color: Colors.blue);
      case 'thunderstorm':
        return Icon(Icons.flash_on, size: iconSize, color: Colors.yellow);
      case 'snow':
        return Icon(Icons.ac_unit, size: iconSize, color: Colors.blue);
      case 'mist':
      case 'fog':
      case 'haze':
        return Icon(Icons.blur_on, size: iconSize, color: Colors.grey);
      default:
        return Icon(Icons.wb_sunny, size: iconSize, color: Colors.orange);
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeZone = WeatherService.getTimeZoneOffset();
    final screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 180, maxWidth: screenWidth - 32),
        child: Row(
          children: [
            // Weather Card - Fixed size
            Expanded(child: SizedBox(height: 150, child: _buildWeatherCard())),
            const SizedBox(width: 12),
            // Time Card - Fixed size
            Expanded(
              child: SizedBox(height: 150, child: _buildTimeCard(timeZone)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    if (_isLoading) {
      return _buildLoadingCard('Weather');
    }

    if (_errorMessage.isNotEmpty) {
      return _buildErrorCard('Weather', _errorMessage);
    }

    return Container(
      decoration: BoxDecoration(
        color: themeProvider.useTransparentMode
            ? AppColors.transparent
            : AppColors.solidWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and title
            Row(
              children: [
                Icon(
                  Icons.cloud_circle_outlined,
                  color: AppColors.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Weather',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Main weather content
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Weather icon
                  _buildWeatherIcon(_getWeatherCondition()),
                  const SizedBox(width: 16),

                  // Temperature and details
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_getTemperature().toStringAsFixed(0)}°C',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getWeatherDescription(),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Location
            Text(
              _getLocationName(),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[800],
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeCard(String timeZone) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Container(
      decoration: BoxDecoration(
        // FIXED: Using a solid color instead of gradient to avoid the error
        color: themeProvider.useTransparentMode
            ? AppColors.transparent
            : AppColors.solidWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  color: AppColors.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Local Time',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: RealTimeClock(
                  timeZone: timeZone,
                  textStyle: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard(String title) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Container(
      decoration: BoxDecoration(
        color: themeProvider.useTransparentMode
            ? AppColors.transparent
            : AppColors.solidWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 8),
              Text('Loading weather...'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorCard(String title, String error) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 32),
              const SizedBox(height: 8),
              Text(
                'Weather Error',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                error.length > 50 ? '${error.substring(0, 50)}...' : error,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
