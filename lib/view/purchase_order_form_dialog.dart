import 'package:flutter/material.dart';

import '../model/product_model.dart';
import '../model/purchase_order_model.dart';

class PurchaseOrderFormDialog extends StatefulWidget {
  const PurchaseOrderFormDialog({super.key, required this.products});

  final List<ProductModel> products;

  @override
  State<PurchaseOrderFormDialog> createState() =>
      _PurchaseOrderFormDialogState();
}

class _PurchaseOrderFormDialogState extends State<PurchaseOrderFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _supplierController = TextEditingController();
  final _quantityController = TextEditingController(text: '10');
  late String _productSku;

  @override
  void initState() {
    super.initState();
    _productSku = widget.products.first.sku;
  }

  @override
  void dispose() {
    _supplierController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      PurchaseOrderDraftModel(
        supplier: _supplierController.text.trim(),
        productSku: _productSku,
        quantity: int.parse(_quantityController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create purchase order'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _supplierController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Supplier'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Supplier is required'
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
                        product.name,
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
              decoration: const InputDecoration(labelText: 'Quantity'),
              validator: (value) {
                final amount = int.tryParse(value?.trim() ?? '');
                return amount == null || amount < 1
                    ? 'Enter a quantity greater than zero'
                    : null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Create order')),
      ],
    );
  }
}
