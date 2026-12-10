import 'package:flutter/material.dart';

// Shared visual tokens for both game modes and account screens.
abstract final class TuneColors {
  static const background = Color(0xff0d0d12);
  static const surface = Color(0xff1b1b23);
  static const pink = Color(0xffff3678);
  static const orange = Color(0xffffaa35);
  static const green = Color(0xff35d39a);
  static const border = Color(0xff30303d);
}

ThemeData buildTuneTheme() {
  const bg = TuneColors.background;
  const surface = TuneColors.surface;
  const orange = TuneColors.orange;
  final scheme = ColorScheme.fromSeed(
    seedColor: TuneColors.pink,
    brightness: Brightness.dark,
  ).copyWith(primary: orange, onPrimary: bg, secondary: TuneColors.pink,
    surface: surface, onSurface: Colors.white);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: TuneColors.border),
  );
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    cardColor: surface,
    appBarTheme: const AppBarThemeData(
      backgroundColor: bg, foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent, elevation: 0,
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
    ),
    cardTheme: CardThemeData(color: surface, elevation: 0,
      surfaceTintColor: Colors.transparent, shape: shape),
    textTheme: base.textTheme.copyWith(
      headlineSmall: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
      titleLarge: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      bodySmall: const TextStyle(fontSize: 12, color: Colors.white70),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true, fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: inputBorder, enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(borderSide: const BorderSide(color: orange, width: 2)),
      errorBorder: inputBorder.copyWith(borderSide: BorderSide(color: scheme.error)),
      focusedErrorBorder: inputBorder.copyWith(borderSide: BorderSide(color: scheme.error, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      minimumSize: const Size(0, 56), shape: shape,
      backgroundColor: orange, foregroundColor: bg,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    )),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 56), shape: shape, foregroundColor: orange,
      side: const BorderSide(color: orange),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    )),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: orange)),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: surface, selectedColor: orange.withAlpha(35),
      disabledColor: const Color(0xff22222a),
      checkmarkColor: orange, side: const BorderSide(color: TuneColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(style: ButtonStyle(
      shape: WidgetStatePropertyAll(shape),
      backgroundColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected) ? orange.withAlpha(35) : surface),
      foregroundColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected) ? orange : Colors.white70),
    )),
    listTileTheme: const ListTileThemeData(
      iconColor: orange, selectedColor: orange, selectedTileColor: Color(0xff382b20),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: orange, linearTrackColor: surface),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface, surfaceTintColor: Colors.transparent,
      indicatorColor: orange.withAlpha(40), height: 72,
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
        color: states.contains(WidgetState.selected) ? orange : Colors.white60,
      )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
        color: states.contains(WidgetState.selected) ? orange : Colors.white70,
        fontSize: 12, fontWeight: FontWeight.w600,
      )),
    ),
  );
}

// Same size and gradient as Member 1's existing GradientButton.
class TunePrimaryButton extends StatelessWidget {
  const TunePrimaryButton({super.key, required this.onPressed, required this.child});
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? .45 : 1,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [TuneColors.pink, TuneColors.orange]),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Material(
        color: Colors.transparent,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white, disabledForegroundColor: Colors.white,
            minimumSize: const Size(0, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          child: child,
        ),
      ),
    ),
  );
}

class TuneAudioRing extends StatelessWidget {
  const TuneAudioRing({super.key, required this.seconds, required this.playing, required this.position});
  final int seconds;
  final bool playing;
  final Stream<Duration> position;

  @override
  Widget build(BuildContext context) => StreamBuilder<Duration>(
    stream: playing ? position : null,
    initialData: Duration.zero,
    builder: (context, snap) {
      final length = seconds * 1000;
      final left = playing ? (length - (snap.data?.inMilliseconds ?? 0)).clamp(0, length) : length;
      return Center(child: SizedBox(width: 180, height: 180,
        child: Stack(alignment: Alignment.center, children: [
          SizedBox.expand(child: CircularProgressIndicator(
            value: length == 0 ? 0.0 : left / length,
            strokeWidth: 8, strokeCap: StrokeCap.round,
            color: TuneColors.orange, backgroundColor: TuneColors.surface,
          )),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text((left / 1000).toStringAsFixed(1),
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
            Text(playing ? 'Секунд' : 'Аяны урт'),
          ]),
        ]),
      ));
    },
  );
}
