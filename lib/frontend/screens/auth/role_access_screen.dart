import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/models/app_user.dart';
import 'package:bursa_app/backend/services/dashboard_resolver.dart';
import 'package:bursa_app/backend/services/session_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/auth/registration_screen.dart';

class RoleAccessScreen extends StatefulWidget {
  final AppRole role;

  const RoleAccessScreen({super.key, required this.role});

  @override
  State<RoleAccessScreen> createState() => _RoleAccessScreenState();
}

class _RoleAccessScreenState extends State<RoleAccessScreen> {
  late List<AppUser> _accounts;

  @override
  void initState() {
    super.initState();
    _accounts = SessionService.instance.accountsForRole(widget.role);
  }

  Future<void> _reloadAccounts() async {
    setState(() {
      _accounts = SessionService.instance.accountsForRole(widget.role);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        title: Text(
          appRoleLabel(widget.role),
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Pilih akun untuk masuk atau buat akun baru pada role ini.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          if (_accounts.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Belum ada akun tersimpan untuk role ${appRoleLabel(widget.role)}.',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          for (final account in _accounts) ...[
            _SavedAccountCard(
              account: account,
              onTap: () => _loginWithAccount(context, account),
              onDelete: () => _deleteAccount(context, account),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RegistrationScreen(initialRole: widget.role),
                ),
              );
              await _reloadAccounts();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.industriPrimaryPurple,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Daftar Akun Baru',
              style: GoogleFonts.inter(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loginWithAccount(BuildContext context, AppUser account) async {
    final success = await SessionService.instance.activateAccount(account);
    if (!context.mounted) {
      return;
    }
    if (!success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Akun tidak ditemukan.')));
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => dashboardForRole(account.role)),
      (route) => false,
    );
  }

  Future<void> _deleteAccount(BuildContext context, AppUser account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Hapus Akun',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Akun ini akan dihapus dari perangkat. Lanjutkan?',
            style: GoogleFonts.inter(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }

    final deleted = await SessionService.instance.deleteAccount(account);
    if (!context.mounted) {
      return;
    }
    if (!deleted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Akun tidak ditemukan.')));
      return;
    }
    await _reloadAccounts();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Akun berhasil dihapus.')));
  }
}

class _SavedAccountCard extends StatelessWidget {
  final AppUser account;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SavedAccountCard({
    required this.account,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final title = account.fullName.isNotEmpty
        ? account.fullName
        : account.organizationName;
    final subtitle = account.organizationName.isNotEmpty
        ? account.organizationName
        : account.waNumber;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.person_outline, color: AppColors.textMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.isEmpty ? 'Akun' : title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle.isEmpty ? '-' : subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: Text(
              'Masuk',
              style: GoogleFonts.inter(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: 'Hapus akun',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
        ],
      ),
    );
  }
}
