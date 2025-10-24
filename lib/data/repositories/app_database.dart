import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

// ============================================
// TABLES
// ============================================

class Recipes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get flavorName => text().unique()();
  TextColumn get ratios => text().map(const MapConverter()).withDefault(const Constant('{}'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class Batches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get flavorName => text()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  // avoid recursive getter usage in table constraint — validate >0 in app logic instead
  RealColumn get mainFruitVolume => real()();
  TextColumn get volumesUsed => text().map(const MapConverter()).withDefault(const Constant('{}'))();
  BoolColumn get wasAppliedToMaster =>
      boolean().withDefault(const Constant(false))();
}

// ============================================
// CONVERTER
// ============================================

class MapConverter extends TypeConverter<Map<String, double>, String> {
  const MapConverter();

  @override
  Map<String, double> fromSql(String? fromDb) {
    if (fromDb == null || fromDb.isEmpty) {
      return <String, double>{};
    }
    try {
      final decoded = jsonDecode(fromDb) as Map<String, dynamic>;
      final result = <String, double>{};

      decoded.forEach((key, value) {
        if (value is num) {
          result[key] = value.toDouble();
        } else if (value is String) {
          // Try to parse string values that might be numbers
          final parsed = double.tryParse(value);
          if (parsed != null) {
            result[key] = parsed;
          }
        }
      });

      return result;
    } catch (e) {
      // Return empty map on any parsing error
      return <String, double>{};
    }
  }

  @override
  String toSql(Map<String, double>? value) {
    if (value == null) return '{}';
    // Ensure all values are valid before encoding
    final sanitizedMap = value.map(
      (key, value) => MapEntry(key, value.isFinite ? value : 0.0),
    );
    return jsonEncode(sanitizedMap);
  }
}

// ============================================
// DATABASE
// ============================================

@DriftDatabase(tables: [Recipes, Batches])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await _seedRecipes();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Add any future migration steps here
        if (from < 1) {
          await _seedRecipes();
        }
      },
      beforeOpen: (details) async {
        // Validate database before opening. Always try to fix any NULL JSON
        // columns that would break generated mappers which assume non-null.
        try {
          // If the DB was just created, seed it (safe to call regardless).
          if (details.wasCreated) {
            await _seedRecipes();
          }

          // Ensure 'ratios' in recipes is not NULL (set to empty JSON object)
          // and 'volumes_used' in batches is not NULL. Use raw SQL and
          // swallow failures so this is safe across DB versions.
          try {
            await customStatement(
              "UPDATE recipes SET ratios = '{}' WHERE ratios IS NULL;",
            );
          } catch (e) {
            // ignore: do not block startup on this
            print('Info: could not sanitize recipes.ratios: $e');
          }

          try {
            await customStatement(
              "UPDATE batches SET volumes_used = '{}' WHERE volumes_used IS NULL;",
            );
          } catch (e) {
            print('Info: could not sanitize batches.volumes_used: $e');
          }
        } catch (e) {
          // Top-level catch to ensure migration doesn't throw here
          print('Warning: beforeOpen migration cleanup failed: $e');
        }
      },
    );
  }

  Future<void> _seedRecipes() async {
    // Use batch for efficient inserts; insertOrIgnore prevents duplicate flavor errors
    await batch((b) {
      b.insertAll(recipes, [
        RecipesCompanion.insert(
          flavorName: "CLASSIC SMOOTHIE",
          ratios: Value({"strawberry": 0.4, "banana": 0.3, "yogurt": 0.2, "honey": 0.1}),
        ),
        RecipesCompanion.insert(
          flavorName: "ENERGY BOOST",
          ratios: Value({"orange": 0.5, "carrot": 0.3, "ginger": 0.1, "lemon": 0.1}),
        ),
        RecipesCompanion.insert(
          flavorName: "TROPICAL BLEND",
          ratios: Value({"mango": 0.4, "pineapple": 0.4, "coconut": 0.2}),
        ),
      ], mode: InsertMode.insertOrIgnore);
    });
  }

  // ============================================
  // QUERIES
  // ============================================
  // Helper that ensures JSON columns are not NULL in existing rows.
  Future<void> _sanitizeNullJsonColumns() async {
    try {
      await customStatement(
        "UPDATE recipes SET ratios = '{}' WHERE ratios IS NULL;",
      );
    } catch (_) {}
    try {
      await customStatement(
        "UPDATE batches SET volumes_used = '{}' WHERE volumes_used IS NULL;",
      );
    } catch (_) {}
  }

  Future<Recipe?> getRecipeByFlavor(String flavorName) async {
    try {
      final result = await (select(
        recipes,
      )..where((tbl) => tbl.flavorName.equals(flavorName))).getSingleOrNull();
      return result;
    } catch (e) {
      // Likely a mapping error due to NULL JSON; try to sanitize and retry once
      print('getRecipeByFlavor failed, sanitizing DB: $e');
      await _sanitizeNullJsonColumns();
      try {
        final result = await (select(
          recipes,
        )..where((tbl) => tbl.flavorName.equals(flavorName))).getSingleOrNull();
        return result;
      } catch (e2) {
        print('getRecipeByFlavor retry failed: $e2');
        // Return null instead of rethrowing to prevent crashes
        return null;
      }
    }
  }

  Future<List<Recipe>> getAllRecipes() async {
    try {
      return await select(recipes).get();
    } catch (e) {
      print('getAllRecipes failed, sanitizing DB: $e');
      await _sanitizeNullJsonColumns();
      try {
        return await select(recipes).get();
      } catch (e2) {
        print('getAllRecipes retry failed: $e2');
        // Return empty list instead of rethrowing to prevent crashes
        return [];
      }
    }
  }

  Future<int> updateRecipe(RecipesCompanion recipe) {
    return (update(recipes)..where((tbl) => tbl.id.equals(recipe.id.value)))
        .write(recipe.copyWith(updatedAt: Value(DateTime.now())));
  }

  Future<int> insertBatch(BatchesCompanion batch) =>
      into(batches).insert(batch);

  Future<void> deleteBatch(int id) {
    return (delete(batches)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<List<Batche>> getBatchesByFlavor(String flavorName) async {
    try {
      return await (select(batches)
            ..where((tbl) => tbl.flavorName.equals(flavorName))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.date)]))
          .get();
    } catch (e) {
      print('getBatchesByFlavor failed, sanitizing DB: $e');
      await _sanitizeNullJsonColumns();
      return await (select(batches)
            ..where((tbl) => tbl.flavorName.equals(flavorName))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.date)]))
          .get();
    }
  }

  Future<List<Batche>> getAllBatches() async {
    try {
      return await (select(
        batches,
      )..orderBy([(tbl) => OrderingTerm.desc(tbl.date)])).get();
    } catch (e) {
      print('getAllBatches failed, sanitizing DB: $e');
      await _sanitizeNullJsonColumns();
      return await (select(
        batches,
      )..orderBy([(tbl) => OrderingTerm.desc(tbl.date)])).get();
    }
  }

  Future<Batche?> getBatchById(int id) async {
    try {
      return await (select(
        batches,
      )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    } catch (e) {
      print('getBatchById failed, sanitizing DB: $e');
      await _sanitizeNullJsonColumns();
      return await (select(
        batches,
      )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    }
  }

  Future<void> applyBatchToMasterFormula(int batchId, double alpha) async {
    final batch = await getBatchById(batchId);
    if (batch == null || batch.wasAppliedToMaster) return;

    final recipe = await getRecipeByFlavor(batch.flavorName);
    if (recipe == null) return;

    final Map<String, double> newRatios = <String, double>{};
    final recipeRatios = recipe.ratios; // Map<String,double>
    final batchVolumes = batch.volumesUsed; // Map<String,double>

    for (final fruit in recipeRatios.keys) {
      final currentRatio = recipeRatios[fruit] ?? 0.0;
      final batchVolumeForFruit = batchVolumes[fruit];

      // Safely calculate the batch ratio. If the fruit wasn't in the batch,
      // its contribution to the new ratio is based on the current ratio.
      final double batchRatio =
          (batchVolumeForFruit != null && batch.mainFruitVolume > 0)
          ? batchVolumeForFruit / batch.mainFruitVolume
          : currentRatio;

      newRatios[fruit] = (currentRatio * (1 - alpha)) + (batchRatio * alpha);
    }

    await updateRecipe(
      RecipesCompanion(id: Value(recipe.id), ratios: Value(newRatios)),
    );

    await (update(batches)..where((tbl) => tbl.id.equals(batchId))).write(
      BatchesCompanion(wasAppliedToMaster: Value(true)),
    );
  }
}

// Use a LazyDatabase that creates a NativeDatabase in the app documents dir
QueryExecutor _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/recipe_calculator_db.sqlite');
    return NativeDatabase(file);
  });
}
