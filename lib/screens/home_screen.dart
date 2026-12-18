import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../services/audio_service.dart';
import 'card_game_screen.dart';
import 'wheel_game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _audio = AudioService.instance;

  Future<void> _addPlayer() async {
    final pageContext = context;
    final name = await showDialog<String>(
      context: pageContext,
      builder: (_) => const _AddPlayerDialog(),
    );

    if (!pageContext.mounted || name == null) return;
    final added = await pageContext.read<GameProvider>().addPlayer(name);
    if (!pageContext.mounted || added) return;
    ScaffoldMessenger.of(pageContext).showSnackBar(
      const SnackBar(content: Text('ຊື່ວ່າງ ຫຼື ມີຊື່ນີ້ແລ້ວ')),
    );
  }

  Future<void> _toggleOrientation(Orientation current) async {
    final orientations = current == Orientation.landscape
        ? const [DeviceOrientation.portraitUp]
        : const [
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
          ];
    try {
      await SystemChrome.setPreferredOrientations(orientations);
    } on PlatformException {
      // Keep the current layout if the platform cannot change orientation.
    } on UnsupportedError {
      // Web and desktop may not expose orientation control.
    }
  }

  Future<void> _toggleMute() async {
    await _audio.setMuted(!_audio.isMuted);
    if (mounted) setState(() {});
  }

  void _openGame(BuildContext context, Widget page) {
    if (!context.read<GameProvider>().canStartGame) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ກະລຸນາເພີ່ມຊື່ຜູ້ຫຼິ້ນຢ່າງໜ້ອຍ 2 ຄົນກ່ອນ!'),
        ),
      );
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFF1A0F0A),
      body: OrientationBuilder(
        builder: (context, orientation) => orientation == Orientation.portrait
            ? _buildPortrait(context, game)
            : _buildLandscape(context, game),
      ),
    );
  }

  Widget _buildLandscape(BuildContext context, GameProvider game) =>
      LayoutBuilder(builder: (context, bounds) {
        final w = math.min(bounds.maxWidth, bounds.maxHeight * 16 / 9);
        final h = w * 9 / 16;
        return Center(
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset(
                'assets/images/home_bg.png',
                fit: BoxFit.fill,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/images/table_bg.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const ColoredBox(color: Color(0xFF302014)),
                ),
              ),
              Positioned(
                top: h * .025,
                left: w * .022,
                width: w * .052,
                height: h * .09,
                child: _OrientationButton(
                  icon: Icons.screen_rotation_rounded,
                  onTap: () => _toggleOrientation(Orientation.landscape),
                ),
              ),
              Positioned(
                top: h * .032,
                right: w * .022,
                width: w * .052,
                height: h * .088,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _toggleMute,
                  child: ColoredBox(
                    color: Colors.transparent,
                    child: _audio.isMuted
                        ? const CustomPaint(painter: _MuteSlashPainter())
                        : const SizedBox.expand(),
                  ),
                ),
              ),
              Positioned(
                top: h * .308,
                left: w * .218,
                width: w * .274,
                height: h * .165,
                child: _DrinkModeFrame(
                  mode: DrinkMode.chill,
                  selected: game.drinkMode == DrinkMode.chill,
                  color: const Color(0xFFFFB300),
                  icon: Icons.local_bar_rounded,
                  title: 'ໂໝດຊິວໆ',
                  subtitle: 'ດື່ມໜ້ອຍ ສຳຫຼັບຄົນຄໍອ່ອນ',
                  tag: 'CHILL',
                  canvasWidth: w,
                ),
              ),
              Positioned(
                top: h * .308,
                left: w * .508,
                width: w * .274,
                height: h * .165,
                child: _DrinkModeFrame(
                  mode: DrinkMode.hardcore,
                  selected: game.drinkMode == DrinkMode.hardcore,
                  color: const Color(0xFFFF1744),
                  icon: Icons.local_fire_department_rounded,
                  title: 'ໂໝດເມົາຈັດ',
                  subtitle: 'ຈັດໜັກຈັດເຕັມ ',
                  tag: 'HARDCORE',
                  canvasWidth: w,
                ),
              ),
              Positioned(
                top: h * .562,
                left: w * .212,
                width: w * .576,
                height: h * .172,
                child: _PlayersFrame(
                  players: game.players,
                  onAdd: _addPlayer,
                  onRemove: game.removePlayer,
                ),
              ),
              Positioned(
                top: h * .775,
                left: w * .208,
                width: w * .284,
                height: h * .162,
                child: _GameFrame(
                  icon: Icons.style_rounded,
                  title: '1. ເປີດໄພ້ສັ່ງການ',
                  subtitle: 'ເປີດໄພ້, ທ້າທາຍ, ວັດດວງ',
                  tag: 'START',
                  canvasWidth: w,
                  onTap: () => _openGame(context, const CardGameScreen()),
                ),
              ),
              Positioned(
                top: h * .775,
                left: w * .508,
                width: w * .284,
                height: h * .162,
                child: _GameFrame(
                  icon: Icons.casino_rounded,
                  title: '2. ວົງລໍ້ຫັນສາ ຫັນໄປຫັນມາໝູ່ຫຼັບ',
                  subtitle: 'ໝຸນວົງລໍ້ສຸ່ມພາລະກິດ & ຄົນດື່ມ',
                  tag: 'SPIN',
                  canvasWidth: w,
                  onTap: () => _openGame(context, const WheelGameScreen()),
                ),
              ),
            ]),
          ),
        );
      });

  Widget _buildPortrait(BuildContext context, GameProvider game) {
    return LayoutBuilder(builder: (context, bounds) {
      final w = bounds.maxWidth;
      final h = bounds.maxHeight;
      return Stack(fit: StackFit.expand, children: [
        SizedBox.expand(
          child: Image.asset(
            'assets/images/home_bg_portrait.jpg',
            fit: BoxFit.fill,
            errorBuilder: (_, __, ___) => Image.asset(
              'assets/images/table_bg_portrait.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: Color(0xFF24180F),
              ),
            ),
          ),
        ),
        Positioned(
          left: w * .03,
          top: h * .02,
          width: w * .10,
          height: h * .055,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _toggleOrientation(Orientation.portrait),
            child: const Center(
              child: Icon(
                Icons.screen_rotation_rounded,
                color: Color(0xFFFFE082),
                size: 25,
                shadows: [Shadow(color: Colors.black, blurRadius: 5)],
              ),
            ),
          ),
        ),
        Positioned(
          top: h * .02,
          right: w * .03,
          width: w * .10,
          height: h * .055,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggleMute,
            child: ColoredBox(
              color: Colors.transparent,
              child: _audio.isMuted
                  ? const CustomPaint(painter: _MuteSlashPainter())
                  : const SizedBox.expand(),
            ),
          ),
        ),
        Positioned(
          left: w * .165,
          top: h * .358,
          width: w * .317,
          height: h * .132,
          child: _PortraitModeCard(
            title: 'ໂໝດຊິວໆ',
            subtitle: 'ສຳຫຼັບຄົນຄໍອ່ອນ',
            icon: Icons.local_bar_rounded,
            color: const Color(0xFFFFB300),
            selected: game.drinkMode == DrinkMode.chill,
            onTap: () =>
                context.read<GameProvider>().setDrinkMode(DrinkMode.chill),
          ),
        ),
        Positioned(
          left: w * .518,
          top: h * .358,
          width: w * .317,
          height: h * .132,
          child: _PortraitModeCard(
            title: 'ໂໝດເມົາຈັດ',
            subtitle: 'ຈັດໜັກ ດື່ມໝົດຈອກ',
            icon: Icons.local_fire_department_rounded,
            color: const Color(0xFFFF5252),
            selected: game.drinkMode == DrinkMode.hardcore,
            onTap: () =>
                context.read<GameProvider>().setDrinkMode(DrinkMode.hardcore),
          ),
        ),
        Positioned(
          left: w * .135,
          top: h * .565,
          width: w * .73,
          height: h * .127,
          child: _PortraitPlayersOverlay(
            players: game.players,
            onAdd: _addPlayer,
            onRemove: game.removePlayer,
          ),
        ),
        Positioned(
          left: w * .135,
          top: h * .720,
          width: w * .348,
          height: h * .115,
          child: _PortraitGameHitbox(
            icon: Icons.style_rounded,
            title: '1. ເປີດໄພ້ສັ່ງການ',
            onTap: () => _openGame(context, const CardGameScreen()),
          ),
        ),
        Positioned(
          left: w * .517,
          top: h * .720,
          width: w * .348,
          height: h * .115,
          child: _PortraitGameHitbox(
            icon: Icons.casino_rounded,
            title: '2. ວົງລໍ້ສຸ່ມຄົນດື່ມ',
            onTap: () => _openGame(context, const WheelGameScreen()),
          ),
        ),
      ]);
    });
  }
}

