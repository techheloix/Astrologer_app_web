import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';

// Model extended to store static coordinates and timezone details
class AutocompletePrediction {
  final String? description;
  final String? placeId;
  final String? primaryText;
  final double? latitude;
  final double? longitude;
  final String? timezone;

  AutocompletePrediction({
    this.description,
    this.placeId,
    this.primaryText,
    this.latitude,
    this.longitude,
    this.timezone,
  });
}

class SearchPlaceController extends GetxController {
  double? latitude;
  double? longitude;
  List<AutocompletePrediction> predictions = [];
  final searchController = TextEditingController();
  FlutterGooglePlacesSdk? _places;

  // Static list for default locations
  final List<AutocompletePrediction> defaultLocations = [
    AutocompletePrediction(
      description: 'Delhi, India',
      primaryText: 'Delhi',
      latitude: 28.6139,
      longitude: 77.2090,
      timezone: 'Asia/Kolkata (UTC+05:30)',
    ),
    AutocompletePrediction(
      description: 'Mumbai, Maharashtra, India',
      primaryText: 'Mumbai',
      latitude: 19.0760,
      longitude: 72.8777,
      timezone: 'Asia/Kolkata (UTC+05:30)',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    _initPlaces();
    // Set default locations on launch
    predictions = List.from(defaultLocations);
  }

  void _initPlaces() {
    try {
      final apiKey = Platform.isAndroid
          ? global.getSystemFlagValueForLogin(
          global.systemFlagNameList.googleMapApiKeyAndriod)
          : global.getSystemFlagValueForLogin(
          global.systemFlagNameList.googleMapApiKeyIOS);

      _places = FlutterGooglePlacesSdk(apiKey);
    } catch (e) {
      log("Error initializing Places SDK: $e");
    }
  }

  Future<void> autoCompleteSearch(String? value) async {
    if (value != null && value.trim().isNotEmpty) {
      try {
        if (_places == null) _initPlaces();
        final response = await _places!.findAutocompletePredictions(value);
        predictions = response.predictions
            .map((p) => AutocompletePrediction(
          description: p.fullText,
          placeId: p.placeId,
          primaryText: p.primaryText,
        ))
            .toList();

        log('Fetched ${predictions.length} predictions');
        update();
      } catch (e) {
        log('Error fetching places: $e');
        predictions = [];
        update();
      }
    } else {
      // Revert back to default locations when search field is cleared
      predictions = List.from(defaultLocations);
      update();
    }
  }
}