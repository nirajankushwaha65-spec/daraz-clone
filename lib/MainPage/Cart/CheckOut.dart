import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:loginpage/MainPage/Cart/OrderPayment.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class checkoutpage extends StatefulWidget {
  final double price;
  final List<Map<String, dynamic>> selectedItems;

  checkoutpage({
    super.key,
    required this.price,
    required this.selectedItems,

  });
  @override
  State<checkoutpage> createState() => _checkoutpageState();
}


class _checkoutpageState extends State<checkoutpage> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  int quantity = 1;
  String orderId = '';
  String currentAddress = '';
  double latitude = 0.0;
  double longitude = 0.0;
  PaymentMethod? selectedPaymentMethod;
  double totalPrice = 0.0;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    log(widget.selectedItems.toString());
    calculateTotal();
    getCurrentLocation();
    orderId = DateTime.now().millisecondsSinceEpoch.toString();
  }
  void calculateTotal(){
    setState(() {
      totalPrice= widget.price+125;
    });
  }
  Future<void> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return;
      }
    }

    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    latitude = position.latitude;
    longitude = position.longitude;

    List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
    Placemark place = placemarks[0];
    setState(() {
      currentAddress = '${place.subLocality}, ${place.locality}, ${place.country}';
    });
  }

  Future<void> generateAndDownloadPDF() async {
    final pdf = pw.Document();
    final formatter = DateFormat('dd-MM-yyyy hh:mm a');
    final currentDate = formatter.format(DateTime.now());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text('INVOICE', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(height: 20),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Order ID: $orderId'),
                    pw.Text('Date: $currentDate'),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('Customer Details:'),
                    pw.Text('Phone: ${phoneController.text}'),
                    pw.Text('Email: ${emailController.text}'),
                    pw.Text('Address: ${addressController.text}'),
                    pw.Text('Location: $currentAddress'),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 30),
            pw.Text('Order Summary', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            // pw.Table.fromTextArray(
            //   headers: ['Product', 'Quantity', 'Unit Price', 'Total'],
            //   // data: widget.selectedItems.map((item) {
            //   //   int qty = item['qty'] ?? 1;
            //   //   double price = double.tryParse(item['price'].toString()) ?? 0.0;
            //   //   double itemTotal = qty * price;
            //   //   return [
            //   //     item['name'],
            //   //     qty.toString(),
            //   //     'Rs.${price.toStringAsFixed(2)}',
            //   //     'Rs.${itemTotal.toStringAsFixed(2)}',
            //   //   ];
            //   // }).toList(),
            //   border: null,
            //   headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            //   headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            //   cellHeight: 30,
            //   cellAlignments: {
            //     0: pw.Alignment.centerLeft,
            //     1: pw.Alignment.center,
            //     2: pw.Alignment.centerRight,
            //     3: pw.Alignment.centerRight,
            //   },
            // ),
            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Subtotal:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('Rs.${widget.price.toStringAsFixed(2)}'),
              ],
            ),
            pw.SizedBox(height: 5),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Shipping:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('Rs.50.00'),
              ],
            ),
            pw.SizedBox(height: 5),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Tax:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('Rs.100.00'),
              ],
            ),
            pw.Divider(),
            pw.SizedBox(height: 5),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Total:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                pw.Text('Rs.${(200 + 150).toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
              ],
            ),
            pw.SizedBox(height: 30),
            pw.Text('Payment Information', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Text('Payment Method: ${selectedPaymentMethod?.name.toUpperCase() ?? "N/A"}'),
            pw.Text('Payment Status: Completed'),
            pw.SizedBox(height: 30),
            pw.Center(
              child: pw.Text('Thank you for your purchase!', style: pw.TextStyle(fontSize: 16)),
            ),
            pw.SizedBox(height: 10),
            pw.Center(
              child: pw.Text('For any questions, please contact customer support.'),
            ),
          ];
        },
      ),
    );

    try {
      final directory = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
      final path = '${directory.path}/Invoice_$orderId.pdf';
      final file = File(path);
      await file.writeAsBytes(await pdf.save());

      OpenFile.open(path);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invoice saved to $path')),
      );
    } catch (e) {
      print('Error generating PDF: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to generate invoice. Please try again.')),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
            onTap: (){
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back_ios_sharp)),
        title: Text("Checkout",style: TextStyle(
          fontWeight: FontWeight.bold,fontSize: 18,
        ),),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Icon(Icons.location_history,color: Colors.deepOrange,),
                  Icon(Icons.location_history,color: Colors.deepOrange,),
                  Text(currentAddress,style: TextStyle(fontWeight: FontWeight.bold,),),
                ],
              ),
            ),

            Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [

                    // Container(
                    //   height: 20,
                    //   width: MediaQuery.of(context).size.width,
                    //   child: Row(
                    //     children: [
                    //       const Icon(Icons.store_mall_directory_outlined, size: 20),
                    //       SizedBox(width: 10,),
                    //       Text("Golu Suppliers",style: TextStyle(
                    //         fontSize: 16,
                    //         fontWeight: FontWeight.bold,
                    //       ),),
                    //     ],
                    //   ),
                    // ),
                    // const SizedBox(height: 10),
                    // // Product row
                    // Row(
                    //   crossAxisAlignment: CrossAxisAlignment.start,
                    //   children: [
                    //     // Left: Product Image + checkbox
                    //     Row(
                    //       children: [
                    //         ClipRRect(
                    //           borderRadius: BorderRadius.circular(8),
                    //           child: Image.asset('assets/keyboard.jpg',height: 100,),
                    //         ),
                    //       ],
                    //     ),
                    //     const SizedBox(width: 10),
                    //     // Right: Info
                    //     Expanded(
                    //       child: Column(
                    //         crossAxisAlignment: CrossAxisAlignment.start,
                    //         children: [
                    //           // Title row
                    //           Row(
                    //             children: [
                    //               Container(
                    //                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    //                 decoration: BoxDecoration(
                    //                   color: Colors.orange,
                    //                   borderRadius: BorderRadius.circular(4),
                    //                 ),
                    //                 child: const Text(
                    //                   "महाबचत बजार",
                    //                   style: TextStyle(color: Colors.white, fontSize: 10),
                    //                 ),
                    //               ),
                    //               const SizedBox(width: 4),
                    //               const Expanded(
                    //                 child: Text(
                    //                   "Wired Keyboard And Mouse",
                    //                   style: TextStyle(
                    //                       fontWeight: FontWeight.bold, fontSize: 14),
                    //                   overflow: TextOverflow.ellipsis,
                    //                 ),
                    //               ),
                    //             ],
                    //           ),
                    //           const SizedBox(height: 4),
                    //           const Text(
                    //             "No Brand, Color Family: Not Specified",
                    //             style: TextStyle(fontSize: 12, color: Colors.grey),
                    //             overflow: TextOverflow.ellipsis,
                    //           ),
                    //           const SizedBox(height: 6),
                    //           Row(
                    //             children: const [
                    //               Text(
                    //                 "Rs. 749",
                    //                 style: TextStyle(
                    //                     fontSize: 16,
                    //                     fontWeight: FontWeight.bold,
                    //                     color: Colors.deepOrange),
                    //               ),
                    //               SizedBox(width: 8),
                    //
                    //             ],
                    //           ),
                    //           const SizedBox(height: 2),
                    //           Row(
                    //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //             children: [
                    //               Text(
                    //                 "Rs. 1,499",
                    //                 style: TextStyle(
                    //                   fontSize: 14,
                    //                   color: Colors.grey,
                    //                   decoration: TextDecoration.lineThrough,
                    //                 ),
                    //               ),
                    //               Text("Qty: 1",style: TextStyle(
                    //                 fontWeight: FontWeight.bold,
                    //                 fontSize: 14,
                    //                 color: Colors.black,
                    //               ),),
                    //             ],
                    //           )
                    //         ],
                    //       ),
                    //     ),
                    //   ],
                    // ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 1),
            Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                  Text("Delivery Option",style: TextStyle(
                    fontSize: 16
                  ),),
                  Text("View all options >",style: TextStyle(
                    color: Colors.blue,
                  ),)
                ],),
              ),
            ),

            SizedBox(height: 7),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(

                columns: const [
                  DataColumn(label: Text('Image')),
                  DataColumn(label: Text('Product')),
                  DataColumn(label: Text('Quantity')),
                  DataColumn(label: Text('Price')),
                  DataColumn(label: Text('Total')),
                ],
                rows: widget.selectedItems.map((item) {
                  int qty = item['qty'] ?? 1;
                  double price = double.tryParse(item['price'].toString()) ?? 0.0;
                  double itemTotal = qty * price;

                  return DataRow(cells: [
                    DataCell(Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.memory(base64Decode(item['image']), width: 50, height: 50),
                    )),
                    DataCell(Text(item['name'])),
                    DataCell(Text('${qty}')),
                    DataCell(Text('Rs.${price.toStringAsFixed(2)}')),
                    DataCell(Text('Rs.${itemTotal.toStringAsFixed(2)}')),
                  ]);
                }).toList(),
              ),
            ),
            SizedBox(height: 7),
            Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Standard Delivery",style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),),
                      Text("Rs. 125",style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold
                      ),)
                    ],
                  ),
                    Row(
                      children: [
                        Icon(Icons.local_shipping,color: Colors.blue,),
                        SizedBox(width: 4),
                        Text("Guaranteed by 6 Sep-9 Sep",style: TextStyle(
                          color: Colors.black38,
                        ),),
                      ],
                    )
                  ],),
              ),
            ),
            SizedBox(height: 14),
            Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment:MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text("Merchandise Subtotal",style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),),
                            Padding(
                              padding: const EdgeInsets.only(right: 20),
                              child: Text("(${widget.selectedItems.length} Items)"),
                            ),
                          ],
                        ),

                        Text("Rs. ${widget.price.toString()}",style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment:MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Shipping Fee Subtotal",style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),),
                        Text("Rs. 125",style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment:MainAxisAlignment.start,
                      children: [
                        Icon(Icons.rocket_launch,color: Colors.deepOrangeAccent,),
                        SizedBox(width: 4,),
                        Text("Voucher & Code",style: TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                        ),),
                        Padding(
                          padding: const EdgeInsets.only(left: 85),
                          child: Text("View or enter code >",style: TextStyle(
                            fontSize: 14,
                            color: Colors.black45
                          ),),
                        ),
                        // Padding(
                        //   padding: const EdgeInsets.only(left: 50),
                        //   child: ElevatedButton(
                        //       onPressed: (){},
                        //       style: ElevatedButton.styleFrom(
                        //         backgroundColor: Colors.white,),
                        //       child: Text("View or enter code >")),
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 14),
            Container(
              height: 60,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.only(left: 15,right: 15,bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                   Icon(Icons.album_rounded,color: Colors.blue,),
                    SizedBox(width: 4),
                    Text("Invoice and Contact Info",style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),),
                Padding(
                  padding: const EdgeInsets.only(left: 155),
                  child: Text(">"),
                ),
                  ],),
              ),
            ),
            SizedBox(height: 20),
            Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.only(left:160),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                  children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text("Total",style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),),
                          SizedBox(width: 7),
                          Text("Rs. $totalPrice",style: TextStyle(
                            color: Colors.deepOrange,
                            fontWeight: FontWeight.bold,
                          ),),
                        ],
                      ),
                      Text("All taxes included",style: TextStyle(
                        fontSize: 10,
                        color: Colors.black45
                      ),),
                    ],
                  ),
                    Card(
                      color: Colors.deepOrange,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.circular(4),
                      ),
                      child: GestureDetector(onTap: (){
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>orderpayment(
                          price: totalPrice,
                          lat: latitude,
                          lng: longitude,
                          currentAddress: currentAddress,
                          selectedItems:widget.selectedItems,

                        )));
                      },
                        child: Container(
                          height: 35,
                          width: 100,
                          child: Center(
                            child: Text("Place Order",style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),),
                          ),
                        ),
                      ),
                    ),
                ],),
              ),
            )
          ],
        ),
      ),
    );
  }
}
