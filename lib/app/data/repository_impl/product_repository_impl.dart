import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/data/datasources/product_local_data_source.dart';
import 'package:labamuapp/app/data/datasources/product_remote_datasource.dart';
import 'package:labamuapp/app/data/mappers/product_mapper.dart';
import 'package:labamuapp/app/data/models/product_model.dart';
import 'package:labamuapp/app/domain/entities/product.dart';
import 'package:labamuapp/app/domain/repository/product_repository.dart';
import 'package:labamuapp/core/error/exceptions.dart';
import 'package:labamuapp/core/error/failures.dart';
import 'package:labamuapp/core/error/result.dart';
import 'package:labamuapp/core/network/connectivity_service.dart';

@LazySingleton(as: ProductRepository)
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDatasource _remote;
  final ProductLocalDatasource _local;
  final ConnectivityService _connectivity;

  ProductRepositoryImpl(this._remote, this._local, this._connectivity);

  @override
  Future<Result<List<Product>>> listProducts({
    required int page,
    required int limit,
  }) async {
    final online = await _connectivity.isOnline;

    // Always return local quickly when offline
    if (!online) {
      try {
        final localList = await _local.getProductsPage(
          page: page,
          limit: limit,
        );
        return Success(localList.map(ProductMapper.toEntity).toList());
      } catch (e) {
        return FailureResult(CacheFailure(e.toString()));
      }
    }

    // Online: fetch remote and cache, fallback to local on error
    try {
      final remoteList = await _remote.listProducts(page: page, limit: limit);
      await _local.upsertProducts(
        remoteList.map((e) => e.copyWith(dirty: e.dirty)).toList(),
      );
      return Success(remoteList.map(ProductMapper.toEntity).toList());
    } on ServerException catch (e) {
      try {
        final localList = await _local.getProductsPage(
          page: page,
          limit: limit,
        );
        return Success(localList.map(ProductMapper.toEntity).toList());
      } catch (_) {
        return FailureResult(ServerFailure(e.message));
      }
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Product>> getProductDetail(int id) async {
    final online = await _connectivity.isOnline;

    if (!online) {
      try {
        final local = await _local.getProductById(id);
        if (local == null) {
          return FailureResult(
            CacheFailure('Product not found in local cache.'),
          );
        }
        return Success(ProductMapper.toEntity(local));
      } catch (e) {
        return FailureResult(CacheFailure(e.toString()));
      }
    }

    try {
      final remote = await _remote.getProductDetail(id);
      await _local.upsertSingle(remote.copyWith(dirty: 0));
      return Success(ProductMapper.toEntity(remote));
    } on ServerException catch (e) {
      // fallback local
      try {
        final local = await _local.getProductById(id);
        if (local == null) return FailureResult(ServerFailure(e.message));
        return Success(ProductMapper.toEntity(local));
      } catch (_) {
        return FailureResult(ServerFailure(e.message));
      }
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Product>> createOrUpdateOfflineFirst({
    required Product draft,
    required bool isCreate,
  }) async {
    try {
      if (isCreate) {
        final newId = await _local.getNextLocalTempId();
        final now = DateTime.now().toUtc();

        final localDto = ProductModel(
          id: newId,
          name: draft.name,
          price: draft.price,
          description: draft.description,
          status: draft.status,
          updatedAt: now.toIso8601String(),
          dirty: 1,
        );

        await _local.upsertSingle(localDto);

        await _local.addPendingOp(
          type: 'create',
          productId: newId,
          payload: localDto.toJson()..remove('id'), // server assigns id
        );

        return Success(ProductMapper.toEntity(localDto));
      } else {
        final now = DateTime.now().toUtc();
        final localDto = ProductModel(
          id: draft.id,
          name: draft.name,
          price: draft.price,
          description: draft.description,
          status: draft.status,
          updatedAt: now.toIso8601String(),
          dirty: 1,
        );

        await _local.upsertSingle(localDto);

        await _local.addPendingOp(
          type: 'update',
          productId: draft.id,
          payload: localDto.toJson(),
        );

        return Success(ProductMapper.toEntity(localDto));
      }
    } catch (e) {
      return FailureResult(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> syncPendingProduct() async {
    final online = await _connectivity.isOnline;
    if (!online) return FailureResult(NetworkFailure('Offline'));

    try {
      final ops = await _local.getPendingOps();
      for (final op in ops) {
        final payload = jsonDecode(op.payloadJson) as Map<String, dynamic>;

        if (op.type == 'create') {
          // Pastikan ID lokal tidak ikut dikirim ke server
          final createPayload = Map<String, dynamic>.from(payload)
            ..remove('id');

          final created = await _remote.createProduct(createPayload);

          // Gunakan ID dari server (bukan local temp id)
          final serverId = int.tryParse(created.id.toString());
          if (serverId == null) {
            return FailureResult(
              ServerFailure('Invalid server id: ${created.id}'),
            );
          }

          if (op.productId != null) {
            await _local.replaceProductId(op.productId!, serverId);
          }

          // Simpan versi server ke local agar sinkron
          await _local.upsertSingle(created.copyWith(dirty: 0));
          await _local.deletePendingOp(op.localId!);
        }

        if (op.type == 'update') {
          final id = op.productId!;
          try {
            final updated = await _remote.updateProduct(id, payload);
            await _local.upsertSingle(updated.copyWith(dirty: 0));
            await _local.deletePendingOp(op.localId!);
          } on ConflictException catch (e) {
            return FailureResult(ConflictFailure(e.message));
          }
        }
      }
      return const Success(null);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } on CacheException catch (e) {
      return FailureResult(CacheFailure(e.message));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
