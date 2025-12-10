import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/features/favorites/provider/favorites_provider.dart';
import 'package:weather_app/features/home/provider/weather_provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Cities')),
      body: Consumer<FavoritesProvider>(
        builder: (context, favoritesProvider, child) {
          if (favoritesProvider.favoriteCities.isEmpty) {
            return const Center(child: Text('No favorite cities added yet.'));
          }

          return ListView.builder(
            itemCount: favoritesProvider.favoriteCities.length,
            itemBuilder: (context, index) {
              final city = favoritesProvider.favoriteCities[index];
              return ListTile(
                title: Text(city),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    favoritesProvider.removeCity(city);
                  },
                ),
                onTap: () {
                  context.read<WeatherProvider>().fetchWeather(city);
                  Navigator.pop(context); // Assuming this is pushed from Home
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Open search to add favorite
          // For now, we can just show a dialog or navigate to search
          // But search updates the home screen.
          // We might need a separate flow for adding to favorites.
          _showAddCityDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddCityDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add City'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'City Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<FavoritesProvider>().addCity(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
