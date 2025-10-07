import 'package:flutter/material.dart';
import 'product_card.dart';
import 'package:assignment/shared/widgets/header.dart';

class ProductsView extends StatelessWidget {
  final List<Map<String, dynamic>> products = [
    {
      'name': 'Rice and Curry',
      'description': 'Rice and curry is a staple dish in Sri Lanka',
      'quantity': 4,
      'price': 2500.00,
      'image': 'images/rice and curry.jpg',
    },
    {
      'name': 'Italian Pasta',
      'description': 'Al dente pasta in a rich tomato sauce',
      'quantity': 0,
      'price': 2499.99,
      'image': 'images/italianpasta.jpg',
    },
    {
      'name': 'Beef & Broccoli Stir Fry',
      'description': 'Beef strips with broccoli in soy sauce',
      'quantity': 4,
      'price': 2499.99,
      'image': 'images/beeffthing.jpg',
    },
    {
      'name': 'Teriyaki Chicken Rice Bowl',
      'description': 'Grilled chicken in teriyaki sauce over rice',
      'quantity': 3,
      'price': 2399.99,
      'image': 'images/teriakichiken.jpg',
    },
    {
      'name': 'Creamy Mushroom Pasta',
      'description': 'Mushroom pasta in a creamy sauce',
      'quantity': 2,
      'price': 2299.99,
      'image': 'images/creeemypasta.jpg',
    },
    {
      'name': 'Garlic Herb Chicken',
      'description': 'Chicken cooked in garlic and herbs',
      'quantity': 5,
      'price': 2599.99,
      'image': 'images/garlicchiken.jpg',
    },
    {
      'name': 'Butter Chicken',
      'description': 'Mixed vegetables with rice',
      'quantity': 6,
      'price': 1999.99,
      'image': 'images/meditarianchicken.jpg',
    },
    {
      'name': 'Italian Pasta',
      'description': 'Hot and spicy Sri Lankan curry',
      'quantity': 4,
      'price': 2450.00,
      'image': 'images/italianpasta.jpg',
    },
    {
      'name': 'Lemon Butter Salmon',
      'description': 'Traditional sour fish curry',
      'quantity': 2,
      'price': 2700.00,
      'image': 'images/lemonbuttersalmon.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return FreshBiteScaffold(
      body: OrientationBuilder(
        builder: (context, orientation) {
          return Padding(
            padding: const EdgeInsets.all(12.0),
            child: Align(
              alignment: orientation == Orientation.portrait
                  ? Alignment.topLeft
                  : Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: orientation == Orientation.portrait
                      ? double.infinity
                      : 600,
                ),
                child: ListView.separated(
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ProductCard(
                      name: product['name'],
                      description: product['description'],
                      quantity: product['quantity'],
                      price: product['price'],
                      image: product['image'],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
