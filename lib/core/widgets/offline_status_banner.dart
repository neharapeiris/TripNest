import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class OfflineStatusBanner extends StatelessWidget {
  final bool isOffline;
  final VoidCallback? onSync;

  const OfflineStatusBanner({super.key, this.isOffline = false, this.onSync});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: isOffline ? Colors.amber.shade800 : AppColors.primary,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isOffline ? Icons.cloud_off : Icons.cloud_done,
            color: Colors.white,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            isOffline
                ? 'Offline Mode (Local Cache Active)'
                : 'Online (Cloud Synchronized)',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (onSync != null) ...[
            const SizedBox(width: 12),
            TextButton(
              onPressed: onSync,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                padding: EdgeInsets.zero,
                minimumSize: const Size(50, 20),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Sync Now',
                style: TextStyle(
                  fontSize: 11,
                  decoration: TextDecoration.underline,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
