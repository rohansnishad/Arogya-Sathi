// lib/features/nearby_search/screens/nearby_facilities_screen.dart

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'medical_facility.dart';

class NearbyFacilitiesScreen extends StatefulWidget {
  const NearbyFacilitiesScreen({super.key});

  @override
  State<NearbyFacilitiesScreen> createState() => _NearbyFacilitiesScreenState();
}

class _NearbyFacilitiesScreenState extends State<NearbyFacilitiesScreen> {
  // --- THE FIX: Expanded the list with many more facilities ---
  static const List<MedicalFacility> _sourceFacilities = [
    MedicalFacility(
      name: 'Yashwantrao Chavan Memorial Hospital (YCMH)',
      address: 'Sant Tukaram Nagar, Pimpri Colony, Pimpri-Chinchwad, Maharashtra 411018',
      typeDescription: 'Government Multispeciality Hospital',
      type: FacilityType.hospital,
      googleMapsQuery: 'YCMH Pimpri',
      latitude: 18.6343,
      longitude: 73.8039,
    ),
    MedicalFacility(
      name: 'Aditya Birla Memorial Hospital',
      address: 'Aditya Birla Hospital Marg, Thergaon, Pimpri-Chinchwad, Maharashtra 411033',
      typeDescription: 'Private Multispeciality Hospital',
      type: FacilityType.hospital,
      googleMapsQuery: 'Aditya Birla Memorial Hospital, Pimpri-Chinchwad',
      latitude: 18.6015,
      longitude: 73.7635,
    ),
    MedicalFacility(
      name: 'Dr. D. Y. Patil Medical College, Hospital & Research Centre',
      address: 'Sant Tukaram Nagar, Pimpri Colony, Pimpri-Chinchwad, Maharashtra 411018',
      typeDescription: 'Private Medical College & Hospital',
      type: FacilityType.hospital,
      googleMapsQuery: 'Dr. D. Y. Patil Medical College, Pimpri',
      latitude: 18.6360,
      longitude: 73.8050,
    ),
    MedicalFacility(
      name: 'Lokmanya Hospital',
      address: 'S. No. 195, Nigdi, Pune, Maharashtra 411044',
      typeDescription: 'Orthopedic Specialty Hospital',
      type: FacilityType.hospital,
      googleMapsQuery: 'Lokmanya Hospital, Nigdi',
      latitude: 18.6481,
      longitude: 73.7623,
    ),
    MedicalFacility(
      name: 'Niramay Hospital',
      address: 'Near Bijlinagar, Chinchwad, Pune, Maharashtra 411033',
      typeDescription: 'Multispeciality Hospital',
      type: FacilityType.hospital,
      googleMapsQuery: 'Niramay Hospital Chinchwad',
      latitude: 18.6305,
      longitude: 73.7850,
    ),
    MedicalFacility(
      name: 'Star Hospital',
      address: 'Akurdi, Pune, Maharashtra 411035',
      typeDescription: 'Multispeciality Hospital',
      type: FacilityType.hospital,
      googleMapsQuery: 'Star Hospital Akurdi',
      latitude: 18.6470,
      longitude: 73.7725,
    ),
    MedicalFacility(
      name: 'Moraya Multispeciality Hospital',
      address: 'Keshav Nagar, Chinchwad, Pune, Maharashtra 411033',
      typeDescription: 'Multispeciality Hospital',
      type: FacilityType.hospital,
      googleMapsQuery: 'Moraya Multispeciality Hospital Chinchwad',
      latitude: 18.6400,
      longitude: 73.7880,
    ),
    MedicalFacility(
      name: 'Manipal Hospital, Baner',
      address: 'Baner - Mahalunge Rd, Pune, Maharashtra 411045',
      typeDescription: 'Private Multispeciality Hospital',
      type: FacilityType.hospital,
      googleMapsQuery: 'Manipal Hospital, Baner, Pune',
      latitude: 18.5580,
      longitude: 73.7890,
    ),
    MedicalFacility(
      name: 'Sahyadri Super Speciality Hospital, Deccan Gymkhana',
      address: 'Deccan Gymkhana, Pune, Maharashtra 411004',
      typeDescription: 'Private Super Speciality Hospital',
      type: FacilityType.hospital,
      googleMapsQuery: 'Sahyadri Super Speciality Hospital, Deccan Gymkhana, Pune',
      latitude: 18.5180,
      longitude: 73.8400,
    ),
    MedicalFacility(
      name: 'Dr. Joshi\'s Children\'s Clinic',
      address: 'Shop No. 5, Empire Estate, Chinchwad, Pune, Maharashtra 411019',
      typeDescription: 'Pediatrician (Child Specialist)',
      type: FacilityType.clinic,
      googleMapsQuery: 'Dr. Joshi\'s Children\'s Clinic, Chinchwad',
      latitude: 18.6286,
      longitude: 73.7915,
    ),
    MedicalFacility(
      name: 'Dr. Agarwal\'s Eye Hospital',
      address: 'Pimpri, Pune, Maharashtra 411018',
      typeDescription: 'Eye Specialist',
      type: FacilityType.specialist,
      googleMapsQuery: 'Dr Agarwal\'s Eye Hospital, Pimpri',
      latitude: 18.6250,
      longitude: 73.8150,
    ),
    MedicalFacility(
      name: 'Dr. Mehta\'s Dental Clinic',
      address: 'Akurdi Railway Station Road, Akurdi, Pune, Maharashtra 411035',
      typeDescription: 'Dentist',
      type: FacilityType.specialist,
      googleMapsQuery: 'Dr. Mehta\'s Dental Clinic, Akurdi',
      latitude: 18.6515,
      longitude: 73.7718,
    ),
  ];

