import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/game_data.dart';
import '../models/card_item.dart';
import '../providers/game_provider.dart';
import '../services/audio_service.dart';

class CardGameScreen extends StatefulWidget {
  const CardGameScreen({super.key});

  @override
  State<CardGameScreen> createState() => _CardGameScreenState();
}

class _CardGameScreenState extends State<CardGameScreen>
    with SingleTickerProviderStateMixin {
  final AudioService _audio = AudioService.instance;
  final Random _random = Random();
  late final AnimationController _flipController;
  late List<int> _deck;
  CardItem? _currentCard;
  String? _targetPlayer;
  int _playerCursor = 0;
  int? _lastTargetIndex;
  int _consecutiveTarget = 0;
  bool _reshuffledNotice = false;
  bool _isFaceDown = true;
  bool _isVoiceEnabled = true;

  @override
  void initState() {
    super.initState();
    _deck = List<int>.generate(GameData.partyCards.length, (i) => i)
      ..shuffle(_random);
    _flipController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
  }

  @override
  void dispose() {
    _flipController.dispose();
    _audio.stopAll();
    super.dispose();
  }

  Future<void> _speakCard() async {
    await _audio.stopVoice();
    final card = _currentCard;
    if (!_isVoiceEnabled || card == null) return;
    await _audio.playVoice(card.voiceAsset);
  }

  Future<void> _toggleVoice() async {
    setState(() => _isVoiceEnabled = !_isVoiceEnabled);
    if (_isVoiceEnabled) {
      await _speakCard();
    } else {
      await _audio.stopVoice();
    }
  }

  Future<void> _drawCard() async {
    if (_deck.isEmpty) {
      _deck = List<int>.generate(GameData.partyCards.length, (i) => i)
        ..shuffle(_random);
      _reshuffledNotice = true;
    }
    final card = GameData.partyCards[_deck.removeLast()];
    final players = context.read<GameProvider>().players;
    String? target;
    if (card.targetsSinglePlayer && players.isNotEmpty) {
      var picked = _playerCursor % players.length;
      if (players.length > 1 &&
          _consecutiveTarget >= 2 &&
          picked == _lastTargetIndex) {
        picked = (picked + 1) % players.length;
        _playerCursor = picked;
      }
      target = players[picked];
      _consecutiveTarget =
          picked == _lastTargetIndex ? _consecutiveTarget + 1 : 1;
      _lastTargetIndex = picked;
      _playerCursor = (picked + 1) % players.length;
    }
    setState(() {
      _currentCard = card;
      _targetPlayer = target;
      _isFaceDown = false;
    });
    _flipController.forward(from: 0);
    await _audio.playSfx('card_flip.mp3');
    await _speakCard();
    if (_reshuffledNotice && mounted) {
      _reshuffledNotice = false;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ໝົດກອງໄພ້ແລ້ວ! ສັບໄພ້ໃໝ່...')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;
    final players = game.players;
    final card = _currentCard;
    final accent = game.drinkMode == DrinkMode.chill
        ? const Color(0xFFFF9800)
        : const Color(0xFFFF1744);
    final modeLabel =
        game.drinkMode == DrinkMode.chill ? 'ໂໝດຊິວໆ' : 'ໂໝດເມົາຈັດ';
    final leftCount = (players.length / 2).ceil();
    final leftPlayers = players.take(leftCount).toList();
    final rightPlayers = players.skip(leftCount).toList();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: isPortrait ? 56 : 42,
        backgroundColor: const Color(0xCC24170E),
        elevation: 0,
        title: Text(
          'ເປີດໄພ້ສັ່ງການ',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isPortrait ? 15 : 20,
            fontWeight: FontWeight.bold,
            shadows: const [Shadow(color: Colors.black, blurRadius: 8)],
          ),
        ),
        actions: [
          _ModeBadge(label: modeLabel, color: accent),
          if (!isPortrait)
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                    child: Text(
                        'ເຫຼືອ ${_deck.length}/${GameData.partyCards.length}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)))),
          IconButton(
              tooltip: _isVoiceEnabled ? 'ປິດສຽງ' : 'ເປີດສຽງ',
              iconSize: 28,
              onPressed: _toggleVoice,
              icon: Icon(
                  _isVoiceEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  color: _isVoiceEnabled ? Colors.amber : Colors.white54)),
        ],
      ),
      body: OrientationBuilder(builder: (context, orientation) {
        final portrait = orientation == Orientation.portrait;
        return Stack(fit: StackFit.expand, children: [
          _TableBackground(portrait: portrait),
          DecoratedBox(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                Colors.black.withValues(alpha: .35),
                Colors.black.withValues(alpha: .18),
                Colors.black.withValues(alpha: .55)
              ]))),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(10, portrait ? 8 : 4, 10, 8),
              child: portrait
                  ? Column(children: [
                      _ActivePlayerBanner(
                        card: card,
                        targetPlayer: _targetPlayer,
                        compact: false,
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final screenHeight =
                                MediaQuery.sizeOf(context).height;
                            final cardHeight = min(
                              constraints.maxHeight,
                              screenHeight * .54,
                            );
                            final cardWidth = min(
                              constraints.maxWidth * .88,
                              cardHeight * .72,
                            );
                            return Center(
                              child: SizedBox(
                                width: cardWidth,
                                child: _buildCard(card, game, accent),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 5),
                      SizedBox(
                        height: 48,
                        child: _PlayerStrip(
                            players: players, activePlayer: _targetPlayer),
                      ),
                      const SizedBox(height: 7),
                      _DrawCardButton(card: card, onPressed: _drawCard),
                    ])
                  : Column(children: [
                      _ActivePlayerBanner(
                        card: card,
                        targetPlayer: _targetPlayer,
                        compact: true,
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final sideWidth =
                                min(76.0, constraints.maxWidth * .16);
                            final screenWidth =
                                MediaQuery.sizeOf(context).width;
                            final screenHeight =
                                MediaQuery.sizeOf(context).height;
                            final cardHeight = min(
                              constraints.maxHeight,
                              screenHeight * .72,
                            );
                            final cardWidth = min(
                              min(screenWidth * .52,
                                  constraints.maxWidth * .75),
                              cardHeight * .72,
                            );
                            return Row(children: [
                              SizedBox(
                                width: sideWidth,
                                child: _PlayerColumn(
                                  players: leftPlayers,
                                  activePlayer: _targetPlayer,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Center(
                                  child: SizedBox(
                                    width: cardWidth,
                                    child: _buildCard(card, game, accent),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              SizedBox(
                                width: sideWidth,
                                child: _PlayerColumn(
                                  players: rightPlayers,
                                  activePlayer: _targetPlayer,
                                ),
                              ),
                            ]);
                          },
                        ),
                      ),
                      const SizedBox(height: 5),
                      _DrawCardButton(card: card, onPressed: _drawCard),
                    ]),
            ),
          ),
        ]);
      }),
    );
  }

  Widget _buildCard(CardItem? card, GameProvider game, Color accent) =>
      _FlipCard(
        controller: _flipController,
        card: card,
        aspectRatio: .72,
        penalty: card == null
            ? ''
            : game.drinkMode == DrinkMode.chill
                ? card.chillPenalty
                : card.hardcorePenalty,
        accent: accent,
        faceDown: _isFaceDown,
        onReplay: _speakCard,
      );
}

