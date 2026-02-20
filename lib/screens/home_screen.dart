import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';
import 'dart:math';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  late User _currentUser;
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  late AnimationController _fireController;

  // final List<Color> _habitColors = [
  //   Colors.deepPurple,
  //   Colors.teal,
  //   Colors.orange,
  //   Colors.indigo,
  //   Colors.pink,
  //   Colors.green,
  //   Colors.cyan,
  // ];

  @override
  void initState() {
    super.initState();
    _currentUser = _auth.currentUser!;
    _fetchUserData();
    _fireController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _fireController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserData() async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(_currentUser.uid)
          .get();
      if (doc.exists) {
        setState(() {
          _userData = doc.data();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No user data found in Firestore."),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to load user data."),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthScreen()),
      );
    }
  }

  void _showAddHabitDialog() {
    final _habitController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.card,
        title: Text(
          'Add New Habit',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: TextField(
          controller: _habitController,
          decoration: InputDecoration(
            hintText: 'Enter habit name',
            hintStyle: TextStyle(color: AppTheme.textSecondary),
            filled: true,
            fillColor: AppTheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            onPressed: () async {
              final habitName = _habitController.text.trim();
              if (habitName.isEmpty) return;

              await _firestore.collection('users').doc(_currentUser.uid).set({
                'streaks': {habitName: 0},
              }, SetOptions(merge: true));

              setState(() {
                _userData?['streaks'][habitName] = 0;
              });

              Navigator.pop(context);
            },
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _incrementStreak(String habitName) async {
    final currentStreak = (_userData?['streaks'][habitName] ?? 0) as int;
    final newStreak = currentStreak + 1;

    try {
      await _firestore.collection('users').doc(_currentUser.uid).update({
        'streaks.$habitName': newStreak,
      });

      setState(() {
        _userData?['streaks'][habitName] = newStreak;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update streak.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _resetStreak(String habitName) async {
    try {
      await _firestore.collection('users').doc(_currentUser.uid).update({
        'streaks.$habitName': 0,
      });

      setState(() {
        _userData?['streaks'][habitName] = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$habitName streak reset.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to reset streak.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _deleteHabit(String habitName) async {
    try {
      await _firestore.collection('users').doc(_currentUser.uid).update({
        'streaks.$habitName': FieldValue.delete(),
      });

      setState(() {
        _userData?['streaks'].remove(habitName);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to delete habit.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Color _getFireColor(int streak) {
    if (streak >= 1000) return Colors.deepPurpleAccent.shade700;
    if (streak >= 100) return Colors.purple;
    if (streak >= 10) return Colors.redAccent;
    if (streak >= 5) return Colors.orange;
    if (streak >= 3) return Colors.yellow;
    return Colors.white;
  }

  String _getMotivationText() {
    final streaks = (_userData?['streaks'] as Map<String, dynamic>?) ?? {};
    if (streaks.isEmpty) return "Let's start building some amazing habits!";

    int maxStreak = streaks.values.isEmpty
        ? 0
        : (streaks.values.map((e) => e as int).reduce(max));

    if (maxStreak >= 1000) return "🌌 Legendary streak! You're unstoppable!";
    if (maxStreak >= 100) return "💜 Monumental streak! Keep crushing it!";
    if (maxStreak >= 7) return "🔥 You're on fire! Keep it going!";
    if (maxStreak >= 3) return "Keep up the streak! You're doing great!";
    return "Small steps every day lead to big changes!";
  }

  Color _getHabitCardColor(String habitName) {
    // Generate a hue between 0-360 based on habitName hash
    final int hash = habitName.hashCode;
    final double hue = (hash % 360).toDouble();

    // Saturation and Lightness tuned for dark futuristic theme
    return HSLColor.fromAHSL(1.0, hue, 0.6, 0.25).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final streaks = (_userData?['streaks'] as Map<String, dynamic>?) ?? {};

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.card,
        title: const Text('CTRL - Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _handleLogout),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            )
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Motivational Text
                  Text(
                    _getMotivationText(),
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your Habit Streaks:',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: streaks.isEmpty
                        ? Center(
                            child: Text(
                              'No streaks yet. Start building habits!',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                          )
                        : ListView(
                            children: streaks.entries.map((e) {
                              final habitName = e.key;
                              final count = e.value as int;
                              final showFire = count > 0;
                              final color = _getHabitCardColor(habitName);
                              return Dismissible(
                                key: Key(habitName),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  color: Colors.redAccent,
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                onDismissed: (_) => _deleteHabit(habitName),
                                child: Card(
                                  color: color.withOpacity(0.2),
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: ListTile(
                                    title: Row(
                                      children: [
                                        Text(
                                          habitName,
                                          style: TextStyle(
                                            color: AppTheme.textPrimary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        if (showFire)
                                          ScaleTransition(
                                            scale:
                                                Tween<double>(
                                                  begin: 0.9,
                                                  end: 1.2,
                                                ).animate(
                                                  CurvedAnimation(
                                                    parent: _fireController,
                                                    curve: Curves.easeInOut,
                                                  ),
                                                ),
                                            child: Icon(
                                              Icons.local_fire_department,
                                              color: _getFireColor(count),
                                            ),
                                          ),
                                      ],
                                    ),
                                    trailing: Text(
                                      '$count days',
                                      style: TextStyle(
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                    onTap: () => _incrementStreak(habitName),
                                    onLongPress: () => _resetStreak(habitName),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Tap a habit to increase streak. Swipe left to delete. Long press to reset.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        onPressed: _showAddHabitDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
