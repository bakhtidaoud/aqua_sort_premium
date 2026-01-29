import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/game_state_manager.dart';
import '../services/ad_service.dart';
import '../services/audio_service.dart';
import '../widgets/tube_widget.dart';
import '../widgets/control_panel.dart';
import '../widgets/level_progress_indicator.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int? _selectedTubeIndex;
  int? _pouringFromIndex;
  int? _pouringToIndex;
  bool _isAnimating = false;
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;

  @override
  void initState() {
    super.initState();
    if (AdService.enabled) {
      _loadBannerAd();
    }
    // Load first level on start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameStateManager>().loadLevel(1);
    });
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: AdService.bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          setState(() {
            _isBannerAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _onTubeTap(int index) async {
    if (_isAnimating) return;
    final gameState = context.read<GameStateManager>();

    if (_selectedTubeIndex == null) {
      if (!gameState.currentLevel!.tubes[index].isEmpty) {
        setState(() {
          _selectedTubeIndex = index;
        });
        AudioService.playClick();
      }
    } else {
      if (_selectedTubeIndex == index) {
        setState(() {
          _selectedTubeIndex = null;
        });
      } else {
        // Check if move is valid before animating
        final fromTube = gameState.currentLevel!.tubes[_selectedTubeIndex!];
        final toTube = gameState.currentLevel!.tubes[index];

        if (fromTube.canPourInto(toTube)) {
          setState(() {
            _isAnimating = true;
            _pouringFromIndex = _selectedTubeIndex;
            _pouringToIndex = index;
          });

          // Wait for tilt animation
          await Future.delayed(const Duration(milliseconds: 500));

          // Perform the actual move
          gameState.makeMove(_selectedTubeIndex!, index);

          // Wait for pour effect
          await Future.delayed(const Duration(milliseconds: 600));

          setState(() {
            _isAnimating = false;
            _pouringFromIndex = null;
            _pouringToIndex = null;
            _selectedTubeIndex = null;
          });
        } else {
          // Invalid move, just deselect
          setState(() {
            _selectedTubeIndex = null;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: SafeArea(
          child: Consumer<GameStateManager>(
            builder: (context, gameState, child) {
              if (gameState.currentLevel == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return Stack(
                children: [
                  Column(
                    children: [
                      // 1. Top Section (15%)
                      const LevelProgressIndicator(),
                      const ControlPanel(),

                      // 2. Center Section (70%) - Tubes Grid
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          child: Center(
                            child: Wrap(
                              spacing: 15,
                              runSpacing: 25,
                              alignment: WrapAlignment.center,
                              children: List.generate(
                                gameState.currentLevel!.tubes.length,
                                (index) {
                                  double tiltAngle = 0.0;
                                  Color? pouringColor;

                                  if (_pouringFromIndex == index &&
                                      _pouringToIndex != null) {
                                    final isTargetToRight =
                                        _pouringToIndex! > index;
                                    tiltAngle = isTargetToRight ? 0.6 : -0.6;
                                    pouringColor = gameState
                                        .currentLevel!
                                        .tubes[index]
                                        .topColor
                                        ?.color;
                                  }

                                  return TubeWidget(
                                    tube: gameState.currentLevel!.tubes[index],
                                    isSelected: _selectedTubeIndex == index,
                                    tiltAngle: tiltAngle,
                                    pouringLiquidColor: pouringColor,
                                    onTap: () => _onTubeTap(index),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),

                      // 3. Bottom Section (15%) - Ad Placeholder
                      _buildAdBanner(),
                    ],
                  ),

                  // Win Overlay
                  if (gameState.status == GameStatus.won)
                    _buildWinOverlay(context, gameState),

                  // Game Over Overlay
                  if (gameState.status == GameStatus.lost)
                    _buildGameOverOverlay(context, gameState),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay(
    BuildContext context,
    GameStateManager gameState,
  ) {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "NO MORE MOVES!",
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                gameState.resetLevel();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                "RETRY",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWinOverlay(BuildContext context, GameStateManager gameState) {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "LEVEL COMPLETE!",
              style: TextStyle(
                color: Color(0xFF00F2FE),
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Moves: ${gameState.moveCount}",
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                gameState.loadLevel(gameState.currentLevel!.levelNumber + 1);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00F2FE),
                foregroundColor: Colors.black,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                "NEXT LEVEL",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdBanner() {
    return Container(
      height: 80,
      width: double.infinity,
      alignment: Alignment.center,
      child: _isBannerAdLoaded
          ? AdWidget(ad: _bannerAd!)
          : Container(
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Center(
                child: Text(
                  "LOADING AD...",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.2),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
    );
  }
}
