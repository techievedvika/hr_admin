import 'package:get/get.dart';

class RadioGroupController<T> extends GetxController {
  final Rx<T?> selectedValue = Rx<T?>(null);

  void setValue(T value) {
    selectedValue.value = value;
  }

  // Function to clear the selected value
  void clearValue() {
    selectedValue.value = null;
  }
}
