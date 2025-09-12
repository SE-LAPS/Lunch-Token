import 'package:flutter/foundation.dart';
import '../models/food_item_model.dart';

class FoodService extends ChangeNotifier {
  List<FoodItemModel> _allFoodItems = [];
  List<FoodItemModel> _filteredItems = [];
  String _searchQuery = '';
  FoodCategory? _selectedCategory;
  bool _isLoading = false;

  // Getters
  List<FoodItemModel> get allFoodItems => _allFoodItems;
  List<FoodItemModel> get filteredItems => _filteredItems;
  String get searchQuery => _searchQuery;
  FoodCategory? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;

  // Categories
  List<FoodCategory> get categories => FoodCategory.values;

  FoodService() {
    _loadSampleData();
  }

  void _loadSampleData() {
    _isLoading = true;
    notifyListeners();

    // Sample food data for the canteen
    _allFoodItems = [
      // Breakfast items
      FoodItemModel(
        id: '1',
        name: 'Classic Pancakes',
        description: 'Fluffy pancakes served with maple syrup and butter',
        price: 8.99,
        category: 'breakfast',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Flour', 'Milk', 'Eggs', 'Butter', 'Maple Syrup'],
        preparationTime: 15,
        rating: 4.5,
        reviewCount: 120,
      ),
      FoodItemModel(
        id: '2',
        name: 'Avocado Toast',
        description: 'Toasted bread topped with fresh avocado, tomatoes, and seeds',
        price: 7.50,
        category: 'breakfast',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Bread', 'Avocado', 'Tomatoes', 'Seeds', 'Lime'],
        preparationTime: 10,
        rating: 4.3,
        reviewCount: 89,
      ),
      FoodItemModel(
        id: '3',
        name: 'English Breakfast',
        description: 'Full breakfast with eggs, bacon, sausages, beans, and toast',
        price: 12.99,
        category: 'breakfast',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Eggs', 'Bacon', 'Sausages', 'Baked Beans', 'Toast'],
        preparationTime: 20,
        rating: 4.7,
        reviewCount: 156,
      ),

      // Lunch items
      FoodItemModel(
        id: '4',
        name: 'Chicken Caesar Salad',
        description: 'Fresh romaine lettuce with grilled chicken, parmesan, and caesar dressing',
        price: 11.99,
        category: 'lunch',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Chicken', 'Romaine Lettuce', 'Parmesan', 'Croutons', 'Caesar Dressing'],
        preparationTime: 12,
        rating: 4.4,
        reviewCount: 203,
      ),
      FoodItemModel(
        id: '5',
        name: 'Beef Burger',
        description: 'Juicy beef patty with cheese, lettuce, tomato, and special sauce',
        price: 13.50,
        category: 'lunch',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Beef Patty', 'Cheese', 'Lettuce', 'Tomato', 'Onion', 'Special Sauce'],
        preparationTime: 18,
        rating: 4.6,
        reviewCount: 310,
      ),
      FoodItemModel(
        id: '6',
        name: 'Margherita Pizza',
        description: 'Classic pizza with tomato sauce, mozzarella, and fresh basil',
        price: 14.99,
        category: 'lunch',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Pizza Dough', 'Tomato Sauce', 'Mozzarella', 'Basil', 'Olive Oil'],
        preparationTime: 25,
        rating: 4.5,
        reviewCount: 278,
      ),
      FoodItemModel(
        id: '7',
        name: 'Fish & Chips',
        description: 'Beer-battered fish with crispy chips and mushy peas',
        price: 15.99,
        category: 'lunch',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Fish', 'Potato', 'Beer Batter', 'Mushy Peas', 'Tartar Sauce'],
        preparationTime: 20,
        rating: 4.2,
        reviewCount: 167,
      ),

      // Dinner items
      FoodItemModel(
        id: '8',
        name: 'Grilled Salmon',
        description: 'Atlantic salmon grilled to perfection with vegetables and rice',
        price: 18.99,
        category: 'dinner',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Salmon', 'Rice', 'Vegetables', 'Lemon', 'Herbs'],
        preparationTime: 25,
        rating: 4.8,
        reviewCount: 145,
      ),
      FoodItemModel(
        id: '9',
        name: 'Ribeye Steak',
        description: 'Premium ribeye steak cooked to your preference with sides',
        price: 24.99,
        category: 'dinner',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Ribeye Steak', 'Mashed Potato', 'Vegetables', 'Garlic Butter'],
        preparationTime: 30,
        rating: 4.9,
        reviewCount: 98,
      ),

      // Snacks
      FoodItemModel(
        id: '10',
        name: 'Chicken Wings',
        description: 'Spicy buffalo wings served with blue cheese dip',
        price: 9.99,
        category: 'snacks',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Chicken Wings', 'Buffalo Sauce', 'Blue Cheese Dip', 'Celery'],
        preparationTime: 15,
        rating: 4.3,
        reviewCount: 267,
      ),
      FoodItemModel(
        id: '11',
        name: 'Nachos Supreme',
        description: 'Crispy tortilla chips with cheese, jalapeños, and sour cream',
        price: 8.50,
        category: 'snacks',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Tortilla Chips', 'Cheese', 'Jalapeños', 'Sour Cream', 'Salsa'],
        preparationTime: 8,
        rating: 4.1,
        reviewCount: 189,
      ),

      // Beverages
      FoodItemModel(
        id: '12',
        name: 'Fresh Orange Juice',
        description: 'Freshly squeezed orange juice',
        price: 4.50,
        category: 'beverages',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Fresh Oranges'],
        preparationTime: 3,
        rating: 4.4,
        reviewCount: 78,
      ),
      FoodItemModel(
        id: '13',
        name: 'Iced Coffee',
        description: 'Cold brew coffee served with ice and milk',
        price: 3.99,
        category: 'beverages',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Coffee Beans', 'Ice', 'Milk'],
        preparationTime: 5,
        rating: 4.2,
        reviewCount: 234,
      ),

      // Desserts
      FoodItemModel(
        id: '14',
        name: 'Chocolate Cake',
        description: 'Rich chocolate cake with chocolate frosting',
        price: 6.99,
        category: 'desserts',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Chocolate', 'Flour', 'Sugar', 'Eggs', 'Butter'],
        preparationTime: 10,
        rating: 4.7,
        reviewCount: 156,
      ),
      FoodItemModel(
        id: '15',
        name: 'Cheesecake',
        description: 'Creamy New York style cheesecake with berry compote',
        price: 7.50,
        category: 'desserts',
        imageUrl: '',
        isAvailable: true,
        ingredients: ['Cream Cheese', 'Graham Crackers', 'Berries', 'Sugar'],
        preparationTime: 8,
        rating: 4.6,
        reviewCount: 124,
      ),
    ];

    _filteredItems = List.from(_allFoodItems);
    _isLoading = false;
    notifyListeners();
  }

