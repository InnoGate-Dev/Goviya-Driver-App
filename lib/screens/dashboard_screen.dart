import 'package:flutter/material.dart';
import 'package:goviya_driver/screens/notificationScreen.dart';
import 'package:goviya_driver/screens/pickup_list_screen.dart';
import 'package:goviya_driver/screens/profile_screen.dart';
import 'package:goviya_driver/screens/pickup_detail_screen.dart';
import 'package:goviya_driver/util/userData.dart';
import 'package:goviya_driver/widgets/custom_app_bar.dart';
import 'package:goviya_driver/widgets/pickup_card.dart';
import 'package:goviya_driver/widgets/stats_card.dart';
import 'package:goviya_driver/util/constants.dart';
import 'package:goviya_driver/models/pickup_item_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  String? userId;
  bool isLoading = true;
  List<PickupItem> pickupItems = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeDashboard();
    });
  }

  Future<void> _initializeDashboard() async {
    try {
      setState(() => isLoading = true);

      final id = await getUserId();
      if (id == null) throw Exception('User ID could not be retrieved');

      final pickups = await GetAllocatedPickupsAsObjects(id);

      setState(() {
        userId = id;
        pickupItems = pickups;
        isLoading = false;
      });
    } catch (e) {
      print('Error initializing dashboard: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading dashboard: $e')));
      }
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboardPage(),
          const PickupListScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppConstants.primaryColor,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Pickups'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildDashboardPage() {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Dashboard',
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              if (userId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NotificationScreen(driverId: userId!),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('User ID not available')),
                );
              }
            },
          ),
        ],
      ),
      body: _buildDashboardContent(),
    );
  }

  Widget _buildDashboardContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final inProgressCount =
        pickupItems
            .where((item) => item.status == PickupStatus.pendingPickup)
            .length;

    final completedCount =
        pickupItems
            .where((item) => item.status == PickupStatus.completed)
            .length;

    final recentItems = pickupItems.take(3).toList(); // Top 3 recent

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // Text(
                //   'Welcome back, ${DataService.currentUser.name}!',
                //   style: const TextStyle(
                //     fontSize: 24,
                //     fontWeight: FontWeight.bold,
                //     color: AppConstants.textPrimary,
                //   ),
                // ),
                const SizedBox(height: 8),
                const Text(
                  'Here\'s your pickup summary for today',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 140,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: StatsCard(
                    title: 'In Progress',
                    value: inProgressCount.toString(),
                    icon: Icons.local_shipping_outlined,
                    color: Colors.blue,
                  ),
                ),
                Expanded(
                  child: StatsCard(
                    title: 'Completed',
                    value: completedCount.toString(),
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
            ),
            child: Text(
              'Recent Pickups',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppConstants.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ...recentItems.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: PickupCard(
                item: item,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PickupDetailScreen(item: item),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
