import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/domain/entities/product.dart';
import 'package:labamuapp/app/domain/usecase/get_product_detail.dart';

part 'product_detail_event.dart';
part 'product_detail_state.dart';

@injectable
class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final GetProductDetail _getProductDetail;
  ProductDetailBloc(this._getProductDetail)
    : super(ProductDetailState.initial()) {
    on<ProductDetailStarted>((event, emit) async {
      // TODO: implement event handler
      emit(state.copyWith(loading: true, error: null));
      final result = await _getProductDetail(event.id);
      result.when(
        success: (data) => emit(state.copyWith(loading: false, product: data)),
        failure: (error) =>
            emit(state.copyWith(loading: false, error: error.message)),
      );
    });
  }
}
