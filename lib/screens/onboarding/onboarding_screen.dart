import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/app_colors.dart';
import '../../core/preferences_service.dart';
import '../../models/user_profile.dart';
import '../home/home_screen.dart'; // Will create next

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final _formKey = GlobalKey<FormState>();

  // Data
  String _name = '';
  String _university = '';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 90));
  double _targetGPA = 3.5;
  String _personalGoal = '';

  int _currentPage = 0;

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final profile = UserProfile(
        name: _name,
        university: _university,
        semesterStart: _startDate,
        semesterEnd: _endDate,
        targetGPA: _targetGPA,
        personalGoal: _personalGoal,
      );

      final prefs = PreferencesService();
      await prefs.saveUserProfile(profile);
      await prefs.setOnboardingComplete(true);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/background.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (p) => setState(() => _currentPage = p),
                    physics:
                        const NeverScrollableScrollPhysics(), // Prevent swipe for validation
                    children: [
                      _buildStep1Welcome(),
                      _buildStep2Academics(),
                      _buildStep3Goals(),
                    ],
                  ),
                ),
                _buildBottomBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep1Welcome() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.access_time_filled,
            size: 80,
            color: AppColors.primaryContainer,
          ),
          const SizedBox(height: 24),
          Text(
            "Welcome to TimeMaster SL",
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textHeading,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            "Your academic assistant for creating bite-sized tasks and staying focused.",
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.textBody),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          TextFormField(
            style: const TextStyle(color: AppColors.textBody),
            decoration: const InputDecoration(
              labelText: "What's your name?",
              prefixIcon: Icon(Icons.person, color: AppColors.textLight),
            ),
            validator: (v) => v!.isEmpty ? "Please enter your name" : null,
            onSaved: (v) => _name = v!,
          ),
        ],
      ),
    );
  }

  Widget _buildStep2Academics() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Academic Details",
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: AppColors.textHeading),
          ),
          const SizedBox(height: 32),
          TextFormField(
            style: const TextStyle(color: AppColors.textBody),
            decoration: const InputDecoration(
              labelText: "University / Institute",
              prefixIcon: Icon(Icons.school, color: AppColors.textLight),
            ),
            validator: (v) => v!.isEmpty ? "Enter university name" : null,
            onSaved: (v) => _university = v!,
          ),
          const SizedBox(height: 24),
          _buildDatePicker(
            "Semester Start",
            _startDate,
            (d) => setState(() => _startDate = d),
          ),
          const SizedBox(height: 16),
          _buildDatePicker(
            "Semester End",
            _endDate,
            (d) => setState(() => _endDate = d),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3Goals() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Set Your Goals",
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: AppColors.textHeading),
          ),
          const SizedBox(height: 32),
          Text(
            "Target GPA: ${_targetGPA.toStringAsFixed(1)}",
            style: const TextStyle(color: AppColors.textBody),
          ),
          Slider(
            value: _targetGPA,
            min: 2.0,
            max: 4.0,
            divisions: 20,
            activeColor: AppColors.secondary,
            label: _targetGPA.toString(),
            onChanged: (v) => setState(() => _targetGPA = v),
          ),
          const SizedBox(height: 24),
          TextFormField(
            style: const TextStyle(color: AppColors.textBody),
            decoration: const InputDecoration(
              labelText: "Personal Goal (e.g., Submit early)",
              prefixIcon: Icon(Icons.flag, color: AppColors.textLight),
            ),
            onSaved: (v) => _personalGoal = v ?? '',
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(
    String label,
    DateTime date,
    Function(DateTime) onSelect,
  ) {
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (d != null) onSelect(d);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primaryContainer.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: AppColors.textLight),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: AppColors.textLight, fontSize: 12),
                ),
                Text(
                  DateFormat.yMMMd().format(date),
                  style: const TextStyle(
                    color: AppColors.textBody,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage > 0)
            TextButton(
              onPressed: () => _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              ),
              child: const Text(
                "Back",
                style: TextStyle(color: AppColors.textLight),
              ),
            )
          else
            const SizedBox.shrink(),
          ElevatedButton(
            onPressed: _nextPage,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.onSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            child: Text(_currentPage == 2 ? "Get Started" : "Next"),
          ),
        ],
      ),
    );
  }
}
