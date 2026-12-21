import 'package:flutter/material.dart';

class IaProgressDialog extends StatelessWidget {
  final double progress; // 0.0 a 1.0
  final int currentStep; // 0, 1 o 2
  final String statusText;

  const IaProgressDialog({
    super.key,
    required this.progress,
    required this.currentStep,
    required this.statusText,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF97316), Color(0xFFF59E0B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Embelleciendo logo con IA',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1D1D1F),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            statusText,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6E6E73),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFF97316),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Barra de progreso animada
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 10,
                    color: const Color(0xFFF5F5F7),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: value.clamp(0.0, 1.0),
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFFF97316), Color(0xFFF59E0B)],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Lista de pasos
                _StepRow(
                  label: '1. Rediseñando logo en alta calidad con Gemini',
                  isDone: currentStep > 0,
                  isActive: currentStep == 0,
                ),
                const SizedBox(height: 10),
                _StepRow(
                  label: '2. Vectorizando, paleta de colores y 4 variantes',
                  isDone: currentStep > 1,
                  isActive: currentStep == 1,
                ),
                const SizedBox(height: 10),
                _StepRow(
                  label: '3. Guardando archivos en el servidor',
                  isDone: currentStep > 2,
                  isActive: currentStep == 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String label;
  final bool isDone;
  final bool isActive;

  const _StepRow({
    required this.label,
    required this.isDone,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final Color iconColor = isDone
        ? const Color(0xFF16A34A)
        : (isActive ? const Color(0xFFF97316) : const Color(0xFFD1D5DB));

    return Row(
      children: [
        if (isDone)
          const Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFF16A34A))
        else if (isActive)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFFF97316),
            ),
          )
        else
          Icon(Icons.radio_button_unchecked_rounded, size: 18, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isActive || isDone ? FontWeight.w600 : FontWeight.w400,
              color: isActive || isDone
                  ? const Color(0xFF1D1D1F)
                  : const Color(0xFF86868B),
            ),
          ),
        ),
      ],
    );
  }
}