import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final driverController = TextEditingController();
  final busController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    String? driver = prefs.getString('driverId');
    String? bus = prefs.getString('busNumber');
    if (driver != null && bus != null) {
      driverController.text = driver;
      busController.text = bus;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardScreen(driverId: driver, busNumber: bus)));
      });
    }
  }

  _signIn() async {
    final driver = driverController.text.trim();
    final bus = busController.text.trim();
    if (driver.isEmpty || bus.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('please_fill'.tr())));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('driverId', driver);
    await prefs.setString('busNumber', bus);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardScreen(driverId: driver, busNumber: bus)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Card(
          margin: EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('driver_login'.tr(), style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  SizedBox(height: 18),
                  Align(alignment: Alignment.centerLeft, child: Text('driver_id'.tr())),
                  SizedBox(height: 8),
                  TextField(controller: driverController, decoration: InputDecoration(hintText: 'enter_driver_id'.tr())),
                  SizedBox(height: 12),
                  Align(alignment: Alignment.centerLeft, child: Text('bus_number'.tr())),
                  SizedBox(height: 8),
                  TextField(controller: busController, decoration: InputDecoration(hintText: 'enter_bus_number'.tr())),
                  SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(onPressed: _signIn, child: Padding(padding: EdgeInsets.symmetric(vertical:14), child: Text('sign_in'.tr()))),
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('language'.tr()+': '),
                      DropdownButton<Locale>(
                        value: context.locale,
                        items: [
                          DropdownMenuItem(child: Text('English'), value: Locale('en')),
                          DropdownMenuItem(child: Text('हिन्दी'), value: Locale('hi')),
                          DropdownMenuItem(child: Text('ਪੰਜਾਬੀ'), value: Locale('pa')),
                        ],
                        onChanged: (v) {
                          if (v != null) context.setLocale(v);
                        },
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
