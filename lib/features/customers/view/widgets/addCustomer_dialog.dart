// AddCustomerDialog with debt breakdown and deletion
import 'package:flutter/material.dart';
import 'package:mahallak_pos/core/services/database_helper.dart';
import 'package:mahallak_pos/features/customers/model/customer_model.dart';

class AddCustomerDialog extends StatefulWidget {
  final Customer? existingCustomer;
  const AddCustomerDialog({super.key, this.existingCustomer});

  @override
  State<AddCustomerDialog> createState() => _AddCustomerDialogState();
}

class _AddCustomerDialogState extends State<AddCustomerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isFormChanged = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingCustomer != null) {
      _nameController.text = widget.existingCustomer!.name;
      _phoneController.text = widget.existingCustomer!.phone ?? '';
      _notesController.text = widget.existingCustomer!.notes ?? '';
    }
  }

  void _saveCustomer() async {
    if (!_formKey.currentState!.validate()) return;
    final customer = Customer(
      id: widget.existingCustomer?.id,
      name: _nameController.text,
      phone: _phoneController.text,
      notes: _notesController.text,
      totalDebt: widget.existingCustomer?.totalDebt ?? 0.0,
      totalPaid: widget.existingCustomer?.totalPaid ?? 0.0,
    );
    final db = DatabaseHelper.instance;
    if (widget.existingCustomer == null) {
      await db.insertCustomer(customer.toMap());
    } else {
      await db.updateCustomer(customer.toMap());
    }
    if (mounted) Navigator.pop(context, true);
  }

  void _deleteCustomer() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('تأكيد الحذف'),
            content: const Text(
              'هل أنت متأكد أنك تريد حذف هذا العميل؟ لا يمكن التراجع.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('حذف'),
              ),
            ],
          ),
    );
    if (confirm == true) {
      await DatabaseHelper.instance.deleteCustomer(
        widget.existingCustomer!.id!,
      );
      if (mounted) Navigator.pop(context, true);
    }
  }

  Future<bool> _onWillPop() async {
    if (!_isFormChanged) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('لم يتم الحفظ'),
            content: const Text('هل تريد الخروج بدون حفظ التغييرات؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('خروج'),
              ),
            ],
          ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              onChanged: () => _isFormChanged = true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'بيانات العميل',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم العميل *',
                    ),
                    validator:
                        (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(labelText: 'ملاحظات'),
                    maxLines: 2,
                  ),

                  if (widget.existingCustomer != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'إجمالي الدين:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${widget.existingCustomer!.totalDebt.toStringAsFixed(2)} جم',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'تم السداد:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${widget.existingCustomer!.totalPaid.toStringAsFixed(2)} جم',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'المتبقي:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        Text(
                          '${(widget.existingCustomer!.totalDebt - widget.existingCustomer!.totalPaid).toStringAsFixed(2)} جم',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.center,
                      child: ElevatedButton(
                        onPressed: _deleteCustomer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('حذف العميل'),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.center,
                    child: ElevatedButton(
                      onPressed: _saveCustomer,
                      child: const Text('حفظ'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
