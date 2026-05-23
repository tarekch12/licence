import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/firebase_user_profile.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    required this.avatarUrl,
    required this.location,
    required this.skills,
    required this.experience,
    required this.age,
    required this.averageRating,
    required this.ratingCount,
    required this.completedJobs,
    this.likes = 0,
    this.dislikes = 0,
    this.categories = const [],
    this.cvFile,
    this.email = '',
    this.phone = '',
    this.companyName = '',
    this.contactName = '',
    this.domain = '',
  });

  final String id;
  final String name;
  final AccountType role;
  final String avatarUrl;
  final String location;
  final List<String> skills;
  final String experience;
  final int age;
  final double averageRating;
  final int ratingCount;
  final int completedJobs;
  final int likes;
  final int dislikes;
  final List<String> categories;
  final String? cvFile;
  final String email;
  final String phone;
  final String companyName;
  final String contactName;
  final String domain;

  AppUser copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    String? location,
    List<String>? skills,
    String? experience,
    int? age,
    double? averageRating,
    int? ratingCount,
    int? completedJobs,
    int? likes,
    int? dislikes,
    List<String>? categories,
    String? cvFile,
    String? email,
    String? phone,
    String? companyName,
    String? contactName,
    String? domain,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      location: location ?? this.location,
      skills: skills ?? this.skills,
      experience: experience ?? this.experience,
      age: age ?? this.age,
      averageRating: averageRating ?? this.averageRating,
      ratingCount: ratingCount ?? this.ratingCount,
      completedJobs: completedJobs ?? this.completedJobs,
      categories: categories ?? this.categories,
      cvFile: cvFile ?? this.cvFile,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      companyName: companyName ?? this.companyName,
      contactName: contactName ?? this.contactName,
      domain: domain ?? this.domain,
      likes: likes ?? this.likes,
      dislikes: dislikes ?? this.dislikes,
    );
  }
}

class JobPost {
  const JobPost({
    required this.id,
    required this.employer,
    required this.title,
    required this.description,
    required this.skills,
    required this.location,
    required this.postedAtLabel,
    required this.commentCount,
    required this.likeCount,
    this.salary,
    this.imageUrls = const [],
    this.isLiked = false,
    this.isSaved = false,
  });

  final String id;
  final AppUser employer;
  final String title;
  final String description;
  final List<String> skills;
  final String location;
  final String postedAtLabel;
  final int commentCount;
  final int likeCount;
  final String? salary;
  final List<String> imageUrls;
  final bool isLiked;
  final bool isSaved;

  JobPost copyWith({
    AppUser? employer,
    int? likeCount,
    int? commentCount,
    bool? isLiked,
    bool? isSaved,
  }) {
    return JobPost(
      id: id,
      employer: employer ?? this.employer,
      title: title,
      description: description,
      skills: skills,
      location: location,
      postedAtLabel: postedAtLabel,
      commentCount: commentCount ?? this.commentCount,
      likeCount: likeCount ?? this.likeCount,
      salary: salary,
      imageUrls: imageUrls,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}

enum NotificationType { message, like, comment, rating, jobMatch, application }

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String subtitle;
  final String timeLabel;
  final bool isRead;

  AppNotificationItem copyWith({bool? isRead}) {
    return AppNotificationItem(
      id: id,
      type: type,
      title: title,
      subtitle: subtitle,
      timeLabel: timeLabel,
      isRead: isRead ?? this.isRead,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sentAt,
    required this.isMine,
  });

  final String id;
  final String text;
  final DateTime sentAt;
  final bool isMine;
}

class ConversationItem {
  const ConversationItem({
    required this.id,
    required this.peer,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.messages,
    this.unreadCount = 0,
  });

  final String id;
  final AppUser peer;
  final String lastMessage;
  final String lastMessageTime;
  final List<ChatMessage> messages;
  final int unreadCount;

