import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

// ========================================================================
//  MAIN
// ========================================================================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(OrderAdapter());
  Hive.registerAdapter(OrderItemAdapter());
  Hive.registerAdapter(CartItemAdapter());
  Hive.registerAdapter(FavoriteItemAdapter());
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(StoreSettingsAdapter());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Ayan Electronics',
        theme: ThemeData(
          primarySwatch: Colors.green,
          useMaterial3: true,
        ),
        home: const OnboardingScreen(),
        routes: {
          '/role': (context) => const RoleSelectionScreen(),
          '/customer-login': (context) => const CustomerLoginScreen(),
          '/customer-register': (context) => const CustomerRegisterScreen(),
          '/owner-login': (context) => const OwnerLoginScreen(),
          '/home': (context) => const HomeScreen(),
          '/owner': (context) => const OwnerDashboardScreen(),
          '/product-detail': (context) => const ProductDetailScreen(),
          '/cart': (context) => const CartScreen(),
          '/checkout': (context) => const CheckoutScreen(),
          '/orders': (context) => const OrdersScreen(),
          '/favorites': (context) => const FavoritesScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/analytics': (context) => const AnalyticsScreen(),
          '/business': (context) => const BusinessInfoScreen(),
          '/products': (context) => const ProductsScreen(),
        },
      ),
    );
  }
}

// ========================================================================
//  MODELS & HIVE ADAPTERS (unchanged)
// ========================================================================

@HiveType(typeId: 0)
class Product {
  @HiveField(0)
  final String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String description;
  @HiveField(3)
  double price;
  @HiveField(4)
  String category;
  @HiveField(5)
  String imagePath;
  @HiveField(6)
  int stock;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imagePath,
    this.stock = 0,
  });
}

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 0;

  @override
  Product read(BinaryReader reader) {
    return Product(
      id: reader.readString(),
      name: reader.readString(),
      description: reader.readString(),
      price: reader.readDouble(),
      category: reader.readString(),
      imagePath: reader.readString(),
      stock: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.description);
    writer.writeDouble(obj.price);
    writer.writeString(obj.category);
    writer.writeString(obj.imagePath);
    writer.writeInt(obj.stock);
  }
}

@HiveType(typeId: 1)
class OrderItem {
  @HiveField(0)
  final String productId;
  @HiveField(1)
  final int quantity;
  @HiveField(2)
  final double price;

  OrderItem({required this.productId, required this.quantity, required this.price});
}

class OrderItemAdapter extends TypeAdapter<OrderItem> {
  @override
  final int typeId = 1;

  @override
  OrderItem read(BinaryReader reader) {
    return OrderItem(
      productId: reader.readString(),
      quantity: reader.readInt(),
      price: reader.readDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, OrderItem obj) {
    writer.writeString(obj.productId);
    writer.writeInt(obj.quantity);
    writer.writeDouble(obj.price);
  }
}

@HiveType(typeId: 2)
class Order {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String customerUsername;
  @HiveField(2)
  final List<OrderItem> items;
  @HiveField(3)
  final double total;
  @HiveField(4)
  final DateTime createdAt;
  @HiveField(5)
  String status;
  @HiveField(6)
  String? paymentScreenshotPath;
  @HiveField(7)
  String shippingAddress;
  @HiveField(8)
  String? notes;
  @HiveField(9)
  String customerPhone;

  Order({
    required this.id,
    required this.customerUsername,
    required this.items,
    required this.total,
    required this.createdAt,
    this.status = 'pending',
    this.paymentScreenshotPath,
    required this.shippingAddress,
    this.notes,
    required this.customerPhone,
  });
}

class OrderAdapter extends TypeAdapter<Order> {
  @override
  final int typeId = 2;

  @override
  Order read(BinaryReader reader) {
    return Order(
      id: reader.readString(),
      customerUsername: reader.readString(),
      items: reader.readList().cast<OrderItem>(),
      total: reader.readDouble(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      status: reader.readString(),
      paymentScreenshotPath: reader.readString(),
      shippingAddress: reader.readString(),
      notes: reader.readString(),
      customerPhone: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, Order obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.customerUsername);
    writer.writeList(obj.items);
    writer.writeDouble(obj.total);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeString(obj.status);
    writer.writeString(obj.paymentScreenshotPath ?? '');
    writer.writeString(obj.shippingAddress);
    writer.writeString(obj.notes ?? '');
    writer.writeString(obj.customerPhone);
  }
}

@HiveType(typeId: 3)
class CartItem {
  @HiveField(0)
  final String productId;
  @HiveField(1)
  int quantity;

  CartItem({required this.productId, this.quantity = 1});
}

class CartItemAdapter extends TypeAdapter<CartItem> {
  @override
  final int typeId = 3;

  @override
  CartItem read(BinaryReader reader) {
    return CartItem(
      productId: reader.readString(),
      quantity: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, CartItem obj) {
    writer.writeString(obj.productId);
    writer.writeInt(obj.quantity);
  }
}

@HiveType(typeId: 4)
class FavoriteItem {
  @HiveField(0)
  final String productId;

  FavoriteItem({required this.productId});
}

class FavoriteItemAdapter extends TypeAdapter<FavoriteItem> {
  @override
  final int typeId = 4;

  @override
  FavoriteItem read(BinaryReader reader) {
    return FavoriteItem(productId: reader.readString());
  }

  @override
  void write(BinaryWriter writer, FavoriteItem obj) {
    writer.writeString(obj.productId);
  }
}

@HiveType(typeId: 5)
class User {
  @HiveField(0)
  final String username;
  @HiveField(1)
  String password;
  @HiveField(2)
  final String role;
  @HiveField(3)
  String? photoPath;

  User({
    required this.username,
    required this.password,
    this.role = 'customer',
    this.photoPath,
  });
}

class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 5;

  @override
  User read(BinaryReader reader) {
    return User(
      username: reader.readString(),
      password: reader.readString(),
      role: reader.readString(),
      photoPath: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer.writeString(obj.username);
    writer.writeString(obj.password);
    writer.writeString(obj.role);
    writer.writeString(obj.photoPath ?? '');
  }
}

@HiveType(typeId: 6)
class StoreSettings {
  @HiveField(0)
  String storeName;
  @HiveField(1)
  String bankName;
  @HiveField(2)
  String accountTitle;
  @HiveField(3)
  String iban;

