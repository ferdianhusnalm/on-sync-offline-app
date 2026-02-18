part of 'product_detail_bloc.dart';

sealed class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object> get props => [];
}

class ProductDetailStarted extends ProductDetailEvent {
  final int id;
  const ProductDetailStarted(this.id);

  @override
  List<Object> get props => [id];
}
