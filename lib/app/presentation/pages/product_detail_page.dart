import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labamuapp/app/domain/entities/product.dart';
import 'package:labamuapp/app/presentation/bloc/product_detail/product_detail_bloc.dart';
import 'package:labamuapp/app/presentation/pages/product_form_page.dart';
import 'package:labamuapp/app/presentation/widgets/offline_banner.dart';
import 'package:labamuapp/core/network/connectivity_service.dart';
import 'package:labamuapp/di/injection.dart';

class ProductDetailPage extends StatefulWidget {
  final int productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    context.read<ProductDetailBloc>().add(
      ProductDetailStarted(widget.productId),
    );
    getIt<ConnectivityService>().isOnline.then(
      (online) => setState(() => _offline = !online),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Detail')),
      body: Column(
        children: [
          OfflineBanner(offline: _offline),
          Expanded(
            child: BlocBuilder<ProductDetailBloc, ProductDetailState>(
              builder: (context, state) {
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.error != null) {
                  return Center(child: Text(state.error!));
                }
                final Product? p = state.product;
                if (p == null) return const Center(child: Text('Not found'));
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text('Price: Rp ${p.price}'),
                          Text('Status: ${p.status}'),
                          const SizedBox(height: 8),
                          Text('UpdatedAt: ${p.updatedAt.toIso8601String()}'),
                          const SizedBox(height: 8),
                          if (p.dirty)
                            const Text(
                              'Pending sync (local changes not yet confirmed by server)',
                              style: TextStyle(color: Colors.orange),
                            ),
                          const Divider(height: 24),
                          Text(p.description),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final saved = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductFormPage.edit(product: p),
                                  ),
                                );
                                if (saved == true) {
                                  context.read<ProductDetailBloc>().add(
                                    ProductDetailStarted(widget.productId),
                                  );
                                }
                              },
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
