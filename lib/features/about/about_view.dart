import 'package:flutter/material.dart';
import '../../shared/services/mock_auth_service.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  void _handleProtectedAction(BuildContext context, String routeName) {
    if (MockAuthService().isLoggedIn) {
      Navigator.pushNamed(context, routeName);
    } else {
      Navigator.pushNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = MockAuthService().isLoggedIn;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4), // green-50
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
                      const SizedBox(height: 48),
                      const Text(
                        'About MealKits',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF047857), // green-700
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Learn more about our story and mission',
                        style: TextStyle(
                          fontSize: 20,
                          color: Color(0xFF4B5563), // gray-600
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
            ),

            // Navigation Bar
            Container(
              color: Colors.white,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 1,
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/'),
                        child: const Text(
                          'MealKits',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF059669), // green-600
                          ),
                        ),
                      ),
                      Wrap(
                        spacing: 24,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pushNamed(context, '/'),
                            child: const Text(
                              'Home',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF374151), // gray-700
                              ),
                            ),
                          ),
                          const Text(
                            'About Us',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF059669), // green-600
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextButton(
                            onPressed: () => _handleProtectedAction(context, '/products'),
                            child: const Text(
                              'Meals',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF374151), // gray-700
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _handleProtectedAction(context, '/recipes'),
                            child: const Text(
                              'Recipes',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF374151), // gray-700
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _handleProtectedAction(context, '/cart'),
                            child: const Text(
                              'Cart',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF374151), // gray-700
                              ),
                            ),
                          ),
                          if (isLoggedIn)
                            TextButton(
                              onPressed: () async {
                                await MockAuthService().logout();
                                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                              },
                              child: const Text(
                                'Logout',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFFDC2626), // red-600
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // About Content
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Column(
                  children: [
                    const SizedBox(height: 64),

                    // Our Story Section
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 64),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            spreadRadius: 2,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            const Text(
                              'Our Story',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF059669), // green-600
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                if (constraints.maxWidth > 768) {
                                  // Desktop layout
                                  return Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'MealKits was founded with a simple mission: to make cooking at home easier, healthier, and more enjoyable for everyone. We believe that great meals bring people together and create lasting memories.',
                                              style: TextStyle(
                                                fontSize: 18,
                                                color: Color(0xFF374151), // gray-700
                                                height: 1.6,
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            const Text(
                                              'Our journey began when we realized that many people wanted to cook nutritious, delicious meals at home but were held back by the time and effort required for meal planning, grocery shopping, and recipe research.',
                                              style: TextStyle(
                                                fontSize: 18,
                                                color: Color(0xFF374151), // gray-700
                                                height: 1.6,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 32),
                                      Expanded(
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [Color(0xFFDCFCE7), Color(0xFFBBF7D0)], // green-100 to green-200
                                            ),
                                            borderRadius: BorderRadius.all(Radius.circular(12)),
                                          ),
                                          padding: const EdgeInsets.all(32),
                                          child: const Column(
                                            children: [
                                              Text(
                                                'Founded in 2020',
                                                style: TextStyle(
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF047857), // green-700
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                              SizedBox(height: 16),
                                              Text(
                                                'Starting with just 10 recipes, we now serve thousands of happy customers across the country.',
                                                style: TextStyle(
                                                  color: Color(0xFF4B5563), // gray-600
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                } else {
                                  // Mobile layout
                                  return Column(
                                    children: [
                                      const Text(
                                        'MealKits was founded with a simple mission: to make cooking at home easier, healthier, and more enjoyable for everyone. We believe that great meals bring people together and create lasting memories.',
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Color(0xFF374151), // gray-700
                                          height: 1.6,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Our journey began when we realized that many people wanted to cook nutritious, delicious meals at home but were held back by the time and effort required for meal planning, grocery shopping, and recipe research.',
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Color(0xFF374151), // gray-700
                                          height: 1.6,
                                        ),
                                      ),
                                      const SizedBox(height: 32),
                                      Container(
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [Color(0xFFDCFCE7), Color(0xFFBBF7D0)], // green-100 to green-200
                                          ),
                                          borderRadius: BorderRadius.all(Radius.circular(12)),
                                        ),
                                        padding: const EdgeInsets.all(32),
                                        width: double.infinity,
                                        child: const Column(
                                          children: [
                                            Text(
                                              'Founded in 2020',
                                              style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF047857), // green-700
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            SizedBox(height: 16),
                                            Text(
                                              'Starting with just 10 recipes, we now serve thousands of happy customers across the country.',
                                              style: TextStyle(
                                                color: Color(0xFF4B5563), // gray-600
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Our Mission Section
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 64),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            spreadRadius: 2,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            const Text(
                              'Our Mission',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF059669), // green-600
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 768),
                              child: const Column(
                                children: [
                                  Text(
                                    'To bring the joy of cooking to your home with fresh, pre-measured ingredients and easy-to-follow recipes that save you time while delivering restaurant-quality meals.',
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Color(0xFF374151), // gray-700
                                      height: 1.6,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 32),
                                ],
                              ),
                            ),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                int crossAxisCount = constraints.maxWidth > 900 ? 3 : 1;
                                
                                return GridView.count(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 24,
                                  mainAxisSpacing: 24,
                                  childAspectRatio: crossAxisCount == 3 ? 1.0 : 3.0,
                                  children: [
                                    _buildMissionCard(
                                      '🥗',
                                      'Fresh Ingredients',
                                      'Sourced from trusted suppliers and delivered fresh to your door.',
                                    ),
                                    _buildMissionCard(
                                      '👨‍🍳',
                                      'Expert Recipes',
                                      'Created by professional chefs and tested by home cooks.',
                                    ),
                                    _buildMissionCard(
                                      '⏰',
                                      'Time-Saving',
                                      'Pre-measured portions and clear instructions save you time.',
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Our Values Section
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 64),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            spreadRadius: 2,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            const Text(
                              'Our Values',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF059669), // green-600
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                int crossAxisCount = constraints.maxWidth > 1200 ? 4 : 
                                                   constraints.maxWidth > 768 ? 2 : 1;
                                
                                return GridView.count(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 24,
                                  mainAxisSpacing: 24,
                                  childAspectRatio: crossAxisCount == 4 ? 1.0 : 
                                                   crossAxisCount == 2 ? 1.2 : 2.0,
                                  children: [
                                    _buildValueCard(
                                      'Quality',
                                      'We never compromise on the quality of our ingredients or recipes.',
                                      'images/Values1.jpg',
                                    ),
                                    _buildValueCard(
                                      'Sustainability',
                                      'Committed to environmentally responsible sourcing and packaging.',
                                      'images/Values2.jpg',
                                    ),
                                    _buildValueCard(
                                      'Innovation',
                                      'Constantly improving our service and expanding our recipe collection.',
                                      'images/Values3.jpg',
                                    ),
                                    _buildValueCard(
                                      'Community',
                                      'Building a community of home cooks who love great food.',
                                      'images/Values4.jpg',
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Back to Home Button
                    Center(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pushNamed(context, '/'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          side: const BorderSide(color: Color(0xFF059669), width: 2),
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        ),
                        child: const Text(
                          'Back to Home',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionCard(String emoji, String title, String description) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: Color(0xFFDCFCE7), // green-100
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 28),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937), // gray-800
            fontSize: 16,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: const TextStyle(
            color: Color(0xFF4B5563), // gray-600
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildValueCard(String title, String description, [String? imagePath]) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (imagePath != null) ...[
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7), // green-100
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                imagePath,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback to a simple icon if image fails to load
                  return const Icon(
                    Icons.star,
                    size: 48,
                    color: Color(0xFF059669),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937), // gray-800
            fontSize: 18,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: const TextStyle(
            color: Color(0xFF4B5563), // gray-600
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}