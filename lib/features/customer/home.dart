import 'package:material_ui/material_ui.dart';
import 'package:store/themes/colors.dart';
import 'package:store/widgets/bottom_navbar.dart';
import 'package:store/widgets/header.dart';
import 'package:store/features/customer/layout.dart';

class HomeCustomer extends StatefulWidget {
  const HomeCustomer({super.key});

  @override
  State<HomeCustomer> createState() => _HomeCustomerState();
}

class _HomeCustomerState extends State<HomeCustomer> {
  @override
  Widget build(BuildContext context) {
    return Layout(
      title: "Welcome, Customer",
      isAdmin: false,
      body: 
      Center(
        child: Text(
          "Customer Home Page",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}