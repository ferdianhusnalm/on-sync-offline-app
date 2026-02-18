import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/data/models/product_model.dart';
import 'package:labamuapp/core/config/app_config.dart';
import 'package:labamuapp/core/error/exceptions.dart';

@lazySingleton
class ProductRemoteDatasource {
  final Dio _dio;

  ProductRemoteDatasource(this._dio);

  Future<List<ProductModel>> listProducts({
    required int page,
    required int limit,
  }) async {
    try {
      final path = '${AppConfig.baseUrl}/products';
      final res = await _dio.get(
        path,
        queryParameters: {'_page': page, '_per_page': limit},
      );
      final data = res.data['data'] as List;
      return data.map((data) => ProductModel.fromJson(data)).toList();
    } on DioException catch (e) {
      throw ServerException(
        e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }

  Future<ProductModel> getProductDetail(int id) async {
    try {
      final res = await _dio.get('${AppConfig.baseUrl}/products/$id');
      return ProductModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<ProductModel> createProduct(Map<String, dynamic> payload) async {
    try {
      final res = await _dio.post(
        '${AppConfig.baseUrl}/products',
        data: payload,
      );
      return ProductModel.fromJsonCreated(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    }
  }

  Future<ProductModel> updateProduct(
    int id,
    Map<String, dynamic> payload,
  ) async {
    try {
      final res = await _dio.put(
        '${AppConfig.baseUrl}/products/$id',
        data: payload,
      );
      return ProductModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 409) {
        throw ConflictException('Conflict detected (409).');
      }
      throw ServerException(e.message ?? 'Network error', statusCode: code);
    }
  }
}
