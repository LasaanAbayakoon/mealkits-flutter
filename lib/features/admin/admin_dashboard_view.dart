import 'package:flutter/material.dart';
import '../../shared/services/firebase_user_http_service.dart';
import '../../shared/services/meal_service_web.dart';
import '../../shared/services/order_service_web.dart';
import '../../shared/models/meal.dart';
import '../../shared/models/order.dart';
import '../../shared/models/user.dart';

class AdminDashboardView extends StatefulWidget {
  const AdminDashboardView({super.key});

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  List<Map<String, dynamic>> users = [];
  List<Meal> meals = [];
  List<Order> allOrders = [];
  List<Map<String, dynamic>> ordersWithDetails = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializeAndLoadData();
  }

  Future<void> _initializeAndLoadData() async {
    await _loadAllData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() {
      isLoading = true;
    });

    try {
      print('Admin Dashboard: Loading all data...');
      
      // Load users
      print('Loading users from Firebase...');
      final usersList = await FirebaseUserHttpService().getAllUsers();
      print('Loaded ${usersList.length} users');
      
      // Load meals
      print('Loading meals from web storage...');
      final mealService = await MealServiceWeb.getInstance();
      final mealsList = await mealService.getAllMeals();
      print('Loaded ${mealsList.length} meals from web storage');
      
      // Debug: Print meal details
      for (final meal in mealsList) {
        print('   - ${meal.name} (\$${meal.price}, Stock: ${meal.quantity})');
      }
      
      // Load orders
      print('Loading orders from web storage...');
      final orderService = await OrderServiceWeb.getInstance();
      final ordersList = await orderService.getAllOrders();
      final ordersDetails = <Map<String, dynamic>>[];
      
      print('   - Found ${ordersList.length} total orders');
      
      // Convert orders to details format for display
      for (final order in ordersList) {
        // Find the user for this order
        final user = usersList.firstWhere(
          (u) => u.id == order.userId.toString(), 
          orElse: () => User(id: '', name: 'Unknown User', email: '', password: '', isAdmin: false),
        );
        
        ordersDetails.add({
          'id': order.id,
          'order_id': order.id,
          'user_id': order.userId,
          'total_amount': order.totalAmount,
          'status': order.status,
          'created_at': order.createdAt,
          'user_name': user.name,
          'user_email': user.email,
          'order_address': 'N/A', // Address not implemented in current Order model
        });
      }
      
      print('Total orders loaded: ${ordersList.length}');

      setState(() {
        users = usersList.map((user) => {
          'id': user.id,
          'name': user.name,
          'email': user.email,
          'isAdmin': user.isAdmin,
        }).toList();
        meals = mealsList;
        allOrders = ordersList;
        ordersWithDetails = ordersDetails;
        isLoading = false;
      });
      
      print('Admin Dashboard: Data loading completed successfully!');
      print('   Final Stats: ${users.length} users, ${meals.length} meals, ${allOrders.length} orders');
      
    } catch (e) {
      print('Error loading admin dashboard data: $e');
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $e')),
      );
    }
  }



  void _handleLogout() async {
    await FirebaseUserHttpService().logout();
    Navigator.pushReplacementNamed(context, '/');
  }

  Widget _buildOverviewTab() {
    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Cards
            LayoutBuilder(
              builder: (context, constraints) {
                int crossAxisCount = constraints.maxWidth > 1024 ? 4 : 
                                   constraints.maxWidth > 768 ? 3 : 
                                   constraints.maxWidth > 480 ? 2 : 1;
                
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    _buildStatCard(
                      'Total Users',
                      users.length.toString(),
                      Icons.people,
                      const Color(0xFF3B82F6),
                    ),
                    _buildStatCard(
                      'Total Meals',
                      meals.length.toString(),
                      Icons.restaurant_menu,
                      const Color(0xFF10B981),
                    ),
                    _buildStatCard(
                      'Available Meals',
                      meals.where((meal) => meal.quantity > 0).length.toString(),
                      Icons.inventory,
                      const Color(0xFF059669),
                    ),
                    _buildStatCard(
                      'Total Orders',
                      allOrders.length.toString(),
                      Icons.receipt,
                      const Color(0xFFEF4444),
                    ),
                  ],
                );
              },
            ),
            
            const SizedBox(height: 32),
            
            // Quick Actions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Actions',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _showAddMealDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Add New Meal'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _loadAllData,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh Data'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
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

  Widget _buildUsersTab() {
    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'User Management',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            if (users.isEmpty)
              const Center(
                child: Text('No users found'),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Name', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Role', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('ID', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: users.map((user) {
                    return DataRow(
                      cells: [
                        DataCell(Text(user['name'] ?? 'N/A')),
                        DataCell(Text(user['email'] ?? 'N/A')),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: user['isAdmin'] == true ? Colors.red.shade100 : Colors.green.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              user['isAdmin'] == true ? 'Admin' : 'User',
                              style: TextStyle(
                                color: user['isAdmin'] == true ? Colors.red.shade700 : Colors.green.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        DataCell(Text(user['id'] ?? 'N/A')),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealsTab() {
    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Meal Management',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _showAddMealDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Meal'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (meals.isEmpty)
              const Center(
                child: Text('No meals found'),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: meals.length,
                itemBuilder: (context, index) {
                  final meal = meals[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey.shade300,
                        ),
                        child: meal.image != null && meal.image!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  meal.image!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(Icons.restaurant, color: Colors.grey.shade600);
                                  },
                                ),
                              )
                            : Icon(Icons.restaurant, color: Colors.grey.shade600),
                      ),
                      title: Text(meal.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(meal.description ?? 'No description'),
                          Text(
                            '\$${meal.price.toStringAsFixed(2)} • Stock: ${meal.quantity}',
                            style: TextStyle(
                              color: meal.quantity > 0 ? Colors.green : Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => _showEditMealDialog(meal),
                            icon: const Icon(Icons.edit, color: Colors.blue),
                          ),
                          IconButton(
                            onPressed: () => _deleteMeal(meal),
                            icon: const Icon(Icons.delete, color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersTab() {
    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Management',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            if (allOrders.isEmpty)
              const Center(
                child: Text('No orders found'),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: allOrders.length,
                itemBuilder: (context, index) {
                  final order = allOrders[index];
                  final orderItems = ordersWithDetails
                      .where((item) => item['order_id'] == order.id)
                      .toList();
                  final total = orderItems.fold(0.0, 
                      (sum, item) => sum + (item['total_price'] as num).toDouble());
                  
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ExpansionTile(
                      title: Text('Order #${order.id}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('User ID: ${order.userId}'),
                          Text('Status: ${order.status}'),
                          Text('Total: \$${total.toStringAsFixed(2)}'),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Delivery Address:',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text('N/A'),
                              const SizedBox(height: 16),
                              Text(
                                'Order Items:',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              ...orderItems.map((item) => Padding(
                                padding: const EdgeInsets.only(left: 16, top: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text('${item['name']} x${item['quantity']}'),
                                    ),
                                    Text('\$${(item['total_price'] as num).toStringAsFixed(2)}'),
                                  ],
                                ),
                              )),
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Total:',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '\$${total.toStringAsFixed(2)}',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ],
                          ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: const Color(0xFFD97706),
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/home'),
            child: const Text('Home', style: TextStyle(color: Colors.white)),
          ),

          TextButton(
            onPressed: _handleLogout,
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.dashboard)),
            Tab(text: 'Users', icon: Icon(Icons.people)),
            Tab(text: 'Meals', icon: Icon(Icons.restaurant_menu)),
            Tab(text: 'Orders', icon: Icon(Icons.receipt)),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildUsersTab(),
                _buildMealsTab(),
                _buildOrdersTab(),
              ],
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: color,
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6B7280), // gray-500
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddMealDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();
    final quantityController = TextEditingController();
    final imageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Meal'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Meal Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(
                  labelText: 'Price',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: imageController,
                decoration: const InputDecoration(
                  labelText: 'Image Path (e.g., images/meal.jpg)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty &&
                  descriptionController.text.isNotEmpty &&
                  priceController.text.isNotEmpty &&
                  quantityController.text.isNotEmpty) {
                
                final meal = Meal(
                  name: nameController.text,
                  description: descriptionController.text,
                  price: double.tryParse(priceController.text) ?? 0.0,
                  quantity: int.tryParse(quantityController.text) ?? 0,
                  image: imageController.text.isNotEmpty ? imageController.text : 'images/default.jpg',
                );

                final mealService = await MealServiceWeb.getInstance();
                final mealId = await mealService.addMeal(meal);
                
                Navigator.of(context).pop();
                
                if (mealId.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Meal added successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadAllData();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to add meal'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Add Meal'),
          ),
        ],
      ),
    );
  }

  void _showEditMealDialog(Meal meal) {
    final nameController = TextEditingController(text: meal.name);
    final descriptionController = TextEditingController(text: meal.description);
    final priceController = TextEditingController(text: meal.price.toString());
    final quantityController = TextEditingController(text: meal.quantity.toString());
    final imageController = TextEditingController(text: meal.image ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Meal'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Meal Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(
                  labelText: 'Price',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: imageController,
                decoration: const InputDecoration(
                  labelText: 'Image Path',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updatedMeal = meal.copyWith(
                name: nameController.text,
                description: descriptionController.text,
                price: double.tryParse(priceController.text) ?? meal.price,
                quantity: int.tryParse(quantityController.text) ?? meal.quantity,
                image: imageController.text,
              );

              final mealService = await MealServiceWeb.getInstance();
              final success = await mealService.updateMeal(updatedMeal);
              
              Navigator.of(context).pop();
              
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Meal updated successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadAllData();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Failed to update meal'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Update Meal'),
          ),
        ],
      ),
    );
  }

  void _deleteMeal(Meal meal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meal'),
        content: Text('Are you sure you want to delete "${meal.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final mealService = await MealServiceWeb.getInstance();
              final success = await mealService.deleteMeal(meal.id!);
              
              Navigator.of(context).pop();
              
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Meal deleted successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadAllData();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Failed to delete meal'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}