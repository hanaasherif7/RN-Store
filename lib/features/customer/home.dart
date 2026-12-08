import 'package:material_ui/material_ui.dart';
import 'package:store/themes/colors.dart';
import 'package:store/widgets/bottom_navbar.dart';

class HomeCustomer extends StatefulWidget {
  const HomeCustomer({super.key});

  @override
  State<HomeCustomer> createState() => _HomeCustomerState();
}

class _HomeCustomerState extends State<HomeCustomer> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children:[
            Padding(
              padding: EdgeInsetsGeometry.only(
                top: MediaQuery.sizeOf(context).height*0.04,
                left: MediaQuery.sizeOf(context).width*0.01,
                right: MediaQuery.sizeOf(context).width*0.01
              ),
              child: Row(
              children:[
                Image.asset(
                  'assets/images/app_icon.png',
                  width: 80,
                  height: 80,
                ),
                Text(
                  "Welcome, Customer",
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                  )
              ]
            ),
            ),
            SizedBox(height:MediaQuery.sizeOf(context).height*0.01),
            
          ]
            ),
      bottomNavigationBar: BottomNavbar(isAdmin: false)
    );
  }
}