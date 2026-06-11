import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'dynamic_field.dart';
import 'form_builder_controller.dart';
import 'preview_form_view.dart';
class FormBuilderView extends StatelessWidget {
  final controller = Get.put(FormBuilderController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dynamic Form Builder"),
        actions: [
          IconButton(
            icon: Icon(Icons.visibility),
            onPressed: () => Get.to(() => PreviewFormView()),
          )
        ],
      ),

      body: Obx(() {
        return ReorderableListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: controller.fields.length,
          onReorder: controller.reorderFields,
          itemBuilder: (_, index) {
            final field = controller.fields[index];

            return Card(
              key: ValueKey(field.id),
              elevation: 4,
              margin: EdgeInsets.only(bottom: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// 🔥 HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ReorderableDragStartListener(
                          index: index,
                          child: Icon(Icons.drag_indicator),
                        ),
                        Chip(label: Text(field.type.toUpperCase()))
                      ],
                    ),

                    SizedBox(height: 10),

                    /// ✏️ LABEL EDIT
                    TextFormField(
                      initialValue: field.label,
                      onChanged: (val) =>
                          controller.updateLabel(field.id, val),
                      decoration: InputDecoration(
                        labelText: "Field Label",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    SizedBox(height: 10),

                    /// 🎨 TEXT COLOR
                    Row(
                      children: [
                        Text("Text Color"),
                        Spacer(),
                        GestureDetector(
                          onTap: () => showColorPicker(field),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: field.textColor,
                          ),
                        )
                      ],
                    ),

                    SizedBox(height: 10),

                    /// 🔽 OPTIONS (Dropdown / Radio / Checkbox)
                    if (field.type == "dropdown" ||
                        field.type == "radio" ||
                        field.type == "checkbox")
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Options",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold)),

                          SizedBox(height: 6),

                          ...field.options!.asMap().entries.map((entry) {
                            int i = entry.key;
                            String opt = entry.value;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      initialValue: opt,
                                      onChanged: (val) {
                                        field.options![i] = val;
                                        controller.fields.refresh();
                                      },
                                      decoration: InputDecoration(
                                        hintText: "Option",
                                        border: OutlineInputBorder(
                                          borderRadius:
                                          BorderRadius.circular(8),
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () {
                                      field.options!.removeAt(i);
                                      controller.fields.refresh();
                                    },
                                  )
                                ],
                              ),
                            );
                          }),

                          TextButton.icon(
                            onPressed: () =>
                                controller.addOption(field.id),
                            icon: Icon(Icons.add),
                            label: Text("Add Option"),
                          ),
                        ],
                      ),

                    /// 🎨 BUTTON STYLE
                    if (field.type == "button") ...[
                      SizedBox(height: 10),

                      Row(
                        children: [
                          Text("Button Style"),
                          Spacer(),

                          /// 🎯 SINGLE COLOR
                          GestureDetector(
                            onTap: () => showSingleColorPicker(field),
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: field.buttonColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text("Single",
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ),

                          SizedBox(width: 10),

                          /// 🌈 GRADIENT
                          GestureDetector(
                            onTap: () => showGradientPicker(field),
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    field.buttonColor1,
                                    field.buttonColor2
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text("Gradient",
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ],

                    /// ❌ DELETE
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            controller.removeField(field.id),
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        );
      }),

      floatingActionButton: FloatingActionButton(
        onPressed: showAddDialog,
        child: Icon(Icons.add),
      ),
    );
  }

  /// 🎨 TEXT COLOR PICKER
  void showColorPicker(DynamicField field) {
    Color temp = field.textColor;

    Get.defaultDialog(
      title: "Pick Color",
      content: SingleChildScrollView(
        child: ColorPicker(
          pickerColor: temp,
          onColorChanged: (color) {
            temp = color;
          },
        ),
      ),
      confirm: ElevatedButton(
        onPressed: () {
          controller.updateTextColor(field.id, temp);
          Get.back();
        },
        child: Text("Select"),
      ),
    );
  }

  /// 🎨 SINGLE COLOR BUTTON
  void showSingleColorPicker(DynamicField field) {
    Color temp = field.buttonColor;

    Get.defaultDialog(
      title: "Pick Button Color",
      content: ColorPicker(
        pickerColor: temp,
        onColorChanged: (color) {
          temp = color;
        },
      ),
      confirm: ElevatedButton(
        onPressed: () {
          controller.updateButtonColor(field.id, temp);
          Get.back();
        },
        child: Text("Apply"),
      ),
    );
  }

  /// 🌈 GRADIENT PICKER
  void showGradientPicker(DynamicField field) {
    Color c1 = field.buttonColor1;
    Color c2 = field.buttonColor2;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(16),
        height: Get.height * 0.85, // 🔥 full height control
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [

            /// HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Pick Gradient",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Get.back(),
                )
              ],
            ),

            SizedBox(height: 10),

            /// SCROLL AREA
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [

                    /// COLOR 1
                    Text("Color 1"),
                    SizedBox(height: 10),
                    ColorPicker(
                      pickerColor: c1,
                      onColorChanged: (color) {
                        c1 = color;
                      },
                    ),

                    SizedBox(height: 20),

                    /// COLOR 2
                    Text("Color 2"),
                    SizedBox(height: 10),
                    ColorPicker(
                      pickerColor: c2,
                      onColorChanged: (color) {
                        c2 = color;
                      },
                    ),
                  ],
                ),
              ),
            ),

            /// APPLY BUTTON
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 16), // 🔥 bottom space
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      controller.updateButtonGradient(field.id, c1, c2);
                      Get.back();
                    },
                    child: Text("Apply Gradient"),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
      isScrollControlled: true, // 🔥 IMPORTANT
    );
  }

  /// ➕ ADD FIELD
  void showAddDialog() {
    Get.defaultDialog(
      title: "Add Field",
      content: SingleChildScrollView(
        child: Column(
          children: [
            buildBtn("Text Field", "text"),
            buildBtn("Dropdown", "dropdown"),
            buildBtn("Radio", "radio"),
            buildBtn("Checkbox", "checkbox"),
            buildBtn("Toggle", "toggle"),
            buildBtn("Slider", "slider"),
            buildBtn("Button", "button"),
            buildBtn("Heading (Only Text)", "label"),
          ],
        ),
      ),
    );
  }

  Widget buildBtn(String title, String type) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ElevatedButton(
        onPressed: () {
          controller.addField(type);
          Get.back();
        },
        child: Text(title),
      ),
    );
  }
}