class _TableBackground extends StatelessWidget {
  const _TableBackground({required this.portrait});
  final bool portrait;

  @override
  Widget build(BuildContext context) => Image.asset(
      portrait
          ? 'assets/images/table_bg_portrait.jpg'
          : 'assets/images/table_bg.png',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const DecoratedBox(
              decoration: BoxDecoration(
                  gradient: RadialGradient(colors: [
            Color(0xFF59402B),
            Color(0xFF24180F),
            Color(0xFF100B08)
          ]))));
}

class _ModeBadge extends StatelessWidget {
  const _ModeBadge({required this.label, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Center(
      child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color)),
          child: Text(label,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.bold))));
}

class _ActivePlayerBanner extends StatelessWidget {
  const _ActivePlayerBanner({
    required this.card,
    required this.targetPlayer,
    this.compact = false,
  });
  final CardItem? card;
  final String? targetPlayer;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final text = card == null
        ? '🃏 ກົດປຸ່ມດ້ານລຸ່ມເພື່ອຈົ່ວໄພ້!'
        : card!.targetsSinglePlayer
            ? '👑 ຕາຂອງ: ${targetPlayer ?? '...'}'
            : '🔥 ທຸກຄົນໃນວົງ!';
    return Container(
        padding: EdgeInsets.symmetric(
            horizontal: compact ? 14 : 18, vertical: compact ? 4 : 9),
        decoration: BoxDecoration(
            color: const Color(0xDD302010),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFFFD56A), width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x99FFB300), blurRadius: 14)
            ]),
        child: Text(text,
            textAlign: TextAlign.center,
            style: compact
                ? const TextStyle(
                    color: Color(0xFFFFE8A3),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  )
                : const TextStyle(
                    color: Color(0xFFFFE8A3),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  )));
  }
}

