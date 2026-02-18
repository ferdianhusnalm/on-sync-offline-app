import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/domain/entities/product.dart';
import 'package:labamuapp/app/domain/usecase/list_products.dart';

part 'list_product_event.dart';
part 'list_product_state.dart';

@injectable
class ListProductBloc extends Bloc<ListProductEvent, ListProductState> {
  final ListProducts _listProducts;
  int _page = 1;
  ListProductBloc(this._listProducts) : super(ListProductState.initial()) {
    on<ListProductStarted>((event, emit) async {
      // TODO: implement event handler
      _page = 1;
      emit(
        state.copyWith(loading: true, error: null, items: [], hasMore: true),
      );

      final result = await _listProducts(_page);
      result.when(
        success: (data) {
          emit(
            state.copyWith(
              loading: false,
              items: data,
              hasMore: data.isNotEmpty,
            ),
          );
        },
        failure: (error) {
          emit(state.copyWith(loading: false, error: error.message.toString()));
        },
      );

      on<ListProductRefreshed>((event, emit) async {
        _page = 1;
        emit(
          state.copyWith(loading: true, error: null, items: [], hasMore: true),
        );
        final result = await _listProducts(_page);
        result.when(
          success: (data) {
            emit(
              state.copyWith(
                loading: false,
                items: data,
                hasMore: data.isNotEmpty,
              ),
            );
          },
          failure: (error) {
            emit(
              state.copyWith(loading: false, error: error.message.toString()),
            );
          },
        );
      });

      on<ListProductLoadMore>((event, emit) async {
        if (!state.hasMore || state.loadingMore || state.loading) return;

        emit(state.copyWith(loadingMore: true, error: null));

        final nextPage = _page + 1;
        final result = await _listProducts(nextPage);
        result.when(
          success: (data) {
            _page = nextPage;
            emit(
              state.copyWith(
                loadingMore: false,
                items: [...state.items, ...data],
                hasMore: data.isNotEmpty,
              ),
            );
          },
          failure: (error) {
            emit(
              state.copyWith(
                loadingMore: false,
                error: error.message.toString(),
              ),
            );
          },
        );
      });
    });
  }
}