  StoreSettings({
    this.storeName = 'Ayan Electronics',
    this.bankName = 'Meezan Bank',
    this.accountTitle = 'Ayan Electronics',
    this.iban = 'PK1234567890',
  });
}

class StoreSettingsAdapter extends TypeAdapter<StoreSettings> {
  @override
  final int typeId = 6;

  @override
  StoreSettings read(BinaryReader reader) {
    return StoreSettings(
      storeName: reader.readString(),
      bankName: reader.readString(),
      accountTitle: reader.readString(),
      iban: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, StoreSettings obj) {
    writer.writeString(obj.storeName);
    writer.writeString(obj.bankName);
    writer.writeString(obj.accountTitle);
    writer.writeString(obj.iban);
  }
}

// ========================================================================
//  APP STATE (with all fixes)
// ========================================================================

class AppState extends ChangeNotifier {
  static const String ownerUsername = 'ayan_yameen';
  static const String ownerPassword = 'ayan123yameen@';

  bool isLoggedIn = false;
  User? currentUser;
  Box<User>? userBox;
  Box<Product>? productBox;
  Box<Order>? orderBox;
  Box<CartItem>? cartBox;
  Box<FavoriteItem>? favoriteBox;
  Box<StoreSettings>? settingsBox;
  StoreSettings? storeSettings;

  List<Product> products = [];
  List<Order> orders = [];
  List<CartItem> cartItems = [];
  List<FavoriteItem> favoriteItems = [];

  // ---------- HELPER: ensure boxes are open ----------
  Future<void> _ensureBoxes() async {
    userBox ??= await Hive.openBox<User>('users');
    productBox ??= await Hive.openBox<Product>('products');
    orderBox ??= await Hive.openBox<Order>('orders');
    cartBox ??= await Hive.openBox<CartItem>('cart');
    favoriteBox ??= await Hive.openBox<FavoriteItem>('favorites');
    settingsBox ??= await Hive.openBox<StoreSettings>('storeSettings');
  }

  // ---------- INIT ----------
  Future<void> init() async {
    await _ensureBoxes();
    // Load store settings
    storeSettings = settingsBox!.get('settings');
    if (storeSettings == null) {
      storeSettings = StoreSettings();
      await settingsBox!.put('settings', storeSettings!);
    }
    // Load sample products if none
    products = productBox!.values.toList();
    if (products.isEmpty) {
      await _addSampleProducts();
    }
    orders = orderBox!.values.toList();

    // Open auth box for login state
    final authBox = await Hive.openBox('settings');
    final lastUser = authBox.get('lastUser');
    if (lastUser != null && userBox!.containsKey(lastUser)) {
      currentUser = userBox!.get(lastUser);
      isLoggedIn = true;
      await loadCart();
      await loadFavorites();
    } else {
      isLoggedIn = false;
    }
    notifyListeners();
  }

  Future<void> loadUserData() async {
    if (currentUser == null) return;
    await _ensureBoxes();
    await loadCart();
    await loadFavorites();
    notifyListeners();
  }

  Future<void> _addSampleProducts() async {
    final sampleProducts = [
      Product(
        id: 'p1',
        name: 'Arduino Uno R3',
        description: 'Official Arduino Uno R3 with USB cable.',
        price: 1500,
        category: 'Microcontrollers',
        imagePath: 'assets/images/slide_show_1.png',
        stock: 10,
      ),
      Product(
        id: 'p2',
        name: 'Arduino Nano',
        description: 'Small Arduino board for compact projects.',
        price: 1200,
        category: 'Microcontrollers',
        imagePath: 'assets/images/slide_show_2.png',
        stock: 8,
      ),
      Product(
        id: 'p3',
        name: 'Resistor Pack',
        description: 'Assorted resistors (1/4W) for prototyping.',
        price: 200,
        category: 'Resistors',
        imagePath: 'assets/images/slide_show_3.png',
        stock: 20,
      ),
      Product(
        id: 'p4',
        name: 'IC 555 Timer',
        description: 'Popular timer IC for various projects.',
        price: 80,
        category: 'ICs',
        imagePath: 'assets/images/slide_show_4.png',
        stock: 15,
      ),
    ];
    for (var p in sampleProducts) {
      await productBox!.put(p.id, p);
    }
    products = productBox!.values.toList();
    notifyListeners();
  }

  // ---------- AUTH ----------
  Future<bool> registerCustomer(String username, String password) async {
    await _ensureBoxes();
    if (userBox!.containsKey(username)) return false;
    final user = User(username: username, password: password, role: 'customer');
    await userBox!.put(username, user);
    currentUser = user;
    isLoggedIn = true;
    final authBox = await Hive.openBox('settings');
    await authBox.put('lastUser', username);
    await loadCart();
    await loadFavorites();
    notifyListeners();
    return true;
  }

