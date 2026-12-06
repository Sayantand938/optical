import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/shop_details.dart';
import 'settings_controller.dart';

/// The shop's name, description and contact details. The owner edits them;
/// everyone else sees them read-only.
class ShopDetailsSection extends ConsumerStatefulWidget {
  const ShopDetailsSection({super.key});

  @override
  ConsumerState<ShopDetailsSection> createState() => _ShopDetailsSectionState();
}

class _ShopDetailsSectionState extends ConsumerState<ShopDetailsSection>
    with BusyRunner {
  late final _name = TextEditingController();
  late final _description = TextEditingController();
  late final _phone = TextEditingController();
  late final _email = TextEditingController();
  late final _address = TextEditingController();
  late final _gstin = TextEditingController();

  String? _phoneError;
  String? _emailError;
  String? _gstinError;

  List<TextEditingController> get _all => [
    _name,
    _description,
    _phone,
    _email,
    _address,
    _gstin,
  ];

  @override
  void initState() {
    super.initState();
    _fill(ref.read(shopDetailsProvider));
    for (final c in _all) {
      c.addListener(_changed);
    }
  }

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(ShopDetails d) {
    _name.text = d.name;
    _description.text = d.description;
    _phone.text = d.phone;
    _email.text = d.email;
    _address.text = d.address;
    _gstin.text = d.gstin;
  }

  ShopDetails get _typed => ShopDetails(
    name: _name.text,
    description: _description.text,
    phone: _phone.text,
    email: _email.text,
    address: _address.text,
    gstin: _gstin.text,
  ).tidy();

  /// Rebuilds so the preview and the Save button follow what is typed.
  void _changed() => setState(() {});

  /// Checks the fields that have a format; false if any is wrong.
  bool _validate() {
    setState(() {
      _phoneError = phoneOptional(_phone.text);
      _emailError = emailOptional(_email.text);
      _gstinError = gstinOptional(_gstin.text);
    });
    return _phoneError == null && _emailError == null && _gstinError == null;
  }

  Future<void> _save() async {
    if (!_validate()) return;
    final role = ref.read(currentRoleProvider);
    final saved = await runBusy(
      () => ref.read(shopDetailsProvider.notifier).save(_typed, role),
    );
    if (!saved || !mounted) return;
    _fill(ref.read(shopDetailsProvider)); // shows the tidied text
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Shop details saved')));
  }

  @override
  Widget build(BuildContext context) {
    final editable = ref.watch(permissionsProvider).canEditShopDetails;
    final saved = ref.watch(shopDetailsProvider);
    final theme = Theme.of(context);
    final typed = _typed;
    final changed = typed != saved;

    final phone = FieldTile(
      icon: Icons.call_outlined,
      label: 'Phone',
      controller: _phone,
      readOnly: !editable,
      keyboardType: TextInputType.phone,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(FormatConfig.phoneDigits),
      ],
      errorText: _phoneError,
      onChanged: () => setState(() => _phoneError = null),
    );
    final email = FieldTile(
      icon: Icons.mail_outline_rounded,
      label: 'Email',
      controller: _email,
      readOnly: !editable,
      keyboardType: TextInputType.emailAddress,
      errorText: _emailError,
      onChanged: () => setState(() => _emailError = null),
    );

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        FieldTile(
          icon: Icons.storefront_outlined,
          label: 'Shop name',
          hint: AppConfig.name,
          controller: _name,
          readOnly: !editable,
          textCapitalization: TextCapitalization.words,
        ),
        FieldTile(
          icon: Icons.notes_rounded,
          label: 'Description',
          hint: 'A line or two about the shop',
          controller: _description,
          readOnly: !editable,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 4,
        ),
        LayoutBuilder(
          builder: (context, box) => box.maxWidth >= Breakpoints.twoFields
              // Side by side when there is room, stacked on a phone.
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(child: phone),
                    Expanded(child: email),
                  ],
                )
              : Column(spacing: 12, children: [phone, email]),
        ),
        FieldTile(
          icon: Icons.place_outlined,
          label: 'Address',
          controller: _address,
          readOnly: !editable,
          textCapitalization: TextCapitalization.words,
          maxLines: 4,
        ),
        FieldTile(
          icon: Icons.receipt_long_outlined,
          label: 'GSTIN (optional)',
          controller: _gstin,
          readOnly: !editable,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9A-Za-z]')),
            LengthLimitingTextInputFormatter(15),
          ],
          errorText: _gstinError,
          onChanged: () => setState(() => _gstinError = null),
        ),
        if (editable)
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: changed && !busy ? _save : null,
              icon: const Icon(Icons.check_rounded),
              label: Text(busy ? 'Saving…' : 'Save details'),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              'Only the owner can change these.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );

    final preview = _ShopPreview(details: typed);
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= Breakpoints.sideBySide
          // Preview beside the form when there is room, above it on a phone.
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                Expanded(flex: 4, child: preview),
                Expanded(flex: 6, child: form),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [preview, form],
            ),
    );
  }
}

/// The shop as it will read, on the hero gradient: updates as you type.
class _ShopPreview extends StatelessWidget {
  const _ShopPreview({required this.details});
  final ShopDetails details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final oc = context.oc;
    final muted = oc.onHero.withValues(alpha: 0.72);

    Widget line(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Icon(icon, size: 15, color: oc.glint),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: oc.onHero),
          ),
        ),
      ],
    );

    final lines = [
      if (details.phone.isNotEmpty) line(Icons.call_outlined, details.phone),
      if (details.email.isNotEmpty)
        line(Icons.mail_outline_rounded, details.email),
      if (details.gstin.isNotEmpty)
        line(Icons.receipt_long_outlined, 'GSTIN ${details.gstin}'),
    ];

    return HeroPanel(
      padding: const EdgeInsets.all(22),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            LensMark(width: 52, color: oc.onHero),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  details.displayName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: oc.onHero,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  details.description.isEmpty
                      ? 'Add a description and contact details below.'
                      : details.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              ],
            ),
            if (details.address.isNotEmpty)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Icon(Icons.place_outlined, size: 15, color: oc.glint),
                  Expanded(
                    child: Text(
                      details.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: oc.onHero,
                      ),
                    ),
                  ),
                ],
              ),
            if (lines.isNotEmpty)
              Wrap(spacing: 18, runSpacing: 8, children: lines),
          ],
        ),
      ),
    );
  }
}
