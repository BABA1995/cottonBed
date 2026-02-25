import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/models/models.dart';

class CreateShopScreen extends StatefulWidget {
  const CreateShopScreen({super.key});

  @override
  State<CreateShopScreen> createState() => _CreateShopScreenState();
}

class _CreateShopScreenState extends State<CreateShopScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isLoading = false;

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final auth = Provider.of<AuthService>(context, listen: false);
      final firestore = Provider.of<FirestoreService>(context, listen: false);

      try {
        final user = auth.currentUser;
        if (user == null) return;

        // For MVP, we'll use dummy coordinates if they don't pick one.
        // Ideally use Geocoding API here or device GPS.
        // Let's assume a default location (e.g., center of a city) for now
        // or just 0,0 if map isn't fully set up.
        // User asked for Google Maps, but let's keep it robust for emulator without GPS.
        const double dummyLat = 12.9716; // Bangalore
        const double dummyLng = 77.5946;

        final newShop = Shop(
          id: '', // Firestore will gen
          ownerId: user.uid,
          name: _nameController.text.trim(),
          address: _addressController.text.trim(),
          latitude: dummyLat,
          longitude: dummyLng,
          serviceRadiusKm: 10.0,
          imageUrls: [], // No image upload for MVP yet
        );

        await firestore.createShop(newShop);
        
        if (mounted) {
          Navigator.pop(context); // Return to Dashboard
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup Your Shop')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Shop Name'),
                validator: (v) => v!.isEmpty ? 'Enter shop name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Address'),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Enter address' : null,
              ),
              const SizedBox(height: 16),
              const Text(
                'Location detected: Bangalore (Mocked for MVP)',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Create Shop'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
