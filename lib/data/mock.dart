import 'package:flutter/widgets.dart';

import '../theme/icons.dart';

import '../theme/assets.dart';

/// Static demo content from the design canvas. The UI reads only from here
/// until the API is wired back in.

class Plant {
  const Plant({
    required this.id,
    required this.name,
    required this.image,
    required this.room,
    required this.health,
    this.species = '',
    this.family = '',
    this.origin = '',
    this.petSafe = false,
    this.waterDays = 7,
    this.light = 'Bright',
    this.lightNote = 'indirect',
    this.temp = '18–29',
    this.humidity = '50%+',
    this.nextWater = 'Today',
    this.displayName,
  });

  final String id;
  final String name;

  /// Name with a manual line break for big headings.
  final String? displayName;
  final String image;
  final String room;
  final int health;
  final String species;
  final String family;
  final String origin;
  final bool petSafe;
  final int waterDays;
  final String light;
  final String lightNote;
  final String temp;
  final String humidity;
  final String nextWater;

  bool get healthy => health >= 70;

  /// Background and vertical crop used for square thumbnails.
  Color get thumbBg => switch (image) {
    PPImg.monsteraTall || PPImg.snake => const Color(0xFFEFDFA9),
    _ => const Color(0xFFC5E0B7),
  };
  double get thumbY => switch (image) {
    PPImg.monsteraTall || PPImg.bird => -.88,
    PPImg.pothos => -.72,
    PPImg.snake => .1,
    _ => -.5,
  };

  String get searchText => '$name $room $species'.toLowerCase();
}

const plants = <Plant>[
  Plant(
    id: 'little-monstera',
    name: 'Little Monstera',
    image: PPImg.monsteraTall,
    room: 'Bedroom',
    health: 58,
    species: 'Monstera adansonii',
    family: 'Araceae',
    origin: 'Central and South America',
  ),
  Plant(
    id: 'monstera',
    name: 'Monstera',
    image: PPImg.monstera,
    room: 'Living room',
    health: 86,
    species: 'Monstera deliciosa',
    family: 'Araceae',
    origin: 'Mexico to Panama',
  ),
  Plant(
    id: 'bird',
    name: 'Bird of paradise',
    displayName: 'Bird\nof paradise',
    image: PPImg.bird,
    room: 'Living room',
    health: 64,
    species: 'Strelitzia nicolai',
    family: 'Strelitziaceae',
    origin: 'South Africa',
  ),
  Plant(
    id: 'pothos',
    name: 'Pothos',
    image: PPImg.pothos,
    room: 'Kitchen',
    health: 80,
    species: 'Epipremnum aureum',
    family: 'Araceae',
    origin: 'French Polynesia',
  ),
  Plant(
    id: 'snake',
    name: 'Snake plant',
    displayName: 'Snake\nplant',
    image: PPImg.snake,
    room: 'Bedroom',
    health: 92,
    species: 'Dracaena trifasciata',
    family: 'Asparagaceae',
    origin: 'West Africa',
    petSafe: false,
    waterDays: 14,
  ),
];

Plant plantById(String id) =>
    plants.firstWhere((p) => p.id == id, orElse: () => plants[1]);

/// Garden grid order on Home: left column, right column.
const homeLeft = ['little-monstera', 'monstera'];
const homeRight = ['bird', 'pothos', 'snake'];

enum CareKind { water, mist, rotate, fertilize, repot }

extension CareKindX on CareKind {
  String get label => switch (this) {
    CareKind.water => 'Water',
    CareKind.mist => 'Mist',
    CareKind.rotate => 'Rotate',
    CareKind.fertilize => 'Fertilize',
    CareKind.repot => 'Repot',
  };

  String get past => switch (this) {
    CareKind.water => 'watered',
    CareKind.mist => 'misted',
    CareKind.rotate => 'rotated',
    CareKind.fertilize => 'fertilized',
    CareKind.repot => 'repotted',
  };

  IconData get icon => switch (this) {
    CareKind.water => PPIcons.droplets,
    CareKind.mist => PPIcons.sprayCan,
    CareKind.rotate => PPIcons.rotateCw,
    CareKind.fertilize => PPIcons.flaskConical,
    CareKind.repot => PPIcons.shovel,
  };
}

class CareTask {
  const CareTask(
    this.plantId,
    this.kind,
    this.when, {
    this.image,
    this.imageHeight = 214,
    this.imageLeft = 30,
    this.imageTop,
  });
  final String plantId;
  final CareKind kind;
  final String when;
  final String? image;
  final double imageHeight;
  final double imageLeft;
  final double? imageTop;

  Plant get plant => plantById(plantId);
}

const todayTasks = <CareTask>[
  CareTask(
    'monstera',
    CareKind.water,
    'Due at 8:00',
    imageHeight: 214,
    imageLeft: 30,
  ),
  CareTask(
    'bird',
    CareKind.mist,
    'Due at 9:00',
    imageHeight: 226,
    imageLeft: 36,
  ),
  CareTask(
    'pothos',
    CareKind.rotate,
    'Today at 10:00',
    imageHeight: 246,
    imageLeft: 46,
    imageTop: 8,
  ),
  CareTask(
    'snake',
    CareKind.fertilize,
    'Today at 18:00',
    imageHeight: 230,
    imageLeft: 40,
  ),
];

class Post {
  const Post({
    required this.author,
    required this.initial,
    required this.avatar,
    required this.tag,
    required this.time,
    required this.text,
    required this.likes,
    required this.comments,
    this.image,
    this.imageBg,
    this.imageHeight = 262,
    this.imageBottom = -46,
    this.liked = false,
  });

  final String author;
  final String initial;
  final Color avatar;
  final String tag;
  final String time;
  final String text;
  final int likes;
  final int comments;
  final String? image;
  final Color? imageBg;
  final double imageHeight;
  final double imageBottom;
  final bool liked;
}

const posts = <Post>[
  Post(
    author: 'Hanna Tesfaye',
    initial: 'H',
    avatar: Color(0xFFEFDFA9),
    tag: 'Showcase',
    time: '2 h',
    text: 'Three new leaves since October!',
    likes: 23,
    comments: 6,
    image: PPImg.snake,
    imageBg: Color(0xFFEFDFA9),
    liked: true,
  ),
  Post(
    author: 'Dawit Alemu',
    initial: 'D',
    avatar: Color(0xFFC5E0B7),
    tag: 'Q&A',
    time: '5 h',
    text: 'Does tap water give calatheas brown edges?',
    likes: 8,
    comments: 5,
  ),
  Post(
    author: 'Meron Haile',
    initial: 'M',
    avatar: Color(0xFFA9D397),
    tag: 'Tips',
    time: 'Yesterday',
    text: 'Turn your plants a little each week so they grow straight.',
    likes: 31,
    comments: 4,
    image: PPImg.bird,
    imageBg: Color(0xFF0A7062),
    imageHeight: 292,
    imageBottom: -60,
  ),
];

const userName = 'Selam Bekele';
const userFirst = 'Selam';
const userEmail = 'selam@example.com';
const userCity = 'Addis Ababa';
