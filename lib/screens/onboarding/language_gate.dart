import 'package:flutter/material.dart';

import '../../app/languages.dart';
import '../../models/settings.dart';
import '../../ui/components/components.dart';

/// The very first screen: the student picks the app language. No language is
/// preselected, so nothing is assumed for them.
class LanguageGate extends StatefulWidget {
  const LanguageGate({super.key});

  @override
  State<LanguageGate> createState() => _LanguageGateState();
}

class _LanguageGateState extends State<LanguageGate> {
  String? _picked;

  void _continue() {
    final code = _picked;
    if (code == null) return;
    Settings.instance.language = code;
    Settings.instance.languageChosen = true;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Padding(
          padding: AppSpace.screen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Gap(AppSpace.s32),
              Text(
                'اختر لغتك · Choose your language',
                style: t.title,
                textAlign: TextAlign.center,
              ),
              const Gap(AppSpace.s8),
              Text(
                'Pilih bahasa · زبان منتخب کریں · Dilinizi seçin · Zaɓi harshenka',
                style: t.caption.copyWith(color: c.inkMuted),
                textAlign: TextAlign.center,
              ),
              const Gap(AppSpace.s24),
              Expanded(
                child: ListView(
                  children: [
                    for (final lang in appLanguageList)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.s8),
                        child: _LanguageTile(
                          name: lang.nativeName,
                          selected: _picked == lang.code,
                          onTap: () => setState(() => _picked = lang.code),
                        ),
                      ),
                  ],
                ),
              ),
              PrimaryButton(
                label: 'متابعة · Continue',
                onPressed: _picked == null ? null : _continue,
              ),
              const Gap(AppSpace.s16),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: AppRadius.cardAll,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s16,
            vertical: AppSpace.s16,
          ),
          decoration: BoxDecoration(
            color: selected ? c.surfaceAlt : c.surface,
            borderRadius: AppRadius.cardAll,
            border: Border.all(
              color: selected ? c.primary : c.hairline,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(child: Text(name, style: t.bodyStrong)),
              if (selected) AppIcon(AppIcons.check, color: c.primary, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
