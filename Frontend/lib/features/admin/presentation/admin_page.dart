import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/nexus_badge.dart';
import '../../../shared/widgets/nexus_button.dart';
import '../../../shared/widgets/nexus_card.dart';
import '../../auth/providers/auth_provider.dart';

class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Top nav bar
          _buildTopNav(context, ref, authState, isMobile),
          // Content
          Expanded(
            child: Row(
              children: [
                // Side nav
                if (!isMobile) _buildSideNav(context),
                if (!isMobile)
                  const VerticalDivider(width: 1, thickness: 1),
                // Main content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Workspace Management',
                                  style: AppTypography.headlineMd.copyWith(
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Monitor and manage registered entities',
                                  style: AppTypography.bodySm.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            if (!isMobile)
                              Row(
                                children: [
                                  NexusButton(
                                    label: 'Filter',
                                    icon: Icons.filter_list,
                                    variant: NexusButtonVariant.outlined,
                                    onPressed: () {},
                                  ),
                                  const SizedBox(width: 8),
                                  NexusButton(
                                    label: 'Add Entity',
                                    icon: Icons.add,
                                    onPressed: () {},
                                  ),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Stats grid
                        _buildStatsGrid(isMobile),
                        const SizedBox(height: 24),
                        // Users table
                        _buildUsersTable(),
                        const SizedBox(height: 24),
                        // System log
                        _buildSystemLog(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopNav(
      BuildContext context, WidgetRef ref, AuthState authState, bool isMobile) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.menu, size: 20),
              onPressed: () {},
              color: AppColors.onSurfaceVariant,
            ),
          Text(
            'ORCHESTRA AI',
            style: AppTypography.label.copyWith(
              color: AppColors.primaryAction,
              fontSize: 14,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(width: 32),
          if (!isMobile) ...[
            _navLink('Dashboard', true),
            _navLink('Logs', false),
            _navLink('Usage', false),
            _navLink('Team', false),
          ],
          const Spacer(),
          if (!isMobile) ...[
            // Search
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 14, color: AppColors.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text(
                    'CMD+K',
                    style: AppTypography.monoSm.copyWith(
                      color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.notifications_none, size: 20),
              onPressed: () {},
              color: AppColors.onSurfaceVariant,
            ),
            IconButton(
              icon: const Icon(Icons.settings, size: 20),
              onPressed: () {},
              color: AppColors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            NexusButton(
              label: 'Deploy',
              icon: Icons.rocket_launch,
              onPressed: () {},
            ),
            const SizedBox(width: 12),
          ],
          // User avatar
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.surfaceContainerHigh,
            child: Text(
              (authState.email ?? 'A')[0].toUpperCase(),
              style: AppTypography.label.copyWith(
                color: AppColors.primaryAction,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navLink(String label, bool isActive) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        label,
        style: AppTypography.bodyMd.copyWith(
          color: isActive ? AppColors.onSurface : AppColors.onSurfaceVariant,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildSideNav(BuildContext context) {
    return Container(
      width: 220,
      color: AppColors.surfaceContainerLow,
      child: Column(
        children: [
          // Project info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Project Alpha',
                  style: AppTypography.headlineSm.copyWith(
                    color: AppColors.onSurface,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Running v4.2',
                  style: AppTypography.monoSm.copyWith(
                    color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          const SizedBox(height: 8),
          _sideNavItem(Icons.smart_toy, 'Playground', false, () => context.go('/chat')),
          _sideNavItem(Icons.history, 'History', false, () {}),
          _sideNavItem(Icons.admin_panel_settings, 'Admin', true, () {}),
          _sideNavItem(Icons.model_training, 'Models', false, () {}),
          _sideNavItem(Icons.memory, 'Compute', false, () {}),
          _sideNavItem(Icons.api, 'API', false, () {}),
          const Spacer(),
          const Divider(),
          _sideNavItem(Icons.help_outline, 'Support', false, () {}),
          _sideNavItem(Icons.description, 'Docs', false, () {}),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _sideNavItem(
      IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.surfaceVariant : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: isActive
              ? const Border(
                  left: BorderSide(
                    color: AppColors.primaryAction,
                    width: 4,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive
                  ? AppColors.primaryAction
                  : AppColors.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: AppTypography.bodyMd.copyWith(
                color: isActive
                    ? AppColors.primary
                    : AppColors.onSurfaceVariant,
                fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(bool isMobile) {
    return isMobile
        ? Column(
            children: [
              _statCard('Total Users', '1,248', '+12%', Icons.people),
              const SizedBox(height: 12),
              _statCard(
                  'Active Now', '342', 'LIVE', Icons.show_chart,
                  isLive: true),
              const SizedBox(height: 12),
              _statCard('API Throughput', '582 req/s', 'Peak: 1.2k',
                  Icons.speed),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: _statCard(
                    'Total Users', '1,248', '+12%', Icons.people),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _statCard(
                    'Active Now', '342', 'LIVE', Icons.show_chart,
                    isLive: true),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _statCard('API Throughput', '582 req/s',
                    'Peak: 1.2k', Icons.speed),
              ),
            ],
          );
  }

  Widget _statCard(String title, String value, String subtitle, IconData icon,
      {bool isLive = false}) {
    return NexusCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title.toUpperCase(),
                style: AppTypography.label.copyWith(
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
                ),
              ),
              Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTypography.headlineLg.copyWith(
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (isLive) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                subtitle,
                style: AppTypography.monoSm.copyWith(
                  color: isLive
                      ? AppColors.success
                      : AppColors.primaryAction,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTable() {
    final users = [
      {'name': 'Alex Chen', 'email': 'alex@nexus.ai', 'role': 'Admin', 'status': 'Live', 'pulse': '2m ago'},
      {'name': 'Sarah Kim', 'email': 'sarah@nexus.ai', 'role': 'User', 'status': 'Live', 'pulse': '5m ago'},
      {'name': 'Mike Ross', 'email': 'mike@nexus.ai', 'role': 'User', 'status': 'Offline', 'pulse': '3h ago'},
      {'name': 'Priya Patel', 'email': 'priya@nexus.ai', 'role': 'Admin', 'status': 'Live', 'pulse': '1m ago'},
    ];

    return NexusCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'REGISTERED ENTITIES',
              style: AppTypography.label.copyWith(
                color: AppColors.onSurface,
                letterSpacing: 2,
              ),
            ),
          ),
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.border, width: 1),
                bottom: BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            child: Row(
              children: [
                _tableHeader('NAME', flex: 3),
                _tableHeader('ROLE', flex: 1),
                _tableHeader('STATUS', flex: 1),
                _tableHeader('PULSE', flex: 1),
                const SizedBox(width: 40),
              ],
            ),
          ),
          // Table rows
          ...users.map((u) => _tableRow(u)),
          // Pagination
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Showing 1-4 of 1,248 entities',
                  style: AppTypography.monoSm.copyWith(
                    color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                ),
                Row(
                  children: [
                    NexusButton(
                      label: 'Prev',
                      variant: NexusButtonVariant.outlined,
                      onPressed: () {},
                    ),
                    const SizedBox(width: 8),
                    NexusButton(
                      label: 'Next',
                      variant: NexusButtonVariant.outlined,
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tableHeader(String label, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        style: AppTypography.label.copyWith(
          color: AppColors.onSurface.withValues(alpha: 0.5),
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _tableRow(Map<String, String> user) {
    final isAdmin = user['role'] == 'Admin';
    final isLive = user['status'] == 'Live';

    return _HoverableRow(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Name + Email
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.surfaceContainerHigh,
                    child: Text(
                      user['name']![0],
                      style: AppTypography.label.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name']!,
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        user['email']!,
                        style: AppTypography.monoSm.copyWith(
                          color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Role
            Expanded(
              child: NexusBadge(
                text: user['role']!,
                variant:
                    isAdmin ? NexusBadgeVariant.admin : NexusBadgeVariant.user,
              ),
            ),
            // Status
            Expanded(
              child: NexusBadge(
                text: user['status']!,
                variant:
                    isLive ? NexusBadgeVariant.live : NexusBadgeVariant.offline,
              ),
            ),
            // Pulse
            Expanded(
              child: Text(
                user['pulse']!,
                style: AppTypography.monoSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            // Actions
            IconButton(
              icon: const Icon(Icons.more_vert, size: 18),
              onPressed: () {},
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemLog() {
    final logs = [
      {'time': '18:54:22', 'msg': '[INFO] WebSocket connection established — client_id: nexus-042', 'type': 'info'},
      {'time': '18:54:19', 'msg': '[WARN] Rate limit threshold at 85% — scaling recommended', 'type': 'warn'},
      {'time': '18:54:15', 'msg': '[INFO] Model claude-3.5-sonnet loaded — latency: 142ms', 'type': 'info'},
      {'time': '18:54:11', 'msg': '[ERROR] API key validation failed — user: guest_047', 'type': 'error'},
      {'time': '18:54:08', 'msg': '[INFO] System health check passed — all nodes operational', 'type': 'info'},
    ];

    return NexusCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.terminal, size: 16, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 8),
                Text(
                  'SYSTEM STREAM',
                  style: AppTypography.label.copyWith(
                    color: AppColors.onSurface,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              border: Border(
                top: BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: logs.map((log) {
                Color msgColor;
                switch (log['type']) {
                  case 'error':
                    msgColor = AppColors.error;
                    break;
                  case 'warn':
                    msgColor = const Color(0xFFFFA726);
                    break;
                  default:
                    msgColor = AppColors.onSurfaceVariant;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log['time']!,
                        style: AppTypography.monoSm.copyWith(
                          color: AppColors.primaryAction,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          log['msg']!,
                          style: AppTypography.monoSm.copyWith(
                            color: msgColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// Hoverable row widget for table
class _HoverableRow extends StatefulWidget {
  final Widget child;
  const _HoverableRow({required this.child});
  @override
  State<_HoverableRow> createState() => _HoverableRowState();
}

class _HoverableRowState extends State<_HoverableRow> {
  bool _isHovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _isHovered ? AppColors.surfaceContainer : Colors.transparent,
          border: _isHovered
              ? const Border(
                  left: BorderSide(color: AppColors.primaryContainer, width: 3),
                  bottom: BorderSide(color: AppColors.border, width: 1),
                )
              : const Border(
                  bottom: BorderSide(color: AppColors.border, width: 1),
                ),
        ),
        child: widget.child,
      ),
    );
  }
}
