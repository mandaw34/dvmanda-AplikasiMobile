import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:resepku/main.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/providers/settings_provider.dart';
import 'package:resepku/services/recipe_service.dart';
import 'package:resepku/widgets/recipe_grid_card.dart';
import 'package:resepku/widgets/recipe_tile.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fakes.dart';
import 'fixtures.dart';

Widget buildApp(
  http.Client client, {
  MemoryFavoriteStore? store,
  SettingsProvider? settings,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (context) => settings ?? SettingsProvider(),
      ),
      ChangeNotifierProvider(
        create: (context) =>
            FavoriteProvider(store ?? MemoryFavoriteStore())..load(),
      ),
      Provider(create: (context) => RecipeService(client: client)),
    ],
    child: const ResepKuApp(),
  );
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Home menampilkan daftar resep dari server', (tester) async {
    usePhoneSize(tester);

    await tester.pumpWidget(buildApp(okClient()));
    await tester.pumpAndSettle();

    expect(find.text('Classic Margherita Pizza'), findsOneWidget);
    expect(find.text('Vegetarian Stir-Fry'), findsOneWidget);
    expect(find.byType(RecipeTile), findsWidgets);
  });

  testWidgets('Tombol grid mengubah tampilan menjadi grid', (tester) async {
    usePhoneSize(tester);

    await tester.pumpWidget(buildApp(okClient()));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeTile), findsWidgets);

    await tester.tap(find.byTooltip('Tampilan grid'));
    await tester.pumpAndSettle();

    expect(find.byType(RecipeGridCard), findsWidgets);
    expect(find.byType(RecipeTile), findsNothing);
  });

  testWidgets('Pilihan grid dibaca dari SharedPreferences saat aplikasi dibuka',
      (tester) async {
    usePhoneSize(tester);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(
      {SettingsProvider.keyGrid: true},
    );
    final settings = SettingsProvider();
    await settings.load();

    await tester.pumpWidget(buildApp(okClient(), settings: settings));
    await tester.pumpAndSettle();

    expect(find.byType(RecipeGridCard), findsWidgets);
    expect(find.byType(RecipeTile), findsNothing);
  });

  testWidgets('Favorit dan catatan yang tersimpan tampil saat aplikasi dibuka',
      (tester) async {
    usePhoneSize(tester);
    final store = MemoryFavoriteStore([sampleFavorite(note: 'Tambah keju')]);

    await tester.pumpWidget(buildApp(okClient(), store: store));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byTooltip('Favorit saya'));
    await tester.pumpAndSettle();

    expect(find.text('Classic Margherita Pizza'), findsOneWidget);
    expect(find.textContaining('Tambah keju'), findsOneWidget);
  });
}
