import 'package:flutter/material.dart';
import 'dart:ui' as ui;  // 👈 Импорт с префиксом для ImageFilter
import '../models/map_location.dart';
import '../components/glass_card.dart';
import '../components/map_location_card.dart';
import '../theme/app_colors.dart';
import '../router.dart';

class CityMap extends StatefulWidget {
  const CityMap({super.key});

  @override
  State<CityMap> createState() => _CityMapState();
}

class _CityMapState extends State<CityMap> with TickerProviderStateMixin {
  MapLocation? _selectedLocation;

  late final AnimationController _backgroundAnimation;
  late final AnimationController _pulseAnimation;

  final List<MapLocation> _locations = [
    MapLocation(
      id: '1',
      type: LocationType.parking,
      name: 'Парковка "Ленинградская"',
      x: 30,
      y: 40,
      info: MapLocationInfo(
        status: 'Свободно 12 мест',
        hours: 'Круглосуточно',
        distance: '5 мин',
      ),
    ),
    MapLocation(
      id: '2',
      type: LocationType.mfc,
      name: 'МФЦ Октябрьский',
      x: 60,
      y: 50,
      info: MapLocationInfo(
        queue: '2 человека',
        hours: 'до 20:00',
        distance: '5 мин',
      ),
    ),
    MapLocation(
      id: '3',
      type: LocationType.parking,
      name: 'Парковка "Московское шоссе"',
      x: 70,
      y: 30,
      info: MapLocationInfo(
        status: 'Свободно 5 мест',
        hours: 'До 22:00',
        distance: '15 мин',
      ),
    ),
    MapLocation(
      id: '4',
      type: LocationType.mfc,
      name: 'МФЦ Железнодорожный',
      x: 40,
      y: 70,
      info: MapLocationInfo(
        queue: '8 человек',
        hours: 'до 19:00',
        distance: '20 мин',
      ),
    ),
    MapLocation(
      id: '5',
      type: LocationType.event,
      name: 'Драмтеатр',
      x: 50,
      y: 55,
      info: MapLocationInfo(
        status: 'Сегодня "Гроза"',
        hours: 'Начало в 19:00',
        distance: '10 мин',
      ),
    ),
  ];

  // Слои
  final Map<String, bool> _layers = {
    'parking': true,
    'mfc': true,
    'events': true,
    'traffic': false,
  };

  @override
  void initState() {
    super.initState();

    _backgroundAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat(reverse: true);

    _pulseAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _backgroundAnimation.dispose();
    _pulseAnimation.dispose();
    super.dispose();
  }

  void _toggleLayer(String layer) {
    setState(() {
      _layers[layer] = !(_layers[layer] ?? false);
    });
  }

  bool _shouldShowLocation(MapLocation location) {
    switch (location.type) {
      case LocationType.parking:
        return _layers['parking'] ?? false;
      case LocationType.mfc:
        return _layers['mfc'] ?? false;
      case LocationType.event:
        return _layers['events'] ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cosmicBlack,
      body: Stack(
        children: [
          // Map background
          _buildMapBackground(),

          // Building shadows
          ..._buildBuildingShadows(),

          // Map locations
          ..._buildMapLocations(),

          // Header
          _buildHeader(),

          // Layer controls
          _buildLayerControls(),

          // Location details card
          if (_selectedLocation != null)
            _buildLocationCard(),
        ],
      ),
    );
  }

