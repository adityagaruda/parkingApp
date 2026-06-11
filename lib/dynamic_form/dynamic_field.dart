import 'package:flutter/material.dart';


class DynamicField {
  String id;
  String type;
  String label;

  List<String>? options;

  /// UI
  Color textColor;
  Color buttonColor;
  Color buttonColor1;
  Color buttonColor2;
  bool useGradient;

  /// Values
  String? selectedValue; // for radio / dropdown
  List<String> selectedList; // for checkbox (multi select)
  bool boolValue; // toggle
  double sliderValue;

  DynamicField({
    required this.id,
    required this.type,
    required this.label,
    this.options,
    this.textColor = Colors.black,
    this.buttonColor = Colors.blue,
    this.buttonColor1 = Colors.blue,
    this.buttonColor2 = Colors.purple,
    this.useGradient = true,
    this.selectedValue,
    List<String>? selectedList,
    this.boolValue = false,
    this.sliderValue = 50,
  }) : selectedList = selectedList ?? [];
}