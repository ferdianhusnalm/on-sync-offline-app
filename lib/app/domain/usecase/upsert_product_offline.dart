import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/domain/entities/product.dart';
import 'package:labamuapp/app/domain/repository/product_repository.dart';
import 'package:labamuapp/core/error/result.dart';

@injectable
class UpsertProductOfflineFirst {
  final ProductRepository repo;
  UpsertProductOfflineFirst(this.repo);

  Future<Result<Product>> create(Product draft) =>
      repo.createOrUpdateOfflineFirst(draft: draft, isCreate: true);

  Future<Result<Product>> update(Product draft) =>
      repo.createOrUpdateOfflineFirst(draft: draft, isCreate: false);
}
