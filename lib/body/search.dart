import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:vorabukeen/Work/user_session.dart';
import 'package:vorabukeen/body/FullMapPage.dart';

class ServiceItem {
  final String image;
  final String name;
  final String category; // matches the chip names
  final String subtitle;
  final String rating;
  final String distance;
  final String price;
  final String country;
  final String state;
  final String city;
  final int priceValue;
  final bool isAvailable;
  final ServiceType serviceType;

  const ServiceItem({
    required this.image,
    required this.name,
    required this.category,
    required this.subtitle,
    required this.rating,
    required this.distance,
    required this.price,
    required this.country,
    required this.state,
    required this.city,
    required this.priceValue,
    required this.isAvailable,
    required this.serviceType,
  });
}

enum ServiceType { providerVisitsCustomer, customerVisitsProvider }

class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  static const Color navy = Color(0xFF10266B);
  static const Color blue = Color(0xFF0B5FFF);
  static const Color grey = Color(0xFF667085);
  static const Color borderColor = Color(0xffE6EAF0);
  static const Color selectedFilterColor = Color(0xFF1417A7);
  static const Color unselectedFilterColor = Color(0xffF9F1F1);
  static const Color unselectedFilterBorder = Color(0xffDED4D4);

  // Center of the map (Onitsha). Change this to your default area.
  static const LatLng _center = LatLng(6.1667, 6.7833);

  final TextEditingController _controller = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _minimumPriceController = TextEditingController();
  final TextEditingController _maximumPriceController = TextEditingController();
  String _query = '';
  String _category = 'All';
  String _minimumRating = 'Any';
  bool? _availability;
  ServiceType? _serviceType;
  final Set<String> _favorites = {};

  final List<String> _categories = const [
    'All',
    'Fashion Design',
    'Electrician',
    'Barber',
    'Plumbing',
    'Cleaning',
    'Carpentry',
    'Tutoring',
    'Photography',
    'Catering',
    'Delivery',
    'IT Services',
    'Shoe Vendor',
    'Phone Technician',
  ];

  // Replace with your real data later
  final List<ServiceItem> _allServices = const [
    ServiceItem(
      image: 'assets/images/sen1.png',
      name: 'Stitch by Ada',
      category: 'Fashion Design',
      subtitle: 'Fashion Design',
      rating: '4.9 (124)',
      distance: '0.8 km',
      price: 'From ₦15,000',
      country: 'Nigeria',
      state: 'Anambra',
      city: 'Onitsha',
      priceValue: 15000,
      isAvailable: true,
      serviceType: ServiceType.customerVisitsProvider,
    ),
    ServiceItem(
      image: 'assets/images/sen2.png',
      name: 'Tunde Electricals',
      category: 'Electrician',
      subtitle: 'Electrical Services',
      rating: '4.8 (86)',
      distance: '1.2 km',
      price: 'From ₦8,000',
      country: 'Nigeria',
      state: 'Anambra',
      city: 'Onitsha',
      priceValue: 8000,
      isAvailable: true,
      serviceType: ServiceType.providerVisitsCustomer,
    ),
    ServiceItem(
      image: 'assets/images/barbb.jpg',
      name: 'Sharp Cuts Barbers',
      category: 'Barber',
      subtitle: 'Barber',
      rating: '4.7 (59)',
      distance: '1.2 km',
      price: 'From ₦2,000',
      country: 'Nigeria',
      state: 'Anambra',
      city: 'Onitsha',
      priceValue: 2000,
      isAvailable: false,
      serviceType: ServiceType.customerVisitsProvider,
    ),
    ServiceItem(
      image: 'assets/images/sen1.png',
      name: 'FixIt Plumbing',
      category: 'Plumbing',
      subtitle: 'Plumbing',
      rating: '4.6 (41)',
      distance: '1.5 km',
      price: 'From ₦6,000',
      country: 'Nigeria',
      state: 'Anambra',
      city: 'Onitsha',
      priceValue: 6000,
      isAvailable: true,
      serviceType: ServiceType.providerVisitsCustomer,
    ),
  ];

  // Pins shown on the map
  final List<LatLng> _pins = const [
    LatLng(6.1720, 6.7740),
    LatLng(6.1620, 6.7700),
    LatLng(6.1700, 6.7900),
    LatLng(6.1580, 6.7860),
    LatLng(6.1750, 6.7820),
  ];

  List<ServiceItem> get _results {
    final q = _query.trim().toLowerCase();
    final country = _countryController.text.trim().toLowerCase();
    final state = _stateController.text.trim().toLowerCase();
    final city = _cityController.text.trim().toLowerCase();
    final minimumPrice = int.tryParse(_minimumPriceController.text);
    final maximumPrice = int.tryParse(_maximumPriceController.text);
    return _allServices.where((s) {
      final matchesCategory = _category == 'All' || s.category == _category;
      final matchesQuery =
          q.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.subtitle.toLowerCase().contains(q) ||
          s.category.toLowerCase().contains(q);
      final rating = double.tryParse(s.rating.split(' ').first) ?? 0;
      final requiredRating =
          double.tryParse(_minimumRating.replaceAll('+', '')) ?? 0;
      final matchesPrice =
          (minimumPrice == null || s.priceValue >= minimumPrice) &&
          (maximumPrice == null || s.priceValue <= maximumPrice);
      final matchesLocation =
          s.country.toLowerCase().contains(country) &&
          s.state.toLowerCase().contains(state) &&
          s.city.toLowerCase().contains(city);
      final matchesAvailability =
          _availability == null || s.isAvailable == _availability;
      final matchesServiceType =
          _serviceType == null || s.serviceType == _serviceType;
      return matchesCategory &&
          matchesQuery &&
          matchesPrice &&
          matchesLocation &&
          rating >= requiredRating &&
          matchesAvailability &&
          matchesServiceType;
    }).toList();
  }

  bool get _isSearching => _query.trim().isNotEmpty;
  int get _activeFilterCount {
    var count = 0;
    if (_category != 'All') count++;
    if (_countryController.text.trim().isNotEmpty) count++;
    if (_stateController.text.trim().isNotEmpty) count++;
    if (_cityController.text.trim().isNotEmpty) count++;
    if (_minimumPriceController.text.isNotEmpty) count++;
    if (_maximumPriceController.text.isNotEmpty) count++;
    if (_minimumRating != 'Any') count++;
    if (_availability != null) count++;
    if (_serviceType != null) count++;
    return count;
  }

  @override
  void dispose() {
    _controller.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _minimumPriceController.dispose();
    _maximumPriceController.dispose();
    super.dispose();
  }

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, updateSheet) => SafeArea(
          top: false,
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.85,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 16, 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Filter services',
                          style: TextStyle(
                            color: navy,
                            fontSize: 20,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(_resetFilters);
                          updateSheet(() {});
                        },
                        child: const Text('Reset'),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: navy),
                        tooltip: 'Close filters',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _filterSection(
                          'Category',
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _categories.map((category) {
                              return _filterChip(
                                category,
                                selected: _category == category,
                                onTap: () {
                                  setState(() => _category = category);
                                  updateSheet(() {});
                                },
                              );
                            }).toList(),
                          ),
                        ),
                        _filterSection(
                          'Location',
                          Column(
                            children: [
                              _locationInput(
                                'Country',
                                _countryController,
                                updateSheet,
                              ),
                              const SizedBox(height: 10),
                              _locationInput(
                                'State',
                                _stateController,
                                updateSheet,
                              ),
                              const SizedBox(height: 10),
                              _locationInput(
                                'City',
                                _cityController,
                                updateSheet,
                              ),
                            ],
                          ),
                        ),
                        _filterSection(
                          'Price range (₦)',
                          Row(
                            children: [
                              Expanded(
                                child: _priceInput(
                                  'Minimum',
                                  _minimumPriceController,
                                  updateSheet,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _priceInput(
                                  'Maximum',
                                  _maximumPriceController,
                                  updateSheet,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _filterSection(
                          'Minimum rating',
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: ['Any', '3+', '4+', '4.5+'].map((value) {
                              return _filterChip(
                                value,
                                selected: _minimumRating == value,
                                onTap: () {
                                  setState(() => _minimumRating = value);
                                  updateSheet(() {});
                                },
                              );
                            }).toList(),
                          ),
                        ),
                        _filterSection(
                          'Availability',
                          Wrap(
                            spacing: 8,
                            children: [
                              _filterChip(
                                'Any',
                                selected: _availability == null,
                                onTap: () {
                                  setState(() => _availability = null);
                                  updateSheet(() {});
                                },
                              ),
                              _filterChip(
                                'Available now',
                                selected: _availability == true,
                                onTap: () {
                                  setState(() => _availability = true);
                                  updateSheet(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                        _filterSection(
                          'Service type',
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _filterChip(
                                'Any',
                                selected: _serviceType == null,
                                onTap: () {
                                  setState(() => _serviceType = null);
                                  updateSheet(() {});
                                },
                              ),
                              _filterChip(
                                'Provider visits customer',
                                selected:
                                    _serviceType ==
                                    ServiceType.providerVisitsCustomer,
                                onTap: () {
                                  setState(
                                    () => _serviceType =
                                        ServiceType.providerVisitsCustomer,
                                  );
                                  updateSheet(() {});
                                },
                              ),
                              _filterChip(
                                'Customer visits provider',
                                selected:
                                    _serviceType ==
                                    ServiceType.customerVisitsProvider,
                                onTap: () {
                                  setState(
                                    () => _serviceType =
                                        ServiceType.customerVisitsProvider,
                                  );
                                  updateSheet(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedFilterColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text('Show ${_results.length} services'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _resetFilters() {
    _category = 'All';
    _minimumRating = 'Any';
    _availability = null;
    _serviceType = null;
    _countryController.clear();
    _stateController.clear();
    _cityController.clear();
    _minimumPriceController.clear();
    _maximumPriceController.clear();
  }

  Widget _filterSection(String title, Widget content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              title,
              style: const TextStyle(
                color: navy,
                fontSize: 14,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          content,
        ],
      ),
    );
  }

  Widget _filterChip(
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? selectedFilterColor : unselectedFilterColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? selectedFilterColor : unselectedFilterBorder,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black,
              fontSize: 13,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _locationInput(
    String label,
    TextEditingController controller,
    StateSetter updateSheet,
  ) {
    return TextField(
      controller: controller,
      textCapitalization: TextCapitalization.words,
      onChanged: (_) {
        setState(() {});
        updateSheet(() {});
      },
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF8F8FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: unselectedFilterBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: unselectedFilterBorder),
        ),
      ),
    );
  }

  Widget _priceInput(
    String label,
    TextEditingController controller,
    StateSetter updateSheet,
  ) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (_) {
        setState(() {});
        updateSheet(() {});
      },
      decoration: InputDecoration(
        labelText: label,
        prefixText: '₦ ',
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF8F8FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: unselectedFilterBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: unselectedFilterBorder),
        ),
      ),
    );
  }

  void _openFullMap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullMapPage(center: _center, pins: _pins),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // const SizedBox(height: 16),

              // TITLE + Filter + BELL
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Browse Services',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: navy,
                        fontFamily: 'Inter',
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: _openFilters,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: borderColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.tune, size: 18, color: navy),
                          const SizedBox(width: 5),
                          const Text(
                            'Filter',
                            style: TextStyle(
                              color: navy,
                              fontSize: 13,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down, color: navy),
                          if (_activeFilterCount > 0)
                            CircleAvatar(
                              radius: 9,
                              backgroundColor: selectedFilterColor,
                              child: Text(
                                '$_activeFilterCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // TODO: open notifications
                    },
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: borderColor, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.notifications_none,
                        size: 26,
                        color: navy,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // SEARCH BAR
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) => setState(() => _query = v),
                  style: const TextStyle(
                    color: navy,
                    fontFamily: 'Inter',
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search for services...',
                    hintStyle: const TextStyle(
                      color: Color(0xff667085),
                      fontFamily: 'Inter',
                      fontSize: 13,
                      height: 1.40,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xff667085),
                      size: 20,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Color(0xff667085),
                            ),
                            onPressed: () {
                              _controller.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // CATEGORY CHIPS
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final c = _categories[i];
                    final active = c == _category;
                    return GestureDetector(
                      onTap: () => setState(() => _category = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF1417A7)
                              : const Color(0xffF9F1F1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: active
                                ? const Color(0xFF1220A8)
                                : const Color(0xffDED4D4),
                          ),
                        ),
                        child: Text(
                          c,
                          style: TextStyle(
                            color: active ? Colors.white : Color(0xff000000),
                            fontSize: 15,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // SERVICES NEAR YOU + MAP (hidden while typing a search)
              if (!_isSearching) ...[
                Row(
                  children: [
                    const Text(
                      'Services near you',
                      style: TextStyle(
                        color: navy,
                        fontSize: 15,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        UserSession.location,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xff667085),
                          fontSize: 11,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _miniMap(),
                const SizedBox(height: 16),
              ] else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${results.length} result${results.length == 1 ? '' : 's'} for "${_query.trim()}"',
                    style: const TextStyle(
                      color: Color(0xff000000),
                      fontSize: 13,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

              // SERVICE CARDS
              if (results.isEmpty)
                _emptyState()
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: results.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 245,
                  ),
                  itemBuilder: (_, i) => _serviceCard(results[i]),
                ),

              // BOTTOM BANNER (hidden while typing a search)
              if (!_isSearching) ...[
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    // TODO: open all categories screen
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xffC7D3E9),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Need something else?',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 17,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Explore 25+ categories on Vorabukeen',
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 12,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: navy, size: 28),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ---------- MINI MAP ----------

  Widget _miniMap() {
    return GestureDetector(
      onTap: _openFullMap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 190,
          child: Stack(
            children: [
              // The preview map is not draggable, tapping opens the big one
              IgnorePointer(
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: 14,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.vorabukeen',
                    ),
                    MarkerLayer(markers: _buildMarkers()),
                  ],
                ),
              ),

              // Barber chip
              Positioned(
                top: 14,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(color: Color(0x22000000), blurRadius: 8),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.content_cut, color: navy, size: 18),
                        SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Barber',
                              style: TextStyle(
                                color: navy,
                                fontSize: 12,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '1.2 km',
                              style: TextStyle(
                                color: grey,
                                fontSize: 10,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.chevron_right, color: navy, size: 18),
                      ],
                    ),
                  ),
                ),
              ),

              // Expand hint
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Color(0x22000000), blurRadius: 6),
                    ],
                  ),
                  child: const Icon(Icons.open_in_full, color: navy, size: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Marker> _buildMarkers() {
    return [
      ..._pins.map(
        (p) => Marker(
          point: p,
          width: 40,
          height: 40,
          child: const Icon(Icons.location_on, color: Colors.red, size: 36),
        ),
      ),
      Marker(
        point: _center,
        width: 60,
        height: 60,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: blue.withOpacity(0.15),
          ),
          child: Center(
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: blue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
            ),
          ),
        ),
      ),
    ];
  }

  // ---------- CARDS ----------

  Widget _emptyState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.search_off, size: 56, color: grey),
            SizedBox(height: 12),
            Text(
              'No services found',
              style: TextStyle(
                color: navy,
                fontSize: 16,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Try a different name or category.',
              style: TextStyle(color: grey, fontSize: 13, fontFamily: 'Inter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceCard(ServiceItem item) {
    final isFav = _favorites.contains(item.name);

    return GestureDetector(
      onTap: () {
        // TODO: open the service details screen
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: Image.asset(item.image, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isFav) {
                          _favorites.remove(item.name);
                        } else {
                          _favorites.add(item.name);
                        }
                      });
                    },
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: isFav ? Colors.red : navy,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: const TextStyle(
                      color: grey,
                      fontSize: 11,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '★ ${item.rating} · ${item.distance}',
                    style: const TextStyle(
                      color: navy,
                      fontSize: 11,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.price,
                    style: const TextStyle(
                      color: blue,
                      fontSize: 12,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
