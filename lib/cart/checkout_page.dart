import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:shop/home/homepage.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  List<Map<String, dynamic>> items = [];
  int totalPrice = 0;

  @override
  void initState() {
    super.initState();
    loadCheckoutData();
  }

  Future<void> loadCheckoutData() async {
    final prefs = await SharedPreferences.getInstance();

    final singleItem = prefs.getString('checkout_item');
    final cart = prefs.getStringList('cart_items') ?? [];

    List<Map<String, dynamic>> decodedItems = [];

    if (singleItem != null) {
      decodedItems.add(jsonDecode(singleItem));
    } else {
      decodedItems =
          cart.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
    }

    int total = 0;
    for (var item in decodedItems) {
      total += int.parse(item['price'].toString());
    }

    setState(() {
      items = decodedItems;
      totalPrice = total;
    });
  }

  Future<void> clearAfterCheckout() async {
    final prefs = await SharedPreferences.getInstance();

    final hasBuyNowItem = prefs.containsKey('checkout_item');

    if (hasBuyNowItem) {
      await prefs.remove('checkout_item');
    } else {
      await prefs.remove('cart_items');
    }
  }

  void placeOrder() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pesanan berhasil dibuat'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: items.isEmpty
          ? const Center(child: Text('Tidak ada item untuk checkout'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Image.network(
                            item['image'],
                            width: 50,
                            fit: BoxFit.cover,
                          ),
                          title: Text(item['name']),
                          subtitle: Text('Rp ${item['price']}'),
                        ),
                      );
                    },
                  ),
                ),

                // TOTAL + BUTTON
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Rp $totalPrice',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () async {
                          await clearAfterCheckout();

                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Pesanan berhasil dibuat')),
                          );

                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const HomePages()),
                            (route) => false,
                          );
                        },
                        child: const Text('Bayar'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
