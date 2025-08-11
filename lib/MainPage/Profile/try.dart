import 'package:flutter/material.dart';
import 'package:loginpage/MainPage/Profile/try1.dart';

class abbc extends StatefulWidget {
  const abbc({super.key});

  @override
  State<abbc> createState() => _abbcState();
}

class _abbcState extends State<abbc> {
  final _formKey = GlobalKey<FormState>(); // ✅ form key for validation
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  String _userType = 'Room Finder / Tenant'; // default
  List<String> userTypes = ['Room Finder / Tenant', 'House Owner / LandLord'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Room Finder Login'),
        backgroundColor: Colors.teal,
      ),
      body: Form(
        key: _formKey, // ✅ assign the form key
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Center(child: Image.asset('assets/darazlogo.jpg',height: 180)),
              // User Type Dropdown
              Padding(
                padding: const EdgeInsets.only(left: 15),
                child: Text("Login as:",style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                child: DropdownButtonFormField<String>(
                  value: _userType,style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold
                ),
                  onChanged: (value) {
                    setState(() {
                      _userType = value!;
                    });
                  },
                  items: userTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.teal,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              // Email Field
              Padding(
                padding: const EdgeInsets.all(15),
                child: TextFormField(
                  controller: email,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Enter your Email",
                    prefixIcon: Icon(Icons.email),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    return null;
                  },
                ),
              ),

              // Password Field
              Padding(
                padding: const EdgeInsets.all(15),
                child: TextFormField(
                  controller: password,
                  obscureText: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Enter your Password",
                    prefixIcon: Icon(Icons.lock),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),
              ),

              // Login Button
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // If all fields are valid, continue login
                      print('Email: ${email.text}');
                      print('Password: ${password.text}');
                      print('User Type: $_userType');

                      if (_userType == 'House Owner') {
                        // Navigator.push to House Owner screen
                      } else {
                        // Navigator.push to Room Finder screen
                      }
                    } else {
                      // If any field is empty, show validation errors
                      print("Form is not valid!");
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  child: Text("Login"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
