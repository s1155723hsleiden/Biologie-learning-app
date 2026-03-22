import 'package:flutter/material.dart';

const secondaryColor = Color.fromRGBO(44, 104, 39, 1); // 30%

class Barrier extends StatelessWidget {
  final double barrierX;
  final double barrierY;
  final double barrierWidth;
  final double barrierHeight;

  const Barrier({
    super.key,
    required this.barrierX,
    required this.barrierY,
    required this.barrierWidth,
    required this.barrierHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "Obstacle barrier",
      child: Container(
        alignment: Alignment(
          (2 * barrierX + barrierWidth) / (2 - barrierWidth),
          (2 * barrierY + barrierHeight) / (2 - barrierHeight),
        ),
        child: Container(
          height: MediaQuery.of(context).size.height * 2 / 3 * barrierHeight,
          width: MediaQuery.of(context).size.width * barrierWidth / 2,
          decoration: BoxDecoration(
            color: secondaryColor,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}