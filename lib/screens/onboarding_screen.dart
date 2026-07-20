import 'package:flutter/material.dart';

import '../models/fishing_location.dart';
import '../models/user_profile.dart';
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
import '../services/location_service.dart';
import '../theme/app_colors.dart';
import '../widgets/location_picker.dart';
import 'main_shell_screen.dart';

enum _LocationChoice { currentLocation, chooseArea }

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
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
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _stepTitles = [
    'Create your account',
    'Set your home waters',
    'Choose your targets',
  ];

  final _pageController = PageController();
  final _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];
  final _locationService = LocationService();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  int _currentStep = 0;
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isLocating = false;

  _LocationChoice _locationChoice = _LocationChoice.currentLocation;
  FishingLocation? _selectedLocation;
  double _searchRadius = LocationService.defaultRadiusMiles;
  FishingType _fishingType = FishingType.inshore;
  final Set<String> _selectedSpecies = {};

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      final location = await _locationService.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _selectedLocation = location;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to detect location. Choose your home waters manually.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _onFishingTypeChanged(FishingType type) {
    final available = type.availableSpecies.toSet();
    setState(() {
      _fishingType = type;
      _selectedSpecies.removeWhere((species) => !available.contains(species));
    });
  }

  void _toggleSpecies(String species) {
    setState(() {
      if (_selectedSpecies.contains(species)) {
        _selectedSpecies.remove(species);
      } else {
        _selectedSpecies.add(species);
      }
    });
  }

  bool _validateLocationStep() {
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select or detect a home fishing area to continue.'),
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _nextStep() async {
    FocusScope.of(context).unfocus();

    if (_currentStep == 0) {
      if (!_formKeys[0].currentState!.validate()) return;
    } else if (_currentStep == 1) {
      if (!_validateLocationStep()) return;
    } else if (_currentStep == 2) {
      if (_selectedSpecies.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select at least one target species.')),
        );
        return;
      }
      await _completeOnboarding();
      return;
    }

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
    setState(() => _currentStep += 1);
  }

  void _previousStep() {
    FocusScope.of(context).unfocus();
    if (_currentStep == 0) {
      Navigator.pop(context);
      return;
    }
    _pageController.previousPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
    setState(() => _currentStep -= 1);
  }

  Future<void> _completeOnboarding() async {
    final location = _selectedLocation;
    if (location == null) return;

    setState(() => _isLoading = true);
    try {
      await widget.authService.signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        county: location.county,
        city: location.city,
        state: location.state,
        latitude: location.latitude,
        longitude: location.longitude,
        searchRadius: _searchRadius,
        fishingType: _fishingType,
        targetSpecies: _fishingType.availableSpecies
            .where(_selectedSpecies.contains)
            .toList(),
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => MainShellScreen(
            authService: widget.authService,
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
        (_) => false,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.deepOcean, AppColors.oceanSurface],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _isLoading ? null : _previousStep,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Step ${_currentStep + 1} of ${_stepTitles.length}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            _stepTitles[_currentStep],
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Row(
                  children: [
                    for (var i = 0; i < _stepTitles.length; i++) ...[
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 4,
                          decoration: BoxDecoration(
                            color: i <= _currentStep
                                ? AppColors.aqua
                                : AppColors.oceanLight.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      if (i < _stepTitles.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _AccountStep(
                      formKey: _formKeys[0],
                      nameController: _nameController,
                      emailController: _emailController,
                      passwordController: _passwordController,
                      obscurePassword: _obscurePassword,
                      onTogglePassword: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                    _LocationStep(
                      formKey: _formKeys[1],
                      locationChoice: _locationChoice,
                      selectedLocation: _selectedLocation,
                      isLocating: _isLocating,
                      searchRadius: _searchRadius,
                      locationService: _locationService,
                      onLocationChoiceChanged: (choice) async {
                        setState(() => _locationChoice = choice);
                        if (choice == _LocationChoice.currentLocation &&
                            _selectedLocation == null) {
                          await _fetchCurrentLocation();
                        }
                      },
                      onLocationSelected: (location) {
                        setState(() => _selectedLocation = location);
                      },
                      onRadiusChanged: (radius) {
                        setState(() => _searchRadius = radius);
                      },
                      onRefreshLocation: _fetchCurrentLocation,
                    ),
                    _FishingStep(
                      formKey: _formKeys[2],
                      fishingType: _fishingType,
                      selectedSpecies: _selectedSpecies,
                      onFishingTypeChanged: _onFishingTypeChanged,
                      onSpeciesToggled: _toggleSpecies,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _nextStep,
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _currentStep == _stepTitles.length - 1
                                ? 'Finish & Go Fishing'
                                : 'Continue',
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountStep extends StatelessWidget {
  const _AccountStep({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePassword,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onTogglePassword;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome aboard',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create your account to unlock tides, reports, and tournaments tailored to where you fish.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 28),
            TextFormField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter your name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: emailController,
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
              controller: passwordController,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: onTogglePassword,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter a password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationStep extends StatelessWidget {
  const _LocationStep({
    required this.formKey,
    required this.locationChoice,
    required this.selectedLocation,
    required this.isLocating,
    required this.searchRadius,
    required this.locationService,
    required this.onLocationChoiceChanged,
    required this.onLocationSelected,
    required this.onRadiusChanged,
    required this.onRefreshLocation,
  });

  final GlobalKey<FormState> formKey;
  final _LocationChoice locationChoice;
  final FishingLocation? selectedLocation;
  final bool isLocating;
  final double searchRadius;
  final LocationService locationService;
  final ValueChanged<_LocationChoice> onLocationChoiceChanged;
  final ValueChanged<FishingLocation> onLocationSelected;
  final ValueChanged<double> onRadiusChanged;
  final Future<void> Function() onRefreshLocation;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Where do you fish?',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'We will personalize your dashboard, map, and reports around your home waters.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 24),
            _LocationChoiceCard(
              icon: Icons.my_location,
              title: 'Use Current Location',
              subtitle: 'Detect your nearest fishing hub automatically',
              selected: locationChoice == _LocationChoice.currentLocation,
              onTap: () => onLocationChoiceChanged(_LocationChoice.currentLocation),
            ),
            const SizedBox(height: 12),
            _LocationChoiceCard(
              icon: Icons.search,
              title: 'Choose Home Fishing Area',
              subtitle: 'Search cities and counties across the Treasure Coast',
              selected: locationChoice == _LocationChoice.chooseArea,
              onTap: () => onLocationChoiceChanged(_LocationChoice.chooseArea),
            ),
            const SizedBox(height: 24),
            if (locationChoice == _LocationChoice.currentLocation)
              _SelectedLocationCard(
                location: selectedLocation,
                isLoading: isLocating,
                onRefresh: onRefreshLocation,
              )
            else
              LocationPicker(
                locationService: locationService,
                selectedLocation: selectedLocation,
                onLocationSelected: onLocationSelected,
              ),
            const SizedBox(height: 24),
            const Text(
              'Search Radius',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: searchRadius,
                    min: 5,
                    max: 50,
                    divisions: 9,
                    label: '${searchRadius.round()} mi',
                    onChanged: onRadiusChanged,
                  ),
                ),
                Text(
                  '${searchRadius.round()} mi',
                  style: const TextStyle(
                    color: AppColors.aquaBright,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationChoiceCard extends StatelessWidget {
  const _LocationChoiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.aqua.withValues(alpha: 0.12)
                : AppColors.oceanSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? AppColors.aqua
                  : AppColors.oceanLight.withValues(alpha: 0.4),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.aqua.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.aquaBright),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.aquaBright : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedLocationCard extends StatelessWidget {
  const _SelectedLocationCard({
    required this.location,
    required this.isLoading,
    required this.onRefresh,
  });

  final FishingLocation? location;
  final bool isLoading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.oceanMid, AppColors.oceanLight],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: isLoading
          ? const Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 14),
                Text('Detecting your location…'),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.place, color: AppColors.sand),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        location?.displayLabel ?? 'Location unavailable',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onRefresh,
                      icon: const Icon(Icons.refresh, color: AppColors.foam),
                      tooltip: 'Refresh location',
                    ),
                  ],
                ),
                if (location != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${location!.county} County, ${location!.state}',
                    style: const TextStyle(color: AppColors.foam),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${location!.latitude.toStringAsFixed(4)}, '
                    '${location!.longitude.toStringAsFixed(4)}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _FishingStep extends StatelessWidget {
  const _FishingStep({
    required this.formKey,
    required this.fishingType,
    required this.selectedSpecies,
    required this.onFishingTypeChanged,
    required this.onSpeciesToggled,
  });

  final GlobalKey<FormState> formKey;
  final FishingType fishingType;
  final Set<String> selectedSpecies;
  final ValueChanged<FishingType> onFishingTypeChanged;
  final ValueChanged<String> onSpeciesToggled;

  @override
  Widget build(BuildContext context) {
    final availableSpecies = fishingType.availableSpecies;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'What do you chase?',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pick your fishing style and target species so we can surface the right reports and events.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 24),
            const Text(
              'Fishing Type',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            SegmentedButton<FishingType>(
              segments: [
                for (final type in FishingType.values)
                  ButtonSegment(
                    value: type,
                    label: Text(type.label),
                  ),
              ],
              selected: {fishingType},
              onSelectionChanged: (selection) {
                onFishingTypeChanged(selection.first);
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Target Species',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final species in availableSpecies)
                  FilterChip(
                    label: Text(species),
                    selected: selectedSpecies.contains(species),
                    selectedColor: AppColors.aqua.withValues(alpha: 0.35),
                    checkmarkColor: AppColors.aquaBright,
                    labelStyle: TextStyle(
                      color: selectedSpecies.contains(species)
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                    side: BorderSide(
                      color: selectedSpecies.contains(species)
                          ? AppColors.aqua
                          : AppColors.oceanLight.withValues(alpha: 0.5),
                    ),
                    onSelected: (_) => onSpeciesToggled(species),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
