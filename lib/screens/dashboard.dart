import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/db_service.dart';
import '../models/location_point.dart';

class DashboardScreen extends StatefulWidget {
  final String driverId;
  final String busNumber;
  DashboardScreen({required this.driverId, required this.busNumber});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool isTracking = false;
  String source = 'gps';
  double? latitude;
  double? longitude;
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  Timer? _timer;
  List<LocationPoint> cached = [];
  bool cachedExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadCached();
  }

  _loadCached() async {
    cached = await DbService.getLocations();
    setState(() {});
  }

  void _startJourney() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('enable_gps'.tr())));
      return;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('permission_denied'.tr())));
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('permission_denied_forever'.tr())));
      return;
    }

    setState(() { isTracking = true; });
    _timer = Timer.periodic(Duration(seconds: 10), (_) => _captureLocation());
  }

  void _stopJourney() {
    setState(() { isTracking = false; });
    _timer?.cancel();
  }

  void _captureLocation() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      latitude = pos.latitude;
      longitude = pos.longitude;
      final point = LocationPoint(latitude: latitude!, longitude: longitude!, timestamp: DateTime.now().millisecondsSinceEpoch);
      await DbService.insertLocation(point); // cache offline
      cached.insert(0, point);
      _markers.add(Marker(markerId: MarkerId(point.timestamp.toString()), position: LatLng(point.latitude, point.longitude)));
      setState(() {});
    } catch (e) {
      print(e);
    }
  }

  _openMap() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => MapViewScreen(markers: _markers)));
  }

  _openRoutes() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => RouteEditorScreen()));
  }

  _openShifts() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ScheduledShiftsScreen()));
  }

  _openAnalytics() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => AnalyticsScreen(cached: cached)));
  }

  _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('driverId');
    await prefs.remove('busNumber');
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SizedBox()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('driver_portal'.tr()),
        actions: [
          Row(children: [
            Icon(Icons.circle, color: isTracking?Colors.green:Colors.red, size:14),
            SizedBox(width:8),
            Text(isTracking? 'location_active'.tr() : 'location_inactive'.tr()),
            SizedBox(width:12),
            TextButton(onPressed: _logout, child: Text('sign_out'.tr()))
          ],)
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.all(12),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
              // Location tracking section
              Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('location_tracking'.tr(), style: TextStyle(fontSize:18, fontWeight: FontWeight.bold)),
                      SizedBox(height:8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // GPS/Cell toggle row
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              ToggleButtons(
                                children: [
                                  Padding(padding: EdgeInsets.all(8), child: Text('GPS')),
                                  Padding(padding: EdgeInsets.all(8), child: Text('Cell')),
                                ],
                                isSelected: [source == 'gps', source != 'gps'],
                                onPressed: (i) { setState(() => source = i == 0 ? 'gps' : 'cell'); },
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          // Start Journey button directly below the toggle
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: isTracking ? null : _startJourney,
                              child: Text('start_journey'.tr()),
                            ),
                          ),
                          SizedBox(height: 8),
                          // Other actions
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton(onPressed: isTracking ? _stopJourney : null, child: Text('stop_journey'.tr())),
                              ElevatedButton(onPressed: _openMap, child: Text('map_view'.tr())),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height:12),
                      Row(children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('latitude'.tr()),
                            SizedBox(height:6),
                            Text(
                              latitude?.toStringAsFixed(6) ?? 'n_a'.tr(),
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        SizedBox(width:20),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('longitude'.tr()),
                            SizedBox(height:6),
                            Text(
                              longitude?.toStringAsFixed(6) ?? 'n_a'.tr(),
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ]),
                    ],
                  ),
                ),
              ),

              SizedBox(height:12),

              // Bus information section
              Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('bus_information'.tr(), style: TextStyle(fontSize:18, fontWeight: FontWeight.bold)),
                      SizedBox(height:8),
                      Text('${'bus_number'.tr()}'),
                      SizedBox(height:6),
                      Text(widget.busNumber, style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height:12),
                      Text('${'route'.tr()}'),
                      SizedBox(height:6),
                      Text('Amritsar → Ludhiana'),
                      SizedBox(height:12),
                      Text('${'driver'.tr()}'),
                      SizedBox(height:6),
                      Text(widget.driverId),
                    ],
                  ),
                ),
              ),

              SizedBox(height:12),

              // Cached points (expandable)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(4),
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      initiallyExpanded: cachedExpanded,
                      onExpansionChanged: (v) => setState(() => cachedExpanded = v),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('cached_points'.tr(), style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(cached.length.toString()),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: cached.length,
                            itemBuilder: (_, i) {
                              final p = cached[i];
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.symmetric(horizontal: 8),
                                leading: Icon(Icons.place_outlined, size: 18),
                                title: Text('${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)}'),
                                subtitle: Text(DateTime.fromMillisecondsSinceEpoch(p.timestamp).toString()),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height:12),

              // Quick actions section
              Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('quick_actions'.tr(), style: TextStyle(fontSize:16, fontWeight: FontWeight.bold)),
                      SizedBox(height:8),
                      ElevatedButton.icon(
                        onPressed: () => _showEmergency(),
                        icon: Icon(Icons.report_problem),
                        label: Text('emergency'.tr()),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, minimumSize: Size.fromHeight(44)),
                      ),
                      SizedBox(height:8),
                      OutlinedButton.icon(
                        onPressed: (){},
                        icon: Icon(Icons.report),
                        label: Text('report_issue'.tr()),
                        style: OutlinedButton.styleFrom(minimumSize: Size.fromHeight(44)),
                      ),
                      SizedBox(height:8),
                      OutlinedButton.icon(onPressed: _openRoutes, icon: Icon(Icons.edit), label: Text('edit_routes'.tr())),
                      SizedBox(height:8),
                      OutlinedButton.icon(onPressed: _openShifts, icon: Icon(Icons.schedule), label: Text('scheduled_shifts'.tr())),
                      SizedBox(height:8),
                      OutlinedButton.icon(onPressed: _openAnalytics, icon: Icon(Icons.analytics), label: Text('analytics'.tr())),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 0)),
      ],
    ),
  ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: isTracking ? null : _startJourney,
                icon: Icon(Icons.play_arrow),
                label: Text('start_journey'.tr()),
              ),
              OutlinedButton.icon(
                onPressed: isTracking ? _stopJourney : null,
                icon: Icon(Icons.stop),
                label: Text('stop_journey'.tr()),
              ),
              ElevatedButton.icon(
                onPressed: _openMap,
                icon: Icon(Icons.map),
                label: Text('map_view'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEmergency() {
    showDialog(context: context, builder: (_) {
      return AlertDialog(
        title: Text('confirm_emergency'.tr()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('cancel'.tr())),
          ElevatedButton(onPressed: () async {
            Navigator.pop(context);
            // Save emergency locally - TODO: send to backend
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('emergency_sent'.tr())));
          }, child: Text('confirm'.tr()))
        ],
      );
    });
  }
}

