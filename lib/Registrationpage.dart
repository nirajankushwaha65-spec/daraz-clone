import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';



class signup extends StatefulWidget {
  const signup({super.key});

  @override
  State<signup> createState() => _SignuppageState();
}

class _SignuppageState extends State<signup> {

  TextEditingController nameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  bool see=true;
  bool seePass=true;


  final FirebaseAuth _auth= FirebaseAuth.instance;

  void validation(){
    if(nameController.text.isEmpty||passwordController.text.isEmpty||confirmPasswordController.text.isEmpty||
        addressController.text.isEmpty||emailController.text.isEmpty){
      Fluttertoast.showToast(msg: "Please input all the fields");
    }else{
      registerUser();
    }

  }


  Future<void> registerUser() async {
    try {

      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );

      final User? user = userCredential.user;

      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
            {
              'uid': user.uid,
              'email': user.email,
              'name': nameController.text,
              'phone': phoneController.text,
              'address': addressController.text,
            });
        Fluttertoast.showToast(
          msg: "Registration Successful!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );

      }
      else {
        print("user not found");
      }
    }
    catch (e, stacktrace) {
      print("Registration Error: $e");
      print("StackTrace: $stacktrace");
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 120,),
                  Center(
                    child: Text("Welcome!",style: TextStyle(
                      fontSize: 28,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),),
                  ),
                  SizedBox(height: 15,),
                  Image.asset('assets/darazlogo.jpg',height: 100,),
                  SizedBox(height: 20,),
                  TextFormField(controller: emailController,
                    decoration: InputDecoration(
                      filled: true,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.black,
                            width: 5.0),
                      ),
                      fillColor: Colors.white60,
                      hintText: "Enter your Email",
                      prefixIcon: Icon(Icons.email),
                    ),),
                  SizedBox(height: 10,),
                  TextFormField(controller: nameController,
                    decoration: InputDecoration(
                      filled: true,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.black,
                            width: 5.0),
                      ),
                      fillColor: Colors.white60,
                      hintText: "Enter your name",
                      prefixIcon: Icon(Icons.person),
                    ),),
                  SizedBox(height: 10,),
                  TextFormField(controller: phoneController,
                    decoration: InputDecoration(
                      filled: true,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.black,
                            width: 5.0),
                      ),
                      fillColor: Colors.white60,
                      hintText: "Enter your phone number please",
                      prefixIcon: Icon(Icons.phone),
                    ),),
                  SizedBox(height: 10,),
                  TextFormField(controller: addressController,
                    decoration: InputDecoration(
                      filled: true,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.black,
                            width: 5.0),
                      ),
                      fillColor: Colors.white60,
                      hintText: "Enter your address",
                      prefixIcon: Icon(Icons.home),
                    ),),
                  SizedBox(height: 10,),
                  TextFormField(controller: passwordController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.black,
                            width: 5.0),
                      ),


                      filled: true,
                      fillColor: Colors.white60,
                      hintText: "Enter your password",
                      prefixIcon: Icon(Icons.key),
                    ),),
                  SizedBox(height: 10,),
                  TextFormField(controller: confirmPasswordController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.black,
                            width: 5.0),
                      ),


                      filled: true,
                      fillColor: Colors.white60,
                      hintText: "Enter your password again",
                      prefixIcon: Icon(Icons.key),
                    ),),
                  SizedBox(height:50),
                  Container(
                      height: 50,
                      width: MediaQuery.of(context).size.width,
                      child: OutlinedButton(onPressed: (){
                        registerUser();
                      }, child: Text("Register"))),



                ],
              ),
            ),
            ),
        );
    }
}
