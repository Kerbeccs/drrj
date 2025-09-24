import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

/// Migration script to update existing ride request documents
/// with the new userId and adRidesId fields
class MigrationScript {
  final FirebaseService _firebaseService = FirebaseService();

  /// Run the migration to update existing ride requests and drivers
  Future<void> runMigration() async {
    print('🚀 Starting migration of documents...');

    try {
      // First, migrate drivers from users collection to drivers collection
      print('🔄 Migrating drivers from users to drivers collection...');
      await _firebaseService.migrateDriversFromUsers();

      // Migrate ride requests
      print('📝 Migrating ride requests...');
      await _firebaseService.migrateRideRequests();

      // Add adRidesId field to existing drivers
      print('🔧 Adding adRidesId field to existing drivers...');
      await _firebaseService.addAdRidesIdToExistingDrivers();

      print('✅ Migration completed successfully!');
    } catch (e) {
      print('❌ Migration failed: $e');
      rethrow;
    }
  }

  /// Migrate driver documents to add adRidesId field
  Future<void> _migrateDrivers() async {
    try {
      print('Starting migration of driver documents...');

      final firestore = FirebaseFirestore.instance;
      final querySnapshot = await firestore.collection('drivers').get();

      int updatedCount = 0;

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        bool needsUpdate = false;
        Map<String, dynamic> updateData = {};

        // Add adRidesId if missing or if it's null (set to empty string)
        if (!data.containsKey('adRidesId') || data['adRidesId'] == null) {
          updateData['adRidesId'] = '';
          needsUpdate = true;
        }

        // Update the document if needed
        if (needsUpdate) {
          await firestore.collection('drivers').doc(doc.id).update(updateData);
          updatedCount++;
          print('Updated driver: ${doc.id}');
        }
      }

      print('Driver migration completed. Updated $updatedCount drivers.');
    } catch (e) {
      print('Error during driver migration: $e');
      rethrow;
    }
  }

  /// Check migration status - count documents with and without new fields
  Future<Map<String, int>> checkMigrationStatus() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final querySnapshot = await firestore.collection('rideRequests').get();

      int totalDocs = querySnapshot.docs.length;
      int docsWithUserId = 0;
      int docsWithAdRidesId = 0;
      int docsWithBothFields = 0;

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        bool hasUserId = data.containsKey('userId') && data['userId'] != null;
        bool hasAdRidesId = data.containsKey('adRidesId');

        if (hasUserId) docsWithUserId++;
        if (hasAdRidesId) docsWithAdRidesId++;
        if (hasUserId && hasAdRidesId) docsWithBothFields++;
      }

      return {
        'total': totalDocs,
        'withUserId': docsWithUserId,
        'withAdRidesId': docsWithAdRidesId,
        'withBothFields': docsWithBothFields,
        'needsMigration': totalDocs - docsWithBothFields,
      };
    } catch (e) {
      print('Error checking migration status: $e');
      return {};
    }
  }

  /// Print migration status report
  Future<void> printMigrationReport() async {
    print('\n📊 Migration Status Report:');
    print('=' * 50);

    final status = await checkMigrationStatus();

    if (status.isNotEmpty) {
      print('Total ride request documents: ${status['total']}');
      print('Documents with userId: ${status['withUserId']}');
      print('Documents with adRidesId: ${status['withAdRidesId']}');
      print('Documents with both fields: ${status['withBothFields']}');
      print('Documents needing migration: ${status['needsMigration']}');

      if (status['needsMigration']! > 0) {
        print('\n⚠️  Some documents still need migration.');
        print('Run runMigration() to update them.');
      } else {
        print('\n✅ All documents are up to date!');
      }
    } else {
      print('❌ Could not retrieve migration status');
    }

    print('=' * 50);
  }
}

/// Example usage:
/// 
/// ```dart
/// void main() async {
///   final migration = MigrationScript();
///   
///   // Check current status
///   await migration.printMigrationReport();
///   
///   // Run migration if needed
///   await migration.runMigration();
///   
///   // Check status again
///   await migration.printMigrationReport();
/// }
/// ```
