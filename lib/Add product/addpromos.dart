import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class addpromos extends StatefulWidget {
  const addpromos({super.key});

  @override
  State<addpromos> createState() => _addpromosState();
}

class _addpromosState extends State<addpromos> {
  Future<void> createpromos()async {
    try {
      await FirebaseFirestore.instance.collection('AddPromos').add({
        'uppertext': uppertext.text,
         'lowertext':lowertext.text,
        'image' :base64Images,
      });
    }

    catch (e) {


    }
  }
  TextEditingController uppertext = TextEditingController();
  TextEditingController lowertext = TextEditingController();
  String? base64Images;
  Future<void>PickImage(ImageSource Source)async{
    final Picker = ImagePicker();
    final PickedFile= await Picker.pickImage(
      source: Source,
    imageQuality: 70
    );
    if (PickedFile!=null){
      final compressed = await FlutterImageCompress.compressWithFile(
          PickedFile.path,
          quality: 70);
    if(compressed!=null){
      setState(() {
        base64Images=base64Encode(compressed);
      });
    }
    }
  }
  get itemControllerController => null;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:Text("Add promos"),
      ),
      body: Column(
        children: [
          if (base64Images != null)
            Column(
              children: [
                 SizedBox(height: 10),
                Text("Preview:"),
                Image.memory(base64Decode(base64Images!), height: 150),
              ],
            ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextFormField(controller: uppertext,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: "Enter your upper Text",
              prefixIcon: Icon(Icons.description),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(color: Color(0xffcbcbcb)),
              )
            ),),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 15,right: 15,bottom: 15),
            child: TextFormField(controller: lowertext,
              decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Enter your Lower Text",
                  prefixIcon: Icon(Icons.description),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: Color(0xffcbcbcb)),
                  )
              ),),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(onPressed: ()=>PickImage(ImageSource.camera),
                  child: Text("Camera")),
              ElevatedButton(onPressed: ()=>PickImage(ImageSource.gallery),
                  child: Text("Gallery")),
            ],
          ),
          ElevatedButton(
          onPressed: (){
            createpromos();
          },
          child: Text("Add Promos")),

        ],
      ),
    );
  }
}