  List<MedicalFacility> _allFacilities = [];
  List<MedicalFacility> _filteredFacilities = [];
  final TextEditingController _searchController = TextEditingController();
  Position? _currentPosition;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _allFacilities = List.from(_sourceFacilities);
    _determinePosition();
    _searchController.addListener(_filterFacilities);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _errorMessage = 'Location services are disabled. Showing default list.';
        _isLoading = false;
        _filterFacilities();
      });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _errorMessage = 'Location permissions are denied. Showing default list.';
          _isLoading = false;
          _filterFacilities();
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _errorMessage = 'Location permissions are permanently denied. Showing default list.';
        _isLoading = false;
        _filterFacilities();
      });
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = position;
        _sortFacilitiesByDistance();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to get location: $e';
        _isLoading = false;
        _filterFacilities();
      });
    }
  }

  void _sortFacilitiesByDistance() {
    if (_currentPosition == null) return;

    _allFacilities.sort((a, b) {
      final distanceA = Geolocator.distanceBetween(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        a.latitude,
        a.longitude,
      );
      final distanceB = Geolocator.distanceBetween(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        b.latitude,
        b.longitude,
      );
      return distanceA.compareTo(distanceB);
    });
    _filterFacilities();
  }

  void _filterFacilities() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredFacilities = _allFacilities.where((facility) {
        return facility.name.toLowerCase().contains(query) ||
            facility.typeDescription.toLowerCase().contains(query) ||
            facility.address.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> _launchGoogleMaps(String query) async {
    final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}');
    if (!await launchUrl(url)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Medical Facilities'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search by name, specialty, or area...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredFacilities.isEmpty
                ? const Center(child: Text('No facilities found.'))
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: _filteredFacilities.length,
              itemBuilder: (context, index) {
                final facility = _filteredFacilities[index];
                double? distanceInKm;
                if (_currentPosition != null) {
                  distanceInKm = Geolocator.distanceBetween(
                    _currentPosition!.latitude,
                    _currentPosition!.longitude,
                    facility.latitude,
                    facility.longitude,
                  ) / 1000;
                }
                return Card(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                facility.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (distanceInKm != null)
                              Text(
                                '${distanceInKm.toStringAsFixed(1)} km',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          facility.typeDescription,
                          style: TextStyle(
                            fontSize: 15,
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Divider(height: 20),
                        Text(facility.address, style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.navigation_outlined),
                            label: const Text('Navigate'),
                            onPressed: () => _launchGoogleMaps(facility.googleMapsQuery),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}