  Future<bool> loginCustomer(String username, String password) async {
    await _ensureBoxes();
    final trimmedUsername = username.trim();
    final trimmedPassword = password.trim();
    if (!userBox!.containsKey(trimmedUsername)) return false;
    final user = userBox!.get(trimmedUsername);
    if (user != null && user.password == trimmedPassword && user.role == 'customer') {
      currentUser = user;
      isLoggedIn = true;
      final authBox = await Hive.openBox('settings');
      await authBox.put('lastUser', trimmedUsername);
      await loadCart();
      await loadFavorites();
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> loginOwner(String username, String password) async {
    await _ensureBoxes();
    if (username == ownerUsername && password == ownerPassword) {
      final owner = User(username: username, password: password, role: 'owner');
      if (!userBox!.containsKey(username)) {
        await userBox!.put(username, owner);
      }
      currentUser = userBox!.get(username);
      isLoggedIn = true;
      final authBox = await Hive.openBox('settings');
      await authBox.put('lastUser', username);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    isLoggedIn = false;
    currentUser = null;
    cartItems = [];
    favoriteItems = [];
    final authBox = await Hive.openBox('settings');
    await authBox.delete('lastUser');
    notifyListeners();
  }

  // ---------- PROFILE PHOTO ----------
  Future<void> updateProfilePhoto(String? path) async {
    if (currentUser != null) {
      await _ensureBoxes();
      currentUser!.photoPath = path;
      await userBox!.put(currentUser!.username, currentUser!);
      notifyListeners();
    }
  }

  // ---------- GET USER BY USERNAME (for owner to see customer photo) ----------
  User? getUserByUsername(String username) {
    return userBox?.get(username);
  }

  // ---------- CART ----------
  Future<void> loadCart() async {
    if (currentUser == null) return;
    final key = 'cart_${currentUser!.username}';
    final box = await Hive.openBox<CartItem>(key);
    cartItems = box.values.toList();
    notifyListeners();
  }

  Future<void> addToCart(String productId, int quantity) async {
    await _ensureBoxes();
    final key = 'cart_${currentUser!.username}';
    final box = await Hive.openBox<CartItem>(key);
    final existing = cartItems.firstWhere((c) => c.productId == productId, orElse: () => CartItem(productId: productId, quantity: 0));
    if (existing.quantity > 0) {
      existing.quantity += quantity;
      await box.put(productId, existing);
    } else {
      final newItem = CartItem(productId: productId, quantity: quantity);
      await box.put(productId, newItem);
      cartItems.add(newItem);
    }
    notifyListeners();
  }

  Future<void> updateCartQuantity(String productId, int quantity) async {
    await _ensureBoxes();
    final key = 'cart_${currentUser!.username}';
    final box = await Hive.openBox<CartItem>(key);
    final item = cartItems.firstWhere((c) => c.productId == productId);
    if (quantity <= 0) {
      await box.delete(productId);
      cartItems.remove(item);
    } else {
      item.quantity = quantity;
      await box.put(productId, item);
    }
    notifyListeners();
  }

  Future<void> clearCart() async {
    if (currentUser == null) return;
    final key = 'cart_${currentUser!.username}';
    final box = await Hive.openBox<CartItem>(key);
    await box.clear();
    cartItems = [];
    notifyListeners();
  }

  // ---------- FAVORITES ----------
  Future<void> loadFavorites() async {
    if (currentUser == null) return;
    final key = 'fav_${currentUser!.username}';
    final box = await Hive.openBox<FavoriteItem>(key);
    favoriteItems = box.values.toList();
    notifyListeners();
  }

  Future<void> toggleFavorite(String productId) async {
    await _ensureBoxes();
    final key = 'fav_${currentUser!.username}';
    final box = await Hive.openBox<FavoriteItem>(key);
    final existing = favoriteItems.firstWhere((f) => f.productId == productId, orElse: () => FavoriteItem(productId: ''));
    if (existing.productId.isNotEmpty) {
      await box.delete(productId);
      favoriteItems.remove(existing);
    } else {
      final newFav = FavoriteItem(productId: productId);
      await box.put(productId, newFav);
      favoriteItems.add(newFav);
    }
    notifyListeners();
  }

  bool isFavorite(String productId) {
    return favoriteItems.any((f) => f.productId == productId);
  }

  // ---------- PRODUCTS ----------
  Future<void> addProduct(Product product) async {
    await _ensureBoxes();
    await productBox!.put(product.id, product);
    products.add(product);
    notifyListeners();
  }

  Future<void> updateProduct(Product product) async {
    await _ensureBoxes();
    await productBox!.put(product.id, product);
    final index = products.indexWhere((p) => p.id == product.id);
    if (index != -1) products[index] = product;
    notifyListeners();
  }

  Future<void> deleteProduct(String id) async {
    await _ensureBoxes();
    await productBox!.delete(id);
    products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  // ---------- ORDERS ----------
  Future<void> placeOrder(Order order) async {
    await _ensureBoxes();
    await orderBox!.put(order.id, order);
    orders.add(order);
    await clearCart();
    notifyListeners();
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _ensureBoxes();
    final index = orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      orders[index].status = newStatus;
      await orderBox!.put(orderId, orders[index]);
      notifyListeners();
    }
  }

  // ---------- STORE SETTINGS ----------
  Future<void> updateStoreSettings(StoreSettings settings) async {
    await _ensureBoxes();
    storeSettings = settings;
    await settingsBox!.put('settings', settings);
    notifyListeners();
  }

  // ---------- HELPERS ----------
  Product? getProductById(String id) {
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Order> getCustomerOrders(String username) {
    return orders.where((o) => o.customerUsername == username).toList();
  }

  double getCartTotal() {
    double total = 0;
    for (var item in cartItems) {
      final product = getProductById(item.productId);
      if (product != null) {
        total += product.price * item.quantity;
      }
    }
    return total;
  }
}

// ========================================================================
//  ONBOARDING (with watermark)
// ========================================================================

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<OnboardingSlide> slides = [
    OnboardingSlide(
      image: 'assets/images/slide_show_1.png',
      title: 'Welcome to Ayan Electronics',
      description: 'Your one-stop shop for quality electronics and trusted service.',
    ),
    OnboardingSlide(
      image: 'assets/images/slide_show_2.png',
      title: 'Wide Range of Products',
      description: 'Discover the latest and best electronics parts and accessories.',
    ),
    OnboardingSlide(
      image: 'assets/images/slide_show_3.png',
      title: 'Secure & Easy Shopping',
      description: 'Add to cart, checkout, and upload payment securely.',
    ),
    OnboardingSlide(
      image: 'assets/images/slide_show_4.png',
      title: 'Track Your Orders',
      description: 'Ship delivered with your order status and delivery tracking.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemCount: slides.length,
              itemBuilder: (ctx, i) {
                final slide = slides[i];
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(slide.image, height: 250, width: double.infinity, fit: BoxFit.cover),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        slide.title,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        slide.description,
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(slides.length, (i) {
              return Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentPage == i ? Colors.green : Colors.grey.shade300,
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ElevatedButton(
              onPressed: () {
                if (_currentPage == slides.length - 1) {
                  Navigator.pushReplacementNamed(context, '/role');
                } else {
                  _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                }
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: Text(_currentPage == slides.length - 1 ? 'Get Started' : 'Next'),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Built with ❤️ by Awais Laal',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class OnboardingSlide {
  final String image;
  final String title;
  final String description;

  OnboardingSlide({required this.image, required this.title, required this.description});
}

// ========================================================================
//  ROLE SELECTION
// ========================================================================

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome Back')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/icon.png', height: 100),
            const SizedBox(height: 20),
            const Text('Please choose your role to continue.', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 40),
            Card(
              elevation: 4,
              child: ListTile(
                leading: const Icon(Icons.person, color: Colors.green),
                title: const Text('Customer'),
                subtitle: const Text('Shop and buy products.'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.pushNamed(context, '/customer-login');
                },
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: Colors.orange),
                title: const Text('Owner'),
                subtitle: const Text('Manage products and orders.'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.pushNamed(context, '/owner-login');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================================================
//  CUSTOMER LOGIN (fixed overflow)
// ========================================================================

class CustomerLoginScreen extends StatefulWidget {
  const CustomerLoginScreen({super.key});

  @override
  State<CustomerLoginScreen> createState() => _CustomerLoginScreenState();
}

class _CustomerLoginScreenState extends State<CustomerLoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 40,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/icon.png', height: 80),
                const SizedBox(height: 16),
                const Text('Welcome Back!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const Text('Login to continue shopping', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 40),
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () async {
                            final user = _usernameController.text.trim();
                            final pass = _passwordController.text.trim();
                            if (user.isEmpty || pass.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please fill all fields')),
                              );
                              return;
                            }
                            final success = await appState.loginCustomer(user, pass);
                            if (success) {
                              Navigator.pushReplacementNamed(context, '/home');
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Invalid credentials')),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text('Login'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?"),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/customer-register');
                      },
                      child: const Text('Register'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ========================================================================
//  CUSTOMER REGISTER
// ========================================================================

class CustomerRegisterScreen extends StatefulWidget {
  const CustomerRegisterScreen({super.key});

  @override
  State<CustomerRegisterScreen> createState() => _CustomerRegisterScreenState();
}

class _CustomerRegisterScreenState extends State<CustomerRegisterScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 30,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/icon.png', height: 80),
                const SizedBox(height: 16),
                const Text('Create Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const Text('Join and manage your finances', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 30),
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _confirmController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: Icon(Icons.lock_outline),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () async {
                            final user = _usernameController.text.trim();
                            final pass = _passwordController.text.trim();
                            final confirm = _confirmController.text.trim();
                            if (user.isEmpty || pass.isEmpty || confirm.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please fill all fields')),
                              );
                              return;
                            }
                            if (pass != confirm) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Passwords do not match')),
                              );
                              return;
                            }
                            final success = await appState.registerCustomer(user, pass);
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Registration successful!')),
                              );
                              Navigator.pushReplacementNamed(context, '/home');
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Username already exists')),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text('Register'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account?'),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/customer-login');
                      },
                      child: const Text('Login'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ========================================================================
//  OWNER LOGIN
// ========================================================================

class OwnerLoginScreen extends StatefulWidget {
  const OwnerLoginScreen({super.key});

  @override
  State<OwnerLoginScreen> createState() => _OwnerLoginScreenState();
}

class _OwnerLoginScreenState extends State<OwnerLoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.orange.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 40,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.admin_panel_settings, size: 80, color: Colors.orange),
                const SizedBox(height: 16),
                const Text('Owner Access', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const Text('Login to manage your store', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 40),
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () async {
                            final user = _usernameController.text.trim();
                            final pass = _passwordController.text.trim();
                            if (user.isEmpty || pass.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please fill all fields')),
                              );
                              return;
                            }
                            final success = await appState.loginOwner(user, pass);
                            if (success) {
                              Navigator.pushReplacementNamed(context, '/owner');
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Invalid credentials')),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text('Login'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ========================================================================
//  CUSTOMER HOME SCREEN (with 7 tabs)
// ========================================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _selectedIndex = index),
        children: const [
          CustomerHomePage(),
          ProductsScreen(),
          CartScreen(),
          FavoritesScreen(),
          OrdersScreen(),
          AnalyticsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.shop), label: 'Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// ---------- Customer Home Page ----------
class CustomerHomePage extends StatelessWidget {
  const CustomerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final products = appState.products;
    final featured = products.take(4).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayan Electronics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(context: context, delegate: ProductSearchDelegate());
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.pushNamed(context, '/business');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: AssetImage('assets/images/hero_section_background.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Best Quality Electronics Parts',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Text('For Your Projects', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Shop Now'),
            ),
            const SizedBox(height: 16),
            const Text('Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              children: ['Microcontrollers', 'Resistors', 'ICs', 'Capacitors'].map((cat) {
                return Card(
                  child: Center(
                    child: Text(cat, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Popular Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: featured.length,
              itemBuilder: (ctx, i) {
                final product = featured[i];
                return ProductCard(product: product);
              },
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              child: InkWell(
                onTap: () {
                  Navigator.pushNamed(context, '/business');
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.store, color: Colors.green),
                          const SizedBox(width: 8),
                          const Text(
                            'Ayan Electronics',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'City Plaza, Traffic Chowk, Jampur',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Electronics • UPS • Invertor • Solar • Convertor • AC',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Wholesaler & Repair',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'All in Stock!',
                        style: TextStyle(fontSize: 13, color: Colors.green, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Owner: Yameen Lashari',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Text(
                        'Developer: Awais Laal',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Tap for more details →',
                          style: TextStyle(fontSize: 12, color: Colors.blue),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'Built with ❤️ by Awais Laal',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ========================================================================
//  PRODUCTS SCREEN (with search)
// ========================================================================

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final allProducts = appState.products;
    final filteredProducts = _searchQuery.isEmpty
        ? allProducts
        : allProducts.where((p) =>
            p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.category.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // Filter by category (simple)
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: const InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: filteredProducts.isEmpty
                ? const Center(child: Text('No products found'))
                : GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (ctx, i) {
                      return ProductCard(product: filteredProducts[i]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ========================================================================
//  CART SCREEN
// ========================================================================

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final cart = appState.cartItems;
    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cart')),
        body: const Center(child: Text('Your cart is empty')),
      );
    }
    final total = appState.getCartTotal();

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cart.length,
              itemBuilder: (ctx, i) {
                final item = cart[i];
                final product = appState.getProductById(item.productId);
                if (product == null) return const SizedBox.shrink();
                final isAsset = product.imagePath.startsWith('assets/');
                return ListTile(
                  leading: isAsset
                      ? Image.asset(product.imagePath, width: 50, height: 50, fit: BoxFit.cover)
                      : Image.file(File(product.imagePath), width: 50, height: 50, fit: BoxFit.cover),
                  title: Text(product.name),
                  subtitle: Text('PKR ${product.price} x ${item.quantity}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          appState.updateCartQuantity(item.productId, item.quantity - 1);
                        },
                      ),
                      Text('${item.quantity}'),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          appState.updateCartQuantity(item.productId, item.quantity + 1);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total: PKR ${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ElevatedButton(
                  onPressed: total > 0 ? () {
                    Navigator.pushNamed(context, '/checkout');
                  } : null,
                  child: const Text('Proceed to Checkout'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ========================================================================
//  FAVORITES SCREEN
// ========================================================================

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final favorites = appState.favoriteItems;
    final products = favorites.map((f) => appState.getProductById(f.productId)).where((p) => p != null).cast<Product>().toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: products.isEmpty
          ? const Center(child: Text('No favorites yet'))
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: products.length,
              itemBuilder: (ctx, i) {
                return ProductCard(product: products[i]);
              },
            ),
    );
  }
}

// ========================================================================
//  ORDERS SCREEN (with phone)
// ========================================================================

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final orders = appState.getCustomerOrders(appState.currentUser!.username);

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders.isEmpty
          ? const Center(child: Text('No orders placed yet'))
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (ctx, i) {
                final order = orders[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text('Order #${order.id.substring(0, 6)}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total: PKR ${order.total.toStringAsFixed(2)} - Status: ${order.status}'),
                        Text('Placed: ${DateFormat.yMMMd().format(order.createdAt)}'),
                      ],
                    ),
                    trailing: Icon(
                      order.status == 'delivered' ? Icons.check_circle : Icons.pending,
                      color: order.status == 'delivered' ? Colors.green : Colors.orange,
                    ),
                    onTap: () {
                      _showOrderDetail(context, order, appState);
                    },
                  ),
                );
              },
            ),
    );
  }

  void _showOrderDetail(BuildContext context, Order order, AppState appState) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Order #${order.id.substring(0, 6)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${order.status}'),
            const SizedBox(height: 8),
            Text('Total: PKR ${order.total.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            Text('Address: ${order.shippingAddress}'),
            Text('Phone: ${order.customerPhone}'),
            const SizedBox(height: 8),
            if (order.paymentScreenshotPath != null)
              Text('Payment Screenshot: Tap to view', style: const TextStyle(color: Colors.blue)),
            const SizedBox(height: 8),
            const Text('Items:'),
            ...order.items.map((item) {
              final product = appState.getProductById(item.productId);
              return Text('  ${product?.name ?? 'Unknown'} x ${item.quantity} = PKR ${(item.price * item.quantity).toStringAsFixed(2)}');
            }).toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

// ========================================================================
//  PRODUCT CARD
// ========================================================================

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isFav = appState.isFavorite(product.id);
    final isAsset = product.imagePath.startsWith('assets/');

    return Card(
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/product-detail', arguments: product.id);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: isAsset
                  ? Image.asset(product.imagePath, fit: BoxFit.cover, width: double.infinity)
                  : Image.file(File(product.imagePath), fit: BoxFit.cover, width: double.infinity),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('PKR ${product.price}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : null),
                        onPressed: () {
                          appState.toggleFavorite(product.id);
                        },
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.add_shopping_cart),
                        onPressed: () {
                          appState.addToCart(product.id, 1);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Added ${product.name} to cart')),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================================================
//  PRODUCT DETAIL
// ========================================================================

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productId = ModalRoute.of(context)!.settings.arguments as String;
    final appState = Provider.of<AppState>(context);
    final product = appState.getProductById(productId);
    if (product == null) return const Scaffold(body: Center(child: Text('Product not found')));

    final isAsset = product.imagePath.startsWith('assets/');

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isAsset
                ? Image.asset(product.imagePath, height: 200, width: double.infinity, fit: BoxFit.cover)
                : Image.file(File(product.imagePath), height: 200, width: double.infinity, fit: BoxFit.cover),
            const SizedBox(height: 16),
            Text(product.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text('Category: ${product.category}'),
            Text('Price: PKR ${product.price}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(product.description),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      appState.addToCart(product.id, 1);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Added ${product.name} to cart')),
                      );
                    },
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Add to Cart'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      appState.addToCart(product.id, 1);
                      Navigator.pushNamed(context, '/cart');
                    },
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('Buy Now'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================================================
//  CHECKOUT (with phone number, fixed null settings)
// ========================================================================

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String? _screenshotPath;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final total = appState.getCartTotal();

    if (total <= 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const Center(child: Text('Your cart is empty. Add items to checkout.')),
      );
    }

    // Safely get store settings with fallback
    final settings = appState.storeSettings ?? StoreSettings();

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Shipping Address', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Full Address'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              const Text('Contact Number', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone Number'),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              const Text('Payment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('Total Amount: PKR ${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Card(
                color: Colors.grey.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Seller Account Details:', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('Bank: ${settings.bankName}'),
                      Text('Account Title: ${settings.accountTitle}'),
                      Text('IBAN: ${settings.iban}'),
                      Text('Amount: PKR ${total.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Upload Payment Screenshot', style: TextStyle(fontSize: 16)),
              Row(
                children: [
                  Expanded(
                    child: _screenshotPath == null
                        ? const Text('No screenshot selected')
                        : Text('File: ${_screenshotPath!.split('/').last}'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final picked = await picker.pickImage(source: ImageSource.gallery);
                      if (picked != null) {
                        final dir = await getApplicationDocumentsDirectory();
                        final path = '${dir.path}/payment_${DateTime.now().millisecondsSinceEpoch}.jpg';
                        await File(path).create(recursive: true);
                        await File(picked.path).copy(path);
                        setState(() {
                          _screenshotPath = path;
                        });
                      }
                    },
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Note (Optional)'),
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: (_addressController.text.isNotEmpty && _phoneController.text.isNotEmpty && _screenshotPath != null)
                    ? () async {
                        final orderItems = appState.cartItems.map((item) {
                          final product = appState.getProductById(item.productId)!;
                          return OrderItem(
                            productId: item.productId,
                            quantity: item.quantity,
                            price: product.price,
                          );
                        }).toList();
                        final order = Order(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          customerUsername: appState.currentUser!.username,
                          items: orderItems,
                          total: total,
                          createdAt: DateTime.now(),
                          status: 'pending',
                          paymentScreenshotPath: _screenshotPath,
                          shippingAddress: _addressController.text.trim(),
                          notes: _notesController.text.trim(),
                          customerPhone: _phoneController.text.trim(),
                        );
                        await appState.placeOrder(order);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Order placed successfully!')),
                        );
                        Navigator.popUntil(context, (route) => route.isFirst);
                        Navigator.pushReplacementNamed(context, '/home');
                      }
                    : null,
                child: const Text('Submit Order'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ========================================================================
//  SEARCH DELEGATE
// ========================================================================

class ProductSearchDelegate extends SearchDelegate {
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final results = appState.products.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (ctx, i) {
        final product = results[i];
        return ListTile(
          title: Text(product.name),
          subtitle: Text('PKR ${product.price}'),
          onTap: () {
            close(context, null);
            Navigator.pushNamed(context, '/product-detail', arguments: product.id);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final results = appState.products.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (ctx, i) {
        final product = results[i];
        return ListTile(
          title: Text(product.name),
          subtitle: Text('PKR ${product.price}'),
          onTap: () {
            close(context, null);
            Navigator.pushNamed(context, '/product-detail', arguments: product.id);
          },
        );
      },
    );
  }
}

// ========================================================================
//  ANALYTICS SCREEN
// ========================================================================

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isOwner = appState.currentUser?.role == 'owner';
    final orders = isOwner ? appState.orders : appState.getCustomerOrders(appState.currentUser!.username);
    final products = appState.products;

    final totalSpent = orders.fold(0.0, (sum, o) => sum + o.total);
    final orderCount = orders.length;
    final pendingCount = orders.where((o) => o.status == 'pending').length;
    final deliveredCount = orders.where((o) => o.status == 'delivered').length;

    Map<String, int> categoryCount = {};
    for (var p in products) {
      categoryCount[p.category] = (categoryCount[p.category] ?? 0) + 1;
    }

    Map<String, int> statusCount = {
      'pending': orders.where((o) => o.status == 'pending').length,
      'paid': orders.where((o) => o.status == 'paid').length,
      'shipped': orders.where((o) => o.status == 'shipped').length,
      'delivered': orders.where((o) => o.status == 'delivered').length,
    };

    final statusColors = {
      'pending': Colors.orange,
      'paid': Colors.blue,
      'shipped': Colors.purple,
      'delivered': Colors.green,
    };

    return Scaffold(
      appBar: AppBar(title: Text(isOwner ? 'Store Analytics' : 'My Analytics')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildAnalyticCard('Total Orders', orderCount.toString(), Icons.list_alt, Colors.blue),
                _buildAnalyticCard('Total Spent', 'PKR ${totalSpent.toStringAsFixed(2)}', Icons.attach_money, Colors.green),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildAnalyticCard('Pending', pendingCount.toString(), Icons.pending, Colors.orange),
                _buildAnalyticCard('Delivered', deliveredCount.toString(), Icons.check_circle, Colors.green),
              ],
            ),
            const SizedBox(height: 20),

            const Text('Order Status Distribution', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (statusCount.values.every((v) => v == 0))
              const Center(child: Text('No data'))
            else
              _buildPieChart(statusCount, statusColors),
            const SizedBox(height: 20),

            if (isOwner) ...[
              const Text('Product Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (categoryCount.values.every((v) => v == 0))
                const Center(child: Text('No products'))
              else
                _buildPieChart(categoryCount, null),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart(Map<String, int> data, Map<String, Color>? colors) {
    final total = data.values.fold(0, (sum, v) => sum + v).toDouble();
    final entries = data.entries.toList();

    final defaultColors = [
      Colors.blue, Colors.red, Colors.green, Colors.orange,
      Colors.purple, Colors.teal, Colors.pink, Colors.indigo,
    ];

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 120,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ...entries.map((entry) {
                          final index = entries.indexOf(entry);
                          final startAngle = entries
                              .take(index)
                              .fold(0.0, (sum, e) => sum + (e.value / total));
                          final sweepAngle = entry.value / total;
                          return Container(
                            width: 100,
                            height: 100,
                            child: CustomPaint(
                              painter: PieSlicePainter(
                                startAngle: startAngle * 2 * 3.14159,
                                sweepAngle: sweepAngle * 2 * 3.14159,
                                color: colors != null
                                    ? colors[entry.key] ?? defaultColors[index % defaultColors.length]
                                    : defaultColors[index % defaultColors.length],
                              ),
                            ),
                          );
                        }).toList(),
                        Container(
                          width: 50,
                          height: 50,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${(total > 0 ? (entries.first.value / total * 100) : 0).toStringAsFixed(0)}%',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: entries.map((entry) {
                        final index = entries.indexOf(entry);
                        final color = colors != null
                            ? colors[entry.key] ?? defaultColors[index % defaultColors.length]
                            : defaultColors[index % defaultColors.length];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${entry.key} (${(entry.value / total * 100).toStringAsFixed(1)}%)',
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PieSlicePainter extends CustomPainter {
  final double startAngle;
  final double sweepAngle;
  final Color color;

  PieSlicePainter({
    required this.startAngle,
    required this.sweepAngle,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ========================================================================
//  PROFILE SCREEN (Customer & Owner – with photo upload)
// ========================================================================

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final user = appState.currentUser;
    if (user == null) return const Center(child: Text('Not logged in'));

    final isOwner = user.role == 'owner';

    return Scaffold(
      appBar: AppBar(title: Text(isOwner ? 'Owner Profile' : 'My Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: () async {
                final picker = ImagePicker();
                final picked = await picker.pickImage(source: ImageSource.gallery);
                if (picked != null) {
                  final dir = await getApplicationDocumentsDirectory();
                  final path = '${dir.path}/profile_${user.username}_${DateTime.now().millisecondsSinceEpoch}.jpg';
                  await File(path).create(recursive: true);
                  await File(picked.path).copy(path);
                  appState.updateProfilePhoto(path);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile photo updated!')),
                  );
                }
              },
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.green,
                backgroundImage: user.photoPath != null ? FileImage(File(user.photoPath!)) : null,
                child: user.photoPath == null
                    ? Icon(Icons.camera_alt, size: 30, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            Text('Tap to change photo', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 16),
            Text('${user.username}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            if (!isOwner) ...[
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Edit Profile'),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Edit profile coming soon')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Order History'),
                onTap: () {
                  Navigator.pushNamed(context, '/orders');
                },
              ),
            ],
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Provider.of<AppState>(context, listen: false).logout();
                          Navigator.popUntil(context, (route) => route.isFirst);
                          Navigator.pushReplacementNamed(context, '/role');
                        },
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================================================
//  BUSINESS INFO SCREEN
// ========================================================================

class BusinessInfoScreen extends StatelessWidget {
  const BusinessInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Ayan Electronics')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: AssetImage('assets/images/business_details.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ayan Electronics',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'City Plaza, Traffic Chowk, Jampur',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Electronics • UPS • Invertor • Solar • Convertor • AC',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Wholesaler & Repair',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'All products available in stock!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 16),
            const Text(
              'Business Owner: Yameen Lashari',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 4),
            const Text(
              'Developer: Awais Laal',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            const Text(
              'We are committed to providing high-quality electronics parts, complete repair services, and wholesale solutions for all your needs.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Built with ❤️ by Awais Laal',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========================================================================
//  OWNER DASHBOARD
// ========================================================================

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _selectedIndex = index),
        children: const [
          OwnerHomePage(),
          OwnerProductsScreen(),
          OwnerOrdersScreen(),
          OwnerAnalyticsScreen(),
          OwnerSettingsScreen(),
          OwnerProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Products'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// ---------- Owner Home Page ----------
class OwnerHomePage extends StatelessWidget {
  const OwnerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final totalOrders = appState.orders.length;
    final pendingOrders = appState.orders.where((o) => o.status == 'pending').length;
    final totalProducts = appState.products.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Owner Dashboard')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                _buildStatCard('Total Orders', totalOrders.toString(), Icons.list_alt, Colors.blue),
                _buildStatCard('Pending Orders', pendingOrders.toString(), Icons.pending, Colors.orange),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatCard('Total Products', totalProducts.toString(), Icons.inventory, Colors.green),
                _buildStatCard('', '', Icons.shopping_bag, Colors.purple),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Quick Actions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildActionCard(Icons.add, 'Add Product', () {
                  Navigator.pushNamed(context, '/owner-products');
                }),
                _buildActionCard(Icons.list_alt, 'Manage Orders', () {
                  Navigator.pushNamed(context, '/owner-orders');
                }),
                _buildActionCard(Icons.analytics, 'Analytics', () {
                  final state = context.findAncestorStateOfType<_OwnerDashboardScreenState>();
                  if (state != null) {
                    state._selectedIndex = 3;
                    state._pageController.animateToPage(3, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                  }
                }),
                _buildActionCard(Icons.settings, 'Settings', () {
                  final state = context.findAncestorStateOfType<_OwnerDashboardScreenState>();
                  if (state != null) {
                    state._selectedIndex = 4;
                    state._pageController.animateToPage(4, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                  }
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(IconData icon, String label, VoidCallback onTap) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Colors.green),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Owner Products ----------
class OwnerProductsScreen extends StatefulWidget {
  const OwnerProductsScreen({super.key});

  @override
  State<OwnerProductsScreen> createState() => _OwnerProductsScreenState();
}

class _OwnerProductsScreenState extends State<OwnerProductsScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _showAddEditProductDialog(context, null);
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: appState.products.length,
        itemBuilder: (ctx, i) {
          final product = appState.products[i];
          final isAsset = product.imagePath.startsWith('assets/');
          return ListTile(
            leading: isAsset
                ? Image.asset(product.imagePath, width: 50, height: 50, fit: BoxFit.cover)
                : Image.file(File(product.imagePath), width: 50, height: 50, fit: BoxFit.cover),
            title: Text(product.name),
            subtitle: Text('PKR ${product.price} - Stock: ${product.stock}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    _showAddEditProductDialog(context, product);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Product'),
                        content: Text('Delete "${product.name}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              appState.deleteProduct(product.id);
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${product.name} deleted')),
                              );
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAddEditProductDialog(BuildContext context, Product? existing) {
    final appState = Provider.of<AppState>(context, listen: false);
    final isEdit = existing != null;
    final TextEditingController nameCtrl = TextEditingController(text: existing?.name ?? '');
    final TextEditingController descCtrl = TextEditingController(text: existing?.description ?? '');
    final TextEditingController priceCtrl = TextEditingController(text: existing?.price.toString() ?? '');
    final TextEditingController stockCtrl = TextEditingController(text: existing?.stock.toString() ?? '0');
    final TextEditingController categoryCtrl = TextEditingController(text: existing?.category ?? '');
    String? imagePath = existing?.imagePath;

    Future<void> _pickImage() async {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final dir = await getApplicationDocumentsDirectory();
        final path = '${dir.path}/product_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await File(path).create(recursive: true);
        await File(picked.path).copy(path);
        setState(() {
          imagePath = path;
        });
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            title: Text(isEdit ? 'Edit Product' : 'Add Product'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: imagePath != null
                          ? (imagePath!.startsWith('assets/')
                              ? Image.asset(imagePath!, fit: BoxFit.cover)
                              : Image.file(File(imagePath!), fit: BoxFit.cover))
                          : const Center(child: Icon(Icons.camera_alt, size: 40)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Tap to select image', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price'),
                  ),
                  TextField(
                    controller: stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stock'),
                  ),
                  TextField(
                    controller: categoryCtrl,
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final desc = descCtrl.text.trim();
                  final price = double.tryParse(priceCtrl.text.trim());
                  final stock = int.tryParse(stockCtrl.text.trim()) ?? 0;
                  final category = categoryCtrl.text.trim();
                  if (name.isEmpty || desc.isEmpty || price == null || category.isEmpty || imagePath == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all fields and select an image')),
                    );
                    return;
                  }
                  if (isEdit) {
                    final updated = Product(
                      id: existing!.id,
                      name: name,
                      description: desc,
                      price: price,
                      category: category,
                      imagePath: imagePath!,
                      stock: stock,
                    );
                    appState.updateProduct(updated);
                  } else {
                    final newProduct = Product(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name,
                      description: desc,
                      price: price,
                      category: category,
                      imagePath: imagePath!,
                      stock: stock,
                    );
                    appState.addProduct(newProduct);
                  }
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isEdit ? 'Product updated' : 'Product added')),
                  );
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------- Owner Orders (with customer photo + zoomable screenshot) ----------
class OwnerOrdersScreen extends StatefulWidget {
  const OwnerOrdersScreen({super.key});

  @override
  State<OwnerOrdersScreen> createState() => _OwnerOrdersScreenState();
}

class _OwnerOrdersScreenState extends State<OwnerOrdersScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final orders = appState.orders;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Orders')),
      body: orders.isEmpty
          ? const Center(child: Text('No orders yet'))
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (ctx, i) {
                final order = orders[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text('Order #${order.id.substring(0, 6)} - ${order.customerUsername}'),
                    subtitle: Text('Total: PKR ${order.total.toStringAsFixed(2)} - Status: ${order.status}'),
                    trailing: DropdownButton<String>(
                      value: order.status,
                      items: const [
                        DropdownMenuItem(value: 'pending', child: Text('Pending')),
                        DropdownMenuItem(value: 'paid', child: Text('Paid')),
                        DropdownMenuItem(value: 'shipped', child: Text('Shipped')),
                        DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
                      ],
                      onChanged: (newStatus) {
                        if (newStatus != null) {
                          appState.updateOrderStatus(order.id, newStatus);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Order status updated to $newStatus')),
                          );
                        }
                      },
                    ),
                    onTap: () {
                      _showOrderDetail(context, order, appState);
                    },
                  ),
                );
              },
            ),
    );
  }

  void _showOrderDetail(BuildContext context, Order order, AppState appState) {
    // Get the customer user to show their photo
    final customer = appState.getUserByUsername(order.customerUsername);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Order #${order.id.substring(0, 6)}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer profile photo
              if (customer?.photoPath != null)
                Row(
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.green,
                      backgroundImage: FileImage(File(customer!.photoPath!)),
                    ),
                    const SizedBox(width: 12),
                    Text('Customer: ${order.customerUsername}'),
                  ],
                )
              else
                Text('Customer: ${order.customerUsername}'),
              const SizedBox(height: 8),
              Text('Phone: ${order.customerPhone}'),
              Text('Address: ${order.shippingAddress}'),
              Text('Status: ${order.status}'),
              Text('Total: PKR ${order.total.toStringAsFixed(2)}'),
              if (order.paymentScreenshotPath != null) ...[
                const SizedBox(height: 8),
                const Text('Payment Screenshot:'),
                GestureDetector(
                  onTap: () {
                    // Show full-screen zoomable image
                    _showZoomableImage(context, order.paymentScreenshotPath!);
                  },
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(order.paymentScreenshotPath!),
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text('Tap image to enlarge', style: TextStyle(fontSize: 12, color: Colors.blue)),
              ],
              const SizedBox(height: 8),
              const Text('Items:'),
              ...order.items.map((item) {
                final product = appState.getProductById(item.productId);
                return Text('  ${product?.name ?? 'Unknown'} x ${item.quantity} = PKR ${(item.price * item.quantity).toStringAsFixed(2)}');
              }).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showZoomableImage(BuildContext context, String imagePath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          appBar: AppBar(
            title: const Text('Payment Screenshot'),
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          backgroundColor: Colors.black,
          body: Center(
            child: InteractiveViewer(
              boundaryMargin: const EdgeInsets.all(20),
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.file(
                File(imagePath),
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- Owner Analytics ----------
class OwnerAnalyticsScreen extends StatelessWidget {
  const OwnerAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AnalyticsScreen();
  }
}

// ---------- Owner Settings (fixed blank screen) ----------
class OwnerSettingsScreen extends StatefulWidget {
  const OwnerSettingsScreen({super.key});

  @override
  State<OwnerSettingsScreen> createState() => _OwnerSettingsScreenState();
}

class _OwnerSettingsScreenState extends State<OwnerSettingsScreen> {
  late TextEditingController _storeNameController;
  late TextEditingController _bankNameController;
  late TextEditingController _accountTitleController;
  late TextEditingController _ibanController;

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    final settings = appState.storeSettings ?? StoreSettings();
    _storeNameController = TextEditingController(text: settings.storeName);
    _bankNameController = TextEditingController(text: settings.bankName);
    _accountTitleController = TextEditingController(text: settings.accountTitle);
    _ibanController = TextEditingController(text: settings.iban);
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Store Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              TextField(
                controller: _storeNameController,
                decoration: const InputDecoration(labelText: 'Store Name'),
              ),
              const SizedBox(height: 16),
              const Text('Bank Account Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              TextField(
                controller: _bankNameController,
                decoration: const InputDecoration(labelText: 'Bank Name'),
              ),
              TextField(
                controller: _accountTitleController,
                decoration: const InputDecoration(labelText: 'Account Title'),
              ),
              TextField(
                controller: _ibanController,
                decoration: const InputDecoration(labelText: 'IBAN'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  final settings = StoreSettings(
                    storeName: _storeNameController.text.trim(),
                    bankName: _bankNameController.text.trim(),
                    accountTitle: _accountTitleController.text.trim(),
                    iban: _ibanController.text.trim(),
                  );
                  appState.updateStoreSettings(settings);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Settings saved!')),
                  );
                },
                child: const Text('Save Settings'),
              ),
              const SizedBox(height: 20),
              const Text('Change Password', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  _showChangePasswordDialog(context);
                },
                child: const Text('Change Password'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final TextEditingController oldCtrl = TextEditingController();
    final TextEditingController newCtrl = TextEditingController();
    final TextEditingController confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current Password'),
            ),
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password'),
            ),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm New Password'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final old = oldCtrl.text.trim();
              final newPass = newCtrl.text.trim();
              final confirm = confirmCtrl.text.trim();
              if (old.isEmpty || newPass.isEmpty || confirm.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill all fields')),
                );
                return;
              }
              if (appState.currentUser!.password != old) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Current password is incorrect')),
                );
                return;
              }
              if (newPass != confirm) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Passwords do not match')),
                );
                return;
              }
              final user = appState.currentUser!;
              user.password = newPass;
              appState.userBox!.put(user.username, user);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password changed successfully!')),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }
}

// ---------- Owner Profile ----------
class OwnerProfileScreen extends StatefulWidget {
  const OwnerProfileScreen({super.key});

  @override
  State<OwnerProfileScreen> createState() => _OwnerProfileScreenState();
}

class _OwnerProfileScreenState extends State<OwnerProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final user = appState.currentUser;
    if (user == null) return const Center(child: Text('Not logged in'));

    return Scaffold(
      appBar: AppBar(title: const Text('Owner Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: () async {
                final picker = ImagePicker();
                final picked = await picker.pickImage(source: ImageSource.gallery);
                if (picked != null) {
                  final dir = await getApplicationDocumentsDirectory();
                  final path = '${dir.path}/profile_${user.username}_${DateTime.now().millisecondsSinceEpoch}.jpg';
                  await File(path).create(recursive: true);
                  await File(picked.path).copy(path);
                  appState.updateProfilePhoto(path);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile photo updated!')),
                  );
                }
              },
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.green,
                backgroundImage: user.photoPath != null ? FileImage(File(user.photoPath!)) : null,
                child: user.photoPath == null
                    ? Icon(Icons.camera_alt, size: 30, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            Text('Tap to change photo', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 16),
            Text('${user.username}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Provider.of<AppState>(context, listen: false).logout();
                          Navigator.popUntil(context, (route) => route.isFirst);
                          Navigator.pushReplacementNamed(context, '/role');
                        },
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}