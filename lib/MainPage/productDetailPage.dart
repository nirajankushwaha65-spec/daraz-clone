import 'dart:convert';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loginpage/MainPage/Cart/CheckOut.dart';
class Productdetailpage extends StatefulWidget {
  String? name;
  String? description;
  String? price;
  String? source;
  Productdetailpage(this.name,this.description,this.price,this.source);

  @override
  State<Productdetailpage> createState() => _ProductdetailpageState();
}

class _ProductdetailpageState extends State<Productdetailpage> {
  List<Map<String, dynamic>> selectedItems=[];
  Future<void> addtocart(
      String name,
      String price,
      String description,
      String color,
      String image)async
  {
    FirebaseAuth auth= FirebaseAuth.instance;
    try {
      await FirebaseFirestore.instance.collection('users').doc(auth.currentUser!.uid).collection("cart").add({

        'name':name,
        'price':price,
        'description' :description,
        'color' : color,
        'image' :image,
        'qty':1,
        'isCheckout':false
      });
    }

    catch (e) {


    }
  }
void prepareItems(){
    List items = [{
      'id': widget.name,
      'name':widget.name,
      'price': widget.price,
      'qty':  1,
      'image': widget.source,
    }
    ];
selectedItems = items.map((doc) {

    return {
      'id': widget.name,
      'name':widget.name,
      'price': widget.price,
      'qty':  1,
      'image': widget.source,
    };
  }).toList();

}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Product Detail"),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.memory(base64Decode(widget.source!)),
            Container(
              width: MediaQuery.of(context).size.width,
              child: Card(
                color: Colors.deepOrange,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Special Sale Price",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 10,color: Colors.white),),
                          Text("Rs. ${widget.price}",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16,color: Colors.white)),
                          Text("Rs.2,999 -39%",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 10,color: Colors.white70))
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            width: 100,
                              height: 50,
                              color:Colors.white,
                              child: Center(child: Text("MAHA\n BAZAR",style: TextStyle(
                                color: Colors.red,
                                fontSize: 16,
                                fontWeight: FontWeight.bold
                              ),))),
                          Text("Ends in 7 days",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 10,color: Colors.white))
                        ],
                      ),
                    ],
                  ),
                ),
        
        
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text("${widget.name}",style: TextStyle(
                fontSize: 16,
                color: Colors.black
              ),),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(Icons.star,color: Colors.yellow,),
                Row(
                  children: [
                    Icon(Icons.favorite_border_outlined),
                    Icon(Icons.share),

                  ],
                )
                ],
              ),
            ),
            Container(
              width: MediaQuery.of(context).size.width,
              child: Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
        
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [

                         Row(
                           children: [
                             Icon(Icons.policy,color: Colors.blue,),
                             SizedBox(width: 10,),
                             Text("14 days Free return "),
                           ],
                         ),
                          Icon(Icons.chevron_right,color: Colors.blue,)
                        ],
                      ),  Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                        Row(
                          children: [
                            Icon(Icons.currency_exchange,color: Colors.blue,),
                            SizedBox(width: 10,),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Guranteed by 27-29 Jul "),
                                Text("Standard Delivery"),
                              ],
                            ),
                          ],
                        ),
                          Icon(Icons.chevron_right,color: Colors.blue,)
                        ],
                      ),
        
                    ],
                  ),
                ),
        
        
              ),
            ),
            Container(
              width: MediaQuery.of(context).size.width,

              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(widget.description!),
                ),
              ),
            ),
            Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                    width: MediaQuery.of(context).size.width/2.3,
                    child: ElevatedButton(onPressed: (){

                    prepareItems();
                     log("to send:"+selectedItems.toString());
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>checkoutpage(
                      price: double.parse(widget.price!),
                      selectedItems: selectedItems,  
                      )));
                    },
                      child: Text("Buy Now"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange
                    ),
                    )),
                SizedBox(width: 20,),
                Container(
                    width: MediaQuery.of(context).size.width/2.5,
                    child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange
                        ),
                        onPressed: (){
                          addtocart(
                            widget.name!,
                            widget.price!,
                            widget.description!,
                            "Not specified",
                            widget.source!,
                          );

                        },
                        child: Text("Add To Cart"))),
              ],
            ))
          ],
        ),
      ),
    );
  }
}
