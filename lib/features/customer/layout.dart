import 'package:material_ui/material_ui.dart';
import 'package:store/themes/colors.dart';
import 'package:store/widgets/bottom_navbar.dart';
import 'package:store/widgets/header.dart';

class Layout extends StatefulWidget {
  final String title;
  final bool isAdmin;
  final Widget body;
  const Layout({super.key, required this.title, required this.isAdmin, required this.body});

  @override
  State<Layout> createState() => _LayoutState();
}

class _LayoutState extends State<Layout> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        // backgroundColor: Colors.transparent,
        backgroundColor: AppColors.champagneBeige,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Header(title: widget.title),
            ),
        body: Stack(
          children: [
            SingleChildScrollView(
              child: widget.body,
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: BottomNavbar(isAdmin: widget.isAdmin),
            ),
          ],
        )

    );
  }
}