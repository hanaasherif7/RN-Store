import 'package:material_ui/material_ui.dart';
import 'package:store/themes/colors.dart';

class BottomNavbar extends StatefulWidget {
  final bool isAdmin;
  const BottomNavbar({super.key, this.isAdmin = false});

  @override
  State<BottomNavbar> createState() => _BottomNavbarState();
}

class _BottomNavbarState extends State<BottomNavbar> {
  int index = 0;

  Widget _buildNavBarItem(int index, IconData icon , String label){
    bool isSelected = this.index == index;
    return GestureDetector(
      onTap: (){
        setState(() {
          this.index = index;
        });
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.white : AppColors.textSecondary),
            SizedBox(width: 8),
            isSelected ? Text(label, style: TextStyle(color: Colors.white)) : SizedBox.shrink(),
          ],
        ),
      )
    );

  }
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.sizeOf(context).height*0.02,
        left: MediaQuery.sizeOf(context).width*0.02,
        right: MediaQuery.sizeOf(context).width*0.02,
        top: MediaQuery.sizeOf(context).height*0.02
        ),
      child:
    Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      height: MediaQuery.sizeOf(context).height * 0.07,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child:
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavBarItem(0, Icons.home, "Home"),
          _buildNavBarItem(1, Icons.receipt_long_outlined, "Orders"),
          _buildNavBarItem(2, Icons.shopping_cart, "Cart"),
          _buildNavBarItem(3, Icons.person, "Profile"),
        ],),)
    )
        );
  }
}