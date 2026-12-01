import 'dart:ui' show Color;

/// Someone who reads verses or prays.
class Person {
  const Person({required this.id, required this.name, required this.city, required this.church, required this.color});

  final String id;
  final String name;
  final String city;
  final String church;

  /// The avatar colour behind their initials.
  final Color color;

  String get initials => name.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0]).join();

  String get firstName => name.split(' ').first;
}

/// Example people from the prototype. The real API will send readers with each take and prayer.
const mockPeople = <Person>[
  Person(id: 'p0', name: 'Maria Santos', city: 'Davao', church: 'Davao Victory Church', color: Color(0xFFC9875E)),
  Person(id: 'p1', name: 'Kim Ji-hoon', city: 'Seoul', church: 'Onnuri Church', color: Color(0xFF7E989E)),
  Person(id: 'p2', name: 'Lola Remedios', city: 'Baguio', church: 'Baguio Cathedral', color: Color(0xFF9C6B52)),
  Person(id: 'p3', name: 'Joshua Reyes', city: 'Cebu', church: 'Cebu Grace Fellowship', color: Color(0xFF56705A)),
  Person(id: 'p4', name: 'Anna Müller', city: 'Munich', church: 'St. Paul Gemeinde', color: Color(0xFF8D7A6E)),
  Person(id: 'p5', name: 'Pastor Ben', city: 'Manila', church: 'Manila Bible Church', color: Color(0xFF3D312C)),
  Person(id: 'p6', name: 'Grace Lim', city: 'Singapore', church: 'Bethesda Chapel', color: Color(0xFFB48A6A)),
  Person(id: 'p7', name: 'Tito Ramon', city: 'Iloilo', church: 'Iloilo Baptist', color: Color(0xFF6F7F5C)),
];

final _byId = {for (final p in mockPeople) p.id: p};

Person personById(String id) => _byId[id] ?? (throw ArgumentError.value(id, 'id', 'No such person'));
