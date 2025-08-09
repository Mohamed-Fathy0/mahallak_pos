// screens/returns_screen.dart
import 'package:flutter/material.dart';
import 'package:mahallak_pos/core/services/database_helper.dart';
import 'package:mahallak_pos/features/returns/model/return_item_model.dart';
import 'package:mahallak_pos/features/returns/model/return_model.dart';

class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  final db = DatabaseHelper.instance;
  late Future<List<Map<String, dynamic>>> _returnsFuture;

  @override
  void initState() {
    super.initState();
    _returnsFuture = _loadReturns();
  }

  Future<List<Map<String, dynamic>>> _loadReturns() async {
    final dbClient = await db.database;
    final returns = await dbClient.query('returns', orderBy: 'date DESC');
    List<Map<String, dynamic>> data = [];

    for (var ret in returns) {
      final items = await dbClient.query(
        'return_items',
        where: 'return_id = ?',
        whereArgs: [ret['id']],
      );
      data.add({
        'return': Return.fromMap(ret),
        'items': items.map((e) => ReturnItem.fromMap(e)).toList(),
      });
    }
    return data;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("سجل المرتجعات"), centerTitle: true),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _returnsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('خطأ: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد مرتجعات'));
          }

          final data = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final ret = data[index]['return'] as Return;
              final items = data[index]['items'] as List<ReturnItem>;
              final total = items.fold(
                0.0,
                (sum, item) => sum + item.price * item.quantity,
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 3,
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: Text("المرتجع #${ret.id}"),
                  subtitle: Text(
                    "تاريخ: ${ret.date}\nالإجمالي: ${total.toStringAsFixed(2)} ج.م",
                  ),
                  childrenPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  children: [
                    if (ret.reason?.isNotEmpty ?? false)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Colors.grey,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(ret.reason!)),
                          ],
                        ),
                      ),
                    ...items.map(
                      (item) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.productName),
                        subtitle: Text(
                          "${item.quantity} × ${item.price.toStringAsFixed(2)}",
                        ),
                        trailing: Text(
                          "${(item.price * item.quantity).toStringAsFixed(2)} ج.م",
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
