import 'package:contacts/core/utils/app_assets.dart';
import 'package:contacts/core/utils/app_color.dart';
import 'package:contacts/models/contact_model.dart';
import 'package:contacts/ui/widgets/add_contact_bottom_sheet.dart';
import 'package:contacts/ui/widgets/contact_card.dart';
import 'package:contacts/ui/widgets/empty_contacts_widget.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ValueNotifier<List<ContactModel>> _contactsNotifier =
      ValueNotifier<List<ContactModel>>([]);

  @override
  void dispose() {
    _contactsNotifier.dispose();
    super.dispose();
  }

  void _addContact(ContactModel contact) {
    _contactsNotifier.value = [..._contactsNotifier.value, contact];
  }

  void _deleteContactAt(int index) {
    final updated = List<ContactModel>.from(_contactsNotifier.value)
      ..removeAt(index);
    _contactsNotifier.value = updated;
  }

  void _deleteLastContact() {
    if (_contactsNotifier.value.isEmpty) return;
    final updated = List<ContactModel>.from(_contactsNotifier.value)
      ..removeLast();
    _contactsNotifier.value = updated;
  }

  void _openAddContactSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColor.darkBlue,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      builder: (context) => AddContactBottomSheet(onAddContact: _addContact),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.darkBlue,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Image.asset(AppAssets.routeLogo, height: 39, fit: BoxFit.contain),
              const SizedBox(height: 16),
              Expanded(
                child: ValueListenableBuilder<List<ContactModel>>(
                  valueListenable: _contactsNotifier,
                  builder: (context, contacts, _) {
                    if (contacts.isEmpty) {
                      return const EmptyContactsWidget();
                    }
                    return GridView.builder(
                      padding: const EdgeInsets.only(bottom: 96),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.62,
                          ),
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        return ContactCard(
                          contact: contacts[index],
                          onDelete: () => _deleteContactAt(index),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: ValueListenableBuilder<List<ContactModel>>(
        valueListenable: _contactsNotifier,
        builder: (context, contacts, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (contacts.isNotEmpty) ...[
                FloatingActionButton(
                  heroTag: 'delete_last_fab',
                  backgroundColor: AppColor.red,
                  foregroundColor: AppColor.white,
                  onPressed: _deleteLastContact,
                  child: const Icon(Icons.delete_rounded),
                ),
                const SizedBox(height: 12),
              ],
              FloatingActionButton(
                heroTag: 'add_contact_fab',
                backgroundColor: AppColor.gold,
                foregroundColor: AppColor.darkBlue,
                onPressed: _openAddContactSheet,
                child: const Icon(Icons.add, size: 28),
              ),
            ],
          );
        },
      ),
    );
  }
}