class _AddPlayerDialog extends StatefulWidget {
  const _AddPlayerDialog();

  @override
  State<_AddPlayerDialog> createState() => _AddPlayerDialogState();
}

class _AddPlayerDialogState extends State<_AddPlayerDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: const Color(0xFF21160F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFFFD54F)),
        ),
        title: const Text('ເພີ່ມຜູ້ຫຼິ້ນ', textAlign: TextAlign.center),
        content: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                hintText: 'ໃສ່ຊື່ຜູ້ຫຼິ້ນ...',
                prefixIcon: Icon(Icons.person_add_alt_1_rounded),
              ),
            ),
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ຍົກເລີກ'),
          ),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.add_rounded),
            label: const Text('ເພີ່ມ'),
          ),
        ],
      );
}

class _DrinkModeFrame extends StatelessWidget {
  const _DrinkModeFrame(
      {required this.mode,
      required this.selected,
      required this.color,
      required this.icon,
      required this.title,
      required this.subtitle,
      required this.tag,
      required this.canvasWidth});
  final DrinkMode mode;
  final bool selected;
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final String tag;
  final double canvasWidth;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.read<GameProvider>().setDrinkMode(mode),
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: selected ? color : Colors.transparent, width: 2.5),
              boxShadow: selected
                  ? [
                      BoxShadow(
                          color: color.withValues(alpha: .32), blurRadius: 8)
                    ]
                  : null,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, color: color, size: 27),
                const SizedBox(width: 6),
                Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w900,
                              fontSize: canvasWidth * .018)),
                      Text(subtitle,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: canvasWidth * .011)),
                    ]),
                const SizedBox(width: 5),
                _SmallTag(tag, color: color),
              ]),
            ),
          ),
        ),
      );
}

