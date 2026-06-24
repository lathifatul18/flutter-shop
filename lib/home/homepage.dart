import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shop/product/detail_product_page.dart';
import 'package:shop/cart/cart_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop/product/AddProductPage.dart';

class HomePages extends StatefulWidget {
  const HomePages({super.key});

  @override
  State<HomePages> createState() => _HomePagesState();
}

class _HomePagesState extends State<HomePages> {
  final PageController bannerController = PageController();
  TextEditingController search = TextEditingController();
  Timer? bannerTimer;
  int indexBanner = 0;
  String errorMessage = '';
  ScrollController scrollController = ScrollController();

  void bannerOnBoarding() {
    bannerTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      double? currentPage = bannerController.page;
      int nextPage = 0;
      if (currentPage != null) {
        int currentPageRound = currentPage.round();
        if (currentPageRound < bannerList.length - 1) {
          nextPage = currentPageRound + 1;
        } else {
          nextPage = 0;
        }
      }
      bannerController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    search.dispose();
    scrollController.dispose();
    bannerController.dispose();
    bannerTimer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    bannerController.addListener(() {
      setState(() {
        indexBanner = bannerController.page?.round() ?? 0;
      });
    });
    bannerOnBoarding();
    getAllProduct();
  }

  List<String> bannerList = [
    'lib/images/banner-1.jpeg',
    'lib/images/banner-2.jpeg',
    'lib/images/banner-3.jpg',
  ];

  List allProductItem = [];
  String selectedCategory = "All";

  Future<void> getAllProduct() async {
    String urlAllProduct = "http://10.0.2.2/backendproduct/allproduct.php";
    try {
      var response = await http.get(Uri.parse(urlAllProduct));

      if (kDebugMode) {
        print("STATUS: ${response.statusCode}");
        print("BODY: ${response.body}");
      }

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          Set categories = decoded.map((e) => e['category']).toSet();
          print("KATEGORI YANG ADA DI DB: $categories");
          setState(() {
            allProductItem = decoded;
          });
        } else {
          setState(() {
            errorMessage = "Format JSON bukan List";
          });
        }
      } else {
        setState(() {
          errorMessage = "Server error ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    }
  }

  List getFilteredProducts() {
    if (selectedCategory == "All") {
      return allProductItem;
    }
    return allProductItem.where((item) {
      return item['category'].toString() == selectedCategory;
    }).toList();
  }

  Future<int> getCartCount() async {
    final prefs = await SharedPreferences.getInstance();
    final cart = prefs.getStringList('cart_items') ?? [];
    return cart.length;
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lathi Shop',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green,
        actions: [
          FutureBuilder<int>(
            future: getCartCount(),
            builder: (context, snapshot) {
              final count = snapshot.data ?? 0;

              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartPage()),
                  ).then((_) {
                    setState(() {});
                  });
                },
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.shopping_cart),
                    if (count > 0)
                      Positioned(
                        right: -6,
                        top: -6,
                        child: CircleAvatar(
                          radius: 9,
                          backgroundColor: Colors.red,
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                onChanged: (value) {},
                decoration: InputDecoration(
                  hintText: "Search Product",
                  hintStyle: const TextStyle(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  suffixIcon: const Icon(Icons.filter_list),
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: const Color.fromARGB(255, 232, 241, 232),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
            ),
            const SizedBox(height: 5),
            SizedBox(
              height: 150,
              child: PageView.builder(
                controller: bannerController,
                itemCount: bannerList.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        bannerList[index],
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  children: <Widget>[
                    Card(
                      elevation: 5,
                      color: selectedCategory == "All"
                          ? Colors.green[100]
                          : Colors.white,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedCategory = "All";
                          });
                        },
                        child: SizedBox(
                          height: 80,
                          width: 60,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Icon(Icons.grid_view_rounded,
                                  size: 30, color: Colors.green),
                              const Text(
                                "Semua",
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Card(
                      elevation: 5,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedCategory = "sepatu_pria";
                          });
                        },
                        child: SizedBox(
                          height: 80,
                          width: 60,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Image.asset(
                                "lib/images/icons/man-shoes.png",
                                width: 45,
                                height: 45,
                              ),
                              const Text(
                                "Sepatu Pria",
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Card(
                      elevation: 5,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedCategory = "sepatu_wanita";
                          });
                        },
                        child: SizedBox(
                          height: 80,
                          width: 60,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Image.asset(
                                "lib/images/icons/women-shoes.png",
                                width: 45,
                                height: 45,
                              ),
                              const Text(
                                "Sepatu Wanita",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Card(
                      elevation: 5,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedCategory = "fashion_pria";
                          });
                        },
                        child: SizedBox(
                          height: 80,
                          width: 60,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Image.asset(
                                "lib/images/icons/man-clothes.png",
                                width: 45,
                                height: 45,
                              ),
                              const Text(
                                "Baju Pria",
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Card(
                      elevation: 5,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedCategory = "fashion_wanita";
                          });
                        },
                        child: SizedBox(
                          height: 80,
                          width: 60,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Image.asset(
                                "lib/images/icons/women-clothes.png",
                                width: 45,
                                height: 45,
                              ),
                              const Text(
                                "Baju Wanita",
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Card(
                      elevation: 5,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedCategory = "elektronik";
                          });
                        },
                        child: SizedBox(
                          height: 80,
                          width: 60,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Image.asset(
                                "lib/images/icons/electronic.png",
                                width: 45,
                                height: 45,
                              ),
                              const Text(
                                "Electronics",
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(5),
              child: Column(
                children: <Widget>[
                  const Text(
                    "Our Product List",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Builder(
                    builder: (context) {
                      final filteredList = getFilteredProducts();

                      if (filteredList.isEmpty) {
                        return Center(
                          child: Text("Produk $selectedCategory belum ada."),
                        );
                      }

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 5,
                          crossAxisSpacing: 5,
                        ),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          final item = filteredList[index];
                          print(
                              "Nama Produk: ${item['name']} | Kategori di DB: '${item['category']}'");
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DetailProductPage(product: item),
                                ),
                              );
                            },
                            child: Card(
                              elevation: 3,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: <Widget>[
                                  Image.network(
                                    item['image'],
                                    height: 125,
                                    width: 170,
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return CircularProgressIndicator(
                                        value: loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                    .cumulativeBytesLoaded /
                                                (loadingProgress
                                                        .expectedTotalBytes ??
                                                    1)
                                            : null,
                                      );
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Text(
                                        "Error Loading Product Image",
                                        textAlign: TextAlign.center,
                                      );
                                    },
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: Text(
                                      item['name'],
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddProductPage()),
          );

          if (result == true) {
            getAllProduct();
            setState(() {
              selectedCategory = "All";
            });
          }
        },
      ),
    );
  }
}
