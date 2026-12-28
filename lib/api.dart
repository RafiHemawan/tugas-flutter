import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'main.dart';

const base = 'https://dummyjson.com';

class Product {
  Product(this.id, this.title, this.price);
  final int id;
  final String title;
  final num price;
  factory Product.fromJson(Map<String, dynamic> j) =>
      Product(j['id'] ?? 0, j['title'] ?? '-', j['price'] ?? 0);
}

class ApiPage extends StatefulWidget {
  const ApiPage({super.key});
  @override
  State<ApiPage> createState() => _ApiState();
}

class _ApiState extends State<ApiPage> {
  List<Product> items = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final r = await http
          .get(Uri.parse('$base/products?limit=10'))
          .timeout(const Duration(seconds: 10));
      debugPrint('GET /products -> ${r.statusCode}');
      if (r.statusCode != 200) throw Exception('Status ${r.statusCode}');
      final body = r.body.isEmpty ? {} : jsonDecode(r.body);
      items = [for (final j in body['products'] ?? []) Product.fromJson(j)];
    } catch (e) {
      error = 'Gagal memuat: $e';
    }
    if (mounted) setState(() => loading = false);
  }

  // DummyJSON hanya mensimulasikan perubahan, jadi daftar lokal ikut diubah.
  Future<void> send(String method, String url, Map<String, dynamic>? data,
      void Function(Map<String, dynamic>) apply) async {
    try {
      final req = http.Request(method, Uri.parse('$base$url'));
      if (data != null) {
        req.headers['Content-Type'] = 'application/json';
        req.body = jsonEncode(data);
      }
      final r = await http.Response.fromStream(
          await req.send().timeout(const Duration(seconds: 10)));
      debugPrint('$method $url -> ${r.statusCode}');
      if (r.statusCode < 200 || r.statusCode >= 300) {
        throw Exception('Status ${r.statusCode}');
      }
      if (!mounted) return;
      setState(() => apply(r.body.isEmpty ? {} : jsonDecode(r.body)));
      snack(context, '$method sukses (${r.statusCode})');
    } catch (e) {
      if (mounted) snack(context, '$method gagal: $e');
    }
  }

  Future<void> edit([Product? p]) async {
    final t = TextEditingController(text: p?.title);
    final h = TextEditingController(text: p?.price.toString());
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(p == null ? 'Tambah produk' : 'Edit produk'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: t,
              decoration: const InputDecoration(labelText: 'Title')),
          TextField(
              controller: h,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Simpan')),
        ],
      ),
    );
    final price = num.tryParse(h.text);
    final title = t.text.trim();
    if (ok != true || !mounted) return;
    if (title.isEmpty || price == null) {
      return snack(context, 'Input tidak valid');
    }
    final data = {'title': title, 'price': price};
    if (p == null) {
      await send('POST', '/products/add', data,
          (j) => items.insert(0, Product.fromJson(j)));
    } else {
      // Produk hasil POST tidak tersimpan di server, sehingga PUT bisa 404.
      await send('PUT', '/products/${p.id}', data, (j) {
        final i = items.indexOf(p);
        if (i >= 0) items[i] = Product(p.id, title, price);
      });
    }
  }

  Future<void> remove(Product p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hapus ${p.title}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) {
      await send('DELETE', '/products/${p.id}', null, (_) => items.remove(p));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Produk API'), actions: [
          IconButton(onPressed: load, icon: const Icon(Icons.refresh)),
        ]),
        floatingActionButton: FloatingActionButton(
            onPressed: edit, child: const Icon(Icons.add)),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(
                    child: TextButton(
                        onPressed: load, child: Text('$error\nCoba lagi')))
                : items.isEmpty
                    ? const Center(child: Text('Data kosong'))
                    : ListView(children: [
                        for (final p in items)
                          ListTile(
                            title: Text(p.title),
                            subtitle: Text('\$${p.price}'),
                            onTap: () => edit(p),
                            trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => remove(p)),
                          ),
                      ]),
      );
}
