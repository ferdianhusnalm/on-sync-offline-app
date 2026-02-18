part of 'sync_product_bloc.dart';

sealed class SyncProductEvent extends Equatable {
  const SyncProductEvent();

  @override
  List<Object> get props => [];
}

class SyncProductRequested extends SyncProductEvent {
  const SyncProductRequested();
}