  // Search functionality
  void searchItems(String query) {
    _searchQuery = query;
    _filterItems();
  }

  // Category filter
  void filterByCategory(FoodCategory? category) {
    _selectedCategory = category;
    _filterItems();
  }

  void _filterItems() {
    _filteredItems = _allFoodItems.where((item) {
      final matchesSearch = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.ingredients.any((ingredient) =>
              ingredient.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesCategory = _selectedCategory == null ||
          item.category == _selectedCategory!.name;

      return matchesSearch && matchesCategory && item.isAvailable;
    }).toList();

    notifyListeners();
  }

  // Get items by category
  List<FoodItemModel> getItemsByCategory(FoodCategory category) {
    return _allFoodItems
        .where((item) => item.category == category.name && item.isAvailable)
        .toList();
  }

  // Get popular items
  List<FoodItemModel> getPopularItems() {
    final popularItems = List<FoodItemModel>.from(_allFoodItems);
    popularItems.sort((a, b) => b.rating.compareTo(a.rating));
    return popularItems.take(5).toList();
  }

  // Get recommended items
  List<FoodItemModel> getRecommendedItems() {
    final recommendedItems = List<FoodItemModel>.from(_allFoodItems);
    recommendedItems.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    return recommendedItems.take(6).toList();
  }

  // Clear filters
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _filteredItems = List.from(_allFoodItems);
    notifyListeners();
  }
} 