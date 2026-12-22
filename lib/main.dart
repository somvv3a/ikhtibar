import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'backend.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Backend.init();
  runApp(const IkhtibarApp());
}

class Question {
  final String q;
  final List<String> options;
  final int correct;
  const Question(this.q, this.options, this.correct);
}

class QuizSet {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final List<Question> questions;
  const QuizSet(this.title, this.subtitle, this.color, this.icon, this.questions);
}

const List<QuizSet> kSets = [
  QuizSet('معلومات عامة', '6 أسئلة · سهل', P.purple, Icons.public_rounded, [
    Question('إيه أطول نهر في العالم؟', ['النيل', 'الأمازون', 'المسيسيبي', 'اليانجتسي'], 0),
    Question('كم عدد كواكب المجموعة الشمسية؟', ['7', '8', '9', '10'], 1),
    Question('عاصمة اليابان هي؟', ['أوساكا', 'سيول', 'طوكيو', 'بكين'], 2),
    Question('إيه أكبر محيط في العالم؟', ['الأطلسي', 'الهندي', 'الهادي', 'المتجمد الشمالي'], 2),
    Question('مين اللي اخترع المصباح الكهربائي؟', ['نيوتن', 'إديسون', 'تسلا', 'أينشتاين'], 1),
    Question('أطول جبل في العالم؟', ['إيفرست', 'كليمنجارو', 'مونت بلان', 'K2'], 0),
  ]),
  QuizSet('برمجة', '6 أسئلة · متوسط', P.teal, Icons.code_rounded, [
    Question('إيه اللي بيستخدم في فلاتر لبناء الواجهات؟', ['XML', 'Widgets', 'HTML', 'Storyboard'], 1),
    Question('الدالة اللي بتبدأ بيها برنامج Dart؟', ['start()', 'main()', 'init()', 'run()'], 1),
    Question('إيه نوع البيانات اللي بيخزن true أو false؟', ['int', 'String', 'bool', 'double'], 2),
    Question('في Git، الأمر اللي بيسجل التعديلات؟', ['git push', 'git commit', 'git pull', 'git clone'], 1),
    Question('REST API بيرجع بيانات غالبًا بصيغة؟', ['JSON', 'EXE', 'MP4', 'TTF'], 0),
    Question('إيه معنى RTL في الواجهات؟', ['من الشمال لليمين', 'من اليمين للشمال', 'تمرير تلقائي', 'وضع ليلي'], 1),
  ]),
  QuizSet('تاريخ مصر', '5 أسئلة · متوسط', P.amber, Icons.account_balance_rounded, [
    Question('في أي سنة اتأمم قناة السويس؟', ['1952', '1956', '1967', '1973'], 1),
    Question('مين بنى الأهرامات؟', ['الرومان', 'الفراعنة', 'الإغريق', 'العثمانيين'], 1),
    Question('القاهرة اتأسست في عهد مين؟', ['صلاح الدين', 'المعز لدين الله الفاطمي', 'محمد علي', 'أحمد بن طولون'], 1),
    Question('معركة رشيد كانت ضد؟', ['الإنجليز', 'الفرنسيين', 'العثمانيين', 'الإيطاليين'], 0),
    Question('أول جامعة مصرية حديثة؟', ['الأزهر', 'القاهرة', 'عين شمس', 'الإسكندرية'], 1),
  ]),
];

