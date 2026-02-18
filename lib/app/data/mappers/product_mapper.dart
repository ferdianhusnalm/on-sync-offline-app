import 'package:labamuapp/app/data/models/product_model.dart';
import 'package:labamuapp/app/domain/entities/product.dart';

class ProductMapper {
  static Product toEntity(ProductModel model) => Product(
    id: model.id ?? 0,
    name: model.name,
    price: model.price,
    description: model.description,
    status: model.status,
    updatedAt: DateTime.parse(model.updatedAt).toUtc(),
    dirty: model.dirty == 1,
  );

  static ProductModel toDto(Product entity) => ProductModel(
    id: entity.id,
    name: entity.name,
    price: entity.price,
    description: entity.description,
    status: entity.status,
    updatedAt: entity.updatedAt.toUtc().toIso8601String(),
    dirty: entity.dirty ? 1 : 0,
  );
}
