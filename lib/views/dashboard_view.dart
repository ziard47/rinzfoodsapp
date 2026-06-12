import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../theme/food_theme.dart';
import '../models/order.dart';

class DashboardView extends StatelessWidget {
  final AppState state;

  const DashboardView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final double today = state.todayEarnings;
        final double week = state.weekEarnings;
        final double month = state.monthEarnings;
        final double year = state.yearEarnings;

        final int todayQty = state.todayOrderCount;
        final int weekQty = state.weekOrderCount;
        final int monthQty = state.monthOrderCount;
        final int yearQty = state.yearOrderCount;

        // Active Orders counts
        final int pendingCount = state.orders.where((o) => o.status == OrderStatus.pending).length;
        final int inProgressCount = state.orders.where((o) => o.status == OrderStatus.inProgress).length;

        return Scaffold(
          body: RefreshIndicator(
            onRefresh: () => state.loadData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Card
                    _buildHeader(context),
                    const SizedBox(height: 24),

                    // Active Kitchen Queue Overview
                    _buildActiveQueueOverview(context, pendingCount, inProgressCount),
                    const SizedBox(height: 24),

                    // Earnings Summaries
                    Text(
                      'Earnings Report',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: FoodTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildEarningsGrid(context, today, todayQty, week, weekQty, month, monthQty, year, yearQty),
                    const SizedBox(height: 24),

                    // Custom Weekly Sales Chart
                    Text(
                      'Weekly Revenue (LKR)',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: FoodTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildWeeklyChart(context),
                    const SizedBox(height: 24),

                    // Top Dishes
                    Text(
                      'Top Selling Dishes',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: FoodTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildTopDishes(context),
                    const SizedBox(height: 32),
                    Center(
                      child: Text(
                        'Developed by Mohomed Ziard | Voltrex Digital',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 0.5,
                          color: FoodTheme.textSecondary.withValues(alpha: 0.5),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final now = DateTime.now();
    String greeting = "Good morning, Chef!";
    if (now.hour >= 12 && now.hour < 17) {
      greeting = "Good afternoon, Chef!";
    } else if (now.hour >= 17) {
      greeting = "Good evening, Chef!";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [FoodTheme.primaryColor, Color(0xFFAD2A05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: FoodTheme.primaryColor.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white24,
                child: Icon(Icons.restaurant, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Here is what's cooking today in Rinz Foods.",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveQueueOverview(BuildContext context, int pending, int inProgress) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FoodTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FoodTheme.cardColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kitchen Station Queue',
            style: TextStyle(
              color: FoodTheme.textSecondary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Pending Counter
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: FoodTheme.pendingColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: FoodTheme.pendingColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.inbox, color: FoodTheme.pendingColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Pending (New)', style: TextStyle(fontSize: 12, color: FoodTheme.textSecondary), overflow: TextOverflow.ellipsis),
                            Text(
                              '$pending',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: FoodTheme.textPrimary),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // In Progress Counter
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: FoodTheme.inProgressColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: FoodTheme.inProgressColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department, color: FoodTheme.inProgressColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Sizzling', style: TextStyle(fontSize: 12, color: FoodTheme.textSecondary), overflow: TextOverflow.ellipsis),
                            Text(
                              '$inProgress',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: FoodTheme.textPrimary),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildEarningsGrid(
    BuildContext context,
    double today,
    int todayOrders,
    double week,
    int weekOrders,
    double month,
    int monthOrders,
    double year,
    int yearOrders,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Multi-column based on screen size (2 columns for phone, 4 for tablet)
        final columns = constraints.maxWidth > 600 ? 4 : 2;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          childAspectRatio: 1.6,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _buildStatCard(context, "Today's Harvest", today, todayOrders, Icons.today, FoodTheme.secondaryColor),
            _buildStatCard(context, "Weekly Banquet", week, weekOrders, Icons.view_week, FoodTheme.primaryColor),
            _buildStatCard(context, "Monthly Feast", month, monthOrders, Icons.calendar_month, FoodTheme.accentColor),
            _buildStatCard(context, "Annual Earnings", year, yearOrders, Icons.stars, Colors.teal),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    double amount,
    int orderCount,
    IconData icon,
    Color accent,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: FoodTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(icon, color: accent.withValues(alpha: 0.8), size: 16),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              FoodTheme.formatLKR(amount),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: FoodTheme.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '$orderCount orders completed',
              style: TextStyle(
                fontSize: 10,
                color: FoodTheme.textSecondary.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart(BuildContext context) {
    final data = state.dailyEarningsForLast7Days;
    final labels = state.labelsForLast7Days;

    double maxVal = 0.0;
    for (final val in data) {
      if (val > maxVal) maxVal = val;
    }
    if (maxVal == 0.0) maxVal = 1000.0; // Default scaling factor

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 180,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(data.length, (index) {
                  final double val = data[index];
                  final String label = labels[index];
                  final double ratio = val / maxVal;
                  final double barHeight = ratio * 120; // Max visual height is 120

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Hover value text or simple number on top
                      if (val > 0)
                        Text(
                          val >= 1000 ? '${(val / 1000).toStringAsFixed(1)}k' : val.toStringAsFixed(0),
                          style: const TextStyle(fontSize: 9, color: FoodTheme.secondaryColor, fontWeight: FontWeight.bold),
                        )
                      else
                        const Text('0', style: TextStyle(fontSize: 9, color: Colors.transparent)),
                      const SizedBox(height: 4),
                      // The visual bar
                      Container(
                        width: 20,
                        height: barHeight < 4 ? 4 : barHeight,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              FoodTheme.primaryColor,
                              FoodTheme.secondaryColor.withValues(alpha: 0.8),
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        style: const TextStyle(fontSize: 11, color: FoodTheme.textSecondary, fontWeight: FontWeight.bold),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopDishes(BuildContext context) {
    final topDishes = state.topSellingItems;

    if (topDishes.isEmpty) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.dinner_dining, size: 48, color: FoodTheme.textSecondary.withValues(alpha: 0.3)),
                const SizedBox(height: 8),
                const Text(
                  'No orders completed yet today.',
                  style: TextStyle(color: FoodTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final top5 = topDishes.entries.take(5).toList();
    final int maxSales = top5.first.value;

    return Card(
      margin: EdgeInsets.zero,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: top5.length,
        separatorBuilder: (context, index) => Divider(color: FoodTheme.cardColor.withValues(alpha: 0.5), height: 1),
        itemBuilder: (context, index) {
          final entry = top5[index];
          final String dishName = entry.key;
          final int sales = entry.value;
          final double progress = sales / maxSales;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dishName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: FoodTheme.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: FoodTheme.secondaryColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$sales sold',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: FoodTheme.secondaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: FoodTheme.surfaceColor,
                    valueColor: const AlwaysStoppedAnimation<Color>(FoodTheme.primaryColor),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
