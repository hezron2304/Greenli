import 'package:flutter/material.dart';

class GreenliLogo extends StatelessWidget {
  final double size;

  const GreenliLogo({
    super.key,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.asset(
          'assets/images/logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // Placeholder fallback incase image is missing during setup
            return Icon(
              Icons.image_not_supported,
              size: size * 0.4,
              color: Colors.grey,
            );
          },
        ),
      ),
    );
  }
}
