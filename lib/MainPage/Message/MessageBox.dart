import 'dart:convert' show base64Decode;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class messagepage extends StatefulWidget {
  const messagepage({super.key});

  @override
  State<messagepage> createState() => _messagepageState();
}

class _messagepageState extends State<messagepage> {
  String? uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:Text("Chats",style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),),
      ),
      body: Column(
        children: [
          Text("data"),
          SizedBox(height: 100,),

          Container(
            color: Colors.blue,
            height: 200,
            width: MediaQuery.of(context).size.width,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .collection('cart')
                .snapshots(),
            builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<Object?>> snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: docs.length,
                  scrollDirection: Axis.horizontal, // Optional: Horizontal scroll
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;

                    return Container(
                      width: 150,
                      margin: const EdgeInsets.only(right: 12),
                      child: Card(
                        elevation: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Container(
                          width: MediaQuery.of(context).size.width,// Fixed width for horizontal scrolling
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              // Image part
                              data['image'] != null && data['image'] != ""
                                  ? Image.memory(
                                base64Decode(data['image']),
                                fit: BoxFit.cover,
                              )
                                  : const Icon(Icons.image, size: 60),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              const SizedBox(height: 8),
                              // Text Info
                              Text(data['name'] ?? "No name",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14)),
                              Text("Rs. ${data['price'] ?? 'N/A'}",
                                  style: const TextStyle(color: Colors.black54)),
                              Text("Color: ${data['color'] ?? 'N/A'}",
                                  style: const TextStyle(color: Colors.black54)),
                              Text(data['description'] ?? "No description",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14)),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Container(
          //   color: Colors.blue,
          //   height: 200,
          //   width: MediaQuery.of(context).size.width,
          //   child: StreamBuilder(
          //       stream: FirebaseFirestore.instance.collection('trending products').snapshots(),
          //       builder: (context,snapshot){
          //         if(snapshot.hasError){
          //           return Center(child: const Text('something went wrong'));
          //         }
          //         if(snapshot.connectionState == ConnectionState.waiting){
          //           return Center(child: const CircularProgressIndicator());
          //         }
          //         final docs = snapshot.data!.docs;
          //
          //         return ListView.builder(
          //             padding: const EdgeInsets.all(10),
          //             itemCount: docs.length,
          //             itemBuilder: (context, index) {
          //               final data = docs[index].data() as Map<String, dynamic>;
          //
          //               Card(
          //                 elevation: 4,
          //                 shape: RoundedRectangleBorder(
          //                     borderRadius: BorderRadius.circular(12)),
          //                 child: Row(
          //                   crossAxisAlignment: CrossAxisAlignment.start,
          //                   children: [
          //                     Expanded(
          //                       child: data['image'] != null && data['image'] != ""
          //                           ? Image.memory(
          //                         base64Decode(data['image']),
          //                         fit: BoxFit.contain,
          //                       )
          //                           : const Icon(Icons.image, size: 80),
          //                     ),
          //                     Column(
          //                       crossAxisAlignment: CrossAxisAlignment.start,
          //                       children: [
          //                         Text(data['name']??"No name"),
          //                         Text("Price Rs.${data['price']??'N/A'}"),
          //                       ],)
          //                   ],),
          //               );
          //             });
          //       }),
          // ),

        ],
      ),
    );
  }
}
