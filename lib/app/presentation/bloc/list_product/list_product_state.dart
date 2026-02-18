part of 'list_product_bloc.dart';

class ListProductState extends Equatable {
  final List<Product> items;
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final String? error;
  const ListProductState({
    required this.items,
    required this.loading,
    required this.loadingMore,
    required this.hasMore,
    this.error,
  });

  factory ListProductState.initial() => const ListProductState(
    items: [],
    loading: false,
    loadingMore: false,
    hasMore: true,
    error: null,
  );

  ListProductState copyWith({
    List<Product>? items,
    bool? loading,
    bool? loadingMore,
    bool? hasMore,
    String? error,
  }) => ListProductState(
    items: items ?? this.items,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    hasMore: hasMore ?? this.hasMore,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [items, loading, loadingMore, hasMore, error];
}
