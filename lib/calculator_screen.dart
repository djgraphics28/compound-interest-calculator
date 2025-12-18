import 'dart:math';
import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final TextEditingController investedController = TextEditingController(
    text: '1000',
  );
  final TextEditingController firstRewardController = TextEditingController(
    text: '0',
  );
  final TextEditingController signalsPerDayController = TextEditingController(
    text: '2',
  );
  final TextEditingController daysController = TextEditingController(
    text: '30',
  );

  final Random _rand = Random();
  bool firstTimeInvestor = false;
  int selectedSignals = 2;

  List<DayResult> results = [];
  double totalGain = 0.0;
  int totalSignals = 0;

  @override
  void initState() {
    super.initState();
    compute();
  }

  @override
  void dispose() {
    investedController.dispose();
    firstRewardController.dispose();
    signalsPerDayController.dispose();
    daysController.dispose();
    super.dispose();
  }

  String formatAmount(double n) {
    if (!n.isFinite) return '-';
    return n.toStringAsFixed(2);
  }

  double randRate() {
    // random between 0.50 and 0.52
    return 0.50 + _rand.nextDouble() * 0.02;
  }

  List<String> signalTimesForCount(int count) {
    if (count == 2) return ['1:00 PM', '7:00 PM'];
    if (count == 3) return ['1:00 PM', '7:00 PM', '10:00 PM'];
    return ['1:00 PM', '2:00 PM', '3:00 PM', '7:00 PM', '8:00 PM'];
  }

  void compute() {
    final double invested = double.tryParse(investedController.text) ?? 0.0;
    final double firstReward =
        double.tryParse(firstRewardController.text) ?? 0.0;
    int requestedSignalsPerDay = selectedSignals;
    int requestedDays = (int.tryParse(daysController.text) ?? 30).clamp(
      1,
      10000,
    );
    int totalDays = requestedDays;
    if (firstTimeInvestor && totalDays < 6) {
      totalDays =
          6; // enforce minimum 6 days for first-time investor (day1 + days2-6)
    }

    List<DayResult> out = [];
    double currentAssets = invested + firstReward;
    double totalGainLocal = 0.0;
    int totalSignalsLocal = 0;

    for (int day = 1; day <= totalDays; day++) {
      final double dayStartAssets = currentAssets;
      double dailyGain = 0.0;
      List<SignalResult> signals = [];

      final int signalsForThisDay = firstTimeInvestor
          ? (day == 1 ? 2 : (day >= 2 && day <= 6 ? 5 : requestedSignalsPerDay))
          : requestedSignalsPerDay;
      totalSignalsLocal += signalsForThisDay;

      for (int s = 1; s <= signalsForThisDay; s++) {
        final double signalAmount = currentAssets * 0.01;
        final double rate = randRate();
        final double gain = signalAmount * rate;
        dailyGain += gain;
        currentAssets += gain;

        signals.add(
          SignalResult(
            rate: rate,
            signalAmount: signalAmount,
            gain: gain,
            afterSignalAssets: currentAssets,
          ),
        );
      }

      totalGainLocal += dailyGain;

      out.add(
        DayResult(
          day: day,
          startAssets: dayStartAssets,
          endAssets: currentAssets,
          dailyGain: dailyGain,
          signals: signals,
        ),
      );
    }

    setState(() {
      results = out;
      totalGain = totalGainLocal;
      totalSignals = totalSignalsLocal;
    });
  }

  @override
  Widget build(BuildContext context) {
    final initialInvestment =
        (double.tryParse(investedController.text) ?? 0.0) +
        (double.tryParse(firstRewardController.text) ?? 0.0);
    final totalReturnPercent = initialInvestment > 0
        ? (totalGain / initialInvestment) * 100
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Compound Interest Calculator V1.0',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Inputs (responsive)
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 700;
                    return Column(
                      children: [
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: investedController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: const InputDecoration(
                                    labelText:
                                        'Invested Amount or Current Assets',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: firstRewardController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: const InputDecoration(
                                    labelText:
                                        'First Recharge Reward (for new invite)',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              SizedBox(
                                width: 180,
                                child: DropdownButtonFormField<int>(
                                  value: selectedSignals,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 2,
                                      child: Text('2 signals'),
                                    ),
                                    DropdownMenuItem(
                                      value: 3,
                                      child: Text('3 signals'),
                                    ),
                                    DropdownMenuItem(
                                      value: 5,
                                      child: Text('5 signals'),
                                    ),
                                  ],
                                  onChanged: (v) => setState(() {
                                    selectedSignals = v ?? 2;
                                  }),
                                  decoration: const InputDecoration(
                                    labelText: 'Signals per Day',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              SizedBox(
                                width: 140,
                                child: TextField(
                                  controller: daysController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: 'Number of Days',
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Column(
                            children: [
                              TextField(
                                controller: investedController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText:
                                      'Invested Amount or Current Assets',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: firstRewardController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText:
                                      'First Recharge Reward (for new invite)',
                                ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<int>(
                                value: selectedSignals,
                                items: const [
                                  DropdownMenuItem(
                                    value: 2,
                                    child: Text('2 signals'),
                                  ),
                                  DropdownMenuItem(
                                    value: 3,
                                    child: Text('3 signals'),
                                  ),
                                  DropdownMenuItem(
                                    value: 5,
                                    child: Text('5 signals'),
                                  ),
                                ],
                                onChanged: (v) => setState(() {
                                  selectedSignals = v ?? 2;
                                }),
                                decoration: const InputDecoration(
                                  labelText: 'Signals per Day',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: daysController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Number of Days',
                                ),
                              ),
                            ],
                          ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'First Time Investor?',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Switch(
                              value: firstTimeInvestor,
                              onChanged: (v) {
                                setState(() {
                                  firstTimeInvestor = v;
                                  if (v) {
                                    // ensure minimum 6 days shown to user but keep their chosen signals per day
                                    if ((int.tryParse(daysController.text) ??
                                            0) <
                                        6) {
                                      daysController.text = '6';
                                    }
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Each signal: 1% of assets × random rate 50-52% (0.50-0.52)',
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: compute,
                              icon: const Icon(Icons.calculate),
                              label: const Text('Calculate'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            const Text(
                              'Schedule: ',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            ...signalTimesForCount(selectedSignals)
                                .map(
                                  (t) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      t,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Results
            Expanded(
              child: results.isEmpty
                  ? const Center(child: Text('No results yet'))
                  : Scrollbar(
                      child: ListView.builder(
                        itemCount: results.length + 1,
                        itemBuilder: (context, index) {
                          if (index == results.length) {
                            // summary
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12.0,
                              ),
                              child: Card(
                                color: Colors.green[50],
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        'Investment Summary',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.copyWith(
                                              color: Colors.deepPurple,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),

                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 12,
                                        runSpacing: 8,
                                        children: [
                                          SummaryTile(
                                            title: 'Initial Investment',
                                            value: formatAmount(
                                              initialInvestment,
                                            ),
                                          ),
                                          SummaryTile(
                                            title: 'Final Amount',
                                            value: formatAmount(
                                              results.last.endAssets,
                                            ),
                                          ),
                                          SummaryTile(
                                            title: 'Total Gain',
                                            value:
                                                '+${formatAmount(totalGain)}',
                                            highlight: true,
                                          ),
                                          SummaryTile(
                                            title: 'Total Return %',
                                            value:
                                                '${totalReturnPercent.toStringAsFixed(2)}%',
                                            highlight: true,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Calculation: For each signal, 1% of current assets × (50-52% random rate). Total signals: $totalSignals signals over ${results.length} days.',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }

                          final DayResult r = results[index];

                          return Card(
                            elevation: 1,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Day ${r.day}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            'Start: ${formatAmount(r.startAssets)}',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          Text(
                                            'End: ${formatAmount(r.endAssets)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                              color: Colors.deepPurple,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Column(
                                    children: r.signals
                                        .map(
                                          (s) => Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 4.0,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'Signal ${r.signals.indexOf(s) + 1} Rate ${(s.rate * 100).toStringAsFixed(2)}%',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.deepPurple,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    ' ×   \$ ${formatAmount(s.signalAmount)}',
                                                    textAlign: TextAlign.right,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    '=  +${formatAmount(s.gain)}',
                                                    textAlign: TextAlign.right,
                                                    style: TextStyle(
                                                      color: Colors.green[700],
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),

                                                Expanded(
                                                  child: Text(
                                                    ' -> \$ ${formatAmount(s.afterSignalAssets)} ',
                                                    textAlign: TextAlign.right,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Gain +${formatAmount(r.dailyGain)}',
                                        style: const TextStyle(
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class SummaryTile extends StatelessWidget {
  final String title;
  final String value;
  final bool highlight;
  const SummaryTile({
    required this.title,
    required this.value,
    this.highlight = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: highlight ? Colors.green[50] : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: highlight ? Colors.green[800] : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class DayResult {
  final int day;
  final double startAssets;
  final double endAssets;
  final double dailyGain;
  final List<SignalResult> signals;

  DayResult({
    required this.day,
    required this.startAssets,
    required this.endAssets,
    required this.dailyGain,
    required this.signals,
  });
}

class SignalResult {
  final double rate;
  final double signalAmount;
  final double gain;
  final double afterSignalAssets;

  SignalResult({
    required this.rate,
    required this.signalAmount,
    required this.gain,
    required this.afterSignalAssets,
  });
}
