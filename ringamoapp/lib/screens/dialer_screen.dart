import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import '../services/twilio_service.dart';
import '../services/auth_service.dart';
import '../widgets/dialpad.dart';
import '../theme/app_theme.dart';

class DialerScreen extends StatefulWidget {
  const DialerScreen({super.key});

  @override
  State<DialerScreen> createState() => _DialerScreenState();
}

class _DialerScreenState extends State<DialerScreen> {
  String _phoneNumber = '';
  String _status = 'Initializing...';
  // active call state management could also live here or in a view model

  @override
  void initState() {
    super.initState();
    _initTwilio();
  }

  Future<void> _initTwilio() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final success = await TwilioService.registerDevice(user.uid);
      setState(() {
        _status = success ? 'Ready' : 'Registration Failed';
      });
    } else {
      setState(() {
        _status = 'Not Logged In';
      });
    }
  }

  void _onDigitTapped(String digit) {
    setState(() {
      _phoneNumber += digit;
    });
  }

  void _onLongPressZero() {
    setState(() {
      _phoneNumber += '+';
    });
  }

  void _onBackspace() {
    if (_phoneNumber.isNotEmpty) {
      setState(() {
        _phoneNumber = _phoneNumber.substring(0, _phoneNumber.length - 1);
      });
    }
  }

  void _onCallTapped() async {
    if (_phoneNumber.isEmpty) return;
    
    // Request microphone permission before calling
    if (await Permission.microphone.request().isGranted) {
      setState(() {
        _status = 'Calling...';
      });
      
      await TwilioService.makeCall(_phoneNumber);
      
      if (!mounted) return;
      context.push('/active-call?phone=${Uri.encodeComponent(_phoneNumber)}');
    } else {
      setState(() {
        _status = 'Mic permission denied';
      });
    }
  }

  void _onContactsTapped() async {
    // Open contacts picker using flutter_contacts
    if (await FlutterContacts.requestPermission()) {
      // Pick contact logic 
      var contact = await FlutterContacts.openExternalPick();
      if (contact != null && contact.phones.isNotEmpty) {
        final ph = contact.phones.first;
        String pickedPhone = ph.normalizedNumber.isNotEmpty ? ph.normalizedNumber : ph.number;
        setState(() {
          _phoneNumber = pickedPhone;
        });
      }
    }
  }

  void _onLogoutTapped() async {
    await AuthService().logout();
    if (!mounted) return;
    context.go('/auth');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header: Status and Logout
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _onLogoutTapped,
                    icon: Icon(Icons.logout, size: 20, color: isDark ? Colors.white : AppTheme.textLight),
                    label: Text(
                      'Log Out', 
                      style: TextStyle(color: isDark ? Colors.white : AppTheme.textLight)
                    ),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _status,
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),

            // Display Screen Area
            Expanded(
              flex: 2,
              child: Container(
                alignment: Alignment.bottomCenter,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _phoneNumber.isEmpty ? 'Dial Number' : _phoneNumber,
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2.0,
                      color: _phoneNumber.isEmpty
                          ? (isDark ? Colors.white24 : Colors.black26)
                          : (isDark ? Colors.white : AppTheme.textLight),
                    ),
                  ),
                ),
              ),
            ),

             // Dialpad
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Dialpad(
                    onDigitTapped: _onDigitTapped,
                    onLongPressZero: _onLongPressZero,
                  ),
                  const SizedBox(height: 16),
                  // Controls (Contacts, Call, Backspace)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Contacts
                        IconButton(
                          onPressed: _onContactsTapped,
                          icon: const Icon(Icons.contacts_outlined, size: 32),
                          color: AppTheme.primary,
                        ),
                        
                        // Call button
                        GestureDetector(
                          onTap: _phoneNumber.isEmpty ? null : _onCallTapped,
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.primary,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primary.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            ),
                            child: const Icon(
                              Icons.phone,
                              color: AppTheme.textLight,
                              size: 32,
                            ),
                          ),
                        ),

                        // Backspace
                        IconButton(
                          onPressed: _phoneNumber.isEmpty ? null : _onBackspace,
                          icon: const Icon(Icons.backspace_outlined, size: 32),
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
