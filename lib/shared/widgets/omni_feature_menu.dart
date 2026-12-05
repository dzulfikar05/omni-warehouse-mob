import 'package:flutter/material.dart' hide Text;
import '../../core/localization/app_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/theme/app_colors.dart';
import 'omni_app_bar.dart';

class OmniFeaturePage extends ConsumerWidget {
  const OmniFeaturePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final tenantName = auth.tenantName ?? 'Gudang Malang (Hub Jatim)';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const OmniAppBar(),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const Text(
                'Fitur Lainnya',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pilih alur kerja gudang yang ingin dibuka',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),

              // Quick Session Status Header Strip
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Tenant: $tenantName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Group 1: Operasional Lapangan
              const Text(
                'OPERASIONAL LAPANGAN',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'RobotoMono',
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),

              _buildFeatureTile(
                context,
                icon: Icons.swap_horiz_rounded,
                iconColor: AppColors.warning,
                iconBg: AppColors.warningLight,
                iconBorder: AppColors.warningBorder,
                title: 'Transfer Stok',
                subtitle: 'Pindahkan item antar rak atau bay',
                route: '/more/transfer',
              ),
              const SizedBox(height: 8),

              _buildFeatureTile(
                context,
                icon: Icons.fact_check_outlined,
                iconColor: AppColors.success,
                iconBg: AppColors.successLight,
                iconBorder: AppColors.successBorder,
                title: 'Stok Opname',
                subtitle: 'Audit siklus & hitung fisik per rak',
                route: '/more/opname',
              ),
              const SizedBox(height: 16),

              // Group 2: Sistem & Antrean Data
              const Text(
                'SISTEM & ANTREAN DATA',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'RobotoMono',
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),

              _buildFeatureTile(
                context,
                icon: Icons.cloud_sync_rounded,
                iconColor: AppColors.primary,
                iconBg: AppColors.primaryLight,
                iconBorder: AppColors.primaryBorder,
                title: 'Sinkronisasi Data',
                subtitle: 'Status antrean transaksi offline lokal',
                route: '/more/sync',
              ),
              const SizedBox(height: 8),

              _buildFeatureTile(
                context,
                icon: Icons.notifications_outlined,
                iconColor: AppColors.primary,
                iconBg: AppColors.primaryLight,
                iconBorder: AppColors.primaryBorder,
                title: 'Notifikasi Operasional',
                subtitle: 'Pemberitahuan tugas & kedatangan kontainer',
                route: '/notifications',
              ),
              const SizedBox(height: 16),

              // Profile shortcut
              SizedBox(
                width: double.infinity,
                height: 44,
                child: TextButton.icon(
                  onPressed: () => context.go('/more/profile'),
                  icon: const Icon(Icons.person_outline_rounded, size: 16),
                  label: const Text(
                    'Buka Profil Operator',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.surfaceAlt,
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required Color iconBorder,
    required String title,
    required String subtitle,
    required String route,
    Widget? badge,
  }) {
    return InkWell(
      onTap: () => context.go(route),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: iconBorder),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 6),
                        badge,
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
