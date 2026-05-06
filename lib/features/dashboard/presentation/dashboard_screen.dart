import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/local_db.dart';
import '../../check_in/domain/participant.dart';
import '../../event_setup/presentation/event_setup_provider.dart';
import 'dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(eventSettingsProvider);
    final participantsAsync = ref.watch(participantsStreamProvider);
    final isOnline = ref.watch(connectivityProvider);
    final pendingSync = ref.watch(pendingSyncCountProvider);

    if (settings == null) {
      return Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => context.go('/setup'),
            child: const Text('Go to Event Setup'),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Premium SliverAppBar ───────────────────────────────────────
          SliverAppBar(
            expandedHeight: 170,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(settings.eventName,
                      style: GoogleFonts.inter(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  Text(
                    DateFormat('EEE, MMM dd yyyy  •  hh:mm a')
                        .format(settings.eventDateTime),
                    style: GoogleFonts.inter(fontSize: 10, color: Colors.white70),
                  ),
                ],
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF9C63FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Align(
                  alignment: Alignment(0.88, -0.3),
                  child: Opacity(
                    opacity: 0.13,
                    child: Icon(Icons.event, size: 130, color: Colors.white),
                  ),
                ),
              ),
            ),
            actions: [
              // Sync badge
              pendingSync.when(
                data: (count) => count > 0
                    ? Padding(
                        padding: const EdgeInsets.only(right: 4, top: 8),
                        child: Tooltip(
                          message: '$count items pending sync',
                          child: Badge(
                            label: Text('$count'),
                            child: const Icon(Icons.cloud_sync_outlined,
                                color: Colors.white),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
              IconButton(
                icon: const Icon(Icons.history_rounded, color: Colors.white),
                tooltip: 'View Logs',
                onPressed: () => context.push('/logs'),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (v) async {
                  if (v == 'reset') {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        title: const Text('Reset Event'),
                        content: const Text(
                            'This clears all check-in records and event settings. Continue?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel')),
                          TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Reset',
                                  style: TextStyle(color: Colors.red))),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await LocalDB.participantsBox.clear();
                      await LocalDB.settingsBox.clear();
                      await LocalDB.syncQueueBox.clear();
                      ref.invalidate(eventSettingsProvider);
                      if (context.mounted) context.go('/setup');
                    }
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'reset', child: Text('🔄 Reset Event')),
                ],
              ),
            ],
          ),

          // ── Connectivity Banner ────────────────────────────────────────
          isOnline.when(
            data: (online) => online
                ? const SliverToBoxAdapter(child: SizedBox.shrink())
                : SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      color: Colors.orange.shade700,
                      child: Row(
                        children: [
                          const Icon(Icons.wifi_off_rounded,
                              color: Colors.white, size: 18),
                          const SizedBox(width: 10),
                          Text(
                            'Offline — check-ins saved locally, will sync on reconnect',
                            style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
            loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
            error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
          ),

          // ── Body ──────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: participantsAsync.when(
              data: (participants) => _DashboardBody(
                participants: participants.toList(),
                capacity: settings.capacity,
              ),
              loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator())),
              error: (e, _) =>
                  SliverFillRemaining(child: Center(child: Text('Error: $e'))),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          HapticFeedback.mediumImpact();
          context.push('/check-in');
        },
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label:
            Text('Check-In', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 6,
      ),
    );
  }
}

// ── Dashboard Body ───────────────────────────────────────────────────────────
class _DashboardBody extends StatelessWidget {
  final List<Participant> participants;
  final int capacity;
  const _DashboardBody({required this.participants, required this.capacity});

  @override
  Widget build(BuildContext context) {
    final count = participants.length;
    final remaining = capacity - count;
    final pct = capacity > 0 ? (count / capacity).clamp(0.0, 1.0) : 0.0;

    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (pct >= 1.0) {
      statusColor = AppColors.statusFull;
      statusText = 'Full Capacity';
      statusIcon = Icons.warning_rounded;
    } else if (pct > 0.7) {
      statusColor = AppColors.statusModerate;
      statusText = 'Moderate';
      statusIcon = Icons.trending_up_rounded;
    } else {
      statusColor = AppColors.statusSafe;
      statusText = 'Safe';
      statusIcon = Icons.check_circle_rounded;
    }

    return SliverList(
      delegate: SliverChildListDelegate([
        // Status card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 30),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Crowd Status',
                      style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500)),
                  Text(statusText,
                      style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: statusColor)),
                ],
              ),
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: pct),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOut,
                builder: (_, val, __) => Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 68,
                      height: 68,
                      child: CircularProgressIndicator(
                        value: val,
                        strokeWidth: 8,
                        backgroundColor: Colors.grey.shade200,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(statusColor),
                      ),
                    ),
                    Text('${(val * 100).toInt()}%',
                        style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: statusColor)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Stat cards
        Row(
          children: [
            Expanded(
                child: _StatCard(
                    label: 'Checked In',
                    value: '$count',
                    icon: Icons.how_to_reg_rounded,
                    color: AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(
                child: _StatCard(
                    label: 'Remaining',
                    value: '$remaining',
                    icon: Icons.event_seat_rounded,
                    color: remaining > 0
                        ? AppColors.statusSafe
                        : AppColors.statusFull)),
            const SizedBox(width: 10),
            Expanded(
                child: _StatCard(
                    label: 'Capacity',
                    value: '$capacity',
                    icon: Icons.people_alt_rounded,
                    color: Colors.blueGrey)),
          ],
        ),
        const SizedBox(height: 24),

        // Recent check-ins
        if (participants.isNotEmpty) ...[
          Text('Recent Check-ins',
              style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          ...participants.reversed.take(5).map((p) => _RecentTile(p)),
          if (participants.length > 5)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton(
                onPressed: () {},
                child: Text('View all ${participants.length} records →',
                    style: GoogleFonts.inter(color: AppColors.primary)),
              ),
            ),
        ] else
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 48),
              child: Column(
                children: [
                  Icon(Icons.qr_code_2_rounded,
                      size: 72, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('No check-ins yet',
                      style: GoogleFonts.inter(
                          color: AppColors.textSecondary, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text('Tap "Check-In" below to start scanning',
                      style: GoogleFonts.inter(
                          color: AppColors.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ),
      ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.75), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.32),
            blurRadius: 12,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 26),
          const SizedBox(height: 8),
          Text(value,
              style: GoogleFonts.inter(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
          Text(label,
              style: GoogleFonts.inter(
                  fontSize: 11,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  final Participant p;
  const _RecentTile(this.p);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Text(
              p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
              style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontSize: 16),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name,
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.textPrimary)),
                Text('ID: ${p.id}',
                    style: GoogleFonts.inter(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text(DateFormat('hh:mm a').format(p.checkInTime),
              style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500)),
          const SizedBox(width: 6),
          const Icon(Icons.check_circle, color: AppColors.statusSafe, size: 18),
        ],
      ),
    );
  }
}
