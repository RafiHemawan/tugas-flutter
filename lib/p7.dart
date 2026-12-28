import 'package:flutter/material.dart';
import 'main.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  static const items = {
    'Keyboard': 250000, 'Mouse': 120000, 'Headset': 300000,
    'Webcam': 275000, 'Flashdisk': 90000,
  };
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Produk'), actions: [
          IconButton(
              icon: const Icon(Icons.info),
              onPressed: () => Navigator.pushNamed(context, '/about')),
        ]),
        body: ListView(children: [
          for (final e in items.entries)
            ListTile(
              title: Text(e.key),
              subtitle: Text('Rp${e.value}'),
              onTap: () => go(context, DetailPage(e.key, e.value)),
            ),
        ]),
      );
}

class DetailPage extends StatefulWidget {
  const DetailPage(this.name, this.price, {super.key});
  final String name;
  final int price;
  @override
  State<DetailPage> createState() => _DetailState();
}

class _DetailState extends State<DetailPage> {
  @override
  void initState() {
    super.initState();
    debugPrint('initState DetailPage ${widget.name}');
  }

  @override
  void dispose() {
    debugPrint('dispose DetailPage ${widget.name}');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.name)),
        body: Center(child: Text('${widget.name}\nRp${widget.price}')),
      );
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('About')),
        body: Center(
          child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali')),
        ),
      );
}
