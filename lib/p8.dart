import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main.dart';

class CounterMenu extends StatelessWidget {
  const CounterMenu({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('State Management')),
        body: Column(children: [
          ListTile(
              title: const Text('Counter setState'),
              onTap: () => go(context, const SetStateCounter())),
          ListTile(
              title: const Text('Counter Provider'),
              onTap: () => go(context, const ProviderCounter())),
        ]),
      );
}

Widget counterView(String title, int n, VoidCallback dec, VoidCallback inc) =>
    Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(onPressed: dec, icon: const Icon(Icons.remove)),
          Text('$n',
              style: TextStyle(
                  fontSize: 40, color: n >= 10 ? Colors.red : Colors.black)),
          IconButton(onPressed: inc, icon: const Icon(Icons.add)),
        ]),
      ),
    );

class SetStateCounter extends StatefulWidget {
  const SetStateCounter({super.key});
  @override
  State<SetStateCounter> createState() => _SetStateCounterState();
}

class _SetStateCounterState extends State<SetStateCounter> {
  int n = 0;
  @override
  Widget build(BuildContext context) => counterView('setState', n, () {
        if (n > 0) setState(() => n--);
      }, () => setState(() => n++));
}

class Counter extends ChangeNotifier {
  int n = 0;
  void inc() {
    n++;
    notifyListeners();
  }

  void dec() {
    if (n == 0) return;
    n--;
    notifyListeners();
  }
}

class ProviderCounter extends StatelessWidget {
  const ProviderCounter({super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => Counter(),
        child: Consumer<Counter>(
            builder: (_, c, __) => counterView('Provider', c.n, c.dec, c.inc)),
      );
}
