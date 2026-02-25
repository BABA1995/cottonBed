import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/models/models.dart';

class CustomOrderScreen extends StatefulWidget {
  final Shop shop;
  final Product product;

  const CustomOrderScreen({super.key, required this.shop, required this.product});

  @override
  State<CustomOrderScreen> createState() => _CustomOrderScreenState();
}

class _CustomOrderScreenState extends State<CustomOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();
  final _instructionsController = TextEditingController();
  
  String _sizeType = 'custom'; // '6x4', 'custom'
  bool _isLoading = false;

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final auth = Provider.of<AuthService>(context, listen: false);
      final firestore = Provider.of<FirestoreService>(context, listen: false);

      try {
        final user = auth.currentUser;
        if (user == null) return;

        final item = OrderItem(
          productId: widget.product.id,
          productName: "${widget.product.cottonType} ${widget.product.category}",
          cottonType: widget.product.cottonType,
          size: _sizeType == 'custom' ? 'Custom' : _sizeType,
          length: double.parse(_lengthController.text),
          width: double.parse(_widthController.text),
          instructions: _instructionsController.text,
        );

        final order = OrderRequest(
          id: '',
          shopId: widget.shop.id,
          customerId: user.uid,
          status: 'pending_quote',
          items: [item],
          createdAt: DateTime.now(),
        );

        await firestore.createOrder(order);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Request sent! Waiting for shop owner quote.")),
          );
          Navigator.pop(context);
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
      appBar: AppBar(title: const Text('Customize Order')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text("Product: ${widget.product.cottonType} ${widget.product.category}",
                  style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 20),

                // Size Selection (Simplified)
                const Text("Dimensions (Feet)"),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _lengthController,
                        decoration: const InputDecoration(labelText: 'Length (ft)'),
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _widthController,
                        decoration: const InputDecoration(labelText: 'Width (ft)'),
                        keyboardType: TextInputType.number,
                         validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _instructionsController,
                  decoration: const InputDecoration(labelText: 'Special Instructions / Cotton Weight preference'),
                  maxLines: 3,
                ),
                const SizedBox(height: 30),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  ElevatedButton(
                    onPressed: _submit,
                     style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Request Quote from Shop'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
