import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/breed_model.dart';
import '../models/cat_model.dart';

class CatRemoteDataSource {
  CatRemoteDataSource()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://api.thecatapi.com/v1',
          headers: {
            'x-api-key': _getApiKey(),
            'Content-Type': 'application/json',
            'Accept-Encoding': 'identity',
            'Connection': 'close',
          },
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      ) {
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: false,
        responseHeader: true,
        responseBody: false,
        error: true,
        logPrint: (object) => debugPrint(object.toString()),
      ),
    );
  }

  final Dio _dio;

  static String _getApiKey() {
    final apiKey = dotenv.env['CAT_API_KEY'];

    debugPrint('CAT_API_KEY loaded: ${apiKey != null && apiKey.isNotEmpty}');
    if (apiKey != null && apiKey.isNotEmpty) {
      debugPrint(
        'CAT_API_KEY prefix: ${apiKey.substring(0, apiKey.length > 8 ? 8 : apiKey.length)}',
      );
    }

    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('CAT_API_KEY не найден в .env');
    }

    return apiKey;
  }

  Future<List<CatModel>> getCatBatch({int limit = 5}) async {
    try {
      debugPrint('REQUEST -> /images/search');
      final response = await _dio.get(
        '/images/search',
        queryParameters: {'has_breeds': 1, 'limit': limit},
      );

      debugPrint('RESPONSE /images/search -> ${response.statusCode}');
      for (final cat in (response.data as List)) {
        debugPrint('CAT IMAGE URL: ${cat['url']}');
      }
      if (response.data is List && response.data.isNotEmpty) {
        return (response.data as List)
            .map((json) => CatModel.fromJson(json))
            .toList();
      } else {
        return [];
      }
    } on DioException catch (e) {
      debugPrint('DIO ERROR /images/search');
      debugPrint('type: ${e.type}');
      debugPrint('message: ${e.message}');
      debugPrint('status: ${e.response?.statusCode}');
      debugPrint('data: ${e.response?.data}');
      rethrow;
    } catch (e) {
      throw Exception('Ошибка загрузки котиков: $e');
    }
  }

  Future<List<BreedModel>> getBreeds() async {
    try {
      debugPrint('REQUEST -> /breeds?limit=10&page=0');
      final response = await _dio.get(
        '/breeds',
        queryParameters: {'limit': 10, 'page': 0},
      );

      debugPrint('RESPONSE /breeds -> ${response.statusCode}');
      for (final item in (response.data as List)) {
        final imageUrl = item['image']?['url'];
        debugPrint('BREED IMAGE URL: $imageUrl');
      }
      if (response.data is List) {
        return (response.data as List)
            .map((json) => BreedModel.fromJson(json))
            .toList();
      } else {
        return [];
      }
    } on DioException catch (e) {
      debugPrint('DIO ERROR /breeds');
      debugPrint('type: ${e.type}');
      debugPrint('message: ${e.message}');
      debugPrint('status: ${e.response?.statusCode}');
      debugPrint('data: ${e.response?.data}');
      rethrow;
    } catch (e) {
      throw Exception('Не удалось загрузить породы: $e');
    }
  }
}
