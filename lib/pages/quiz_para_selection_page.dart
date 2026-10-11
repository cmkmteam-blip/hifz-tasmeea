import 'package:quran_memorization_helper/ui/theme/app_icons.dart';
import 'package:quran_memorization_helper/app/l10n.dart';
import 'package:flutter/material.dart';
import 'package:quran_memorization_helper/models/quiz.dart';
import 'package:quran_memorization_helper/models/routing.dart';
import 'package:quran_memorization_helper/widgets/title_app_bar.dart';

class QuizParaSelectionPage extends StatelessWidget {
  final ValueNotifier<List<int>> _selectedParas = ValueNotifier([]);
  final ValueNotifier<QuizMode> _quizMode = ValueNotifier(QuizMode.nextAyah);

  QuizParaSelectionPage({super.key});

  void _onDone(BuildContext context) {
    if (_selectedParas.value.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(
      context,
    ).pop(QuizCreationArgs(_selectedParas.value, _quizMode.value));
  }

  BottomAppBar bottomBar(BuildContext context) {
    return BottomAppBar(
      padding: EdgeInsets.zero,
      height: kToolbarHeight,
      child: AppBar(
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            tooltip: context.l10n.quizStart,
            icon: const Icon(AppIcons.check),
            onPressed: () => _onDone(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TitleOnlyAppBar(context.l10n.quizSelectTitle),
      bottomNavigationBar: bottomBar(context),
      body: Column(
        children: [
          // Para List
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _selectedParas,
              builder: (context, List<int> selection, _) {
                return ListView.separated(
                  separatorBuilder:
                      (BuildContext context, int index) =>
                          const Divider(indent: 8, endIndent: 8, height: 2),
                  itemCount: 30,
                  itemBuilder: (context, index) {
                    return CheckboxListTile(
                      title: Text(context.juzName(index + 1)),
                      value: selection.contains(index),
                      onChanged: (bool? v) {
                        if (v == null) return;
                        if (v) {
                          _selectedParas.value = [...selection, index];
                        } else {
                          selection.removeWhere((i) => i == index);
                          _selectedParas.value = [...selection];
                        }
                      },
                    );
                  },
                );
              },
            ),
          ),
          const Divider(thickness: 2),
          ListTile(
            title: Text(context.l10n.quizMode),
            trailing: ValueListenableBuilder(
              valueListenable: _quizMode,
              builder: (context, mode, _) {
                return DropdownButton(
                  items: [
                    for (final s in QuizMode.values)
                      DropdownMenuItem(
                        value: s,
                        child: Text(switch (s) {
                          QuizMode.nextAyah => context.l10n.quizModeNext,
                          QuizMode.endAyah => context.l10n.quizModeEnd,
                          _ => context.l10n.quizModeMix,
                        }),
                      ),
                  ],
                  value: mode,
                  onChanged: (QuizMode? s) {
                    if (s != null) {
                      _quizMode.value = s;
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
