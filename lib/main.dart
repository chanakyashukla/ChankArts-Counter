import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

const int _maxCount = 9999999;
const bool _isFlutterTest = bool.fromEnvironment('FLUTTER_TEST');
const String _androidBannerAdUnitId = 'ca-app-pub-8975172883179381/1846748952';
const String _androidTestBannerAdUnitId = 'ca-app-pub-3940256099942544/9214589741';
const String _iosTestBannerAdUnitId = 'ca-app-pub-3940256099942544/2435281174';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!_isFlutterTest) {
    await MobileAds.instance.initialize();
  }
  runApp(const ChankartsCounterApp());
}

enum CounterThemeMode { amber, cyan }

enum AppSection { stats, counter, settings }

class ChankartsCounterApp extends StatefulWidget {
  const ChankartsCounterApp({super.key});

  @override
  State<ChankartsCounterApp> createState() => _ChankartsCounterAppState();
}

class _ChankartsCounterAppState extends State<ChankartsCounterApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  CounterThemeMode _themeMode = CounterThemeMode.amber;
  bool _hapticsEnabled = true;
  AppSection _section = AppSection.counter;
  int _count = 0;
  int _sessionTaps = 0;
  bool _showMaxReached = false;

  CounterPalette get _palette => CounterPalette.fromTheme(_themeMode);

  void _incrementCounter() {
    if (_hapticsEnabled) {
      HapticFeedback.selectionClick();
    }

    if (_count >= _maxCount) {
      if (!_showMaxReached) {
        setState(() {
          _showMaxReached = true;
        });
      }
      return;
    }

    setState(() {
      _count++;
      _sessionTaps++;
      _showMaxReached = false;
    });
  }

  Future<void> _confirmReset() async {
    final BuildContext? dialogContext = _navigatorKey.currentContext;
    if (dialogContext == null) {
      return;
    }

    final bool? shouldReset = await showDialog<bool>(
      context: dialogContext,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF11161F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: _palette.glow.withValues(alpha: 0.35)),
          ),
          title: const Text(
            'Reset Counter?',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'This will reset the counter back to 0000000.',
            style: TextStyle(color: Color(0xFFB6BFCC)),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE34B4B),
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (shouldReset == true) {
      setState(() {
        _count = 0;
        _showMaxReached = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChankArts Counter',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.dark(
          primary: _palette.glow,
          secondary: _palette.accent,
          surface: const Color(0xFF0D1219),
        ),
        scaffoldBackgroundColor: const Color(0xFF05080D),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                const Color(0xFF081018),
                _palette.glow.withValues(alpha: 0.08),
                const Color(0xFF04070C),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: <Widget>[
                _Header(
                  palette: _palette,
                  themeMode: _themeMode,
                  onThemeChanged: (CounterThemeMode mode) {
                    setState(() {
                      _themeMode = mode;
                    });
                  },
                ),
                Expanded(
                  child: IndexedStack(
                    index: _section.index,
                    children: <Widget>[
                      _StatsView(
                        count: _count,
                        sessionTaps: _sessionTaps,
                        remaining: _maxCount - _count,
                        palette: _palette,
                      ),
                      _CounterView(
                        count: _count,
                        showMaxReached: _showMaxReached,
                        palette: _palette,
                        onTapAnywhere: _incrementCounter,
                        onReset: _confirmReset,
                      ),
                      _SettingsView(
                        palette: _palette,
                        hapticsEnabled: _hapticsEnabled,
                        themeMode: _themeMode,
                        onHapticsChanged: (bool value) {
                          setState(() {
                            _hapticsEnabled = value;
                          });
                        },
                        onThemeChanged: (CounterThemeMode mode) {
                          setState(() {
                            _themeMode = mode;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                _BannerSlot(palette: _palette),
                _BottomBar(
                  current: _section,
                  palette: _palette,
                  onChanged: (AppSection section) {
                    setState(() {
                      _section = section;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.palette,
    required this.themeMode,
    required this.onThemeChanged,
  });

  final CounterPalette palette;
  final CounterThemeMode themeMode;
  final ValueChanged<CounterThemeMode> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Row(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.glow.withValues(alpha: 0.55)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Image.asset(
                'assets/logo_mark.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                    children: <TextSpan>[
                      const TextSpan(text: 'ChankArts '),
                      TextSpan(
                        text: 'Counter',
                        style: TextStyle(color: palette.glow),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'TAP TRACKING SYSTEM',
                  style: TextStyle(
                    color: Color(0xFFA4AEBC),
                    fontSize: 11,
                    letterSpacing: 4,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<CounterThemeMode>(
            tooltip: 'Theme',
            initialValue: themeMode,
            color: const Color(0xFF11161F),
            onSelected: onThemeChanged,
            icon: Icon(Icons.palette_outlined, color: palette.glow),
            itemBuilder: (BuildContext context) => <PopupMenuEntry<CounterThemeMode>>[
              const PopupMenuItem<CounterThemeMode>(
                value: CounterThemeMode.amber,
                child: Text('Amber theme'),
              ),
              const PopupMenuItem<CounterThemeMode>(
                value: CounterThemeMode.cyan,
                child: Text('Cyan theme'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CounterView extends StatelessWidget {
  const _CounterView({
    required this.count,
    required this.showMaxReached,
    required this.palette,
    required this.onTapAnywhere,
    required this.onReset,
  });

  final int count;
  final bool showMaxReached;
  final CounterPalette palette;
  final VoidCallback onTapAnywhere;
  final VoidCallback onReset;

  String get _formattedCount => count.toString().padLeft(7, '0');

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return GestureDetector(
          key: const Key('counter_tap_surface'),
          behavior: HitTestBehavior.opaque,
          onTap: onTapAnywhere,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 24,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      color: const Color(0xFF090D13),
                      border: Border.all(color: palette.glow.withValues(alpha: 0.85)),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: palette.glow.withValues(alpha: 0.22),
                          blurRadius: 34,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'CURRENT COUNT',
                          style: TextStyle(
                            color: palette.textSoft,
                            letterSpacing: 5,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 20),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _formattedCount,
                            style: TextStyle(
                              color: palette.glow,
                              fontSize: 68,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.5,
                              shadows: <Shadow>[
                                Shadow(
                                  color: palette.glow.withValues(alpha: 0.75),
                                  blurRadius: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'MAX: 9,999,999',
                          style: TextStyle(
                            color: palette.accent,
                            fontSize: 15,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Icon(Icons.touch_app_outlined, color: palette.glow, size: 46),
                  const SizedBox(height: 12),
                  const Text(
                    'TAP ANYWHERE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'TO INCREASE',
                    style: TextStyle(
                      color: palette.accent,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 120),
                    opacity: showMaxReached ? 1 : 0,
                    child: Text(
                      'Maximum reached',
                      style: TextStyle(
                        color: palette.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onReset,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.glow,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        side: BorderSide(color: palette.glow.withValues(alpha: 0.8)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                      icon: const Icon(Icons.refresh),
                      label: const Text(
                        'RESET',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatsView extends StatelessWidget {
  const _StatsView({
    required this.count,
    required this.sessionTaps,
    required this.remaining,
    required this.palette,
  });

  final int count;
  final int sessionTaps;
  final int remaining;
  final CounterPalette palette;

  @override
  Widget build(BuildContext context) {
    final List<_StatTileData> items = <_StatTileData>[
      _StatTileData('Current Count', count.toString().padLeft(7, '0')),
      _StatTileData('Session Taps', sessionTaps.toString()),
      _StatTileData('Remaining', remaining.toString()),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      children: <Widget>[
        for (final _StatTileData item in items)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF0B1017),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.glow.withValues(alpha: 0.32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.label.toUpperCase(),
                  style: TextStyle(
                    color: palette.textSoft,
                    fontSize: 12,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  item.value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView({
    required this.palette,
    required this.hapticsEnabled,
    required this.themeMode,
    required this.onHapticsChanged,
    required this.onThemeChanged,
  });

  final CounterPalette palette;
  final bool hapticsEnabled;
  final CounterThemeMode themeMode;
  final ValueChanged<bool> onHapticsChanged;
  final ValueChanged<CounterThemeMode> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      children: <Widget>[
        _SettingsCard(
          palette: palette,
          title: 'Haptic Feedback',
          subtitle: 'Vibration on every tap',
          trailing: Switch(
            value: hapticsEnabled,
            activeThumbColor: palette.glow,
            activeTrackColor: palette.glow.withValues(alpha: 0.35),
            onChanged: onHapticsChanged,
          ),
        ),
        _SettingsCard(
          palette: palette,
          title: 'Theme',
          subtitle: themeMode == CounterThemeMode.amber
              ? 'Amber neon'
              : 'Cyan neon',
          trailing: SegmentedButton<CounterThemeMode>(
            segments: const <ButtonSegment<CounterThemeMode>>[
              ButtonSegment<CounterThemeMode>(
                value: CounterThemeMode.amber,
                label: Text('Amber'),
              ),
              ButtonSegment<CounterThemeMode>(
                value: CounterThemeMode.cyan,
                label: Text('Cyan'),
              ),
            ],
            selected: <CounterThemeMode>{themeMode},
            onSelectionChanged: (Set<CounterThemeMode> selection) {
              onThemeChanged(selection.first);
            },
          ),
        ),
        _SettingsCard(
          palette: palette,
          title: 'Counter Limit',
          subtitle: 'Fixed at 9,999,999 for this test build',
          trailing: Icon(Icons.lock_outline, color: palette.textSoft),
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final CounterPalette palette;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1017),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.glow.withValues(alpha: 0.32)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: palette.textSoft),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          trailing,
        ],
      ),
    );
  }
}


class _BannerSlot extends StatefulWidget {
  const _BannerSlot({required this.palette});

  final CounterPalette palette;

  @override
  State<_BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<_BannerSlot> {
  BannerAd? _bannerAd;
  double _lastWidth = 0;
  bool _isLoading = false;

  String? get _adUnitId {
    if (_isFlutterTest) {
      return null;
    }
    if (Platform.isAndroid) {
      return kDebugMode ? _androidTestBannerAdUnitId : _androidBannerAdUnitId;
    }
    if (Platform.isIOS) {
      return kDebugMode ? _iosTestBannerAdUnitId : null;
    }
    return null;
  }

  Future<void> _loadBanner(double width) async {
    final String? adUnitId = _adUnitId;
    if (adUnitId == null || width <= 0 || !mounted) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final AnchoredAdaptiveBannerAdSize? size =
        await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width.truncate());

    if (!mounted || size == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    await _bannerAd?.dispose();

    final BannerAd banner = BannerAd(
      adUnitId: adUnitId,
      request: const AdRequest(),
      size: size,
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _bannerAd = ad as BannerAd;
            _isLoading = false;
          });
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          if (!mounted) {
            return;
          }
          setState(() {
            _bannerAd = null;
            _isLoading = false;
          });
        },
      ),
    );

    await banner.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double bannerWidth = (constraints.maxWidth - 60).clamp(280.0, 1200.0);
        if ((_lastWidth - bannerWidth).abs() > 1) {
          _lastWidth = bannerWidth;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _loadBanner(bannerWidth);
            }
          });
        }

        final Widget bannerChild;
        if (_bannerAd != null) {
          bannerChild = Center(
            child: SizedBox(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          );
        } else {
          bannerChild = Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _isLoading ? 'Loading Ad…' : 'Banner Ad',
                style: TextStyle(
                  color: widget.palette.glow,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 6),
                child: Text(
                  'Sponsored',
                  style: TextStyle(
                    color: widget.palette.textSoft,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 72, maxHeight: 96),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xCC0C1118),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: widget.palette.glow.withValues(alpha: 0.55),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: widget.palette.glow.withValues(alpha: 0.12),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: const Color(0xFF111720),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: bannerChild,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.current,
    required this.palette,
    required this.onChanged,
  });

  final AppSection current;
  final CounterPalette palette;
  final ValueChanged<AppSection> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 14),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F15),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: <AppSection>[
          AppSection.stats,
          AppSection.counter,
          AppSection.settings,
        ].map((AppSection section) {
          final bool isSelected = section == current;
          final IconData icon = switch (section) {
            AppSection.stats => Icons.bar_chart_outlined,
            AppSection.counter => Icons.adjust_rounded,
            AppSection.settings => Icons.tune,
          };
          final String label = switch (section) {
            AppSection.stats => 'Stats',
            AppSection.counter => 'Counter',
            AppSection.settings => 'Settings',
          };

          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onChanged(section),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      icon,
                      color: isSelected ? palette.glow : const Color(0xFF7A8594),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: TextStyle(
                        color: isSelected ? palette.glow : const Color(0xFF7A8594),
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StatTileData {
  const _StatTileData(this.label, this.value);

  final String label;
  final String value;
}

class CounterPalette {
  const CounterPalette({
    required this.glow,
    required this.accent,
    required this.textSoft,
  });

  final Color glow;
  final Color accent;
  final Color textSoft;

  factory CounterPalette.fromTheme(CounterThemeMode mode) {
    return switch (mode) {
      CounterThemeMode.amber => const CounterPalette(
        glow: Color(0xFFFFB400),
        accent: Color(0xFFFF8A1D),
        textSoft: Color(0xFFB8A67D),
      ),
      CounterThemeMode.cyan => const CounterPalette(
        glow: Color(0xFF27E6FF),
        accent: Color(0xFF00B8FF),
        textSoft: Color(0xFF8ABFCC),
      ),
    };
  }
}
