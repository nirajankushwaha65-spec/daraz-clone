import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class banner extends StatefulWidget {
  const banner({super.key});

  @override
  State<banner> createState() => _addbannerState();
}

class _addbannerState extends State<banner> {


  bool obsecure = true;
  String? base64Image;
  Future<void> createProduct()async {
    try {
      await FirebaseFirestore.instance.collection('banner').add({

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
          title: Text("Add Banner"),),
        body: Column(
            children: [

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
