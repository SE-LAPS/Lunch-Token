class FoodItemModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imageUrl;
  final bool isAvailable;
  final List<String> ingredients;
  final int preparationTime; // in minutes
  final double rating;
  final int reviewCount;

  FoodItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.isAvailable,
    required this.ingredients,
    required this.preparationTime,
    required this.rating,
    required this.reviewCount,
  });

  factory FoodItemModel.fromMap(Map<String, dynamic> map) {
    return FoodItemModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      category: map['category'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      ingredients: List<String>.from(map['ingredients'] ?? []),
      preparationTime: map['preparationTime'] ?? 15,
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'ingredients': ingredients,
      'preparationTime': preparationTime,
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }
}

enum FoodCategory {
  breakfast,
  lunch,
  dinner,
  snacks,
  beverages,
  desserts,
}

extension FoodCategoryExtension on FoodCategory {
  String get displayName {
    switch (this) {
      case FoodCategory.breakfast:
        return 'Breakfast';
      case FoodCategory.lunch:
        return 'Lunch';
      case FoodCategory.dinner:
        return 'Dinner';
      case FoodCategory.snacks:
        return 'Snacks';
      case FoodCategory.beverages:
        return 'Beverages';
      case FoodCategory.desserts:
        return 'Desserts';
    }
  }

  String get icon {
    switch (this) {
      case FoodCategory.breakfast:
        return 'breakfast_dining';
      case FoodCategory.lunch:
        return 'lunch_dining';
      case FoodCategory.dinner:
        return 'dinner_dining';
      case FoodCategory.snacks:
        return 'fastfood';
      case FoodCategory.beverages:
        return 'local_drink';
      case FoodCategory.desserts:
        return 'cake';
    }
  }
}
