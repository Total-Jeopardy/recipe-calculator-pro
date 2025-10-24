// lib/domain/models/batch_model.dart

class Batch {
  final int id;
  final DateTime date;
  final String flavorName;
  final bool wasAppliedToMaster;
  final double mainFruitVolume;
  final Map<String, double> volumesUsed; // Added this line

  Batch({
    required this.id,
    required this.date,
    required this.flavorName,
    required this.wasAppliedToMaster,
    required this.mainFruitVolume,
    required this.volumesUsed, // Added this line
  });

  // Factory constructor to create from database entity
  factory Batch.fromDatabase(dynamic dbBatch) {
    return Batch(
      id: dbBatch.id,
      date: dbBatch.date,
      flavorName: dbBatch.flavorName,
      wasAppliedToMaster: dbBatch.wasAppliedToMaster,
      mainFruitVolume: dbBatch.mainFruitVolume,
      volumesUsed: dbBatch.volumesUsed, // Added this line
    );
  }
}
