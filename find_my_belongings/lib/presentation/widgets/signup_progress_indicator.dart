import 'package:flutter/material.dart';

class SignupProgressIndicator extends StatelessWidget {
  final int currentStep;
  final List<String> stepTitles;

  const SignupProgressIndicator({
    super.key,
    required this.currentStep,
    required this.stepTitles,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Step Indicators Row
        Row(
          children: List.generate(stepTitles.length, (index) {
            final isActive = index <= currentStep;
            final isCompleted = index < currentStep;

            return Expanded(
              child: Column(
                children: [
                  // Step Circle
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Theme.of(context).colorScheme.primary
                          : isActive
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surfaceVariant,
                      shape: BoxShape.circle,
                      border: isActive && !isCompleted
                          ? Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 2,
                            )
                          : null,
                    ),
                    child: Center(
                      child: isCompleted
                          ? Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: Theme.of(context).colorScheme.onPrimary,
                            )
                          : Text(
                              '${index + 1}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: isActive
                                        ? Theme.of(context)
                                            .colorScheme
                                            .onPrimary
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                    ),
                  ),

                  // Connecting line (except after last)
                  if (index < stepTitles.length - 1)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      height: 2,
                      color: isActive
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                              .colorScheme
                              .outline
                              .withOpacity(0.3),
                    ),
                ],
              ),
            );
          }),
        ),

        const SizedBox(height: 16),

        // Step Titles Row
        Row(
          children: List.generate(stepTitles.length, (index) {
            final isActive = index == currentStep;

            return Expanded(
              child: Text(
                stepTitles[index],
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isActive
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                      fontWeight:
                          isActive ? FontWeight.w600 : FontWeight.normal,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }),
        ),
      ],
    );
  }
}
