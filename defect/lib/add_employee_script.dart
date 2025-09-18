import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

class AddEmployeeScript {
  static Future<void> addEmployee() async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        final options = DefaultFirebaseOptions.currentPlatform;
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }

      // Add employee to Firestore
      await FirebaseFirestore.instance.collection('employees').add({
        'employeeID': 'E100',
        'code': '867800',
        'name': 'Chathuranga',
        'email': 'chathuranga@company.com',
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ Employee Chathuranga (E100) with code 867800 has been added successfully!');
      print('You can now login with:');
      print('Employee ID: E100');
      print('Code: 867800');
      print('Name: Chathuranga');
      print('Email: chathuranga@company.com');
    } catch (e) {
      print('❌ Error adding employee: $e');
      rethrow;
    }
  }

  static Future<void> updateEmployeeCode(String employeeId, String code) async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        final options = DefaultFirebaseOptions.currentPlatform;
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }

      // Find and update employee
      final query = await FirebaseFirestore.instance
          .collection('employees')
          .where('employeeID', isEqualTo: employeeId)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        final currentData = doc.data();
        print('🔍 Current employee data: $currentData');
        
        await doc.reference.update({
          'code': code,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        print('✅ Employee $employeeId code updated from ${currentData['code']} to $code');
      } else {
        print('❌ Employee $employeeId not found');
      }
    } catch (e) {
      print('❌ Error updating employee code: $e');
      rethrow;
    }
  }

  static Future<void> updateEmployeeEmail(String employeeId, String email) async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        final options = DefaultFirebaseOptions.currentPlatform;
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }

      // Find and update employee
      final query = await FirebaseFirestore.instance
          .collection('employees')
          .where('employeeID', isEqualTo: employeeId)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        await query.docs.first.reference.update({
          'email': email,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        print('✅ Employee $employeeId email updated to $email');
      } else {
        print('❌ Employee $employeeId not found');
      }
    } catch (e) {
      print('❌ Error updating employee email: $e');
      rethrow;
    }
  }

  static Future<void> listAllEmployees() async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        final options = DefaultFirebaseOptions.currentPlatform;
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }

      final query = await FirebaseFirestore.instance
          .collection('employees')
          .get();

      print('📋 All employees in database:');
      for (var doc in query.docs) {
        final data = doc.data();
        print('  - ID: ${data['employeeID']}, Code: ${data['code']}, Name: ${data['name']}, Email: ${data['email']}');
      }
      print('Total employees: ${query.docs.length}');
    } catch (e) {
      print('❌ Error listing employees: $e');
      rethrow;
    }
  }

  static Future<void> createSampleProjectsAndAssignments() async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        final options = DefaultFirebaseOptions.currentPlatform;
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }

      // Create sample projects
      final projects = [
        {
          'projectID': 'PROJ001',
          'projectName': 'Full Stack Development',
          'description': 'Complete full stack web application development',
          'status': 'Active',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'projectID': 'PROJ002',
          'projectName': 'Mobile App Development',
          'description': 'Flutter mobile application for defect tracking',
          'status': 'Active',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'projectID': 'PROJ003', 
          'projectName': 'Web Dashboard',
          'description': 'React web dashboard for project management',
          'status': 'Active',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'projectID': 'PROJ004',
          'projectName': 'Database Migration',
          'description': 'Migrate legacy database to Firebase',
          'status': 'Planning',
          'createdAt': FieldValue.serverTimestamp(),
        },
      ];

      // Add projects to Firestore
      for (final project in projects) {
        await FirebaseFirestore.instance.collection('projects').add(project);
      }

      // Create sample assignments for E100 (Chathuranga)
      final now = DateTime.now();
      final twoMonthsLater = DateTime(now.year, now.month + 2, now.day);
      
      final assignments = [
        {
          'employeeID': 'E100',
          'projectID': 'PROJ001',
          'role': 'Full Stack Developer',
          'startDate': Timestamp.fromDate(now),
          'endDate': Timestamp.fromDate(twoMonthsLater),
          'status': 'Active',
          'assignedAt': FieldValue.serverTimestamp(),
          'duration': '2 months',
        },
        {
          'employeeID': 'E100',
          'projectID': 'PROJ002',
          'role': 'Mobile Developer',
          'startDate': Timestamp.fromDate(now),
          'endDate': null, // Ongoing
          'status': 'Active',
          'assignedAt': FieldValue.serverTimestamp(),
        },
      ];

      // Add assignments to Firestore
      for (final assignment in assignments) {
        await FirebaseFirestore.instance.collection('assignments').add(assignment);
      }

      print('✅ Sample projects and assignments created successfully!');
      print('📋 Created ${projects.length} projects and ${assignments.length} assignments for E100');
    } catch (e) {
      print('❌ Error creating sample data: $e');
      rethrow;
    }
  }

  static Future<void> addDefect({
    required String title,
    required String description,
    required String severity,
    required String project,
    required String status,
    required String reporter,
  }) async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        final options = DefaultFirebaseOptions.currentPlatform;
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }

      // Create defect document
      final defect = {
        'title': title,
        'description': description,
        'severity': severity,
        'project': project,
        'status': status,
        'reporter': reporter,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'assignedTo': null,
        'priority': _getPriorityFromSeverity(severity),
      };

      final docRef = await FirebaseFirestore.instance.collection('defects').add(defect);
      print('✅ Defect added successfully: $title');
      print('🔍 Defect document ID: ${docRef.id}');
      print('🔍 Defect data: $defect');
    } catch (e) {
      print('❌ Error adding defect: $e');
      rethrow;
    }
  }

  static int _getPriorityFromSeverity(String severity) {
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

  static Future<void> addDatabaseTimeoutDefect() async {
    await addDefect(
      title: 'Database connection timeout',
      description: 'Application times out when connecting to database',
      severity: 'Critical',
      project: 'Backend API',
      status: 'Open',
      reporter: 'tester@example.com',
    );
  }

  static Future<void> listAllDefects() async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        final options = DefaultFirebaseOptions.currentPlatform;
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }

      final query = await FirebaseFirestore.instance
          .collection('defects')
          .get();

      print('📋 All defects in database:');
      for (var doc in query.docs) {
        final data = doc.data();
        print('  - ID: ${doc.id}');
        print('    Title: ${data['title']}');
        print('    Severity: ${data['severity']}');
        print('    Status: ${data['status']}');
        print('    Project: ${data['project']}');
        print('    Reporter: ${data['reporter']}');
        print('    ---');
      }
      print('Total defects: ${query.docs.length}');
    } catch (e) {
      print('❌ Error listing defects: $e');
      rethrow;
    }
  }

  static Future<void> addChathurangaWithFullStackProject() async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        final options = DefaultFirebaseOptions.currentPlatform;
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }

      // Add Chathu employee
      await FirebaseFirestore.instance.collection('employees').add({
        'employeeID': 'E100',
        'code': '867800',
        'name': 'Chathu',
        'email': 'chathu@company.com',
        'address': 'Badulla',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Add Full Stack Development project
      await FirebaseFirestore.instance.collection('projects').add({
        'projectID': 'PROJ001',
        'projectName': 'Full Stack Development',
        'description': 'Complete full stack web application development',
        'status': 'Active',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Add assignment for Chathuranga to Full Stack project
      final now = DateTime.now();
      final twoMonthsLater = DateTime(now.year, now.month + 2, now.day);
      
      await FirebaseFirestore.instance.collection('assignments').add({
        'employeeID': 'E100',
        'projectID': 'PROJ001',
        'role': 'Full Stack Developer',
        'startDate': Timestamp.fromDate(now),
        'endDate': Timestamp.fromDate(twoMonthsLater),
        'status': 'Active',
        'assignedAt': FieldValue.serverTimestamp(),
        'duration': '2 months',
      });

      print('✅ Chathu (E100) added successfully!');
      print('✅ Full Stack Development project created!');
      print('✅ Assignment created: Chathu → Full Stack Developer (2 months)');
      print('📋 Employee Details:');
      print('  - Name: Chathu');
      print('  - ID: E100');
      print('  - Code: 867800');
      print('  - Email: chathu@company.com');
      print('  - Address: Badulla');
      print('  - Project: Full Stack Development');
      print('  - Role: Full Stack Developer');
      print('  - Duration: 2 months');
    } catch (e) {
      print('❌ Error adding Chathuranga and project: $e');
      rethrow;
    }
  }

  static Future<void> checkDatabaseContents() async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        final options = DefaultFirebaseOptions.currentPlatform;
        if (options != null) {
          await Firebase.initializeApp(options: options);
        } else {
          await Firebase.initializeApp();
        }
      }

      print('🔍 Checking database contents...');
      
      // Check employees
      final employeesQuery = await FirebaseFirestore.instance.collection('employees').get();
      print('📋 Employees (${employeesQuery.docs.length}):');
      for (var doc in employeesQuery.docs) {
        final data = doc.data();
        print('  - ${data['name']} (${data['employeeID']}) - ${data['email']}');
      }
      
      // Check projects
      final projectsQuery = await FirebaseFirestore.instance.collection('projects').get();
      print('📋 Projects (${projectsQuery.docs.length}):');
      for (var doc in projectsQuery.docs) {
        final data = doc.data();
        print('  - ${data['projectName']} (${data['projectID']}) - ${data['status']}');
      }
      
      // Check assignments
      final assignmentsQuery = await FirebaseFirestore.instance.collection('assignments').get();
      print('📋 Assignments (${assignmentsQuery.docs.length}):');
      for (var doc in assignmentsQuery.docs) {
        final data = doc.data();
        print('  - ${data['employeeID']} → ${data['projectID']} (${data['role']})');
      }
      
    } catch (e) {
      print('❌ Error checking database: $e');
      rethrow;
    }
  }
}
