import 'package:flutter/material.dart';

class Dialpad extends StatelessWidget {
  final Function(String) onDigitTapped;
  final VoidCallback onLongPressZero;

  const Dialpad({
    super.key, 
    required this.onDigitTapped,
    required this.onLongPressZero,
  });

  @override
  Widget build(BuildContext context) {
    final digits = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '*', '0', '#'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.1,
        ),
        itemCount: 12,
        itemBuilder: (context, index) {
          final digit = digits[index];
          return _buildDigitButton(context, digit);
        },
      ),
    );
  }

  Widget _buildDigitButton(BuildContext context, String digit) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => onDigitTapped(digit),
      onLongPress: digit == '0' ? onLongPressZero : null,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.6),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200,
          ),
          boxShadow: [
             if (!isDark) BoxShadow(
               color: Colors.black.withOpacity(0.02),
               blurRadius: 4,
             )
          ],
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              digit,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w300,
                color: isDark ? Colors.white : const Color(0xFF0E1B15),
              ),
            ),
            if (digit == '0')
              Text(
                '+(hold)',
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.white54 : Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
