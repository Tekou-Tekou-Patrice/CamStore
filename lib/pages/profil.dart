import 'dart:convert' as convert;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/product.dart';

class Profil extends StatefulWidget {
  final User seller;

  const Profil({
    super.key,
    required this.seller, required List sellerProducts,
  });

  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  List<Product> sellerProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  // --- RÉCUPÉRATION DES PRODUITS DU VENDEUR ---
  Future<void> fetchProducts() async {
    setState(() => _isLoading = true);
    
    // Rappel : localhost pour Chrome, 10.0.2.2 pour émulateur Android
    final url = Uri.parse("http://localhost:8081/api/product/getAllProduct");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = convert.json.decode(response.body);
        
        setState(() {
          // Filtrage pour ne garder que les produits de ce vendeur
          sellerProducts = data
              .map((item) => Product.fromJson(item))
              .where((p) => p.seller?.id == widget.seller.id) 
              .toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Erreur de connexion : $e");
      setState(() => _isLoading = false);
    }
  }

  // --- DIALOGUE DE DÉCONNEXION ---
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Déconnexion"),
        content: const Text("Voulez-vous vraiment vous déconnecter ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              // Nettoyer la session ici si nécessaire
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
            child: const Text("Déconnexion", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Mon Profil"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.black))
        : RefreshIndicator(
            onRefresh: fetchProducts,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // --- HEADER PROFIL ---
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.blue.shade50,
                    child: Text(
                      widget.seller.name[0].toUpperCase(),
                      style: const TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    "${widget.seller.name} ${widget.seller.surname}",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    widget.seller.email,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // --- STATS ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatTile("Produits", sellerProducts.length.toString()),
                      _buildStatTile("Statut", widget.seller.isSeller ? "Pro" : "Client"),
                    ],
                  ),
                  
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Divider(indent: 30, endIndent: 30),
                  ),

                  // --- LISTE DES ARTICLES ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Articles en vente",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 15),
                        
                        sellerProducts.isEmpty 
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.only(top: 30),
                              child: Text("Aucun produit pour le moment."),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: sellerProducts.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final product = sellerProducts[index];
                              return _buildProductListItem(product);
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 25.0),
  child: ElevatedButton.icon(
    onPressed: () => _showLogoutDialog(context),
    icon: const Icon(Icons.logout, color: Colors.white),
    label: const Text("Se déconnecter", style: TextStyle(color: Colors.white)),
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.redAccent,
      minimumSize: const Size(double.infinity, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
),
const SizedBox(height: 30),
                ],
              ),
            ),
          ),
    );
  }

  // Widget pour les petites stats
  Widget _buildStatTile(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }

  // Widget pour chaque ligne de produit
  Widget _buildProductListItem(Product product) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: product.images.isNotEmpty 
            ? Image.network(
                product.images[0], 
                width: 60, height: 60, fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
              )
            : Container(width: 60, height: 60, color: Colors.grey[200], child: const Icon(Icons.image)),
        ),
        title: Text(product.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text("${product.price.toInt()} FCFA", style: const TextStyle(color: Colors.blueGrey)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: () {
          // Naviguer vers les détails du produit
        },
      ),
    );
  }
}