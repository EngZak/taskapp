import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskapp/viewmodels/users/users_vm.dart';
import 'package:taskapp/views/components/users_list.dart';
import 'package:taskapp/views/screens/project_details_screen.dart';
import 'package:taskapp/views/screens/user_details_screen.dart';
import '../../models/app_user.dart';
import '../../viewmodels/auth/auth_vm.dart';
import '../../viewmodels/projects/projects_vm.dart';
import '../../viewmodels/projects/project_states.dart';
import '../../models/project.dart';
import '../components/project_card.dart';
import 'notes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? selectedUserId;
  String? selectedStatus;

  int _selectedIndex = 0;

  UsersVm usersVm = UsersVm();
  final List<Widget> _pages = [
    Container(),
    NotesScreen(),
    UserDetailsScreen(),
  ];
  @override
  void initState() {
    super.initState();
    context.read<ProjectsVm>().listenToProjects();
  }

  List<Project> applyFilters(List<Project> projects) {
    return projects.where((p) {
      bool userMatch = selectedUserId == null ||
          p.users?.contains(selectedUserId) == true;

      return userMatch;
    }).toList();
  }

  Future<void> refresh() async {
    context.read<ProjectsVm>().listenToProjects();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index; // Update the index
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text("Projects"),
        actions: [
          DropdownButton<String>(
            hint:  Text("Filter User"),
            value: selectedUserId,
            onChanged: (value) {
              setState(() => selectedUserId = value);
            },
            items:
            usersVm.users.map((user) {
              return DropdownMenuItem<String>(
                value: user.id,
                child: Text(user.name ?? "Unknown User"),);}).toList(),

          ),

           SizedBox(width: 12),
          // Logout button
          IconButton(
            tooltip: 'Logout',
            icon:  Icon(Icons.logout),
            onPressed: () async {
              final authVm = AuthVm();
              try {
                await authVm.signOut();
                if (!mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to sign out: $e')),
                );
              }
            },
          ),
        ],
      ),

      floatingActionButton: _selectedIndex == 0 ?
      FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/addProject'),
        label:  Text("Add Project"),
        icon:  Icon(Icons.add),

      ): null,

      body: _selectedIndex == 0 ?
      BlocBuilder<ProjectsVm, ProjectStates>(
        builder: (context, state) {
          if (state is LoadingProjects) {
            return Center(child: CircularProgressIndicator());
          }

          if (state is LoadedProjects) {
            List<Project> filtered = applyFilters(state.projects);

            if (filtered.isEmpty) {
              return Center(child: Text("No projects match filters"));
            }

            return RefreshIndicator(
              onRefresh: refresh,
              child: ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  Project p = filtered[index];
                  return ProjectCard(
                    title: p.title ?? "",
                    description: p.description ?? "",
                    teamCount: p.users?.length ?? 0,
                    startDate: p.startAt ?? DateTime.now(),
                    deadline: p.endAt ?? DateTime.now().add(const Duration(days: 7)),
                    onTap: () =>
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProjectDetailsScreen(projectId: p.projectId!),
                          ),
                        ));
                },
              ),
            );
          }

          return Center(child: Text("Could not load projects"));
        },
      )
          :_pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.notes), label: "Notes"),
          BottomNavigationBarItem(icon: Icon(Icons.notes), label: "UserData"),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.brown[700],
        unselectedItemColor: Colors.brown[300],
        onTap: _onItemTapped, // Call the onTap function to change screens
      ),
    );
  }
}
