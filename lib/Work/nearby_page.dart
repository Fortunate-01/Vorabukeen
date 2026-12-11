import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:country_state_city/country_state_city.dart' as csc;
import 'package:latlong2/latlong.dart';
import 'package:vorabukeen/Work/provider_profile_page.dart';
import 'package:vorabukeen/Work/user_session.dart';

class NearbyPage extends StatefulWidget {
  const NearbyPage({super.key});

  @override
  State<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends State<NearbyPage> {
  static const Color navy = Color(0xFF10266B);
  static const Color blue = Color(0xFF0B5FFF);
  final List<_NearbyProvider> _providers = const [
    _NearbyProvider(
      name: 'Kingsley Barber',
      category: 'Barber',
      rating: 4.8,
      reviewCount: 120,
      distance: '1.2 km',
      price: '₦5,000 / session',
      image: 'assets/images/barbb.jpg',
      isOnline: true,
    ),
    _NearbyProvider(
      name: 'Smart Cutz',
      category: 'Barber',
      rating: 4.7,
      reviewCount: 98,
      distance: '2.4 km',
      price: '₦4,500 / session',
      image: 'assets/images/barbb.jpg',
      isOnline: false,
    ),
    _NearbyProvider(
      name: 'Tunde Electricals',
      category: 'Electrical Services',
      rating: 4.8,
      reviewCount: 86,
      distance: '1.8 km',
      price: 'From ₦8,000',
      image: 'assets/images/sen2.png',
      isOnline: true,
    ),
  ];

  bool _showMap = true;
  String _category = 'All services';
  List<csc.State> _availableStates = [];
  LatLng _mapCenter = const LatLng(6.145, 6.785);

  @override
  void initState() {
    super.initState();
    _loadStates();
  }

  Future<void> _loadStates() async {
    final states = await csc.getStatesOfCountry(UserSession.countryCode);
    if (!mounted) return;
    final selectedState = UserSession.nearbyState.isNotEmpty
        ? UserSession.nearbyState
        : UserSession.state;
    final state = states.where(
      (item) => item.name.toLowerCase() == selectedState.toLowerCase(),
    );
    setState(() {
      _availableStates = states;
      if (state.isNotEmpty) _mapCenter = _coordinatesFor(state.first);
    });
  }

  LatLng _coordinatesFor(csc.State state) {
    final latitude = double.tryParse(state.latitude ?? '');
    final longitude = double.tryParse(state.longitude ?? '');
    if (latitude == null || longitude == null) {
      return _mapCenter;
    }
    return LatLng(latitude, longitude);
  }

  List<_NearbyProvider> get _filteredProviders => _category == 'All services'
      ? _providers
      : _providers.where((provider) => provider.category == _category).toList();

  void _openProfile(_NearbyProvider provider) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ProviderProfilePage(
          name: provider.name,
          category: provider.category,
          rating: provider.rating,
          reviewCount: provider.reviewCount,
          distance: provider.distance,
          price: provider.price,
          image: provider.image,
        ),
      ),
    );
  }

  Future<void> _showLocationPicker() async {
    if (_availableStates.isEmpty) await _loadStates();
    if (!mounted) return;
    if (_availableStates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No states are available for this country.'),
        ),
      );
      return;
    }

    final selected = await showModalBottomSheet<csc.State>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Choose a state in ${UserSession.country}',
                style: const TextStyle(
                  color: navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final state in _availableStates)
              ListTile(
                title: Text(state.name),
                trailing: state.name == UserSession.nearbyState
                    ? const Icon(Icons.check, color: blue)
                    : null,
                onTap: () => Navigator.pop(context, state),
              ),
          ],
        ),
      ),
    );
    if (selected == null) return;
    await UserSession.setNearbyState(selected.name);
    if (!mounted) return;
    setState(() => _mapCenter = _coordinatesFor(selected));
  }

  Future<void> _showFilters() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final category in [
              'All services',
              'Barber',
              'Electrical Services',
            ])
              ListTile(
                title: Text(category),
                trailing: _category == category
                    ? const Icon(Icons.check, color: blue)
                    : null,
                onTap: () => Navigator.pop(context, category),
              ),
          ],
        ),
      ),
    );
    if (selected != null) setState(() => _category = selected);
  }

  @override
  Widget build(BuildContext context) {
    final providers = _filteredProviders;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nearby',
                  style: TextStyle(
                    color: navy,
                    fontSize: 28,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F7FB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: InkWell(
                    onTap: _showLocationPicker,
                    borderRadius: BorderRadius.circular(20),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, color: blue, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          UserSession.nearbyLocation,
                          style: const TextStyle(
                            color: navy,
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: navy,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _modeButton('Map', _showMap, () {
                      setState(() => _showMap = true);
                    }),
                    const SizedBox(width: 10),
                    _modeButton('List', !_showMap, () {
                      setState(() => _showMap = false);
                    }),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _showFilters,
                        icon: const Icon(Icons.tune, size: 17),
                        label: const Text('Filters'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: navy,
                          side: const BorderSide(color: Color(0xFFE6EAF0)),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_showMap)
            SizedBox(
              height: 220,
              child: FlutterMap(
                key: ValueKey(UserSession.nearbyState),
                options: MapOptions(initialCenter: _mapCenter, initialZoom: 8),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.vorabukeen',
                  ),
                  MarkerLayer(
                    markers: [
                      for (var index = 0; index < providers.length; index++)
                        Marker(
                          point: LatLng(
                            _mapCenter.latitude + (index - 1) * 0.008,
                            _mapCenter.longitude + (index - 1) * 0.008,
                          ),
                          width: 42,
                          height: 48,
                          child: GestureDetector(
                            onTap: () => _openProfile(providers[index]),
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 38,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          Expanded(
            child: providers.isEmpty
                ? const Center(
                    child: Text('No providers found for this category.'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                    itemCount: providers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _providerCard(providers[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _modeButton(String label, bool active, VoidCallback onPressed) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(
          label == 'Map' ? Icons.near_me : Icons.format_list_bulleted,
          size: 17,
        ),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: active ? Colors.white : navy,
          backgroundColor: active ? blue : Colors.white,
          side: BorderSide(color: active ? blue : const Color(0xFFE6EAF0)),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }

  Widget _providerCard(_NearbyProvider provider) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _openProfile(provider),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE6EAF0)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    Image.asset(
                      provider.image,
                      width: 100,
                      height: 112,
                      fit: BoxFit.cover,
                    ),
                    if (provider.isOnline)
                      Positioned(
                        top: 7,
                        left: 7,
                        child: Container(
                          width: 15,
                          height: 15,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            provider.name,
                            style: const TextStyle(
                              color: navy,
                              fontFamily: 'Inter',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(Icons.verified, color: blue, size: 17),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '⭐ ${provider.rating.toStringAsFixed(1)} (${provider.reviewCount} reviews) · ${provider.distance}',
                      style: const TextStyle(
                        color: Color(0xFF667085),
                        fontFamily: 'Inter',
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      provider.price,
                      style: const TextStyle(
                        color: navy,
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        _badge('Pro', Icons.bolt, blue),
                        _badge('Verified', Icons.verified, Colors.green),
                        if (provider.isTopRated)
                          _badge('Top Rated', Icons.location_on, blue),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7FB),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      alignment: Alignment.center,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'View Profile',
                            style: TextStyle(
                              color: blue,
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, color: blue, size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(String label, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _NearbyProvider {
  final String name;
  final String category;
  final double rating;
  final int reviewCount;
  final String distance;
  final String price;
  final String image;
  final bool isOnline;

  bool get isTopRated => rating >= 4.8 && reviewCount >= 100;

  const _NearbyProvider({
    required this.name,
    required this.category,
    required this.rating,
    required this.reviewCount,
    required this.distance,
    required this.price,
    required this.image,
    required this.isOnline,
  });
}
