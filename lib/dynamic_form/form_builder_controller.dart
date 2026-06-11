import 'dart:ui';

import 'package:get/get.dart';

import 'dynamic_field.dart';
import 'package:flutter/material.dart';


class FormBuilderController extends GetxController {
  var fields = <DynamicField>[].obs;

  /// ➕ ADD FIELD
  void addField(String type) {
    fields.add(DynamicField(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      label: type.toUpperCase(),

      /// default options
      options: (type == "dropdown" ||
          type == "radio" ||
          type == "checkbox")
          ? ["Yes", "No"]
          : null,
    ));

    _moveButtonsToBottom();
  }

  /// ❌ REMOVE FIELD
  void removeField(String id) {
    fields.removeWhere((e) => e.id == id);
  }

  /// ✏️ UPDATE LABEL
  void updateLabel(String id, String label) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1) {
      fields[i].label = label;
      fields.refresh();
    }
  }

  /// 🎨 TEXT COLOR (🔥 FIX ADDED)
  void updateTextColor(String id, Color color) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1) {
      fields[i].textColor = color;
      fields.refresh();
    }
  }

  /// ➕ ADD OPTION
  void addOption(String id) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1 && fields[i].options != null) {
      fields[i].options!.add("Option");
      fields.refresh();
    }
  }

  /// ✏️ UPDATE OPTION
  void updateOption(String id, int index, String value) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1 && fields[i].options != null) {
      fields[i].options![index] = value;
      fields.refresh();
    }
  }

  /// ❌ DELETE OPTION
  void removeOption(String id, int index) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1 && fields[i].options != null) {
      fields[i].options!.removeAt(index);
      fields.refresh();
    }
  }

  /// 🔘 RADIO / DROPDOWN VALUE
  void updateSelectedValue(String id, String value) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1) {
      fields[i].selectedValue = value;
      fields.refresh();
    }
  }

  /// ☑️ CHECKBOX VALUE
  void toggleCheckboxValue(String id, String value) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1) {
      if (fields[i].selectedList.contains(value)) {
        fields[i].selectedList.remove(value);
      } else {
        fields[i].selectedList.add(value);
      }
      fields.refresh();
    }
  }

  /// 🔘 TOGGLE SWITCH
  void updateToggle(String id, bool value) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1) {
      fields[i].boolValue = value;
      fields.refresh();
    }
  }

  /// 🎚️ SLIDER
  void updateSlider(String id, double value) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1) {
      fields[i].sliderValue = value;
      fields.refresh();
    }
  }

  /// 🎨 BUTTON SINGLE COLOR
  void updateButtonColor(String id, Color color) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1) {
      fields[i].buttonColor = color;
      fields[i].useGradient = false;
      fields.refresh();
    }
  }

  /// 🌈 BUTTON GRADIENT
  void updateButtonGradient(String id, Color c1, Color c2) {
    final i = fields.indexWhere((e) => e.id == id);
    if (i != -1) {
      fields[i].buttonColor1 = c1;
      fields[i].buttonColor2 = c2;
      fields[i].useGradient = true;
      fields.refresh();
    }
  }

  /// 🔄 REORDER (BUTTON ALWAYS LAST)
  void reorderFields(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex--;

    final item = fields[oldIndex];

    /// ❌ prevent dragging button
    if (item.type == "button") return;

    fields.removeAt(oldIndex);

    int lastNonButton =
    fields.lastIndexWhere((e) => e.type != "button");

    if (newIndex > lastNonButton) {
      newIndex = lastNonButton + 1;
    }

    fields.insert(newIndex, item);

    _moveButtonsToBottom();
  }

  /// 🔥 KEEP BUTTON LAST
  void _moveButtonsToBottom() {
    final buttons = fields.where((e) => e.type == "button").toList();
    final others = fields.where((e) => e.type != "button").toList();
    fields.value = [...others, ...buttons];
  }
}