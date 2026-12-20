import 'package:material_ui/material_ui.dart';

import '../utils/validators.dart';

/// Field tanggal lahir yang membuka DatePicker saat ditekan.
class BirthdateField extends StatelessWidget {
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  const BirthdateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime(now.year - 18),
      firstDate: DateTime(1940),
      lastDate: now,
      helpText: 'Pilih tanggal lahir',
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _pick(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Tanggal Lahir',
          prefixIcon: const Icon(Icons.cake_outlined),
          suffixIcon: const Icon(Icons.calendar_month),
          errorText: errorText,
        ),
        isEmpty: value == null,
        child: Text(
          value == null ? '' : Validators.readableDate(Validators.formatDate(value!)),
        ),
      ),
    );
  }
}
