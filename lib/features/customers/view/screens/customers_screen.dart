import 'package:flutter/material.dart';
import 'package:mahallak_pos/core/services/database_helper.dart';
import 'package:mahallak_pos/features/customers/model/customer_model.dart';
import 'package:mahallak_pos/features/customers/view/widgets/addCustomer_dialog.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<Customer> _customers = [];
  List<Customer> _filtered = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCustomers();
    _searchController.addListener(_onSearch);
  }

  void _loadCustomers() async {
    final data =
        await DatabaseHelper.instance
            .getAllCustomers(); // ستحتاج تضيف هذه الدالة
    setState(() {
      _customers = data.map((e) => Customer.fromMap(e)).toList();
      _filtered = _customers;
    });
  }

  void _onSearch() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filtered =
          _customers.where((c) {
            return c.name.toLowerCase().contains(query) ||
                (c.phone ?? '').contains(query);
          }).toList();
    });
  }

  void _showAddCustomerDialog([Customer? customer]) async {
    final result = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddCustomerDialog(existingCustomer: customer),
    );

    if (result == true) {
      _loadCustomers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('العملاء')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCustomerDialog(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'بحث بالاسم أو الرقم',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child:
                _filtered.isEmpty
                    ? const Center(child: Text('لا يوجد عملاء'))
                    : ListView.builder(
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) {
                        final c = _filtered[i];
                        final remaining = c.totalDebt - c.totalPaid;
                        return ListTile(
                          title: Text(c.name),
                          subtitle: Text(
                            'الآجل المتبقي: ${remaining.toStringAsFixed(2)} ج',
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () => _showAddCustomerDialog(c),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
