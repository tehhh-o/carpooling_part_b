import 'dart:async';

import 'package:carpool_rider_training/modules/ride.dart';
import 'package:carpool_rider_training/pages/my_profile_page.dart';
import 'package:carpool_rider_training/pages/ride_info_page.dart';
import 'package:carpool_rider_training/routes.dart';
import 'package:carpool_rider_training/themes/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Completer<GoogleMapController> mapController = Completer();
  Stream<List<Ride>>? streamRides;
  Position? userCurrentPosition;
  String? selectedRideId;
  String selectedFilter = 'Available Rides';
  Set<Marker> mapMarkers = {};

  static const CameraPosition defaultCameraPosition = CameraPosition(
    target: LatLng(2.3138, 102.3211),
    zoom: 12,
  );

  List<dynamic> seatOptions = ['Any', 2, 3, 4];
  List<String> specialFeatures = [
    'Wheelchair Accessible ',
    'Child Seat',
    'Pet Friendly',
  ];
  List<String> selectedFeatures = [];
  List<String> tempFeatures = [];
  int? selectedSeats;
  int? tempSeats;

  @override
  void initState() {
    super.initState();
    initLocation();
    streamRides = getStreamRides();
  }

  Stream<List<Ride>> getStreamRides() {
    return FirebaseFirestore.instance.collection('rides').snapshots().asyncMap((
      snapshot,
    ) async {
      final rides = await Future.wait(
        snapshot.docs.map((rideDoc) async {
          final driverDoc = await FirebaseFirestore.instance
              .collection('driver')
              .doc(rideDoc.data()['driverUid'])
              .get();
          return Ride.fromJson(rideDoc.data(), driverDoc.data()!, rideDoc.id);
        }),
      );
      return rides;
    });
  }

  Future<void> initLocation() async {
    bool servicesEnabled = await Geolocator.isLocationServiceEnabled();
    if (!servicesEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    final position = await Geolocator.getCurrentPosition();
    setState(() => userCurrentPosition = position);

    final controller = await mapController.future;
    controller.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(position.latitude, position.longitude),
        12,
      ),
    );
  }

  Future<String> getProfilePicUrl(String userId) async {
    final userDoc = await FirebaseFirestore.instance
        .collection('driver')
        .doc(userId)
        .get();

    return userDoc.data()!['profilePicUrl'];
  }

  double distanceTo(Ride ride) {
    if (userCurrentPosition == null) return double.infinity;
    return Geolocator.distanceBetween(
      userCurrentPosition!.latitude,
      userCurrentPosition!.longitude,
      ride.origin['latitude'],
      ride.origin['longitude'],
    );
  }

  void updateMarkers(List<Ride> rides) {
    List<Ride> toShow;

    if (selectedRideId != null) {
      toShow = rides.where((r) => r.rideId == selectedRideId).toList();
    } else {
      rides.sort((a, b) => distanceTo(a).compareTo(distanceTo(b)));
      toShow = rides.take(3).toList();
    }

    setState(() {
      mapMarkers = toShow.map((ride) {
        return Marker(
          markerId: MarkerId(ride.rideId),
          position: LatLng(ride.origin['latitude'], ride.origin['longitude']),
          infoWindow: InfoWindow(
            title: ride.driver.name,
            snippet: ride.origin['name'],
          ),
        );
      }).toSet();
    });
  }

  Future<void> onCardTap(Ride ride, List<Ride> rides) async {
    selectedRideId = selectedRideId == ride.rideId ? null : ride.rideId;
    final controller = await mapController.future;
    updateMarkers(rides);
    if (selectedRideId == ride.rideId) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(ride.origin['latitude'], ride.origin['longitude']),
          16,
        ),
      );
      await controller.showMarkerInfoWindow(MarkerId(ride.rideId));
    } else {
      await controller.animateCamera(
        userCurrentPosition == null
            ? CameraUpdate.newCameraPosition(defaultCameraPosition)
            : CameraUpdate.newLatLngZoom(
                LatLng(
                  userCurrentPosition!.latitude,
                  userCurrentPosition!.longitude,
                ),
                13,
              ),
      );
    }
  }

  void showFilterModalSheet(BuildContext context) {
    tempSeats = selectedSeats;
    tempFeatures = List.from(selectedFeatures);
    final tS = Theme.of(context).textTheme;

    showModalBottomSheet(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsetsGeometry.all(AppTheme.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filter Rides', style: tS.titleLarge),
              SizedBox(height: AppTheme.s12),
              Text('Minimum Seats', style: tS.bodyMedium),
              SizedBox(height: AppTheme.s8),
              Wrap(
                spacing: AppTheme.s8,
                children: seatOptions
                    .map(
                      (option) => ChoiceChip(
                        label: Text(option == 'Any' ? 'Any' : '$option +'),
                        selected: option == 'Any'
                            ? tempSeats == null
                            : tempSeats == option,
                        onSelected: (value) => setModalState(
                          () => tempSeats = option == 'Any' ? null : option,
                        ),
                      ),
                    )
                    .toList(),
              ),
              SizedBox(height: AppTheme.s8),
              Text('Special Features', style: tS.bodyMedium),
              SizedBox(height: AppTheme.s8),
              Wrap(
                spacing: AppTheme.s8,
                children: specialFeatures
                    .map(
                      (option) => FilterChip(
                        label: Text(option),
                        selected: tempFeatures.contains(option),
                        onSelected: (isSelected) => setModalState(
                          () => isSelected
                              ? tempFeatures.add(option)
                              : tempFeatures.remove(option),
                        ),
                      ),
                    )
                    .toList(),
              ),

              SizedBox(height: AppTheme.s24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setModalState(() {
                          tempSeats = null;
                          tempFeatures = [];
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
                          selectedSeats = tempSeats;
                          selectedFeatures = List.from(tempFeatures);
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tS = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Kongsi Kereta'),
        scrolledUnderElevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.push(context, SlideFadeRoute(page: MyProfilePage())),
            icon: Icon(Icons.person),
          ),
        ],
      ),

      body: StreamBuilder(
        stream: streamRides,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.data == null || !snapshot.hasData) {
            return Center();
          }

          final rides = snapshot.data!.where((ride) {
            if (selectedFilter == 'Joined Rides') {
              if (!ride.joinedUser.any(
                (user) => user == FirebaseAuth.instance.currentUser!.uid,
              )) {
                return false;
              }
            } else {
              if (ride.status != false) return false;
            }

            if (selectedSeats != null && ride.availableSeats < selectedSeats!) {
              return false;
            }

            if (selectedFeatures.isNotEmpty &&
                !selectedFeatures.every(
                  (feature) =>
                      ride.driver.vehicle.specialFeatures.contains(feature),
                )) {
              return false;
            }

            return true;
          }).toList();

          WidgetsBinding.instance.addPostFrameCallback((_) {
            updateMarkers(rides);
          });

          return Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.3,
                child: Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: defaultCameraPosition,
                      onMapCreated: (controller) {
                        mapController.complete(controller);
                      },
                      markers: mapMarkers,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppTheme.s16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    DropdownButton<String>(
                      value: selectedFilter,
                      items: [
                        DropdownMenuItem(
                          value: 'Available Rides',
                          child: Text('Available Rides'),
                        ),
                        DropdownMenuItem(
                          value: 'Joined Rides',
                          child: Text('Joined Rides'),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => selectedFilter = value!),
                    ),
                    Spacer(),
                    Stack(
                      children: [
                        IconButton(
                          onPressed: () => showFilterModalSheet(context),
                          icon: Icon(Icons.tune),
                        ),
                      ],
                    ),
                    userCurrentPosition == null
                        ? Row(
                            children: [
                              Icon(Icons.near_me_disabled, color: Colors.grey),
                              SizedBox(width: AppTheme.s4),
                              Text(
                                'Default Sorting',
                                style: tS.bodySmall!.copyWith(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Icon(Icons.near_me, color: Colors.green),
                              SizedBox(width: AppTheme.s4),
                              Text(
                                'Sorted by nearest',
                                style: tS.bodySmall!.copyWith(
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  itemCount: rides.length,
                  itemBuilder: (context, index) {
                    final ride = rides[index];
                    final isSelected = selectedRideId == ride.rideId;

                    return Padding(
                      padding: EdgeInsetsGeometry.all(AppTheme.s16),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadiusGeometry.circular(
                            AppTheme.s16,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? Colors.green
                                : Colors.transparent,
                          ),
                        ),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              onCardTap(ride, rides);
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(AppTheme.s8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                        SizedBox(
                                          width: 100,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                ride.driver.vehicle.carPlate,
                                                style: tS.bodyMedium,
                                              ),
                                              Text(
                                                ride.driver.vehicle.carModel,
                                                style: tS.bodyMedium,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    Spacer(),
                                    Text(
                                      'RM ${ride.fare.toStringAsFixed(2)}',
                                      style: tS.titleLarge,
                                    ),
                                  ],
                                ),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(
                                        AppTheme.s8,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.radio_button_off,
                                            color: Colors.green,
                                          ),
                                          Container(
                                            color: Colors.green,
                                            height: 50,
                                            width: 4,
                                          ),
                                          Icon(
                                            Icons.radio_button_checked,
                                            color: Colors.green,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            ride.origin['name'],
                                            style: tS.titleLarge,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            ride.origin['address'],
                                            style: tS.bodySmall,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          SizedBox(height: AppTheme.s32),
                                          Text(
                                            ride.destination['name'],
                                            style: tS.titleLarge,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            ride.destination['address'],
                                            style: tS.bodySmall,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: AppTheme.s8),
                                Align(
                                  alignment: Alignment.center,
                                  child: Text(
                                    DateFormat(
                                      'EEEE, dd/mm/yyyy HH:mm',
                                    ).format(ride.dateTime),
                                    style: tS.bodyMedium,
                                  ),
                                ),

                                Divider(thickness: 2),

                                Row(
                                  children: [
                                    for (
                                      int i = 0;
                                      i < ride.availableSeats;
                                      i++
                                    )
                                      i < ride.occupiedSeats
                                          ? Padding(
                                              padding: EdgeInsetsGeometry.only(
                                                right: AppTheme.s4,
                                              ),
                                              child: FutureBuilder(
                                                future: getProfilePicUrl(
                                                  ride.joinedUser[i],
                                                ),
                                                builder: (context, snapshot) =>
                                                    CircleAvatar(
                                                      backgroundImage:
                                                          snapshot.hasData &&
                                                              snapshot
                                                                  .data!
                                                                  .isNotEmpty
                                                          ? NetworkImage(
                                                              snapshot.data!,
                                                            )
                                                          : null,
                                                    ),
                                              ),
                                            )
                                          : Padding(
                                              padding: EdgeInsetsGeometry.only(
                                                right: AppTheme.s4,
                                                top: AppTheme.s4,
                                              ),
                                              child: CircleAvatar(
                                                child: Icon(Icons.person_2),
                                              ),
                                            ),

                                    Spacer(),

                                    SizedBox(
                                      width: 110,
                                      child: ElevatedButton(
                                        onPressed: () => Navigator.push(
                                          context,
                                          SlideFadeRoute(
                                            page: RideInfoPage(ride: ride),
                                          ),
                                        ),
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
          );
        },
      ),
    );
  }
}
