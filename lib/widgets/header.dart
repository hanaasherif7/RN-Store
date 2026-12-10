import 'package:flutter/material.dart';
import 'package:store/themes/colors.dart';

class Header extends StatelessWidget {
  final String title;
  const Header({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
              padding: EdgeInsetsGeometry.only(
                top: MediaQuery.sizeOf(context).height*0.04,
                left: MediaQuery.sizeOf(context).width*0.01,
                right: MediaQuery.sizeOf(context).width*0.01,
                bottom: MediaQuery.sizeOf(context).height*0.04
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
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                  )
              ]
            ),
            );
  }
}