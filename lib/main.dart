import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';

const oldTestament = [
  'الرَّبُّ رَاعِيَّ فَلاَ يُعْوِزُنِي شَيْءٌ. — مزمور 23: 1',
  'أَيْضًا إِذَا سِرْتُ فِي وَادِي ظِلِّ الْمَوْتِ لاَ أَخَافُ شَرًّا، لأَنَّكَ أَنْتَ مَعِي. — مزمور 23: 4',
  'أَرْفَعُ عَيْنَيَّ إِلَى الْجِبَالِ، مِنْ حَيْثُ يَأْتِي عَوْنِي. مَعُونَتِي مِنْ عِنْدِ الرَّبِّ، صَانِعِ السَّمَاوَاتِ وَالأَرْضِ. — مزمور 121: 1-2',
  'الرَّبُّ نُورِي وَخَلاَصِي، مِمَّنْ أَخَافُ؟ الرَّبُّ حِصْنُ حَيَاتِي، مِمَّنْ أَرْتَعِبُ؟ — مزمور 27: 1',
  'تَوَكَّلْ عَلَى الرَّبِّ بِكُلِّ قَلْبِكَ، وَعَلَى فَهْمِكَ لاَ تَعْتَمِدْ. فِي كُلِّ طُرُقِكَ اعْرِفْهُ، وَهُوَ يُقَوِّمُ سُبُلَكَ. — أمثال 3: 5-6',
  'لاَ تَخَفْ، لأَنِّي مَعَكَ. لاَ تَتَلَفَّتْ، لأَنِّي إِلهُكَ. قَدْ أَيَّدْتُكَ وَأَعَنْتُكَ وَعَضَدْتُكَ بِيَمِينِ بِرِّي. — إشعياء 41: 10',
  'تَشَدَّدْ وَتَشَجَّعْ. لاَ تَرْهَبْ وَلاَ تَجْزَعْ، لأَنَّ الرَّبَّ إِلهَكَ مَعَكَ حَيْثُمَا تَذْهَبُ. — يشوع 1: 9',
  'اللهُ لَنَا مَلْجَأٌ وَقُوَّةٌ، عَوْنًا فِي الضِّيقَاتِ وُجِدَ شَدِيدًا. — مزمور 46: 1',
  'سِرَاجٌ لِرِجْلِي كَلاَمُكَ وَنُورٌ لِسَبِيلِي. — مزمور 119: 105',
  'أَلْقِ عَلَى الرَّبِّ هَمَّكَ فَهُوَ يَعُولُكَ. لاَ يَدَعُ الصِّدِّيقَ يَتَزَعْزَعُ إِلَى الأَبَدِ. — مزمور 55: 22',
  'هذَا هُوَ الْيَوْمُ الَّذِي صَنَعَهُ الرَّبُّ، نَبْتَهِجُ وَنَفْرَحُ فِيهِ. — مزمور 118: 24',
  'السَّاكِنُ فِي سِتْرِ الْعَلِيِّ فِي ظِلِّ الْقَدِيرِ يَبِيتُ. — مزمور 91: 1',
];

