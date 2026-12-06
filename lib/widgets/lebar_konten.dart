import 'package:flutter/material.dart';

class LebarKonten extends StatelessWidget {
  const LebarKonten({
    super.key,
    required this.child,
    this.lebarMaks = 900,
  });

  final Widget child;
  final double lebarMaks;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: lebarMaks),
        child: child,
      ),
    );
  }
}