class _PlayersFrame extends StatelessWidget {
  const _PlayersFrame(
      {required this.players, required this.onAdd, required this.onRemove});
  final List<String> players;
  final VoidCallback onAdd;
  final Future<void> Function(int) onRemove;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(children: [
          SizedBox(
            width: 100,
            height: 36,
            child: ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const FittedBox(child: Text('ເພີ່ມ')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFB300),
                foregroundColor: const Color(0xFF2B1705),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: players.isEmpty
                ? const Text('* ຕ້ອງມີຜູ້ຫຼິ້ນຢ່າງໜ້ອຍ 2 ຄົນ',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFFFD180), fontSize: 10))
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: players.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 5),
                    itemBuilder: (context, index) => _PlayerPill(
                        name: players[index], onDelete: () => onRemove(index)),
                  ),
          ),
        ]),
      );
}

class _PlayerPill extends StatelessWidget {
  const _PlayerPill({required this.name, required this.onDelete});
  final String name;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.only(left: 6, right: 2),
        decoration: BoxDecoration(
            color: const Color(0xDD24170E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFFD166))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.person_rounded, size: 13, color: Color(0xFFFFD166)),
          const SizedBox(width: 3),
          ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 68),
              child: Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold))),
          InkWell(
              onTap: onDelete,
              child: const Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(Icons.close_rounded,
                      size: 12, color: Color(0xFFFFD166)))),
        ]),
      );
}

