import 'package:flutter/material.dart';
import 'package:parrokit/features/content-studio/shared/studio_colors.dart';

import '../chat_bot_text.dart';

LinearGradient getGradientForMode(String mode) {
  switch (mode) {
    case chatBotTtsMode:
      return const LinearGradient(
        colors: [StudioColors.purpleLight, StudioColors.ttsPink],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    case chatBotVideoMode:
      return const LinearGradient(
        colors: [StudioColors.videoBlue, StudioColors.videoCyan],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    default: // chatBotGeneralMode
      return const LinearGradient(
        colors: [StudioColors.generalPurple, StudioColors.videoBlue],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
  }
}