class _PlayerColumn extends StatelessWidget {
  const _PlayerColumn({required this.players, required this.activePlayer});
  final List<String> players;
  final String? activePlayer;
  @override
  Widget build(BuildContext context) => ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: min(players.length, 5),
        itemBuilder: (context, index) {
          final player = players[index];
          final active = player == activePlayer;
          return Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
              decoration: BoxDecoration(
                  color: const Color(0xFFE66C2C),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: active ? const Color(0xFFFFE082) : Colors.white24,
                      width: active ? 2.5 : 1),
                  boxShadow: active
                      ? const [
                          BoxShadow(color: Color(0xCCFFD54F), blurRadius: 14)
                        ]
                      : null),
              child: Column(children: [
                Text(player,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
                const SizedBox(height: 4),
                const Text('🛡️ ປົກກະຕິ',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 9))
              ]));
        },
      );
}

class _PlayerStrip extends StatelessWidget {
  const _PlayerStrip({required this.players, required this.activePlayer});

  final List<String> players;
  final String? activePlayer;

  @override
  Widget build(BuildContext context) => ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        itemCount: players.length,
        separatorBuilder: (_, __) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final player = players[index];
          final active = player == activePlayer;
          return Container(
            alignment: Alignment.center,
            constraints: const BoxConstraints(maxWidth: 128),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: active ? const Color(0xDD805116) : const Color(0xBB24170E),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: active ? const Color(0xFFFFE082) : Colors.white30,
                width: active ? 2 : 1,
              ),
            ),
            child: Text(
              player,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? const Color(0xFFFFE082) : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          );
        },
      );
}

class _DrawCardButton extends StatelessWidget {
  const _DrawCardButton({required this.card, required this.onPressed});

  final CardItem? card;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Center(
        child: Material(
          color: Colors.black.withValues(alpha: .4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: BorderSide(
              color: const Color(0xFFFFD54F).withValues(alpha: .8),
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.style_rounded,
                      color: Color(0xFFFFE082), size: 21),
                  const SizedBox(width: 9),
                  Text(
                    card == null ? '🃏 ຈົ່ວໄພ້ໃບທຳອິດ' : '🃏 ຈົ່ວໄພ້ໃບຕໍ່ໄປ',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _FlipCard extends StatelessWidget {
  const _FlipCard(
      {required this.controller,
      required this.card,
      required this.aspectRatio,
      required this.penalty,
      required this.accent,
      required this.faceDown,
      required this.onReplay});
  final AnimationController controller;
  final CardItem? card;
  final double aspectRatio;
  final String penalty;
  final Color accent;
  final bool faceDown;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final value = controller.value;
        final showFront = !faceDown && value > .5;
        final angle = faceDown ? 0.0 : pi * value;
        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(angle);
        final face = showFront
            ? Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(pi),
                child: _CardFront(
                  card: card!,
                  penalty: penalty,
                  accent: accent,
                  onReplay: onReplay,
                ),
              )
            : const _CardBack();
        return Transform(
            transform: matrix,
            alignment: Alignment.center,
            child: AspectRatio(aspectRatio: aspectRatio, child: face));
      });
}

class _CardBack extends StatelessWidget {
  const _CardBack();
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          'assets/images/card_back.png',
          fit: BoxFit.fill,
          errorBuilder: (_, __, ___) => const _FallbackCard(isBack: true),
        ),
      );
}