class IkhtibarApp extends StatelessWidget {
  const IkhtibarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'اختبار',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(P.purple),
      initialRoute: '/',
      routes: {
        '/': (_) => const StartScreen(),
        '/quiz': (_) => const QuizScreen(),
        '/result': (_) => const ResultScreen(),
      },
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    );
  }
}

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  int best = 4;

  @override
  void initState() {
    super.initState();
    Backend.load('ikhtibar').then((d) {
      if (mounted) setState(() => best = (d?['best'] as num?)?.toInt() ?? 4);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            const Text('اختبار', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const Text('اختبر نفسك في دقيقة', style: TextStyle(color: P.muted, fontSize: 13)),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(colors: [P.purple.withValues(alpha: 0.3), P.blue.withValues(alpha: 0.12)]),
                border: Border.all(color: P.purple.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('أفضل نتيجة', style: TextStyle(color: P.muted, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text('$best من 6', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: P.bg.withValues(alpha: 0.5)),
                    child: const Icon(Icons.emoji_events_rounded, color: P.amber, size: 30),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text('اختار موضوع', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ...kSets.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pushNamed('/quiz'),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: P.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: P.line)),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(color: s.color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(13)),
                            child: Icon(s.icon, color: s.color),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                Text(s.subtitle, style: const TextStyle(color: P.muted, fontSize: 12)),
                              ],
                            ),
                          ),
                          const Icon(Icons.play_arrow_rounded, color: P.muted),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int i = 0;
  int score = 0;
  int? picked;
  int seconds = 20;
  Timer? _t;

  List<Question> get qs => kSets.first.questions;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _t?.cancel();
    seconds = 20;
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (seconds <= 1) {
        t.cancel();
        setState(() => seconds = 0);
        _next();
      } else {
        setState(() => seconds--);
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _next() {
    if (i < qs.length - 1) {
      setState(() {
        i++;
        picked = null;
      });
      _start();
    } else {
      _t?.cancel();
      Navigator.of(context).pushReplacementNamed('/result', arguments: score);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = qs[i];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: P.bg,
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(context).maybePop()),
        title: Text('سؤال ${i + 1} من ${qs.length}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: seconds < 6 ? P.pink.withValues(alpha: 0.2) : P.panel, borderRadius: BorderRadius.circular(99)),
                child: Text('$seconds ث', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: seconds < 6 ? P.pink : P.muted)),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(value: (i + 1) / qs.length, minHeight: 7, backgroundColor: P.panel, valueColor: const AlwaysStoppedAnimation<Color>(P.purple)),
          ),
          const SizedBox(height: 20),
          Text(q.q, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.5)),
          const SizedBox(height: 20),
          ...q.options.asMap().entries.map((e) {
            final idx = e.key;
            final chosen = picked == idx;
            final isRight = idx == q.correct;
            final revealed = picked != null;
            Color border = P.line;
            Color fill = P.panel;
            if (revealed && isRight) {
              border = P.teal;
              fill = P.teal.withValues(alpha: 0.14);
            } else if (revealed && chosen && !isRight) {
              border = P.pink;
              fill = P.pink.withValues(alpha: 0.14);
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: picked != null
                    ? null
                    : () {
                        setState(() {
                          picked = idx;
                          if (isRight) score++;
                        });
                      },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
                  child: Row(
                    children: [
                      Expanded(child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
                      if (revealed && isRight) const Icon(Icons.check_circle_rounded, color: P.teal, size: 20),
                      if (revealed && chosen && !isRight) const Icon(Icons.cancel_rounded, color: P.pink, size: 20),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 10),
          if (picked != null)
            SizedBox(
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: P.purple, foregroundColor: const Color(0xFF06101C), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: _next,
                child: Text(i == qs.length - 1 ? 'شوف النتيجة' : 'السؤال اللي بعده', style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
        ],
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final score = (ModalRoute.of(context)?.settings.arguments as int?) ?? 4;
    final total = kSets.first.questions.length;
    final pct = score / total;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
          children: [
            Center(
              child: SizedBox(
                width: 180,
                height: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 180,
                      height: 180,
                      child: CircularProgressIndicator(value: pct, strokeWidth: 12, backgroundColor: P.panel, valueColor: AlwaysStoppedAnimation<Color>(pct >= 0.7 ? P.teal : P.amber)),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('$score/$total', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                        Text('${(pct * 100).round()}%', style: const TextStyle(color: P.muted, fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                pct >= 0.8 ? 'ممتاز! 🎉' : pct >= 0.5 ? 'كويس، تقدر أحسن' : 'محتاج مراجعة',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 6),
            Center(child: Text('جاوبت $score إجابة صح من $total', style: const TextStyle(color: P.muted))),
            const SizedBox(height: 24),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('مراجعة سريعة', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 10),
                  ...kSets.first.questions.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_outline_rounded, size: 16, color: P.teal),
                            const SizedBox(width: 8),
                            Expanded(child: Text(e.q, style: const TextStyle(color: P.muted, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      )),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: P.purple, foregroundColor: const Color(0xFF06101C), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: () async {
                  final saved = await Backend.load('ikhtibar');
                  final prevBest = (saved?['best'] as num?)?.toInt() ?? 0;
                  if (score > prevBest) await Backend.save('ikhtibar', {'best': score});
                  if (context.mounted) Navigator.of(context).pushReplacementNamed('/');
                },
                child: const Text('رجوع للرئيسية', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
