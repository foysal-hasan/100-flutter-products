import 'package:kidscount/core/core.dart';

/// Large rounded button for small fingers.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      minimumSize: const Size(64, 64),
      padding: const EdgeInsets.symmetric(horizontal: 24),
    ),
    onPressed: onTap,
    icon: Icon(icon, size: 28),
    label: Text(
      label,
      style: context.text.titleLarge?.copyWith(color: Colors.white),
    ),
  );
}
