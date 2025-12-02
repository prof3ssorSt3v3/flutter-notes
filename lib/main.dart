import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:notify/notification.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.lightBlue)),
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Map<String, String>> data = [
    {"id": "cd11306c-9ec8-4602-916b-a1e99161329c", "name": "Leonard", "day": "2025-12-04"},
    {"id": "c1071090-defa-4620-8db6-7894203d0e25", "name": "Sheldon", "day": "2025-12-02"},
    {"id": "78539b4e-b897-4bf9-9b3e-10c596dc49ca", "name": "Penny", "day": "2025-12-03"},
    {"id": "ad8c227f-fdee-479a-8e38-a879ef983b86", "name": "Amy", "day": "2025-12-02"},
    {"id": "48d13e60-648f-4a4a-a3ce-210be8e47371", "name": "Howard", "day": "2025-12-03"},
    {"id": "8372a380-a758-46a1-89fd-2e242ef03be5", "name": "Bernadette", "day": "2025-12-04"},
  ];

  int version = 2;

  @override
  void initState() {
    super.initState();
    NotificationService().initNotification();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('Notifications'),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: EdgeInsets.all(10),
          itemCount: data.length,
          itemBuilder: (BuildContext context, int index) {
            return ListTile(
              key: ValueKey<String>(data[index]['id']!),
              title: Text(data[index]['name']!),
              subtitle: Text(data[index]['day']!),
              trailing: IconButton(
                onPressed: () {
                  //when tapped
                  //v1 - show immediate local notification
                  if (version == 1) {
                    debugPrint('Show immediate notification');
                    NotificationService().showNotification(
                      id: index,
                      title: 'My App',
                      body: 'Hello ${data[index]['name']}',
                    );
                  }
                  //v2 - schedule a notification
                  if (version == 2) {
                    DateTime theDay = DateTime.parse(data[index]['day']!);
                    DateTime now = DateTime.now();

                    NotificationService().scheduleNotification(
                      id: Random().nextInt(50),
                      title: 'Giftr Reminder',
                      body: 'Birthday reminder for ${data[index]['name']}',
                      year: theDay.year,
                      month: theDay.month,
                      day: theDay.day,
                      hour: now.hour,
                      minute: now.minute + 1,
                    );
                  }
                },
                icon: Icon(
                  Icons.notification_important,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
