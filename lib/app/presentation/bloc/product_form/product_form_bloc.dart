import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/domain/entities/product.dart';
import 'package:labamuapp/app/domain/usecase/upsert_product_offline.dart';

part 'product_form_event.dart';
part 'product_form_state.dart';

@injectable
class ProductFormBloc extends Bloc<ProductFormEvent, ProductFormState> {
  final UpsertProductOfflineFirst _upsertProductOfflineFirst;
  ProductFormBloc(this._upsertProductOfflineFirst)
    : super(ProductFormState.initial()) {
    on<ProductFormSubmitted>((event, emit) async {
      // TODO: implement event handler
      emit(state.copyWith(saving: true, error: null));

      final result = event.isCreate
          ? await _upsertProductOfflineFirst.create(event.draft)
          : await _upsertProductOfflineFirst.update(event.draft);

      result.when(
        success: (data) => emit(state.copyWith(saving: false, saved: data)),
        failure: (error) =>
            emit(state.copyWith(saving: false, error: error.message)),
      );
    });
  }
}
