part of 'sync_product_bloc.dart';

class SyncProductState extends Equatable {
  final bool syncing;
  final String? message;
  final bool conflict;

  const SyncProductState({
    required this.syncing,
    this.message,
    this.conflict = false,
  });

  factory SyncProductState.initial() => const SyncProductState(syncing: false);

  SyncProductState copyWith({bool? syncing, String? message, bool? conflict}) =>
      SyncProductState(
        syncing: syncing ?? this.syncing,
        message: message ?? this.message,
        conflict: conflict ?? this.conflict,
      );

  @override
  List<Object> get props => [syncing, message ?? '', conflict];
}
