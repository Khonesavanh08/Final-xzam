import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../services/audio_service.dart';
import '../widgets/big_button.dart';

class WheelGameScreen extends StatefulWidget {
  const WheelGameScreen({super.key});

  @override
  State<WheelGameScreen> createState() => _WheelGameScreenState();
}

class _WheelGameScreenState extends State<WheelGameScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> bonusMissions = [
    'ເຮັດໜ້າຕະຫຼົກຄ້າງໄວ້ 5 ວິນາທີ ຫ້າມຫົວ!',
    'ບອກຊື່ແຟນເກົ່າ ຫຼື ຄົນທີ່ແອບມັກລ່າສຸດພາຍໃນ 3 ວິນາທີ',
    'ເຕັ້ນທ່າສຸດມັນ 5 ວິນາທີ',
    'ຊົມຄົນທາງຂວາມື 3 ຢ່າງພາຍໃນ 5 ວິນາທີ',
    'ເຮັດສຽງສັດ 1 ຊະນິດໃຫ້ຄົນໃນວົງທາຍຖືກ',
    'ຢືນຂາດຽວຊົງຕົວໃຫ້ໄດ້ 10 ວິນາທີ',
    'ເປີດຮູບລ່າສຸດໃນໂທລະສັບໃຫ້ໝູ່ເບິ່ງ',
    'ຮ້ອງເພງທ່ອນຮຸກ 1 ເພງໃຫ້ໝູ່ຟັງ',
    'ເວົ້າລິ້ນພັນ 3 ຮອບຕິດກັນໂດຍບໍ່ຜິດ',
    'ເຮັດທ່າຄືກຳລັງຂາຍເຂົ້າຈີ່ 10 ວິນາທີ',
    'ບອກຊື່ແຂວງໃນລາວ 5 ແຂວງພາຍໃນ 5 ວິນາທີ',
    'ເວົ້າຄຳວ່າ “ຕຳໝາກຫຸ່ງ” ໃຫ້ໄດ້ 5 ຄັ້ງໄວໆ',
    'ເຮັດທ່າຖ່າຍຮູບໂປຣໄຟລ໌ 3 ແບບ',
    'ບອກຂໍ້ດີຂອງຄົນທາງຊ້າຍ 2 ຢ່າງ',
    'ທຳທ່າດີໃຈຄືຖືກຫວຍໃຫ້ສົມຈິງ 5 ວິນາທີ',
    'ຮ້ອງເພງລຳວົງ 1 ທ່ອນ ພ້ອມປົບມືຕາມຈັງຫວະ',
    'ເຮັດທ່າສະແດງຕອນເຫັນບິນຄ່າອາຫານ',
    'ເວົ້າຄຳຊົມຕົນເອງ 3 ຢ່າງແບບຈິງຈັງ',
    'ເລົ່າເລື່ອງຕະຫຼົກສັ້ນໆໃຫ້ຄົນໃນວົງຫົວ',
    'ເຮັດທ່າເດີນແບບຮອບວົງ 5 ກ້າວ',
    'ຈື່ຊື່ທຸກຄົນໃນວົງແລ້ວເວົ້າຕາມລຳດັບ',
    'ທຳທ່າກຳລັງສັ່ງເຝີໃຫ້ໝູ່ຟັງຢ່າງລະອຽດ',
  ];

  static const List<String> _chillPenalties = [
    'ດື່ມ 1 ອຶກ',
    'ດື່ມ 2 ອຶກ',
    'ດື່ມ 1 ອຶກ ພ້ອມຊົນຈອກກັບຄົນທາງຊ້າຍ',
  ];
  static const List<String> _hardcorePenalties = [
    'ດື່ມໝົດຈອກດຽວນີ້ເລີຍ!',
    'ດື່ມ 2 ອຶກເຕັມໆ!',
    'ດື່ມໝົດຈອກ ແລ້ວໃຫ້ຄົນທາງຂວາຊົງຈອກໃໝ່ໃຫ້',
  ];

  final _random = Random();
  final _audio = AudioService.instance;
  late final AnimationController _spinController;
  late List<int> _missionQueue;
  List<String> _players = const [];
  double _rotation = 0;
  bool _spinning = false;

  @override
  void initState() {
    super.initState();
    _missionQueue = List<int>.generate(bonusMissions.length, (i) => i)
      ..shuffle(_random);
    _spinController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 4200));
  }

  @override
  void dispose() {
    _spinController.dispose();
    _audio.stopAll();
    super.dispose();
  }

  Future<void> _spin() async {
    if (_spinning) return;
    _players = context.read<GameProvider>().players;
    if (_players.isEmpty) return;
    setState(() => _spinning = true);
    await _audio.playSfx('drum_roll.mp3');

    final slice = 2 * pi / _players.length;
    final winnerIndex = _random.nextInt(_players.length);
    final targetAngle = -pi / 2 - (winnerIndex + 0.5) * slice;
    final current = _rotation % (2 * pi);
    var adjustment = (targetAngle - current) % (2 * pi);
    if (adjustment < 0) adjustment += 2 * pi;
    final end = _rotation + (6 * 2 * pi) + adjustment;
    final animation = Tween<double>(begin: _rotation, end: end).animate(
        CurvedAnimation(parent: _spinController, curve: Curves.easeOutCubic));
    void tick() => setState(() => _rotation = animation.value);
    animation.addListener(tick);
    await _spinController.forward(from: 0);
    animation.removeListener(tick);
    _spinController.reset();
    _rotation = end;
    if (!mounted) return;
    setState(() => _spinning = false);
    await _audio.playSfx('cheer.mp3');
    await _showMissionDialog(_players[winnerIndex]);
  }

  Future<void> _showMissionDialog(String selectedPlayer) async {
    if (_missionQueue.isEmpty) {
      _missionQueue = List<int>.generate(bonusMissions.length, (i) => i)
        ..shuffle(_random);
    }
    final mission = bonusMissions[_missionQueue.removeLast()];
    final mode = context.read<GameProvider>().drinkMode;
    final penalties =
        mode == DrinkMode.chill ? _chillPenalties : _hardcorePenalties;
    final penalty = penalties[_random.nextInt(penalties.length)];

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _MissionDialog(
        selectedPlayer: selectedPlayer,
        mission: mission,
        penalty: penalty,
        onSuccess: () async {
          await _audio.playSfx('cheer.mp3');
        },
        onFail: () async {
          await _audio.playSfx('laugh.mp3');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final players = context.watch<GameProvider>().players;
    final colors = List<Color>.generate(
        players.length,
        (i) => Color.lerp(const Color(0xFFFF9800), const Color(0xFFFF1744),
            players.isEmpty ? 0 : i / players.length)!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ວົງລໍ້ສຸ່ມຄົນດື່ມ'),
        backgroundColor: const Color(0xCC24170E),
      ),
      body: OrientationBuilder(builder: (context, orientation) {
        final shortestSide = MediaQuery.sizeOf(context).shortestSide;
        final portrait = orientation == Orientation.portrait;
        return Stack(fit: StackFit.expand, children: [
          Image.asset(
            portrait
                ? 'assets/images/table_bg_portrait.jpg'
                : 'assets/images/table_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0xFF59402B), Color(0xFF100B08)],
                ),
              ),
            ),
          ),
          const ColoredBox(color: Color(0x55000000)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                Text(
                  'ໃຜຈະໄດ້ພາລະກິດເສີມ?',
                  style: TextStyle(
                    fontSize: portrait ? 20 : 22,
                    fontWeight: FontWeight.bold,
                    shadows: const [Shadow(color: Colors.black, blurRadius: 5)],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: shortestSide * .9,
                        maxHeight: shortestSide * .9,
                      ),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Stack(alignment: Alignment.center, children: [
                          if (players.isEmpty)
                            const Text('ເພີ່ມຜູ້ຫຼິ້ນກ່ອນ',
                                style: TextStyle(fontSize: 22))
                          else
                            Transform.rotate(
                              angle: _rotation,
                              child: CustomPaint(
                                painter: _WheelPainter(
                                    players: players, colors: colors),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          const Positioned(
                            top: 0,
                            child: Icon(Icons.arrow_drop_down,
                                size: 56, color: Color(0xFFFF1744)),
                          ),
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: const Color(0xFF121212),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child:
                                const Icon(Icons.casino, color: Colors.white),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                BigButton(
                  label: 'ໝຸນວົງລໍ້!',
                  icon: Icons.casino,
                  onPressed: _spinning || players.isEmpty ? null : _spin,
                ),
              ]),
            ),
          ),
        ]);
      }),
    );
  }
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter({required this.players, required this.colors});
  final List<String> players;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (players.isEmpty) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 8;
    final slice = 2 * pi / players.length;
    for (var i = 0; i < players.length; i++) {
      final start = -pi / 2 + i * slice;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.fill;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start,
          slice, true, paint);
      canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          start,
          slice,
          true,
          Paint()
            ..color = Colors.white.withValues(alpha: .75)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
      final angle = start + slice / 2;
      final textPainter = TextPainter(
          text: TextSpan(
              text: players[i],
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 4)])),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          maxLines: 2,
          ellipsis: '…');
      textPainter.layout(maxWidth: radius * .55);
      canvas.save();
      canvas.translate(center.dx + cos(angle) * radius * .62,
          center.dy + sin(angle) * radius * .62);
      canvas.rotate(angle + pi / 2);
      textPainter.paint(
          canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
      canvas.restore();
    }
    canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4);
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) =>
      oldDelegate.players != players || oldDelegate.colors != colors;
}

