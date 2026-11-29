import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class Btn extends StatelessWidget {
  final String t;
  final VoidCallback f;
  final bool outline;

  const Btn(this.t, this.f, {super.key, this.outline = false});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: SizedBox(
      width: double.infinity,
      height: 50,
      child: GestureDetector(
        onTap: f,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: outline
                ? null
                : const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [pr2, pr],
            ),
            color: outline ? card : null,
            border: outline ? Border.all(color: line) : null,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            t,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: outline ? ink : Colors.white,
            ),
          ),
        ),
      ),
    ),
  );
}