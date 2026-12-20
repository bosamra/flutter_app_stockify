import 'package:flutter/material.dart';

import '../model/product_model.dart';
import '../model/transaction_model.dart';

class SaleFormDialog extends StatefulWidget {
  const SaleFormDialog({super.key, required this.products});

  final List<ProductModel> products;

  @override
  State<SaleFormDialog> createState() => _SaleFormDialogState();
}

class _SaleFormDialogState extends State<SaleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _customerController = TextEditingController(text: 'Walk-in customer');
  final _quantityController = TextEditingController(text: '1');
  late String _productSku;

  ProductModel get _selectedProduct =>
      widget.products.firstWhere((product) => product.sku == _productSku);

  @override
  void initState() {
    super.initState();
    _productSku = widget.products.first.sku;
    _quantityController.addListener(_refresh);
  }

  @override
  void dispose() {
    _customerController.dispose();
    _quantityController
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      SaleDraftModel(
        customer: _customerController.text.trim(),
        productSku: _productSku,
        quantity: int.parse(_quantityController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    return AlertDialog(
      title: const Text('New sale'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _customerController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Customer'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Customer is required'
                  : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _productSku,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Product'),
              items: widget.products
                  .map(
                    (product) => DropdownMenuItem(
                      value: product.sku,
                      child: Text(
                        '${product.name} (${product.stock} in stock)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _productSku = value);
              },
            ),
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity',
                helperText: 'Available: ${_selectedProduct.stock}',
              ),
              validator: (value) {
                final amount = int.tryParse(value?.trim() ?? '');
                if (amount == null || amount < 1) {
                  return 'Enter a quantity greater than zero';
                }
                if (amount > _selectedProduct.stock) {
                  return 'Not enough stock';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Total: \$${(_selectedProduct.price * quantity).toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Complete sale')),
      ],
    );
  }
}
