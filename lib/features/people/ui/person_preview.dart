import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import 'person_fields.dart';

/// The identity tile beside a wide form: updates as the form is filled in.
class PersonPreview extends StatelessWidget {
  const PersonPreview({
    super.key,
    required this.controller,
    required this.noun,
    required this.detail,
  });
  final PersonFormController controller;
  final String noun;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final oc = context.oc;
    Widget pill(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: oc.onHero.withValues(alpha: 0.16),
        shape: const StadiumBorder(),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(color: oc.onHero),
      ),
    );
    Widget line(IconData icon, String label, String value) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Icon(icon, size: 20, color: oc.glint),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: oc.onHero.withValues(alpha: 0.7),
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: oc.onHero,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return HeroPanel(
      padding: const EdgeInsets.all(24),
      child: ListenableBuilder(
        listenable: controller.changes,
        builder: (context, _) {
          final typed = controller.name.text.trim();
          final title = typed.isEmpty
              ? 'New $noun'
              : '${controller.salutation?.label ?? ''} $typed'.trim();
          final phone = controller.phone1.text.trim();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 18,
            children: [
              InitialAvatar(typed, radius: 40),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: typed.isEmpty
                          ? oc.onHero.withValues(alpha: 0.7)
                          : oc.onHero,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      pill('${noun[0].toUpperCase()}${noun.substring(1)}'),
                      if (detail != null) pill(detail!),
                    ],
                  ),
                ],
              ),
              Divider(height: 1, color: oc.onHero.withValues(alpha: 0.2)),
              line(Icons.phone_outlined, 'Phone', phone.isEmpty ? '-' : phone),
              line(
                Icons.person_outline_rounded,
                'Gender',
                controller.gender?.label ?? 'Not set',
              ),
            ],
          );
        },
      ),
    );
  }
}
