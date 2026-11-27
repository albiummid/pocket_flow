import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/features/plan/domain/plan_item.dart';

/// Holds planned bills, lists, and goals shown on Plan and Today's upcoming/
/// overdue bars until full drift persistence is wired for planned payments.
class PlanItemsNotifier extends Notifier<List<PlanItem>> {
  @override
  List<PlanItem> build() => const [
    PlanItem(
      id: 'plan_recharge',
      title: 'Mobile recharge',
      tagKind: PlanTagKind.overdue,
      tone: PlanTone.blue,
      tagTone: PlanTone.red,
      metaText: 'since 20 Nov',
      metaKind: PlanMetaKind.alarm,
      amountMinor: 65000,
      iconKind: PlanIconKind.phone,
      overdue: true,
      upcomingWhen: 'Since 20 Nov, 5 days late',
    ),
    PlanItem(
      id: 'plan_desco',
      title: 'DESCO electricity',
      tagKind: PlanTagKind.bill,
      tone: PlanTone.violet,
      metaText: '8:00 PM',
      metaKind: PlanMetaKind.alarm,
      amountMinor: 215000,
      iconKind: PlanIconKind.bolt,
      upcomingWhen: 'Today, 8 PM',
    ),
    PlanItem(
      id: 'plan_internet',
      title: 'Internet',
      tagKind: PlanTagKind.bill,
      tone: PlanTone.blue,
      metaText: 'Fri 27 Nov',
      metaKind: PlanMetaKind.repeat,
      amountMinor: 100000,
      iconKind: PlanIconKind.bolt,
      upcomingWhen: 'Fri 27 Nov, records itself',
      dayOffset: 2,
    ),
    PlanItem(
      id: 'plan_bazar',
      title: 'Monthly bazar',
      countLabel: '4/8',
      tagKind: PlanTagKind.list,
      tone: PlanTone.green,
      metaText: 'Shared',
      metaKind: PlanMetaKind.repeat,
      amountMinor: 152600,
      iconKind: PlanIconKind.cart,
    ),
    PlanItem(
      id: 'plan_eid',
      title: 'Eid fund',
      tagKind: PlanTagKind.goal,
      tone: PlanTone.gold,
      metaText: 'Weekly',
      metaKind: PlanMetaKind.repeat,
      amountMinor: 200000,
      iconKind: PlanIconKind.jar,
    ),
    PlanItem(
      id: 'plan_titas',
      title: 'Titas gas',
      tagKind: PlanTagKind.bill,
      tone: PlanTone.orange,
      metaText: 'Monthly',
      metaKind: PlanMetaKind.repeat,
      amountMinor: 108000,
      iconKind: PlanIconKind.flame,
      done: true,
    ),
  ];

  void toggleDone(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(done: !item.done) else item,
    ];
  }

  void markPaid(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(done: true) else item,
    ];
  }
}

final planItemsProvider = NotifierProvider<PlanItemsNotifier, List<PlanItem>>(
  PlanItemsNotifier.new,
);
