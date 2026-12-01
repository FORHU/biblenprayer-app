/// One person's recording of one verse. A verse can have many; the most-liked plays in the Bible.
class Take {
  const Take({required this.id, required this.readerId, required this.likes, required this.seconds});

  final String id;

  /// The reader's person id, or null when the take is yours.
  final String? readerId;
  final int likes;
  final int seconds;

  bool get isMine => readerId == null;

  Take copyWith({int? likes}) => Take(id: id, readerId: readerId, likes: likes ?? this.likes, seconds: seconds);
}
