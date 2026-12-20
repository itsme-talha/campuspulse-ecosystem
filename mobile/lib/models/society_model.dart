import 'event_model.dart';

class SocietyCoordinatorBrief {
  final String id;
  final String fullName;
  final String email;

  SocietyCoordinatorBrief({
    required this.id,
    required this.fullName,
    required this.email,
  });

  factory SocietyCoordinatorBrief.fromJson(Map<String, dynamic> json) {
    return SocietyCoordinatorBrief(
      id: (json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? 'Coordinator').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }
}

class SocietyModel {
  final String id;
  final String name;
  final String description;
  final String? logoUrl;
  final String? departmentId;
  final String? departmentCode;
  final String? departmentName;
  final int eventsCount;
  final int coordinatorsCount;
  final List<SocietyCoordinatorBrief> coordinators;
  final List<EventModel> events;

  SocietyModel({
    required this.id,
    required this.name,
    required this.description,
    this.logoUrl,
    this.departmentId,
    this.departmentCode,
    this.departmentName,
    required this.eventsCount,
    required this.coordinatorsCount,
    this.coordinators = const [],
    this.events = const [],
  });

  factory SocietyModel.fromJson(Map<String, dynamic> json) {
    final dept = json['department'];
    final countMap = json['_count'];

    final rawCoords = (json['coordinators'] ?? json['users']) as List? ?? [];
    final parsedCoords = <SocietyCoordinatorBrief>[];
    for (final item in rawCoords) {
      if (item is Map) {
        parsedCoords.add(
          SocietyCoordinatorBrief.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    final rawEvents = json['events'] as List? ?? [];
    final parsedEvents = <EventModel>[];
    for (final item in rawEvents) {
      if (item is Map) {
        parsedEvents.add(EventModel.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    final rawEventsCount =
        json['eventsCount'] ??
        (countMap is Map ? countMap['events'] : null) ??
        parsedEvents.length;

    final rawCoordsCount =
        json['coordinatorsCount'] ??
        (countMap is Map ? (countMap['coordinators'] ?? countMap['users']) : null) ??
        parsedCoords.length;

    return SocietyModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Campus Society').toString(),
      description: (json['description'] ?? '').toString(),
      logoUrl: (json['logoUrl'] ?? json['logo_url'])?.toString(),
      departmentId:
          (json['departmentId'] ?? (dept is Map ? dept['id'] : null))
              ?.toString(),
      departmentCode: dept is Map ? dept['code']?.toString() : null,
      departmentName: dept is Map ? dept['name']?.toString() : null,
      eventsCount: int.tryParse(rawEventsCount.toString()) ?? 0,
      coordinatorsCount: int.tryParse(rawCoordsCount.toString()) ?? 0,
      coordinators: parsedCoords,
      events: parsedEvents,
    );
  }
}