import 'package:flutter/material.dart';
import '../../shared/services/cart_service_web.dart';
import '../../shared/services/firebase_user_http_service.dart';
import '../../shared/models/cart_item.dart';
import '../../shared/models/user.dart';
import '../../shared/widgets/hamburger_menu.dart';

class CartView extends StatefulWidget {
  const CartView({Key? key}) : super(key: key);

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  List<CartItem> cartItems = [];
  bool isLoading = true;
  double cartTotal = 0.0;
  int cartCount = 0;
  User? currentUser;

  @override
  void initState() {
    super.initState();
    _loadCartData();
  }

  Future<void> _loadCartData() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Get current user
      final userService = FirebaseUserHttpService();
      currentUser = userService.currentUser;

      if (currentUser != null) {
        final cartService = await CartServiceWeb.getInstance();
        
        // Load cart items with meal details
        final items = await cartService.getCartItems(currentUser!.id);
        final total = await cartService.getCartTotal(currentUser!.id);
        final count = await cartService.getCartCount(currentUser!.id);

        setState(() {
          cartItems = items;
          cartTotal = total;
          cartCount = count;
          isLoading = false;
        });

        print('🛒 Loaded ${items.length} items, total: \$${total.toStringAsFixed(2)}');
      } else {
        setState(() {
          isLoading = false;
        });
        print('❌ No user logged in');
      }
    } catch (e) {
      print('❌ Error loading cart data: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _updateQuantity(String itemId, int newQuantity) async {
    if (currentUser == null) return;

    try {
      _showLoadingOverlay();
      
      final cartService = await CartServiceWeb.getInstance();
      final success = await cartService.updateCartItemQuantity(currentUser!.id, itemId, newQuantity);
      
      _hideLoadingOverlay();
      
      if (success) {
        await _loadCartData(); // Refresh data
        _showToast('Cart updated successfully');
      } else {
        _showToast('Failed to update cart');
      }
    } catch (e) {
      _hideLoadingOverlay();
      _showToast('Error updating cart');
      print('❌ Error updating quantity: $e');
    }
  }

  Future<void> _removeItem(String itemId) async {
    if (currentUser == null) return;

    try {
      _showLoadingOverlay();
      
      final cartService = await CartServiceWeb.getInstance();
      final success = await cartService.removeFromCart(currentUser!.id, itemId);
      
      _hideLoadingOverlay();
      
      if (success) {
        await _loadCartData(); // Refresh data
        _showToast('Item removed from cart');
      } else {
        _showToast('Failed to remove item');
      }
    } catch (e) {
      _hideLoadingOverlay();
      _showToast('Error removing item');
      print('❌ Error removing item: $e');
    }
  }

  Future<void> _clearCart() async {
    if (currentUser == null) return;

    try {
      _showLoadingOverlay();
      
      final cartService = await CartServiceWeb.getInstance();
      final success = await cartService.clearCart(currentUser!.id);
      
      _hideLoadingOverlay();
      
      if (success) {
        await _loadCartData(); // Refresh data
        _showToast('Cart cleared');
      } else {
        _showToast('Failed to clear cart');
      }
    } catch (e) {
      _hideLoadingOverlay();
      _showToast('Error clearing cart');
      print('❌ Error clearing cart: $e');
    }
  }

  void _showLoadingOverlay() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Color(0xFF10B981)),
                SizedBox(height: 16),
                Text('Updating cart...', style: TextStyle(color: Color(0xFF4B5563))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _hideLoadingOverlay() {
    Navigator.of(context).pop();
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check, color: Colors.white),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MealKitsScaffold(
      title: 'Cart',
      backgroundColor: const Color(0xFFF0FDF4), // bg-green-50
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section - Mobile Optimized
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFFDCFCE7), Color(0xFFBBF7D0)], // from-green-100 to-green-200
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              child: Column(
                children: [
                  Text(
                    'Shopping Cart',
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width < 600 ? 28 : 48,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF15803D), // text-green-700
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Review your selected meals before checkout',
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width < 600 ? 16 : 20,
                      color: const Color(0xFF4B5563), // text-gray-600
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Cart Content - Mobile Optimized
            Container(
              constraints: const BoxConstraints(maxWidth: 1200),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.symmetric(
                vertical: MediaQuery.of(context).size.width < 600 ? 24 : 64,
              ),
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF059669),
                      ),
                    )
                  : cartItems.isEmpty
                      ? _buildEmptyCart()
                      : _buildCartContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Container(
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '🛒',
            style: TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 24),
          const Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937), // text-gray-800
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Looks like you haven\'t added any meals to your cart yet. Browse our delicious selection and find your next favorite meal!',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF4B5563), // text-gray-600
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/meals'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981), // bg-green-500
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Browse Meals',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartContent() {
    // Calculate totals
    final subtotal = cartTotal;
    const deliveryFee = 5.99;
    final tax = subtotal * 0.08;
    final grandTotal = subtotal + deliveryFee + tax;
    
    final isDesktop = MediaQuery.of(context).size.width >= 768;

    if (isDesktop) {
      // Desktop Layout - Side by side
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cart Items (2/3 width)
          Expanded(
            flex: 2,
            child: _buildCartItems(),
          ),
          
          const SizedBox(width: 32),
          
          // Order Summary (1/3 width)
          Expanded(
            flex: 1,
            child: _buildOrderSummary(subtotal, deliveryFee, tax, grandTotal),
          ),
        ],
      );
    } else {
      // Mobile Layout - Stacked
      return Column(
        children: [
          // Cart Items (full width on mobile)
          _buildCartItems(),
          
          const SizedBox(height: 24),
          
          // Order Summary (full width on mobile)
          _buildOrderSummary(subtotal, deliveryFee, tax, grandTotal),
        ],
      );
    }
  }

  Widget _buildCartItems() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Items ($cartCount ${cartCount == 1 ? 'item' : 'items'})',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937), // text-gray-800
            ),
          ),
          const SizedBox(height: 16),
          
          // Cart Items List
          ...cartItems.map((item) => _buildCartItem(item)),
          
          const SizedBox(height: 20),
          
          // Cart Actions - Mobile Responsive
          _buildCartActions(),
        ],
      ),
    );
  }

  Widget _buildCartActions() {
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    return Container(
      padding: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: isMobile 
          ? Column(
              children: [
                // Clear Cart Button (full width on mobile)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showClearCartDialog(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B7280), // bg-gray-500
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Clear Cart',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Continue Shopping Button (full width on mobile)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/meals'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981), // bg-green-500
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Continue Shopping',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showClearCartDialog(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B7280), // bg-gray-500
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Clear Cart',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/meals'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981), // bg-green-500
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Continue Shopping',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _showClearCartDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Are you sure you want to clear your entire cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _clearCart();
    }
  }

  Widget _buildOrderSummary(double subtotal, double deliveryFee, double tax, double grandTotal) {
    return Container(
      padding: const EdgeInsets.all(24),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937), // text-gray-800
            ),
          ),
          const SizedBox(height: 24),
          
          // Summary Details
          _buildSummaryRow('Items ($cartCount)', '\$${subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 12),
          _buildSummaryRow('Delivery Fee', '\$${deliveryFee.toStringAsFixed(2)}'),
          const SizedBox(height: 12),
          _buildSummaryRow('Tax (8%)', '\$${tax.toStringAsFixed(2)}'),
          const SizedBox(height: 16),
          
          const Divider(),
          const SizedBox(height: 16),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Text(
                '\$${grandTotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Checkout Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/checkout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981), // bg-green-500
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Proceed to Checkout',
                style: TextStyle(
                  fontSize: 18,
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
                  color: Color(0xFF6B7280), // text-gray-500
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          
          // Promo Code Section
          const Text(
            'Have a promo code?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          
          // Mobile responsive promo code input
          MediaQuery.of(context).size.width < 600 
              ? Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Enter code',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF10B981)),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _showToast('Promo code feature coming soon!');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE5E7EB), // bg-gray-200
                          foregroundColor: const Color(0xFF374151), // text-gray-700
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Apply Code'),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Enter code',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFF10B981)),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        _showToast('Promo code feature coming soon!');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE5E7EB), // bg-gray-200
                        foregroundColor: const Color(0xFF374151), // text-gray-700
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItem item) {
    if (item.meal == null) return const SizedBox.shrink();

    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.only(bottom: 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: isMobile 
          ? _buildMobileCartItem(item)
          : _buildDesktopCartItem(item),
    );
  }

  Widget _buildMobileCartItem(CartItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image and basic info row
        Row(
          children: [
            // Meal Image
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFFF3F4F6), // bg-gray-100
              ),
              child: item.meal!.image != null && item.meal!.image!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        item.meal!.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildFallbackImage(item.meal!.name);
                        },
                      ),
                    )
                  : _buildFallbackImage(item.meal!.name),
            ),
            
            const SizedBox(width: 12),
            
            // Meal Name and Price
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.meal!.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937), // text-gray-800
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${item.meal!.price.toStringAsFixed(2)} each',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280), // text-gray-500
                    ),
                  ),
                ],
              ),
            ),
            
            // Remove Button
            IconButton(
              onPressed: () => _showRemoveItemDialog(item),
              icon: const Icon(
                Icons.delete_outline,
                color: Color(0xFFEF4444), // text-red-500
                size: 20,
              ),
              tooltip: 'Remove item',
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Quantity Controls and Total (mobile layout)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Quantity Controls
            Row(
              children: [
                const Text(
                  'Qty: ',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF4B5563), // text-gray-600
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFD1D5DB)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Decrease Button
                      InkWell(
                        onTap: item.quantity > 1 && item.id != null
                            ? () => _updateQuantity(item.id!, item.quantity - 1)
                            : null,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.horizontal(left: Radius.circular(6)),
                          ),
                          child: Icon(
                            Icons.remove,
                            size: 14,
                            color: item.quantity > 1 
                                ? const Color(0xFF4B5563) 
                                : const Color(0xFFD1D5DB),
                          ),
                        ),
                      ),
                      
                      // Quantity Display
                      Container(
                        width: 50,
                        height: 36,
                        decoration: const BoxDecoration(
                          border: Border.symmetric(
                            vertical: BorderSide(color: Color(0xFFD1D5DB)),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ),
                      ),
                      
                      // Increase Button
                      InkWell(
                        onTap: item.quantity < 10 && item.id != null
                            ? () => _updateQuantity(item.id!, item.quantity + 1)
                            : null,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.horizontal(right: Radius.circular(6)),
                          ),
                          child: Icon(
                            Icons.add,
                            size: 14,
                            color: item.quantity < 10 
                                ? const Color(0xFF4B5563) 
                                : const Color(0xFFD1D5DB),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            // Item Total
            Text(
              '\$${item.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF059669), // text-green-600
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopCartItem(CartItem item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Meal Image
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFFF3F4F6), // bg-gray-100
          ),
          child: item.meal!.image != null && item.meal!.image!.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    item.meal!.image!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildFallbackImage(item.meal!.name);
                    },
                  ),
                )
              : _buildFallbackImage(item.meal!.name),
        ),
        
        const SizedBox(width: 12),
        
        // Meal Details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.meal!.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937), // text-gray-800
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${item.meal!.price.toStringAsFixed(2)} each',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280), // text-gray-500
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Remove Button
                  IconButton(
                    onPressed: () => _showRemoveItemDialog(item),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Color(0xFFEF4444), // text-red-500
                      size: 16,
                    ),
                    tooltip: 'Remove item',
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Quantity Controls and Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Quantity Controls
                  Row(
                    children: [
                      const Text(
                        'Qty:',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF4B5563), // text-gray-600
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFD1D5DB)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Decrease Button
                            InkWell(
                              onTap: item.quantity > 1 && item.id != null
                                  ? () => _updateQuantity(item.id!, item.quantity - 1)
                                  : null,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.horizontal(left: Radius.circular(6)),
                                ),
                                child: Icon(
                                  Icons.remove,
                                  size: 12,
                                  color: item.quantity > 1 
                                      ? const Color(0xFF4B5563) 
                                      : const Color(0xFFD1D5DB),
                                ),
                              ),
                            ),
                            
                            // Quantity Display
                            Container(
                              width: 48,
                              height: 32,
                              decoration: const BoxDecoration(
                                border: Border.symmetric(
                                  vertical: BorderSide(color: Color(0xFFD1D5DB)),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                            ),
                            
                            // Increase Button
                            InkWell(
                              onTap: item.quantity < 10 && item.id != null
                                  ? () => _updateQuantity(item.id!, item.quantity + 1)
                                  : null,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.horizontal(right: Radius.circular(6)),
                                ),
                                child: Icon(
                                  Icons.add,
                                  size: 12,
                                  color: item.quantity < 10 
                                      ? const Color(0xFF4B5563) 
                                      : const Color(0xFFD1D5DB),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  // Item Total
                  Text(
                    '\$${item.totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669), // text-green-600
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showRemoveItemDialog(CartItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Item'),
        content: Text('Remove ${item.meal!.name} from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirm == true && item.id != null) {
      await _removeItem(item.id!);
    }
  }

  Widget _buildFallbackImage(String mealName) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF34D399), Color(0xFF059669)], // from-green-400 to-green-600
        ),
      ),
      child: Center(
        child: Text(
          mealName.length > 15 ? mealName.substring(0, 15) : mealName,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF4B5563), // text-gray-600
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF4B5563), // text-gray-600
          ),
        ),
      ],
    );
  }
}