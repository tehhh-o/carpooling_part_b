import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:carpool_rider_training/modules/ride.dart';
import 'package:carpool_rider_training/themes/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class RideInfoPage extends StatefulWidget {
  final Ride ride;
  const RideInfoPage({super.key, required this.ride});

  @override
  State<RideInfoPage> createState() => _RideInfoPageState();
}

class _RideInfoPageState extends State<RideInfoPage> {
  bool isLoading = false;

  Future<void> joinRide() async {
    bool isFull = widget.ride.occupiedSeats + 1 == widget.ride.availableSeats
        ? true
        : false;
    await FirebaseFirestore.instance
        .collection('rides')
        .doc(widget.ride.rideId)
        .update({
          'joinedUsers': FieldValue.arrayUnion([
            FirebaseAuth.instance.currentUser!.uid,
          ]),
          if (isFull) 'status': true,
          'occupiedSeats': FieldValue.increment(1),
        });
  }

  Future<void> leaveRide() async {
    await FirebaseFirestore.instance
        .collection('rides')
        .doc(widget.ride.rideId)
        .update({
          'joinedUsers': FieldValue.arrayRemove([
            FirebaseAuth.instance.currentUser!.uid,
          ]),
          'status': false,
          'occupiedSeats': FieldValue.increment(-1),
        });
  }

  bool isUserJoined() {
    for (String userId in widget.ride.joinedUser) {
      if (userId == FirebaseAuth.instance.currentUser!.uid) {
        return true;
      }
    }
    return false;
  }

  void addToCalendar(Ride ride) {
    Add2Calendar.addEvent2Cal(
      Event(
        title: 'Carpool: ${ride.origin['name']} → ${ride.destination['name']}',
        description: 'Driver: ${ride.driver.name}',
        startDate: ride.dateTime,
        endDate: ride.dateTime.add(Duration(hours: 1)),
      ),
    );
  }

  double countCarbonFootprintSaved() {
    final emissionFactor = 0.1215;
    final currentRide = widget.ride;
    final distanceMeters = Geolocator.distanceBetween(
      currentRide.origin['latitude'],
      currentRide.origin['longitude'],
      currentRide.destination['latitude'],
      currentRide.destination['longitude'],
    );
    final distanceKm = distanceMeters / 1000;
    final withoutCarpool =
        widget.ride.availableSeats * distanceKm * emissionFactor;
    final withCarpool = distanceKm * emissionFactor;

    return withoutCarpool - withCarpool;
  }

  @override
  Widget build(BuildContext context) {
    final tS = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Ride Info')),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  color: Colors.grey[350],
                  width: double.infinity,
                  height: 200,
                  child: Align(
                    alignment: Alignment.center,
                    child: Image.network(
                      widget.ride.driver.vehicle.carPhotoUrl,
                      height: 200,
                    ),
                  ),
                ),

                SizedBox(height: AppTheme.s12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.ride.driver.vehicle.carModel,
                      style: tS.headlineSmall,
                    ),
                    Text(
                      'Car Plate : ${widget.ride.driver.vehicle.carPlate}',
                      style: tS.titleMedium,
                    ),
                  ],
                ),

                Text('Date And Time to Move', style: tS.titleMedium),
                Text(
                  DateFormat(
                    'EEEE, dd/MM/yyyy HH:mm',
                  ).format(widget.ride.dateTime),
                  style: tS.bodyMedium,
                ),

                SizedBox(height: AppTheme.s24),

                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppTheme.s8),
                      child: Column(
                        children: [
                          Icon(
                            Icons.circle_outlined,
                            color: Colors.lightGreen[400],
                          ),
                          Container(
                            height: 120,
                            width: 4,
                            color: Colors.lightGreen[400],
                          ),
                          Icon(
                            Icons.radio_button_checked,
                            color: Colors.lightGreen[400],
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Origin', style: tS.titleLarge),
                          Text(
                            widget.ride.origin['name'],
                            style: tS.labelLarge,
                          ),
                          Text(
                            widget.ride.origin['address'],
                            style: tS.bodySmall,
                          ),
                          SizedBox(height: AppTheme.s24),
                          Text('Destination', style: tS.titleLarge),
                          Text(
                            widget.ride.destination['name'],
                            style: tS.labelLarge,
                          ),
                          Text(
                            widget.ride.destination['address'],
                            style: tS.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.only(top: AppTheme.s16),
                  child: Text('Special Features', style: tS.titleLarge),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppTheme.s12),
                  child: SizedBox(
                    height: AppTheme.s40,
                    width: double.infinity,
                    child: ListView.builder(
                      itemCount:
                          widget.ride.driver.vehicle.specialFeatures.length,
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        final feature =
                            widget.ride.driver.vehicle.specialFeatures[index];

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.s8,
                          ),
                          child: Chip(
                            label: Text(feature, style: tS.bodyMedium),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                Spacer(flex: 2),
                Align(
                  alignment: AlignmentGeometry.bottomCenter,
                  child: isUserJoined()
                      ? Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  SharePlus.instance.share(
                                    ShareParams(
                                      text:
                                          'I saved ${countCarbonFootprintSaved().toStringAsFixed(3)}kg/CO² carbon footprint by carpooling!\nTake action to climate changes by carpooling.',
                                    ),
                                  );
                                },
                                child: Text('Share Your Ride'),
                              ),
                            ),
                            SizedBox(width: AppTheme.s8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  await leaveRide();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Ride Left Successfully. Back to Home Page',
                                      ),
                                      duration: Duration(
                                        seconds: 1,
                                        milliseconds: 200,
                                      ),
                                    ),
                                  );
                                  Future.delayed(
                                    Duration(seconds: 1, milliseconds: 200),
                                  );
                                  Navigator.pop(context);
                                },
                                child: Text('Leave Ride'),
                              ),
                            ),
                          ],
                        )
                      : ElevatedButton(
                          onPressed: () async {
                            setState(() => isLoading = true);
                            await joinRide();
                            setState(() => isLoading = false);

                            if (context.mounted) {
                              return showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: Text('Ride Joined!'),
                                    content: Text(
                                      'You sucessfully joined the ride.\nAdd to calendar?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            addToCalendar(widget.ride);
                                            Navigator.pop(context);
                                            Navigator.pop(context);
                                          });
                                        },
                                        child: Text('Add to calendar'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            Navigator.pop(context);
                                            Navigator.pop(context);
                                          });
                                        },
                                        child: Text('Back'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            }
                          },
                          child: Text('Join the Ride'),
                        ),
                ),
                Spacer(),
              ],
            ),
          ),

          isLoading
              ? Container(
                  color: Colors.black.withAlpha(10),
                  child: Center(child: CircularProgressIndicator()),
                )
              : SizedBox(),
        ],
      ),
    );
  }
}
