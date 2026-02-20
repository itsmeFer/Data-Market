import 'package:flutter/material.dart';
import '../api/api_client.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _api = ApiClient.instance;

  late Future<List<dynamic>> _futureUsers;
  late Future<Map<String, dynamic>> _futureMe; // <- INI WAJIB DI-INIT

  @override
  void initState() {
    super.initState();

    // recent users
    _futureUsers = _api.getUsers(page: 1, limit: 5);

    // data user yang login
    _futureMe = _api.getMe(); // GANTI kalau method-mu beda namanya
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;

          return Row(
            children: [
              if (isWide) _buildSidebar(theme),
              Expanded(
                child: Column(
                  children: [
                    _buildTopBar(theme, isWide),
                    const Divider(height: 1),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ==== HEADER PAKAI NAMA USER ====
                            FutureBuilder<Map<String, dynamic>>(
                              future: _futureMe,
                              builder: (context, snapshot) {
                                String displayName = 'Admin';

                                if (snapshot.hasData) {
                                  final data = snapshot.data!;
                                  displayName = (data['name'] ??
                                          data['username'] ??
                                          data['email'] ??
                                          'Admin')
                                      .toString();
                                }

                                return _buildHeaderSection(
                                    theme, displayName);
                              },
                            ),
                            const SizedBox(height: 20),
                            _buildStatsRow(theme, isWide),
                            const SizedBox(height: 24),
                            _buildQuickActions(theme, isWide),
                            const SizedBox(height: 24),
                            _buildRecentUsersCard(theme),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      drawer: MediaQuery.of(context).size.width < 900
          ? Drawer(child: SafeArea(child: _buildSidebarContent(theme)))
          : null,
    );
  }

  // ==================== SIDEBAR ====================

  Widget _buildSidebar(ThemeData theme) {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: SafeArea(child: _buildSidebarContent(theme)),
    );
  }

  Widget _buildSidebarContent(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Brand
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset('assets/logo/logo.png', fit: BoxFit.cover),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dataset Market',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Admin',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1),

        _SidebarItem(
          icon: Icons.dashboard_outlined,
          label: 'Dashboard',
          selected: true,
          onTap: () {},
        ),
        _SidebarItem(
          icon: Icons.people_alt_outlined,
          label: 'Users',
          onTap: () {},
        ),
        _SidebarItem(
          icon: Icons.storage_outlined,
          label: 'Datasets',
          onTap: () {},
        ),
        _SidebarItem(
          icon: Icons.shopping_bag_outlined,
          label: 'Transaksi',
          onTap: () {},
        ),
        _SidebarItem(
          icon: Icons.settings_outlined,
          label: 'Pengaturan',
          onTap: () {},
        ),

        const Spacer(),

        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
            ),
            onPressed: () {
              _api.accessToken = null;
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ),
      ],
    );
  }

  // ==================== TOP BAR ====================

  Widget _buildTopBar(ThemeData theme, bool isWide) {
    return SafeArea(
      bottom: false,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 24 : 16,
          vertical: 10,
        ),
        color: Colors.white,
        child: Row(
          children: [
            if (!isWide)
              Builder(
                builder: (ctx) => IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () {
                    Scaffold.of(ctx).openDrawer();
                  },
                ),
              ),
            if (!isWide) const SizedBox(width: 4),
            Text(
              'Dashboard',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.teal.withOpacity(0.06),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.teal,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Online',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.teal.shade800,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.teal.shade600,
              child: const Icon(
                Icons.admin_panel_settings,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== HEADER ====================

  Widget _buildHeaderSection(ThemeData theme, String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selamat datang, $name 👋',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Ringkasan singkat aktivitas Dataset Market hari ini.',
          style:
              theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
        ),
      ],
    );
  }

  // ==================== STATS CARDS ====================

  Widget _buildStatsRow(ThemeData theme, bool isWide) {
    final children = [
      _StatCard(
        label: 'Total Users',
        value: '—',
        icon: Icons.people_alt_outlined,
        accentColor: Colors.teal,
        subtitle: 'Semua role',
      ),
      _StatCard(
        label: 'Total Dataset',
        value: '—',
        icon: Icons.storage_rounded,
        accentColor: Colors.indigo,
        subtitle: 'Semua kategori',
      ),
      _StatCard(
        label: 'Transaksi Hari Ini',
        value: '—',
        icon: Icons.shopping_cart_outlined,
        accentColor: Colors.orange,
        subtitle: 'Update otomatis',
      ),
    ];

    if (isWide) {
      return Row(
        children: [
          for (final c in children)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: c,
              ),
            ),
        ],
      );
    } else {
      return Column(
        children: [
          for (final c in children) ...[
            c,
            const SizedBox(height: 12),
          ],
        ],
      );
    }
  }

  // ==================== QUICK ACTIONS ====================

  Widget _buildQuickActions(ThemeData theme, bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _QuickActionButton(
              icon: Icons.person_add_alt_1,
              label: 'Tambah User',
              onTap: () {},
            ),
            _QuickActionButton(
              icon: Icons.upload_file_outlined,
              label: 'Upload Dataset',
              onTap: () {},
            ),
            _QuickActionButton(
              icon: Icons.receipt_long_outlined,
              label: 'Lihat Transaksi',
              onTap: () {},
            ),
            _QuickActionButton(
              icon: Icons.settings_outlined,
              label: 'Pengaturan Sistem',
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }

  // ==================== RECENT USERS LIST ====================

  Widget _buildRecentUsersCard(ThemeData theme) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Users',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Beberapa user terakhir yang terdaftar.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<dynamic>>(
              future: _futureUsers,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Gagal memuat users: ${snapshot.error}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.red,
                      ),
                    ),
                  );
                }

                final users = snapshot.data ?? [];
                if (users.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Belum ada user terdaftar.'),
                  );
                }

                return Column(
                  children: [
                    for (final u in users) ...[
                      _RecentUserTile(
                        user: u as Map<String, dynamic>,
                      ),
                      const Divider(height: 1),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== WIDGET KECIL2 ====================

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.teal.shade700 : Colors.grey[800];

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? Colors.teal.withOpacity(0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: color,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final String? subtitle;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Colors.grey[800]),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentUserTile extends StatelessWidget {
  final Map<String, dynamic> user;

  const _RecentUserTile({required this.user});

  @override
  Widget build(BuildContext context) {
    final username = user['username']?.toString() ?? 'No username';
    final email = user['email']?.toString() ?? '-';
    final role = user['role']?.toString() ?? '-';

    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: Colors.teal.withOpacity(0.15),
        child: Text(
          username.isNotEmpty ? username[0].toUpperCase() : '?',
          style: TextStyle(
            color: Colors.teal.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      title: Text(username),
      subtitle: Text('$email\nRole: $role'),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right, size: 20),
    );
  }
}
