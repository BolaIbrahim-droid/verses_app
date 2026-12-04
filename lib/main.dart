import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const fallbackOT = [
  'الرَّبُّ رَاعِيَّ فَلاَ يُعْوِزُنِي شَيْءٌ. — مزمور 23: 1',
  'لاَ تَخَفْ، لأَنِّي مَعَكَ. لاَ تَتَلَفَّتْ، لأَنِّي إِلهُكَ. — إشعياء 41: 10',
  'تَشَدَّدْ وَتَشَجَّعْ. لاَ تَرْهَبْ وَلاَ تَجْزَعْ، لأَنَّ الرَّبَّ إِلهَكَ مَعَكَ حَيْثُمَا تَذْهَبُ. — يشوع 1: 9',
  'سِرَاجٌ لِرِجْلِي كَلاَمُكَ وَنُورٌ لِسَبِيلِي. — مزمور 119: 105',
  'اللهُ لَنَا مَلْجَأٌ وَقُوَّةٌ، عَوْنًا فِي الضِّيقَاتِ وُجِدَ شَدِيدًا. — مزمور 46: 1',
  'هذَا هُوَ الْيَوْمُ الَّذِي صَنَعَهُ الرَّبُّ، نَبْتَهِجُ وَنَفْرَحُ فِيهِ. — مزمور 118: 24',
];
const fallbackNT = [
  'أَسْتَطِيعُ كُلَّ شَيْءٍ فِي الْمَسِيحِ الَّذِي يُقَوِّينِي. — فيلبي 4: 13',
  'تَعَالَوْا إِلَيَّ يَا جَمِيعَ الْمُتْعَبِينَ وَالثَّقِيلِي الأَحْمَالِ، وَأَنَا أُرِيحُكُمْ. — متى 11: 28',
  'أَنَا هُوَ نُورُ الْعَالَمِ. مَنْ يَتْبَعُنِي فَلاَ يَمْشِي فِي الظُّلْمَةِ. — يوحنا 8: 12',
  'يَسُوعُ الْمَسِيحُ هُوَ هُوَ أَمْسًا وَالْيَوْمَ وَإِلَى الأَبَدِ. — عبرانيين 13: 8',
  'وَهَا أَنَا مَعَكُمْ كُلَّ الأَيَّامِ إِلَى انْقِضَاءِ الدَّهْرِ. — متى 28: 20',
  'مُلْقِينَ كُلَّ هَمِّكُمْ عَلَيْهِ، لأَنَّهُ هُوَ يَعْتَنِي بِكُمْ. — 1 بطرس 5: 7',
];

final FlutterLocalNotificationsPlugin notifications =
    FlutterLocalNotificationsPlugin();
List<String> ot = fallbackOT;
List<String> nt = fallbackNT;

Future<void> loadBible() async {
  try {
    final raw = await rootBundle.loadString('assets/bible.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final a = (data['ot'] as List).cast<String>();
    final b = (data['nt'] as List).cast<String>();
    if (a.length > 100 && b.length > 100) {
      ot = a;
      nt = b;
    }
  } catch (_) {}
}

List<String> pick(int seed) {
  final r = Random(seed);
  List<String> two(List<String> l) {
    final a = r.nextInt(l.length);
    var b = r.nextInt(l.length - 1);
    if (b >= a) b++;
    return [l[a], l[b]];
  }

  return [...two(ot), ...two(nt)];
}

String bodyOf(List<String> v) =>
    '📖 العهد القديم\n${v[0]}\n\n${v[1]}\n\n✝️ العهد الجديد\n${v[2]}\n\n${v[3]}';

NotificationDetails details(String body) => NotificationDetails(
      android: AndroidNotificationDetails(
        'verses_channel',
        'آيات الكتاب المقدس',
        channelDescription: 'آيات كل 15 دقيقة',
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
    );

Future<void> scheduleAll() async {
  await notifications.cancelAll();
  final base = DateTime.now().millisecondsSinceEpoch ~/ 900000;
  final now = tz.TZDateTime.now(tz.UTC);
  for (var i = 1; i <= 192; i++) {
    final v = pick(base + i);
    await notifications.zonedSchedule(
      i,
      'آيات اليوم',
      v[0],
      now.add(Duration(minutes: 15 * i)),
      details(bodyOf(v)),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();
  await notifications.initialize(const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  ));
  await loadBible();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'آيات',
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const Directionality(
            textDirection: TextDirection.rtl, child: Home()),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool running = false;
  bool busy = false;
  List<String> verses = pick(DateTime.now().millisecondsSinceEpoch ~/ 900000);

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final p = await notifications.pendingNotificationRequests();
    if (p.isNotEmpty) {
      await scheduleAll();
      if (mounted) setState(() => running = true);
    }
  }

  Future<void> start() async {
    setState(() => busy = true);
    await notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await scheduleAll();
    setState(() {
      running = true;
      busy = false;
    });
  }

  Future<void> stop() async {
    await notifications.cancelAll();
    setState(() => running = false);
  }

  Future<void> test() async {
    final v = pick(Random().nextInt(1 << 30));
    await notifications.show(0, 'آيات اليوم', v[0], details(bodyOf(v)));
    setState(() => verses = v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('آيات كل 15 دقيقة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
              running
                  ? '✅ شغال (مجدول 48 ساعة، وبيتجدد كل ما تفتح التطبيق)'
                  : '⏸️ متوقف',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: busy ? null : (running ? stop : start),
            icon: Icon(running ? Icons.stop : Icons.play_arrow),
            label: Text(busy ? 'جاري التجهيز...' : (running ? 'إيقاف' : 'تشغيل')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: test, child: const Text('جرّب إشعار الآن')),
          const SizedBox(height: 20),
          for (final s in verses)
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(s, style: const TextStyle(fontSize: 17)))),
        ],
      ),
    );
  }
}