class _CardFront extends StatelessWidget {
  const _CardFront(
      {required this.card,
      required this.penalty,
      required this.accent,
      required this.onReplay});
  final CardItem card;
  final String penalty;
  final Color accent;
  final VoidCallback onReplay;
  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(fit: StackFit.expand, children: [
              Image.asset('assets/images/card_front.png',
                  fit: BoxFit.fill,
                  errorBuilder: (_, __, ___) =>
                      const _FallbackCard(isBack: false)),
              Positioned(
                  left: constraints.maxWidth * .30,
                  right: constraints.maxWidth * .30,
                  top: constraints.maxHeight * .068,
                  height: constraints.maxHeight * .055,
                  child: Center(
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(card.category,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Color(0xFF2B1100),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14))))),
              Positioned(
                left: constraints.maxWidth * .10,
                right: constraints.maxWidth * .10,
                top: constraints.maxHeight * .18,
                bottom: constraints.maxHeight * .22,
                child: LayoutBuilder(
                  builder: (context, textConstraints) {
                    final textWidth = (textConstraints.maxWidth - 32)
                        .clamp(0.0, double.infinity)
                        .toDouble();
                    return Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: ConstrainedBox(
                                  constraints:
                                      BoxConstraints(maxWidth: textWidth),
                                  child: Text(
                                    card.prompt,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      height: 1.35,
                                      shadows: [
                                        Shadow(
                                            color: Colors.black, blurRadius: 5),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                  tooltip: 'ຟັງສຽງ',
                  visualDensity: VisualDensity.compact,
                  constraints:
                      const BoxConstraints.tightFor(width: 42, height: 42),
                  padding: EdgeInsets.zero,
                  onPressed: onReplay,
                  icon:
                      const Icon(Icons.volume_up_rounded, color: Colors.white),
                ),
              ),
              Positioned(
                  left: constraints.maxWidth * .15,
                  right: constraints.maxWidth * .15,
                  bottom: constraints.maxHeight * .055,
                  height: constraints.maxHeight * .085,
                  child: Center(
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('ໂທດ: $penalty',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Color(0xFFFFE082),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  shadows: [
                                    Shadow(color: Colors.black, blurRadius: 5),
                                    Shadow(
                                        color: Color(0xFF4A1909), blurRadius: 2)
                                  ]))))),
            ]));
      });
}

class _FallbackCard extends StatelessWidget {
  const _FallbackCard({required this.isBack});
  final bool isBack;
  @override
  Widget build(BuildContext context) => Container(
      decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: isBack
                  ? const [Color(0xFF591923), Color(0xFF210B12)]
                  : const [
                      Color(0xFF7A1925),
                      Color(0xFF3A0C15),
                      Color(0xFF741725)
                    ]),
          border: Border.all(color: const Color(0xFFD7AF55), width: 5),
          borderRadius: BorderRadius.circular(18)),
      child: Center(
          child: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  border:
                      Border.all(color: const Color(0xAAE7C76A), width: 1.5),
                  borderRadius: BorderRadius.circular(12)),
              child: isBack
                  ? const Center(
                      child: Icon(Icons.local_bar,
                          color: Color(0xFFFFD66B), size: 46))
                  : const SizedBox.expand())));
}
