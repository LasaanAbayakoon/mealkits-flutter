import 'package:flutter/material.dart';
import '../../shared/services/meal_service_web.dart';
import '../../shared/services/firebase_user_http_service.dart';
import '../../shared/services/cart_service_web.dart';
import '../../shared/models/meal.dart';
import '../../shared/models/user.dart';
import '../../shared/widgets/hamburger_menu.dart';

class MealsView extends StatefulWidget {
  const MealsView({super.key});

  @override
  State<MealsView> createState() => _MealsViewState();
}

class _MealsViewState extends State<MealsView> {
  List<Meal> meals = [];
  bool isLoading = true;
  int cartCount = 0;
  User? currentUser;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Load current user
      final userService = FirebaseUserHttpService();
      currentUser = userService.currentUser;
      
      // Load meals
      final mealService = await MealServiceWeb.getInstance();
      final loadedMeals = await mealService.getAllMeals();

      // Load cart count
      final cartService = await CartServiceWeb.getInstance();
      final currentCartCount = currentUser != null 
          ? await cartService.getCartCount(currentUser!.id)
          : 0;

      setState(() {
        meals = loadedMeals;
        cartCount = currentCartCount;
        isLoading = false;
      });

      print('🍽️ Loaded ${meals.length} meals for display');
    } catch (e) {
      print('❌ Error loading meals: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _addToCart(Meal meal) async {
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to add items to cart'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    try {
      final cartService = await CartServiceWeb.getInstance();
      
      if (meal.id == null) {
        throw Exception('Meal ID is null');
      }
      
      await cartService.addToCart(currentUser!.id, meal.id!, 1);

      final newCartCount = await cartService.getCartCount(currentUser!.id);

      setState(() {
        cartCount = newCartCount;
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${meal.name} added to cart!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('❌ Error adding to cart: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to add item to cart'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MealKitsScaffold(
      title: 'Meals',
      backgroundColor: const Color(0xFFF0FDF4), // bg-green-50
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFFDCFCE7), Color(0xFFBBF7D0)], // from-green-100 to-green-200
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 64),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: const Column(
                  children: [
                    Text(
                      'Our Meals',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF15803D), // text-green-700
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Discover delicious meal kits for every taste and lifestyle',
                      style: TextStyle(
                        fontSize: 20,
                        color: Color(0xFF4B5563), // text-gray-600
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            // Navigation Bar
            Container(
              color: Colors.white,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logo
                    GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(context, '/home'),
                      child: const Text(
                        'MealKits',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF059669), // text-green-600
                        ),
                      ),
                    ),

                    // Navigation Links
                    Wrap(
                      spacing: 24,
                      children: [
                        _NavLink('Home', '/home'),
                        _NavLink('About Us', '/about'),
                        _NavLink('Meals', '/meals', isActive: true),
                        _NavLink('Recipes', '/recipes'),
                        _CartLink(cartCount),
                        if (currentUser?.isAdmin == true)
                          _NavLink('Admin', '/admin-dashboard', color: Colors.blue),
                        _LogoutLink(),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Main Content
            Container(
              constraints: const BoxConstraints(maxWidth: 1200),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(vertical: 64),
              child: Column(
                children: [
                  // Available Meals Section
                  Column(
                    children: [
                      const Column(
                        children: [
                          Text(
                            'Available Meals',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF059669), // text-green-600
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Fresh meals currently available for order',
                            style: TextStyle(
                              fontSize: 18,
                              color: Color(0xFF374151), // text-gray-700
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 48),

                      // Meals Grid or Empty State
                      if (isLoading)
                        const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF059669),
                          ),
                        )
                      else if (meals.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(48),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                spreadRadius: 2,
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Column(
                            children: [
                              Text(
                                'No meals available yet',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1F2937), // text-gray-800
                                ),
                              ),
                              SizedBox(height: 24),
                              Text(
                                'Check back soon! We\'re constantly adding new delicious meals to our menu.',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF4B5563), // text-gray-600
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _getCrossAxisCount(context),
                            childAspectRatio: 0.75,
                            crossAxisSpacing: 24,
                            mainAxisSpacing: 24,
                          ),
                          itemCount: meals.length,
                          itemBuilder: (context, index) {
                            return _MealCard(
                              meal: meals[index],
                              onAddToCart: () => _addToCart(meals[index]),
                            );
                          },
                        ),
                    ],
                  ),

                  const SizedBox(height: 64),

                  // How It Works Section
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          spreadRadius: 2,
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'How It Works',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF059669), // text-green-600
                          ),
                        ),
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            Expanded(
                              child: _HowItWorksStep(
                                number: '1',
                                title: 'Choose Your Meals',
                                description: 'Browse our weekly menu and select the meals that appeal to you.',
                              ),
                            ),
                            Expanded(
                              child: _HowItWorksStep(
                                number: '2',
                                title: 'We Deliver',
                                description: 'Fresh ingredients arrive at your door with easy-to-follow recipe cards.',
                              ),
                            ),
                            Expanded(
                              child: _HowItWorksStep(
                                number: '3',
                                title: 'Cook & Enjoy',
                                description: 'Follow the simple instructions and enjoy your delicious homemade meal.',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 64),

                  // Back to Home Button
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Color(0xFF059669), width: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Back to Home',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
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

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 768) return 3;
    if (width > 640) return 2;
    return 1;
  }

  Widget _NavLink(String title, String route, {bool isActive = false, Color? color}) {
    return GestureDetector(
      onTap: () => Navigator.pushReplacementNamed(context, route),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          color: color ?? (isActive ? const Color(0xFF059669) : const Color(0xFF374151)),
          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _CartLink(int count) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/cart'),
      child: Text(
        'Cart ($count)',
        style: const TextStyle(
          fontSize: 18,
          color: Color(0xFF374151), // text-gray-700
        ),
      ),
    );
  }

  Widget _LogoutLink() {
    return GestureDetector(
      onTap: () {
        final userService = FirebaseUserHttpService();
        userService.logout();
        Navigator.pushReplacementNamed(context, '/login');
      },
      child: const Text(
        'Logout',
        style: TextStyle(
          fontSize: 18,
          color: Color(0xFFDC2626), // text-red-600
        ),
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onAddToCart;

  const _MealCard({
    required this.meal,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image Container
          Expanded(
            flex: 3,
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                color: Color(0xFFF3F4F6), // bg-gray-100
              ),
              child: meal.image != null && meal.image!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: Image.asset(
                        meal.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _FallbackImage(meal.name);
                        },
                      ),
                    )
                  : _FallbackImage(meal.name),
            ),
          ),

          // Content
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937), // text-gray-800
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  
                  if (meal.description != null && meal.description!.isNotEmpty)
                    Expanded(
                      child: Text(
                        meal.description!.length > 80 
                            ? '${meal.description!.substring(0, 80)}...'
                            : meal.description!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF4B5563), // text-gray-600
                          height: 1.4,
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Price and Quantity
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${meal.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF059669), // text-green-600
                        ),
                      ),
                      if (meal.quantity > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6), // bg-gray-100
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Qty: ${meal.quantity}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280), // text-gray-500
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Add to Cart Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onAddToCart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981), // bg-green-500
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Add to Cart',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _FallbackImage(String mealName) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF34D399), Color(0xFF059669)], // from-green-400 to-green-600
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                mealName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              const Text(
                'No image available',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  final String number;
  final String title;
  final String description;

  const _HowItWorksStep({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: Color(0xFFDCFCE7), // bg-green-100
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF059669), // text-green-600
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937), // text-gray-800
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF4B5563), // text-gray-600
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}