import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../providers/app_state.dart';
import '../theme/food_theme.dart';
import '../models/food_item.dart';
import 'receipt_dialog.dart';

class PosView extends StatefulWidget {
  final AppState state;

  const PosView({super.key, required this.state});

  @override
  State<PosView> createState() => _PosViewState();
}

class _PosViewState extends State<PosView> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _deliveryChargeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_onPhoneChanged);
    _nameController.addListener(_onNameChanged);
    _discountController.addListener(_onDiscountChanged);
    _deliveryChargeController.addListener(_onDeliveryChargeChanged);
  }

  @override
  void dispose() {
    _phoneController.removeListener(_onPhoneChanged);
    _nameController.removeListener(_onNameChanged);
    _discountController.removeListener(_onDiscountChanged);
    _deliveryChargeController.removeListener(_onDeliveryChargeChanged);
    _phoneController.dispose();
    _nameController.dispose();
    _discountController.dispose();
    _deliveryChargeController.dispose();
    super.dispose();
  }

  void _onPhoneChanged() {
    final phone = _phoneController.text.trim();
    // Search existing customers
    final customerIndex = widget.state.customers.indexWhere(
      (c) => c.phone == phone,
    );
    if (customerIndex != -1) {
      final customer = widget.state.customers[customerIndex];
      // Only set if different to avoid cursor reset
      if (_nameController.text != customer.name) {
        _nameController.text = customer.name;
      }
    }
    widget.state.setCartCustomer(phone, _nameController.text.trim());
  }

  void _onNameChanged() {
    widget.state.setCartCustomer(
      _phoneController.text.trim(),
      _nameController.text.trim(),
    );
  }

  void _onDiscountChanged() {
    final val = double.tryParse(_discountController.text) ?? 0.0;
    widget.state.setCartDiscount(val);
  }

  void _onDeliveryChargeChanged() {
    final val = double.tryParse(_deliveryChargeController.text) ?? 0.0;
    widget.state.setCartDeliveryCharge(val);
  }

  void _clearCartInputs() {
    _phoneController.clear();
    _nameController.clear();
    _discountController.clear();
    _deliveryChargeController.clear();
    widget.state.clearCart();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        // Filter food items
        final filteredFoods = widget.state.foodItems.where((food) {
          final matchesSearch = food.name.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );
          final matchesCategory =
              _selectedCategory == 'All' || food.category == _selectedCategory;
          return matchesSearch && matchesCategory;
        }).toList();

        return Scaffold(
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 850;

              if (isWide) {
                // Split view: Catalogue on left (2/3 width), Cart on right (1/3 width)
                return Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: _buildCatalogueSection(filteredFoods),
                    ),
                    VerticalDivider(width: 1, color: FoodTheme.cardColor),
                    Expanded(
                      flex: 3,
                      child: Container(
                        color: FoodTheme.surfaceColor,
                        child: _buildCartSection(isBottomSheet: false),
                      ),
                    ),
                  ],
                );
              } else {
                // Mobile view: Catalog with sliding bottom cart bar
                return Stack(
                  children: [
                    _buildCatalogueSection(filteredFoods),
                    if (widget.state.cart.isNotEmpty)
                      _buildFloatingCartBar(context),
                  ],
                );
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildCatalogueSection(List<FoodItem> foods) {
    // Categories list based on items
    final categories = ['All', 'Mains', 'Snacks', 'Beverages', 'Desserts'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        80,
      ), // bottom padding for floating bar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search & Filter header
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      color: FoodTheme.textSecondary,
                    ),
                    hintText: 'Search delicious foods...',
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 16,
                    ),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Categories list
          SizedBox(
            height: 38,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    selectedColor: FoodTheme.primaryColor,
                    backgroundColor: FoodTheme.cardColor,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : FoodTheme.textSecondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    checkmarkColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedCategory = category;
                        });
                      }
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Food Catalogue Grid
          Expanded(
            child: foods.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant_menu,
                          size: 60,
                          color: FoodTheme.textSecondary.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No food items found.',
                          style: TextStyle(
                            color: FoodTheme.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, gridConstraints) {
                      final cols = gridConstraints.maxWidth > 500 ? 3 : 2;
                      return GridView.builder(
                        itemCount: foods.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          childAspectRatio: 0.85,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                        ),
                        itemBuilder: (context, index) {
                          final food = foods[index];
                          final cartQty = widget.state.cart[food.id] ?? 0;

                          return _buildFoodCard(food, cartQty);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodCard(FoodItem food, int cartQty) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => widget.state.addToCart(food),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category visual placeholder
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: FoodTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Icon(
                          _getCategoryIcon(food.category),
                          color: FoodTheme.primaryColor.withValues(alpha: 0.8),
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    food.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: FoodTheme.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    food.portion,
                    style: const TextStyle(
                      fontSize: 11,
                      color: FoodTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    FoodTheme.formatLKR(food.price),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: FoodTheme.secondaryColor,
                    ),
                  ),
                ],
              ),
            ),
            // Cart badge indicator
            if (cartQty > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: FoodTheme.secondaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$cartQty',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'mains':
        return Icons.dinner_dining;
      case 'snacks':
        return Icons.cookie;
      case 'beverages':
        return Icons.local_bar;
      case 'desserts':
        return Icons.icecream;
      default:
        return Icons.restaurant;
    }
  }

  Widget _buildFloatingCartBar(BuildContext context) {
    return Positioned(
      bottom: 16,
      left: 16,
      right: 16,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: FoodTheme.primaryColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: FoodTheme.primaryColor.withValues(alpha: 0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: InkWell(
          onTap: () => _showCartBottomSheet(context),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.shopping_basket, color: Colors.white),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.state.cartItems.fold(0, (sum, item) => sum + item.quantity)} items selected',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const Text(
                          'Tap to view cart details',
                          style: TextStyle(color: Colors.white70, fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  FoodTheme.formatLKR(widget.state.cartTotal),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCartBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FoodTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: DraggableScrollableSheet(
            initialChildSize: 0.85,
            maxChildSize: 0.9,
            minChildSize: 0.5,
            expand: false,
            builder: (context, scrollController) {
              return ListenableBuilder(
                listenable: widget.state,
                builder: (context, _) {
                  return _buildCartSection(
                    isBottomSheet: true,
                    scrollController: scrollController,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCartSection({
    required bool isBottomSheet,
    ScrollController? scrollController,
  }) {
    final cartItems = widget.state.cartItems;

    final titleRow = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Current Basket',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: FoodTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
          onPressed: () {
            _clearCartInputs();
            if (isBottomSheet) Navigator.pop(context);
          },
          tooltip: 'Clear Cart',
        ),
      ],
    );

    final List<Widget> itemsList = cartItems.isEmpty
        ? [
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Your basket is empty.',
                  style: TextStyle(color: FoodTheme.textSecondary),
                ),
              ),
            )
          ]
        : cartItems.map((item) {
            final food = widget.state.foodItems.firstWhere(
              (f) => f.id == item.foodItemId,
            );
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 10.0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.portion} • ${FoodTheme.formatLKR(item.price)}',
                            style: const TextStyle(
                              color: FoodTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            size: 20,
                          ),
                          onPressed: () => widget.state.removeFromCart(food),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${item.quantity}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(
                            Icons.add_circle_outline,
                            size: 20,
                          ),
                          onPressed: () => widget.state.addToCart(food),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList();

    final customerSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer Reference',
          style: TextStyle(
            color: FoodTheme.textSecondary,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.phone, size: 16),
                  hintText: 'Phone number',
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  counterText: '', // Keep visual alignment clean
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person, size: 16),
                  hintText: 'Customer name',
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    final discountSection = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Discount (LKR)',
                style: TextStyle(
                  color: FoodTheme.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _discountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.discount, size: 16),
                  hintText: 'e.g. 100',
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delivery Charge (LKR)',
                style: TextStyle(
                  color: FoodTheme.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _deliveryChargeController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.delivery_dining, size: 16),
                  hintText: 'e.g. 150',
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final totalsSection = Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Subtotal',
              style: TextStyle(color: FoodTheme.textSecondary),
            ),
            Text(
              FoodTheme.formatLKR(widget.state.cartSubtotal),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Discount',
              style: TextStyle(color: FoodTheme.textSecondary),
            ),
            Text(
              '- ${FoodTheme.formatLKR(widget.state.cartDiscount)}',
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        if (widget.state.cartDeliveryCharge > 0) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Delivery Charge',
                style: TextStyle(color: FoodTheme.textSecondary),
              ),
              Text(
                '+ ${FoodTheme.formatLKR(widget.state.cartDeliveryCharge)}',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total Bill',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              FoodTheme.formatLKR(widget.state.cartTotal),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: FoodTheme.secondaryColor,
              ),
            ),
          ],
        ),
      ],
    );

    final placeOrderButton = SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: cartItems.isEmpty
            ? null
            : () async {
                final placedOrder = await widget.state.placeOrder();
                if (!mounted) return;
                if (placedOrder != null) {
                  _clearCartInputs();
                  if (isBottomSheet) {
                    // pop bottom sheet
                    Navigator.pop(context);
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: const [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 8),
                          Text('Order placed successfully!'),
                        ],
                      ),
                      backgroundColor: FoodTheme.accentColor,
                    ),
                  );
                  // Open Receipt Dialog automatically
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => ReceiptDialog(order: placedOrder),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to place order.'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              },
        child: const Text('Place Order'),
      ),
    );

    if (!isBottomSheet) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            titleRow,
            const SizedBox(height: 12),
            Expanded(
              child: cartItems.isEmpty
                  ? const Center(
                      child: Text(
                        'Your basket is empty.',
                        style: TextStyle(color: FoodTheme.textSecondary),
                      ),
                    )
                  : ListView(
                      children: itemsList,
                    ),
            ),
            const Divider(color: FoodTheme.cardColor, height: 24),
            customerSection,
            const SizedBox(height: 12),
            discountSection,
            const Divider(color: FoodTheme.cardColor, height: 24),
            totalsSection,
            const SizedBox(height: 16),
            placeOrderButton,
          ],
        ),
      );
    }

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(16.0),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: FoodTheme.textSecondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        titleRow,
        const SizedBox(height: 12),
        ...itemsList,
        const Divider(color: FoodTheme.cardColor, height: 24),
        customerSection,
        const SizedBox(height: 12),
        discountSection,
        const Divider(color: FoodTheme.cardColor, height: 24),
        totalsSection,
        const SizedBox(height: 16),
        placeOrderButton,
      ],
    );
  }
}