const newTestament = [
  'لأَنَّهُ هكَذَا أَحَبَّ اللهُ الْعَالَمَ حَتَّى بَذَلَ ابْنَهُ الْوَحِيدَ، لِكَيْ لاَ يَهْلِكَ كُلُّ مَنْ يُؤْمِنُ بِهِ، بَلْ تَكُونُ لَهُ الْحَيَاةُ الأَبَدِيَّةُ. — يوحنا 3: 16',
  'أَسْتَطِيعُ كُلَّ شَيْءٍ فِي الْمَسِيحِ الَّذِي يُقَوِّينِي. — فيلبي 4: 13',
  'لاَ تَهْتَمُّوا بِشَيْءٍ، بَلْ فِي كُلِّ شَيْءٍ بِالصَّلاَةِ وَالدُّعَاءِ مَعَ الشُّكْرِ، لِتُعْلَمْ طِلْبَاتُكُمْ لَدَى اللهِ. — فيلبي 4: 6',
  'تَعَالَوْا إِلَيَّ يَا جَمِيعَ الْمُتْعَبِينَ وَالثَّقِيلِي الأَحْمَالِ، وَأَنَا أُرِيحُكُمْ. — متى 11: 28',
  'سَلاَمًا أَتْرُكُ لَكُمْ. سَلاَمِي أُعْطِيكُمْ. لَيْسَ كَمَا يُعْطِي الْعَالَمُ أُعْطِيكُمْ أَنَا. لاَ تَضْطَرِبْ قُلُوبُكُمْ وَلاَ تَرْهَبْ. — يوحنا 14: 27',
  'لكِنِ اطْلُبُوا أَوَّلاً مَلَكُوتَ اللهِ وَبِرَّهُ، وَهذِهِ كُلُّهَا تُزَادُ لَكُمْ. — متى 6: 33',
  'أَنَا هُوَ نُورُ الْعَالَمِ. مَنْ يَتْبَعُنِي فَلاَ يَمْشِي فِي الظُّلْمَةِ، بَلْ يَكُونُ لَهُ نُورُ الْحَيَاةِ. — يوحنا 8: 12',
  'يَسُوعُ الْمَسِيحُ هُوَ هُوَ أَمْسًا وَالْيَوْمَ وَإِلَى الأَبَدِ. — عبرانيين 13: 8',
  'أَنَا هُوَ الطَّرِيقُ وَالْحَقُّ وَالْحَيَاةُ. لَيْسَ أَحَدٌ يَأْتِي إِلَى الآبِ إِلاَّ بِي. — يوحنا 14: 6',
  'مُلْقِينَ كُلَّ هَمِّكُمْ عَلَيْهِ، لأَنَّهُ هُوَ يَعْتَنِي بِكُمْ. — 1 بطرس 5: 7',
  'اِفْرَحُوا كُلَّ حِينٍ. صَلُّوا بِلاَ انْقِطَاعٍ. اشْكُرُوا فِي كُلِّ شَيْءٍ. — 1 تسالونيكي 5: 16-18',
  'وَهَا أَنَا مَعَكُمْ كُلَّ الأَيَّامِ إِلَى انْقِضَاءِ الدَّهْرِ. — متى 28: 20',
];

List<String> pickVerses(DateTime now) {
  final n = now.millisecondsSinceEpoch ~/ (15 * 60 * 1000);
  String at(List<String> l, int i) => l[i % l.length];
  return [
    at(oldTestament, 2 * n),
    at(oldTestament, 2 * n + 1),
    at(newTestament, 2 * n),
    at(newTestament, 2 * n + 1),
  ];
}

final FlutterLocalNotificationsPlugin notifications =
    FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  const init = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  );
  await notifications.initialize(init);
}

Future<void> showVerses() async {
  await initNotifications();
  final v = pickVerses(DateTime.now());
  final body = '📖 العهد القديم\n${v[0]}\n\n${v[1]}\n\n'
      '✝️ العهد الجديد\n${v[2]}\n\n${v[3]}';
  final android = AndroidNotificationDetails(
    'verses_channel',
    'آيات الكتاب المقدس',
    channelDescription: 'آيات كل 15 دقيقة',
    importance: Importance.high,
    priority: Priority.high,
    styleInformation: BigTextStyleInformation(body),
  );
  await notifications.show(
    DateTime.now().millisecondsSinceEpoch ~/ 1000 % 100000,
    'آيات اليوم',
    v[0],
    NotificationDetails(android: android),
  );
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await showVerses();
    return true;
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initNotifications();
  await Workmanager().initialize(callbackDispatcher);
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

  Future<void> start() async {
    await notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await Workmanager().registerPeriodicTask(
      'verses_unique',
      'verses_task',
      frequency: const Duration(minutes: 15),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
    await showVerses();
    setState(() => running = true);
  }

  Future<void> stop() async {
    await Workmanager().cancelAll();
    setState(() => running = false);
  }

  @override
  Widget build(BuildContext context) {
    final v = pickVerses(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('آيات كل 15 دقيقة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(running ? '✅ التشغيل شغال' : '⏸️ متوقف',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: running ? stop : start,
            icon: Icon(running ? Icons.stop : Icons.play_arrow),
            label: Text(running ? 'إيقاف' : 'تشغيل'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
              onPressed: showVerses, child: const Text('جرّب إشعار الآن')),
          const SizedBox(height: 20),
          for (final s in v)
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(s, style: const TextStyle(fontSize: 17)))),
        ],
      ),
    );
  }
}
