import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomFormAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final Color backgroundColor;
  final Color iconColor;
  final bool centerTitle;
  final List<Widget>? actions;

  const CustomFormAppBar({
    super.key,
    required this.title,
    required this.backgroundColor,
    this.iconColor = Colors.white,
    this.centerTitle = false,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      centerTitle: centerTitle,
      backgroundColor: Colors.transparent, // keep transparent for decoration
      iconTheme: IconThemeData(color: iconColor),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: backgroundColor,
        statusBarIconBrightness: Brightness.light,
      ),

      flexibleSpace: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          boxShadow: [
            BoxShadow(
              color: backgroundColor.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),

      title: Text(
        title,
        style: TextStyle(
          color: iconColor,
          fontWeight: FontWeight.w600,
          fontSize: 20,
          letterSpacing: 0.3,
        ),
      ),
      actions: actions,
    );

  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
