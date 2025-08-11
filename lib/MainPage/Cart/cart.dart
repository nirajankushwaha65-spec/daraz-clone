import 'dart:convert' show base64Decode;
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loginpage/MainPage/Cart/CheckOut.dart';
import 'package:loginpage/MainPage/productDetailPage.dart';

class cart extends StatefulWidget {
  const cart({super.key});

  @override
  State<cart> createState() => _cartState();
}

class _cartState extends State<cart> {

  Future<void> proceedToCheckout(List<QueryDocumentSnapshot> items, double totalPrice) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    List<Map<String, dynamic>> selectedItems = items.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'name': data['name'],
        'price': data['price'],
        'qty': data['qty'] ?? 1,
        'image': data['image'],
      };
    }).toList();

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => checkoutpage(
          price: totalPrice,
          selectedItems: selectedItems,
        ),
      ),
    );


    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Checkout completed successfully!')),
      );
    }
  }
  Future<void> checkout(
      String name,
      String price,
      String description,
      String color,
      String image)async {
    FirebaseAuth auth= FirebaseAuth.instance;
    try {
      await FirebaseFirestore.instance.collection('users').doc(auth.currentUser!.uid).collection("checkout").add({

        'name':name,
        'price':price,
        'description' :description,
        'color' : color,
        'image' :image,
      });
    }

    catch (e) {


    }
  }

  TextEditingController voucher =TextEditingController();
  FirebaseAuth _auth = FirebaseAuth.instance;
  bool ischecked = false;
  int quantity = 1;
  bool isChecked = false;
  double finalPrice = 0;
  List pricesToSend = [];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

  }
  double calculateTotal(List<QueryDocumentSnapshot> items) {
    double total = 0.0;
    for (var item in items) {
      final data = item.data() as Map<String, dynamic>;
      final qty = data['qty'] ?? 1;
      final price = double.tryParse(data['price'].toString()) ?? 0.0;
      total += qty * price;
    }
    return total;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:Text("My Cart",style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: Colors.black,
        ),),
      ),
      body:
      StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(_auth.currentUser!.uid)
            .collection('cart').where("isCheckout", isEqualTo: false)
            .snapshots(),
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<Object?>> snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          finalPrice = calculateTotal(docs);
          for (int i = 0; i < docs.length; i++) {
            pricesToSend.add(docs[i]['price']);
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    return Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.store_mall_directory_outlined, size: 20),
                              const SizedBox(width: 10),
                              const Text(
                                "Golu Suppliers",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: isChecked,
                                onChanged: (value) {
                                  setState(() {
                                    isChecked = value!;
                                  });
                                },
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(base64Decode(data['image']), height: 100),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.orange,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Text(
                                            "महाबचत बजार",
                                            style: TextStyle(color: Colors.white, fontSize: 10),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            data['name'],
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      "No Brand, Color Family: Not Specified",
                                      style: TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Text(
                                          data['price'],
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.deepOrange),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Text(
                                          "Rs. 1,499",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                            decoration: TextDecoration.lineThrough,
                                          ),
                                        ),
                                        const Spacer(),
                                        IconButton(
                                          icon: const Icon(Icons.remove, size: 16),
                                          onPressed: () async{
                                            int currentQty = data['qty'] ?? 1;
                                            if (currentQty > 1) {
                                              FirebaseFirestore.instance
                                                  .collection('users')
                                                  .doc(_auth.currentUser!.uid)
                                                  .collection('cart')
                                                  .doc(docs[index].id)
                                                  .update({'qty': currentQty - 1});
                                            }else{

                                              await FirebaseFirestore.instance
                                                  .collection('users')
                                                  .doc(_auth.currentUser!.uid)
                                                  .collection('cart')
                                                  .doc(docs[index].id)
                                                  .delete();
                                            }
                                          },
                                        ),
                                        Text((data['qty'] ?? 1).toString(), style: const TextStyle(fontSize: 16)),
                                        IconButton(
                                          icon: const Icon(Icons.add, size: 16),
                                          onPressed: () {
                                            int currentQty = data['qty'] ?? 1;
                                            FirebaseFirestore.instance
                                                .collection('users')
                                                .doc(_auth.currentUser!.uid)
                                                .collection('cart')
                                                .doc(docs[index].id)
                                                .update({'qty': currentQty + 1});
                                          },
                                        ),

                                        // Text((data['qty'] ?? 1).toString(), style: const TextStyle(fontSize: 16)),

                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Container(
                height: 60,
                width: MediaQuery.of(context).size.width,
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Checkbox(
                      value: ischecked,
                      onChanged: (bool? value) {
                        setState(() {
                          ischecked = value!;
                        });
                      },
                    ),
                    const Text("All"),
                    const Spacer(),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "Subtotal: Rs.$finalPrice",
                          style: const TextStyle(
                              color: Colors.deepOrange, fontWeight: FontWeight.bold),
                        ),
                        const Text(
                          "Shipping Fee: Rs.125",
                          style: TextStyle(fontSize: 10, color: Colors.deepOrange),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () {
                        if (docs.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Your cart is empty!'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        // If you want to validate selected items using checkboxes
                        if (!isChecked) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select at least one item.'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return;
                        }

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cart is ready for checkout!'),
                            backgroundColor: Colors.green,
                          ),
                        );

                        proceedToCheckout(docs, finalPrice);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text(
                        "CheckOut",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      )

    );
  }
}
