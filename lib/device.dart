import 'package:camera/camera.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'main.dart';

class DevicePage extends StatefulWidget {
  const DevicePage({super.key});
  @override
  State<DevicePage> createState() => _DeviceState();
}

class _DeviceState extends State<DevicePage> {
  String info = 'Pilih fitur';

  Future<bool> allow(Permission p) async {
    final s = await p.request();
    if (s.isGranted) return true;
    show('Izin ditolak: $s');
    if (s.isPermanentlyDenied) await openAppSettings();
    return false;
  }

  void show(String s) {
    if (mounted) setState(() => info = s);
  }

  Future<void> run(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      show('Error: $e');
    }
  }

  Future<void> camera() async {
    if (!await allow(Permission.camera) || !mounted) return;
    await go(context, const CameraPage());
  }

  Future<void> location() async {
    if (!await allow(Permission.locationWhenInUse)) return;
    if (!await Geolocator.isLocationServiceEnabled()) {
      return show('GPS belum aktif');
    }
    final p = await Geolocator.getCurrentPosition();
    show('Lat ${p.latitude}\nLng ${p.longitude}\nAkurasi ${p.accuracy} m');
  }

  Future<void> notify() async {
    if (!await allow(Permission.notification)) return;
    final n = FlutterLocalNotificationsPlugin();
    await n.initialize(const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher')));
    await n.show(
        1,
        'Device Lab',
        'Notifikasi lokal berhasil',
        const NotificationDetails(
            android: AndroidNotificationDetails('lab', 'Device Lab')));
    show('Notifikasi dikirim');
  }

  Future<void> device() async {
    final a = await DeviceInfoPlugin().androidInfo;
    show('${a.manufacturer} ${a.model}\nAndroid ${a.version.release}'
        ' (SDK ${a.version.sdkInt})');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Device Lab')),
        body: ListView(children: [
          for (final e in {
            'Camera': camera,
            'Location': location,
            'Notification': notify,
            'Device Info': device,
          }.entries)
            ListTile(title: Text(e.key), onTap: () => run(e.value)),
          Padding(padding: const EdgeInsets.all(16), child: Text(info)),
        ]),
      );
}

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});
  @override
  State<CameraPage> createState() => _CameraState();
}

class _CameraState extends State<CameraPage> {
  CameraController? c;
  String msg = 'Membuka kamera...';

  @override
  void initState() {
    super.initState();
    open();
  }

  Future<void> open() async {
    try {
      final cams = await availableCameras();
      final x = CameraController(cams.first, ResolutionPreset.medium,
          enableAudio: false);
      await x.initialize();
      if (!mounted) return x.dispose();
      setState(() => c = x);
    } catch (e) {
      if (mounted) setState(() => msg = 'Kamera gagal: $e');
    }
  }

  @override
  void dispose() {
    c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Camera')),
        body: Center(child: c == null ? Text(msg) : CameraPreview(c!)),
        floatingActionButton: FloatingActionButton(
          child: const Icon(Icons.camera),
          onPressed: () async {
            if (c == null || c!.value.isTakingPicture) return;
            final f = await c!.takePicture();
            if (context.mounted) snack(context, 'Foto: ${f.path}');
          },
        ),
      );
}
