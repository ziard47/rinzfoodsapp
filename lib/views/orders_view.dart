import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../theme/food_theme.dart';
import '../models/order.dart';
import 'receipt_dialog.dart';

class OrdersView extends StatelessWidget {
  final AppState state;

  const OrdersView({super.key, required this.state});

  String _formatTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.isNegative) {
      return 'Just now';
    }
    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${dt.day}/${dt.month} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: const PreferredSize(
          preferredSize: Size.fromHeight(48),
          child: TabBar(
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inbox, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Received',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_fire_department, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Getting Ready',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Served',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            indicatorColor: FoodTheme.secondaryColor,
            labelColor: FoodTheme.secondaryColor,
            unselectedLabelColor: FoodTheme.textSecondary,
          ),
        ),
        body: ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final pendingOrders = state.orders
                .where((o) => o.status == OrderStatus.pending)
                .toList();
            final inProgressOrders = state.orders
                .where((o) => o.status == OrderStatus.inProgress)
                .toList();
            final completedOrders = state.orders
                .where((o) => o.status == OrderStatus.completed)
                .toList();

            return TabBarView(
              children: [
                _buildOrderList(context, pendingOrders, OrderStatus.pending),
                _buildOrderList(
                  context,
                  inProgressOrders,
                  OrderStatus.inProgress,
                ),
                _buildOrderList(
                  context,
                  completedOrders,
                  OrderStatus.completed,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrderList(
    BuildContext context,
    List<Order> orders,
    OrderStatus status,
  ) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getStatusIcon(status),
              size: 64,
              color: FoodTheme.textSecondary.withValues(alpha: 0.2),
            ),
            const SizedBox(height: 12),
            Text(
              _getEmptyStateMessage(status),
              style: const TextStyle(
                color: FoodTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(context, order);
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    Color statusColor = FoodTheme.pendingColor;
    if (order.status == OrderStatus.inProgress) {
      statusColor = FoodTheme.inProgressColor;
    } else if (order.status == OrderStatus.completed) {
      statusColor = FoodTheme.completedColor;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: FoodTheme.textSecondary,
          collapsedIconColor: FoodTheme.textSecondary,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  'Order #${order.id != null && order.id!.length > 8 ? order.id!.substring(0, 8) : order.id}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: statusColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  order.customerName ?? 'Walk-in Customer',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: FoodTheme.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatTimeAgo(order.createdAt),
                  style: const TextStyle(
                    color: FoodTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
                Text(
                  FoodTheme.formatLKR(order.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: FoodTheme.secondaryColor,
                  ),
                ),
              ],
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: FoodTheme.surfaceColor),
                  // Order Details
                  if (order.customerPhone != null) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.phone,
                          size: 14,
                          color: FoodTheme.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Phone: ${order.customerPhone}',
                          style: const TextStyle(
                            color: FoodTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  // Items Title
                  const Text(
                    'Ordered Items:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: FoodTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Items list
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.quantity}x ${item.name} (${item.portion})',
                              style: const TextStyle(
                                fontSize: 13,
                                color: FoodTheme.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            FoodTheme.formatLKR(item.price * item.quantity),
                            style: const TextStyle(
                              fontSize: 13,
                              color: FoodTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(color: FoodTheme.surfaceColor),
                  // Subtotal & Discount
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Subtotal',
                        style: TextStyle(
                          fontSize: 12,
                          color: FoodTheme.textSecondary,
                        ),
                      ),
                      Text(
                        FoodTheme.formatLKR(order.subtotal),
                        style: const TextStyle(
                          fontSize: 12,
                          color: FoodTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (order.discount > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Discount',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.redAccent,
                          ),
                        ),
                        Text(
                          '- ${FoodTheme.formatLKR(order.discount)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (order.deliveryCharge > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Delivery Charge',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green,
                          ),
                        ),
                        Text(
                          '+ ${FoodTheme.formatLKR(order.deliveryCharge)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Bill',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: FoodTheme.textPrimary,
                        ),
                      ),
                      Text(
                        FoodTheme.formatLKR(order.total),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: FoodTheme.secondaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Actions row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // View Receipt Button
                      IconButton(
                        icon: const Icon(
                          Icons.receipt_long,
                          color: FoodTheme.secondaryColor,
                          size: 20,
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => ReceiptDialog(order: order),
                          );
                        },
                        tooltip: 'View Receipt',
                      ),
                      const SizedBox(width: 8),
                      // Delete order button (red/trash) - hide for completed/delivered orders
                      if (order.status != OrderStatus.completed) ...[
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                          onPressed: () => _confirmDelete(context, order.id!),
                          tooltip: 'Cancel Order',
                        ),
                        const Spacer(),
                      ],
                      // Process action button
                      if (order.status == OrderStatus.pending)
                        ElevatedButton.icon(
                          onPressed: () =>
                              _confirmStartPrepping(context, order.id!),
                          icon: const Icon(
                            Icons.local_fire_department,
                            size: 16,
                          ),
                          label: const Text('Start Prepping'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FoodTheme.inProgressColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else if (order.status == OrderStatus.inProgress)
                        ElevatedButton.icon(
                          onPressed: () =>
                              _confirmMarkDelivered(context, order.id!),
                          icon: const Icon(Icons.delivery_dining, size: 16),
                          label: const Text('Mark Delivered'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FoodTheme.completedColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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

  void _confirmDelete(BuildContext context, String orderId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancel Order?'),
          content: Text(
            'Are you sure you want to permanently cancel and delete Order #$orderId? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('NO, KEEP IT'),
            ),
            ElevatedButton(
              onPressed: () {
                state.deleteOrder(orderId);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Order #$orderId has been cancelled/deleted.',
                    ),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text('Yes, Cancel Order'),
            ),
          ],
        );
      },
    );
  }

  void _confirmStartPrepping(BuildContext context, String orderId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Start Prepping?'),
          content: Text(
            'Are you sure you want to start prepping Order #$orderId?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                state.updateOrderStatus(orderId, OrderStatus.inProgress);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Order #$orderId is now getting ready!'),
                    backgroundColor: FoodTheme.accentColor,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: FoodTheme.inProgressColor,
              ),
              child: const Text('Start Prepping'),
            ),
          ],
        );
      },
    );
  }

  void _confirmMarkDelivered(BuildContext context, String orderId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Mark Delivered?'),
          content: Text(
            'Are you sure you want to mark Order #$orderId as delivered?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                state.updateOrderStatus(orderId, OrderStatus.completed);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Order #$orderId marked as delivered!'),
                    backgroundColor: FoodTheme.accentColor,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: FoodTheme.completedColor,
              ),
              child: const Text('Mark Delivered'),
            ),
          ],
        );
      },
    );
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.inbox;
      case OrderStatus.inProgress:
        return Icons.local_fire_department;
      case OrderStatus.completed:
        return Icons.check_circle;
    }
  }

  String _getEmptyStateMessage(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'No received orders in the queue.';
      case OrderStatus.inProgress:
        return 'Nothing is currently cooking in the kitchen.';
      case OrderStatus.completed:
        return 'No completed orders in the record yet.';
    }
  }
}
