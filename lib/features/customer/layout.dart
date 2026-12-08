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
        title: Header(title: widget.title),
            ),
        body: widget.body,
      bottomNavigationBar: BottomNavbar(isAdmin: widget.isAdmin)
    );
  }
}