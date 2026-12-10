import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_detector.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_distance_policy.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_region_registry.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_geolocation_service.dart';
import 'package:taqwa_academy/features/prayer_times/domain/location_search_result.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';

class PrayerLocationScreen extends StatefulWidget {
  const PrayerLocationScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<PrayerLocationScreen> createState() => _PrayerLocationScreenState();
}

class _PrayerLocationScreenState extends State<PrayerLocationScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _loading = false;
  bool _searching = false;
  String? _errorKey;
  String? _searchMessageKey;
  List<LocationSearchResult> _suggestions = const [];
  Timer? _debounce;
  static const _detector = TajikistanDetector();
  static const _distancePolicy = TajikistanDistancePolicy();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onQueryChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_onQueryChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _refreshSuggestions);
  }

  Future<void> _refreshSuggestions() async {
    final query = _controller.text.trim();
    if (query.length < 2) {
      if (mounted) {
        setState(() {
          _suggestions = const [];
          _searching = false;
          _searchMessageKey = null;
        });
      }
      return;
    }

    setState(() {
      _searching = true;
      _searchMessageKey = null;
      _errorKey = null;
    });

    final locale = Localizations.localeOf(context);
    final response = await widget.deps.prayerTimesService.searchLocations(
      query: query,
      localeCode: locale.languageCode,
    );
    if (!mounted) return;
    setState(() {
      _suggestions = response.results;
      _searching = false;
      if (response.results.isEmpty) {
        _searchMessageKey = 'noResults';
      } else if (response.geocoderUnavailable) {
        _searchMessageKey = 'offlineLocalOnly';
      } else {
        _searchMessageKey = null;
      }
    });
  }

  Future<void> _selectSuggestion(LocationSearchResult result) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _errorKey = null;
      _suggestions = const [];
    });
    final service = widget.deps.prayerTimesService;
    final applyResult = await service.applySearchResult(result);
    if (!mounted) return;
    if (applyResult.isSuccess) {
      final location = applyResult.location!;
      if (_needsDistanceConfirmation(location)) {
        setState(() => _loading = false);
        await _showDistanceConfirmation(location);
        return;
      }
      if (mounted) Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _loading = false;
      _errorKey = 'cityNotFound';
    });
  }

  Future<void> _useGps() async {
    final service = widget.deps.prayerTimesService;
    setState(() {
      _loading = true;
      _errorKey = null;
    });
    final result = await service.refreshGpsLocation();
    if (!mounted) return;
    if (result.isSuccess) {
      final location = result.location!;
      if (_needsDistanceConfirmation(location)) {
        setState(() => _loading = false);
        await _showDistanceConfirmation(location);
        return;
      }
      if (mounted) Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _loading = false;
      _errorKey = switch (result.failure) {
        PrayerLocationFailure.permissionDenied => 'permissionDenied',
        PrayerLocationFailure.locationDisabled => 'locationDisabled',
        _ => 'generic',
      };
    });
  }

  Future<void> _searchCity() async {
    final query = _controller.text.trim();
    if (query.length < 2) return;
    if (_suggestions.isNotEmpty) {
      await _selectSuggestion(_suggestions.first);
      return;
    }
    setState(() {
      _loading = true;
      _errorKey = null;
    });
    final service = widget.deps.prayerTimesService;
    final result = await service.setManualCity(query);
    if (!mounted) return;
    if (result.isSuccess) {
      if (mounted) Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _loading = false;
      _errorKey = 'cityNotFound';
    });
  }

  String? _errorMessage(AppLocalizations l10n) {
    return switch (_errorKey) {
      'permissionDenied' => l10n.prayerLocationDenied,
      'locationDisabled' => l10n.prayerLocationDisabled,
      'cityNotFound' => l10n.prayerCityNotFound,
      _ => null,
    };
  }

  String? _searchMessage(AppLocalizations l10n) {
    return switch (_searchMessageKey) {
      'noResults' => l10n.locationSearchNoResults,
      'offlineLocalOnly' => l10n.locationSearchOfflineLocalOnly,
      _ => null,
    };
  }

  bool _isTajikistan(PrayerLocation? location) {
    if (location == null) return false;
    return _detector.isTajikistan(
      countryName: location.countryName,
      countryCode: location.countryCode,
      timezoneId: location.timezoneId,
      latitude: location.latitude,
      longitude: location.longitude,
    );
  }

  bool _needsDistanceConfirmation(PrayerLocation location) {
    if (!_isTajikistan(location)) return false;
    final distance = location.distanceKm;
    if (distance == null) return false;
    return _distancePolicy.requiresConfirmation(distance);
  }

  Future<void> _showDistanceConfirmation(PrayerLocation location) async {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final region = TajikistanRegionRegistry.byId(location.matchedRegionId);
    if (region == null) return;
    final city = region.names.forLocale(locale.languageCode);
    final distance = location.distanceKm!.toStringAsFixed(1);

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(l10n.prayerConfirmNearestRegion(city, distance)),
          content: Text(
            l10n.prayerDistanceRequiresConfirmation(
              _distancePolicy.approximateMaxKm.round(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                await widget.deps.prayerTimesService.selectOfficialRegion(
                  region.id,
                );
                if (mounted) Navigator.of(context).pop(true);
              },
              child: Text(l10n.prayerSelectOfficialRegion),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                final fallback = location.copyWith(
                  useAstronomicalFallback: true,
                );
                await widget.deps.prayerTimesService.applyLocation(fallback);
                if (mounted) Navigator.of(context).pop(true);
              },
              child: Text(l10n.prayerUseAstronomicalCalculation),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final saved = widget.deps.prayerTimesService.savedLocation;
    final error = _errorMessage(l10n);
    final searchMessage = _searchMessage(l10n);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prayerLocationScreenTitle)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (_loading) const LinearProgressIndicator(),
          if (error != null) ...[
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton.icon(
            onPressed: _loading ? null : _useGps,
            icon: const Icon(Icons.my_location_outlined),
            label: Text(l10n.prayerUseGps),
          ),
          if (_errorKey == 'locationDisabled' ||
              _errorKey == 'permissionDenied') ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed:
                  () =>
                      widget.deps.prayerTimesService.geolocation
                          .openDeviceSettings(),
              child: Text(l10n.prayerOpenSettings),
            ),
          ],
          const SizedBox(height: 24),
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            decoration: InputDecoration(
              labelText: l10n.locationSearchHint,
              border: const OutlineInputBorder(),
              suffixIcon:
                  _searching
                      ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                      : null,
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: _loading ? null : (_) => _searchCity(),
          ),
          if (_searching) ...[
            const SizedBox(height: 8),
            Text(l10n.locationSearchLoading),
          ],
          if (searchMessage != null) ...[
            const SizedBox(height: 8),
            Text(searchMessage),
          ],
          if (_suggestions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Material(
              elevation: 1,
              borderRadius: BorderRadius.circular(12),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _suggestions.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = _suggestions[index];
                  return ListTile(
                    title: Text(item.displayCity),
                    subtitle: Text(item.displayCountry),
                    onTap: _loading ? null : () => _selectSuggestion(item),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: _loading ? null : _searchCity,
            child: Text(l10n.prayerSearchCityButton),
          ),
          if (saved != null) ...[
            const SizedBox(height: 24),
            Text(
              l10n.prayerLocationUpdated(
                MaterialLocalizations.of(
                  context,
                ).formatShortDate(saved.updatedAt),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _loading ? null : _useGps,
              child: Text(l10n.prayerRefreshLocation),
            ),
          ],
        ],
      ),
    );
  }
}
