import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/lamp_provider.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF8F9FA),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            stretch: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              title: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFB300), Color(0xFFFF6F00)],
                ).createShader(bounds),
                child: const Text(
                  'Smart Lamp',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 26,
                    letterSpacing: -0.5,
                    color: Colors.white,
                  ),
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [
                                const Color(0xFF1A1A1A),
                                const Color(0xFF0D0D0D),
                              ]
                            : [
                                const Color(0xFFFFB300).withOpacity(0.15),
                                const Color(0xFFFF6F00).withOpacity(0.05),
                              ],
                      ),
                    ),
                  ),
                  // Animated particles background
                  ...List.generate(15, (index) {
                    final random = (index * 137.5) % 360;
                    return Positioned(
                      left: (random % 100) * 4,
                      top: ((random * 1.5) % 100) * 2,
                      child: TweenAnimationBuilder(
                        tween: Tween<double>(begin: 0, end: 1),
                        duration: Duration(milliseconds: 2000 + (index * 200)),
                        curve: Curves.easeInOut,
                        builder: (context, double value, child) {
                          return Opacity(
                            opacity: (0.3 + (value * 0.4)).clamp(0.0, 0.7),
                            child: Container(
                              width: 4 + (index % 3) * 2,
                              height: 4 + (index % 3) * 2,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    const Color(0xFFFFB300).withOpacity(0.6),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        onEnd: () {
                          // Restart animation
                          if (mounted) {
                            setState(() {});
                          }
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
            actions: [
              Consumer<LampProvider>(
                builder: (context, provider, child) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: 0.8 + (value * 0.2),
                        child: Container(
                          margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: provider.isConnected
                                  ? [const Color(0xFF00E676), const Color(0xFF00C853)]
                                  : [const Color(0xFFFF5252), const Color(0xFFFF1744)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: (provider.isConnected 
                                    ? const Color(0xFF00E676) 
                                    : const Color(0xFFFF5252)).withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.0, end: 1.0),
                                duration: const Duration(milliseconds: 1500),
                                curve: Curves.easeInOut,
                                builder: (context, value, child) {
                                  return Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(provider.isConnected ? value : 0),
                                          blurRadius: 8,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 10),
                              Text(
                                provider.isConnected ? 'Online' : 'Offline',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Consumer<LampProvider>(
                builder: (context, provider, child) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Light Visualization - Hero Section
                        _buildHeroLightCard(provider, isDark),
                        const SizedBox(height: 20),

                        // Mode Control Card
                        _buildModernModeCard(provider, isDark),
                        const SizedBox(height: 20),

                        // Manual Control (if in manual mode)
                        if (provider.status.mode == 'manual') ...[
                          _buildModernManualControl(provider, isDark),
                          const SizedBox(height: 20),
                        ],

                        // Sensor Display Card
                        _buildModernSensorCard(provider, isDark),
                        const SizedBox(height: 20),

                        // Relay Control
                        _buildModernRelayCard(provider, isDark),
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Hero Light Visualization with 3D Effect & Glassmorphism
  Widget _buildHeroLightCard(LampProvider provider, bool isDark) {
    final brightness = provider.sensorData.brightness / 255.0;
    final glowColor = Color.lerp(const Color(0xFFFF6F00), const Color(0xFFFFB300), brightness) ?? const Color(0xFFFFB300);
    
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      builder: (context, animValue, child) {
        return Transform.scale(
          scale: 0.9 + (animValue * 0.1),
          child: Container(
            height: 340,  // Reduced from 380
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF2A2A2A).withOpacity(0.6),
                        const Color(0xFF1A1A1A).withOpacity(0.8),
                      ]
                    : [
                        Colors.white.withOpacity(0.9),
                        const Color(0xFFFDFDFD).withOpacity(0.95),
                      ],
              ),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.white.withOpacity(0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: glowColor.withOpacity(brightness * 0.3),
                  blurRadius: 40,
                  spreadRadius: brightness * 10,
                  offset: const Offset(0, 15),
                ),
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.6)
                      : Colors.grey.withOpacity(0.15),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: Stack(
                children: [
                  // Animated Background with multiple gradients
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 700),
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.9,
                        colors: [
                          glowColor.withOpacity(brightness * 0.4),
                          glowColor.withOpacity(brightness * 0.2),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  // Shimmer effect
                  if (brightness > 0.3)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: -2.0, end: 2.0),
                      duration: const Duration(milliseconds: 2000),
                      curve: Curves.easeInOut,
                      builder: (context, value, child) {
                        return Transform.translate(
                          offset: Offset(value * 100, 0),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withOpacity(0.1),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      onEnd: () {
                        if (mounted) setState(() {});
                      },
                    ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // 3D Lamp Bulb with Multiple Glow Layers
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outermost Glow (Largest)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 700),
                              width: 160 + (brightness * 40),  // Reduced from 220+60
                              height: 160 + (brightness * 40),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: glowColor.withOpacity(brightness * 0.4),
                                    blurRadius: brightness * 60,  // Reduced from 80
                                    spreadRadius: brightness * 15,  // Reduced from 25
                                  ),
                                ],
                              ),
                            ),
                            // Second Glow Layer
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 600),
                              width: 130 + (brightness * 30),  // Reduced from 180+40
                              height: 130 + (brightness * 30),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    glowColor.withOpacity(brightness * 0.5),
                                    glowColor.withOpacity(brightness * 0.2),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            // Third Glow Layer
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 500),
                              width: 100,  // Reduced from 140
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    glowColor.withOpacity(brightness * 0.6),
                                    Colors.transparent,
                                  ],
                                ),
                                border: Border.all(
                                  color: glowColor.withOpacity(brightness * 0.8),
                                  width: 2,
                                ),
                              ),
                            ),
                            // Inner Circle with 3D effect
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 500),
                              width: 70,  // Reduced from 100
                              height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: brightness > 0.1
                                      ? [
                                          Colors.white,
                                          glowColor,
                                        ]
                                      : [
                                          isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE0E0E0),
                                          isDark ? const Color(0xFF2A2A2A) : const Color(0xFFCCCCCC),
                                        ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: brightness > 0.1
                                        ? Colors.white.withOpacity(0.8)
                                        : Colors.black.withOpacity(0.2),
                                    blurRadius: brightness > 0.1 ? 20 : 5,
                                    spreadRadius: brightness > 0.1 ? 5 : 0,
                                  ),
                                ],
                              ),
                            ),
                            // Bulb Icon with gradient
                            ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: brightness > 0.1
                                    ? [Colors.white, glowColor]
                                    : [
                                        isDark ? Colors.grey[700]! : Colors.grey[400]!,
                                        isDark ? Colors.grey[800]! : Colors.grey[500]!,
                                      ],
                              ).createShader(bounds),
                              child: const Icon(
                                Icons.lightbulb_rounded,
                                size: 50,  // Reduced from 70
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),  // Reduced from 40
                        // Animated Brightness Percentage with gradient
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: brightness * 100),
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                colors: brightness > 0.1
                                    ? [glowColor, const Color(0xFFFF6F00)]
                                    : [
                                        isDark ? Colors.grey[600]! : Colors.grey[500]!,
                                        isDark ? Colors.grey[700]! : Colors.grey[600]!,
                                      ],
                              ).createShader(bounds),
                              child: Text(
                                '${value.toInt()}%',
                                style: const TextStyle(
                                  fontSize: 48,  // Reduced from 56
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -2,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),  // Reduced from 12
                        // Mode indicator with glassmorphism
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),  // Reduced padding
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                (isDark ? Colors.white : Colors.black).withOpacity(0.1),
                                (isDark ? Colors.white : Colors.black).withOpacity(0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),  // Reduced from 20
                            border: Border.all(
                              color: (isDark ? Colors.white : Colors.black).withOpacity(0.2),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                provider.status.mode == 'auto' 
                                    ? Icons.auto_awesome_rounded 
                                    : Icons.touch_app_rounded,
                                size: 16,  // Reduced from 18
                                color: isDark ? Colors.grey[300] : Colors.grey[700],
                              ),
                              const SizedBox(width: 6),  // Reduced from 8
                              Text(
                                provider.status.mode == 'auto' ? 'Mode Otomatis' : 'Mode Manual',
                                style: TextStyle(
                                  fontSize: 13,  // Reduced from 15
                                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Modern Mode Toggle Card with Glassmorphism
  Widget _buildModernModeCard(LampProvider provider, bool isDark) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.95 + (value * 0.05),
          child: Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF2A2A2A).withOpacity(0.6),
                        const Color(0xFF1A1A1A).withOpacity(0.8),
                      ]
                    : [
                        Colors.white.withOpacity(0.9),
                        const Color(0xFFFDFDFD).withOpacity(0.95),
                      ],
              ),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.white.withOpacity(0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.6)
                      : Colors.grey.withOpacity(0.1),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFFB300), Color(0xFFFF6F00)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFB300).withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.settings_suggest_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Mode Kontrol',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _buildModeButton(
                        icon: Icons.auto_awesome_rounded,
                        label: 'Auto',
                        isSelected: provider.status.mode == 'auto',
                        onTap: () => provider.setMode('auto'),
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildModeButton(
                        icon: Icons.touch_app_rounded,
                        label: 'Manual',
                        isSelected: provider.status.mode == 'manual',
                        onTap: () => provider.setMode('manual'),
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                if (provider.status.mode == 'auto') ...[
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue.withOpacity(0.15),
                          Colors.cyan.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue.withOpacity(0.3), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_rounded, color: Colors.blue, size: 22),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Brightness menyesuaikan otomatis dengan cahaya sekitar',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.blue[300] : Colors.blue[800],
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModeButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: isSelected ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 1.0 + (value * 0.05),
          child: Transform.rotate(
            angle: value * 0.02,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: isSelected
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFB300), Color(0xFFFF6F00)],
                      )
                    : null,
                color: !isSelected
                    ? (isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5))
                    : null,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFFFB300).withOpacity(0.5)
                      : (isDark ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.2)),
                  width: 2,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFFB300).withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : [],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        Icon(
                          icon,
                          color: isSelected ? Colors.white : (isDark ? Colors.grey[400] : Colors.grey[600]),
                          size: 36,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          label,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            letterSpacing: 0.5,
                            color: isSelected ? Colors.white : (isDark ? Colors.grey[400] : Colors.grey[600]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Modern Manual Control with Smooth Slider
  Widget _buildModernManualControl(LampProvider provider, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.tune, color: Colors.orange, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'Atur Kecerahan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${provider.status.manualBrightness}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.amber,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 8,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 28),
              activeTrackColor: Colors.amber,
              inactiveTrackColor: isDark
                  ? Colors.grey[800]
                  : Colors.grey[300],
              thumbColor: Colors.amber,
              overlayColor: Colors.amber.withOpacity(0.3),
            ),
            child: Slider(
              value: provider.status.manualBrightness.toDouble(),
              min: 0,
              max: 255,
              divisions: 255,
              onChanged: (value) {
                provider.setBrightness(value.toInt());
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildQuickBrightnessButton('Mati', 0, provider, isDark),
              _buildQuickBrightnessButton('25%', 64, provider, isDark),
              _buildQuickBrightnessButton('50%', 128, provider, isDark),
              _buildQuickBrightnessButton('75%', 192, provider, isDark),
              _buildQuickBrightnessButton('100%', 255, provider, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickBrightnessButton(
    String label,
    int value,
    LampProvider provider,
    bool isDark,
  ) {
    final isSelected = provider.status.manualBrightness == value;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: isSelected
              ? Colors.amber.withOpacity(0.2)
              : isDark
                  ? const Color(0xFF1E1E1E)
                  : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: () => provider.setBrightness(value),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.amber : Colors.grey,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Modern Sensor Display
  Widget _buildModernSensorCard(LampProvider provider, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.sensors, color: Colors.teal, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'Sensor LDR',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildSensorDataItem(
                  icon: Icons.wb_sunny,
                  label: 'Nilai LDR',
                  value: '${provider.sensorData.ldrRaw}',
                  color: Colors.orange,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSensorDataItem(
                  icon: Icons.lightbulb_outline,
                  label: 'Brightness',
                  value: '${provider.sensorData.brightness}',
                  color: Colors.amber,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSensorDataItem(
                  icon: Icons.speed,
                  label: 'Threshold',
                  value: '${provider.status.threshold}',
                  color: Colors.blue,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSensorDataItem(
                  icon: Icons.wifi,
                  label: 'WiFi',
                  value: '${provider.status.wifiRssi} dBm',
                  color: Colors.green,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          // Logika penjelasan
          if (provider.status.mode == 'auto') ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark 
                    ? Colors.blue.withOpacity(0.1) 
                    : Colors.blue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.blue.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: isDark ? Colors.blue[300] : Colors.blue[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Logika Auto Mode:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.blue[300] : Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '• LDR tinggi (terang) → LED redup\n'
                    '• LDR rendah (gelap) → LED terang\n'
                    '• Relay ON jika LDR > ${provider.status.threshold}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey[400] : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSensorDataItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Modern Relay Control Card
  Widget _buildModernRelayCard(LampProvider provider, bool isDark) {
    final isAutoMode = provider.status.mode == 'auto';
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: provider.status.relay 
                      ? Colors.green.withOpacity(0.2) 
                      : Colors.purple.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  provider.status.relay ? Icons.power : Icons.power_off,
                  color: provider.status.relay ? Colors.green : Colors.purple,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Relay Control',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: provider.status.relay ? Colors.green : Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          provider.status.relay ? 'Relay ON' : 'Relay OFF',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: provider.status.relay 
                                ? Colors.green 
                                : (isDark ? Colors.grey[400] : Colors.grey[600]),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                child: Switch(
                  value: provider.status.relay,
                  onChanged: isAutoMode ? null : (value) => provider.setRelay(value),
                  activeColor: Colors.green,
                  activeTrackColor: Colors.green.withOpacity(0.5),
                ),
              ),
            ],
          ),
          // Info untuk mode auto
          if (isAutoMode) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark 
                    ? Colors.orange.withOpacity(0.1) 
                    : Colors.orange.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_mode, size: 16, color: Colors.orange[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mode Auto: Relay dikontrol otomatis (ON jika LDR > threshold)',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.orange[300] : Colors.orange[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
