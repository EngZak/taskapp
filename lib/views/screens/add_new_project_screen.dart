import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:taskapp/models/app_user.dart';
import 'package:taskapp/models/project.dart';
import 'package:taskapp/viewmodels/users/user_states.dart';
import 'package:taskapp/viewmodels/users/users_vm.dart';
import '../../viewmodels/projects/projects_vm.dart';
import '../components/custom_textfield.dart';
import '../components/custom_button.dart';
import '../components/users_list.dart';

class AddNewProjectScreen extends StatefulWidget {
  const AddNewProjectScreen({super.key});

  @override
  State<AddNewProjectScreen> createState() => _AddNewProjectScreenState();
}

class _AddNewProjectScreenState extends State<AddNewProjectScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _startAtController = TextEditingController();
  final TextEditingController _endAtController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();
  final TextEditingController _progressController = TextEditingController();

  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  late Project project;


  @override
  void initState() {
    super.initState();
    context.read<UsersVm>().loadUsersFromFirebase();
  }

//UsersVm usersVm = UsersVm();
  List<AppUser> _selectedUsers = [];

  DateTime? _startAt;
  DateTime? _endAt;

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) controller.text = _dateFormat.format(picked);
  }
  void _submitForm(BuildContext context) async {
    if (_formKey.currentState?.validate() ?? false) {
      Project project = Project(
        title: _titleController.text,
        description: _descriptionController.text,
        users: _selectedUsers.map((u) => u.id!).toList(),
        startAt: DateTime.tryParse(_startAtController.text),
        endAt: DateTime.tryParse(_endAtController.text),
        status: _statusController.text,
        progress: double.tryParse(_progressController.text),
      );


      ProjectsVm vm = context.read<ProjectsVm>();
      bool result = await vm.createProject(project);

      if (result == true) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Project created successfully!')),
        );

        Navigator.pop(context); // return to homescreen
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.toString())),
        );
      }
    }
  }



  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: AppBar(title: const Text('Add New Project')),
      body: SingleChildScrollView(
        padding:  EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(label: 'Title', controller: _titleController),
              CustomTextField(label: 'Description', controller: _descriptionController),

               SizedBox(height: 8),

              Text('Assign Users',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),

               SizedBox(height: 6),BlocBuilder<UsersVm, UserStates>(
                builder: (ctx, state) {
                  if (state is LoadingUsers) {
                    return  Center(child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: CircularProgressIndicator(),
                    ));
                  }
                  if (state is LoadedUsers) {
                    if (state.users.isEmpty) {
                      return  Text("No users found");
                    }
                    return UsersList(
                      users: state.users,
                      selectedUsers: _selectedUsers,
                      onChanged: (sel) => setState(() {
                        _selectedUsers = sel;
                      }),
                    );
                  }
                  if (state is ErrorUsers) {
                    return  Text("Failed to load users");
                  }
                  return  Text("Loading users...");
                },
              ),
               SizedBox(height: 12),

              GestureDetector(
                onTap: () => _selectDate(context, _startAtController),
                child: AbsorbPointer(
                  child:
                  CustomTextField(label: 'Start Date', controller: _startAtController),
                ),
              ),
              GestureDetector(
                onTap: () => _selectDate(context, _endAtController),
                child: AbsorbPointer(
                  child:
                  CustomTextField(label: 'End Date', controller: _endAtController),
                ),
              ),

              CustomTextField(label: 'Status', controller: _statusController),
              CustomTextField(label: 'Progress (%)', controller: _progressController),

              SizedBox(height: 24),

              CustomButton(
                text: 'Save Project',
                onPressed: () => _submitForm(context),
                         //else if(result is bool)
              ),
            ],
          ),
        ),
      ),
    );
  }
}