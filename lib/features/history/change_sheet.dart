import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../entry/entry_fields.dart';

typedef BulkChange = ({String? categoryId, String? personId, String? walletId});

/// Asks what to change in many entries at once. Null if nothing was chosen.
Future<BulkChange?> askForBulkChange(
  BuildContext context, {
  required CategoryType type,
}) => showModalBottomSheet<BulkChange>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _ChangeSheet(type),
);

class _ChangeSheet extends ConsumerStatefulWidget {
  const _ChangeSheet(this.type);

  final CategoryType type;

  @override
  ConsumerState<_ChangeSheet> createState() => _ChangeSheetState();
}

class _ChangeSheetState extends ConsumerState<_ChangeSheet> {
  late CategoryType _type = widget.type;
  String? _categoryId;
  String? _personId;
  String? _walletId;

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const SizedBox.shrink();
    final texts = context.texts;
    final isEmpty =
        _categoryId == null && _personId == null && _walletId == null;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 18,
                  children: [
                    Text(
                      texts.changeSelectedHelp,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.look.muted),
                    ),
                    Center(
                      child: Choices<CategoryType>(
                        items: CategoryType.values,
                        labelOf: (type) => type == CategoryType.expense
                            ? texts.expense
                            : texts.income,
                        selected: _type,
                        onSelected: (type) => setState(() {
                          _type = type;
                          _categoryId = null;
                        }),
                      ),
                    ),
                    CategoryField(
                      ledger: ledger,
                      type: _type,
                      chosenId: _categoryId,
                      onChanged: (id) => setState(() => _categoryId = id),
                    ),
                    PersonField(
                      ledger: ledger,
                      label: texts.person,
                      chosenId: _personId,
                      onChanged: (id) => setState(() => _personId = id),
                    ),
                    WalletField(
                      ledger: ledger,
                      label: texts.wallet,
                      chosenId: _walletId,
                      onChanged: (id) => setState(
                        () => _walletId = id == _walletId ? null : id,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: isEmpty
                      ? null
                      : () => Navigator.pop(context, (
                          categoryId: _categoryId,
                          personId: _personId,
                          walletId: _walletId,
                        )),
                  child: Text(texts.apply),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
