class CardItem {
  const CardItem({
    required this.id,
    required this.category,
    required this.prompt,
    required this.chillPenalty,
    required this.hardcorePenalty,
    required this.targetsSinglePlayer,
  });

  final String id;
  final String category;
  final String prompt;
  final String chillPenalty;
  final String hardcorePenalty;
  final bool targetsSinglePlayer;

  String get voiceAsset => '$id.mp3';
}
