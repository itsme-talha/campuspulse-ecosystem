class EventUpdateModel {
  final String id;
  final String message;
  final DateTime createdAt;

  EventUpdateModel({
    required this.id,
    required this.message,
    required this.createdAt,
  });

  factory EventUpdateModel.fromJson(Map<String, dynamic> json) {
    return EventUpdateModel(
      id: (json['id'] ?? '').toString(),
      message: (json['message'] ?? json['content'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class EventQuestionModel {
  final String id;
  final String question;
  final String? answer;
  final String authorName;
  final DateTime createdAt;

  EventQuestionModel({
    required this.id,
    required this.question,
    this.answer,
    required this.authorName,
    required this.createdAt,
  });

  factory EventQuestionModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['student'] ?? json['user'] ?? json['askedBy'];
    return EventQuestionModel(
      id: (json['id'] ?? '').toString(),
      question: (json['question'] ?? json['questionText'] ?? '').toString(),
      answer: (json['answer'] ?? json['answerText'])?.toString(),
      authorName: userMap is Map
          ? (userMap['fullName'] ?? 'Student').toString()
          : 'Student',
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class RsvpModel {
  final String id;
  final String status; // GOING | WAITLISTED | ATTENDED | CANCELLED
  final String? ticketCode;
  final int? waitlistPosition;
  final DateTime? checkedInAt;
  final EventModel? event;

  RsvpModel({
    required this.id,
    required this.status,
    this.ticketCode,
    this.waitlistPosition,
    this.checkedInAt,
    this.event,
  });

  factory RsvpModel.fromJson(Map<String, dynamic> json) {
    return RsvpModel(
      id: (json['id'] ?? '').toString(),
      status: (json['status'] ?? 'GOING').toString().toUpperCase(),
      ticketCode: (json['qrCode'] ?? json['ticketCode'] ?? json['qrToken'])
          ?.toString(),
      waitlistPosition: json['waitlistPosition'] is int
          ? json['waitlistPosition'] as int
          : int.tryParse((json['waitlistPosition'] ?? '').toString()),
      checkedInAt: json['checkedInAt'] != null
          ? DateTime.tryParse(json['checkedInAt'].toString())
          : null,
      event: json['event'] is Map<String, dynamic>
          ? EventModel.fromJson(json['event'] as Map<String, dynamic>)
          : null,
    );
  }
}

class EventModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String venue;
  final DateTime startTime;
  final DateTime? endTime;
  final int capacity;
  final int rsvpCount;
  final bool isPinned;
  final String status;
  final String? societyName;
  final String? departmentCode;
  final bool isBookmarked;
  final RsvpModel? myRsvp;
  final List<EventUpdateModel> updates;
  final List<EventQuestionModel> questions;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.venue,
    required this.startTime,
    this.endTime,
    required this.capacity,
    required this.rsvpCount,
    required this.isPinned,
    required this.status,
    this.societyName,
    this.departmentCode,
    this.isBookmarked = false,
    this.myRsvp,
    this.updates = const [],
    this.questions = const [],
  });

  bool get isFull => capacity > 0 && rsvpCount >= capacity;
  int get seatsLeft =>
      capacity > 0 ? (capacity - rsvpCount).clamp(0, capacity) : 0;

  factory EventModel.fromJson(Map<String, dynamic> json) {
    final society = json['society'];
    final department =
        json['department'] ?? (society is Map ? society['department'] : null);
    final countMap = json['_count'];

    final rawRsvpCount =
        json['rsvpCount'] ??
        json['currentRsvps'] ??
        json['confirmedCount'] ??
        (countMap is Map ? countMap['rsvps'] : null) ??
        0;

    final rawUpdates = (json['updates'] ?? json['eventUpdates']) as List? ?? [];
    final rawQuestions =
        (json['questions'] ?? json['eventQuestions']) as List? ?? [];

    final parsedUpdates = <EventUpdateModel>[];
    for (final item in rawUpdates) {
      if (item is Map) {
        parsedUpdates.add(
          EventUpdateModel.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    final parsedQuestions = <EventQuestionModel>[];
    for (final item in rawQuestions) {
      if (item is Map) {
        parsedQuestions.add(
          EventQuestionModel.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    final rawMyRsvp = json['myRsvp'] ?? json['userRsvp'];

    return EventModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled Event').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? 'EVENT').toString().toUpperCase(),
      venue: (json['venue'] ?? json['location'] ?? 'Campus Auditorium')
          .toString(),
      startTime:
          DateTime.tryParse(
            (json['startTime'] ?? json['startsAt'] ?? json['eventDate'] ?? '')
                .toString(),
          ) ??
          DateTime.now(),
      endTime: (json['endTime'] ?? json['endsAt']) != null
          ? DateTime.tryParse((json['endTime'] ?? json['endsAt']).toString())
          : null,
      capacity:
          int.tryParse(
            (json['capacity'] ?? json['maxCapacity'] ?? 0).toString(),
          ) ??
          0,
      rsvpCount: int.tryParse(rawRsvpCount.toString()) ?? 0,
      isPinned: json['isPinned'] == true,
      status: (json['status'] ?? 'PUBLISHED').toString().toUpperCase(),
      societyName: society is Map ? society['name']?.toString() : null,
      departmentCode: department is Map ? department['code']?.toString() : null,
      isBookmarked: json['isBookmarked'] == true || json['bookmarked'] == true,
      myRsvp: rawMyRsvp is Map
          ? RsvpModel.fromJson(Map<String, dynamic>.from(rawMyRsvp))
          : null,
      updates: parsedUpdates,
      questions: parsedQuestions,
    );
  }
}
