import 'package:dio/dio.dart';

class AnalyzeService {

  final Dio _dio = Dio(

    BaseOptions(

      // ANDROID EMULATOR
      // baseUrl: 'http://10.0.2.2:5000',

      // CHROME / WEB
      baseUrl: 'http://127.0.0.1:5000',

      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),

      headers: {
        "Accept": "application/json",
      },
    ),
  );

  Future<Response> analyzeLocation({

    required String token,
    required String category,
    required String capital,
    required double latitude,
    required double longitude,
    required String address,
    required List<String> photoPaths,

  }) async {

    try {

      // =========================
      // MULTIPLE IMAGE
      // =========================
      List<MultipartFile> photos = [];

      for (String path in photoPaths) {

        photos.add(

          await MultipartFile.fromFile(
            path,

            filename: path.split('/').last,
          ),
        );
      }

      // =========================
      // FORM DATA
      // =========================
      FormData formData = FormData.fromMap({

        "category": category,

        "capital": capital,

        "latitude": latitude.toString(),

        "longitude": longitude.toString(),

        "address": address,

        // IMPORTANT
        "photos": photos,
      });

      // =========================
      // REQUEST
      // =========================
      final response = await _dio.post(

        // SESUAI BACKEND KAMU
        '/api/analyze/',

        data: formData,

        options: Options(

          contentType: 'multipart/form-data',

          headers: {

            "Authorization": "Bearer $token",
          },
        ),
      );

      return response;

    } on DioException catch (e) {

      print("DIO ERROR:");
      print(e.response?.data);

      rethrow;

    } catch (e) {

      print("ERROR ANALYZE:");
      print(e);

      rethrow;
    }
  }
}