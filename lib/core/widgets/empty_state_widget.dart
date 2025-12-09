import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class EmptyStateWidget extends StatelessWidget {
  final String message;
  final String? assetPath;
  final Widget? action;
  
  const EmptyStateWidget({
    super.key,
    required this.message,
    this.assetPath,
    this.action,
  });
  
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (assetPath != null)
              SizedBox(
                width: 200,
                height: 200,
                child: Lottie.asset(
                  assetPath!,
                  fit: BoxFit.contain,
                  repeat: true,
                  animate: true,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.inbox_outlined,
                      size: 100,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                    );
                  },
                ),
              )
            else
              Icon(
                Icons.inbox_outlined,
                size: 100,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
              ),
            const SizedBox(height: 24),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

