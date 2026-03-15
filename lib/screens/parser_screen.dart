import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/parser_provider.dart';
import '../models/parser_models.dart';

class ParserScreen extends StatefulWidget {
  const ParserScreen({super.key});

  @override
  State<ParserScreen> createState() => _ParserScreenState();
}

class _ParserScreenState extends State<ParserScreen> {
  final TextEditingController _searchController = TextEditingController();
  Category? _selectedCategory;

  @override
  void initState() {
    super.initState();
    // Загружаем данные при старте
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ParserProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('База знаний'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ParserProvider>().init(),
          ),
        ],
      ),
      body: Consumer<ParserProvider>(
        builder: (context, provider, child) {
          // Показываем ошибку если сервер недоступен
          if (!provider.isServerAvailable) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.wifi_off,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Сервер недоступен',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.error ?? 'Запустите бэкенд на порту 8001',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.init(),
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            );
          }

          // Показываем загрузку
          if (provider.isLoading && provider.categories.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Поиск
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => provider.search(value),
                  decoration: InputDecoration(
                    hintText: 'Поиск...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              // Категории
              if (provider.categories.isNotEmpty)
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: provider.categories.length,
                    itemBuilder: (context, index) {
                      final category = provider.categories[index];
                      final isSelected = _selectedCategory?.id == category.id;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category.name),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = selected ? category : null;
                            });
                            if (selected) {
                              provider.loadCategoryData(category.file);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),

              // Результаты
              Expanded(
                child: provider.searchResults.isNotEmpty
                    ? _buildList(provider.searchResults)
                    : _buildList(provider.items),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(List<ParserItem> items) {
    if (items.isEmpty) {
      return const Center(
        child: Text('Нет данных'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(item.title),
            subtitle: item.content != null
                ? Text(
              item.content!.length > 100
                  ? '${item.content!.substring(0, 100)}...'
                  : item.content!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
                : null,
            onTap: () {
              // Открыть детали
              _showDetailDialog(context, item);
            },
          ),
        );
      },
    );
  }

  void _showDetailDialog(BuildContext context, ParserItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.content != null)
                Text(item.content!),
              if (item.site != null) ...[
                const SizedBox(height: 16),
                Text('Источник: ${item.site}', style: const TextStyle(color: Colors.grey)),
              ],
              if (item.link.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Ссылка: ${item.link}', style: const TextStyle(color: Colors.blue)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}