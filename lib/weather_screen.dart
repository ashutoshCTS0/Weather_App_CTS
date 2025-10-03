import 'dart:ui';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_cts_app/provider/weather_provider.dart';
import 'package:weather_cts_app/search_screen.dart';
import 'package:weather_cts_app/widget/additional_info.dart';
import 'package:weather_cts_app/widget/card_widget.dart';
import 'package:weather_cts_app/provider/location_provider.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);
    final weatherProvider =
        Provider.of<WeatherProvider>(context, listen: false);

    await locationProvider.fetchCity();

    if (locationProvider.getCurrentCity.isNotEmpty &&
        !locationProvider.getCurrentCity.contains("Error") &&
        locationProvider.getCurrentCity != "Unknown city") {
      await weatherProvider.fetchWeather(locationProvider.getCurrentCity);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationProvider = Provider.of<LocationProvider>(context);
    final weatherProvider = Provider.of<WeatherProvider>(context);

    String _formatDate(String dateTxt) {
      final dateTime = DateTime.parse(dateTxt);
      return DateFormat('MMM d, h:mm a').format(dateTime);
    }

    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text('Weather App')),
        actions: [
          IconButton(onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context)=> SearchScreen()));
          },
          icon:Icon(Icons.search))
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const SizedBox(height: 16),
                 Consumer<WeatherProvider>(        
                    builder: (context,weatherProvider, child) {
                      if (weatherProvider.isLoading) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }
                      if (weatherProvider.error!=null) {
                        return const Center(
                            child: Text('No weather data yet.'));
                      }
                      if (weatherProvider.weatherData==null) {
                        return Center(child: CircularProgressIndicator());
                      }

                      final data = weatherProvider.weatherData!;
                      final weatherData = data['list'][0];

                      final currentTemp =
                          (weatherData['main']['temp'])
                              .toStringAsFixed(2);
                      final currentSky =
                          weatherData['weather'][0]['main'];
                      final currentPressure =
                          weatherData['main']['pressure'];
                      final currentHumidity =
                          weatherData['main']['humidity'];
                      final currentWindSpeed =
                          weatherData['wind']['speed'];
                      final chanceOfRain =
                          data['list'][0]['pop'] * 100;
                      final feelsTemp =
                          (weatherData['main']['feels_like'] - 273.15)
                              .toStringAsFixed(2);

                      return Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                child: Card(
                                  elevation: 10,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(16),
                                  ),
                                  child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(16),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                        sigmaX: 10,
                                        sigmaY: 10,
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(2),
                                        child: Column(
                                          children: [
                                            Center(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(4.0),
                                                child: Text(
                                                  '$currentTemp° C',
                                                  style: const TextStyle(
                                                    fontSize: 32,
                                                    fontWeight:
                                                        FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            Icon(
                                              currentSky == 'Clouds' ||
                                                      currentSky == 'Rain'
                                                  ? Icons.cloud
                                                  : Icons.wb_sunny,
                                              size: 64,
                                            ),
                                            Text(
                                              '$currentSky',
                                              style: const TextStyle(
                                                  fontSize: 32),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Weather Forecast',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 25,
                                ),
                              ),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: List.generate(
                                      data['list'].length, (index) {
                                    final forecast = data['list'][index];
                                    final forecastTime = _formatDate(
                                        forecast['dt_txt']);
                                    final forecastTemp =
                                        (forecast['main']['temp'])
                                            .toStringAsFixed(2);
                                    final forecastIcon =
                                        forecast['weather'][0]['main'] ==
                                                    'Clouds' ||
                                                forecast['weather'][0]
                                                        ['main'] ==
                                                    'Rain'
                                            ? Icons.cloud
                                            : Icons.wb_sunny;

                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: SizedBox(
                                        width: 120,
                                        child: CardWidget(
                                          label: forecastTime,
                                          icon: forecastIcon,
                                          value: forecastTemp,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'Additional Information',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 22,
                                ),
                              ),
                              const SizedBox(height: 18),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    SizedBox(
                                      width: screenWidth * 0.25,
                                      child: AdditionalInfo(
                                        icon: Icons.water_drop,
                                        label: 'Humidity',
                                        value: '$currentHumidity',
                                      ),
                                    ),
                                    SizedBox(
                                      width: screenWidth * 0.25,
                                      child: AdditionalInfo(
                                        icon: Icons.beach_access,
                                        label: 'Pressure',
                                        value: '$currentPressure',
                                      ),
                                    ),
                                    SizedBox(
                                      width: screenWidth * 0.3,
                                      child: AdditionalInfo(
                                        icon: Icons.air,
                                        label: 'Wind Speed',
                                        value: '$currentWindSpeed',
                                      ),
                                    ),
                                    SizedBox(
                                      width: screenWidth * 0.4,
                                      child: AdditionalInfo(
                                        icon: Icons.water_sharp,
                                        label: 'Chances of Rain ',
                                        value: chanceOfRain.toString(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
