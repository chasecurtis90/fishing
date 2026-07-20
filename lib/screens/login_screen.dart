import 'package:flutter/material.dart';

import '../services/admin_service.dart';
import '../services/auth_service.dart';
import '../services/condition_alerts_service.dart';
import '../services/condition_matching_service.dart';
import '../services/feed_media_service.dart';
import '../services/feed_service.dart';
import '../services/fishing_score_service.dart';
import '../services/notification_service.dart';
import '../services/official_reports_service.dart';
import '../services/tide_service.dart';
import '../services/tournament_service.dart';
import '../services/user_profile_service.dart';
import '../services/weather_service.dart';
import '../theme/app_colors.dart';
import '../widgets/ktt_logo.dart';
import 'main_shell_screen.dart';
import 'onboarding_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.authService,
    required this.feedService,
    required this.feedMediaService,
    required this.userProfileService,
    required this.officialReportsService,
    required this.tideService,
    required this.weatherService,
    required this.fishingScoreService,
    required this.tournamentService,
    required this.conditionAlertsService,
    required this.conditionMatchingService,
    required this.notificationService,
    required this.adminService,
  });

  final AuthService authService;
  final FeedService feedService;
  final FeedMediaService feedMediaService;
  final UserProfileService userProfileService;
  final OfficialReportsService officialReportsService;
  final TideService tideService;
  final WeatherService weatherService;
  final FishingScoreService fishingScoreService;
  final TournamentService tournamentService;
  final ConditionAlertsService conditionAlertsService;
  final ConditionMatchingService conditionMatchingService;
  final NotificationService notificationService;
  final AdminService adminService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthService _authService;
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await _authService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => MainShellScreen(
            authService: _authService,
            feedService: widget.feedService,
            feedMediaService: widget.feedMediaService,
            userProfileService: widget.userProfileService,
            officialReportsService: widget.officialReportsService,
            tideService: widget.tideService,
            weatherService: widget.weatherService,
            fishingScoreService: widget.fishingScoreService,
            tournamentService: widget.tournamentService,
            conditionAlertsService: widget.conditionAlertsService,
            conditionMatchingService: widget.conditionMatchingService,
            notificationService: widget.notificationService,
            adminService: widget.adminService,
          ),
        ),
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Check your connection and try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToSignUp() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OnboardingScreen(
          authService: _authService,
          feedService: widget.feedService,
          feedMediaService: widget.feedMediaService,
          userProfileService: widget.userProfileService,
          officialReportsService: widget.officialReportsService,
          tideService: widget.tideService,
          weatherService: widget.weatherService,
          fishingScoreService: widget.fishingScoreService,
          tournamentService: widget.tournamentService,
          conditionAlertsService: widget.conditionAlertsService,
          conditionMatchingService: widget.conditionMatchingService,
          notificationService: widget.notificationService,
          adminService: widget.adminService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                const KttLogo(size: 96),
                const SizedBox(height: 24),
                Text(
                  'Welcome Back',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sign in to track tides, reports, and tournaments.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your email';
                    }
                    if (!value.contains('@')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _signIn(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter your password';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Password reset is coming soon. Contact support if you need help.',
                                ),
                              ),
                            );
                          },
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _signIn,
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sign In'),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account?",
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    TextButton(
                      onPressed: _goToSignUp,
                      child: const Text('Sign Up'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
