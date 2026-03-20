import 'package:flutter/material.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../components/bottom_nav.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';

class CityMap extends StatefulWidget {
  const CityMap({super.key});

  @override
  State<CityMap> createState() => _CityMapState();
}

class _CityMapState extends State<CityMap> {
  late YandexMapController _controller;
  final List<MapObject> _mapObjects = [];
  bool _isLoading = false;

  // Ключ для поиска организаций через Geocoder API
  final String _geocoderApiKey = "0c9c5fa8-aac3-4ad1-9fa9-0d6a941ac9de";

  // Координаты городов
  final Map<String, Point> _cityCoordinates = {
    'samara': const Point(latitude: 53.195873, longitude: 50.100193),
    'moscow': const Point(latitude: 55.751244, longitude: 37.618423),
    'spb': const Point(latitude: 59.934280, longitude: 30.335099),
  };

  // Названия городов для отображения
  final Map<String, String> _cityNames = {
    'samara': 'Самара',
    'moscow': 'Москва',
    'spb': 'Санкт-Петербург',
  };

  Point get _center {
    final currentCity = Provider.of<AuthProvider>(context, listen: false).currentCity;
    return _cityCoordinates[currentCity] ?? _cityCoordinates['samara']!;
  }

  String get _currentCityName {
    final currentCity = Provider.of<AuthProvider>(context, listen: false).currentCity;
    return _cityNames[currentCity] ?? 'Самара';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateMapForCurrentCity();
    });
  }

  void _updateMapForCurrentCity() {
    if (_controller != null) {
      _controller.moveCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: _center, zoom: 12),
        ),
      );
      setState(() {
        _mapObjects.clear();
      });
    }
  }

  Future<void> _searchPlaces(String query) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    final cameraPos = await _controller.getCameraPosition();
    final lat = cameraPos.target.latitude;
    final lon = cameraPos.target.longitude;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Ищем '$query' в $_currentCityName..."),
        duration: const Duration(seconds: 2),
      ),
    );

    try {
      // Используем Geocoder API для поиска организаций
      final searchQuery = '$query $_currentCityName';
      final url = Uri.parse(
          'https://geocode-maps.yandex.ru/1.x/?apikey=$_geocoderApiKey&geocode=$searchQuery&format=json&results=20&ll=$lon,$lat&spn=0.1,0.1&rspn=1'
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final geoObjectCollection = data['response']['GeoObjectCollection'];
        final featureMember = geoObjectCollection['featureMember'] as List;

        setState(() {
          _mapObjects.clear();

          for (var member in featureMember) {
            final geoObject = member['GeoObject'];
            final pointStr = geoObject['Point']['pos'].toString().split(' ');
            final longitude = double.parse(pointStr[0]);
            final latitude = double.parse(pointStr[1]);

            final point = Point(latitude: latitude, longitude: longitude);
            final name = geoObject['name'] ?? 'Без названия';
            final description = geoObject['description'] ?? '';
            final address = geoObject['metaDataProperty']['GeocoderMetaData']['text'] ?? 'Адрес не указан';

            // Создаем метку с информацией
            final placemark = PlacemarkMapObject(
              mapId: MapObjectId('place_${DateTime.now().millisecondsSinceEpoch}_${member.hashCode}'),
              point: point,
              opacity: 1,
              icon: PlacemarkIcon.single(
                PlacemarkIconStyle(
                  image: BitmapDescriptor.fromAssetImage('assets/pin.png'),
                  scale: 1.5,
                ),
              ),
              onTap: (obj, point) {
                _showLocationDetails(name, address, description, point);
              },
            );

            _mapObjects.add(placemark);
          }
        });

        if (featureMember.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Ничего не найдено")),
          );
        }
      } else {
        throw Exception('Ошибка загрузки данных');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка поиска: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showLocationDetails(String name, String address, String description, Point point) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.electricCyan, AppColors.vibrantPurple],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: AppColors.microText),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (description.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(Icons.info, color: AppColors.electricCyan, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        description,
                        style: const TextStyle(color: AppColors.lightGray),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  const Icon(Icons.location_on, color: AppColors.electricCyan, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      address,
                      style: const TextStyle(color: AppColors.lightGray),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _buildRoute(point);
                      },
                      icon: const Icon(Icons.directions),
                      label: const Text('ПОСТРОИТЬ МАРШРУТ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.electricCyan,
                        foregroundColor: AppColors.cosmicBlack,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _buildRoute(Point destination) async {
    try {
      final currentLocation = await _controller.getCameraPosition();
      final startPoint = currentLocation.target;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Построение маршрута...'),
          duration: Duration(seconds: 1),
        ),
      );

      // Формируем URL для Яндекс.Карт
      final yandexMapsUrl = Uri.parse(
          'yandexmaps://maps.yandex.ru/?pt=${destination.longitude},${destination.latitude}&z=15'
      );

      // Альтернативный URL для веб-версии
      final webUrl = Uri.parse(
          'https://yandex.ru/maps/?pt=${destination.longitude},${destination.latitude}&z=15'
      );

      // Показываем диалог с выбором действия
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          title: const Text('Построить маршрут', style: TextStyle(color: AppColors.white)),
          content: const Text(
            'Выберите способ построения маршрута',
            style: TextStyle(color: AppColors.lightGray),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена', style: TextStyle(color: AppColors.microText)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                // Пытаемся открыть Яндекс.Карты
                if (await canLaunchUrl(yandexMapsUrl)) {
                  await launchUrl(yandexMapsUrl);
                } else if (await canLaunchUrl(webUrl)) {
                  await launchUrl(webUrl);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Не удалось открыть карты')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricCyan,
                foregroundColor: AppColors.cosmicBlack,
              ),
              child: const Text('Открыть маршрут'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка построения маршрута: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = Provider.of<AuthProvider>(context);

    // Слушаем изменения города
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller != null) {
        _updateMapForCurrentCity();
      }
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.cosmicBlack : const Color(0xFFF5F5F7),
      body: Stack(
        children: [
          YandexMap(
            onMapCreated: (controller) {
              _controller = controller;
              _controller.moveCamera(
                CameraUpdate.newCameraPosition(
                  CameraPosition(target: _center, zoom: 12),
                ),
              );
            },
            mapObjects: _mapObjects,
            onMapTap: (point) {
              // Скрываем выделение при тапе на карту
              setState(() {});
            },
          ),

          // Поиск
          _buildHeader(isDark),

          // Быстрые кнопки
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildQuickButton("МФЦ", Icons.account_balance, isDark),
                  _buildQuickButton("Парки", Icons.park, isDark),
                  _buildQuickButton("Аптеки", Icons.local_pharmacy, isDark),
                  _buildQuickButton("Магазины", Icons.shopping_cart, isDark),
                  _buildQuickButton("Заправки", Icons.local_gas_station, isDark),
                  _buildQuickButton("Рестораны", Icons.restaurant, isDark),
                  _buildQuickButton("Музеи", Icons.museum, isDark),
                ],
              ),
            ),
          ),

          // Индикатор загрузки
          if (_isLoading)
            const Positioned(
              bottom: 150,
              left: 0,
              right: 0,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.electricCyan),
                ),
              ),
            ),

          // Информация о текущем городе
          Positioned(
            top: 120,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E).withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.electricCyan.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_city, color: AppColors.electricCyan, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _currentCityName,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }

  Widget _buildQuickButton(String label, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : () => _searchPlaces(label),
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
          foregroundColor: isDark ? Colors.white : Colors.black87,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          elevation: 4,
          disabledBackgroundColor: isDark ? const Color(0xFF2A2A3C) : Colors.grey[300],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: TextField(
          onSubmitted: _searchPlaces,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: InputDecoration(
            hintText: 'Поиск мест в $_currentCityName...',
            hintStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
            fillColor: isDark ? const Color(0xFF0C0C1C).withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.9),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            prefixIcon: Icon(Icons.search, color: isDark ? Colors.white70 : Colors.black54),
            suffixIcon: _isLoading
                ? const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                : null,
          ),
        ),
      ),
    );
  }
}