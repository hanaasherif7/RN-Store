import 'package:flutter/material.dart';
import 'package:store/features/admin/admin_dashboard_screen.dart';
import 'package:store/features/admin/admin_orders_screen.dart';
import 'package:store/features/admin/admin_products_screen.dart';
import 'package:store/features/admin/admin_profile_screen.dart';
import 'package:store/features/customer/cart_screen.dart';
import 'package:store/features/customer/home_customer.dart';
import 'package:store/features/customer/orders_screen.dart';
import 'package:store/features/customer/profile_screen.dart';
import 'package:store/widgets/bottom_navbar.dart';
import 'package:store/widgets/header.dart';

class Layout extends StatefulWidget {
  final bool isAdmin;
  const Layout({super.key, this.isAdmin = false});

  @override
  State<Layout> createState() => _LayoutState();
}

class _LayoutState extends State<Layout> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = widget.isAdmin
        ? const [
            AdminDashboardScreen(),
            AdminOrdersScreen(),
            AdminProductsScreen(),
            AdminProfileScreen(),
          ]
        : const [
            CustomerHomeScreen(),
            CustomerOrdersScreen(),
            CartScreen(),
            ProfileScreen(),
          ];

    final List<String> titles = widget.isAdmin
        ? const [
            'Admin Dashboard',
            'Customer Orders',
            'Manage Products',
            'Admin Profile',
          ]
        : const [
            'Welcome, Customer',
            'My Orders',
            'My Cart',
            'My Profile',
          ];

    return Scaffold(
      appBar: AppBar(
        title: Header(title: titles[_currentIndex]),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: pages[_currentIndex],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: BottomNavbar(
              isAdmin: widget.isAdmin,
              currentIndex: _currentIndex,
              onTap: (newIndex) {
                setState(() {
                  _currentIndex = newIndex;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}