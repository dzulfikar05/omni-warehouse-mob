import 'package:flutter/material.dart' hide Text;
import '../../core/localization/app_text.dart';

class SearchableDropdownFormField<T> extends FormField<T> {
  SearchableDropdownFormField({
    super.key,
    required super.initialValue,
    required List<T> options,
    required String Function(T value) labelBuilder,
    String Function(T value)? selectedLabelBuilder,
    required InputDecoration decoration,
    required ValueChanged<T?>? onChanged,
    super.validator,
  }) : super(
         builder: (state) => _SearchableDropdownInput<T>(
           state: state,
           options: options,
           labelBuilder: labelBuilder,
           selectedLabelBuilder: selectedLabelBuilder ?? labelBuilder,
           decoration: decoration,
           onChanged: onChanged,
         ),
       );
}

class _SearchableDropdownInput<T> extends StatelessWidget {
  const _SearchableDropdownInput({
    required this.state,
    required this.options,
    required this.labelBuilder,
    required this.selectedLabelBuilder,
    required this.decoration,
    required this.onChanged,
  });

  final FormFieldState<T> state;
  final List<T> options;
  final String Function(T value) labelBuilder;
  final String Function(T value) selectedLabelBuilder;
  final InputDecoration decoration;
  final ValueChanged<T?>? onChanged;

  Future<void> _showOptions(BuildContext context) async {
    if (onChanged == null) return;
    final selected = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _SearchableDropdownSheet<T>(
        title: decoration.labelText ?? decoration.hintText ?? 'Pilih data',
        options: options,
        labelBuilder: labelBuilder,
        selectedValue: state.value,
      ),
    );
    if (selected == null) return;
    state.didChange(selected);
    onChanged!(selected);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final selectedValue = state.value;
    return InkWell(
      onTap: enabled ? () => _showOptions(context) : null,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: decoration.copyWith(
          enabled: enabled,
          errorText: state.errorText,
        ),
        isEmpty: selectedValue == null,
        child: Row(
          children: [
            Expanded(
              child: Text(
                selectedValue == null
                    ? decoration.hintText ?? ''
                    : selectedLabelBuilder(selectedValue),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selectedValue == null
                      ? Theme.of(context).hintColor
                      : null,
                ),
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}

class _SearchableDropdownSheet<T> extends StatefulWidget {
  const _SearchableDropdownSheet({
    required this.title,
    required this.options,
    required this.labelBuilder,
    required this.selectedValue,
  });

  final String title;
  final List<T> options;
  final String Function(T value) labelBuilder;
  final T? selectedValue;

  @override
  State<_SearchableDropdownSheet<T>> createState() =>
      _SearchableDropdownSheetState<T>();
}

class _SearchableDropdownSheetState<T>
    extends State<_SearchableDropdownSheet<T>> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredOptions = widget.options.where((option) {
      return widget
          .labelBuilder(option)
          .toLowerCase()
          .contains(_query.toLowerCase());
    }).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          top: 16,
          right: 16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: translateAppText(
                    'Cari...',
                    AppLanguageScope.maybeOf(context)?.languageCode ?? 'id',
                  ),
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (value) => setState(() => _query = value.trim()),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filteredOptions.isEmpty
                    ? const Center(child: Text('Tidak ada hasil'))
                    : ListView.builder(
                        itemCount: filteredOptions.length,
                        itemBuilder: (context, index) {
                          final option = filteredOptions[index];
                          final label = widget.labelBuilder(option);
                          final selected = option == widget.selectedValue;
                          return ListTile(
                            title: Text(label, maxLines: 2),
                            selected: selected,
                            trailing: selected
                                ? const Icon(Icons.check_rounded)
                                : null,
                            onTap: () => Navigator.pop(context, option),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
