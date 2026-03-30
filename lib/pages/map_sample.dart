import 'dart:async';
import 'package:carpool_rider_training/modules/ride.dart';
import 'package:carpool_rider_training/pages/ride_info_page.dart';
import 'package:carpool_rider_training/routes.dart';
import 'package:carpool_rider_training/themes/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

//for reference
//unused

class MapSample extends StatefulWidget {
  const MapSample({super.key});

  @override
  State<MapSample> createState() => _MapSampleState();
}

class _MapSampleState extends State<MapSample> {
  final Completer<GoogleMapController> _mapController = Completer();

  Stream<List<Ride>>? _streamRides;
  Position? _userPosition;
  String? _selectedRideId;
  Set<Marker> _markers = {};

  String selectedFilter = 'Available Rides';
  int? selectedSeats;
  int? _tempSeats;
  List<String> selectedFeatures = [];
  List<String> _tempFeatures = [];

  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(3.1390, 101.6869), // KL default
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();
    _initLocation();
    _streamRides = getStreamRides();
  }

  Future<void> _initLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    final position = await Geolocator.getCurrentPosition();
    setState(() => _userPosition = position);

    // Move camera to user location
    final controller = await _mapController.future;
    controller.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(position.latitude, position.longitude),
        13,
      ),
    );
  }

  Stream<List<Ride>> getStreamRides() {
    return FirebaseFirestore.instance.collection('rides').snapshots().asyncMap((
      rideSnapshot,
    ) async {
      final rides = await Future.wait(
        rideSnapshot.docs.map((rideDoc) async {
          final driverDoc = await FirebaseFirestore.instance
              .collection('driver')
              .doc(rideDoc.data()['driverUid'])
              .get();
          return Ride.fromJson(rideDoc.data(), driverDoc.data()!, rideDoc.id);
        }).toList(),
      );
      return rides;
    });
  }

  double _distanceTo(Ride ride) {
    if (_userPosition == null) return double.infinity;
    return Geolocator.distanceBetween(
      _userPosition!.latitude,
      _userPosition!.longitude,
      ride.origin['latitude'],
      ride.origin['longitude'],
    );
  }

  void _updateMarkers(List<Ride> rides, {String? selectedId}) {
    // Show nearest 3 markers by default, or only selected one if tapped
    List<Ride> toShow;

    if (selectedId != null) {
      toShow = rides.where((r) => r.rideId == selectedId).toList();
    } else {
      final sorted = [...rides]
        ..sort((a, b) => _distanceTo(a).compareTo(_distanceTo(b)));
      toShow = sorted.take(3).toList();
    }

    setState(() {
      _markers = toShow.map((ride) {
        final isSelected = ride.rideId == selectedId;
        return Marker(
          markerId: MarkerId(ride.rideId),
          position: LatLng(ride.origin['latitude'], ride.origin['longitude']),
          infoWindow: InfoWindow(
            title: ride.driver.name,
            snippet: ride.origin['name'],
          ),
          icon: isSelected
              ? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen)
              : BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        );
      }).toSet();
    });
  }

  Future<void> _onCardTapped(Ride ride, List<Ride> allRides) async {
    final isAlreadySelected = _selectedRideId == ride.rideId;
    final newSelectedId = isAlreadySelected ? null : ride.rideId;

    setState(() => _selectedRideId = newSelectedId);
    _updateMarkers(allRides, selectedId: newSelectedId);

    final controller = await _mapController.future;

    if (newSelectedId != null) {
      // Zoom into selected ride origin
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(ride.origin['latitude'], ride.origin['longitude']),
          15,
        ),
      );
      // Show info window
      await controller.showMarkerInfoWindow(MarkerId(ride.rideId));
    } else {
      // Zoom back to user location or default
      await controller.animateCamera(
        _userPosition != null
            ? CameraUpdate.newLatLngZoom(
                LatLng(_userPosition!.latitude, _userPosition!.longitude),
                13,
              )
            : CameraUpdate.newCameraPosition(_defaultCamera),
      );
    }
  }

  Future<String> getProfilePicUrl(String userId) async {
    final userDoc = await FirebaseFirestore.instance
        .collection('driver')
        .doc(userId)
        .get();

    final profilePicUrl = userDoc.data()!['profilePicUrl'];
    return profilePicUrl;
  }

  void showFilterSheet(BuildContext context) {
    // init temp values to current
    _tempSeats = selectedSeats;
    _tempFeatures = List.from(selectedFeatures);

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: const EdgeInsets.all(AppTheme.s16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: AppTheme.s16),

                Text(
                  'Filter Rides',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SizedBox(height: AppTheme.s16),

                // seats
                Text(
                  'Minimum Seats',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: AppTheme.s8),
                Wrap(
                  spacing: 8,
                  children: [null, 2, 3, 4].map((seats) {
                    final label = seats == null ? 'Any' : '$seats+';
                    final isSelected = _tempSeats == seats;
                    return ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      onSelected: (_) =>
                          setModalState(() => _tempSeats = seats),
                    );
                  }).toList(),
                ),

                SizedBox(height: AppTheme.s16),

                // special features
                Text(
                  'Special Features',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: AppTheme.s8),
                Wrap(
                  spacing: 8,
                  children:
                      [
                        'Wheelchair Accessible ',
                        'Child Seat',
                        'Pet Friendly',
                      ].map((feature) {
                        final isSelected = _tempFeatures.contains(feature);
                        return FilterChip(
                          label: Text(feature),
                          selected: isSelected,
                          onSelected: (selected) => setModalState(() {
                            selected
                                ? _tempFeatures.add(feature)
                                : _tempFeatures.remove(feature);
                          }),
                        );
                      }).toList(),
                ),

                SizedBox(height: AppTheme.s24),

                // buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setModalState(() {
                            _tempSeats = null;
                            _tempFeatures = [];
                          });
                          setState(() {
                            selectedSeats = null;
                            selectedFeatures = [];
                          });
                          Navigator.pop(context);
                        },
                        child: Text('Reset'),
                      ),
                    ),
                    SizedBox(width: AppTheme.s12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectedSeats = _tempSeats;
                            selectedFeatures = List.from(_tempFeatures);
                          });
                          Navigator.pop(context);
                        },
                        child: Text('Apply'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppTheme.s16),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tS = Theme.of(context).textTheme;

    return Scaffold(
      body: StreamBuilder(
        stream: _streamRides,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Text('No data found');
          }

          final rides = snapshot.data!.where((r) {
            // if (selectedFilter == 'Joined Rides') {
            //   for (String userId in r.joinedUser) {
            //     return r.joinedUser.any(
            //       (userId) => userId == FirebaseAuth.instance.currentUser!.uid,
            //     );
            //   }
            // }
            // return r.status == false;
            if (selectedFilter == 'Joined Rides') {
              if (!r.joinedUser.any(
                (uid) => uid == FirebaseAuth.instance.currentUser!.uid,
              )) {
                return false;
              }
            } else {
              if (r.status != false) return false;
            }

            // seat filter
            if (selectedSeats != null && r.availableSeats < selectedSeats!) {
              return false;
            }

            // special feature filter
            if (selectedFeatures.isNotEmpty &&
                !selectedFeatures.every(
                  (f) => r.driver.vehicle.specialFeatures.contains(f),
                )) {
              return false;
            }

            return true;
          }).toList()..sort((a, b) => _distanceTo(a).compareTo(_distanceTo(b)));

          // Update markers when data arrives
          if (snapshot.hasData && _markers.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _updateMarkers(rides);
            });
          }

          return Column(
            children: [
              // ── 40% MAP ──────────────────────────────────────────
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.40,
                child: Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: _defaultCamera,
                      onMapCreated: (controller) {
                        _mapController.complete(controller);
                      },
                      markers: _markers,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                    ),

                    // Top-left: deselect hint when a ride is selected
                    if (_selectedRideId != null)
                      Positioned(
                        top: 48,
                        left: 16,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _selectedRideId = null);
                            _updateMarkers(rides);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(color: Colors.black26, blurRadius: 6),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_back,
                                  size: 16,
                                  color: Colors.black87,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Show all',
                                  style: tS.bodySmall?.copyWith(
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // ── 60% RIDE CARDS ───────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppTheme.s16),
                      child: Row(
                        children: [
                          DropdownButton<String>(
                            value: selectedFilter,
                            items: ['Available Rides', 'Joined Rides']
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e, style: tS.titleLarge),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedFilter = value!;
                              });
                            },
                          ),
                          Spacer(),
                          SizedBox(width: 8), // test //
                          Stack(
                            children: [
                              IconButton(
                                icon: Icon(Icons.tune),
                                onPressed: () => showFilterSheet(context),
                              ),
                              // red dot if any filter is active
                              if (selectedSeats != null ||
                                  selectedFeatures.isNotEmpty)
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          if (_userPosition != null)
                            Row(
                              children: [
                                Icon(
                                  Icons.near_me,
                                  size: 14,
                                  color: Colors.green,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Sorted by nearest',
                                  style: tS.bodySmall?.copyWith(
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),

                    // Ride list
                    // DONT TOUCH
                    Expanded(
                      child: snapshot.connectionState == ConnectionState.waiting
                          ? const Center(child: CircularProgressIndicator())
                          : rides.isEmpty
                          ? Center(
                              child: Text(
                                'No rides available',
                                style: tS.titleMedium,
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.s16,
                              ),
                              itemCount: rides.length,
                              itemBuilder: (context, index) {
                                final ride = rides[index];
                                final isSelected =
                                    _selectedRideId == ride.rideId;
                                final distanceM = _distanceTo(ride);
                                final distanceText =
                                    distanceM == double.infinity
                                    ? ''
                                    : distanceM < 1000
                                    ? '${distanceM.toStringAsFixed(0)} m away'
                                    : '${(distanceM / 1000).toStringAsFixed(1)} km away';

                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppTheme.s16,
                                  ),
                                  child: Card(
                                    clipBehavior: Clip.antiAlias,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.s16,
                                      ),
                                      side: BorderSide(
                                        color: isSelected
                                            ? Colors.green
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: InkWell(
                                      onTap: () => _onCardTapped(ride, rides),
                                      child: Padding(
                                        padding: const EdgeInsets.all(
                                          AppTheme.s8,
                                        ),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                CircleAvatar(
                                                  backgroundImage: NetworkImage(
                                                    ride.driver.profilePicUrl,
                                                  ),
                                                ),
                                                SizedBox(width: AppTheme.s12),

                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      ride.driver.name,
                                                      style: tS.titleLarge,
                                                    ),
                                                    Text(
                                                      ride
                                                          .driver
                                                          .vehicle
                                                          .carModel,
                                                      style: tS.bodyMedium,
                                                    ),
                                                  ],
                                                ),
                                                Spacer(),
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    Text(
                                                      'RM ${ride.fare.toStringAsFixed(2)}',
                                                      style: tS.titleMedium,
                                                    ),
                                                    if (distanceText.isNotEmpty)
                                                      Text(
                                                        distanceText,
                                                        style: tS.bodySmall
                                                            ?.copyWith(
                                                              color:
                                                                  Colors.green,
                                                            ),
                                                      ),
                                                  ],
                                                ),
                                              ],
                                            ),

                                            Row(
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets.all(
                                                    AppTheme.s8,
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      Icon(
                                                        Icons.circle_outlined,
                                                        color: Colors
                                                            .lightGreen[400],
                                                      ),
                                                      Container(
                                                        height: 50,
                                                        width: 4,
                                                        color: Colors
                                                            .lightGreen[400],
                                                      ),
                                                      Icon(
                                                        Icons
                                                            .radio_button_checked,
                                                        color: Colors
                                                            .lightGreen[400],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        ride.origin['name'],
                                                        style: tS.labelLarge,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      Text(
                                                        ride.origin['address'],
                                                        style: tS.bodySmall,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      SizedBox(
                                                        height: AppTheme.s32,
                                                      ),
                                                      Text(
                                                        ride.destination['name'],
                                                        style: tS.labelLarge,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      Text(
                                                        ride.destination['address'],
                                                        style: tS.bodySmall,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),

                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: AppTheme.s4,
                                                  ),
                                              child: Text(
                                                DateFormat(
                                                  'EEEE, dd/MM/yyyy HH:mm',
                                                ).format(ride.dateTime),
                                                style: tS.bodyMedium,
                                              ),
                                            ),

                                            Divider(),

                                            Row(
                                              children: [
                                                for (
                                                  int i = 0;
                                                  i < ride.availableSeats;
                                                  i++
                                                )
                                                  i < ride.occupiedSeats
                                                      ? Padding(
                                                          padding:
                                                              const EdgeInsets.only(
                                                                right:
                                                                    AppTheme.s4,
                                                              ),
                                                          child: FutureBuilder<String>(
                                                            future: getProfilePicUrl(
                                                              ride.joinedUser[i],
                                                            ),
                                                            builder: (context, snapshot) {
                                                              return CircleAvatar(
                                                                backgroundImage:
                                                                    snapshot.hasData &&
                                                                        snapshot
                                                                            .data!
                                                                            .isNotEmpty
                                                                    ? NetworkImage(
                                                                        snapshot
                                                                            .data!,
                                                                      )
                                                                    : null,
                                                                child:
                                                                    !snapshot
                                                                        .hasData
                                                                    ? Icon(
                                                                        Icons
                                                                            .person,
                                                                      )
                                                                    : null,
                                                              );
                                                            },
                                                          ),
                                                        )
                                                      : Padding(
                                                          padding:
                                                              const EdgeInsets.only(
                                                                right:
                                                                    AppTheme.s4,
                                                              ),
                                                          child: CircleAvatar(
                                                            child: Icon(
                                                              Icons
                                                                  .person_2_outlined,
                                                            ),
                                                          ),
                                                        ),

                                                Spacer(),
                                                SizedBox(
                                                  width: 110,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      Navigator.push(
                                                        context,
                                                        SlideFadeRoute(
                                                          page: RideInfoPage(
                                                            ride: ride,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                    child: Text('More Info'),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
