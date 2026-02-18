part of 'product_form_bloc.dart';

class ProductFormState extends Equatable {
  final bool saving;
  final Product? saved;
  final String? error;
  const ProductFormState({required this.saving, this.saved, this.error});

  factory ProductFormState.initial() => const ProductFormState(saving: false);

  ProductFormState copyWith({bool? saving, Product? saved, String? error}) =>
      ProductFormState(
        saving: saving ?? this.saving,
        saved: saved,
        error: error,
      );

  @override
  List<Object?> get props => [saving, saved, error];
}
