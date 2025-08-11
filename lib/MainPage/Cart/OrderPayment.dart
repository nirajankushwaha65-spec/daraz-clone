import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
enum PaymentMethod { esewa, cod, khalti }
class orderpayment extends StatefulWidget {

  final double price;
  final double lat;
  final double lng;
  final String currentAddress;
  final List<Map<String, dynamic>> selectedItems;
  orderpayment({
    super.key,
    required this.price,
    required this.lat,
    required this.lng,
    required this.currentAddress,
    required this.selectedItems,

  });

  @override
  State<orderpayment> createState() => _orderpaymentState();
}

class _orderpaymentState extends State<orderpayment> {
  PaymentMethod? selectedPaymentMethod;
  String orderId = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    orderId = DateTime.now().millisecondsSinceEpoch.toString();
  }
  Future<void> saveOrderToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    log(user!.uid.toString());
    if (user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid).collection("orders").doc(orderId)
            .set({
          'userId': user.uid,
          'orderDate': FieldValue.serverTimestamp(),
          'orderId': orderId,
          'items': widget.selectedItems,
          'total': widget.price ,
          'shipping': 125.0,
          'subtotal': widget.price,
          'paymentMethod': selectedPaymentMethod?.name ?? 'unknown',
          'status': 'completed',
          'deliveryAddress':{
            'lat':widget.lat,
            'lng':widget.lng,
          },
          'officeAddress':{
            'lat':27.7000,
            'lng':85.3117,
          },
          'currentAddress':{
            'lat':27.7000,
            'lng':85.3117,
          }

        });
        for (int i = 0; i < widget.selectedItems.length; i++) {
          String itemId = widget.selectedItems[i]['id'];
          FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('cart')
              .doc(itemId)
              .update({'isCheckout': true,
            'orderDetails':{
              'userId': user.uid,
              'orderDate': FieldValue.serverTimestamp(),
              'orderId': orderId,
              'items': widget.selectedItems,
              'total': widget.price + 150,
              'shipping': 50.0,
              'tax': 100.0,
              'subtotal': widget.price,
              'paymentMethod': selectedPaymentMethod?.name ?? 'unknown',
              'status': 'completed',
              'deliveryAddress':{
                'lat':widget.lat,
                'lng':widget.lng,
              },
              'officeAddress':{
                'lat':27.7000,
                'lng':85.3117,
              },
              'currentAddress':{
                'lat':27.7000,
                'lng':85.3117,
              }

            }
          });

          // await updateCart(itemId);
        }

      } catch (e) {
        print('Error saving order to Firestore: $e');
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text("Select Payment Method")),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Container(
                color: Colors.white,
                child: Card(
                  color: Colors.blueGrey,
                  child: Row(
                    children: [
                      Icon(Icons.warning_sharp),
                      SizedBox(width: 6),
                      Text("Ensure you have collected the payment voucher to\nget Bank and Wallet Discounts.0% EMI available on\n selected bank patners",style: TextStyle(
                        fontSize: 12,
                      ),),
                    ],),
                ),
              ),
            ),
            SizedBox(height: 25),
            Text("Recommended method(s)",style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),),
            SizedBox(height: 20,),
            Container(
              color: Colors.white,
              child: Row(
                children: [
                  Icon(Icons.payments_outlined,color: Colors.blue,),
                  SizedBox(width: 15,),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Credit/Debit Card",style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 16,
                      ),),
                      Text("Credit/Debit Card"),
                    ],
                  ),
                  SizedBox(width: 90,),
                  Icon(Icons.attach_money,color: Colors.red,),
                  SizedBox(width: 5,),
                  Text("VISA",style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                      fontSize: 12
                  ),),
                  SizedBox(width: 20,),

                  Icon(Icons.arrow_forward_ios_rounded),
                ],
              ),
            ),
            SizedBox(height: 15,),
            Text("Other Payment Method",style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(), // to avoid scroll conflict with main Column
              itemCount: PaymentMethod.values.length,
              itemBuilder: (context, index) {
                final method = PaymentMethod.values[index];
                final isSelected = selectedPaymentMethod == method;

                IconData icon;
                String title;
                String subtitle;
                String trailingText;

                switch (method) {
                  case PaymentMethod.esewa:
                    icon = Icons.account_balance_wallet;
                    title = "eSewa Wallet";
                    subtitle = "Pay using eSewa balance";
                    trailingText = "eSEWA";
                    break;
                  case PaymentMethod.cod:
                    icon = Icons.money;
                    title = "Cash On Delivery";
                    subtitle = "Pay in cash when item is delivered";
                    trailingText = "COD";
                    break;
                  case PaymentMethod.khalti:
                    icon = Icons.wallet_giftcard;
                    title = "Khalti Wallet";
                    subtitle = "Pay using Khalti balance";
                    trailingText = "KHALTI";
                    break;
                }

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedPaymentMethod = method;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, color: Colors.blue),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                      fontSize: 16)),
                              Text(subtitle, style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.attach_money, color: Colors.red),
                        const SizedBox(width: 5),
                        Text(trailingText,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                                fontSize: 12)),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: isSelected ? Colors.blue : Colors.grey,
                          size: 18,
                        ),
                        const SizedBox(width: 5),
                        Radio<PaymentMethod>(
                          value: method,
                          groupValue: selectedPaymentMethod,
                          onChanged: (value) {
                            setState(() {
                              selectedPaymentMethod = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              offset: Offset(0, -1),
              blurRadius: 5,
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () async {
            if (selectedPaymentMethod == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Please select a payment method"),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }
            await saveOrderToFirestore();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Order placed successfully!"),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepOrange,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            "Place Order Rs. ${widget.price}",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );


  }
}
