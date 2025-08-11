import 'dart:convert';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Deliveredpage extends StatefulWidget {
  const Deliveredpage({super.key});

  @override
  State<Deliveredpage> createState() => _DeliveredpageState();
}

class _DeliveredpageState extends State<Deliveredpage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    final String uid = _auth.currentUser!.uid;

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('orders')
            .where("status", isEqualTo: "delivered")
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Something went wrong'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!.docs;
          if (orders.isEmpty) return const Center(child: Text("No orders found."));

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: orders.length,
            itemBuilder: (context, orderIndex) {
              final orderData = orders[orderIndex].data() as Map<String, dynamic>;
              final items = List<Map<String, dynamic>>.from(orderData['items']);

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Order Info
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Order ID: ${orderData['orderId']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(orderData['status'] ?? "", style: const TextStyle(color: Colors.green)),
                        ],
                      ),
                      const SizedBox(height: 10),

                      /// Items in Order
                      ListView.builder(
                        itemCount: items.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, itemIndex) {
                          final item = items[itemIndex];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: item['image'] != null
                                      ? Image.memory(
                                    base64Decode(item['image']),
                                    height: 80,
                                    width: 80,
                                    fit: BoxFit.cover,
                                  )
                                      : Container(
                                    height: 80,
                                    width: 80,
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.image),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['name'] ?? 'No name',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Rs. ${item['price'] ?? '0'}",
                                        style: const TextStyle(fontSize: 13, color: Colors.deepOrange),
                                      ),
                                      Text(
                                        "Color: ${item['color'] ?? 'N/A'}",
                                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      const Divider(),
                      /// Summary Info
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Total: Rs. ${orderData['total'] ?? '0'}",
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("Payment: ${orderData['paymentMethod'] ?? ''}",
                              style: const TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
