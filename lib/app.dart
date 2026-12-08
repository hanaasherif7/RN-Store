import 'package:material_ui/material_ui.dart';
import 'package:store/features/admin/add_products.dart';
import 'package:store/features/customer/home_customer.dart';
// import 'package:store/features/admin/add_products.dart';

class Store extends StatelessWidget {
  const Store({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RN Store',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: CustomerHomeScreen()
    );
  }
}