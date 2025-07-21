import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:goviya_driver/util/stateManager.dart';
import '../models/pickup_item_model.dart';
import 'package:url_launcher/url_launcher.dart';

class PickupDetailScreen extends StatefulWidget {
  final PickupItem item;

  const PickupDetailScreen({super.key, required this.item});

  @override
  State<PickupDetailScreen> createState() => _PickupDetailScreenState();
}

class _PickupDetailScreenState extends State<PickupDetailScreen>
    with TickerProviderStateMixin {
  late PickupItem _item;
  late AnimationController _statusAnimationController;
  late Animation<double> _statusAnimation;
  bool _isUpdatingStatus = false;
  bool _isValidatingReference = false;
  final StateManager _stateManager = StateManager();
  @override
  void initState() {
    super.initState();
    _item = widget.item;
    print("Items: ${_item.status}");
    print("Allocation ID: ${_item.allocationId}");
    print("Notification ID: ${_item.notificationId}");
    _statusAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _statusAnimation = CurvedAnimation(
      parent: _statusAnimationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _statusAnimationController.dispose();
    super.dispose();
  }

  // Status Management Methods
  Future<void> _handleStatusUpdate(PickupStatus newStatus) async {
    switch (newStatus) {
      case PickupStatus.ontheway:
        await _startPickup();
        break;
      case PickupStatus.completed:
        await _markAsCompleted();
        break;
      case PickupStatus.pendingPickup:
        break;
      case PickupStatus.picked:
        break;
      case PickupStatus.error:
        break;
    }
  }

  Future<void> _startPickup() async {
    if (_isUpdatingStatus) return;

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      // Update status in Firestore
      //await _updatePickupStatus(PickupStatus.Ontheway);
      await _stateManager.updateToOnTheWayDriverAllocation(
        _item.notificationId,
      );
      await _stateManager.updateToOnTheWayHarvestNotification(
        _item.notificationId,
      );
      setState(() {
        _item = _item.copyWith(allocationStatus: 'On the Way');
        _isUpdatingStatus = false;
      });

      _showSuccessMessage('Pickup started successfully');
    } catch (e) {
      _handleStatusUpdateError(e);
    }
  }

  Future<void> _handlePickHarvest() async {
    final referenceNumber = await _showReferenceNumberDialog();
    if (referenceNumber != null && referenceNumber.isNotEmpty) {
      await _validateReferenceNumber(referenceNumber);
    }
  }

  Future<String?> _showReferenceNumberDialog() async {
    final TextEditingController controller = TextEditingController();

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(
                'Enter Reference Number',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Please enter the reference number to proceed with harvest pickup.',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      labelText: 'Reference Number',
                      hintText: 'Enter reference number',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.numbers),
                    ),
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.characters,
                    onChanged: (value) {
                      setState(() {}); // Refresh to update button state
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed:
                      controller.text.trim().isEmpty
                          ? null
                          : () =>
                              Navigator.of(context).pop(controller.text.trim()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<String?> _setActualAmount() async {
    final TextEditingController controller = TextEditingController();

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text(
                'Enter Reference Number',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ..._item.products.asMap().entries.map((entry) {
                      final index = entry.key;
                      final product = entry.value;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index < _item.products.length - 1 ? 16 : 0,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade200,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue.shade600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.productName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Quantity: ${product.amount}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }


  Future<void> _validateReferenceNumber(String referenceNumber) async {
    setState(() {
      _isValidatingReference = true;
    });

    try {
      // Validate reference number
      bool isValid = await _validateReference(referenceNumber);

      if (isValid) {
        // Update status to show "Mark as Completed" button
        setState(() {
          _item = _item.copyWith(allocationStatus: 'On the Way');
          _isValidatingReference = false;
        });

        _showSuccessMessage('Reference number validated successfully');
        _markAsCompleted();
      } else {
        setState(() {
          _isValidatingReference = false;
        });
        _showErrorMessage('Invalid reference number. Please try again.');
      }
    } catch (e) {
      setState(() {
        _isValidatingReference = false;
      });
      _showErrorMessage(
        'Failed to validate reference number. Please try again.',
      );
    }
  }

  Future<void> _markAsCompleted() async {
    if (_isUpdatingStatus) return;

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      // Update status in Firestore
      //await _completePickup();
      await _stateManager.updateToPickupDriverAllocation(_item.notificationId);
      await _stateManager.updateToPickupHarvestNotification(
        _item.notificationId,
      );
      setState(() {
        _item = _item.copyWith(allocationStatus: 'completed');
        _isUpdatingStatus = false;
      });

      _showSuccessMessage('Pickup marked as completed');
    } catch (e) {
      _handleStatusUpdateError(e);
    }
  }

  Future<bool> _validateReference(String referenceNumber) async {
    // Simulate API call for validation
    await Future.delayed(const Duration(seconds: 2));
    return referenceNumber == _item.referenceNumber;
  }

  // Future<void> _completePickup() async {
  //   await _db.collection('driver_allocation').doc(_item.allocationId).update({
  //     'status': 'completed',
  //   });
  // }

  // UI Helper Methods
  void _handleStatusUpdateError(dynamic error) {
    setState(() {
      _isUpdatingStatus = false;
    });
    _showErrorMessage('Failed to update status. Please try again.');
  }

  void _showSuccessMessage(String message) {
    _statusAnimationController.forward().then((_) {
      _statusAnimationController.reverse();
    });

    HapticFeedback.lightImpact();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  // Button Configuration
  Map<String, dynamic> _getButtonConfig() {
    switch (_item.status) {
      case PickupStatus.pendingPickup:
        return {
          'text': 'Start Pickup',
          'color': Colors.blue.shade600,
          'onPressed': () => _handleStatusUpdate(PickupStatus.ontheway),
        };
      case PickupStatus.ontheway:
        return {
          'text': 'Pick Harvest',
          'color': Colors.orange.shade600,
          'onPressed': _handlePickHarvest,
        };
      case PickupStatus.picked:
        return {
          'text': 'Pickup Completed',
          'color': Colors.green.shade600,
          'onPressed': null,
        };
      case PickupStatus.error:
        return {
          'text': 'Error',
          'color': Colors.red.shade600,
          'onPressed': null,
        };
      default:
        return {
          'text': 'Unknown',
          'color': Colors.grey.shade600,
          'onPressed': null,
        };
    }
  }

  Color _getStatusColor(PickupStatus status) {
    switch (status) {
      case PickupStatus.pendingPickup:
        return Colors.amber.shade600;
      case PickupStatus.ontheway:
        return Colors.purple.shade600;
      case PickupStatus.picked:
        return Colors.yellow.shade600;
      case PickupStatus.completed:
        return Colors.green.shade600;
      case PickupStatus.error:
        return Colors.red.shade600;
    }
  }

  IconData _getStatusIcon(PickupStatus status) {
    switch (status) {
      case PickupStatus.pendingPickup:
        return Icons.schedule;
      case PickupStatus.ontheway:
        return Icons.local_shipping;
      case PickupStatus.completed:
        return Icons.check_circle;
      case PickupStatus.error:
        return Icons.error;
      case PickupStatus.picked:
        return Icons.local_shipping;
    }
  }

  String _getStatusText(PickupStatus status) {
    switch (status) {
      case PickupStatus.pendingPickup:
        return 'Pending Pickup';
      case PickupStatus.ontheway:
        return 'On the Way';
      case PickupStatus.completed:
        return 'Completed';
      case PickupStatus.picked:
        return 'picked';
      case PickupStatus.error:
        return 'Error';
    }
  }

  double _getProgressValue() {
    switch (_item.status) {
      case PickupStatus.pendingPickup:
        return 0.2;
      case PickupStatus.ontheway:
        return 0.4;
      case PickupStatus.picked:
        return 0.6;
      case PickupStatus.completed:
        return 1.0;
      case PickupStatus.error:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttonConfig = _getButtonConfig();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Pickup Details',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Status Progress Header
            Container(
              width: double.infinity,
              color: Colors.white,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                    child: Row(
                      children: [
                        AnimatedBuilder(
                          animation: _statusAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: 1.0 + (_statusAnimation.value * 0.1),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(
                                    _item.status,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  _getStatusIcon(_item.status),
                                  color: _getStatusColor(_item.status),
                                  size: 24,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getStatusText(_item.status),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusColor(_item.status),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _getProgressValue(),
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getStatusColor(_item.status),
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Main Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Title Card
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _item.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_item.notes.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.amber.shade200,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.note_alt_outlined,
                                  size: 18,
                                  color: Colors.amber.shade700,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _item.notes,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.amber.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Farmer Information Card
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeader(
                          icon: Icons.person,
                          title: 'Farmer Information',
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow(
                          icon: Icons.person_outline,
                          label: 'Farmer Name',
                          value: _item.farmerName,
                          showDivider: true,
                        ),
                        _buildDetailRow(
                          icon: Icons.phone_outlined,
                          label: 'Contact Number',
                          value: _item.farmerContactNumber,
                          showDivider: true,
                        ),
                        _buildDetailRow(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: _item.farmerEmail,
                          showDivider: true,
                        ),
                        _buildDetailRow(
                          icon: Icons.location_city_outlined,
                          label: 'District',
                          value: _item.farmerDistrict,
                          showDivider: true,
                        ),
                        _buildDetailRow(
                          icon: Icons.map_outlined,
                          label: 'Province',
                          value: _item.farmerProvince,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Pickup Location Card
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeader(
                          icon: Icons.location_on,
                          title: 'Pickup Location',
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow(
                          icon: Icons.place,
                          label: 'Pickup Address',
                          value: _item.address,
                          showDivider: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Products Card
                  if (_item.products.isNotEmpty)
                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionHeader(
                            icon: Icons.inventory_2_outlined,
                            title: 'Products to Pickup',
                            subtitle: '${_item.products.length} items',
                          ),
                          const SizedBox(height: 20),
                          ..._item.products.asMap().entries.map((entry) {
                            final index = entry.key;
                            final product = entry.value;
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom:
                                    index < _item.products.length - 1 ? 16 : 0,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${index + 1}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.blue.shade600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.productName,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Quantity: ${product.amount}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),

                          // Total Price Section
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.green.shade200,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.account_balance_wallet_outlined,
                                      color: Colors.green.shade600,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Total Value',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Rs. ${_item.totalPrice.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  if (_item.status != PickupStatus.completed) ...[
                    // Primary Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed:
                            (_isUpdatingStatus || _isValidatingReference)
                                ? null
                                : buttonConfig['onPressed'],
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonConfig['color'],
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child:
                            (_isUpdatingStatus || _isValidatingReference)
                                ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : Text(
                                  buttonConfig['text'],
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Secondary Actions
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                HapticFeedback.lightImpact();

                                // Show confirmation dialog
                                bool? shouldCall = await showDialog<bool>(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text('Make Phone Call'),
                                      content: const Text(
                                        'Do you want to make a phone call?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed:
                                              () => Navigator.of(
                                                context,
                                              ).pop(false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed:
                                              () => Navigator.of(
                                                context,
                                              ).pop(true),
                                          child: const Text('Call'),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                if (shouldCall == true) {
                                  final String phoneNumber =
                                      _item.farmerContactNumber;

                                  if (phoneNumber.isNotEmpty) {
                                    final Uri phoneUri = Uri(
                                      scheme: 'tel',
                                      path: phoneNumber,
                                    );

                                    try {
                                      if (await canLaunchUrl(phoneUri)) {
                                        await launchUrl(phoneUri);
                                      } else {
                                        _showErrorMessage(
                                          'Unable to make phone call',
                                        );
                                      }
                                    } catch (e) {
                                      _showErrorMessage(
                                        'Error making phone call: $e',
                                      );
                                    }
                                  } else {
                                    _showErrorMessage(
                                      'Phone number not available',
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.phone, size: 18),
                              label: const Text('Call'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.green.shade600,
                                side: BorderSide(color: Colors.green.shade600),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    bool isClickable = false,
    VoidCallback? onTap,
    bool showDivider = false,
  }) {
    Widget content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: Colors.grey.shade600),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: isClickable ? Colors.blue.shade600 : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (isClickable)
          Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
      ],
    );

    Widget result =
        isClickable
            ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: content,
              ),
            )
            : content;

    return Column(
      children: [
        result,
        if (showDivider) ...[
          const SizedBox(height: 20),
          Divider(color: Colors.grey.shade200, thickness: 1, height: 1),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const _SectionHeader({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 22, color: Colors.blue.shade600),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
