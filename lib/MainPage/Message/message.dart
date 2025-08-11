import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:loginpage/Add%20product/addpromos.dart';
import 'package:loginpage/MainPage/Message/MessageBox.dart';

class message extends StatefulWidget {
  const message({super.key});

  @override
  State<message> createState() => _messageState();
}

class _messageState extends State<message> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(
      title: Text("Messages",style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 20,
      ),),
    ),
        body: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  color: Colors.white,
                  child: SingleChildScrollView(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        GestureDetector(onTap: (){
                          Navigator.push(context, MaterialPageRoute(builder: (context)=>messagepage()));
                        },
                          child: Column(
                            children: [
                              Image.asset("assets/chat.jpg",height: 40,),
                              Text("Chats"),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Image.asset("assets/order.jpg",height: 40,),
                            Text("Orders"),
                          ],
                        ),
                        Column(
                          children: [
                            Image.asset("assets/activities.jpg",height: 40,),
                            Text("Activities"),
                          ],
                        ),

                        Column(
                          children: [
                            Image.asset("assets/promos.jpg",height: 40,),
                            Text("Promos"),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 25),
                Container(
                  width: double.infinity,
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('AddPromos').snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(child: Text('Error loading Promos'));
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }

                      final promos = snapshot.data!.docs;

                      return ListView.builder(
                        shrinkWrap: true,
                        physics:NeverScrollableScrollPhysics(),
                        itemCount: promos.length,
                        itemBuilder: (context, index) {
                          final data = promos[index].data() as Map<String, dynamic>;
                          return Container(
                            color: Colors.white,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['uppertext'],
                                      style: TextStyle(
                                          fontSize: 12,
                                      fontWeight: FontWeight.bold),
                                    ),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: data['image'] != null && data['image'] != ""
                                          ? Image.memory(
                                        base64Decode(data['image']),
                                        width: MediaQuery.of(context).size.width,
                                        height:110,
                                        fit: BoxFit.cover,
                                      )
                                          : Container(
                                        width: MediaQuery.of(context).size.width* 0.96,
                                        color: Colors.grey
                                      ),
                                    ),
                                    Text(
                                      data['lowertext'],
                                      style: TextStyle(
                                          fontSize: 12),
                                    ),
                                    SizedBox(height: 10,)
                                  ],
                                ),
                              ),
                          );
                        },
                      );
                    },
                  ),
                ),

              ],
            ),
            ),
        );
    }
}
