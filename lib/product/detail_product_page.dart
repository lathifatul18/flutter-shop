import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:shop/cart/cart_page.dart';
import 'package:shop/cart/checkout_page.dart';

class DetailProductPage extends StatelessWidget {
  final Map product;

  const DetailProductPage({super.key, required this.product});

  @override
  Future<void> addToCart(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> cart = prefs.getStringList('cart_items') ?? [];

    cart.add(jsonEncode(product));
    await prefs.setStringList('cart_items', cart);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Produk ditambahkan ke keranjang'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> buyNow(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('checkout_item', jsonEncode(product));

    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutPage()),
    );
  }

  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // HEADER IMAGE
          Stack(
            children: [
              Image.network(
                product['image'],
                height: 300,
                width: double.infinity,
                fit: BoxFit.cover,
              ),

              // BACK BUTTON
              Positioned(
                top: 40,
                left: 16,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),

              // 🛒 CART ICON + BADGE (INI YANG DITAMBAH)
              Positioned(
                top: 40,
                right: 16,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartPage()),
                    );
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Icon(
                          Icons.shopping_cart,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),

                      // BADGE
                      Positioned(
                        right: -4,
                        top: -4,
                        child: FutureBuilder<List<String>>(
                          future: SharedPreferences.getInstance().then(
                              (prefs) =>
                                  prefs.getStringList('cart_items') ?? []),
                          builder: (context, snapshot) {
                            final count = snapshot.data?.length ?? 0;
                            if (count == 0) return const SizedBox();

                            return Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // CONTENT
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TITLE + FAVORITE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          product['name'],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.favorite_border),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // PRICE
                  Text(
                    "Rp ${product['price']}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // DESCRIPTION
                  const Text(
                    "Product Description",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product['description'] ?? 'Tidak ada deskripsi produk.',
                    style: const TextStyle(fontSize: 14),
                  ),

                  const Spacer(),

                  // BUTTONS
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => addToCart(context),
                          icon: const Icon(Icons.shopping_cart_outlined),
                          label: const Text('Add to Cart'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const CheckoutPage()),
                            );
                          },
                          child: const Text('Buy Now'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
