import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../controllers/home_controller.dart';
import '../controllers/theme_controller.dart';
import '../utils/date_formatter.dart';
import '../routes/app_routes.dart';

/// View untuk Home Page (Menggunakan konsep MVC)
/// Menampilkan list berita dengan kategori
class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // AMBIL THEME

    return GetBuilder<ThemeController>(
      builder: (themeC) => Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor, // ← mengikuti theme

        appBar: AppBar(
          title: const Text('News App - MVC'),
          elevation: 0,
          backgroundColor: theme.appBarTheme.backgroundColor ?? theme.colorScheme.primary, // FIX
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => _showSearchDialog(context),
            ),
            IconButton(
              icon: Icon(
                themeC.isDark.value ? Icons.dark_mode : Icons.light_mode,
              ),
              onPressed: () => themeC.toggleTheme(),
            ),
          ],
        ),

        body: Column(
          children: [
            _buildCategoryTabs(context),

            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: theme.colorScheme.primary,
                    ),
                  );
                }

                if (controller.errorMessage.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 60, color: theme.colorScheme.error),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            controller.errorMessage.value,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: theme.textTheme.bodyMedium!.color),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: controller.fetchNews,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                if (controller.articles.isEmpty) {
                  return Center(
                    child: Text(
                      'Tidak ada berita',
                      style: TextStyle(color: theme.hintColor),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.refreshNews,
                  color: theme.colorScheme.primary,
                  child: ListView.builder(
                    itemCount: controller.articles.length,
                    padding: const EdgeInsets.all(8),
                    itemBuilder: (context, index) {
                      return _buildNewsCard(context, controller.articles[index]);
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget untuk category tabs
  Widget _buildCategoryTabs(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 50,
      color: theme.cardColor,
      child: Obx(() => ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: controller.categories.length,
        itemBuilder: (context, index) {
          final category = controller.categories[index];
          final isSelected = controller.selectedCategory.value == category;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: ChoiceChip(
              label: Text(
                category.toUpperCase(),
                style: TextStyle(
                  color: isSelected ? Colors.white : theme.textTheme.bodyLarge!.color,
                ),
              ),
              selected: isSelected,
              selectedColor: theme.colorScheme.primary,
              backgroundColor: theme.scaffoldBackgroundColor,
              onSelected: (_) => controller.changeCategory(category),
            ),
          );
        },
      )),
    );
  }

  /// Widget untuk card berita
  Widget _buildNewsCard(BuildContext context, article) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: theme.cardColor, // FIX agar ikut dark mode
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),

      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.detail, arguments: article),
        borderRadius: BorderRadius.circular(12),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.urlToImage != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: CachedNetworkImage(
                  imageUrl: article.urlToImage!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: theme.cardColor,
                    child: Center(
                      child: CircularProgressIndicator(color: theme.colorScheme.primary),
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.titleLarge!.color,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 8),

                  if (article.description != null)
                    Text(
                      article.description!,
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.textTheme.bodyMedium!.color,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: theme.hintColor),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          article.author ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.hintColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.access_time, size: 16, color: theme.hintColor),
                      const SizedBox(width: 4),
                      Text(
                        DateFormatter.formatDate(article.publishedAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Dialog untuk search
  void _showSearchDialog(BuildContext context) {
    final theme = Theme.of(context);
    final searchController = TextEditingController();

    Get.dialog(
      AlertDialog(
        backgroundColor: theme.cardColor,
        title: Text('Cari Berita', style: TextStyle(color: theme.textTheme.titleLarge!.color)),
        content: TextField(
          controller: searchController,
          style: TextStyle(color: theme.textTheme.bodyLarge!.color),
          decoration: InputDecoration(
            hintText: 'Masukkan kata kunci...',
            hintStyle: TextStyle(color: theme.hintColor),
            prefixIcon: Icon(Icons.search, color: theme.hintColor),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Batal', style: TextStyle(color: theme.hintColor)),
          ),
          ElevatedButton(
            onPressed: () {
              if (searchController.text.isNotEmpty) {
                controller.searchNews(searchController.text);
                Get.back();
              }
            },
            child: const Text('Cari'),
          ),
        ],
      ),
    );
  }
}
