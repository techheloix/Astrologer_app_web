import 'package:astrodev_guru_customer/controllers/kundliController.dart';
import 'package:astrodev_guru_customer/model/kundli_model.dart';
import 'package:astrodev_guru_customer/utils/AppColors.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;
import 'package:astrodev_guru_customer/views/placeOfBrithSearchScreen.dart';
import 'package:date_format/date_format.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_holo_date_picker/date_picker.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../widget/commonSmallTextFieldWidget.dart';

// ignore: must_be_immutable
class EditKundliScreen extends StatelessWidget {
  final int id;
  KundliModel? userDetails;
  EditKundliScreen({super.key, required this.id, this.userDetails});

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(
              height: 1,
              thickness: 0.5,
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
            ),
          ),
          title: const Text('Edit Kundli').tr(),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: GetBuilder<KundliController>(
            builder: (kundliController) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 15,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 15),
                        CommonSmallTextFieldWidget(
                          controller: kundliController.editNameController,
                          titleText: "",
                          hintText: "Enter Name",
                          keyboardType: TextInputType.text,
                          preFixIcon: Icons.person_outline,
                          maxLines: 1,
                          onFieldSubmitted: (p0) {},
                          onTap: () {},
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 15),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: isDark ? darkCardColor : Colors.white,
                            border: Border.all(
                                color: isDark
                                    ? Colors.grey.shade800
                                    : Colors.grey),
                            borderRadius: BorderRadius.circular(30.w),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(width: 5),
                              Icon(
                                Icons.transgender,
                                color: isDark ? Colors.white60 : Colors.grey,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: DropdownButton(
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  icon: const SizedBox(),
                                  dropdownColor:
                                      isDark ? darkCardColor : Colors.white,
                                  alignment: Alignment.bottomLeft,
                                  value: kundliController.innitialValue(1, [
                                    'Male',
                                    'Female',
                                    'Other',
                                  ]),
                                  hint: const Text('hint'),
                                  items: [
                                    'Male',
                                    'Female',
                                    'Other',
                                  ].map<DropdownMenuItem<String>>((
                                    String value,
                                  ) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Center(
                                        child: SizedBox(
                                          width: double.infinity,
                                          child: Text(
                                            value,
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black,
                                              fontSize: 14,
                                            ),
                                            textAlign: TextAlign.start,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    kundliController.genderChoose(value!);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        CommonSmallTextFieldWidget(
                          controller: kundliController.editBirthDateController,
                          titleText: "",
                          hintText: "Select Your Birth Date",
                          readOnly: true,
                          maxLines: 1,
                          preFixIcon: Icons.calendar_month,
                          onFieldSubmitted: (p0) {},
                          onTap: () {
                            _selectDate(context, kundliController);
                          },
                        ),
                        CommonSmallTextFieldWidget(
                          controller: kundliController.editBirthTimeController,
                          titleText: "",
                          hintText: "Select Your Birth Time",
                          readOnly: true,
                          maxLines: 1,
                          preFixIcon: Icons.schedule,
                          onFieldSubmitted: (p0) {},
                          onTap: () {
                            _boySelectBirthDateTime(
                              context,
                              kundliController,
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: CommonSmallTextFieldWidget(
                            controller:
                                kundliController.editBirthPlaceController,
                            titleText: "",
                            hintText: "Select Your Birth Place",
                            readOnly: true,
                            maxLines: 1,
                            preFixIcon: Icons.place,
                            onFieldSubmitted: (p0) {},
                            onTap: () {
                              Get.to(() => PlaceOfBirthSearchScreen());
                            },
                          ),
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: TextButton(
                            style: ButtonStyle(
                              padding: WidgetStateProperty.all(
                                const EdgeInsets.all(0),
                              ),
                              backgroundColor: WidgetStateProperty.all(
                                isDark
                                    ? primarylightColor
                                    : Get.theme.primaryColor,
                              ),
                              shape: WidgetStateProperty.all(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30.w),
                                  side: BorderSide(
                                      color: isDark
                                          ? Colors.transparent
                                          : Colors.grey),
                                ),
                              ),
                            ),
                            onPressed: () async {
                              global.showOnlyLoaderDialog(context);
                              await kundliController.updateKundliData(id);
                              global.hideLoader();
                              await kundliController.getKundliList();
                              Get.back();
                            },
                            child: Text(
                              'Update',
                              textAlign: TextAlign.center,
                              style: Get.theme.primaryTextTheme.titleMedium!
                                  .copyWith(
                                      color:
                                          isDark ? Colors.black : Colors.white),
                            ).tr(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future _selectDate(
    BuildContext context,
    KundliController kundliController,
  ) async {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    // ignore: unused_local_variable
    var datePicked = await DatePicker.showSimpleDatePicker(
      context,
      initialDate: DateTime(1994),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      dateFormat: "dd-MM-yyyy",
      itemTextStyle: Get.theme.textTheme.titleMedium!.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        wordSpacing: 2,
        color: isDark ? Colors.white : Colors.black,
      ),
      titleText: tr('Select Birth Date'),
      textColor: isDark ? primarylightColor : Get.theme.primaryColor,
      backgroundColor: isDark ? darkCardColor : Colors.white,
    );
    if (datePicked != null) {
      kundliController.editBirthDateController.text = formatDate(datePicked, [
        dd,
        '-',
        mm,
        '-',
        yyyy,
      ]);
      kundliController.pickedDate = datePicked;
      kundliController.update();
    }
  }

  Future _boySelectBirthDateTime(
    BuildContext context,
    KundliController kundliController,
  ) async {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    TimeOfDay? pickedTime = await showTimePicker(
      initialTime: TimeOfDay.now(),
      context: context,
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            brightness: isDark ? Brightness.dark : Brightness.light,
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: primarylightColor,
                    onPrimary: Colors.black,
                    surface: darkCardColor,
                    onSurface: Colors.white,
                  )
                : ColorScheme.light(
                    primary: Get.theme.primaryColor,
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: Colors.black,
                  ),
            dialogTheme: DialogThemeData(
              backgroundColor: isDark ? const Color(0xFF2D1F18) : Colors.white,
            ),
          ),
          child: child ?? const SizedBox(),
        );
      },
    );
    if (pickedTime != null) {
      print(pickedTime.format(context));
      String formattedTime = pickedTime.hour.toString().padLeft(2, '0') +
          ':' +
          pickedTime.minute.toString().padLeft(2, '0');
      DateTime parsedTime = DateFormat.Hm().parse(formattedTime);
      print("formatted time is $parsedTime");
      print(formattedTime); // Output: 06:35
      kundliController.editBirthTimeController.text = formattedTime;
      kundliController.update();
    }
  }
}
