import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/domain/repository/product_repository.dart';
import 'package:labamuapp/core/error/result.dart';

@injectable
class SyncPendingProduct {
  final ProductRepository repo;
  SyncPendingProduct(this.repo);

  Future<Result<void>> call() => repo.syncPendingProduct();
}
