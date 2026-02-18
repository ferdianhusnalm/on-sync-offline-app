import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/domain/entities/product.dart';
import 'package:labamuapp/app/domain/repository/product_repository.dart';
import 'package:labamuapp/core/error/result.dart';

@injectable
class GetProductDetail {
  final ProductRepository repo;
  GetProductDetail(this.repo);

  Future<Result<Product>> call(int id) => repo.getProductDetail(id);
}
