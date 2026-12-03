import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_state.dart';
import '../../data/word_dictionary.dart';
import '../../shared/utils/manual_password.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/low_entropy_warning.dart';

class ManualWordPasswordScreen extends StatefulWidget {
  const ManualWordPasswordScreen({super.key});

  @override
  State<ManualWordPasswordScreen> createState() =>
      _ManualWordPasswordScreenState();
}

class _ManualWordPasswordScreenState extends State<ManualWordPasswordScreen> {
  final TextEditingController _controller = TextEditingController();
  String _text = '';
  ManualPasswordEstimator? _estimator;
  String _estimatorKey = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ManualPasswordEstimator _estimatorFor(List<WordDictionary> dictionaries) {
    final key = dictionaries.map((dictionary) => dictionary.code).join(',');
    if (_estimator == null || _estimatorKey != key) {
      _estimator = ManualPasswordEstimator(dictionaries);
      _estimatorKey = key;
    }
    return _estimator!;
  }

  Future<void> _openSearch() async {
    final dictionaries = AppStateScope.of(context).enabledDictionaries;
    final choice = await showSearch<ManualWordSearchResult?>(
      context: context,
      delegate: _WordSearchDelegate(dictionaries),
    );
    if (!mounted || choice == null) return;
    _insertWord(choice.word);
  }

  void _insertWord(String word) {
    final value = _controller.value;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : value.text.length;
    final newText = value.text.replaceRange(start, end, word);
    final offset = start + word.length;
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: offset),
    );
    setState(() => _text = newText);
    HapticFeedback.selectionClick();
  }

  void _clear() {
    _controller.clear();
    setState(() => _text = '');
  }

  Future<void> _copy() async {
    if (_text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _text));
    HapticFeedback.lightImpact();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('copied'.tr())));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final theme = Theme.of(context);
    final dictionaries = app.enabledDictionaries;
    final entropy = _estimatorFor(dictionaries).estimate(_text).entropyBits;

    return Scaffold(
      appBar: AppBar(title: Text('manual_builder_title'.tr())),
      body: dictionaries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'manual_builder_no_dictionaries'.tr(),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                AppCard(
                  child: TextField(
                    controller: _controller,
                    onChanged: (value) => setState(() => _text = value),
                    minLines: 2,
                    maxLines: 5,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.none,
                    decoration: InputDecoration(
                      labelText: 'manual_builder_input_label'.tr(),
                      hintText: 'manual_builder_input_hint'.tr(),
                      alignLabelWithHint: true,
                      suffixIcon: _text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'manual_builder_clear'.tr(),
                              onPressed: _clear,
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _openSearch,
                    icon: const Icon(Icons.search, size: 18),
                    label: Text('manual_builder_insert_word'.tr()),
                  ),
                ),
                const SizedBox(height: 4),
                PasswordPanel(
                  password: _text,
                  entropyBits: entropy,
                  onCopy: _copy,
                  placeholder: 'manual_builder_placeholder'.tr(),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => SizeTransition(
                    sizeFactor: animation,
                    alignment: Alignment.topCenter,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: _text.isNotEmpty && entropy < 60
                      ? Padding(
                          key: const ValueKey('manual-low-entropy'),
                          padding: const EdgeInsets.only(top: 8),
                          child: LowEntropyWarning(
                            message: 'low_entropy_warning'.tr(),
                          ),
                        )
                      : const SizedBox(key: ValueKey('manual-no-low-entropy')),
                ),
                if (_text.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'manual_builder_entropy_note'.tr(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

class _WordSearchDelegate extends SearchDelegate<ManualWordSearchResult?> {
  _WordSearchDelegate(this.dictionaries);

  static const _maxResults = 50;

  final List<WordDictionary> dictionaries;

  @override
  String get searchFieldLabel => 'manual_builder_search_hint'.tr();

  @override
  List<Widget>? buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(
        tooltip: 'manual_builder_clear_search'.tr(),
        onPressed: () {
          query = '';
          showSuggestions(context);
        },
        icon: const Icon(Icons.close),
      ),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: () => close(context, null),
    icon: const Icon(Icons.arrow_back),
  );

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final results = searchManualWords(
      dictionaries: dictionaries,
      query: query,
      limit: _maxResults,
    );
    if (query.trim().isEmpty) {
      return _hint('manual_builder_search_empty'.tr());
    }
    if (results.isEmpty) {
      return _hint('manual_builder_no_results'.tr());
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: results.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final result = results[index];
        return ListTile(
          leading: CircleAvatar(
            child: Text(
              result.dictionary.code.toUpperCase(),
              style: const TextStyle(fontSize: 10),
            ),
          ),
          title: Text(result.word),
          subtitle: Text(result.dictionary.nameKey.tr()),
          onTap: () => close(context, result),
        );
      },
    );
  }

  Widget _hint(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}
