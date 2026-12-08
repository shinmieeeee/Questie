import 'package:flutter/material.dart';
import '../../../services/supabase_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/xp_progress_bar.dart';

class PetSummaryCard extends StatelessWidget {
  const PetSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [soft, soft2]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: Image.asset(app.currentPetAsset, fit: BoxFit.contain),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(app.petName, style: h1),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: pr,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'Level ${app.lvl}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${app.xp} / 500 XP • ${500 - app.xp} XP to Level ${app.lvl + 1}',
                  style: s1.copyWith(fontSize: 10),
                ),
                Pb(app.xp / 500),
              ],
            ),
          ),
        ],
      ),
    );
  }
}