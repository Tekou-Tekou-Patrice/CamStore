import 'package:cam_market/models/product.dart';
import 'package:flutter/material.dart';


class Cart extends ChangeNotifier {
  // Liste interne des articles dans le panier
  final List<Product> _userCart = [];

  // Récupérer la liste des articles
  List<Product> getUserCart() {
    return _userCart;
  }

  // Ajouter un produit au panier
  void addItemToCart(Product product) {
    _userCart.add(product);
    // Informe tous les widgets (comme ta CartPage) que les données ont changé
    notifyListeners(); 
  }

  // Retirer un produit du panier
  void removeItemFromCart(Product product) {
    _userCart.remove(product);
    notifyListeners();
  }

  // Calculer le prix total
  double getTotalPrice() {
    double total = 0;
    for (var product in _userCart) {
      total += product.price;
    }
    return total;
  }
}