import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'firebase_options.dart';
import 'package:intl/intl.dart';
import 'add_employee_script.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final options = DefaultFirebaseOptions.currentPlatform;
  if (options != null) {
    await Firebase.initializeApp(options: options);
  } else {
    await Firebase.initializeApp();
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final ColorScheme lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1E40AF), // Indigo 800
      brightness: Brightness.light,
    );
    final ColorScheme darkScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1E40AF),
      brightness: Brightness.dark,
    );
    return MaterialApp(
      title: 'Admin Defect Tracker',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        colorScheme: lightScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[50],
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
        cardTheme: CardTheme(
          elevation: 0,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.white,
          surfaceTintColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: darkScheme,
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        cardTheme: CardTheme(
          elevation: 0,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _employeeIdController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _autoLoginEnabled = true;

  @override
  void initState() {
    super.initState();
    // Add listeners for automatic login
    _employeeIdController.addListener(_checkForAutoLogin);
    _codeController.addListener(_checkForAutoLogin);
  }

  @override
  void dispose() {
    _employeeIdController.removeListener(_checkForAutoLogin);
    _codeController.removeListener(_checkForAutoLogin);
    _employeeIdController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _checkForAutoLogin() {
    if (!_autoLoginEnabled || _loading) return;
    
    final employeeId = _employeeIdController.text.trim();
    final code = _codeController.text.trim();
    
    // Check if both fields have the auto-login credentials
    if (employeeId == 'E100' && code == '867800') {
      print('🚀 Auto-login detected! Logging in automatically...');
      _login();
    }
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final employeeId = _employeeIdController.text.trim();
      final code = _codeController.text.trim();
      
      print('🔍 Attempting login with Employee ID: $employeeId, Code: $code');
      
      if (employeeId.isEmpty || code.isEmpty) {
        throw Exception('Please enter both employee ID and code');
      }
      
      // Check if Firebase is initialized
      if (Firebase.apps.isEmpty) {
        throw Exception('Firebase not initialized. Please restart the app.');
      }
      
      print('🔍 Querying Firestore for employee...');
      final query = await FirebaseFirestore.instance
          .collection('employees')
          .where('employeeID', isEqualTo: employeeId)
          .where('code', isEqualTo: code)
          .limit(1)
          .get();
      
      print('🔍 Query returned ${query.docs.length} documents');
      
      if (query.docs.isEmpty) {
        // Let's also check if the employee exists with different case or if there are any employees at all
        final allEmployees = await FirebaseFirestore.instance
            .collection('employees')
            .limit(5)
            .get();
        print('🔍 Total employees in database: ${allEmployees.docs.length}');
        for (var doc in allEmployees.docs) {
          print('🔍 Found employee: ${doc.data()}');
        }
        throw Exception('Invalid credentials. Employee ID: $employeeId, Code: $code');
      }
      
      if (!mounted) return;
      print('✅ Login successful! Navigating to assignments...');
      print('🔍 About to navigate to AssignmentsScreen with employeeId: $employeeId');
      
      try {
        await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
            builder: (context) {
              print('🔍 Building AssignmentsScreen...');
              return AssignmentsScreen(employeeId: employeeId);
            },
        ),
      );
        print('✅ Navigation completed successfully');
    } catch (e) {
        print('❌ Navigation error: $e');
        setState(() {
          _error = 'Navigation failed: $e';
        });
      }
    } catch (e) {
      print('❌ Login error: $e');
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: color.primaryContainer,
                        child: Icon(Icons.bug_report, color: color.onPrimaryContainer),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Admin Defect Tracker',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          TextField(
                            controller: _employeeIdController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Employee ID',
                              hintText: 'e.g. EMP001',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _codeController,
                            obscureText: true,
                            onSubmitted: (_) => _login(),
                            decoration: const InputDecoration(
                              labelText: 'Code',
                              hintText: 'Your login code',
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_autoLoginEnabled)
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                border: Border.all(color: Colors.green.shade200),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.auto_awesome, color: Colors.green.shade600, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Auto-login enabled for E100 + 867800',
                                      style: TextStyle(
                                        color: Colors.green.shade700,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (_error != null)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                            ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _loading ? null : _login,
                              icon: _loading
                                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Icon(Icons.login),
                              label: const Text('Login'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key, required this.employeeId});

  final String employeeId;

  Stream<Map<String, dynamic>?> _employeeStream() async* {
    print('🔍 Starting employee stream for employeeId: $employeeId');
    await for (final snapshot in FirebaseFirestore.instance
        .collection('employees')
        .where('employeeID', isEqualTo: employeeId)
        .limit(1)
        .snapshots()) {
      print('🔍 Employee stream snapshot: ${snapshot.docs.length} docs');
      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        print('🔍 Employee data found: $data');
        yield data;
      } else {
        print('🔍 No employee data found for ID: $employeeId');
        yield null;
      }
    }
  }

  Stream<List<_AssignmentWithProject>> _assignmentsStream() async* {
    print('🔍 Starting assignments stream for employeeId: $employeeId');
    final assignmentsRef = FirebaseFirestore.instance.collection('assignments');
    final projectsRef = FirebaseFirestore.instance.collection('projects');
    await for (final snapshot in assignmentsRef
        .where('employeeID', isEqualTo: employeeId)
        .snapshots()) {
      print('🔍 Assignments snapshot: ${snapshot.docs.length} documents');
      final assignments = snapshot.docs.map((d) => d.data()).toList();
      print('🔍 Assignments data: $assignments');
      
      final projectIds = assignments
          .map((a) => a['projectID'] as String?)
          .whereType<String>()
          .toSet()
          .toList();
      print('🔍 Project IDs found: $projectIds');
      
      if (projectIds.isEmpty) {
        print('🔍 No project IDs found, yielding empty list');
        yield [];
        continue;
      }
      
      final projectsSnap = await projectsRef
          .where('projectID', whereIn: projectIds)
          .get();
      print('🔍 Projects snapshot: ${projectsSnap.docs.length} documents');
      
      final idToName = {
        for (final p in projectsSnap.docs)
          (p.data()['projectID'] as String): (p.data()['projectName'] as String)
      };
      print('🔍 Project ID to name mapping: $idToName');
      
      final result = assignments
          .map((a) => _AssignmentWithProject(
                projectId: a['projectID'] as String? ?? '',
                projectName: idToName[a['projectID']] ?? 'Unknown',
                role: a['role'] as String?,
                startDate: a['startDate'],
                endDate: a['endDate'],
              ))
          .toList();
      print('🔍 Final assignments result: ${result.length} items');
      yield result;
    }
  }

  @override
  Widget build(BuildContext context) {
    print('🔍 AssignmentsScreen build() called for employeeId: $employeeId');
    final dateFmt = DateFormat('MMM d, y');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report_outlined),
            tooltip: 'Defects',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DefectsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.my_location_outlined),
            tooltip: 'Live Location',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LiveMapScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Employee Information Header
          StreamBuilder<Map<String, dynamic>?>(
            stream: _employeeStream(),
            builder: (context, employeeSnapshot) {
              print('🔍 Employee StreamBuilder state: ${employeeSnapshot.connectionState}');
              if (employeeSnapshot.connectionState == ConnectionState.waiting) {
                return const Card(
                  margin: EdgeInsets.all(16),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }
              
              final employeeData = employeeSnapshot.data;
              print('🔍 Employee data in StreamBuilder: $employeeData');
              if (employeeData == null) {
                return Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          'Employee not found: $employeeId',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () {
                            // Go back to login
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            );
                          },
                          child: const Text('Back to Login'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                            child: Icon(
                              Icons.person,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  employeeData['name'] ?? 'Unknown Employee',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.badge,
                                      size: 16,
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'ID: ${employeeData['employeeID'] ?? employeeId}',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                if (employeeData['email'] != null) ...[
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.email,
                                        size: 16,
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        employeeData['email'],
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          
          // Assigned Projects Section
          Expanded(
            child: StreamBuilder<List<_AssignmentWithProject>>(
        stream: _assignmentsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const [];
                
          if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No assigned projects',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Contact your manager for project assignments',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Project Assignments (${items.length})',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Project Assignment Table
                    Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            // Table Header
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Project',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Role',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Duration',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Status',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Table Rows
                            ...items.map((item) {
                              final String dateRange = _formatRange(dateFmt, item.startDate, item.endDate);
                              return Container(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.projectName,
                                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          if (dateRange.isNotEmpty)
                                            Text(
                                              dateRange,
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        item.role ?? 'N/A',
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        '2 months',
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.green.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.green.withOpacity(0.3)),
                                        ),
                                        child: Text(
                                          'Active',
                                          style: TextStyle(
                                            color: Colors.green.shade700,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Accept Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            _showAcceptDialog(context);
                          },
                          icon: const Icon(Icons.check_circle),
                          label: const Text('Accept Project Assignment'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
        },
            ),
          ),
        ],
      ),
    );
  }

  void _showAcceptDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade600),
            const SizedBox(width: 8),
            const Text('Accept Project Assignment'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('You are about to accept the following project assignment:'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Full Stack Development',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 8),
                      const Text('Role: Full Stack Developer'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 8),
                      const Text('Duration: 2 months'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 8),
                      const Text('Address: Badulla'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'By accepting this assignment, you confirm that you understand the project requirements and are ready to begin work.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _showAcceptanceConfirmation(context);
            },
            icon: const Icon(Icons.check),
            label: const Text('Accept Assignment'),
          ),
        ],
      ),
    );
  }

  void _showAcceptanceConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade600),
            const SizedBox(width: 8),
            const Text('Assignment Accepted'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Congratulations! You have successfully accepted the Full Stack Development project assignment.',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Your project manager will contact you with further details.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}

class _AssignmentWithProject {
  _AssignmentWithProject({required this.projectId, required this.projectName, this.role, this.startDate, this.endDate});
  final String projectId;
  final String projectName;
  final String? role;
  final dynamic startDate; // Firestore Timestamp or null
  final dynamic endDate; // Firestore Timestamp or null
}

String _formatRange(DateFormat fmt, dynamic start, dynamic end) {
  DateTime? s;
  DateTime? e;
  try {
    if (start != null) {
      if (start is Timestamp) s = start.toDate();
      if (start is DateTime) s = start;
    }
    if (end != null) {
      if (end is Timestamp) e = end.toDate();
      if (end is DateTime) e = end;
    }
  } catch (_) {}
  if (s == null && e == null) return '';
  if (s != null && e != null) return '${fmt.format(s)} - ${fmt.format(e)}';
  if (s != null) return '${fmt.format(s)} - Present';
  return 'Until ${fmt.format(e!)}';
}

class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key});

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  GoogleMapController? _mapController;
  LatLng? _currentLatLng;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ensurePermissionAndLocate();
  }

  Future<void> _ensurePermissionAndLocate() async {
    try {
      final status = await Permission.location.request();
      if (!status.isGranted) {
        setState(() => _error = 'Location permission denied');
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentLatLng = LatLng(position.latitude, position.longitude);
      });
      if (_mapController != null && _currentLatLng != null) {
        await _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(_currentLatLng!, 16),
        );
      }
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Future<void> _recenter() async {
    if (_currentLatLng == null) {
      await _ensurePermissionAndLocate();
      return;
    }
    if (_mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(_currentLatLng!, 16),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Location')),
      body: _currentLatLng == null
          ? Center(
              child: _error != null
                  ? Text(_error!)
                  : const CircularProgressIndicator(),
            )
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentLatLng!,
                zoom: 16,
              ),
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              onMapCreated: (controller) async {
                _mapController = controller;
                if (_currentLatLng != null) {
                  await controller.animateCamera(
                    CameraUpdate.newLatLngZoom(_currentLatLng!, 16),
                  );
                }
              },
              markers: {
                Marker(
                  markerId: const MarkerId('me'),
                  position: _currentLatLng!,
                  infoWindow: const InfoWindow(title: 'You'),
                ),
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _recenter,
        icon: const Icon(Icons.my_location),
        label: const Text('Recenter'),
      ),
    );
  }
}

