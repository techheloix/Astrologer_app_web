import 'package:astrodev_guru_customer/controllers/IntakeController.dart';
import 'package:astrodev_guru_customer/controllers/callController.dart';
import 'package:astrodev_guru_customer/controllers/onboardController.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:flutter/foundation.dart';
import 'package:astrodev_guru_customer/controllers/kundliController.dart';
import 'package:astrodev_guru_customer/controllers/kundliMatchingController.dart';
import 'package:astrodev_guru_customer/controllers/reportController.dart';
import 'package:astrodev_guru_customer/controllers/search_controller.dart';
import 'package:astrodev_guru_customer/controllers/search_place_controller.dart';
import 'package:astrodev_guru_customer/controllers/userProfileController.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';

class PlaceOfBirthSearchScreen extends StatelessWidget {
  final int? flagId;
  PlaceOfBirthSearchScreen({Key? key, this.flagId}) : super(key: key);

  final userProfileController = Get.find<UserProfileController>();
  final kundliController = Get.find<KundliController>();
  final callIntakeController = Get.find<IntakeController>();
  final reportController = Get.find<ReportController>();
  final kundliMatchingController = Get.find<KundliMatchingController>();
  final callController = Get.find<CallController>();
  final searchController = Get.find<SearchControllerCustom>();
  final onBoardController = Get.find<OnBoardController>();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text('Place of Birth').tr()),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GetBuilder<SearchPlaceController>(
          builder: (searchPlaceController) {
            return Column(
              children: [
                SizedBox(
                  height: 40,
                  child: TextField(
                    onChanged: (value) async {
                      await searchPlaceController.autoCompleteSearch(value);
                    },
                    controller: searchPlaceController.searchController,
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: Icon(
                        Icons.search,
                        color: Get.theme.iconTheme.color,
                      ),
                      border: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                      ),
                      enabledBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                      ),
                      hintText: tr('Search City'),
                      hintStyle: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8.0),
                Expanded(
                  child: ListView.builder(
                    itemCount: searchPlaceController.predictions.length,
                    itemBuilder: (context, index) {
                      final prediction = searchPlaceController.predictions[index];

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Get.theme.primaryColor,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          prediction.description ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        // Subtitle added to show Lat, Long & Timezone details
                        subtitle: prediction.latitude != null
                            ? Text(
                          'Lat: ${prediction.latitude}, Long: ${prediction.longitude}\nTimezone: ${prediction.timezone}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        )
                            : null,
                        onTap: () async {
                          double selectedLat;
                          double selectedLong;

                          // Use default values if pre-set, otherwise fetch using Geocoding
                          if (prediction.latitude != null && prediction.longitude != null) {
                            selectedLat = prediction.latitude!;
                            selectedLong = prediction.longitude!;
                          } else if (kIsWeb) {
                            selectedLat = 40.7128;
                            selectedLong = -74.0060;
                          } else {
                            List<Location> location = await locationFromAddress(
                              prediction.description.toString(),
                            );
                            selectedLat = location[0].latitude;
                            selectedLong = location[0].longitude;
                          }

                          kundliController.lat = selectedLat;
                          kundliController.long = selectedLong;
                          kundliMatchingController.lat = selectedLat;
                          kundliMatchingController.long = selectedLong;

                          await kundliController.getGeoCodingLatLong(
                            latitude: selectedLat,
                            longitude: selectedLong,
                            flagId: flagId,
                            kundliMatchingController: kundliMatchingController,
                          );

                          searchPlaceController.searchController.text =
                          prediction.description!;
                          searchPlaceController.update();

                          kundliController.birthKundliPlaceController.text =
                          prediction.description!;
                          kundliController.editBirthPlaceController.text =
                          prediction.description!;
                          kundliController.update();

                          if (flagId == 1) {
                            kundliMatchingController.cBoysBirthPlace.text =
                            prediction.description!;
                            kundliMatchingController.boyLat = selectedLat;
                            kundliMatchingController.boyLong = selectedLong;
                            kundliMatchingController.update();
                          }
                          if (flagId == 2) {
                            kundliMatchingController.cGirlBirthPlace.text =
                            prediction.description!;
                            kundliMatchingController.girlLat = selectedLat;
                            kundliMatchingController.girlLong = selectedLong;
                            kundliMatchingController.update();
                          }
                          if (flagId == 4) {
                            userProfileController.addressController.text =
                            prediction.description!;
                          }
                          if (flagId == 3) {
                            userProfileController.placeBirthController.text =
                            prediction.description!;
                          }
                          if (flagId == 5) {
                            callIntakeController.lat = selectedLat;
                            callIntakeController.long = selectedLong;
                            callIntakeController.getGeoCodingLatLong(
                              latitude: callIntakeController.lat,
                              longitude: callIntakeController.long,
                            );
                            callIntakeController.placeController.text =
                            prediction.description!;
                          }
                          if (flagId == 6) {
                            callIntakeController.partnerPlaceController.text =
                            prediction.description!;
                          }
                          if (flagId == 7) {
                            reportController.placeController.text =
                            prediction.description!;
                            reportController.update();
                          }
                          if (flagId == 8) {
                            reportController.partnerPlaceController.text =
                            prediction.description!;
                            reportController.update();
                          }
                          if (flagId == 9) {
                            onBoardController.birthPlaceController.text =
                            "${prediction.description}";
                            onBoardController.update();
                          }
                          callIntakeController.update();
                          Get.back();
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}