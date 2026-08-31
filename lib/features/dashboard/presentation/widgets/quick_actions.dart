/// Quick actions widget for the dashboard.
import 'package:flutter/material.dart';

/// A row of quick action buttons: Sale, Purchase, Payment, Party.
class QuickActionsWidget extends StatelessWidget {
  final VoidCallback onSale;
  final VoidCallback onPurchase;
  final VoidCallback onPayment;
  final VoidCallback onParty;

  const QuickActionsWidget({
    super.key,
    required this.onSale,
    required this.onPurchase,
    required this.onPayment,
    required this.onParty,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _ActionButton(
              icon: Icons.arrow_upward_rounded,
              label: 'Sale',
              color: Colors.green.shade600,
              onTap: onSale,
            ),
            _ActionButton(
              icon: Icons.arrow_downward_rounded,
              label: 'Purchase',
              color: Colors.red.shade600,
              onTap: onPurchase,
            ),
            _ActionButton(
              icon: Icons.payments_rounded,
              label: 'Payment',
              color: Colors.blue.shade600,
              onTap: onPayment,
            ),
            _ActionButton(
              icon: Icons.person_add_rounded,
              label: 'Party',
              color: Colors.orange.shade700,
              onTap: onParty,
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 0.15),
                    color.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: color.withValues(alpha: 0.2),
                ),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
