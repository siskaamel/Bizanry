import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/services/analyze_service.dart';

class BusinessFormController extends GetxController {

  var selectedCategory = 'Kuliner'.obs;

  // MULTIPLE IMAGE
  var selectedImages = <String>[].obs;

  var isLoadingImage = false.obs;
  var isSubmitting = false.obs;

  late TextEditingController modalController;

  final ImagePicker _picker = ImagePicker();

  final AnalyzeService _analyzeService = AnalyzeService();

  @override
  void onInit() {
    super.onInit();
    modalController = TextEditingController(
      text: "50000000",
    );
  }

  @override
  void onClose() {
    modalController.dispose();
    super.onClose();
  }

  // =========================
  // PICK MULTIPLE IMAGE
  // =========================
  Future<void> pickImage(ImageSource source) async {

    try {

      isLoadingImage.value = true;

      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image != null) {

        // maksimal 3 foto
        if (selectedImages.length >= 3) {

          Get.snackbar(
            "Info",
            "Maksimal 3 foto",
          );

          return;
        }

        selectedImages.add(image.path);
      }

    } catch (e) {

      Get.snackbar(
        "Error",
        "Gagal mengambil gambar",
      );

    } finally {

      isLoadingImage.value = false;
    }
  }

  // =========================
  // REMOVE IMAGE
  // =========================
  void removeImage(int index) {
    selectedImages.removeAt(index);
  }

  // =========================
  // SUBMIT ANALYZE
  // =========================
  Future<void> submitAnalyze({
    required double latitude,
    required double longitude,
    required String address,
  }) async {

    try {

      isSubmitting.value = true;

      // ambil token login
      String token = Get.arguments['token'];

      final response = await _analyzeService.analyzeLocation(
        token: token,
        category: selectedCategory.value,
        capital: modalController.text,
        latitude: latitude,
        longitude: longitude,
        address: address,
        photoPaths: selectedImages,
      );

      if (response.statusCode == 201) {

        Get.snackbar(
          "Berhasil",
          "Analisis berhasil dikirim",
        );

        print(response.data);

      }

    } catch (e) {

      Get.snackbar(
        "Error",
        "Gagal submit analyze",
      );

      print(e);

    } finally {

      isSubmitting.value = false;
    }
  }
}