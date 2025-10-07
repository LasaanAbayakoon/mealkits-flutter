import 'package:flutter/material.dart';
import '../../shared/widgets/hamburger_menu.dart';
import '../../shared/services/location_service.dart';
import '../../shared/services/notification_service.dart';
import '../../shared/services/cart_service_web.dart';
import '../../shared/services/firebase_user_http_service.dart';

class CheckoutView extends StatefulWidget {
  const CheckoutView({Key? key}) : super(key: key);

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  final _formKey = GlobalKey<FormState>();
  String name = '', email = '', address = '', phone = '';
  final TextEditingController _addressController = TextEditingController();
  bool _isLoadingLocation = false;

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      final address = await LocationService.getCurrentAddress();
      
      if (address != null) {
        _addressController.text = address;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Location found successfully!"),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Could not get your location. Please enter manually."),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error getting location: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      // Get address from controller
      address = _addressController.text;

      try {
        // Get current user and cart total for notification
        final userService = FirebaseUserHttpService();
        final currentUser = userService.currentUser;
        
        double orderTotal = 0.0;
        String orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch}';
        
        if (currentUser != null) {
          final cartService = await CartServiceWeb.getInstance();
          orderTotal = await cartService.getCartTotal(currentUser.id);
          
          // Send order confirmation notification
          await NotificationService.showOrderConfirmationNotification(
            customerName: name.isEmpty ? currentUser.name : name,
            totalAmount: orderTotal,
            orderId: orderId,
          );
          
          // Show success message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Order placed successfully!",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Check your notifications for order confirmation",
                            style: TextStyle(fontSize: 12, color: Colors.grey[200]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
                duration: const Duration(seconds: 3),
              ),
            );
          }
        } else {
          // Fallback for users without login
          await NotificationService.showOrderConfirmationNotification(
            customerName: name.isEmpty ? 'Valued Customer' : name,
            totalAmount: 0.0, // Fallback total
            orderId: orderId,
          );
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Order placed successfully!"),
                backgroundColor: Color(0xFF10B981),
              ),
            );
          }
        }
      } catch (e) {
        debugPrint('❌ Error processing order: $e');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Order placed! Notification service unavailable."),
              backgroundColor: Color(0xFF10B981),
            ),
          );
        }
      }

      await Future.delayed(const Duration(milliseconds: 2000));

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MealKitsScaffold(
      title: 'Checkout',
      backgroundColor: const Color(0xFFF0FDF4),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section - Mobile Optimized
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFDCFCE7), Color(0xFFBBF7D0)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              padding: EdgeInsets.symmetric(
                vertical: MediaQuery.of(context).size.width < 600 ? 32 : 48,
                horizontal: 16,
              ),
              child: Center(
                child: Column(
                  children: [
                    Text(
                      'Checkout',
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width < 600 ? 28 : 36,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Complete your order and delivery information',
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width < 600 ? 16 : 20,
                        color: const Color(0xFF4B5563),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            // Progress Indicator - Mobile Optimized
            Container(
              margin: EdgeInsets.all(
                MediaQuery.of(context).size.width < 600 ? 16 : 32,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildProgressStep('✓', 'Cart', true, true),
                    Container(
                      width: MediaQuery.of(context).size.width < 600 ? 24 : 32,
                      height: 4,
                      color: const Color(0xFF10B981),
                    ),
                    _buildProgressStep('2', 'Checkout', true, false),
                    Container(
                      width: MediaQuery.of(context).size.width < 600 ? 24 : 32,
                      height: 4,
                      color: const Color(0xFFD1D5DB),
                    ),
                    _buildProgressStep('3', 'Confirmation', false, false),
                  ],
                ),
              ),
            ),

            // Checkout Form - Mobile Optimized
            Container(
              constraints: const BoxConstraints(maxWidth: 800),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.all(
                MediaQuery.of(context).size.width < 600 ? 16 : 32,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Customer Information Section
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            spreadRadius: 0,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Customer Information',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 24),
                          TextFormField(
                            decoration: const InputDecoration(
                              labelText: "Full Name *",
                              hintText: "Enter your full name",
                              border: OutlineInputBorder(),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF10B981), width: 2),
                              ),
                            ),
                            validator: (val) => val!.isEmpty ? "Please enter your full name" : null,
                            onSaved: (val) => name = val!,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            decoration: const InputDecoration(
                              labelText: "Email Address *",
                              hintText: "Enter your email",
                              border: OutlineInputBorder(),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF10B981), width: 2),
                              ),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: (val) {
                              if (val!.isEmpty) return "Please enter your email";
                              if (!val.contains('@')) return "Please enter a valid email";
                              return null;
                            },
                            onSaved: (val) => email = val!,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Delivery Address Section
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            spreadRadius: 0,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Mobile responsive header and location button
                          MediaQuery.of(context).size.width < 600
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Delivery Address",
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1F2937),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                                        icon: _isLoadingLocation 
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                              ),
                                            )
                                          : const Icon(Icons.my_location, size: 18),
                                        label: Text(_isLoadingLocation ? "Getting Location..." : "Use Current Location"),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF10B981),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    const Text(
                                      "Delivery Address",
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1F2937),
                                      ),
                                    ),
                                    const Spacer(),
                                    ElevatedButton.icon(
                                      onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                                      icon: _isLoadingLocation 
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                        : const Icon(Icons.my_location, size: 16),
                                      label: Text(_isLoadingLocation ? "Getting Location..." : "Use Current Location"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF10B981),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        minimumSize: const Size(0, 36),
                                      ),
                                    ),
                                  ],
                                ),
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _addressController,
                            decoration: const InputDecoration(
                              labelText: "Street Address *",
                              hintText: "123 Main Street, Apt 4B",
                              border: OutlineInputBorder(),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF10B981), width: 2),
                              ),
                            ),
                            validator: (val) => val!.isEmpty ? "Please enter your address" : null,
                            onSaved: (val) => address = val!,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            decoration: const InputDecoration(
                              labelText: "Phone Number (Optional)",
                              hintText: "(555) 123-4567",
                              border: OutlineInputBorder(),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF10B981), width: 2),
                              ),
                            ),
                            keyboardType: TextInputType.phone,
                            onSaved: (val) => phone = val!,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Place Order Button - Mobile Optimized
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: MediaQuery.of(context).size.width < 600 ? 18 : 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 2,
                        ),
                        child: Text(
                          "Place Order",
                          style: TextStyle(
                            fontSize: MediaQuery.of(context).size.width < 600 ? 16 : 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Security Notice
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock, size: 16, color: Color(0xFF6B7280)),
                        SizedBox(width: 8),
                        Text(
                          'Secure checkout',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressStep(String label, String title, bool isActive, bool isCompleted) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    return Row(
      children: [
        Container(
          width: isMobile ? 28 : 32,
          height: isMobile ? 28 : 32,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
            borderRadius: BorderRadius.circular(isMobile ? 14 : 16),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isMobile ? 12 : 14,
                fontWeight: FontWeight.w500,
                color: isActive ? Colors.white : const Color(0xFF6B7280),
              ),
            ),
          ),
        ),
        SizedBox(width: isMobile ? 6 : 8),
        Text(
          title,
          style: TextStyle(
            fontSize: isMobile ? 12 : 14,
            fontWeight: FontWeight.w500,
            color: isActive ? const Color(0xFF059669) : const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}