class _GameFrame extends StatelessWidget {
  const _GameFrame(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.tag,
      required this.canvasWidth,
      required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final String tag;
  final double canvasWidth;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            color: Colors.transparent,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon,
                    color: const Color(0xFFFFF0C2), size: canvasWidth * .031),
                const SizedBox(width: 6),
                Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: canvasWidth * .017,
                              fontWeight: FontWeight.w900,
                              shadows: const [
                                Shadow(color: Colors.black87, blurRadius: 4)
                              ])),
                      Text(subtitle,
                          style: TextStyle(
                              color: Colors.white70,
                              fontSize: canvasWidth * .0105,
                              shadows: const [
                                Shadow(color: Colors.black87, blurRadius: 3)
                              ])),
                    ]),
                const SizedBox(width: 6),
                _SmallTag(tag, color: const Color(0xFFFFE082)),
              ]),
            ),
          ),
        ),
      );
}

class _SmallTag extends StatelessWidget {
  const _SmallTag(this.text, {required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color)),
      child: Text(text,
          style: TextStyle(
              color: color,
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: .5)));
}

class _MuteSlashPainter extends CustomPainter {
  const _MuteSlashPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFF5252)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * .25, size.height * .75),
        Offset(size.width * .75, size.height * .25), paint);
  }

  @override
  bool shouldRepaint(covariant _MuteSlashPainter oldDelegate) => false;
}

class _OrientationButton extends StatelessWidget {
  const _OrientationButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xCC21160F),
        shape: const CircleBorder(
          side: BorderSide(color: Color(0xFFFFD54F), width: 1.3),
        ),
        child: IconButton(
          tooltip: 'ປ່ຽນແນວຈໍ',
          onPressed: onTap,
          icon: Icon(icon, color: const Color(0xFFFFE082)),
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
        ),
      );
}

class _PortraitModeCard extends StatelessWidget {
  const _PortraitModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color:
                    selected ? color.withValues(alpha: .9) : Colors.transparent,
                width: 2,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                          color: color.withValues(alpha: .28), blurRadius: 12)
                    ]
                  : null,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 34, color: color),
                    const SizedBox(height: 5),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        shadows: const [
                          Shadow(color: Colors.black, blurRadius: 4),
                        ],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _PortraitPlayersOverlay extends StatelessWidget {
  const _PortraitPlayersOverlay({
    required this.players,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> players;
  final VoidCallback onAdd;
  final Future<void> Function(int) onRemove;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            SizedBox(
              width: math.min(132.0, constraints.maxWidth * .43),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  onTap: onAdd,
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0x662A1208),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFFFD166)),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_rounded,
                              color: Color(0xFFFFD166), size: 18),
                          SizedBox(width: 3),
                          Text(
                            'ເພີ່ມຜູ້ຫຼິ້ນ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: players.isEmpty
                  ? const Text(
                      'ຕ້ອງມີຜູ້ຫຼິ້ນ 2 ຄົນ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFFFE082),
                        fontSize: 11,
                        shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                      ),
                    )
                  : SingleChildScrollView(
                      child: Wrap(
                        spacing: 5,
                        runSpacing: 5,
                        alignment: WrapAlignment.center,
                        children: [
                          for (var i = 0; i < players.length; i++)
                            _PlayerPill(
                              name: players[i],
                              onDelete: () => onRemove(i),
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      );
}

class _PortraitGameHitbox extends StatelessWidget {
  const _PortraitGameHitbox({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: const Color(0xFFFFF0C2), size: 31),
                  const SizedBox(height: 3),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black, blurRadius: 5)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
