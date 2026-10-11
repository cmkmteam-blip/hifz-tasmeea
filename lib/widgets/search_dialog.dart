import 'package:quran_memorization_helper/app/l10n.dart';
import 'package:flutter/material.dart';

class SearchDialogResult {
  final String term;
  final bool wholeWord;

  SearchDialogResult({required this.term, required this.wholeWord});
}

class SearchDialog extends StatefulWidget {
  const SearchDialog({super.key});

  @override
  State<SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<SearchDialog> {
  String _searchInput = '';
  bool _matchWholeWord = false;

  void _submit(String value) {
    Navigator.pop(
      context,
      SearchDialogResult(term: value, wholeWord: _matchWholeWord),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.searchTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            autofocus: true,
            decoration: InputDecoration(hintText: context.l10n.searchHint),
            onChanged: (value) => _searchInput = value,
            onSubmitted: _submit,
          ),
          const SizedBox(height: 8),
          ListTileTheme(
            child: CheckboxListTile(
              title: Text(context.l10n.searchWholeWord),
              value: _matchWholeWord,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (bool? value) {
                setState(() {
                  _matchWholeWord = value ?? false;
                });
              },
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: () => _submit(_searchInput),
          child: Text(context.l10n.searchAction),
        ),
      ],
    );
  }
}
