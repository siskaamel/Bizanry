import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/services/analyze_service.dart';

class BusinessFormController extends GetxController {

  // =========================
  // CATEGORY
  // =========================
  var selectedCategory = 'Kuliner'.obs;

  // =========================
  // MULTIPLE IMAGE
  // =========================
  var selectedImages = <String>[].obs;

  var isLoadingImage = false.obs;
  var isSubmitting = false.obs;

  // =========================
  // MODAL
  // =========================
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
  // PICK IMAGE
  // =========================
  Future<void> pickImage(ImageSource source) async {

    try {

      isLoadingImage.value = true;

      // =========================
      // CAMERA
      // =========================
      if (source == ImageSource.camera) {

        final XFile? image = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );

        if (image != null) {

          if (selectedImages.length >= 3) {

            Get.snackbar(
              "Info",
              "Maksimal 3 foto",
            );

            return;
          }

          selectedImages.add(image.path);
        }
      }

      // =========================
      // GALLERY MULTIPLE
      // =========================
      else {

        final List<XFile> images =
            await _picker.pickMultiImage(
          imageQuality: 80,
        );

        if (images.isNotEmpty) {

          int remaining =
              3 - selectedImages.length;

          if (remaining <= 0) {

            Get.snackbar(
              "Info",
              "Maksimal 3 foto",
            );

            return;
          }

          selectedImages.addAll(
            images
                .take(remaining)
                .map((e) => e.path)
                .toList(),
          );
        }
      }

    } catch (e) {

      Get.snackbar(
        "Error",
        "Gagal mengambil gambar",
      );

      print(e);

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

      // =========================
      // TOKEN LOGIN
      // =========================
      String token =
          Get.arguments['token'];

      final response =
          await _analyzeService.analyzeLocation(

        token: token,

        category: selectedCategory.value,

        capital: modalController.text,

        latitude: latitude,

        longitude: longitude,

        address: address,

        // multiple image
        photoPaths: selectedImages,
      );

      // =========================
      // SUCCESS
      // =========================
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