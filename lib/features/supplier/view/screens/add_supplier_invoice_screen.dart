import 'package:flutter/material.dart';
import 'package:mahallak_pos/core/services/database_helper.dart';
import 'package:mahallak_pos/features/supplier/model/supplier_invoice_model.dart';
import 'package:mahallak_pos/features/supplier/model/supplier_model.dart';

class AddSupplierInvoiceScreen extends StatefulWidget {
  final Supplier supplier;
  const AddSupplierInvoiceScreen({super.key, required this.supplier});

  @override
  _AddSupplierInvoiceScreenState createState() =>
      _AddSupplierInvoiceScreenState();
}

class _AddSupplierInvoiceScreenState extends State<AddSupplierInvoiceScreen> {
  final _descController = TextEditingController();
  final _totalController = TextEditingController();
  final _paidController = TextEditingController();
  DatabaseHelper databaseHelper = DatabaseHelper.instance;

  void _saveInvoice() async {
    final invoice = SupplierInvoice(
      supplierId: widget.supplier.id!,
      description: _descController.text.trim(),
      totalAmount: double.tryParse(_totalController.text) ?? 0,
      paidAmount: double.tryParse(_paidController.text) ?? 0,
      date: DateTime.now().toIso8601String(),
    );

    await databaseHelper.insertSupplierInvoice(invoice);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("إضافة فاتورة")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _descController,
              decoration: InputDecoration(labelText: 'الوصف'),
            ),
            TextField(
              controller: _totalController,
              decoration: InputDecoration(labelText: 'المبلغ الإجمالي'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _paidController,
              decoration: InputDecoration(labelText: 'المدفوع'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: _saveInvoice, child: Text("حفظ")),
          ],
        ),
      ),
    );
  }
}
