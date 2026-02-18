import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labamuapp/app/presentation/bloc/list_product/list_product_bloc.dart';
import 'package:labamuapp/app/presentation/bloc/sync_product/sync_product_bloc.dart';
import 'package:labamuapp/app/presentation/pages/product_detail_page.dart';
import 'package:labamuapp/app/presentation/pages/product_form_page.dart';
import 'package:labamuapp/app/presentation/widgets/offline_banner.dart';
import 'package:labamuapp/core/network/connectivity_service.dart';
import 'package:labamuapp/di/injection.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final _scroll = ScrollController();
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    context.read<ListProductBloc>().add(const ListProductStarted());

    final connectivity = getIt<ConnectivityService>();
    connectivity.start();
    connectivity.onConnectionChanged.listen((online) {
      setState(() => _offline = !online);
      if (online) {
        // auto sync
        context.read<SyncProductBloc>().add(const SyncProductRequested());
      }
    });

    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
        context.read<ListProductBloc>().add(const ListProductLoadMore());
      }
    });

    // initial online check
    connectivity.isOnline.then((online) => setState(() => _offline = !online));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SyncProductBloc, dynamic>(
      listener: (context, state) {
        // After sync, refresh list for latest IDs (especially for created items)
        if (state.message == 'Sync complete') {
          context.read<ListProductBloc>().add(const ListProductRefreshed());
        }
        if (state.conflict == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Sync conflict: ${state.message}')),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Products'),
          actions: [
            IconButton(
              onPressed: () => context.read<SyncProductBloc>().add(
                const SyncProductRequested(),
              ),
              icon: const Icon(Icons.sync),
              tooltip: 'Sync now',
            ),
          ],
        ),
        body: Column(
          children: [
            OfflineBanner(offline: _offline),
            Expanded(
              child: BlocBuilder<ListProductBloc, ListProductState>(
                builder: (context, state) {
                  if (state.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.error != null && state.items.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(state.error!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => context
                                  .read<ListProductBloc>()
                                  .add(const ListProductStarted()),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<ListProductBloc>().add(
                        const ListProductRefreshed(),
                      );
                    },
                    child: ListView.separated(
                      controller: _scroll,
                      itemCount:
                          state.items.length + (state.loadingMore ? 1 : 0),
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        if (i >= state.items.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final p = state.items[i];
                        return ListTile(
                          title: Text(p.name),
                          subtitle: Text(
                            'Rp ${p.price} • ${p.status}${p.dirty ? " • pending sync" : ""}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailPage(productId: p.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final saved = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => const ProductFormPage.create()),
            );
            if (saved == true) {
              context.read<ListProductBloc>().add(const ListProductRefreshed());
            }
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
