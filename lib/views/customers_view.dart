import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../providers/app_state.dart';
import '../theme/food_theme.dart';
import '../models/customer.dart';

class CustomersView extends StatefulWidget {
  final AppState state;

  const CustomersView({super.key, required this.state});

  @override
  State<CustomersView> createState() => _CustomersViewState();
}

class _CustomersViewState extends State<CustomersView> {
  String _searchQuery = '';
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final targetCustomers = _showArchived
            ? widget.state.archivedCustomers
            : widget.state.customers;
        final filteredCustomers = targetCustomers.where((customer) {
          return customer.name.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              customer.phone.contains(_searchQuery);
        }).toList();

        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Top Search Bar
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(
                            Icons.search,
                            color: FoodTheme.textSecondary,
                          ),
                          hintText: 'Search customers by name or phone...',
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
                const SizedBox(height: 12),
                // Toggle active vs archived chip row
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Active Directory'),
                      selected: !_showArchived,
                      selectedColor: FoodTheme.primaryColor,
                      labelStyle: TextStyle(
                        color: !_showArchived
                            ? Colors.white
                            : FoodTheme.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _showArchived = false;
                          });
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Archived Directory'),
                      selected: _showArchived,
                      selectedColor: FoodTheme.accentColor,
                      labelStyle: TextStyle(
                        color: _showArchived
                            ? Colors.white
                            : FoodTheme.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _showArchived = true;
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Customer List
                Expanded(
                  child: filteredCustomers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 60,
                                color: FoodTheme.textSecondary.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _showArchived
                                    ? 'No archived customers found.'
                                    : 'No active customers found.',
                                style: const TextStyle(
                                  color: FoodTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: filteredCustomers.length,
                          itemBuilder: (context, index) {
                            final customer = filteredCustomers[index];
                            return _buildCustomerRow(context, customer);
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: _showArchived
              ? null
              : FloatingActionButton.extended(
                  heroTag: 'add_customer_fab',
                  onPressed: () => _showAddEditCustomerDialog(context, null),
                  icon: const Icon(Icons.person_add, color: Colors.black),
                  label: const Text(
                    'Add Customer',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: FoodTheme.secondaryColor,
                ),
        );
      },
    );
  }

  Widget _buildCustomerRow(BuildContext context, Customer customer) {
    // Unique color selection for profile icon based on initials
    final charVal = customer.name.isNotEmpty ? customer.name.codeUnitAt(0) : 65;
    final List<Color> colors = [
      Colors.orange,
      Colors.amber,
      Colors.redAccent,
      Colors.teal,
      Colors.brown,
    ];
    final color = colors[charVal % colors.length];

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Text(
            customer.name.isNotEmpty ? customer.name[0].toUpperCase() : 'C',
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ),
        title: Text(
          customer.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              'ID: ${customer.id}',
              style: const TextStyle(
                color: FoodTheme.textSecondary,
                fontSize: 10,
              ),
            ),
            Text(
              'Phone: ${customer.phone}',
              style: const TextStyle(
                color: FoodTheme.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
        trailing: customer.isArchived
            ? IconButton(
                icon: const Icon(
                  Icons.unarchive,
                  color: Colors.green,
                  size: 20,
                ),
                onPressed: () => _confirmReactivateCustomer(context, customer),
                tooltip: 'Reactivate Customer',
              )
            : SizedBox(
                width: 96,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.blueAccent,
                        size: 20,
                      ),
                      onPressed: () =>
                          _showAddEditCustomerDialog(context, customer),
                      tooltip: 'Edit Customer',
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.archive_outlined,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      onPressed: () =>
                          _confirmArchiveCustomer(context, customer),
                      tooltip: 'Archive Customer',
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  void _confirmArchiveCustomer(BuildContext context, Customer customer) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Archive Customer?'),
          content: Text(
            'Are you sure you want to archive "${customer.name}"? They will be removed from the active directory but order history is preserved.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                widget.state.deleteCustomer(customer.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('"${customer.name}" has been archived.'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text('ARCHIVE'),
            ),
          ],
        );
      },
    );
  }

  void _confirmReactivateCustomer(BuildContext context, Customer customer) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reactivate Customer?'),
          content: Text(
            'Are you sure you want to reactivate "${customer.name}"? They will be moved back to the active directory.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                widget.state.reactivateCustomer(customer.id);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('"${customer.name}" has been reactivated!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('REACTIVATE'),
            ),
          ],
        );
      },
    );
  }

  void _showAddEditCustomerDialog(
    BuildContext context,
    Customer? existingCustomer,
  ) {
    final isEditing = existingCustomer != null;
    final formKey = GlobalKey<FormState>();

    String phone = existingCustomer?.phone ?? '';
    String name = existingCustomer?.name ?? '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Edit Customer' : 'Add Customer'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Phone (Primary Key - Now editable)
                TextFormField(
                  initialValue: phone,
                  enabled: true,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    hintText: 'e.g. 0771234567',
                  ),
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Enter phone number';
                    }
                    if (val.trim().length != 10) {
                      return 'Phone number must be exactly 10 digits';
                    }
                    // Check for duplicate phone, excluding the current customer
                    final exists = widget.state.customers.any(
                      (c) =>
                          c.phone == val.trim() && c.id != existingCustomer?.id,
                    );
                    if (exists) return 'Phone number already registered';
                    return null;
                  },
                  onSaved: (val) => phone = val!.trim(),
                ),
                const SizedBox(height: 12),
                // Name
                TextFormField(
                  initialValue: name,
                  decoration: const InputDecoration(labelText: 'Customer Name'),
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'Enter customer name'
                      : null,
                  onSaved: (val) => name = val!.trim(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();

                  final customer = Customer(
                    id: existingCustomer?.id ?? '',
                    phone: phone,
                    name: name,
                    isArchived: existingCustomer?.isArchived ?? false,
                  );

                  if (isEditing) {
                    widget.state.updateCustomer(customer);
                  } else {
                    widget.state.addCustomer(customer);
                  }

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEditing
                            ? 'Customer record updated!'
                            : 'Customer registered!',
                      ),
                      backgroundColor: FoodTheme.accentColor,
                    ),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
