import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';

class CompanionSelectionCard extends StatelessWidget {
  final String type;
  final bool selected;
  final VoidCallback onTap;

  const CompanionSelectionCard({
    super.key,
    required this.type,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? soft : card,
            border: Border.all(color: selected ? pr : line),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              SizedBox(
                width: 110,
                height: 110,
                child: Image.asset(
                  type == 'dog'
                      ? 'assets/images/happydog_lvl1-3.png'
                      : 'assets/images/happycat_lvl1-3.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 8),
              Text(type == 'dog' ? 'Dog' : 'Cat', style: b1),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: pr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}