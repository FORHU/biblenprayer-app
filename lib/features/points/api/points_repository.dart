import '../models/points.dart';

/// Points: balance, purchases, book downloads and love gifts. `MockPointsRepository` stands in
/// until the API (and real in-app purchase) exists. Points never turn back into cash.
abstract interface class PointsRepository {
  Future<Wallet> fetchWallet();
  Future<void> buyPack(PointPack pack);
  Future<void> downloadBook(String book, int cost);
  Future<void> sendLoveGift({required int amount, required int recipients});
}
