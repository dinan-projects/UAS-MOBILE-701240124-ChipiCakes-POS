import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

Future<bool> showDeleteConfirmDialog(
  BuildContext context, {
  required String itemName,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.delete_outline_rounded, color: ChipiColors.coralDanger),
          SizedBox(width: 8),
          Text(
            'Hapus Data?',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ],
      ),
      content: Text(
        'Yakin ingin menghapus "$itemName"? Data yang dihapus tidak dapat dikembalikan.',
        style: const TextStyle(fontSize: 14, color: ChipiColors.mutedText),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: ChipiColors.coralDanger,
            minimumSize: const Size(90, 40),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<bool> showLogoutConfirmDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.logout_rounded, color: ChipiColors.pinkPrimary),
          SizedBox(width: 8),
          Text(
            'Konfirmasi Logout',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ],
      ),
      content: const Text(
        'Yakin ingin keluar dari akun kasir ChipiCakes-POS?',
        style: TextStyle(fontSize: 14, color: ChipiColors.mutedText),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Logout'),
        ),
      ],
    ),
  );
  return result ?? false;
}
