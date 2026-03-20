import 'package:flutter/material.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CityMap extends StatefulWidget {
  const CityMap({super.key});

  @override
  State<CityMap> createState() => _CityMapState();
}

class _CityMapState extends State<CityMap> {
  late YandexMapController _controller;
  final List<MapObject> _mapObjects = [];

  // Ключ для поиска организаций
  final String _searchApiKey = "c58702b1-c779-4889-83e6-f9c9e61967d1";

  // Начальная точка (Москва)
  final Point _center = const Point(latitude: 55.751244, longitude: 37.618423);

  Future<void> _searchPlaces(String query) async {
    final cameraPos = await _controller.getCameraPosition();
    final lat = cameraPos.target.latitude;
    final lon = cameraPos.target.longitude;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Ищем '$query'...")),
    );

    try {
      final url = Uri.parse(
        'https://search-maps.yandex.ru/v1/?text=$query&ll=$lon,$lat&spn=0.1,0.1&lang=ru_RU&apikey=$_searchApiKey'
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final features = data['features'] as List;

        setState(() {
          _mapObjects.clear();

          for (var feature in features) {
            final coordinates = feature['geometry']['coordinates'] as List;

            final point = Point(
              latitude: coordinates[1],
              longitude: coordinates[0],
            );

            // В версии 4.x используется 'point' вместо 'geometry'
            final placemark = PlacemarkMapObject(
              mapId: MapObjectId('place_${feature['properties']['CompanyMetaData']['id']}'),
              point: point,
              icon: PlacemarkIcon.single(
                PlacemarkIconStyle(
                  image: BitmapDescriptor.fromAssetImage('assets/pin.png'),
                  scale: 1.5,
                ),
              ),
              onTap: (obj, point) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(feature['properties']['name'])),
                );
              },
            );

            _mapObjects.add(placemark);
          }
        });

        if (features.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ничего не найдено")));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Ошибка: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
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
              // Если метод не поддерживается, он просто не сработает в этой версии
              try {
                // В некоторых версиях 4.x метод может отсутствовать или называться иначе
                // Оставляем пустую заглушку, если не уверены в имени метода для этой версии
              } catch (_) {}
            },
            mapObjects: _mapObjects,
          ),

          // Поиск
          _buildHeader(isDark),

          // Быстрые кнопки
          Positioned(
            bottom: 110,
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickButton(String label, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ElevatedButton.icon(
        onPressed: () => _searchPlaces(label),
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
          foregroundColor: isDark ? Colors.white : Colors.black87,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 4,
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
            hintText: 'Поиск мест...',
            hintStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
            fillColor: isDark ? const Color(0xFF0C0C1C).withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.9),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            prefixIcon: Icon(Icons.search, color: isDark ? Colors.white70 : Colors.black54),
          ),
        ),
      ),
    );
  }
}