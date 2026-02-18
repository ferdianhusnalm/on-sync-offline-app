part of 'product_form_bloc.dart';

sealed class ProductFormEvent extends Equatable {
  const ProductFormEvent();

  @override
  List<Object> get props => [];
}

class ProductFormSubmitted extends ProductFormEvent {
  final Product draft;
  final bool isCreate;

  const ProductFormSubmitted({required this.draft, required this.isCreate});

  @override
  List<Object> get props => [draft, isCreate];
}
