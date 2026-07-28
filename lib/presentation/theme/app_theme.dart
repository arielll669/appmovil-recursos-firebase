import 'package:flutter/material.dart';

const kWhatsAppGreenDark = Color(0xFF075E54);
const kWhatsAppGreenAppBar = Color(0xFF128C7E);
const kWhatsAppGreenAccent = Color(0xFF25D366);
const kWhatsAppBubbleMine = Color(0xFFDCF8C6);
const kWhatsAppBubbleOther = Colors.white;
const kWhatsAppBackground = Color(0xFFECE5DD);
const kWhatsAppTextDark = Color(0xFF111B21);
const kWhatsAppIconGrey = Color(0xFF54656F);

const kWhatsAppDarkBackground = Color(0xFF0B141A);
const kWhatsAppDarkAppBar = Color(0xFF1F2C34);
const kWhatsAppDarkBubbleMine = Color(0xFF005C4B);
const kWhatsAppDarkBubbleOther = Color(0xFF202C33);

@immutable
class ChatColors extends ThemeExtension<ChatColors> {
  const ChatColors({
    required this.bubbleMine,
    required this.bubbleOther,
    required this.chatBackground,
    required this.messageText,
    required this.timestampText,
    required this.authorNameText,
  });

  final Color bubbleMine;
  final Color bubbleOther;
  final Color chatBackground;
  final Color messageText;
  final Color timestampText;
  final Color authorNameText;

  static const light = ChatColors(
    bubbleMine: kWhatsAppBubbleMine,
    bubbleOther: kWhatsAppBubbleOther,
    chatBackground: kWhatsAppBackground,
    messageText: Colors.black87,
    timestampText: Colors.black45,
    authorNameText: kWhatsAppGreenAppBar,
  );

  static const dark = ChatColors(
    bubbleMine: kWhatsAppDarkBubbleMine,
    bubbleOther: kWhatsAppDarkBubbleOther,
    chatBackground: kWhatsAppDarkBackground,
    messageText: Colors.white,
    timestampText: Colors.white60,
    authorNameText: kWhatsAppGreenAccent,
  );

  @override
  ChatColors copyWith({
    Color? bubbleMine,
    Color? bubbleOther,
    Color? chatBackground,
    Color? messageText,
    Color? timestampText,
    Color? authorNameText,
  }) {
    return ChatColors(
      bubbleMine: bubbleMine ?? this.bubbleMine,
      bubbleOther: bubbleOther ?? this.bubbleOther,
      chatBackground: chatBackground ?? this.chatBackground,
      messageText: messageText ?? this.messageText,
      timestampText: timestampText ?? this.timestampText,
      authorNameText: authorNameText ?? this.authorNameText,
    );
  }

  @override
  ChatColors lerp(ThemeExtension<ChatColors>? other, double t) {
    if (other is! ChatColors) return this;
    return ChatColors(
      bubbleMine: Color.lerp(bubbleMine, other.bubbleMine, t)!,
      bubbleOther: Color.lerp(bubbleOther, other.bubbleOther, t)!,
      chatBackground: Color.lerp(chatBackground, other.chatBackground, t)!,
      messageText: Color.lerp(messageText, other.messageText, t)!,
      timestampText: Color.lerp(timestampText, other.timestampText, t)!,
      authorNameText: Color.lerp(authorNameText, other.authorNameText, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kWhatsAppGreenAccent,
      brightness: Brightness.light,
      primary: kWhatsAppGreenAccent,
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: kWhatsAppTextDark,
      iconTheme: IconThemeData(color: kWhatsAppIconGrey),
      elevation: 0.5,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kWhatsAppGreenAccent,
        foregroundColor: Colors.white,
      ),
    ),
    extensions: const [ChatColors.light],
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kWhatsAppGreenAccent,
      brightness: Brightness.dark,
      primary: kWhatsAppGreenAccent,
    ),
    scaffoldBackgroundColor: kWhatsAppDarkBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: kWhatsAppDarkAppBar,
      foregroundColor: Colors.white,
      elevation: 0.5,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kWhatsAppGreenAccent,
        foregroundColor: Colors.white,
      ),
    ),
    extensions: const [ChatColors.dark],
  );
}
