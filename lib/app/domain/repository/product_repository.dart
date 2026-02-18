import 'package:labamuapp/app/domain/entities/product.dart';
import 'package:labamuapp/core/error/result.dart';

abstract class ProductRepository {
  Future<Result<List<Product>>> listProducts({
    required int page,
    required int limit,
  });
  Future<Result<Product>> getProductDetail(int id);

  Future<Result<Product>> createOrUpdateOfflineFirst({
    required Product draft,
    required bool isCreate,
  });

  /// Sync pending ops when online.
  Future<Result<void>> syncPendingProduct();
}
