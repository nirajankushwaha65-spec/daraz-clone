import 'package:flutter/material.dart';
import 'package:loginpage/MainPage/Profile/myOrders/allPage.dart';
import 'package:loginpage/MainPage/Profile/myOrders/toPayPage.dart';

import 'myOrders/deliveredPage.dart';

class MyOrderMainPage extends StatefulWidget {
  @override
  State<MyOrderMainPage> createState() => _MyOrderMainPageState();
}

class _MyOrderMainPageState extends State<MyOrderMainPage> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text("My Orders"),
          bottom: TabBar(
            isScrollable: true,
            tabs: const [
              Tab(text: "All"),
              Tab(text: "To Pay"),
              Tab(text: "Delivered"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AllPage(),
            ToPayPage(),
            Deliveredpage(),

          ],
        ),
      ),
    );
  }
}
