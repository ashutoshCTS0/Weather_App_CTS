import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_cts_app/provider/weather_provider.dart';
import 'package:weather_cts_app/weather_screen.dart';
import 'package:weather_cts_app/provider/location_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()..fetchCity()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(),
      home: WeatherScreen(),
    );
  }
}
