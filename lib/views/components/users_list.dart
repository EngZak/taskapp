import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:taskapp/models/app_user.dart';
import 'package:taskapp/models/project.dart';
import 'package:taskapp/viewmodels/users/users_vm.dart';
import '../components/custom_textfield.dart';
import '../components/custom_button.dart';

class UsersList extends StatefulWidget {

   UsersList({
     super.key,
     required this.users,
     required this.selectedUsers,
     required this.onChanged,
   });

   final List<AppUser> users;
   final List<AppUser> selectedUsers;
   final ValueChanged<List<AppUser>> onChanged;

  @override
  State<UsersList> createState() => _UsersListState();
}

class _UsersListState extends State<UsersList> {
  late List<AppUser> _selected;
  @override
  void initState() {
    super.initState();
    _selected = List<AppUser>.from(widget.selectedUsers);
  }

  @override
  void didUpdateWidget(covariant UsersList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedUsers != widget.selectedUsers ||
        oldWidget.users != widget.users) {
      _selected = List<AppUser>.from(widget.selectedUsers);
      _selected.retainWhere((u) => widget.users.contains(u));
    }
  }
  @override
  Widget build(BuildContext context) {
    return MultiSelectDialogField<AppUser>(
      items: widget.users
          .map((u) => MultiSelectItem<AppUser>(u, u.name ?? 'Unnamed'))
          .toList(),
      title: Text('Select Users'),
      buttonText: Text('Select Users'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
        color: Colors.white,
      ),
      searchable: true,
      initialValue: _selected,
      listType: MultiSelectListType.CHIP,
      onConfirm: (values) {
        setState(() => _selected = values);
        widget.onChanged(_selected);
      },
      chipDisplay: MultiSelectChipDisplay(
        onTap: (value) {
          setState(() => _selected.remove(value));
          widget.onChanged(_selected);
        },
      ),
    );
  }
}
