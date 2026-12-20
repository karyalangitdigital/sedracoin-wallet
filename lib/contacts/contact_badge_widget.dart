import 'package:material_ui/material_ui.dart';

enum SedraBadgeType {
  miningPool,
  exchange,
  official,
  community,
  personal,
}

class SedraBadgeInfo {
  final SedraBadgeType type;
  final String label;
  final IconData icon;
  final Color color;

  const SedraBadgeInfo({
    required this.type,
    required this.label,
    required this.icon,
    required this.color,
  });
}

class ContactBadgeResolver {
  static SedraBadgeInfo resolve(String address, String name) {
    final lowerName = name.toLowerCase();
    final lowerAddress = address.toLowerCase();

    // Check Official / Dev
    if (lowerName.contains('sedra dev') ||
        lowerName.contains('sedra team') ||
        lowerName.contains('treasury') ||
        lowerAddress.contains('sedra:qqofficial') ||
        lowerAddress.contains('sedra:qqdev')) {
      return const SedraBadgeInfo(
        type: SedraBadgeType.official,
        label: 'Official',
        icon: Icons.verified_rounded,
        color: Color(0xFF007AFF), // Apple Blue
      );
    }

    // Check Mining Pools
    if (lowerName.contains('pool') ||
        lowerName.contains('woolypooly') ||
        lowerName.contains('herominers') ||
        lowerName.contains('mining') ||
        lowerName.contains('miner')) {
      return const SedraBadgeInfo(
        type: SedraBadgeType.miningPool,
        label: 'Mining Pool',
        icon: Icons.speed_rounded,
        color: Color(0xFFFF9500), // Apple Orange
      );
    }

    // Check Exchanges
    if (lowerName.contains('exchange') ||
        lowerName.contains('mexc') ||
        lowerName.contains('tradeogre') ||
        lowerName.contains('coinex') ||
        lowerName.contains('gate') ||
        lowerName.contains('ascendex') ||
        lowerName.contains('cex')) {
      return const SedraBadgeInfo(
        type: SedraBadgeType.exchange,
        label: 'Exchange',
        icon: Icons.account_balance_rounded,
        color: Color(0xFF34C759), // Apple Green
      );
    }

    // Check Community
    if (lowerName.contains('community') ||
        lowerName.contains('faucet') ||
        lowerName.contains('bot') ||
        lowerName.contains('donation')) {
      return const SedraBadgeInfo(
        type: SedraBadgeType.community,
        label: 'Community',
        icon: Icons.favorite_rounded,
        color: Color(0xFFAF52DE), // Apple Purple
      );
    }

    return const SedraBadgeInfo(
      type: SedraBadgeType.personal,
      label: 'Verified',
      icon: Icons.person_rounded,
      color: Color(0xFF8E8E93), // Apple Gray
    );
  }
}

class ContactAvatarWidget extends StatelessWidget {
  final String address;
  final String name;
  final double size;

  const ContactAvatarWidget({
    super.key,
    required this.address,
    required this.name,
    this.size = 44,
  });

  Color _generateColor(String input) {
    int hash = 0;
    for (int i = 0; i < input.length; i++) {
      hash = input.codeUnitAt(i) + ((hash << 5) - hash);
    }
    final hue = (hash % 360).abs().toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.65, 0.55).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final badge = ContactBadgeResolver.resolve(address, name);
    final bgColor = _generateColor(address);
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  bgColor,
                  bgColor.withValues(alpha: 0.75),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: bgColor.withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                initial,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: size * 0.45,
                ),
              ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: badge.color,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  badge.icon,
                  size: size * 0.28,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ContactBadgePill extends StatelessWidget {
  final SedraBadgeInfo badge;

  const ContactBadgePill({
    super.key,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: badge.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: badge.color.withValues(alpha: 0.4),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badge.icon,
            size: 11,
            color: badge.color,
          ),
          const SizedBox(width: 3),
          Text(
            badge.label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: badge.color,
            ),
          ),
        ],
      ),
    );
  }
}
