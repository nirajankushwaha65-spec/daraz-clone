import 'dart:io';
import 'package:flutter/material.dart';

class FacebookStylePost extends StatelessWidget {
  final Map<String, dynamic> post;

  const FacebookStylePost({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Image
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.file(
              post['image'],
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),

          // Post Details
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post['title'] ?? '',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),

                if (post['about'] != null && post['about'].isNotEmpty)
                  Text("About: ${post['about']}", style: TextStyle(fontSize: 14)),
                SizedBox(height: 4),

                if (post['description'] != null && post['description'].isNotEmpty)
                  Text("Description: ${post['description']}", style: TextStyle(fontSize: 14)),
                SizedBox(height: 4),

                if (post['location'] != null && post['location'].isNotEmpty)
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.grey),
                      SizedBox(width: 5),
                      Text(post['location'], style: TextStyle(color: Colors.grey[700])),
                    ],
                  ),
                SizedBox(height: 4),

                if (post['price'] != null && post['price'].isNotEmpty)
                  Text("Price: Rs. ${post['price']}", style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold)),

                if (post['contact'] != null && post['contact'].isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      children: [
                        Icon(Icons.phone, size: 16, color: Colors.teal),
                        SizedBox(width: 5),
                        Text(post['contact'], style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
