import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/models/models.dart';

class ShopOrderDetailScreen extends StatefulWidget {
  final OrderRequest order;

  const ShopOrderDetailScreen({super.key, required this.order});

  @override
  State<ShopOrderDetailScreen> createState() => _ShopOrderDetailScreenState();
}

class _ShopOrderDetailScreenState extends State<ShopOrderDetailScreen> {
  final _priceController = TextEditingController();
  bool _isLoading = false;

  void _submitQuote() async {
    if (_priceController.text.isEmpty) return;
    
    setState(() => _isLoading = true);
    final firestore = Provider.of<FirestoreService>(context, listen: false);

    try {
      await firestore.updateOrder(widget.order.id, {
        'status': 'quote_received',
        'quotedPrice': double.parse(_priceController.text),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.order.items.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             _detailRow("Product", item.productName),
             _detailRow("Dimensions", "${item.length} x ${item.width} ft"),
             _detailRow("Cotton Type", item.cottonType),
             _detailRow("Instructions", item.instructions),
             const Divider(height: 30),
             
             if (widget.order.status == 'pending_quote') ...[
               const Text("Enter Quote Amount (₹)", style: TextStyle(fontWeight: FontWeight.bold)),
               const SizedBox(height: 10),
               TextField(
                 controller: _priceController,
                 keyboardType: TextInputType.number,
                 decoration: const InputDecoration(
                   border: OutlineInputBorder(),
                   hintText: 'e.g. 5000',
                   prefixText: '₹ ',
                 ),
               ),
               const SizedBox(height: 20),
               SizedBox(
                 width: double.infinity,
                 child: ElevatedButton(
                   onPressed: _isLoading ? null : _submitQuote,
                   style: ElevatedButton.styleFrom(backgroundColor: Colors.brown, foregroundColor: Colors.white),
                   child: _isLoading ? const CircularProgressIndicator() : const Text("Send Quote"),
                 ),
               )
             ] else ...[
               _detailRow("Status", widget.order.status.toUpperCase()),
               _detailRow("Quoted Price", "₹${widget.order.quotedPrice}"),
             ]
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
