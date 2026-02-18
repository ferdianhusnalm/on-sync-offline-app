// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../app/data/datasources/product_local_data_source.dart' as _i22;
import '../app/data/datasources/product_remote_datasource.dart' as _i646;
import '../app/data/db/app_database.dart' as _i894;
import '../app/data/repository_impl/product_repository_impl.dart' as _i434;
import '../app/domain/repository/product_repository.dart' as _i554;
import '../app/domain/usecase/get_product_detail.dart' as _i266;
import '../app/domain/usecase/list_products.dart' as _i437;
import '../app/domain/usecase/sync_pending_product.dart' as _i281;
import '../app/domain/usecase/upsert_product_offline.dart' as _i203;
import '../app/presentation/bloc/list_product/list_product_bloc.dart' as _i725;
import '../app/presentation/bloc/product_detail/product_detail_bloc.dart'
    as _i376;
import '../app/presentation/bloc/product_form/product_form_bloc.dart' as _i874;
import '../app/presentation/bloc/sync_product/sync_product_bloc.dart' as _i655;
import '../core/network/connectivity_service.dart' as _i332;
import 'di_module.dart' as _i211;

// initializes the registration of main-scope dependencies inside of GetIt
_i174.GetIt init(
  _i174.GetIt getIt, {
  String? environment,
  _i526.EnvironmentFilter? environmentFilter,
}) {
  final gh = _i526.GetItHelper(getIt, environment, environmentFilter);
  final diModule = _$DiModule();
  gh.lazySingleton<_i894.AppDatabase>(() => _i894.AppDatabase());
  gh.lazySingleton<_i361.Dio>(() => diModule.dio());
  gh.lazySingleton<_i895.Connectivity>(() => diModule.connectivity());
  gh.lazySingleton<_i22.ProductLocalDatasource>(
    () => _i22.ProductLocalDatasource(gh<_i894.AppDatabase>()),
  );
  gh.lazySingleton<_i646.ProductRemoteDatasource>(
    () => _i646.ProductRemoteDatasource(gh<_i361.Dio>()),
  );
  gh.lazySingleton<_i332.ConnectivityService>(
    () => _i332.ConnectivityService(gh<_i895.Connectivity>()),
  );
  gh.lazySingleton<_i554.ProductRepository>(
    () => _i434.ProductRepositoryImpl(
      gh<_i646.ProductRemoteDatasource>(),
      gh<_i22.ProductLocalDatasource>(),
      gh<_i332.ConnectivityService>(),
    ),
  );
  gh.factory<_i266.GetProductDetail>(
    () => _i266.GetProductDetail(gh<_i554.ProductRepository>()),
  );
  gh.factory<_i437.ListProducts>(
    () => _i437.ListProducts(gh<_i554.ProductRepository>()),
  );
  gh.factory<_i281.SyncPendingProduct>(
    () => _i281.SyncPendingProduct(gh<_i554.ProductRepository>()),
  );
  gh.factory<_i203.UpsertProductOfflineFirst>(
    () => _i203.UpsertProductOfflineFirst(gh<_i554.ProductRepository>()),
  );
  gh.factory<_i655.SyncProductBloc>(
    () => _i655.SyncProductBloc(gh<_i281.SyncPendingProduct>()),
  );
  gh.factory<_i725.ListProductBloc>(
    () => _i725.ListProductBloc(gh<_i437.ListProducts>()),
  );
  gh.factory<_i376.ProductDetailBloc>(
    () => _i376.ProductDetailBloc(gh<_i266.GetProductDetail>()),
  );
  gh.factory<_i874.ProductFormBloc>(
    () => _i874.ProductFormBloc(gh<_i203.UpsertProductOfflineFirst>()),
  );
  return getIt;
}

class _$DiModule extends _i211.DiModule {}
