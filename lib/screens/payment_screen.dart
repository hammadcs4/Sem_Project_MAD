import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:furniture/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  // Clear cart items from Firestore
  Future<void> _clearCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final cartCollection = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('cart');
        final cartDocs = await cartCollection.get();
        for (var doc in cartDocs.docs) {
          await doc.reference.delete();
        }
        // Update cart_empty cache
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('cart_empty', true);
        print('PaymentScreen: Updated cart_empty cache to true');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Error clearing cart: $e",
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
            duration: Duration(seconds: 5),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Show success popup and navigate to cart
  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text("Payment Successful"),
            content: Text("Your payment has been processed successfully."),
            actions: [
              TextButton(
                onPressed: () async {
                  await _clearCart(); // Clear cart
                  Navigator.of(context).pop(); // Close the dialog
                  Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.cart,
                  ); // Navigate to cart
                },
                child: Text("OK"),
              ),
            ],
          ),
    );
  }

  // Handle payment action
  void _submitPayment() {
    if (_formKey.currentState!.validate()) {
      _showSuccessDialog();
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Enter Payment Details"),
        backgroundColor: Colors.deepPurple,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Text(
                  "Enter your Easypaisa number to proceed",
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: "Easypaisa Number",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter your number";
                    } else if (!RegExp(r'^[0-9]{11}$').hasMatch(value)) {
                      return "Enter a valid 11-digit number";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _submitPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                  child: Text("Pay Now", style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