  Widget _buildMapBackground() {
    return AnimatedBuilder(
      animation: _backgroundAnimation,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                AppColors.electricCyan.withOpacity(0.05),
                Colors.transparent,
              ],
              radius: 0.8,
            ),
          ),
          child: CustomPaint(
            painter: GridPainter(
              offset: Offset(
                _backgroundAnimation.value * 100,
                _backgroundAnimation.value * 100,
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildBuildingShadows() {
    return List.generate(12, (index) {
      final double left = 15 + (index % 4) * 20;  // 👈 явно указываем double
      final double top = 25 + (index ~/ 4) * 20;   // 👈 явно указываем double
      final double width = 80 + ((index * 13) % 60).toDouble();  // 👈 преобразуем в double
      final double height = 80 + ((index * 17) % 60).toDouble(); // 👈 преобразуем в double

      return Positioned(
        left: left,
        top: top,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 0.6),
          duration: Duration(milliseconds: 500 + index * 100),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  color: AppColors.darkBlue.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.white.withOpacity(0.05),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  List<Widget> _buildMapLocations() {
    return _locations.where(_shouldShowLocation).map((location) {
      return Positioned(
        left: MediaQuery.of(context).size.width * location.x / 100 - 28,
        top: MediaQuery.of(context).size.height * location.y / 100 - 28,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 500),
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Opacity(
                opacity: value,
                child: _buildMapPin(location),
              ),
            );
          },
        ),
      );
    }).toList();
  }

  Widget _buildMapPin(MapLocation location) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedLocation = location;
            });
          },
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [location.type.startColor, location.type.endColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.cosmicBlack,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: location.type.startColor.withOpacity(0.4 * (0.5 + 0.5 * _pulseAnimation.value)),
                  blurRadius: 10 + 10 * _pulseAnimation.value,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                location.type.icon,
                color: AppColors.white,
                size: 28,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.white.withOpacity(0.1),
            ),
          ),
        ),
        child: ClipRect(  // 👈 Используем ClipRect вместо ClipRRect для BackdropFilter
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),  // 👈 ui. перед ImageFilter
            child: Container(
              color: AppColors.darkBlue.withOpacity(0.8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(context, AppRouter.hub),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.white,
                        size: 20,
                      ),
                    ),

                    const Expanded(
                      child: Center(
                        child: Text(
                          'Карта города',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    // Layers button
                    const Icon(
                      Icons.layers,
                      color: AppColors.white,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLayerControls() {
    final List<Map<String, dynamic>> layers = [  // 👈 Явно указываем тип dynamic
      {'key': 'parking', 'label': 'Парковки', 'icon': Icons.local_parking},
      {'key': 'mfc', 'label': 'МФЦ', 'icon': Icons.business},
      {'key': 'events', 'label': 'События', 'icon': Icons.calendar_today},
      {'key': 'traffic', 'label': 'Пробки', 'icon': Icons.warning},
    ];

    return Positioned(
      left: 16,
      top: 100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: layers.map((layer) {
          final isActive = _layers[layer['key'] as String] ?? false;  // 👈 явное приведение к String

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => _toggleLayer(layer['key'] as String),  // 👈 явное приведение к String
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.darkBlue.withOpacity(0.9)
                      : AppColors.darkBlue.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isActive
                        ? AppColors.electricCyan
                        : AppColors.white.withOpacity(0.1),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      layer['icon'] as IconData,  // 👈 явное приведение к IconData
                      color: isActive ? AppColors.electricCyan : AppColors.microText,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      layer['label'] as String,  // 👈 явное приведение к String
                      style: TextStyle(
                        color: isActive ? AppColors.white : AppColors.microText,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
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

  Widget _buildLocationCard() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        builder: (context, value, child) {
          return Transform.translate(
            offset: Offset(0, 100 * (1 - value)),
            child: Opacity(
              opacity: value,
              child: child,
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.all(16),
          child: MapLocationCard(
            location: _selectedLocation!,
            onClose: () {
              setState(() {
                _selectedLocation = null;
              });
            },
            onRoute: () {
              // TODO: Implement route navigation
            },
            onBook: _selectedLocation?.type == LocationType.mfc
                ? () {
              // TODO: Implement booking
            }
                : null,
          ),
        ),
      ),
    );
  }
}

// Custom painter for grid background
class GridPainter extends CustomPainter {
  final Offset offset;

  GridPainter({required this.offset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white.withOpacity(0.02)
      ..strokeWidth = 1;

    const spacing = 60.0;

    // Apply offset to create moving effect
    final xOffset = offset.dx % spacing;
    final yOffset = offset.dy % spacing;

    // Draw vertical lines
    for (double x = xOffset; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Draw horizontal lines
    for (double y = yOffset; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) {
    return oldDelegate.offset != offset;
  }
}