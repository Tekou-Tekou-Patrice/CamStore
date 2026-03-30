import 'dart:convert' as convert;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../pages/cart.dart';
import '../pages/chat_page.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  List<Product> _prods = [];
  List<Product> _filteredProds = [];
  bool _isLoading = true;
  
  // URL de ton API Spring Boot
  final String baseUrl = "http://localhost:8081/api";

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse("$baseUrl/product/getAllProduct"));
      if (response.statusCode == 200) {
        final List<dynamic> data = convert.json.decode(response.body);
        setState(() {
          _prods = data.map((item) => Product.fromJson(item)).toList();
          _filteredProds = _prods;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Erreur Fetch: $e");
      setState(() => _isLoading = false);
    }
  }

  void _filterProducts(String query) {
    setState(() {
      _filteredProds = _prods
          .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const SizedBox(height: 50),
          
          // BARRE DE RECHERCHE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: SearchBar(
              hintText: "Chercher sur CamMarket",
              backgroundColor: const WidgetStatePropertyAll(Color(0xFFF5F5F5)),
              elevation: const WidgetStatePropertyAll(0),
              shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              leading: const Icon(Icons.search, color: Colors.grey),
              onChanged: _filterProducts,
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20.0),
            child: Text(
              'Everyone flies.. some fly longer than others',
              style: TextStyle(color: Colors.grey),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 25.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Produit populaire',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text('See all',
                    style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.black))
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _filteredProds.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                    ),
                    itemBuilder: (context, index) => _buildProductCard(_filteredProds[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, spreadRadius: 1),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Container(
                color: Colors.grey[100],
                width: double.infinity,
                child: product.images.isNotEmpty
                    ? Image.network(product.images[0], fit: BoxFit.cover)
                    : const Icon(Icons.image, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(product.title, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
          Text("${product.price} FCFA", style: const TextStyle(color: Colors.blueGrey)),
          
          const Spacer(),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // BOUTON PANIER
              _buildActionButton(
                icon: CupertinoIcons.add,
                onTap: () {
                  Provider.of<Cart>(context, listen: false).addItemToCart(product);
                },
              ),
              // BOUTON CHAT
              _buildActionButton(
                icon: CupertinoIcons.chat_bubble_fill,
                onTap: () {
                  if (product.seller != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatPage(
                          seller: product.seller!,
                          productId: product.id.toString(), // ID important pour la Room
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Vendeur non trouvé")),
                    );
                  }
                },
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}