// ignore_for_file: must_be_immutable, deprecated_member_use

import 'package:astrodev_guru_customer/controllers/bottomNavigationController.dart';

import 'package:astrodev_guru_customer/utils/date_converter.dart';
import 'package:astrodev_guru_customer/utils/images.dart';
import 'package:astrodev_guru_customer/views/customer_support/customerSupportChatScreen.dart';
import 'package:astrodev_guru_customer/views/placeOfBrithSearchScreen.dart';
import 'package:astrodev_guru_customer/widget/customBottomButton.dart';
import 'package:astrodev_guru_customer/widget/drodownWidget.dart';
import 'package:astrodev_guru_customer/widget/textFieldLabelWidget.dart';
import 'package:astrodev_guru_customer/widget/textFieldWidget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_holo_date_picker/date_picker.dart';
import 'package:get/get.dart';
import 'package:astrodev_guru_customer/utils/global.dart' as global;

import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../controllers/astrologer_assistant_controller.dart';
import '../controllers/customer_support_controller.dart';
import '../controllers/reportController.dart';
import '../utils/AppColors.dart';

class ReportInTakeForm extends StatelessWidget {
  final reportType;
  final String astrologerName;
  final int astrologerId;
  final int reportId;
  ReportInTakeForm({
    Key? key,
    this.reportType,
    required this.astrologerId,
    required this.astrologerName,
    required this.reportId,
  }) : super(key: key);
  ReportController reportController = Get.find<ReportController>();
  BottomNavigationController bottomNavigationController =
      Get.find<BottomNavigationController>();

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text('Report intake Form').tr(),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(
              height: 1,
              thickness: 0.5,
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: GetBuilder<ReportController>(builder: (c) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 15),
                  Text('Report Type:',
                      style: Get.textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      )).tr(),
                  SizedBox(height: 15),
                  Text(
                    '$reportType',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ).tr(),
                  SizedBox(height: 15),
                  TextFieldWidget(
                    controller: reportController.fristNameController,
                    inputFormatter: [
                      FilteringTextInputFormatter.allow(RegExp("[a-zA-Z ]"))
                    ],
                    labelText: 'First Name',
                    focusNode: reportController.firstNamefocus,
                  ),
                  TextFieldWidget(
                    controller: reportController.lastNameController,
                    labelText: 'Last name',
                    focusNode: reportController.lastNamefocus,
                    inputFormatter: [
                      FilteringTextInputFormatter.allow(RegExp("[a-zA-Z ]"))
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SizedBox(
                      child: Theme(
                        data: ThemeData(
                          brightness:
                              isDark ? Brightness.dark : Brightness.light,
                          dialogTheme: DialogThemeData(
                            contentTextStyle: Get.theme.textTheme.bodyMedium!
                                .copyWith(
                                    color:
                                        isDark ? Colors.white : Colors.black),
                            backgroundColor:
                                isDark ? Colors.grey[800] : Colors.white,
                            surfaceTintColor:
                                isDark ? Colors.grey[800] : Colors.white,
                          ),
                        ),
                        child: InternationalPhoneNumberInput(
                          maxLength: 10,
                          textFieldController: reportController.phoneController,
                          textStyle: TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                          ),
                          inputDecoration: InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 5.w, vertical: 3.w),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: isDark
                                          ? Colors.grey.shade800
                                          : Colors.grey.shade300)),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: isDark
                                          ? primarylightColor
                                          : Get.theme.primaryColor)),
                              hintText: 'Phone number',
                              hintStyle:
                                  Get.theme.textTheme.bodyMedium!.copyWith(
                                color: Colors.grey,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              )),
                          onInputValidated: (bool value) {
                            // log('$value');
                          },
                          selectorConfig: const SelectorConfig(
                            leadingPadding: 2,
                            selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                          ),
                          ignoreBlank: false,
                          autoValidateMode: AutovalidateMode.disabled,
                          selectorTextStyle: TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                          ),
                          searchBoxDecoration: InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 7.w, vertical: 3.w),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(2.w)),
                                borderSide: BorderSide(
                                    color: isDark
                                        ? Colors.grey.shade800
                                        : Colors.grey.shade300),
                              ),
                              hintText: "Search",
                              hintStyle:
                                  Get.theme.textTheme.bodyMedium!.copyWith(
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              )),
                          initialValue: PhoneNumber(isoCode: 'IN'),
                          formatInput: false,
                          keyboardType: const TextInputType.numberWithOptions(
                              signed: true, decimal: false),
                          inputBorder: InputBorder.none,
                          onSaved: (PhoneNumber number) {
                            reportController.updateCountryCode(number.dialCode);
                          },
                          onFieldSubmitted: (value) {
                            FocusScope.of(context).unfocus();
                          },
                          onInputChanged: (PhoneNumber number) {},
                          onSubmit: () {
                            FocusScope.of(context).unfocus();
                          },
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        TextFieldLabelWidget(label: 'Gender'),
                        SizedBox(width: 15),
                        Flexible(
                          flex: 1,
                          child: Row(
                            children: [
                              Radio(
                                value: "male",
                                groupValue: reportController.gender,
                                activeColor: isDark
                                    ? primarylightColor
                                    : Get.theme.primaryColor,
                                onChanged: (value) {
                                  reportController.updateGeneder(value);
                                },
                              ),
                              Text("Male"),
                            ],
                          ),
                        ),
                        Flexible(
                          flex: 1,
                          child: Row(
                            children: [
                              Radio(
                                value: "female",
                                groupValue: reportController.gender,
                                activeColor: isDark
                                    ? primarylightColor
                                    : Get.theme.primaryColor,
                                onChanged: (value) {
                                  reportController.updateGeneder(value);
                                },
                              ),
                              Text("Female"),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      reportController.firstNamefocus.unfocus();
                      reportController.lastNamefocus.unfocus();
                      reportController.phonefocus.unfocus();
                      var datePicked = await DatePicker.showSimpleDatePicker(
                        context,
                        initialDate: DateTime(1994),
                        firstDate: DateTime(1920),
                        lastDate: DateTime.now(),
                        dateFormat: "dd-MM-yyyy",
                        itemTextStyle:
                            Get.theme.textTheme.titleMedium!.copyWith(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0,
                        ),
                        titleText: 'Select Birth Date',
                        textColor:
                            isDark ? primarylightColor : Get.theme.primaryColor,
                        backgroundColor: isDark ? darkCardColor : Colors.white,
                      );
                      if (datePicked != null) {
                        reportController.dobController.text =
                            DateConverter.isoStringToLocalDateOnly(
                                datePicked.toIso8601String());
                        reportController.selctedDate = datePicked;
                        reportController.update();
                      } else {}
                    },
                    child: IgnorePointer(
                      child: TextFieldWidget(
                        controller: reportController.dobController,
                        labelText: 'Date of Birth',
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      reportController.firstNamefocus.unfocus();
                      reportController.lastNamefocus.unfocus();
                      reportController.phonefocus.unfocus();
                      final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(hour: 12, minute: 30),
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData(
                                brightness:
                                    isDark ? Brightness.dark : Brightness.light,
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
                                  backgroundColor: isDark
                                      ? const Color(0xFF2D1F18)
                                      : Colors.white,
                                ),
                              ),
                              child: child ?? SizedBox(),
                            );
                          });
                      String formatTimeOfDay(TimeOfDay tod) {
                        final now = new DateTime.now();
                        final dt = DateTime(
                            now.year, now.month, now.day, tod.hour, tod.minute);
                        final format = DateFormat.jm(); //"6:00 AM"
                        return format.format(dt);
                      }

                      if (time != null) {
                        reportController.birthTimeController.text =
                            formatTimeOfDay(time);
                      } else {
                        reportController.birthTimeController.text =
                            formatTimeOfDay(TimeOfDay(hour: 12, minute: 30));
                      }
                    },
                    child: IgnorePointer(
                      child: TextFieldWidget(
                        controller: reportController.birthTimeController,
                        labelText: 'Time of Birth',
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  InkWell(
                    onTap: () {
                      reportController.firstNamefocus.unfocus();
                      reportController.lastNamefocus.unfocus();
                      reportController.phonefocus.unfocus();
                      Get.to(() => PlaceOfBirthSearchScreen(
                            flagId: 7,
                          ));
                    },
                    child: IgnorePointer(
                      child: TextFieldWidget(
                        controller: reportController.placeController,
                        labelText: tr('Place of Birth'),
                      ),
                    ),
                  ),
                  TextFieldLabelWidget(
                    label: 'Marital Status',
                  ),
                  DropDownWidget(
                    item: [
                      'single',
                      'Married',
                      'Divorced',
                      'Separated',
                      'Widowed'
                    ],
                    hint: 'Select Marital Status',
                    callId: 1,
                  ),
                  TextFieldWidget(
                    controller: reportController.ocucupationController,
                    labelText: 'Occupation',
                    focusNode: reportController.occupationfocus,
                    inputFormatter: [
                      FilteringTextInputFormatter.allow(RegExp("[a-zA-Z ]"))
                    ],
                  ),
                  TextFieldLabelWidget(
                    label: 'I want answer in',
                  ),
                  DropDownWidget(
                    item: [
                      'English',
                      'Hindi',
                      'Gujarati',
                      'Marathi',
                      'Bengali',
                      'Kannada',
                      'Malayalam',
                      'Tamil',
                      'Telugu'
                    ],
                    hint: 'Select Answer Language',
                    callId: 2,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Checkbox(
                          value: reportController.isEnterPartnerDetails,
                          activeColor: Get.theme.primaryColor,
                          onChanged: (bool? value) {
                            reportController.occupationfocus.unfocus();
                            reportController.partnerDetails(value!);
                          }),
                      Text("Enter Partner's Details",
                              style: Get.textTheme.titleMedium!.copyWith(
                                  fontSize: 12,
                                  decoration: TextDecoration.underline))
                          .tr()
                    ],
                  ),
                  if (reportController.isEnterPartnerDetails)
                    TextFieldWidget(
                      controller: reportController.partnerNameController,
                      labelText: "Partner's Name",
                      focusNode: reportController.partnerNamefocus,
                      inputFormatter: [
                        FilteringTextInputFormatter.allow(RegExp("[a-zA-Z ]"))
                      ],
                    ),
                  if (reportController.isEnterPartnerDetails)
                    InkWell(
                      onTap: () async {
                        reportController.partnerNamefocus.unfocus();
                        var datePicked = await DatePicker.showSimpleDatePicker(
                          context,
                          initialDate: DateTime(1994),
                          firstDate: DateTime(1920),
                          lastDate: DateTime.now(),
                          dateFormat: "dd-MM-yyyy",
                          itemTextStyle:
                              Get.theme.textTheme.titleMedium!.copyWith(
                            color: isDark ? Colors.white : Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                          ),
                          titleText: "Partner's Date of Birth",
                          textColor: isDark
                              ? primarylightColor
                              : Get.theme.primaryColor,
                          backgroundColor:
                              isDark ? darkCardColor : Colors.white,
                        );
                        if (datePicked != null) {
                          reportController.partnerDobController.text =
                              DateConverter.isoStringToLocalDateOnly(
                                  datePicked.toIso8601String());
                          reportController.selctedPartnerDate = datePicked;
                          reportController.update();
                        }
                      },
                      child: IgnorePointer(
                        child: TextFieldWidget(
                          controller: reportController.partnerDobController,
                          labelText: "Partner's Date of Birth",
                        ),
                      ),
                    ),
                  if (reportController.isEnterPartnerDetails)
                    InkWell(
                      onTap: () async {
                        reportController.partnerNamefocus.unfocus();
                        final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(hour: 12, minute: 30),
                            builder: (context, child) {
                              return Theme(
                                data: ThemeData(
                                  brightness: isDark
                                      ? Brightness.dark
                                      : Brightness.light,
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
                                    backgroundColor: isDark
                                        ? const Color(0xFF2D1F18)
                                        : Colors.white,
                                  ),
                                ),
                                child: child ?? const SizedBox(),
                              );
                            });
                        String formatTimeOfDay(TimeOfDay tod) {
                          final now = new DateTime.now();
                          final dt = DateTime(now.year, now.month, now.day,
                              tod.hour, tod.minute);
                          final format = DateFormat.jm(); //"6:00 AM"
                          return format.format(dt);
                        }

                        if (time != null) {
                          reportController.partnerBirthController.text =
                              formatTimeOfDay(time);
                        }
                      },
                      child: IgnorePointer(
                        child: TextFieldWidget(
                          controller: reportController.partnerBirthController,
                          labelText: "Partner's Time of Birth",
                        ),
                      ),
                    ),
                  if (reportController.isEnterPartnerDetails)
                    InkWell(
                      onTap: () {
                        reportController.partnerNamefocus.unfocus();
                        Get.to(() => PlaceOfBirthSearchScreen(
                              flagId: 8,
                            ));
                      },
                      child: IgnorePointer(
                        child: TextFieldWidget(
                          controller: reportController.partnerPlaceController,
                          labelText: "Partner's Place of Birth",
                        ),
                      ),
                    ),
                  TextFieldLabelWidget(
                    label: 'Any Comments*',
                  ),
                  TextField(
                    controller: reportController.commentController,
                    keyboardType: TextInputType.multiline,
                    minLines: 8,
                    maxLines: 8,
                    decoration: InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                        borderRadius: BorderRadius.all(Radius.circular(5.0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                        borderRadius: BorderRadius.all(Radius.circular(5.0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                        borderRadius: BorderRadius.all(Radius.circular(5.0)),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 15,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: Text(
                        '1/400',
                        style: Get.textTheme.titleMedium!.copyWith(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 60,
                  ),
                ],
              );
            }),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: isDark ? scaffoldDarkColor : whiteColor,
            border: Border(
              top: BorderSide(
                  width: 0.5,
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: GetBuilder<ReportController>(builder: (reportController) {
            return CustomBottomButton(
              isDark: isDark,
              onTap: () async {
                bool isvalid = reportController.isValidData();
                print(isvalid);
                if (!isvalid) {
                  global.showToast(
                    message: reportController.errorText,
                    textColor: global.textColor,
                    bgColor: global.toastBackGoundColor,
                  );
                } else {
                  Get.dialog(
                    AlertDialog(
                      backgroundColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      titlePadding: const EdgeInsets.all(8),
                      title: Column(
                        children: [
                          Text(
                            "Are you sure you want to get report?",
                            style: Get.textTheme.titleMedium!
                                .copyWith(fontWeight: FontWeight.bold),
                          ).tr(),
                          const Divider()
                        ],
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Date of Birth',
                                  style: Get.textTheme.bodySmall!
                                      .copyWith(fontWeight: FontWeight.bold))
                              .tr(),
                          Text(
                            reportController.dobController.text,
                            style: TextStyle(fontSize: 12),
                          ),
                          Text('Time of Birth',
                                  style: Get.textTheme.bodySmall!
                                      .copyWith(fontWeight: FontWeight.bold))
                              .tr(),
                          Text(
                            reportController.birthTimeController.text,
                            style: TextStyle(fontSize: 12),
                          ),
                          Text('Place of Birth',
                                  style: Get.textTheme.bodySmall!
                                      .copyWith(fontWeight: FontWeight.bold))
                              .tr(),
                          Text(
                            reportController.placeController.text,
                            style: TextStyle(fontSize: 12),
                          ).tr(),
                          Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Get.back();
                                  },
                                  child: Text('Cancel',
                                          style: TextStyle(color: Colors.white))
                                      .tr(),
                                  style: ButtonStyle(
                                    maximumSize:
                                        WidgetStateProperty.all(Size(80, 40)),
                                    backgroundColor: WidgetStateProperty.all(
                                        Get.theme.primaryColor),
                                    foregroundColor:
                                        WidgetStateProperty.all(Colors.black),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                flex: 4,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    global.showOnlyLoaderDialog(context);
                                    await reportController.addGetReportFormData(
                                        astrologerId, reportId);
                                  },
                                  child: Text(
                                    'Confirm',
                                    style: TextStyle(color: Colors.white),
                                  ).tr(),
                                  style: ButtonStyle(
                                    maximumSize:
                                        WidgetStateProperty.all(Size(80, 40)),
                                    backgroundColor: WidgetStateProperty.all(
                                        Get.theme.primaryColor),
                                    foregroundColor:
                                        WidgetStateProperty.all(Colors.black),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }
              },
              title: 'Ask $astrologerName',
            );
          }),
        ),
      ),
    );
  }
}
