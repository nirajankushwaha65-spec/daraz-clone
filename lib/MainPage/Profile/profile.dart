import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loginpage/Add%20product/AddBanner.dart';
import 'package:loginpage/Add%20product/FlashProduct.dart';
import 'package:loginpage/Add%20product/TrendingProduct.dart';
import 'package:loginpage/Add%20product/addpromos.dart';
import 'package:loginpage/MainPage/Message/message.dart';
import 'package:loginpage/MainPage/Profile/try.dart';
import 'package:loginpage/MainPage/Profile/MyOrdersMainPage.dart';

class profile extends StatefulWidget {
  const profile({super.key});

  @override
  State<profile> createState() => _profileState();
}

class _profileState extends State<profile> {
  String? base64Image;
  Future<void> pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 70);

    if (pickedFile != null) {
      final compressed = await FlutterImageCompress.compressWithFile(
        pickedFile.path,
        quality: 70,
      );

      if (compressed != null) {
        setState(() {
          base64Image = base64Encode(compressed);
        });
      }
    }
  }
  String? name;
  String? email;
  String? phone;
  String? address;
  String? uid;

  Future<void> getCurrentUserData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      print('User not logged in');
      return;
    }

    DocumentSnapshot userDoc =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();

    if (userDoc.exists) {
      print('Name: ${userDoc['name']}');
      print('Email: ${userDoc['email']}');
    } else {
      print('User document not found');
    }
  }
  void _showPicker(BuildContext context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext ctx) {
          return Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final pickedFile = await pickImage( ImageSource.camera);

                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final pickedFile = await pickImage( ImageSource.gallery);
                },
              ),
            ],
          );
          },
        );
    }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getCurrentUserData();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: <Widget>[
            GestureDetector(onTap: (){
              Navigator.push(context, MaterialPageRoute(builder: (context)=> flashproduct()));
            },
                child: Text("Add Flash Product")),
            SizedBox(height: 40,),
            GestureDetector(onTap: (){
              Navigator.push(context, MaterialPageRoute(builder: (context)=> banner()));
            },
                child: Text("Add Banner")),
            SizedBox(height: 40,),
            GestureDetector(onTap: (){
              Navigator.push(context, MaterialPageRoute(builder: (context)=> trendingproduct()));
            },
                child: Text("Add trending product")),
            SizedBox(height: 40,),
            GestureDetector(onTap: (){
              Navigator.push(context, MaterialPageRoute(builder: (context)=> addpromos()));
            },
                child: Text("Add Promos")),
          ],
        ),
      ),
    appBar: AppBar(
      backgroundColor:Colors.white,
    ),
    body: SingleChildScrollView(
      child: Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width,
          child: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(FirebaseAuth.instance.currentUser!.uid) // current user ID
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error loading profile'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || !snapshot.data!.exists) {
                return Center(child: Text('User not found'));
              }

              final data = snapshot.data!.data() as Map<String, dynamic>;

              return Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundImage: AssetImage('assets/chat.jpg')
                            ),

                            Positioned(
                              top: 50,
                              right: 0,
                              child: CircleAvatar(
                                radius: 10,
                                child: GestureDetector(
                                  onTap: () => _showPicker(context),
                                  child: Icon(Icons.camera_alt),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['name'] ?? "No Name",
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Row(
                                children: [
                                  Text("WishList", style: TextStyle(fontSize: 12)),
                                  SizedBox(width: 10),
                                  Text("Followed Stores", style: TextStyle(fontSize: 12)),
                                  SizedBox(width: 10),
                                  Text("Vouchers", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 40),
                      child: Row(
                        children: [
                          Icon(Icons.settings_rounded),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        Container(
           color: Colors.white,
           child: Column(
             children: [
               Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 150),
                        child: Text("My Orders",style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),),
                      ),
                    ),
                    Text("View All Orders >",style: TextStyle(
                      fontSize:12,
                    ),),
                  ],
                ),
                 SingleChildScrollView(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(width: 20,),
                GestureDetector(
                  onTap: (){
                    Navigator.push(context, MaterialPageRoute(builder: (context)=> MyOrderMainPage()));
                  },
                  child: Column(
                    children: [
                      Icon(Icons.payment,color: Colors.red,),
                      Text("To Pay",style: TextStyle(
                        fontSize: 12,
                      ),),
                    ],
                  ),
                ),
                SizedBox(width: 25,),
                GestureDetector(
                  onTap: (){
                  Navigator.push(context, MaterialPageRoute(builder: (context)=> MyOrderMainPage()));
                },
                  child: Column(
                    children: [
                      Icon(Icons.local_shipping,color: Colors.red,),
                      Text("To Ship",style: TextStyle(
                        fontSize: 12,
                      ),),
                    ],
                  ),
                ),
                SizedBox(width: 25,),
                GestureDetector(
                  onTap: (){
                    Navigator.push(context, MaterialPageRoute(builder: (context)=> MyOrderMainPage()));
                  },
                  child: Column(
                    children: [
                      Icon(Icons.car_crash,color: Colors.red,),
                      Text("To Receive",style: TextStyle(
                        fontSize: 12,
                      ),),
                    ],
                  ),
                ),
                SizedBox(width: 25,),

                GestureDetector(
                  onTap: (){
                    Navigator.push(context, MaterialPageRoute(builder: (context)=> MyOrderMainPage()));
                  },
                  child: Column(
                    children: [
                      Icon(Icons.message_outlined,color: Colors.red,),
                      Text("To Review",style: TextStyle(
                        fontSize: 12,
                      ),),
                    ],
                  ),
                ),
                SizedBox(width: 25,),

                GestureDetector(
                  onTap: (){
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>abbc()));
                  },
                  child: Column(
                    children: [
                      Icon(Icons.assignment_return_outlined,color: Colors.red,),
                      Text("   Return &\nCancellation",style: TextStyle(
                        fontSize: 12,
                      ),),
                    ],
                  ),
                ),
              ],),
                 ),
               ],
               ),
         ),
        SizedBox(height: 10),
        Container(
          height: 120,
          width: double.infinity,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('banner').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error loading banners'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              final banners = snapshot.data!.docs;

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: banners.length,
                itemBuilder: (context, index) {
                  final data = banners[index].data() as Map<String, dynamic>;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: data['image'] != null && data['image'] != ""
                          ? Image.memory(
                        base64Decode(data['image']),
                        width: MediaQuery.of(context).size.width* 0.96,
                        height: 150,
                        fit: BoxFit.cover,
                      )
                          : Container(
                        width: MediaQuery.of(context).size.width* 0.96,
                        color: Colors.grey[300],
                        child: Icon(Icons.image, size: 50),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
       //  Container(
       //   color: Colors.blue,
       //   child: Row(
       //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
       //     children: [
       //     Card(
       //       child: Text("hello"),
       //     ),
       //     Card(
       //       child: Text("hello"),
       //     ),
       //   ],),
       // ),
        SizedBox(height: 5),
        Container(
          color: Colors.white,
          height: 200,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('flashproducts').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Something went wrong'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;

              return GridView.builder(
                padding: const EdgeInsets.all(10),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.5,
                ),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;

                  return GestureDetector(
                    onTap: () {
                      // Navigator.push(context, MaterialPageRoute(builder: (context)=>Productdetailpage(
                      //     data['name'],data['description'],data['price'],data['image']
                      //
                      // )));
                    },
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: data['image'] != null && data['image'] != ""
                                ? Image.memory(
                              base64Decode(data['image']),
                              fit: BoxFit.cover,
                            )
                                : const Icon(Icons.image, size: 80),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data['name'] ?? "No Name",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Text("Price: Rs .${data['price'] ?? 'N/A'}"),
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
        ),
        SizedBox(height: 5),
        Container(
          color: Colors.white,
          height: 184,
          child: Column(children: [
            SizedBox(height: 10),
            Row(children: [
              SizedBox(width: 20,),
              GestureDetector(onTap: (){
                Navigator.push(context, MaterialPageRoute(builder: (context)=>message()));
              },
                child: Column(
                  children: [
                    Icon(Icons.email_outlined,size: 40,color: Colors.black45,),
                    Text("My Messages",style: TextStyle(
                      fontSize: 10,
                    ),),
                  ],
                ),
              ),
                  SizedBox(width: 40),
              Column(
                children: [
                  Image.asset('assets/choice.jpg',height: 40),
                  Text("Buy Any 3",style: TextStyle(
                    fontSize: 10,
                  ),),
                ],
              ),
              SizedBox(width: 40),
              Column(
                children: [
                  Icon(Icons.local_laundry_service_outlined,size: 40,color: Colors.black45,),
                  Text("    Contact\nCusomer Care",style: TextStyle(
                    fontSize: 10,
                  ),),
                ],
              ),
              SizedBox(width: 40),
              Column(
                children: [
                  Icon(Icons.message_outlined,size: 40,color: Colors.black45,),
                  Text("My Reviews",style: TextStyle(
                    fontSize: 10,
                  ),),
                ],
              ),
            ],),
            SizedBox(height: 7),
            Row(children: [
              SizedBox(width: 20,),
              Column(
                children: [
                  Icon(Icons.help_outline,size: 40,color: Colors.black45,),
                  Text("Help Center",style: TextStyle(
                    fontSize: 10,
                  ),),
                ],
              ),
                  SizedBox(width: 45),
              Column(
                children: [
                  Image.asset('assets/daraz look.jpg',height: 40),
                  Text("Daraz look",style: TextStyle(
                    fontSize: 10,
                  ),),
                ],
              ),
              SizedBox(width: 47),
              Column(
                children: [
                  Icon(Icons.person_add_alt_1_outlined,size: 40,color: Colors.black45,),
                  Text("My Affiliates",style: TextStyle(
                    fontSize: 10,
                  ),),
                ],
              ),
              SizedBox(width: 48),
              Column(
                children: [
                  Icon(Icons.payments_outlined,size: 40,color: Colors.black45,),
                  Text("Payment\nOptions",style: TextStyle(
                    fontSize: 10,
                  ),),
                ],
              ),
            ],),
          ],),
        )
      ],
      ),
    ),
    );
  }
}
