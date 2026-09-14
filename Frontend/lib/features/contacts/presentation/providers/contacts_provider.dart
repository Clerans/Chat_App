import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_frontend/features/auth/data/models/user_model.dart';
import 'package:flutter_frontend/features/auth/data/repositories/auth_repository.dart';

class ContactsState {
  final List<UserModel> contacts;
  final bool isLoading;
  final String searchQuery;
  final String? errorMessage;

  const ContactsState({
    this.contacts = const [],
    this.isLoading = false,
    this.searchQuery = '',
    this.errorMessage,
  });

  List<UserModel> get filteredContacts {
    if (searchQuery.trim().isEmpty) return contacts;
    final query = searchQuery.toLowerCase();
    return contacts.where((u) {
      return u.name.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query);
    }).toList();
  }

  Map<String, List<UserModel>> get groupedContacts {
    final sorted = [...filteredContacts]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final Map<String, List<UserModel>> groups = {};
    for (final user in sorted) {
      final initial = user.name.isNotEmpty
          ? user.name[0].toUpperCase()
          : '#';
      groups.putIfAbsent(initial, () => []).add(user);
    }
    return groups;
  }

  ContactsState copyWith({
    List<UserModel>? contacts,
    bool? isLoading,
    String? searchQuery,
    String? errorMessage,
  }) {
    return ContactsState(
      contacts: contacts ?? this.contacts,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }
}

class ContactsNotifier extends StateNotifier<ContactsState> {
  final AuthRepository _repository = AuthRepository();

  ContactsNotifier() : super(const ContactsState()) {
    fetchContacts();
  }

  Future<void> fetchContacts() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final users = await _repository.getUsers();
      state = state.copyWith(contacts: users, isLoading: false);
    } catch (e) {
      debugPrint('Fetch contacts error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load contacts',
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

final contactsProvider = StateNotifierProvider<ContactsNotifier, ContactsState>((ref) {
  return ContactsNotifier();
});
