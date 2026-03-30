import 'user.dart'; // Vérifie bien ce chemin

class Product {
  final String id;
  final String title;
  final double price;
  final String description;
  final String category;
  final List<String> images;
  final int stock;
  final bool isActive;
  final DateTime createdAt;
  final User? seller; // Le '?' autorise le vendeur à être nul sans crasher

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.images,
    required this.stock,
    required this.createdAt,
    this.isActive = true,
    this.seller,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    print("Tentative de décodage du produit: ${json['title']}");
    return Product(
      // On ajoute ?.toString() ?? '' partout pour éviter le TypeError: null
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Sans titre',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'OTHER',
      
      // Sécurité pour la liste d'images
      images: json['images'] != null 
          ? List<String>.from(json['images']) 
          : [],
          
      stock: json['stock'] is int ? json['stock'] : 0,
      isActive: json['isActive'] is bool ? json['isActive'] : true,
      
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'].toString()) 
          : DateTime.now(),
          
      // Sécurité pour le vendeur
      seller: (json['seller'] != null && json['seller'] is Map<String, dynamic>) 
          ? User.fromJson(json['seller']) 
          : null,
    );
  }
}