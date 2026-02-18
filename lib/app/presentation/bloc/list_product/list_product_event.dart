part of 'list_product_bloc.dart';

sealed class ListProductEvent extends Equatable {
  const ListProductEvent();

  @override
  List<Object> get props => [];
}

class ListProductStarted extends ListProductEvent {
  const ListProductStarted();
}

class ListProductLoadMore extends ListProductEvent {
  const ListProductLoadMore();
}

class ListProductRefreshed extends ListProductEvent {
  const ListProductRefreshed();
}
