import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class trendingproduct extends StatefulWidget {
  const trendingproduct({super.key});

  @override
  State<trendingproduct> createState() => _trendingproductState();
}

class _trendingproductState extends State<trendingproduct> {
  TextEditingController name = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController price = TextEditingController();
  TextEditingController color = TextEditingController();

  bool obsecure = true;
  String? base64Image;
  Future<void> createProduct()async {
    try {
      await FirebaseFirestore.instance.collection('trending products').add({
        'name':name.text,
        'price':price.text,
        'description' :descriptionController.text,
        'color' : color.text,
        'image' :base64Image,
      });
    }

    catch (e) {


    }
  }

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


  get itemControllerController => null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Add to cart"),),
        body: Column(
            children: [
              if (base64Image != null)
                Column(
                  children: [
                    const SizedBox(height: 10),
                    const Text("Preview:"),
                    Image.memory(base64Decode(base64Image!), height: 150),
                  ],
                ),

              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: TextFormField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Enter your Product price",
                    prefixIcon: Icon(Icons.price_change),

                    contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: const BorderSide(color: Color(0xffcbcbcb)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: const BorderSide(color: Color(0xffBF1E2E)),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: TextFormField(
                  controller: name,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Enter product name",
                    prefixIcon: Icon(Icons.production_quantity_limits),

                    contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: const BorderSide(color: Color(0xffcbcbcb)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: const BorderSide(color: Color(0xffBF1E2E)),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: TextFormField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Enter your Description",
                    prefixIcon: Icon(Icons.description),

                    contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: const BorderSide(color: Color(0xffcbcbcb)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: const BorderSide(color: Color(0xffBF1E2E)),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: TextFormField(
                  controller: color,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Enter your color name",
                    prefixIcon: Icon(Icons.color_lens),

                    contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: const BorderSide(color: Color(0xffcbcbcb)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: const BorderSide(color: Color(0xffBF1E2E)),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(onPressed: ()=>pickImage(ImageSource.camera),
                      child: Text("Camera")),


                  ElevatedButton(onPressed: ()=>pickImage(ImageSource.gallery),
                      child: Text("Gallery")),
                ],
              ),
              Center(
                child: ElevatedButton(onPressed: (){
                  createProduct();
                },
                    child: Text("Add product")),
              ),

            ],
            ),
        );
    }
}
