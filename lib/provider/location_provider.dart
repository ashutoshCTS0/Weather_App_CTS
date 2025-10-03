  import 'package:flutter/material.dart';
  import 'package:geocoding/geocoding.dart';
  import 'package:geolocator/geolocator.dart';

  class LocationProvider extends ChangeNotifier {
    String _currentCity = "";
    String get getCurrentCity => _currentCity;

    Future<void> fetchCity() async {
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          _currentCity = "Location is disbaled.";
          notifyListeners();
          return;
        }
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            _currentCity = "Location permission denied.";
            notifyListeners();
            return;
          }
        }

        if (permission == LocationPermission.deniedForever) {
          _currentCity = "Location permission permanently denied.";
          notifyListeners();
          return;
        }
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(accuracy: LocationAccuracy.best),
        );
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        Placemark place = placemarks[0];
        _currentCity = place.locality ?? "Unknown city";
        notifyListeners();
      } catch (e) {
        _currentCity = "Error:$e";
        notifyListeners();
      }
    }
    void setCity(String cityName) {
      _currentCity = cityName;
      notifyListeners();
    }
  }
