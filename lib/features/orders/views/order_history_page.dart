import 'package:flutter/material.dart';
import 'package:ecommerce_web/state/app_state_provider.dart';
import 'package:ecommerce_web/state/app_state.dart';
import 'package:ecommerce_web/features/orders/models/order.dart';
import 'package:ecommerce_web/core/responsive/responsive_layout.dart';
import 'package:ecommerce_web/core/widgets/custom_text_field.dart';
import 'package:ecommerce_web/core/widgets/action_button.dart';
import 'package:ecommerce_web/features/orders/views/order_tracking_page.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  bool _isEditingProfile = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pre-populate profile fields with mock data
    _nameController = TextEditingController(text: 'John Doe');
    _emailController = TextEditingController(text: 'john.doe@example.com');
    _phoneController = TextEditingController(text: '+1 (555) 019-9234');
    _addressController = TextEditingController(text: '123 Cyberpunk Avenue, Neo Tokyo');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateProvider.of(context);
    final orders = appState.orders;

    final double padding = context.responsiveValue(mobile: 16.0, tablet: 24.0, desktop: 32.0);

    Widget profileCard = Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Customer Profile',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        if (_isEditingProfile) {
                          if (_formKey.currentState!.validate()) {
                            _isEditingProfile = false;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Profile updated successfully (Mock)!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        } else {
                          _isEditingProfile = true;
                        }
                      });
                    },
                    icon: Icon(_isEditingProfile ? Icons.check : Icons.edit, size: 16),
                    label: Text(_isEditingProfile ? 'Save' : 'Edit'),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _nameController,
                label: 'Name',
                readOnly: !_isEditingProfile,
                validator: (val) => val == null || val.trim().isEmpty ? 'Name cannot be empty' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                label: 'Email',
                readOnly: !_isEditingProfile,
                keyboardType: TextInputType.emailAddress,
                validator: (val) => val == null || val.trim().isEmpty ? 'Email cannot be empty' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                label: 'Phone',
                readOnly: !_isEditingProfile,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _addressController,
                label: 'Shipping Address',
                readOnly: !_isEditingProfile,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );

    Widget ordersList = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Order History',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        if (orders.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Icon(Icons.history_toggle_off, size: 48, color: theme.disabledColor),
                const SizedBox(height: 12),
                Text('No orders placed yet', style: TextStyle(color: theme.disabledColor)),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: orders.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final order = orders[index];
              final isTracking = appState.activeTrackingOrderId == order.id;

              return Card(
                color: isTracking ? theme.colorScheme.primary.withOpacity(0.02) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isTracking ? theme.colorScheme.primary : const Color(0xFFE2E8F0),
                    width: isTracking ? 1.5 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    appState.selectTrackingOrder(order.id);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    order.id,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (isTracking)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'TRACKING',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 8,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${order.items.length} items • Total: \$${order.total.toStringAsFixed(2)}',
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Placed on ${order.timestamp.month}/${order.timestamp.day}/${order.timestamp.year} at ${order.timestamp.hour}:${order.timestamp.minute.toString().padLeft(2, '0')}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: order.status.color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            order.status.name.toUpperCase(),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: order.status.color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );

    Widget trackingPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Live Tracking Panel',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        const OrderTrackingPage(),
      ],
    );

    // Responsive Columns Layout
    Widget layoutContent = context.isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column: Profile card + Order history
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    profileCard,
                    const SizedBox(height: 24),
                    ordersList,
                  ],
                ),
              ),
              const SizedBox(width: 32),
              // Right column: Live Tracking
              Expanded(
                flex: 1,
                child: trackingPane,
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              profileCard,
              const SizedBox(height: 24),
              trackingPane,
              const SizedBox(height: 32),
              ordersList,
            ],
          );

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: layoutContent,
      ),
    );
  }
}
