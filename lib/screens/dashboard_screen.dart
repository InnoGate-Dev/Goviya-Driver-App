import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:goviya_driver/screens/notificationScreen.dart';
import 'package:goviya_driver/screens/pickup_list_screenpickup_list_screen.dart';
import 'package:goviya_driver/util/userData.dart';
import '../util/constants.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/stats_card.dart';
import '../widgets/pickup_card.dart';
import '../services/data_service.dart';
import '../models/pickup_item_model.dart';
import 'profile_screen.dart';
import 'pickup_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool isReady = false;
  int _selectedIndex = 0;
  String? userId;
  bool isLoading = true;

  void initState() {
    super.initState();
    // Load user ID and check bank details after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserId();
      setState(() {
        isReady = true;
      });
    });
  }

  Future<void> _loadUserId() async {
    try {
      setState(() {
        isLoading = true;
      });

      final id = await getUserId();
      if (id == null) {
        throw Exception('User ID could not be retrieved');
      }

      setState(() {
        userId = id;
      });

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading user data: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: AppConstants.backgroundColor,
      // Remove the app bar from here completely
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboardPage(), // Wrap dashboard content with its own Scaffold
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
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Pickups',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // Create a separate page widget for dashboard with its own app bar
  Widget _buildDashboardPage() {
    return Scaffold(
      // backgroundColor: AppConstants.backgroundColor,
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
    final pendingCount = DataService.pickupItems
        .where((item) => item.status == PickupStatus.pending)
        .length;
    final inProgressCount = DataService.pickupItems
        .where((item) => item.status == PickupStatus.inProgress)
        .length;
    final completedCount = DataService.pickupItems
        .where((item) => item.status == PickupStatus.completed)
        .length;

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
                Text(
                  'Welcome back, ${DataService.currentUser.name}!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimary,
                  ),
                ),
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
                    title: 'Pending',
                    value: pendingCount.toString(),
                    icon: Icons.pending_outlined,
                    color: Colors.orange,
                  ),
                ),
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
                    icon: Icons.check_circle_outlined,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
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
          ...DataService.pickupItems.take(3).map(
                (item) => PickupCard(
              item: item,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PickupDetailScreen(item: item),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}