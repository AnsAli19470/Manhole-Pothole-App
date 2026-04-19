import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../providers/report_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/report.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final MapController _mapController = MapController();
  File? _imageFile;
  bool _isAnalyzing = false;
  int _step = 0; // 0 = upload, 1 = map, 2 = review
  String? _detectedIssue;
  String? _confidence;
  String? _rawDetectedLabel;
  final int _bonusPoints = 50;

  // Default: Riyadh (Saudi Arabia)
  LatLng _selectedLatLng = const LatLng(24.7136, 46.6753);
  String _locationName = 'Al Malqa, Riyadh';
  bool _isLocating = false;
  bool _isSearching = false;
  List<Map<String, dynamic>> _searchResults = [];

  @override
  void dispose() {
    _descriptionController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Fetch real GPS location and move map marker
  Future<void> _fetchGpsLocation() async {
    setState(() => _isLocating = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enable location services')),
          );
        }
        setState(() => _isLocating = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permission denied')),
            );
          }
          setState(() => _isLocating = false);
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Location permission permanently denied. Enable it in Settings.',
              ),
            ),
          );
        }
        setState(() => _isLocating = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final latLng = LatLng(position.latitude, position.longitude);

      // Reverse-geocode via Nominatim
      String name =
          '${position.latitude.toStringAsFixed(4)}, '
          '${position.longitude.toStringAsFixed(4)}';
      try {
        final uri = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse'
          '?lat=${position.latitude}&lon=${position.longitude}'
          '&format=json',
        );
        final resp = await http
            .get(uri, headers: {'User-Agent': 'amaar_app'})
            .timeout(const Duration(seconds: 6));
        if (resp.statusCode == 200) {
          final data = json.decode(resp.body);
          name = data['display_name'] ?? name;
        }
      } catch (_) {}

      if (mounted) {
        setState(() {
          _selectedLatLng = latLng;
          _locationName = name;
          _isLocating = false;
        });
        _mapController.move(latLng, 15);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLocating = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not get location: $e')));
      }
    }
  }

  /// Search Nominatim for a typed address
  Future<void> _searchLocation(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _isSearching = true);
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search'
        '?q=${Uri.encodeComponent(query)}&format=json&limit=5',
      );
      final resp = await http
          .get(uri, headers: {'User-Agent': 'amaar_app'})
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final List data = json.decode(resp.body);
        setState(() {
          _searchResults = data
              .map<Map<String, dynamic>>(
                (e) => {
                  'name': e['display_name'] as String,
                  'lat': double.parse(e['lat'].toString()),
                  'lon': double.parse(e['lon'].toString()),
                },
              )
              .toList();
        });
      }
    } catch (_) {
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _selectSearchResult(Map<String, dynamic> result) {
    final latLng = LatLng(result['lat'] as double, result['lon'] as double);
    setState(() {
      _selectedLatLng = latLng;
      _locationName = result['name'] as String;
      _searchResults = [];
      _searchController.clear();
    });
    _mapController.move(latLng, 15);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _imageFile = File(image.path);
          _isAnalyzing = true;
        });

        // Simulate AI analysis
        final reportProvider = Provider.of<ReportProvider>(
          context,
          listen: false,
        );
        final result = await reportProvider.analyzeImage(image.path);
        final parsed = (result ?? '').split('|');
        final issueType = parsed.isNotEmpty ? parsed[0].trim() : '';
        final confidence = parsed.length > 1 ? parsed[1] : null;

        final normalized = issueType.toLowerCase();
        final detectedKey = normalized.contains('pothole')
            ? 'pothole'
            : (normalized.contains('manhole') ? 'open_manhole' : 'unknown');

        final displayIssue = switch (detectedKey) {
          'pothole' => 'Pothole Detected',
          'open_manhole' => 'Open Manhole Detected',
          _ => 'Reported Issue',
        };

        final defaultDescription = switch (detectedKey) {
          'pothole' =>
            'Pothole detected on the road surface. This can damage vehicles and may cause accidents. Please repair it as soon as possible.',
          'open_manhole' =>
            'Open manhole detected. This is an immediate safety hazard for drivers and pedestrians. Please secure the area and fix it urgently.',
          _ =>
            'An issue was detected and needs inspection and appropriate action.',
        };

        // We intentionally don't show the detailed result on this UI mock.
        // We still await it to simulate the AI flow and show the loading state.
        if (mounted) {
          setState(() {
            _isAnalyzing = false;
            _step = 1; // Move to map step
            _detectedIssue = displayIssue;
            _rawDetectedLabel = issueType.isEmpty ? null : issueType;
            _confidence = confidence;
            if (_descriptionController.text.trim().isEmpty) {
              _descriptionController.text = defaultDescription;
            }
          });
        }
      }
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
      }
    }
  }

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  void _goToTab(BuildContext context, int index) {
    context.go('/home?tab=$index');
  }

  void _onNext() {
    if (_step == 1) {
      setState(() => _step = 2);
    }
  }

  Future<void> _submitAndClose() async {
    if (_imageFile == null) {
      _close(context);
      return;
    }

    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final report = Report(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _detectedIssue ?? 'Reported Issue',
      description: _descriptionController.text.trim(),
      location: _locationName,
      // TODO: upload to Firebase Storage for cross-device viewing.
      imageUrl: '',
      date: DateTime.now(),
      status: ReportStatus.pending,
      reportedBy: authProvider.currentUser?.fullName ?? 'Unknown',
      reportedByUid: authProvider.currentUser?.id,
      aiConfidence: _confidence,
      issueType: _rawDetectedLabel ?? _detectedIssue ?? 'Unknown',
    );

    await reportProvider.addReport(report);

    if (mounted) _close(context);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final baseTeal = AppTheme.primaryGreen;
    final bg = Color.lerp(baseTeal, Colors.white, 0.92)!;
    final headerBg = Color.lerp(baseTeal, Colors.black, 0.12)!;

    return Scaffold(
      backgroundColor: bg,
      extendBody: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            children: [
              // Header Card
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: headerBg,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(18, 16, 10, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            localizations.translate('report_issue'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            if (_step == 2) {
                              _submitAndClose();
                            } else {
                              _close(context);
                            }
                          },
                          icon: const Icon(Icons.close),
                          color: Colors.white.withOpacity(0.9),
                          splashRadius: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 18,
                          color: Colors.white.withOpacity(0.85),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          localizations.translate('ai_powered_analysis'),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_step == 0) ...[
                // Upload Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFDDE5E7),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                  child: Column(
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: baseTeal,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 16,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _imageFile != null
                            ? Image.file(_imageFile!, fit: BoxFit.cover)
                            : _isAnalyzing
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 40,
                              ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isAnalyzing
                            ? localizations.translate('ai_analyzing')
                            : localizations.translate(
                                'click_to_upload_or_drag_drop',
                              ),
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 14,
                          height: 1.35,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _isAnalyzing
                              ? null
                              : () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt, size: 18),
                          label: Text(localizations.translate('take_picture')),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: baseTeal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: _isAnalyzing
                              ? null
                              : () => _pickImage(ImageSource.gallery),
                          icon: Icon(Icons.upload, size: 18, color: baseTeal),
                          label: Text(
                            localizations.translate('upload_image'),
                            style: TextStyle(
                              color: baseTeal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: baseTeal, width: 1.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (_step == 1) ...[
                // ── GPS button ────────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLocating ? null : _fetchGpsLocation,
                    icon: _isLocating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.my_location, size: 20),
                    label: Text(
                      _isLocating
                          ? localizations.translate('locating')
                          : localizations.translate('use_my_location'),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: baseTeal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // ── Search box ────────────────────────────────────────────
                Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _searchLocation,
                      decoration: InputDecoration(
                        hintText: localizations.translate('search_location'),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _isSearching
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFDDE5E7),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFDDE5E7),
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                    // Search results dropdown
                    if (_searchResults.isNotEmpty)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFDDE5E7)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _searchResults.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, i) {
                            final r = _searchResults[i];
                            return ListTile(
                              dense: true,
                              leading: Icon(
                                Icons.location_on_outlined,
                                color: baseTeal,
                                size: 20,
                              ),
                              title: Text(
                                r['name'] as String,
                                style: const TextStyle(fontSize: 13),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => _selectSearchResult(r),
                            );
                          },
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                // ── Map Card ──────────────────────────────────────────────
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFDDE5E7),
                      width: 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    height: 320,
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _selectedLatLng,
                        initialZoom: 12,
                        onTap: (tapPosition, point) {
                          setState(() {
                            _selectedLatLng = point;
                            _locationName =
                                '${point.latitude.toStringAsFixed(4)}, '
                                '${point.longitude.toStringAsFixed(4)}';
                          });
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'amaar_app',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _selectedLatLng,
                              width: 48,
                              height: 48,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFC107),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.20),
                                      blurRadius: 12,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        Positioned(
                          left: 8,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.85),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '© OpenStreetMap',
                              style: TextStyle(fontSize: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Selected location label
                Row(
                  children: [
                    Icon(Icons.location_on, color: baseTeal, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _locationName,
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: 160,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _onNext,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: baseTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(localizations.translate('next')),
                  ),
                ),
              ] else ...[
                // Review (after map Next) - matches provided mock
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFDDE5E7),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Stack(
                    children: [
                      Center(
                        child: AspectRatio(
                          aspectRatio: 3 / 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: _imageFile != null
                                ? Image.file(_imageFile!, fit: BoxFit.cover)
                                : Container(color: const Color(0xFFF1F5F9)),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _imageFile = null;
                              _isAnalyzing = false;
                              _step = 0;
                              _detectedIssue = null;
                              _confidence = null;
                              _descriptionController.clear();
                            });
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Icon(
                              Icons.close,
                              color: const Color(0xFF0F172A).withOpacity(0.7),
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFDDE5E7),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.translate('detected_issue'),
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        localizations.translate(
                          _detectedIssue ?? 'Reported Issue',
                        ),
                        style: TextStyle(
                          color: baseTeal,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF5F2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              localizations.translate('road_maintenance'),
                              style: TextStyle(
                                color: baseTeal,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3CD),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '+$_bonusPoints ${localizations.translate('points')}',
                              style: const TextStyle(
                                color: Color(0xFFB45309),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Description Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFDDE5E7),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.translate('description'),
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF5F2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: TextField(
                          controller: _descriptionController,
                          minLines: 4,
                          maxLines: 6,
                          style: TextStyle(
                            color: Color.lerp(baseTeal, Colors.black, 0.25),
                            fontSize: 14,
                            height: 1.35,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        localizations.translate(
                          'you can edit the description if needed',
                        ),
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Location Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFDDE5E7),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Row(
                    children: [
                      Icon(Icons.location_on, color: baseTeal, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localizations.translate('location'),
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _locationName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Color.lerp(baseTeal, Colors.black, 0.25),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Actions Row
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () => _close(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Color(0xFFDDE5E7),
                              width: 1.2,
                            ),
                            foregroundColor: baseTeal,
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(localizations.translate('cancel')),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _submitAndClose,
                          icon: const Icon(Icons.send, size: 18),
                          label: Text(localizations.translate('submit issue')),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: baseTeal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      floatingActionButton: Transform.translate(
        offset: const Offset(0, 30), // lower to match the mock
        child: FloatingActionButton(
          onPressed: () {},
          backgroundColor: baseTeal,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        color: Colors.white,
        child: BottomAppBar(
          color: Colors.white,
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home,
                label: localizations.translate('home'),
                onTap: () => _goToTab(context, 0),
              ),
              _NavItem(
                icon: Icons.description,
                label: localizations.translate('track'),
                onTap: () => _goToTab(context, 1),
              ),
              const SizedBox(width: 40),
              _NavItem(
                icon: Icons.workspace_premium_outlined,
                label: localizations.translate('rewards'),
                onTap: () => _goToTab(context, 2),
              ),
              _NavItem(
                icon: Icons.person,
                label: localizations.translate('account'),
                onTap: () => _goToTab(context, 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // On the Report Issue flow, the bottom nav should not show "active" colors.
    // Keep everything neutral grey; only the center + FAB remains teal.
    const navColor = Color(0xFF94A3B8);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: navColor),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: navColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
