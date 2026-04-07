import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final String? title;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool safeArea;
  final EdgeInsetsGeometry? padding;
  final List<Widget>? actions;
  final Widget? leading;

  const AppScaffold({
    super.key,
    required this.body,
    this.title,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.safeArea = true,
    this.padding,
    this.actions,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = body;
    
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    if (safeArea) {
      content = SafeArea(child: content);
    }

    return Scaffold(
      appBar: title != null 
        ? AppBar(
            title: Text(title!),
            actions: actions,
            leading: leading,
          ) 
        : null,
      body: content,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
