import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class Pb extends StatelessWidget {
  final double v;
  const Pb(this.v, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: LinearProgressIndicator(
        value: v.clamp(0, 1).toDouble(),
        minHeight: 8,
        backgroundColor: soft,
        color: pr,
      ),
    ),
  );
}

class Seg extends StatelessWidget {
  final List<String> o;
  final int i;
  final ValueChanged<int> f;

  const Seg(this.o, this.i, this.f, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: soft,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      children: [
        for (var k = 0; k < o.length; k++)
          Expanded(
            child: GestureDetector(
              onTap: () => f(k),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: k == i ? pr : null,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  o[k],
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: k == i ? Colors.white : ink,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}