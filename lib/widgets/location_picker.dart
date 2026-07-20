import 'package:flutter/material.dart';

import '../models/fishing_location.dart';
import '../services/location_service.dart';
import '../theme/app_colors.dart';

class LocationPicker extends StatefulWidget {
  const LocationPicker({
    super.key,
    required this.locationService,
    required this.selectedLocation,
    required this.onLocationSelected,
  });

  final LocationService locationService;
  final FishingLocation? selectedLocation;
  final ValueChanged<FishingLocation> onLocationSelected;

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  final _searchController = TextEditingController();
  late List<FishingLocation> _results;

  @override
  void initState() {
    super.initState();
    _results = widget.locationService.allLocations;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _results = widget.locationService.search(_searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search city or county…',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _searchController.clear();
                      FocusScope.of(context).unfocus();
                    },
                  ),
            filled: true,
            fillColor: AppColors.oceanSurface,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 280),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.oceanSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.oceanLight.withValues(alpha: 0.45),
              ),
            ),
            child: _results.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No locations match your search.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _results.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      color: AppColors.oceanLight.withValues(alpha: 0.25),
                    ),
                    itemBuilder: (context, index) {
                      final location = _results[index];
                      final isSelected =
                          widget.selectedLocation?.city == location.city &&
                              widget.selectedLocation?.county ==
                                  location.county;

                      return ListTile(
                        leading: Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.location_on_outlined,
                          color: isSelected
                              ? AppColors.aquaBright
                              : AppColors.textSecondary,
                        ),
                        title: Text(
                          location.displayLabel,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          location.subtitle,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () => widget.onLocationSelected(location),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
