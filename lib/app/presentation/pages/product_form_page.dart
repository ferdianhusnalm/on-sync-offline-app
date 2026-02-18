import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labamuapp/app/domain/entities/product.dart';
import 'package:labamuapp/app/presentation/bloc/product_form/product_form_bloc.dart';
import 'package:labamuapp/app/presentation/widgets/price_text_field.dart';

class ProductFormPage extends StatefulWidget {
  final Product? product;
  final bool isCreate;

  const ProductFormPage._({required this.product, required this.isCreate});

  const ProductFormPage.create({Key? key})
    : this._(product: null, isCreate: true);

  factory ProductFormPage.edit({Key? key, required Product product}) =>
      ProductFormPage._(product: product, isCreate: false);

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _desc;
  String _status = 'draft';

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.product?.name ?? '');
    _price = TextEditingController(
      text: widget.product?.price.toString() ?? '',
    );
    _desc = TextEditingController(text: widget.product?.description ?? '');
    _status = widget.product?.status ?? 'draft';
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isCreate ? 'Create Product' : 'Edit Product';

    return BlocListener<ProductFormBloc, ProductFormState>(
      listener: (context, state) {
        if (state.saved != null) {
          Navigator.pop(context, true);
        }
        if (state.error != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Name is required'
                      : null,
                ),
                const SizedBox(height: 12),
                PriceTextField(controller: _price),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(value: 'draft', child: Text('draft')),
                    DropdownMenuItem(value: 'active', child: Text('active')),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? 'draft'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _desc,
                  decoration: const InputDecoration(labelText: 'Description'),
                  minLines: 3,
                  maxLines: 6,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Description is required'
                      : null,
                ),
                const SizedBox(height: 20),
                BlocBuilder<ProductFormBloc, ProductFormState>(
                  builder: (context, state) {
                    return ElevatedButton.icon(
                      onPressed: state.saving
                          ? null
                          : () {
                              if (!_formKey.currentState!.validate()) return;

                              final draft = Product(
                                id: widget.product?.id ?? 0,
                                name: _name.text.trim(),
                                price: int.parse(_price.text.trim()),
                                description: _desc.text.trim(),
                                status: _status,
                                updatedAt: DateTime.now().toUtc(),
                                dirty: true,
                              );

                              context.read<ProductFormBloc>().add(
                                ProductFormSubmitted(
                                  draft: draft,
                                  isCreate: widget.isCreate,
                                ),
                              );
                            },
                      icon: state.saving
                          ? const SizedBox.shrink()
                          : const Icon(Icons.save),
                      label: state.saving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save'),
                    );
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'Note: Save works offline. Changes are queued and will sync automatically when online.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
