import 'package:flutter/material.dart';
import '../../shared/services/mock_auth_service.dart';
import '../../shared/widgets/hamburger_menu.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  // Check if user is logged in using Firebase Auth
  bool _isUserLoggedIn() {
    return MockAuthService().isLoggedIn;
  }

  void _handleProtectedAction(BuildContext context, String routeName) {
    if (_isUserLoggedIn()) {
      Navigator.pushNamed(context, routeName);
    } else {
      Navigator.pushNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MealKitsScaffold(
      title: 'MealKits',
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFFDCFCE7), Color(0xFFBBF7D0)], // green-100 to green-200
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 32),
                      // Hero Section
                      const Column(
                        children: [
                          Text(
                            'Welcome to MealKits',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF047857), // green-700
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Delicious meals delivered to your door',
                            style: TextStyle(
                              fontSize: 20,
                              color: Color(0xFF4B5563), // gray-600
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      const SizedBox(height: 64),
                    ],
                  ),
                ),
              ),
            ),

            // About Us Section
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 16),
              child: Column(
                children: [
                  const Text(
                    'About MealKits',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669), // green-600
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 768),
                    child: const Text(
                      'Welcome to MealKits! We\'re passionate about bringing delicious, fresh meals directly to your doorstep. Our service lets you browse a variety of carefully curated meals, add them to your cart, and place orders with ease. We\'ve designed every aspect of our platform to make meal planning simple and enjoyable for you.',
                      style: TextStyle(
                        fontSize: 18,
                        color: Color(0xFF374151), // gray-700
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/about'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Color(0xFF059669), width: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: const Text(
                      'Learn More About Us',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Meals Section
            Container(
              color: const Color(0xFFF9FAFB), // gray-50
              padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 16),
              child: Column(
                children: [
                  const Text(
                    'Our Meals',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669), // green-600
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Choose from a variety of meal plans tailored to your dietary preferences and lifestyle.',
                    style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF374151), // gray-700
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),
                  
                  // Meal Cards Grid
                  LayoutBuilder(
                    builder: (context, constraints) {
                      int crossAxisCount = constraints.maxWidth > 1024 ? 3 : 
                                         constraints.maxWidth > 640 ? 2 : 1;
                      
                      return GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 32,
                        mainAxisSpacing: 32,
                        childAspectRatio: 0.8,
                        children: [
                          _buildMealCard(
                            context,
                            'Healthy & Hearty',
                            'Nutritious meals for active lifestyles',
                            'Balanced Nutrition',
                            'Fresh vegetables, lean proteins, and whole grains perfectly portioned for your health goals.',
                            const LinearGradient(colors: [Color(0xFF4ADE80), Color(0xFF059669)]), // green gradient
                          ),
                          _buildMealCard(
                            context,
                            'Vegan Delights',
                            'Plant-based goodness',
                            'Plant-Based Options',
                            'Delicious vegan meals packed with flavor and nutrients from nature\'s best ingredients.',
                            const LinearGradient(colors: [Color(0xFF60A5FA), Color(0xFF2563EB)]), // blue gradient
                          ),
                          _buildMealCard(
                            context,
                            'Gluten-Free',
                            'Safe & delicious alternatives',
                            'Gluten-Free Choices',
                            'Carefully crafted meals that are safe and delicious for those with gluten sensitivities.',
                            const LinearGradient(colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)]), // purple gradient
                          ),
                        ],
                      );
                    },
                  ),
                  
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => _handleProtectedAction(context, '/products'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Color(0xFF059669), width: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: const Text(
                      'View All Meals',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Recipes Section
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 16),
              child: Column(
                children: [
                  const Text(
                    'Featured Recipes',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669), // green-600
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Explore a collection of delicious recipes to inspire your next meal.',
                    style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF374151), // gray-700
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),
                  
                  // Recipe Cards Grid
                  LayoutBuilder(
                    builder: (context, constraints) {
                      int crossAxisCount = constraints.maxWidth > 1024 ? 3 : 
                                         constraints.maxWidth > 640 ? 2 : 1;
                      
                      return GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 32,
                        mainAxisSpacing: 32,
                        childAspectRatio: 0.8,
                        children: [
                          _buildRecipeCard(
                            context,
                            'Quick & Easy',
                            '30-minute meals',
                            'Fast Family Favorites',
                            'Quick recipes perfect for busy weeknights when you need something delicious fast.',
                            const LinearGradient(colors: [Color(0xFFFB923C), Color(0xFFEA580C)]), // orange gradient
                          ),
                          _buildRecipeCard(
                            context,
                            'Gourmet Specials',
                            'Restaurant-quality',
                            'Chef\'s Selections',
                            'Elevated recipes with premium ingredients for special occasions and date nights.',
                            const LinearGradient(colors: [Color(0xFFF87171), Color(0xFFDC2626)]), // red gradient
                          ),
                          _buildRecipeCard(
                            context,
                            'Comfort Classics',
                            'Home-style cooking',
                            'Timeless Comfort Food',
                            'Traditional recipes with a modern twist that bring warmth and nostalgia to your table.',
                            const LinearGradient(colors: [Color(0xFFFBBF24), Color(0xFFD97706)]), // yellow gradient
                          ),
                        ],
                      );
                    },
                  ),
                  
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => _handleProtectedAction(context, '/recipes'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Color(0xFF059669), width: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: const Text(
                      'Browse All Recipes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Footer CTA Section
            Container(
              color: const Color(0xFF059669), // green-600
              padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 16),
              child: Column(
                children: [
                  const Text(
                    'Ready to Start Your MealKits Journey?',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Join thousands of satisfied customers who have transformed their cooking experience with our meal kits.',
                    style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFFBBF7D0), // green-100
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => _handleProtectedAction(context, '/meals'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF059669),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: const Text(
                      'Get Started Today',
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

  Widget _buildMealCard(BuildContext context, String title, String subtitle, String cardTitle, String description, Gradient gradient) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 192,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cardTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937), // gray-800
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFF4B5563), // gray-600
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _handleProtectedAction(context, '/products'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Color(0xFF059669), width: 2),
                    ),
                    child: const Text(
                      'Explore Meals',
                      style: TextStyle(fontWeight: FontWeight.w500),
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

  Widget _buildRecipeCard(BuildContext context, String title, String subtitle, String cardTitle, String description, Gradient gradient) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 192,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cardTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937), // gray-800
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFF4B5563), // gray-600
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _handleProtectedAction(context, '/recipes'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Color(0xFF059669), width: 2),
                    ),
                    child: const Text(
                      'Try Recipe',
                      style: TextStyle(fontWeight: FontWeight.w500),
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


}