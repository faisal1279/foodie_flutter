import 'dart:convert';

import 'package:foodie/core/account_data.dart';
import 'package:foodie/core/cart_model.dart';
import 'package:foodie/core/food_data.dart';
import 'package:foodie/core/food_model.dart';
import 'package:foodie/core/order_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static const double deliveryChargePerOrder = 10.0;

  static const String _accountsKey = 'local_accounts';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _currentUserEmailKey = 'current_user_email';
  static const String _currentUserRoleKey = 'current_user_role';
  static const String _cartKey = 'cart_items';
  static const String _ordersKey = 'saved_orders';
  static const String _walletBalanceKey = 'wallet_balance';
  static const String _walletTransactionsKey = 'wallet_transactions';
  static const String _profileKey = 'profile_data';
  static const String _deliveryKey = 'delivery_data';
  static const String _foodsKey = 'shared_food_items';
  static const String _sharedOrdersKey = 'shared_orders';

  DatabaseHelper._init();

  Future<SharedPreferences> get _prefs async {
    return SharedPreferences.getInstance();
  }

  String _sanitizeUserId(String email) {
    return email.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');
  }

  String _userScopedKey(String baseKey, String userEmail) {
    return '${baseKey}_${_sanitizeUserId(userEmail)}';
  }

  Future<String?> getCurrentUserEmail() async {
    final prefs = await _prefs;
    return prefs.getString(_currentUserEmailKey);
  }

  Future<String?> getCurrentUserRole() async {
    final prefs = await _prefs;
    return prefs.getString(_currentUserRoleKey);
  }

  Future<String> getCurrentUserRoleLabel() async {
    final role = await getCurrentUserRole();

    switch (role) {
      case 'restaurant_owner':
        return 'Restaurant Owner';
      case 'delivery_person':
        return 'Delivery Person';
      case 'customer':
      default:
        return 'Customer';
    }
  }

  Future<String> _requireCurrentUserEmail() async {
    final email = await getCurrentUserEmail();

    if (email == null || email.isEmpty) {
      throw StateError('No logged in user found');
    }

    return email;
  }

  Future<List<Map<String, dynamic>>> _getAccounts() async {
    final prefs = await _prefs;
    final jsonString = prefs.getString(_accountsKey);

    if (jsonString == null || jsonString.isEmpty) {
      final seededAccounts = defaultAccounts
          .map((account) => Map<String, dynamic>.from(account))
          .toList();
      await _saveAccounts(seededAccounts);
      return seededAccounts;
    }

    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.map((item) => Map<String, dynamic>.from(item)).toList();
  }

  Future<void> _saveAccounts(List<Map<String, dynamic>> accounts) async {
    final prefs = await _prefs;
    await prefs.setString(_accountsKey, jsonEncode(accounts));
  }

  Future<void> _setCurrentSession(String email, String role) async {
    final prefs = await _prefs;
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_currentUserEmailKey, email.trim().toLowerCase());
    await prefs.setString(_currentUserRoleKey, role);
  }

  Future<String?> _getCurrentString(String baseKey) async {
    final prefs = await _prefs;
    final userEmail = await getCurrentUserEmail();

    if (userEmail == null || userEmail.isEmpty) {
      return null;
    }

    return prefs.getString(_userScopedKey(baseKey, userEmail));
  }

  Future<void> _setCurrentString(String baseKey, String value) async {
    final prefs = await _prefs;
    final userEmail = await _requireCurrentUserEmail();
    await prefs.setString(_userScopedKey(baseKey, userEmail), value);
  }

  Future<double?> _getCurrentDouble(String baseKey) async {
    final prefs = await _prefs;
    final userEmail = await getCurrentUserEmail();

    if (userEmail == null || userEmail.isEmpty) {
      return null;
    }

    return prefs.getDouble(_userScopedKey(baseKey, userEmail));
  }

  Future<void> _setCurrentDouble(String baseKey, double value) async {
    final prefs = await _prefs;
    final userEmail = await _requireCurrentUserEmail();
    await prefs.setDouble(_userScopedKey(baseKey, userEmail), value);
  }

  Future<List<CartItem>> _readCartItems() async {
    final jsonString = await _getCurrentString(_cartKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded
        .map((item) => CartItem.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _writeCartItems(List<CartItem> items) async {
    final jsonString = jsonEncode(items.map((item) => item.toMap()).toList());
    await _setCurrentString(_cartKey, jsonString);
  }

  Future<List<OrderModel>> _readSharedOrders() async {
    final prefs = await _prefs;
    final jsonString = prefs.getString(_sharedOrdersKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(jsonString);
    final orders = decoded
        .map((item) => OrderModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();

    orders.sort((a, b) => b.orderedAt.compareTo(a.orderedAt));
    return orders;
  }

  Future<void> _writeSharedOrders(List<OrderModel> orders) async {
    final prefs = await _prefs;
    final jsonString =
        jsonEncode(orders.map((order) => order.toMap()).toList());
    await prefs.setString(_sharedOrdersKey, jsonString);
  }

  Future<int> insertCartItem(CartItem item) async {
    final items = await _readCartItems();
    final nextId = items.isEmpty
        ? 1
        : items
                .map((cartItem) => cartItem.id ?? 0)
                .reduce((a, b) => a > b ? a : b) +
            1;

    items.add(
      CartItem(
        id: nextId,
        name: item.name,
        image: item.image,
        price: item.price,
        quantity: item.quantity,
      ),
    );

    await _writeCartItems(items);
    return nextId;
  }

  Future<List<CartItem>> getCartItems() async {
    return _readCartItems();
  }

  Future<int> deleteCartItem(int id) async {
    final items = await _readCartItems();
    final initialLength = items.length;
    items.removeWhere((item) => item.id == id);
    await _writeCartItems(items);
    return initialLength - items.length;
  }

  Future<int> updateCartItem(CartItem item) async {
    final items = await _readCartItems();
    final index = items.indexWhere((cartItem) => cartItem.id == item.id);

    if (index == -1) {
      return 0;
    }

    items[index] = item;
    await _writeCartItems(items);
    return 1;
  }

  Future<void> clearCart() async {
    await _writeCartItems([]);
  }

  Future<int> saveOrder(OrderModel order) async {
    final orders = await _readSharedOrders();
    final nextId = orders.isEmpty
        ? 1
        : orders
                .map((savedOrder) => savedOrder.id ?? 0)
                .reduce((a, b) => a > b ? a : b) +
            1;

    orders.add(
      OrderModel(
        id: nextId,
        items: order.items,
        deliveryFee: order.deliveryFee,
        totalAmount: order.totalAmount,
        orderedAt: order.orderedAt,
        customerEmail: order.customerEmail,
        customerName: order.customerName,
        status: order.status,
        deliveryStatus: order.deliveryStatus,
        assignedRiderEmail: order.assignedRiderEmail,
        assignedRiderName: order.assignedRiderName,
      ),
    );

    await _writeSharedOrders(orders);
    return nextId;
  }

  Future<List<OrderModel>> getOrders() async {
    final currentUserEmail = await getCurrentUserEmail();
    final allOrders = await _readSharedOrders();

    if (currentUserEmail == null || currentUserEmail.isEmpty) {
      return [];
    }

    return allOrders
        .where((order) => order.customerEmail == currentUserEmail)
        .toList();
  }

  Future<List<OrderModel>> getAllOrders() async {
    return _readSharedOrders();
  }

  Future<OrderModel?> getOrderById(int id) async {
    final orders = await _readSharedOrders();

    for (final order in orders) {
      if (order.id == id) {
        return order;
      }
    }

    return null;
  }

  Future<bool> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    final orders = await _readSharedOrders();
    final index = orders.indexWhere((order) => order.id == orderId);

    if (index == -1) {
      return false;
    }

    final currentOrder = orders[index];

    if (status == 'delivered' &&
        (currentOrder.assignedRiderEmail == null ||
            currentOrder.assignedRiderEmail!.isEmpty)) {
      return false;
    }

    orders[index] = currentOrder.copyWith(status: status);
    await _writeSharedOrders(orders);
    return true;
  }

  Future<List<OrderModel>> getAvailableOrdersForRider() async {
    final orders = await _readSharedOrders();
    return orders
        .where(
          (order) =>
              order.status == 'ready for pickup' &&
              order.assignedRiderEmail == null &&
              order.deliveryStatus == 'not assigned',
        )
        .toList();
  }

  Future<List<OrderModel>> getAssignedOrdersForCurrentRider() async {
    final riderEmail = await getCurrentUserEmail();
    final orders = await _readSharedOrders();

    if (riderEmail == null || riderEmail.isEmpty) {
      return [];
    }

    return orders
        .where(
          (order) =>
              order.assignedRiderEmail == riderEmail &&
              order.deliveryStatus != 'delivered',
        )
        .toList();
  }

  Future<List<OrderModel>> getDeliveryHistoryForCurrentRider() async {
    final riderEmail = await getCurrentUserEmail();
    final orders = await _readSharedOrders();

    if (riderEmail == null || riderEmail.isEmpty) {
      return [];
    }

    return orders
        .where(
          (order) =>
              order.assignedRiderEmail == riderEmail &&
              order.deliveryStatus == 'delivered',
        )
        .toList();
  }

  Future<void> acceptOrderForRider(int orderId) async {
    final riderEmail = await getCurrentUserEmail();
    final profile = await getProfileData();
    final orders = await _readSharedOrders();
    final index = orders.indexWhere((order) => order.id == orderId);

    if (index == -1 || riderEmail == null || riderEmail.isEmpty) {
      return;
    }

    orders[index] = orders[index].copyWith(
      assignedRiderEmail: riderEmail,
      assignedRiderName: profile['name'],
      deliveryStatus: 'picked up',
    );

    await _writeSharedOrders(orders);
  }

  Future<void> updateDeliveryStatus({
    required int orderId,
    required String deliveryStatus,
  }) async {
    final orders = await _readSharedOrders();
    final index = orders.indexWhere((order) => order.id == orderId);

    if (index == -1) {
      return;
    }

    orders[index] = orders[index].copyWith(
      deliveryStatus: deliveryStatus,
      status:
          deliveryStatus == 'delivered' ? 'delivered' : orders[index].status,
    );

    await _writeSharedOrders(orders);
  }

  Future<double> getWalletBalance() async {
    return await _getCurrentDouble(_walletBalanceKey) ?? 0.0;
  }

  Future<void> saveWalletBalance(double balance) async {
    await _setCurrentDouble(_walletBalanceKey, balance);
  }

  Future<List<Map<String, dynamic>>> getWalletTransactions() async {
    final jsonString = await _getCurrentString(_walletTransactionsKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.map((item) => Map<String, dynamic>.from(item)).toList();
  }

  Future<void> _saveWalletTransactions(
    List<Map<String, dynamic>> transactions,
  ) async {
    await _setCurrentString(
      _walletTransactionsKey,
      jsonEncode(transactions),
    );
  }

  Future<void> addWalletTransaction({
    required String title,
    required double amount,
    required String type,
  }) async {
    final transactions = await getWalletTransactions();

    transactions.insert(0, {
      'title': title,
      'amount': amount,
      'type': type,
      'createdAt': DateTime.now().toIso8601String(),
    });

    await _saveWalletTransactions(transactions);
  }

  Future<double> addToWallet(double amount) async {
    final currentBalance = await getWalletBalance();
    final newBalance = currentBalance + amount;
    await saveWalletBalance(newBalance);
    await addWalletTransaction(
      title: 'Money Added',
      amount: amount,
      type: 'credit',
    );
    return newBalance;
  }

  Future<bool> deductFromWallet(double amount) async {
    final currentBalance = await getWalletBalance();

    if (currentBalance < amount) {
      return false;
    }

    await saveWalletBalance(currentBalance - amount);
    await addWalletTransaction(
      title: 'Payment for Order',
      amount: amount,
      type: 'debit',
    );
    return true;
  }

  Future<Map<String, String>> getProfileData() async {
    final jsonString = await _getCurrentString(_profileKey);
    final currentEmail = await getCurrentUserEmail();

    if (jsonString == null || jsonString.isEmpty) {
      return {
        'name': 'DIU Student',
        'email': currentEmail ?? 'student@email.com',
      };
    }

    final data = Map<String, dynamic>.from(jsonDecode(jsonString));
    return {
      'name': (data['name'] ?? 'DIU Student').toString(),
      'email':
          (data['email'] ?? currentEmail ?? 'student@email.com').toString(),
    };
  }

  Future<void> saveProfileData({
    required String name,
    required String email,
  }) async {
    await _setCurrentString(
      _profileKey,
      jsonEncode({
        'name': name.isEmpty ? 'DIU Student' : name,
        'email': email.isEmpty ? 'student@email.com' : email,
      }),
    );
  }

  Future<Map<String, dynamic>> getDeliveryData() async {
    final jsonString = await _getCurrentString(_deliveryKey);

    if (jsonString == null || jsonString.isEmpty) {
      return {
        'mode': 'location',
        'address': 'DIU Campus, Dhaka, Bangladesh',
        'locationAddress': 'DIU Campus, Dhaka, Bangladesh',
        'latitude': 23.87736,
        'longitude': 90.32051,
      };
    }

    return Map<String, dynamic>.from(jsonDecode(jsonString));
  }

  Future<void> saveDeliveryData({
    required String mode,
    required String address,
    required String locationAddress,
    required double latitude,
    required double longitude,
  }) async {
    await _setCurrentString(
      _deliveryKey,
      jsonEncode({
        'mode': mode,
        'address': address,
        'locationAddress': locationAddress,
        'latitude': latitude,
        'longitude': longitude,
      }),
    );
  }

  Future<List<Food>> getAllFoods() async {
    final prefs = await _prefs;
    final jsonString = prefs.getString(_foodsKey);

    if (jsonString == null || jsonString.isEmpty) {
      await prefs.setString(
        _foodsKey,
        jsonEncode(defaultFoods.map((food) => food.toMap()).toList()),
      );
      return List<Food>.from(defaultFoods);
    }

    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded
        .map((item) => Food.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _saveAllFoods(List<Food> foods) async {
    final prefs = await _prefs;
    await prefs.setString(
      _foodsKey,
      jsonEncode(foods.map((food) => food.toMap()).toList()),
    );
  }

  Future<String> addFood(Food food) async {
    final foods = await getAllFoods();
    final foodId = food.id ?? DateTime.now().millisecondsSinceEpoch.toString();

    foods.add(
      food.copyWith(
        id: foodId,
      ),
    );

    await _saveAllFoods(foods);
    return foodId;
  }

  Future<void> updateFood(Food updatedFood) async {
    final foods = await getAllFoods();
    final index = foods.indexWhere((food) => food.id == updatedFood.id);

    if (index == -1) {
      return;
    }

    foods[index] = updatedFood;
    await _saveAllFoods(foods);
  }

  Future<void> deleteFood(String foodId) async {
    final foods = await getAllFoods();
    foods.removeWhere((food) => food.id == foodId);
    await _saveAllFoods(foods);
  }

  Future<bool> getIsLoggedIn() async {
    final prefs = await _prefs;
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    final currentUserEmail = prefs.getString(_currentUserEmailKey);
    final currentUserRole = prefs.getString(_currentUserRoleKey);
    return isLoggedIn &&
        currentUserEmail != null &&
        currentUserEmail.isNotEmpty &&
        currentUserRole != null &&
        currentUserRole.isNotEmpty;
  }

  Future<void> logout() async {
    final prefs = await _prefs;
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_currentUserEmailKey);
    await prefs.remove(_currentUserRoleKey);
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = await _getAccounts();
    final alreadyExists = accounts.any(
      (account) =>
          (account['email'] ?? '').toString() == normalizedEmail &&
          (account['role'] ?? 'customer').toString() == role,
    );

    if (alreadyExists) {
      return false;
    }

    accounts.add({
      'name': name.trim().isEmpty ? 'Foodie User' : name.trim(),
      'email': normalizedEmail,
      'password': password,
      'provider': 'local',
      'role': role,
    });

    await _saveAccounts(accounts);
    await _setCurrentSession(normalizedEmail, role);
    await saveProfileData(
      name: name.trim().isEmpty ? 'Foodie User' : name.trim(),
      email: normalizedEmail,
    );
    await saveDeliveryData(
      mode: 'location',
      address: 'DIU Campus, Dhaka, Bangladesh',
      locationAddress: 'DIU Campus, Dhaka, Bangladesh',
      latitude: 23.87736,
      longitude: 90.32051,
    );
    return true;
  }

  Future<bool> signIn({
    required String email,
    required String password,
    required String role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = await _getAccounts();

    Map<String, dynamic>? matchedAccount;
    for (final account in accounts) {
      final savedEmail =
          (account['email'] ?? '').toString().trim().toLowerCase();
      final savedPassword = (account['password'] ?? '').toString();
      final savedRole = (account['role'] ?? 'customer').toString();

      if (savedEmail == normalizedEmail &&
          savedPassword == password &&
          savedRole == role) {
        matchedAccount = account;
        break;
      }
    }

    if (matchedAccount == null) {
      return false;
    }

    await _setCurrentSession(normalizedEmail, role);

    final existingProfile = await _getCurrentString(_profileKey);
    if (existingProfile == null || existingProfile.isEmpty) {
      await saveProfileData(
        name: (matchedAccount['name'] ?? 'Foodie User').toString(),
        email: normalizedEmail,
      );
    }

    final existingDelivery = await _getCurrentString(_deliveryKey);
    if (existingDelivery == null || existingDelivery.isEmpty) {
      await saveDeliveryData(
        mode: 'location',
        address: 'DIU Campus, Dhaka, Bangladesh',
        locationAddress: 'DIU Campus, Dhaka, Bangladesh',
        latitude: 23.87736,
        longitude: 90.32051,
      );
    }

    return true;
  }

  Future<bool> signInWithGoogle({
    String? email,
    String role = 'customer',
  }) async {
    final accounts = await _getAccounts();
    final normalizedEmail = (email ?? '').trim().toLowerCase();
    Map<String, dynamic>? matchedAccount;

    if (normalizedEmail.isNotEmpty) {
      for (final account in accounts) {
        if ((account['email'] ?? '').toString() == normalizedEmail &&
            (account['role'] ?? 'customer').toString() == role) {
          matchedAccount = account;
          break;
        }
      }
    }

    if (matchedAccount == null) {
      final randomId = DateTime.now().millisecondsSinceEpoch.toString();
      final googleEmail = normalizedEmail.isEmpty
          ? 'google_user_$randomId@gmail.com'
          : normalizedEmail;

      matchedAccount = {
        'name': 'Google User',
        'email': googleEmail,
        'password': '',
        'provider': 'google',
        'role': role,
      };
      accounts.add(matchedAccount);
      await _saveAccounts(accounts);
    }

    final userEmail = (matchedAccount['email'] ?? '').toString();
    await _setCurrentSession(userEmail, role);

    final existingProfile = await _getCurrentString(_profileKey);
    if (existingProfile == null || existingProfile.isEmpty) {
      await saveProfileData(
        name: (matchedAccount['name'] ?? 'Google User').toString(),
        email: userEmail,
      );
    }

    final existingDelivery = await _getCurrentString(_deliveryKey);
    if (existingDelivery == null || existingDelivery.isEmpty) {
      await saveDeliveryData(
        mode: 'location',
        address: 'DIU Campus, Dhaka, Bangladesh',
        locationAddress: 'DIU Campus, Dhaka, Bangladesh',
        latitude: 23.87736,
        longitude: 90.32051,
      );
    }

    return true;
  }

  Future<List<Map<String, dynamic>>> getMockGoogleUsers({
    String? role,
  }) async {
    final accounts = await _getAccounts();
    return accounts
        .where(
          (account) =>
              (account['provider'] ?? '').toString() == 'google' &&
              (role == null ||
                  (account['role'] ?? 'customer').toString() == role),
        )
        .toList();
  }
}
