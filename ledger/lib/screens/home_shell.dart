import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/ledger_store.dart';
import '../services/formatters.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'budget_screen.dart';
import 'charts_screen.dart';
import 'expenses_screen.dart';
import 'import_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    LedgerStore.instance.addListener(_onChange);
  }

  @override
  void dispose() {
    LedgerStore.instance.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Home', 'Expenses', 'Charts', 'Budget', 'Import', 'More'];
    final pages = [
      const _HomeTab(),
      const ExpensesScreen(),
      const ChartsScreen(),
      const BudgetScreen(),
      const ImportScreen(),
      const SettingsScreen(),
    ];

    return Atmosphere(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          titleSpacing: 16,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandMark(size: 17),
              const SizedBox(height: 4),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: Text(
                  titles[index],
                  key: ValueKey(titles[index]),
                  style: GoogleFonts.fraunces(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                    color: LedgerColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        body: IndexedStack(index: index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Spend',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Charts',
            ),
            NavigationDestination(
              icon: Icon(Icons.savings_outlined),
              selectedIcon: Icon(Icons.savings_rounded),
              label: 'Budget',
            ),
            NavigationDestination(
              icon: Icon(Icons.file_upload_outlined),
              selectedIcon: Icon(Icons.file_upload_rounded),
              label: 'Import',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune_rounded),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final store = LedgerStore.instance;
    final remaining = store.remaining;
    final over = remaining < 0;
    final recent = store.expenses
        .where((e) => isSameMonth(e.date, DateTime.now()))
        .take(8)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        FadeSlideIn(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: LedgerColors.brass.withValues(alpha: 0.28),
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  LedgerColors.brass.withValues(alpha: 0.18),
                  LedgerColors.elevated,
                  LedgerColors.mint.withValues(alpha: 0.08),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: LedgerColors.brass.withValues(alpha: 0.08),
                  blurRadius: 40,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Left to save',
                  style: GoogleFonts.manrope(
                    color: LedgerColors.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatInr(remaining.abs()),
                  style: GoogleFonts.fraunces(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.2,
                    color: over ? LedgerColors.danger : LedgerColors.ink,
                  ),
                ),
                Text(
                  over ? 'Over income this month' : 'after fixed + variable',
                  style: GoogleFonts.manrope(
                    color: LedgerColors.muted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                ProgressTrack(
                  value: store.spentRatio,
                  over: store.spentRatio > 1,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _Meta('In', formatInr(store.income))),
                    Expanded(
                      child: _Meta('Fixed', formatInr(store.fixedTotal)),
                    ),
                    Expanded(
                      child: _Meta('Variable', formatInr(store.monthVariable)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeSlideIn(
          delay: const Duration(milliseconds: 80),
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel(
                  'This month',
                  subtitle: 'Recent variable spends on device',
                ),
                const SizedBox(height: 12),
                if (recent.isEmpty)
                  Text(
                    'No spends logged this month yet.',
                    style: GoogleFonts.manrope(color: LedgerColors.muted),
                  )
                else
                  ...recent.asMap().entries.map(
                    (entry) {
                      final e = entry.value;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: entry.key % 2 == 0
                                    ? LedgerColors.brass
                                    : LedgerColors.mint,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.note,
                                    style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    '${formatDateIn(e.date)} · ${e.category.label}',
                                    style: GoogleFonts.manrope(
                                      color: LedgerColors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatInr(e.amount),
                              style: GoogleFonts.manrope(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeSlideIn(
          delay: const Duration(milliseconds: 140),
          child: Panel(
            glow: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel(
                  'Trends',
                  subtitle: 'Day / week / month live in Charts',
                ),
                const SizedBox(height: 10),
                Text(
                  'Open Charts for polished spend bars with range switching.',
                  style: GoogleFonts.manrope(
                    color: LedgerColors.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            color: LedgerColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
