import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/domain/usecase/sync_pending_product.dart';

part 'sync_product_event.dart';
part 'sync_product_state.dart';

@injectable
class SyncProductBloc extends Bloc<SyncProductEvent, SyncProductState> {
  final SyncPendingProduct _syncPendingProduct;
  SyncProductBloc(this._syncPendingProduct)
    : super(SyncProductState.initial()) {
    on<SyncProductRequested>((event, emit) async {
      emit(
        state.copyWith(
          syncing: true,
          message: 'On syncing...',
          conflict: false,
        ),
      );

      final res = await _syncPendingProduct();

      res.when(
        success: (_) =>
            emit(state.copyWith(syncing: false, message: " Sync completed")),
        failure: (error) {
          final isConflict = error.runtimeType.toString().contains('Conflict');

          emit(
            state.copyWith(
              syncing: false,
              message: error.message,
              conflict: isConflict,
            ),
          );
        },
      );
    });
  }
}
