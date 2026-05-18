import 'package:dio/dio.dart';

class AnalyzeService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://10.0.2.2:5000',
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

    List<MultipartFile> photos = [];

    for (String path in photoPaths) {
      photos.add(
        await MultipartFile.fromFile(path)
      );
    }

    FormData formData = FormData.fromMap({
      "category": category,
      "capital": capital,
      "latitude": latitude.toString(),
      "longitude": longitude.toString(),
      "address": address,
      "photos": photos,
    });

    return await _dio.post(
      '/api/analyze/analyze',
      data: formData,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
}