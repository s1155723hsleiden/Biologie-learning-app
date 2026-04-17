import 'package:flutter/material.dart';

class Mybacteria extends StatelessWidget {
  final double bacteriaX;
  final double bacteriaY;
  final double bacteriaWidth;
  final double bacteriaHeight;

  const Mybacteria({
    super.key,
    required this.bacteriaX,
    required this.bacteriaY,
    required this.bacteriaWidth,
    required this.bacteriaHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "Player character",
      child: Container(
        alignment: Alignment(
          (2 * bacteriaX + bacteriaWidth) / (2 - bacteriaWidth),
          (2 * bacteriaY + bacteriaHeight) / (2 - bacteriaHeight),
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 2 / 3 * bacteriaHeight,
          width: MediaQuery.of(context).size.width * bacteriaWidth / 2,
          child: Image.asset(
            'assets/images/ibuprofen.png',
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }
}