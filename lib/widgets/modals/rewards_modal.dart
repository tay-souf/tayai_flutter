// ═══════════════════════════════════════════
//  TayAI Flutter — Rewards Modal
//  ترجمة showOffersModal من Layout.tsx
// ═══════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/app_state.dart';
import '../../core/theme/app_colors.dart';

void showRewardsModal(BuildContext context) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.6),
    builder: (ctx) => const _RewardsModal(),
  );
}

class _RewardsModal extends StatelessWidget {
  const _RewardsModal();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final lang = app.lang;

    final offers = [
      {
        'titleEn': 'Invite a Friend',
        'titleAr': 'دعوة صديق',
        'descEn': 'Get 5000 tokens when they sign up',
        'descAr': 'احصل على 5000 رمز عند تسجيلهم',
        'reward': '+5000',
        'icon': Icons.people_outline_rounded,
        'color': AppColors.green,
      },
      {
        'titleEn': 'Daily Check-in',
        'titleAr': 'تسجيل الدخول اليومي',
        'descEn': 'Claim your daily 100 free tokens',
        'descAr': 'احصل على 100 رمز مجاني يومياً',
        'reward': '+100',
        'icon': Icons.smart_toy_outlined,
        'color': AppColors.yellow,
      },
      {
        'titleEn': 'Follow on Twitter',
        'titleAr': 'تابعنا على تويتر',
        'descEn': 'Follow @TayAI to stay updated',
        'descAr': 'تابعنا للبقاء على اطلاع',
        'reward': '+500',
        'icon': Icons.public_rounded,
        'color': AppColors.blue,
      },
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF333333)),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x332B5AED), Color(0x338B5CF6)],
                ),
                border: Border(
                  bottom: BorderSide(color: Color(0x80333333)),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF2B5AED), Color(0xFF8B5CF6)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.emoji_events_rounded,
                        color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    app.t('Earn Free Tokens'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    app.t('Complete simple tasks to earn premium tokens for K2.6 Thinking and Swarm capabilities.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFE1E1E1),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // Offers list
            Container(
              color: const Color(0xFF111113),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: offers
                    .map((offer) => _OfferItem(
                          title: app.t(offer['titleEn'] as String),
                          desc: app.t(offer['descEn'] as String),
                          reward: offer['reward'] as String,
                          icon: offer['icon'] as IconData,
                          color: offer['color'] as Color,
                        ))
                    .toList(),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF1A1A1C),
                border: Border(top: BorderSide(color: Color(0xFF333333))),
              ),
              child: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    app.t('Maybe Later'),
                    style:
                        const TextStyle(color: Color(0xFFAAAAAA), fontSize: 13),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfferItem extends StatelessWidget {
  final String title;
  final String desc;
  final String reward;
  final IconData icon;
  final Color color;
  const _OfferItem(
      {required this.title,
      required this.desc,
      required this.reward,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF333333)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2C),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(desc,
                    style: const TextStyle(
                        color: Color(0xFF888888), fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(reward,
                style: TextStyle(
                    color: AppColors.blue,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