class DefectsScreen extends StatelessWidget {
  const DefectsScreen({super.key});

  Stream<List<Map<String, dynamic>>> _defectsStream() async* {
    print('🔍 Starting defects stream...');
    try {
      await for (final snapshot in FirebaseFirestore.instance
          .collection('defects')
          .orderBy('priority')
          .orderBy('createdAt', descending: true)
          .snapshots()) {
        print('🔍 Defects snapshot: ${snapshot.docs.length} documents');
        final defects = snapshot.docs.map((doc) => {
          'id': doc.id,
          ...doc.data(),
        }).toList();
        print('🔍 Defects data: $defects');
        yield defects;
      }
    } catch (e) {
      print('❌ Error in defects stream: $e');
      yield [];
    }
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.yellow;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getSeverityIcon(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return Icons.error;
      case 'high':
        return Icons.warning;
      case 'medium':
        return Icons.info;
      case 'low':
        return Icons.check_circle;
      default:
        return Icons.help;
    }
  }

  int _getPriorityFromSeverity(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return 1;
      case 'high':
        return 2;
      case 'medium':
        return 3;
      case 'low':
        return 4;
      default:
        return 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Defects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _showAddDefectDialog(context);
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _defectsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final defects = snapshot.data ?? [];
          
          if (defects.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bug_report_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No defects found',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Click the + button to add a new defect',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: defects.length,
            itemBuilder: (context, index) {
              final defect = defects[index];
              final severity = defect['severity'] as String? ?? 'Unknown';
              final severityColor = _getSeverityColor(severity);
              final severityIcon = _getSeverityIcon(severity);
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: severityColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: severityColor.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(severityIcon, size: 16, color: severityColor),
                                const SizedBox(width: 4),
                                Text(
                                  severity.toUpperCase(),
                                  style: TextStyle(
                                    color: severityColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue.withOpacity(0.3)),
                            ),
                            child: Text(
                              defect['status'] as String? ?? 'Unknown',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            defect['project'] as String? ?? 'Unknown Project',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        defect['title'] as String? ?? 'Untitled',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        defect['description'] as String? ?? 'No description',
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.person,
                            size: 16,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Reporter: ${defect['reporter'] as String? ?? 'Unknown'}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          if (defect['createdAt'] != null)
                            Text(
                              DateFormat('MMM d, y').format(
                                (defect['createdAt'] as Timestamp).toDate(),
                              ),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddDefectDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final projectController = TextEditingController();
    final reporterController = TextEditingController();
    String selectedSeverity = 'Medium';
    String selectedStatus = 'Open';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Defect'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'Brief description of the defect',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Detailed description of the issue',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: projectController,
                decoration: const InputDecoration(
                  labelText: 'Project',
                  hintText: 'Project name',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: reporterController,
                decoration: const InputDecoration(
                  labelText: 'Reporter Email',
                  hintText: 'tester@example.com',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedSeverity,
                decoration: const InputDecoration(labelText: 'Severity'),
                items: ['Critical', 'High', 'Medium', 'Low']
                    .map((severity) => DropdownMenuItem(
                          value: severity,
                          child: Text(severity),
                        ))
                    .toList(),
                onChanged: (value) => selectedSeverity = value!,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(labelText: 'Status'),
                items: ['Open', 'In Progress', 'Resolved', 'Closed']
                    .map((status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ))
                    .toList(),
                onChanged: (value) => selectedStatus = value!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (titleController.text.isNotEmpty &&
                  descriptionController.text.isNotEmpty) {
                try {
                  // Add defect directly to Firebase
                  await FirebaseFirestore.instance.collection('defects').add({
                    'title': titleController.text,
                    'description': descriptionController.text,
                    'severity': selectedSeverity,
                    'project': projectController.text,
                    'status': selectedStatus,
                    'reporter': reporterController.text,
                    'createdAt': FieldValue.serverTimestamp(),
                    'updatedAt': FieldValue.serverTimestamp(),
                    'assignedTo': null,
                    'priority': _getPriorityFromSeverity(selectedSeverity),
                  });
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Defect added successfully!')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              }
            },
            child: const Text('Add Defect'),
          ),
        ],
      ),
    );
  }
}
