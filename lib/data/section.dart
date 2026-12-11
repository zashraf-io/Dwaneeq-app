import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'history_filter.dart';

/// The parts of the app, in the order of its menu.
enum Section { home, add, history, plan, stats, settings, calculator }

final sectionProvider = NotifierProvider<SectionState, Section>(
  SectionState.new,
);

class SectionState extends Notifier<Section> {
  @override
  Section build() => Section.home;

  void open(Section section) => state = section;

  void openHistory(HistoryFilter filter) {
    ref.read(historyFilterProvider.notifier).show(filter);
    state = Section.history;
  }
}