class MapViewScreen extends StatelessWidget {
  final Set<Marker> markers;
  MapViewScreen({required this.markers});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('map_view'.tr())),
      body: GoogleMap(initialCameraPosition: CameraPosition(target: LatLng(28.7041,77.1025), zoom: 6), markers: markers),
    );
  }
}

class RouteEditorScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('edit_routes'.tr())),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(children: [
          Text('route_editor_instructions'.tr()),
          SizedBox(height:12),
          // Simple placeholder - in real app provide drag/drop or map-based editing
          Expanded(child: Center(child: Text('route_editor_placeholder'.tr())))
        ]),
      ),
    );
  }
}

class ScheduledShiftsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text('scheduled_shifts'.tr())), body: Center(child: Text('shifts_placeholder'.tr())));
  }
}

class AnalyticsScreen extends StatelessWidget {
  final List<LocationPoint> cached;
  AnalyticsScreen({required this.cached});
  @override
  Widget build(BuildContext context) {
    final total = cached.length;
    return Scaffold(
      appBar: AppBar(title: Text('analytics'.tr())),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('analytics_summary'.tr(), style: TextStyle(fontSize:18, fontWeight: FontWeight.bold)),
          SizedBox(height:8),
          Text('${'total_points'.tr()}: $total'),
          SizedBox(height:12),
          Expanded(child: Center(child: Text('analytics_placeholder'.tr())))
        ]),
      ),
    );
  }
}
