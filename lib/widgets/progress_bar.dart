import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_theme.dart';

class TojiProgressBar extends StatelessWidget {
  final int balance;
  final int maxBalance = 4500;

  const TojiProgressBar({super.key, required this.balance});

  String get levelName {
    if (balance < 1500) return 'Aprendiz de Assassino';
    if (balance < 3000) return 'Estrategista do Clã Zen\'in';
    return 'Predador Supremo';
  }

  int get levelNumber {
    if (balance < 1500) return 1;
    if (balance < 3000) return 2;
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    // Calcula o progresso de 0.0 a 1.0
    double progress = balance / maxBalance;
    if (progress > 1.0) progress = 1.0;
    if (progress < 0.0) progress = 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'NÍVEL $levelNumber: $levelName',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppTheme.electricBlue,
              ),
            ),
            Text(
              '$balance / $maxBalance',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Stack(
                children: [
                  // Fundo da barra
                  Container(
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFF3A3A3A)),
                    ),
                  ),
                  // Preenchimento
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: progress,
                    child: Container(
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppTheme.electricBlue,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.electricBlue.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF3A3A3A), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.electricBlue.withOpacity(0.2),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset('assets/images/lanca.png', fit: BoxFit.cover),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
