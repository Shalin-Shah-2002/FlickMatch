import 'package:flutter/material.dart';

class OnboardingColors {
  const OnboardingColors._();

  static const Color primaryText = Color(0xFF1D1F24);
  static const Color secondaryText = Color(0xFF4F4B52);
  static const Color mutedText = Color(0xFF5A565D);
  static const Color subtle = Color(0xFFCFCFD2);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  static const Color pageOneTop = Color(0xFFF4C8B7);
  static const Color pageOneBottom = Color(0xFFFBF0D8);
  static const Color pageNeutral = Color(0xFFF1EEF2);
  static const Color pageThreeTop = Color(0xFFEDE0D4);
  static const Color pageThreeBottom = Color(0xFFF5EDE5);

  static const Color phoneFrame = Color(0xFFFFFAF2);
  static const Color phoneBorder = Color(0xFFD8C8BC);
  static const Color cardBase = Color(0xFFF8F8F8);
  static const Color phoneSurface = Color(0xFFFFF8ED);
  static const Color heroShadow = Color(0x29000000);
  static const Color assistantCard = Color(0xFFF3BCD8);
  static const Color assistantAccent = Color(0xFFDE6F8C);
  static const Color iconStroke = Color(0x261D1F24);
  static const Color orbPeach = Color(0x5EFFF6E2);
  static const Color orbCream = Color(0x66FFF3D7);

  static const Color accentBlue = Color(0xFFC6D9F6);
  static const Color accentPink = Color(0xFFF2C0E3);
  static const Color accentYellow = Color(0xFFF6DB73);
  static const Color accentGreen = Color(0xFFC1D893);
  static const Color accentLavender = Color(0xFFD6C6F2);
}

class OnboardingSpacing {
  const OnboardingSpacing._();

  static const double pageHorizontal = 28;
  static const double topLarge = 62;
  static const double topMedium = 26;
  static const double brandBottom = 28;
  static const double artworkBottom = 34;
  static const double titleBottom = 18;
  static const double descriptionBottom = 28;
  static const double buttonBottom = 28;
  static const double indicatorGap = 10;
  static const double navHorizontal = 28;
}

class OnboardingRadius {
  const OnboardingRadius._();

  static const double button = 40;
  static const double phone = 42;
  static const double filmBadge = 56;
  static const double card = 24;
  static const double sideCard = 28;
}

class OnboardingSizing {
  const OnboardingSizing._();

  static const int pageCount = 3;
  static const double pageMaxWidth = 390;
  static const double nextButtonHeight = 56;
  static const double indicatorWidth = 10;
  static const double indicatorHeight = 10;
  static const double activeIndicatorWidth = 36;
  static const double artworkOneHeight = 470;
  static const double artworkTwoHeight = 490;
  static const double artworkThreeHeight = 500;
  static const double navIconSize = 34 / 2;
  static const double navIconHit = 36;
  static const double bubbleSize = 96;
  static const double bubbleIconSize = 21;
  static const double heroBadgeSize = 94;
  static const double heroPhoneIconSize = 240;
  static const double cardPhoneIconSize = 180;
  static const double cardWidth = 610 / 1.8;
  static const double cardHeight = 800 / 1.8;
  static const double sideCardWidth = 170;
  static const double sideCardHeight = 250;
  static const double watchlistPillRadius = 999;
  static const double cardPadding = 16;
  static const double ratingBorder = 3;
  static const double ratingBadgeOffsetTop = 82;
  static const double ratingBadgeOffsetRight = 24;
  static const double sideLeftOffset = -84;
  static const double sideRightOffset = -84;
  static const double sideLeftTop = 120;
  static const double sideRightTop = 110;
  static const double sideLeftRotation = -0.2;
  static const double sideRightRotation = 0.2;
  static const double heroTopBubbleTop = -6;
  static const double heroTopBubbleRight = -18;
  static const double heroMiddleBubbleTop = 190;
  static const double heroMiddleBubbleRight = -28;
  static const double heroBottomBubbleBottom = -18;
  static const double heroBottomBubbleLeft = -18;
}

class OnboardingTypography {
  const OnboardingTypography._();

  static const TextStyle brand = TextStyle(
    fontSize: 24,
    height: 1.1,
    fontWeight: FontWeight.w800,
    color: OnboardingColors.primaryText,
  );

  static const TextStyle heading = TextStyle(
    fontSize: 32,
    height: 1.05,
    fontWeight: FontWeight.w800,
    color: OnboardingColors.primaryText,
  );

  static const TextStyle heroHeading = TextStyle(
    fontSize: 29,
    height: 1.04,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    fontFamily: 'Georgia',
    color: OnboardingColors.primaryText,
  );

  static const TextStyle body = TextStyle(
    fontSize: 21,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: OnboardingColors.secondaryText,
  );

  static const TextStyle heroBody = TextStyle(
    fontSize: 19,
    height: 1.55,
    fontWeight: FontWeight.w500,
    color: OnboardingColors.secondaryText,
  );

  static const TextStyle navLabel = TextStyle(
    fontSize: 23,
    height: 1.0,
    fontWeight: FontWeight.w500,
    color: OnboardingColors.mutedText,
  );

  static const TextStyle button = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: OnboardingColors.white,
  );

  static const TextStyle filmTitle = TextStyle(
    fontSize: 30,
    height: 1.08,
    fontWeight: FontWeight.w800,
    color: OnboardingColors.primaryText,
  );

  static const TextStyle filmMeta = TextStyle(
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w500,
    color: OnboardingColors.secondaryText,
  );

  static const TextStyle rating = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w500,
    color: OnboardingColors.primaryText,
  );
}
