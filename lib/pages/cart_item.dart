import 'package:cam_market/pages/cart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';

class CartItem extends StatelessWidget {
  final Product product;

  const CartItem({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: ListTile(
        // Image du produit
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            product.images.isNotEmpty 
                ? product.images[0] 
                : 'https://via.placeholder.com/150',
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 50,
              height: 50,
              color: Colors.grey[200],
              child: const Icon(Icons.image_not_supported),
            ),
          ),
        ),
        // Titre et Prix
        title: Text(
          product.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "${product.price.toInt()} FCFA",
          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
        ),
        // Bouton pour supprimer du panier
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.redAccent),
          onPressed: () {
            // On appelle la méthode du Provider pour retirer l'élément
            Provider.of<Cart>(context, listen: false).removeItemFromCart(product);
            
            // Notification rapide
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Retiré du panier"),
                duration: Duration(milliseconds: 800),
              ),
            );
          },
        ),
      ),
    );
  }
}