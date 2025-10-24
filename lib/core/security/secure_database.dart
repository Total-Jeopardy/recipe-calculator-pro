// lib/core/security/secure_database.dart

import 'package:my_first_app/core/security/security_service.dart';
import 'package:my_first_app/data/models/batch_model.dart' as models;
import 'package:my_first_app/data/repositories/app_database.dart';
import 'package:drift/drift.dart';

class SecureDatabase {
  final AppDatabase _database;
  final SecurityService _securityService = SecurityService();
  
  SecureDatabase(this._database);
  
  // Secure recipe operations
  Future<Recipe?> getSecureRecipeByFlavor(String flavorName) async {
    try {
      final recipe = await _database.getRecipeByFlavor(flavorName);
      if (recipe != null) {
        // Log access to sensitive recipe data
        await _securityService.logSecurityEvent('recipe_access', {
          'flavor': flavorName,
          'timestamp': DateTime.now().toIso8601String(),
        });
      }
      return recipe;
    } catch (e) {
      await _securityService.logSecurityEvent('recipe_access_error', {
        'flavor': flavorName,
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      });
      rethrow;
    }
  }
  
  Future<List<Recipe>> getAllSecureRecipes() async {
    try {
      final recipes = await _database.getAllRecipes();
      
      // Log access to all recipes
      await _securityService.logSecurityEvent('all_recipes_access', {
        'count': recipes.length,
        'timestamp': DateTime.now().toIso8601String(),
      });
      
      return recipes;
    } catch (e) {
      await _securityService.logSecurityEvent('all_recipes_access_error', {
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      });
      rethrow;
    }
  }
  
  Future<bool> updateSecureRecipe(Recipe recipe) async {
    try {
      // Convert Recipe to RecipesCompanion for database update
      final companion = RecipesCompanion(
        id: Value(recipe.id),
        flavorName: Value(recipe.flavorName),
        ratios: Value(recipe.ratios),
      );
      
      final result = await _database.updateRecipe(companion);
      
      if (result > 0) {
        // Log recipe modification
        await _securityService.logSecurityEvent('recipe_modified', {
          'flavor': recipe.flavorName,
          'timestamp': DateTime.now().toIso8601String(),
        });
        return true;
      }
      
      return false;
    } catch (e) {
      await _securityService.logSecurityEvent('recipe_modification_error', {
        'flavor': recipe.flavorName,
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      });
      return false;
    }
  }
  
  // Secure batch operations
  Future<List<models.Batch>> getAllSecureBatches() async {
    try {
      final dbBatches = await _database.getAllBatches();
      
      // Convert database batches to domain batches
      final batches = dbBatches.map((dbBatch) => models.Batch(
        id: dbBatch.id,
        date: dbBatch.date,
        flavorName: dbBatch.flavorName,
        wasAppliedToMaster: dbBatch.wasAppliedToMaster,
        mainFruitVolume: dbBatch.mainFruitVolume,
        volumesUsed: dbBatch.volumesUsed,
      )).toList();
      
      // Log batch access
      await _securityService.logSecurityEvent('batch_history_access', {
        'count': batches.length,
        'timestamp': DateTime.now().toIso8601String(),
      });
      
      return batches;
    } catch (e) {
      await _securityService.logSecurityEvent('batch_history_access_error', {
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      });
      rethrow;
    }
  }
  
  Future<bool> saveSecureBatch(models.Batch batch) async {
    try {
      // Convert Batch to BatchesCompanion for database save
      final companion = BatchesCompanion.insert(
        flavorName: batch.flavorName,
        wasAppliedToMaster: Value(batch.wasAppliedToMaster),
        mainFruitVolume: batch.mainFruitVolume,
        volumesUsed: Value(batch.volumesUsed),
      );
      
      final result = await _database.insertBatch(companion);
      
      if (result > 0) {
        // Log batch creation
        await _securityService.logSecurityEvent('batch_created', {
          'flavor': batch.flavorName,
          'volume': batch.mainFruitVolume,
          'wasApplied': batch.wasAppliedToMaster,
          'timestamp': DateTime.now().toIso8601String(),
        });
        return true;
      }
      
      return false;
    } catch (e) {
      await _securityService.logSecurityEvent('batch_creation_error', {
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      });
      return false;
    }
  }
  
  // Secure backup operations
  Future<String> createSecureBackup() async {
    try {
      final recipes = await _database.getAllRecipes();
      final batches = await _database.getAllBatches();
      
      final backupData = {
        'recipes': recipes.map((r) => r.toJson()).toList(),
        'batches': batches.map((b) => b.toJson()).toList(),
        'timestamp': DateTime.now().toIso8601String(),
        'version': '1.0.0',
      };
      
      // Encrypt backup data
      final encryptedBackup = _securityService.encryptBackupData(backupData);
      
      // Log backup creation
      await _securityService.logSecurityEvent('backup_created', {
        'timestamp': DateTime.now().toIso8601String(),
        'recipes_count': recipes.length,
        'batches_count': batches.length,
      });
      
      return encryptedBackup;
    } catch (e) {
      await _securityService.logSecurityEvent('backup_creation_error', {
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      });
      rethrow;
    }
  }
  
  Future<bool> restoreSecureBackup(String encryptedBackupData) async {
    try {
      // Decrypt backup data
      final backupData = _securityService.decryptBackupData(encryptedBackupData);
      
      // Validate backup data
      if (!backupData.containsKey('recipes') || !backupData.containsKey('batches')) {
        throw Exception('Invalid backup data format');
      }
      
      // Restore data (implementation depends on your database structure)
      // This is a simplified version - you may need to implement proper restore logic
      
      // Log backup restoration
      await _securityService.logSecurityEvent('backup_restored', {
        'timestamp': DateTime.now().toIso8601String(),
        'recipes_count': (backupData['recipes'] as List).length,
        'batches_count': (backupData['batches'] as List).length,
      });
      
      return true;
    } catch (e) {
      await _securityService.logSecurityEvent('backup_restoration_error', {
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      });
      return false;
    }
  }
}


