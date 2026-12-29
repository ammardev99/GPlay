/// Data describing a knife skin / type.
class KnifeModel {
  final String id;
  final String assetPath;
  final String displayName;

  /// Rendered size in game-world pixels. Should match the sprite's aspect ratio.
  final double width;
  final double height;

  const KnifeModel({
    required this.id,
    required this.assetPath,
    required this.displayName,
    this.width = 24.0,
    this.height = 80.0,
  });

  /// Asset paths are relative to the `assets/` folder root.
  /// Adjust the prefix if your pubspec registers assets differently.
  static const KnifeModel classic = KnifeModel(
    id: 'classic',
    assetPath: 'games/knife_hit/images/knives/knife_01.png',
    displayName: 'Classic',
  );

  static const KnifeModel modern = KnifeModel(
    id: 'modern',
    assetPath: 'games/knife_hit/images/knives/knife_02.png',
    displayName: 'Modern',
  );

  static const List<KnifeModel> all = [classic, modern];

  KnifeModel copyWith({
    String? id,
    String? assetPath,
    String? displayName,
    double? width,
    double? height,
  }) {
    return KnifeModel(
      id: id ?? this.id,
      assetPath: assetPath ?? this.assetPath,
      displayName: displayName ?? this.displayName,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }
}