import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editNgrokUrl(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final ctrl = TextEditingController(text: auth.currentBaseUrl);

    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah URL Server Ngrok'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Base URL API (HTTPS Ngrok)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (updated != null && updated.trim().isNotEmpty && context.mounted) {
      await auth.updateServerUrl(updated);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('URL API diperbarui: ${auth.currentBaseUrl}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const BrandTitle()),
      body: RefreshIndicator(
        onRefresh: () => auth.refreshProfile(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const EyebrowLabel('AKUN SAYA'),
            const SizedBox(height: 6),
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: const CircleAvatar(
                  backgroundColor: AppColors.mintSoft,
                  child: Icon(Icons.person_rounded, color: AppColors.accent),
                ),
                title: Text(
                  user?.name ?? '-',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                subtitle: Text(
                  '${user?.email ?? "-"}\nRole: ${user?.role ?? "wisatawan"}',
                  style: const TextStyle(color: AppColors.secondaryText),
                ),
                isThreeLine: true,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.phone_outlined, color: AppColors.accent),
                    title: const Text('Nomor Telepon'),
                    subtitle: Text(user?.phone?.isNotEmpty == true ? user!.phone! : '-'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.home_outlined, color: AppColors.accent),
                    title: const Text('Alamat'),
                    subtitle: Text(user?.address?.isNotEmpty == true ? user!.address! : '-'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.dns_outlined, color: AppColors.accent),
                    title: const Text('Endpoint Ngrok API'),
                    subtitle: Text(auth.currentBaseUrl),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () => _editNgrokUrl(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => auth.logout(),
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Keluar', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.red.shade300),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
