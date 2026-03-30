import 'package:cam_market/pages/cart.dart';
import 'package:cam_market/pages/cart_item.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart'; 

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<Cart>(
      builder: (context, cartValue, child) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Aligné à gauche
          children: [
            const SizedBox(height: 10),
            const Text(
              'Mon Panier',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 20),

            // Liste des produits dans le panier
            Expanded(
              child: cartValue.getUserCart().isEmpty
                  ? const Center(
                      child: Text("Votre panier est vide"),
                    )
                  : ListView.builder(
                      itemCount: cartValue.getUserCart().length,
                      itemBuilder: (context, index) {
                        // Utilisation de ton modèle Product
                        Product individualProduct = cartValue.getUserCart()[index];
                        
                        return CartItem(
                          product: individualProduct, // On passe le produit
                        );
                      },
                    ),
            ),
            
            // --- SECTION TOTAL & BOUTON DE PAIEMENT ---
            if (cartValue.getUserCart().isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total :", style: TextStyle(fontSize: 18)),
                          Text(
                            "${cartValue.getTotalPrice()} FCFA",
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: () {
                          // Logique de paiement ou commande
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: Colors.black,
                        ),
                        child: const Text("Commander maintenant", style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}