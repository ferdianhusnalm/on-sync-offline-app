import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/domain/entities/product.dart';
import 'package:labamuapp/app/domain/repository/product_repository.dart';
import 'package:labamuapp/core/config/app_config.dart';
import 'package:labamuapp/core/error/result.dart';

@injectable
class ListProducts {
  final ProductRepository repo;
  ListProducts(this.repo);

  Future<Result<List<Product>>> call(int page) =>
      repo.listProducts(page: page, limit: AppConfig.pageSize);
}
