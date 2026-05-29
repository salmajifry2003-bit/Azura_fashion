import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/address_provider.dart';
import '../../../models/checkout_models.dart';
import '../../../widgets/custom_button.dart';

class AddEditAddressPage extends StatefulWidget {
  final AddressModel? address;

  const AddEditAddressPage({super.key, this.address});

  @override
  State<AddEditAddressPage> createState() => _AddEditAddressPageState();
}

class _AddEditAddressPageState extends State<AddEditAddressPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _labelController;
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.address?.label ?? '');
    _nameController = TextEditingController(text: widget.address?.name ?? '');
    _addressController = TextEditingController(
      text: widget.address?.address ?? '',
    );
    _cityController = TextEditingController(text: widget.address?.city ?? '');
    _phoneController = TextEditingController(
      text: widget.address?.phoneNumber ?? '',
    );
  }

  @override
  void dispose() {
    _labelController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveAddress() async {
    if (_formKey.currentState!.validate()) {
      final addressProvider = Provider.of<AddressProvider>(
        context,
        listen: false,
      );

      final newAddress = AddressModel(
        id: widget.address?.id ?? '',
        label: _labelController.text,
        name: _nameController.text,
        address: _addressController.text,
        city: _cityController.text,
        phoneNumber: _phoneController.text,
      );

      if (widget.address == null) {
        await addressProvider.addAddress(newAddress);
      } else {
        await addressProvider.updateAddress(newAddress);
      }

      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          widget.address == null ? 'Add New Address' : 'Edit Address',
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(context, 'Label (e.g. Home, Work)', _labelController),
              _buildTextField(context, 'Full Name', _nameController),
              _buildTextField(context, 'Address', _addressController),
              _buildTextField(context, 'City', _cityController),
              _buildTextField(
                context,
                'Phone Number',
                _phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 40),
              CustomButton(text: 'Save Address', onPressed: _saveAddress),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context,
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        decoration: InputDecoration(
          labelText: label,
          labelStyle:
              TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }
}
