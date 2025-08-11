import 'dart:async';
import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loginpage/MainPage/productDetailPage.dart';

class homepage extends StatefulWidget {
  const homepage({super.key});

  @override
  State<homepage> createState() => _homepageState();
}
class _homepageState extends State<homepage> {
  final ScrollController _scrollController = ScrollController();
  late Timer _timer;
  double _scrollPosition = 0;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(Duration(milliseconds: 100), (_) {
      if (_scrollController.hasClients) {
        double maxScroll = _scrollController.position.maxScrollExtent;

        // Scroll by 2 pixels every 100 ms
        _scrollPosition += 2;

        if (_scrollPosition >= maxScroll) {
          _scrollPosition = 0;
        }

        _scrollController.animateTo(
          _scrollPosition,
          duration: Duration(milliseconds: 100),
          curve: Curves.linear,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _scrollController.dispose();
    super.dispose();
  }
  Future<void> addtocart(
      String name,
      String price,
      String description,
      String color,
      String image)async {
    FirebaseAuth auth= FirebaseAuth.instance;
    try {
      await FirebaseFirestore.instance.collection('users').doc(auth.currentUser!.uid).collection("cart").add({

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

  TextEditingController search =TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          leading: Icon(Icons.qr_code_scanner),
          backgroundColor: Colors.orange,
          title: Card(
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(controller: search,
                      decoration: InputDecoration(
                        filled: true,

                        // border: OutlineInputBorder(
                        //   borderSide: BorderSide(
                        //       color: Colors.black,
                        //       width : 4),
                        // ),
                        fillColor: Colors.white,
                        hintText: "Search",
                        prefixIcon: Icon(Icons.search),
                        suffixIcon: Icon(Icons.camera_alt),

                      ),),),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange.shade400
                      ),
                      onPressed: () {

                      },
                      child: Text("Search",style: TextStyle(color: Colors.white),))
                ],
              ),
              ),
         ),
      body: Scrollbar(
        thumbVisibility: true,
        thickness: 10,
        radius: Radius.circular(8),
        interactive: true,
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 10),
          Container(
          height: 150,
          width: double.infinity,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('banner').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Error loading banners'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final banners = snapshot.data!.docs;

              if (banners.isEmpty) {
                return const Center(child: Text("No banners found"));
              }

              return CarouselSlider.builder(
                itemCount: banners.length,
                itemBuilder: (context, index, realIndex) {
                  final data = banners[index].data() as Map<String, dynamic>;

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: data['image'] != null && data['image'] != ""
                        ? Image.memory(
                      base64Decode(data['image']),
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                        : Container(
                      width: double.infinity,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, size: 50),
                    ),
                  );
                },
                options: CarouselOptions(
                  height: 150,
                  autoPlay: true,
                  enlargeCenterPage: true,
                  viewportFraction: 0.9,
                  aspectRatio: 16 / 9,
                  autoPlayInterval: const Duration(seconds: 10),
                ),
              );
            },
          ),
        ),

        SizedBox(height: 10),
              Container(
                height: 78,
                child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Image.asset('assets/images/seventy.gif',height:110,),
                        SizedBox(width: 20),
                        Column(
                          children: [
                            Image.asset('assets/daraz look.jpg',height: 50),
                            Text("Darazlook",style: TextStyle(
                              fontSize: 10,
                            ),),
                          ],
                        ),
                        SizedBox(width: 20),
                        Column(
                          children: [
                            Image.asset('assets/mahabachat.jpg',height: 50),
                            Text("  Maha \n Bachat",style: TextStyle(
                              fontSize: 10,
                            ),),
                          ],
                        ),
                        SizedBox(width: 20),
                        Column(
                          children: [
                            Image.asset('assets/choice.jpg',height: 50),
                            Text(" Buy\nAny 3",style: TextStyle(
                              fontSize: 10,
                            ),),
                          ],
                        ),
                        SizedBox(width: 20),
                        Column(
                          children: [
                            Image.asset('assets/free.jpg',height: 50),
                            Text("   Free \n Delivery",style: TextStyle(
                              fontSize: 10,
                            ),),
                          ],
                        ),
                        SizedBox(width: 20),
                        Column(
                          children: [
                            Image.asset('assets/beauty.webp',height: 50),
                            Text("Beauty",style: TextStyle(
                              fontSize: 10,
                            ),),
                          ],
                        ),
                        SizedBox(width: 20),
                        Column(
                          children: [
                            Image.asset('assets/bird.jpg',height: 50),
                            Text("Early Bird\n Deals",style: TextStyle(
                              fontSize: 10,
                            ),),
                          ],
                        ),
                        SizedBox(width: 20),
                        Column(
                          children: [
                            Image.asset('assets/play.jpg',height: 50),
                            Text("Play & Win",style: TextStyle(
                              fontSize: 10,
                            ),),
                          ],
                        ),
                        SizedBox(width: 20),
                      ],
                    ),
                  ),
              ),
              SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left:15),
                    child: Text("Flash Sale",style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black,
                    ),),
                  ),
                   Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left:170),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text("महाबचत\n  बजार",
                            style: TextStyle(color: Colors.white, fontSize: 5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                        Text("SHOP MORE >",
                          style: TextStyle(
                               fontSize: 10,
                               color: Colors.deepOrange,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
    //         Container(
    //     height: 200,  // same height as your example
    //     child: StreamBuilder<QuerySnapshot>(
    //     stream: FirebaseFirestore.instance.collection('banners').snapshots(),
    //     builder: (context, snapshot) {
    //       if (snapshot.hasError) {
    //         return const Center(child: Text('Something went wrong'));
    //       }
    //
    //       if (snapshot.connectionState == ConnectionState.waiting) {
    //         return const Center(child: CircularProgressIndicator());
    //       }
    //
    //       final docs = snapshot.data!.docs;
    //
    //       if (docs.isEmpty) {
    //         return const Center(child: Text('No banners available'));
    //       }
    //
    //       // Extract image URLs from docs
    //       final bannerUrls = docs.map((doc) => doc['imageUrl'] as String).toList();
    //
    //        CarouselSlider(
    //         options: CarouselOptions(
    //           height: 200,
    //           autoPlay: true,
    //           autoPlayInterval: const Duration(seconds: 3),
    //           enlargeCenterPage: true,
    //           viewportFraction: 0.9,
    //         ),
    //         items: bannerUrls.map((url) {
    //         return  Container(
    //           child: Row(children: [
    //             Text("Hello"),
    //           ],),
    //              margin: const EdgeInsets.symmetric(horizontal: 5),
    //             decoration: BoxDecoration(
    //               borderRadius: BorderRadius.circular(12),
    //               image: DecorationImage(
    //                 image: NetworkImage(url),
    //                 fit: BoxFit.cover,
    //               ),
    //             ),
    //           );
    //         }).toList(),
    //       );
    //     }
    //   ),
    // ),
              Container(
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
                        physics: NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(10),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.7,
                        ),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data = docs[index].data() as Map<String, dynamic>;
                          return Container(
                            color: Colors.white,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context)=>Productdetailpage(
                                    data['name'],data['description'],data['price'],data['image']

                                )));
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
                                     Container(
                                       color: Colors.white38,
                                       child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            // Text(data['name'] ?? "No Name",
                                            //     style: const TextStyle(
                                            //         fontWeight: FontWeight.bold)),
                                            Text("Rs .${data['price'] ?? 'N/A'}",style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.deepOrange,
                                            ),),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 3, vertical: 1),
                                              decoration: BoxDecoration(
                                                color: Colors.deepOrange,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text("-80%",
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                     ),

                                    // ElevatedButton(
                                    //   onPressed: () {
                                    //  addtocart(
                                    //      data['name'],
                                    //      data['price'],
                                    //      data['description'],
                                    //      data["color"],
                                    //      data['image']);
                                    //   },
                                    //   child: Text("Add to cart"),
                                    // ),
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
              SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left:15),
                    child: Text("DarazLOOK",style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black,
                    ),),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left:170),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text("महाबचत\n  बजार",
                            style: TextStyle(color: Colors.white, fontSize: 5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text("SHOP MORE >",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.deepOrange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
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
                      physics: NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(10),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data() as Map<String, dynamic>;
                        return Container(
                          color: Colors.white,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>Productdetailpage(
                                  data['name'],data['description'],data['price'],data['image']

                              )));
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
                                  Container(
                                    color: Colors.white38,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Text(data['name'] ?? "No Name",
                                        //     style: const TextStyle(
                                        //         fontWeight: FontWeight.bold)),
                                        Text("Rs .${data['price'] ?? 'N/A'}",style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.deepOrange,
                                        ),),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 3, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: Colors.purple,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text("-80%",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),

                                  // ElevatedButton(
                                  //   onPressed: () {
                                  //  addtocart(
                                  //      data['name'],
                                  //      data['price'],
                                  //      data['description'],
                                  //      data["color"],
                                  //      data['image']);
                                  //   },
                                  //   child: Text("Add to cart"),
                                  // ),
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
              Container(
                  height: 500,
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('trending products').snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(child: Text('Something went wrong'));
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final docs = snapshot.data!.docs;


                      return GridView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(10),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 5,
                          childAspectRatio: 0.7,
                        ),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data = docs[index].data() as Map<String, dynamic>;

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>Productdetailpage(
                                data['name'],data['description'],data['price'],data['image']

                              )));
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
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(data['name'] ?? "No Name",
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text("Rs .${data['price'] ?? 'N/A'}",style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.deepOrange,
                                        ),),
                                        Icon(Icons.star,color: Colors.yellow,),
                                      ],
                                    ),
                                  ),
                                  // ElevatedButton(
                                  //   onPressed: () {
                                  //     addtocart(
                                  //         data['name'],
                                  //         data['price'],
                                  //         data['description'],
                                  //         data['color'],
                                  //         data['image']);
                                  //   },
                                  //   child: Text("Add to cart"),
                                  // ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  ),

            ],),
        ),
      ),
    );
  }
}