  ConversationItem copyWith({
    String? lastMessage,
    String? lastMessageTime,
    List<ChatMessage>? messages,
    int? unreadCount,
  }) {
    return ConversationItem(
      id: id,
      peer: peer,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

class RatingReview {
  const RatingReview({
    required this.id,
    required this.author,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });

  final String id;
  final String author;
  final int rating;
  final String comment;
  final String dateLabel;
}

class SearchResultItem {
  const SearchResultItem.job(this.post)
    : user = null,
      type = SearchResultType.job;

  const SearchResultItem.worker(this.user)
    : post = null,
      type = SearchResultType.worker;

  final SearchResultType type;
  final JobPost? post;
  final AppUser? user;
}

enum SearchResultType { job, worker }

class MockSocialData {
  static AppUser currentEmployer = AppUser(
    id: 'me-employer',
    name: 'DZ Service Studio',
    role: AccountType.poster,
    avatarUrl: 'https://i.pravatar.cc/150?img=12',
    location: 'Algiers, Algeria',
    skills: const ['Hiring', 'Design', 'Field Ops'],
    experience: '5+ years hiring',
    age: 30,
    averageRating: 4.8,
    ratingCount: 34,
    completedJobs: 112,
    categories: const ['Commerce'],
    email: 'work@dzservice.dz',
    companyName: 'DZ Service Studio',
    contactName: 'DZ Service Studio',
    domain: 'Commerce',
  );

  static AppUser currentWorker = AppUser(
    id: 'me-worker',
    name: 'Yasmine Belaid',
    role: AccountType.candidate,
    avatarUrl: 'https://i.pravatar.cc/150?img=32',
    location: 'Oran, Algeria',
    skills: const ['Electrical', 'Maintenance', 'Delivery'],
    experience: '4 years experience',
    age: 25,
    averageRating: 0,
    ratingCount: 0,
    completedJobs: 0,
    likes: 0,
    dislikes: 0,
    categories: const ['Maintenance', 'Livraison', 'Transport'],
    email: 'yasmine@example.com',
    phone: '+213 555 00 00 00',
  );

  static final List<AppUser> employers = [
    currentEmployer,
    const AppUser(
      id: 'emp-1',
      name: 'Atlas Build',
      role: AccountType.poster,
      avatarUrl: 'https://i.pravatar.cc/150?img=15',
      location: 'Constantine, Algeria',
      skills: ['Construction', 'Site Ops'],
      experience: '12 active openings',
      age: 38,
      averageRating: 4.6,
      ratingCount: 19,
      completedJobs: 57,
      categories: ['Construction'],
      companyName: 'Atlas Build',
      contactName: 'Atlas Build',
      domain: 'Construction',
    ),
    const AppUser(
      id: 'emp-2',
      name: 'Sahara Events',
      role: AccountType.poster,
      avatarUrl: 'https://i.pravatar.cc/150?img=18',
      location: 'Algiers, Algeria',
      skills: ['Events', 'Hospitality'],
      experience: '8 active openings',
      age: 34,
      averageRating: 4.7,
      ratingCount: 22,
      completedJobs: 64,
      categories: ['Restauration', 'Service client'],
      companyName: 'Sahara Events',
      contactName: 'Sahara Events',
      domain: 'Hospitality',
    ),
  ];

  static final List<AppUser> workers = [
    currentWorker,
    const AppUser(
      id: 'worker-1',
      name: 'Sofiane Kaci',
      role: AccountType.candidate,
      avatarUrl: 'https://i.pravatar.cc/150?img=22',
      location: 'Blida, Algeria',
      skills: ['Plumbing', 'Repair', 'Welding'],
      experience: '6 years experience',
      age: 29,
      averageRating: 4.7,
      ratingCount: 27,
      completedJobs: 71,
      categories: ['Artisanat', 'Maintenance', 'Construction'],
      email: 'sofiane@example.com',
      phone: '+213 666 00 00 00',
    ),
    const AppUser(
      id: 'worker-2',
      name: 'Nour Hadjeres',
      role: AccountType.candidate,
      avatarUrl: 'https://i.pravatar.cc/150?img=45',
      location: 'Setif, Algeria',
      skills: ['Cleaning', 'Housekeeping', 'Laundry'],
      experience: '3 years experience',
      age: 24,
      averageRating: 4.5,
      ratingCount: 14,
      completedJobs: 39,
      categories: ['Nettoyage', 'Service client'],
      email: 'nour@example.com',
      phone: '+213 777 00 00 00',
    ),
  ];

  static void saveWorkerOnboardingProfile({
    required List<String> categories,
    String? cvFile,
    String? avatarUrl,
    String? name,
    String? location,
    int? age,
    String? phone,
    String? email,
  }) {
    currentWorker = currentWorker.copyWith(
      name: name,
      avatarUrl: avatarUrl == null || avatarUrl.trim().isEmpty
          ? currentWorker.avatarUrl
          : avatarUrl.trim(),
      location: location,
      age: age,
      categories: List<String>.unmodifiable(categories),
      skills: List<String>.unmodifiable(categories),
      cvFile: cvFile,
      phone: phone,
      email: email,
    );
    workers[0] = currentWorker;
  }

  static void saveEmployerOnboardingProfile({
    required String name,
    required String location,
    required String domain,
    String? avatarUrl,
    String? email,
    String? contactName,
    String? companyName,
  }) {
    currentEmployer = currentEmployer.copyWith(
      name: name.trim().isEmpty ? currentEmployer.name : name.trim(),
      avatarUrl: avatarUrl == null || avatarUrl.trim().isEmpty
          ? currentEmployer.avatarUrl
          : avatarUrl.trim(),
      location: location.trim().isEmpty
          ? currentEmployer.location
          : location.trim(),
      skills: domain.trim().isEmpty
          ? currentEmployer.skills
          : <String>[domain.trim()],
      email: email ?? currentEmployer.email,
      companyName: companyName ?? currentEmployer.companyName,
      contactName: contactName ?? currentEmployer.contactName,
      domain: domain.trim().isEmpty ? currentEmployer.domain : domain.trim(),
    );
    employers[0] = currentEmployer;
  }

  static void syncFromFirebaseProfile(
    FirebaseUserProfile profile, {
    String fallbackAvatarUrl = '',
  }) {
    if (profile.accountType == AccountType.poster) {
      currentEmployer = currentEmployer.copyWith(
        id: profile.uid,
        name: profile.displayName.isEmpty
            ? currentEmployer.name
            : profile.displayName,
        avatarUrl: profile.avatarUrl.isEmpty
            ? (fallbackAvatarUrl.trim().isEmpty
                  ? currentEmployer.avatarUrl
                  : fallbackAvatarUrl.trim())
            : profile.avatarUrl,
        location: profile.location.isEmpty
            ? currentEmployer.location
            : profile.location,
        skills: profile.domain.isEmpty
            ? currentEmployer.skills
            : <String>[profile.domain],
        email: profile.email.isEmpty ? currentEmployer.email : profile.email,
        companyName: profile.companyName.isEmpty
            ? currentEmployer.companyName
            : profile.companyName,
        contactName: profile.contactName.isEmpty
            ? currentEmployer.contactName
            : profile.contactName,
        domain: profile.domain.isEmpty
            ? currentEmployer.domain
            : profile.domain,
      );
      employers[0] = currentEmployer;
      return;
    }

    currentWorker = currentWorker.copyWith(
      id: profile.uid,
      name: profile.displayName.isEmpty
          ? currentWorker.name
          : profile.displayName,
      avatarUrl: profile.avatarUrl.isEmpty
          ? (fallbackAvatarUrl.trim().isEmpty
                ? currentWorker.avatarUrl
                : fallbackAvatarUrl.trim())
          : profile.avatarUrl,
      location: profile.location.isEmpty
          ? currentWorker.location
          : profile.location,
      age: profile.age,
      phone: profile.phone.isEmpty ? currentWorker.phone : profile.phone,
      email: profile.email.isEmpty ? currentWorker.email : profile.email,
      experience: profile.experience.isEmpty
          ? currentWorker.experience
          : profile.experience,
      averageRating: profile.averageRating,
      ratingCount: profile.ratingCount,
      completedJobs: profile.completedJobs,
      likes: profile.likes,
      dislikes: profile.dislikes,
      categories: profile.categories.isEmpty
          ? currentWorker.categories
          : List<String>.unmodifiable(profile.categories),
      skills: profile.categories.isEmpty
          ? currentWorker.skills
          : List<String>.unmodifiable(profile.categories),
      cvFile: profile.cvFile.isEmpty ? currentWorker.cvFile : profile.cvFile,
    );
    workers[0] = currentWorker;
  }

  static List<JobPost> buildPosts() {
    final seeds = [
      (
        employers[1],
        'Electrician for villa renovation',
        'Need an experienced electrician for a 3-day wiring and fixture setup project.',
        ['Electrical', 'Safety', 'Troubleshooting'],
        'Constantine',
        '18k DZD',
        <String>[
          'https://picsum.photos/seed/dzservice1/900/700',
          'https://picsum.photos/seed/dzservice2/900/700',
        ],
      ),
      (
        employers[2],
        'Event crew for wedding weekend',
        'Looking for reliable workers for setup, guest guidance, and post-event cleanup.',
        ['Hospitality', 'Events', 'Teamwork'],
        'Algiers',
        null,
        <String>['https://picsum.photos/seed/dzservice3/900/700'],
      ),
      (
        currentEmployer,
        'House painter needed this week',
        'Two-bedroom apartment repaint with materials ready on site. Immediate start preferred.',
        ['Painting', 'Finishing', 'Interior Work'],
        'Oran',
        '24k DZD',
        <String>[
          'https://picsum.photos/seed/dzservice4/900/700',
          'https://picsum.photos/seed/dzservice5/900/700',
          'https://picsum.photos/seed/dzservice6/900/700',
        ],
      ),
    ];

    return List<JobPost>.generate(12, (index) {
      final seed = seeds[index % seeds.length];
      return JobPost(
        id: 'post-$index',
        employer: seed.$1,
        title: seed.$2,
        description:
            '${seed.$3} Candidate should be available quickly and comfortable with mobile coordination.',
        skills: seed.$4,
        location: seed.$5,
        salary: seed.$6,
        imageUrls: seed.$7,
        postedAtLabel: '${index + 1}h',
        commentCount: 3 + index,
        likeCount: 18 + (index * 3),
      );
    });
  }

  static List<AppNotificationItem> buildNotifications() {
    return const [
      AppNotificationItem(
        id: 'n1',
        type: NotificationType.message,
        title: 'New message',
        subtitle: 'Atlas Build sent you a project update.',
        timeLabel: '2m',
      ),
      AppNotificationItem(
        id: 'n2',
        type: NotificationType.like,
        title: 'Post liked',
        subtitle: 'Your job offer received a new like.',
        timeLabel: '18m',
      ),
      AppNotificationItem(
        id: 'n3',
        type: NotificationType.comment,
        title: 'New comment',
        subtitle: 'A worker asked about working hours.',
        timeLabel: '32m',
      ),
      AppNotificationItem(
        id: 'n4',
        type: NotificationType.rating,
        title: 'New rating',
        subtitle: 'You received a 5-star review after project completion.',
        timeLabel: '1h',
        isRead: true,
      ),
      AppNotificationItem(
        id: 'n5',
        type: NotificationType.jobMatch,
        title: 'New match',
        subtitle: 'A new plumbing job matches your skills.',
        timeLabel: '3h',
      ),
    ];
  }

  static List<ConversationItem> buildConversations(AccountType role) {
    final peers = role == AccountType.poster ? workers : employers;

    return List<ConversationItem>.generate(peers.length, (index) {
      final peer = peers[index];
      return ConversationItem(
        id: 'conv-$index',
        peer: peer,
        lastMessage: index.isEven
            ? 'Sounds good, I can start tomorrow morning.'
            : 'Can you share the exact location please?',
        lastMessageTime: index.isEven ? '09:${index + 1}4' : 'Yesterday',
        unreadCount: index == 0 ? 2 : 0,
        messages: [
          ChatMessage(
            id: 'm-$index-a',
            text: 'Hello, are you still available for this task?',
            sentAt: DateTime.now().subtract(Duration(hours: 6 + index)),
            isMine: role == AccountType.poster,
          ),
          ChatMessage(
            id: 'm-$index-b',
            text: index.isEven
                ? 'Yes, I am available and nearby.'
                : 'Yes, I can share my availability now.',
            sentAt: DateTime.now().subtract(Duration(hours: 5 + index)),
            isMine: role != AccountType.poster,
          ),
        ],
      );
    });
  }

  static List<RatingReview> buildReviews() {
    return const [
      RatingReview(
        id: 'r1',
        author: 'Atlas Build',
        rating: 5,
        comment: 'Arrived on time, finished cleanly, and communicated well.',
        dateLabel: 'Apr 02',
      ),
      RatingReview(
        id: 'r2',
        author: 'Sahara Events',
        rating: 4,
        comment: 'Strong work ethic and very professional with guests.',
        dateLabel: 'Mar 28',
      ),
      RatingReview(
        id: 'r3',
        author: 'DZ Service Studio',
        rating: 5,
        comment: 'Fast turnaround and great attention to detail.',
        dateLabel: 'Mar 15',
      ),
    ];
  }

  static IconData notificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.message:
        return Icons.chat_bubble_outline_rounded;
      case NotificationType.like:
        return Icons.favorite_border_rounded;
      case NotificationType.comment:
        return Icons.mode_comment_outlined;
      case NotificationType.rating:
        return Icons.star_border_rounded;
      case NotificationType.jobMatch:
        return Icons.work_outline_rounded;
      case NotificationType.application:
        return Icons.assignment_turned_in_outlined;
    }
  }
}