class _MissionDialog extends StatefulWidget {
  const _MissionDialog(
      {required this.selectedPlayer,
      required this.mission,
      required this.penalty,
      required this.onSuccess,
      required this.onFail});
  final String selectedPlayer;
  final String mission;
  final String penalty;
  final Future<void> Function() onSuccess;
  final Future<void> Function() onFail;

  @override
  State<_MissionDialog> createState() => _MissionDialogState();
}

class _MissionDialogState extends State<_MissionDialog> {
  bool _failed = false;
  bool _succeeded = false;
  bool _busy = false;

  Future<void> _succeed() async {
    if (_busy) return;
    setState(() => _busy = true);
    await widget.onSuccess();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _succeeded = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _fail() async {
    if (_busy) return;
    setState(() => _busy = true);
    await widget.onFail();
    if (mounted) {
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _succeeded
              ? const Column(
                  key: ValueKey('success'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                      Text('🎉 ລອດຕົວໄປ!',
                          style: TextStyle(
                              color: Color(0xFF00E676),
                              fontSize: 25,
                              fontWeight: FontWeight.bold)),
                      SizedBox(height: 12),
                      Text('ບໍ່ຕ້ອງດື່ມ', style: TextStyle(fontSize: 20))
                    ])
              : _failed
                  ? Column(
                      key: const ValueKey('penalty'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                          const Text('💀 ພາລະກິດລົ້ມເຫຼວ! ບົດລົງໂທດຄື...',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Color(0xFFFF1744),
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 20),
                          Text(widget.penalty,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 24),
                          SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('ຕົກລົງ / ຫຼິ້ນຕໍ່')))
                        ])
                  : Column(
                      key: const ValueKey('mission'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFFF9800)
                                      .withValues(alpha: .2),
                                  borderRadius: BorderRadius.circular(30)),
                              child: const Text('🎯 ພາລະກິດເສີມ!',
                                  style: TextStyle(
                                      color: Color(0xFFFFB74D),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18))),
                          const SizedBox(height: 16),
                          Text('ຜູ້ໂຊກຮ້າຍ: ${widget.selectedPlayer}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          Text(widget.mission,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 24),
                          if (_busy)
                            const CircularProgressIndicator()
                          else
                            Column(children: [
                              SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF00E676),
                                          foregroundColor: Colors.black,
                                          minimumSize:
                                              const Size.fromHeight(56)),
                                      onPressed: _succeed,
                                      icon: const Icon(Icons.check_circle),
                                      label: const Text(
                                          '✅ ເຮັດສຳເລັດ (ລອດຕົວ!)',
                                          textAlign: TextAlign.center))),
                              const SizedBox(height: 10),
                              SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFFF1744),
                                          foregroundColor: Colors.white,
                                          minimumSize:
                                              const Size.fromHeight(56)),
                                      onPressed: _fail,
                                      icon: const Icon(Icons.cancel),
                                      label: const Text('❌ ເຮັດບໍ່ໄດ້ (ຮັບໂທດ)',
                                          textAlign: TextAlign.center)))
                            ])
                        ]),
        ),
      );
}
