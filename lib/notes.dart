import 'package:flutter/material.dart';
import 'package:path/path.dart' show join;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesState();
}

class _NotesState extends State<NotesPage> {
  Database? db;
  List<Map<String, Object?>> notes = [];
  String name = '';
  String? token;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    db = await openDatabase(join(await getDatabasesPath(), 'notes.db'),
        version: 1,
        onCreate: (d, _) => d.execute(
            'CREATE TABLE notes(id INTEGER PRIMARY KEY, text TEXT)'));
    final p = await SharedPreferences.getInstance();
    name = p.getString('name') ?? '';
    token = p.getString('dummy_token');
    await load();
  }

  Future<void> load() async {
    notes = await db!.query('notes', orderBy: 'id DESC');
    if (mounted) setState(() {});
  }

  Future<String?> ask(String title, String initial) {
    var value = initial;
    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextFormField(
            initialValue: initial, onChanged: (v) => value = v),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, value.trim()),
              child: const Text('Simpan')),
        ],
      ),
    );
  }

  Future<void> edit([Map<String, Object?>? n]) async {
    final v = await ask('Catatan', n?['text'] as String? ?? '');
    if (v == null || v.isEmpty) return;
    n == null
        ? await db!.insert('notes', {'text': v})
        : await db!.update('notes', {'text': v},
            where: 'id = ?', whereArgs: [n['id']]);
    await load();
  }

  Future<void> setName() async {
    final v = await ask('Nama', name);
    if (v == null) return;
    await (await SharedPreferences.getInstance()).setString('name', v);
    if (mounted) setState(() => name = v);
  }

  // Login/logout demo dengan token palsu.
  Future<void> toggleToken() async {
    final p = await SharedPreferences.getInstance();
    token == null
        ? await p.setString('dummy_token', 'dummy-123')
        : await p.remove('dummy_token');
    if (mounted) setState(() => token = p.getString('dummy_token'));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Catatan $name'), actions: [
          IconButton(onPressed: setName, icon: const Icon(Icons.person)),
          TextButton(
              onPressed: toggleToken,
              child: Text(token == null ? 'Login demo' : 'Logout demo')),
        ]),
        floatingActionButton: db == null
            ? null
            : FloatingActionButton(
                onPressed: edit, child: const Icon(Icons.add)),
        body: ListView(children: [
          for (final n in notes)
            ListTile(
              title: Text(n['text'] as String),
              onTap: () => edit(n),
              trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    await db!.delete('notes',
                        where: 'id = ?', whereArgs: [n['id']]);
                    await load();
                  }),
            ),
        ]),
      );
}
