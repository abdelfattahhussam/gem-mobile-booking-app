import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'features/booking/presentation/booking_checkout_page.dart';
import 'features/booking/services/booking_api_service.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  String? googleInitError;
  try {
    await GoogleSignIn.instance.initialize();
  } catch (error) {
    googleInitError = error.toString();
  }
  runApp(MyApp(googleInitError: googleInitError));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.googleInitError});
  final String? googleInitError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GEM Setup Test',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          final navigator = Navigator.of(context);

          return SplashScreen(
            onFinished: () {
              navigator.pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => OnboardingScreen(
                    onFinished: () {
                      navigator.pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => GoogleSignInTestPage(
                            googleInitError: googleInitError,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class GoogleSignInTestPage extends StatefulWidget {
  const GoogleSignInTestPage({super.key, this.googleInitError});
  final String? googleInitError;

  @override
  State<GoogleSignInTestPage> createState() => _GoogleSignInTestPageState();
}

class _GoogleSignInTestPageState extends State<GoogleSignInTestPage> {
  static const int _testReminderId = 2001;
  bool _isLoading = false;
  bool _notificationsInitialized = false;
  bool _timezoneInitialized = false;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  static const String _workerAuthUrl = 'http://127.0.0.1:8787/api/auth/verify';
  static const String _workerProfileUrl =
      'http://127.0.0.1:8787/api/firestore/my-profile';
  static const String _workerEnsureProfileUrl =
      'http://127.0.0.1:8787/api/firestore/my-profile/ensure';
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = widget.googleInitError == null
        ? 'Firebase initialized. Ready to test Google Sign-In.'
        : 'Google initialization failed: ${widget.googleInitError}';
  }

  Future<void> _initializeNotificationsIfNeeded() async {
    if (_notificationsInitialized) return;
    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _notificationsInitialized = true;
  }

  Future<bool> _ensureNotificationPermission() async {
    final androidNotifications = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidNotifications == null) {
      throw StateError('Android notification plugin is unavailable.');
    }
    final alreadyGranted =
        await androidNotifications.areNotificationsEnabled() ?? false;
    if (alreadyGranted) return true;
    return await androidNotifications.requestNotificationsPermission() ?? false;
  }

  Future<void> _initializeTimezoneIfNeeded() async {
    if (_timezoneInitialized) return;
    tzdata.initializeTimeZones();
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
    _timezoneInitialized = true;
  }

  Future<void> _testGoogleSignIn() async {
    setState(() {
      _isLoading = true;
      _status = 'Waiting for Google account selection...';
    });
    try {
      final googleUser = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw StateError(
          'Google did not return an ID token. Check OAuth setup.',
        );
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      if (!mounted) return;
      setState(() {
        _status =
            'SUCCESS: Firebase Authentication completed.\n'
            'Email: ${userCredential.user?.email ?? "Unavailable"}';
      });
    } on GoogleSignInException catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'Google Sign-In error: $error';
      });
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Firebase Authentication error: ${error.code}\n'
            '${error.message ?? ""}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'Test failed: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<String> _getFirebaseIdToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('No signed-in Firebase user. Sign in first.');
    }
    final token = await user.getIdToken(true);
    if (token == null || token.isEmpty) {
      throw StateError('Firebase did not return an ID token.');
    }
    return token;
  }

  Future<void> _testWorkerFirebaseAuth() async {
    setState(() {
      _isLoading = true;
      _status = 'Preparing Firebase ID token for Worker verification...';
    });
    try {
      final token = await _getFirebaseIdToken();
      final response = await _dio.get<dynamic>(
        _workerAuthUrl,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          responseType: ResponseType.json,
          validateStatus: (status) => status != null && status < 600,
        ),
      );
      if (!mounted) return;
      final data = response.data;
      if (response.statusCode == 200 &&
          data is Map &&
          data['authenticated'] == true) {
        setState(() {
          _status =
              'SUCCESS: Firebase ID token verified by Worker.\n'
              'The local Worker accepted the Firebase identity.';
        });
      } else if (response.statusCode == 401) {
        setState(() {
          _status =
              'Worker rejected the Firebase ID token (HTTP 401).\n'
              'Check the Worker verification configuration.';
        });
      } else {
        setState(() {
          _status =
              'Unexpected Worker response.\n'
              'HTTP status: ${response.statusCode ?? "Unknown"}';
        });
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Could not obtain Firebase ID token.\n'
            'Error code: ${error.code}';
      });
    } on DioException catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Worker connection failed.\n'
            'Error type: ${error.type}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Worker verification test failed.\n'
            'Error type: ${error.runtimeType}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _testWorkerFirestoreRead() async {
    setState(() {
      _isLoading = true;
      _status = 'Testing authenticated Firestore read through Worker...';
    });
    try {
      final token = await _getFirebaseIdToken();
      final response = await _dio.get<dynamic>(
        _workerProfileUrl,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          responseType: ResponseType.json,
          validateStatus: (status) => status != null && status < 600,
        ),
      );
      if (!mounted) return;
      final data = response.data;
      if (response.statusCode == 200 &&
          data is Map &&
          data['success'] == true) {
        final documentExists = data['documentExists'] == true;
        setState(() {
          _status = documentExists
              ? 'SUCCESS: Worker read your own Firestore profile.\n'
                    'Firestore accepted the authenticated request.'
              : 'SUCCESS: Firestore request completed.\n'
                    'The user profile document does not exist yet.';
        });
      } else if (response.statusCode == 401) {
        setState(() {
          _status =
              'Authentication failed (HTTP 401).\n'
              'The Worker could not authenticate this request.';
        });
      } else if (response.statusCode == 403) {
        setState(() {
          _status =
              'Firestore permission denied (HTTP 403).\n'
              'Check the current Firestore Security Rules.';
        });
      } else if (response.statusCode == 502) {
        setState(() {
          _status =
              'Worker could not complete the Firestore request.\n'
              'HTTP 502. Check the Worker terminal for details.';
        });
      } else {
        setState(() {
          _status =
              'Unexpected Firestore test response.\n'
              'HTTP status: ${response.statusCode ?? "Unknown"}';
        });
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Could not obtain Firebase ID token.\n'
            'Error code: ${error.code}';
      });
    } on DioException catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Could not connect to the Worker.\n'
            'Error type: ${error.type}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Firestore Worker test failed.\n'
            'Error type: ${error.runtimeType}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _testWorkerCreateProfile() async {
    setState(() {
      _isLoading = true;
      _status = 'Creating your Firestore profile through the Worker...';
    });
    try {
      final token = await _getFirebaseIdToken();
      final response = await _dio.post<dynamic>(
        _workerEnsureProfileUrl,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          responseType: ResponseType.json,
          validateStatus: (status) => status != null && status < 600,
        ),
      );
      if (!mounted) return;
      final data = response.data;
      if (response.statusCode == 200 &&
          data is Map &&
          data['success'] == true) {
        final created = data['created'] == true;
        setState(() {
          _status = created
              ? 'SUCCESS: User profile created through Worker.\n'
                    'Firestore rules accepted the authenticated request.'
              : 'SUCCESS: User profile already exists.\n'
                    'No changes were made.';
        });
      } else if (response.statusCode == 401) {
        setState(() {
          _status =
              'Authentication failed (HTTP 401).\n'
              'The Worker could not authenticate this request.';
        });
      } else if (response.statusCode == 403) {
        setState(() {
          _status =
              'Firestore denied profile creation (HTTP 403).\n'
              'Check the create rule for users/{uid}.';
        });
      } else if (response.statusCode == 502) {
        setState(() {
          _status =
              'Worker could not complete profile creation.\n'
              'HTTP 502. Check the Worker terminal for details.';
        });
      } else {
        setState(() {
          _status =
              'Unexpected profile creation response.\n'
              'HTTP status: ${response.statusCode ?? "Unknown"}';
        });
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Could not obtain Firebase ID token.\n'
            'Error code: ${error.code}';
      });
    } on DioException catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Could not connect to the Worker.\n'
            'Error type: ${error.type}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Profile creation test failed.\n'
            'Error type: ${error.runtimeType}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _testFirestoreRead() async {
    setState(() {
      _isLoading = true;
      _status = 'Testing direct Firestore connection...';
    });
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('ticketTypes')
          .limit(1)
          .get();
      if (!mounted) return;
      setState(() {
        _status =
            'SUCCESS: Direct Firestore read completed.\n'
            'Documents returned: ${snapshot.docs.length}';
      });
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Firestore error: ${error.code}\n'
            '${error.message ?? ""}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'Test failed: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _testLocalNotification() async {
    setState(() {
      _isLoading = true;
      _status = 'Preparing local notification test...';
    });
    try {
      await _initializeNotificationsIfNeeded();
      final permissionGranted = await _ensureNotificationPermission();
      if (!permissionGranted) {
        if (!mounted) return;
        setState(() {
          _status =
              'Notification permission was not granted.\n'
              'Enable notifications in Android Settings.';
        });
        return;
      }
      await _localNotifications.show(
        id: 1001,
        title: 'GEM Setup Test',
        body: 'Local notifications are working.',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'gem_setup_test_channel',
            'GEM Setup Test',
            channelDescription: 'Temporary channel for setup verification.',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
      if (!mounted) return;
      setState(() {
        _status =
            'SUCCESS: Notification request completed.\n'
            'Check the Android notification panel.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'Local notification error: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _scheduleTestReminder() async {
    setState(() {
      _isLoading = true;
      _status = 'Preparing a test reminder for about one minute from now...';
    });
    try {
      await _initializeNotificationsIfNeeded();
      final permissionGranted = await _ensureNotificationPermission();
      if (!permissionGranted) {
        if (!mounted) return;
        setState(() {
          _status = 'Notification permission is required for this test.';
        });
        return;
      }
      await _initializeTimezoneIfNeeded();
      final scheduledDate = tz.TZDateTime.now(
        tz.local,
      ).add(const Duration(minutes: 1));
      await _localNotifications.zonedSchedule(
        id: _testReminderId,
        title: 'GEM Scheduled Reminder Test',
        body: 'This is a scheduled GEM reminder.',
        scheduledDate: scheduledDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'gem_schedule_test_channel',
            'GEM Scheduled Test',
            channelDescription: 'Temporary channel for schedule testing.',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'gem-schedule-test',
      );
      final pending = await _localNotifications.pendingNotificationRequests();
      final isPending = pending.any(
        (notification) => notification.id == _testReminderId,
      );
      if (!mounted) return;
      setState(() {
        _status = isPending
            ? 'SUCCESS: Test reminder scheduled.\n'
                  'It should appear in about one minute.\n'
                  'Pending test reminder confirmed.'
            : 'Schedule request completed, but the test reminder '
                  'was not found in the pending list.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Could not schedule test reminder.\n'
            'Error type: ${error.runtimeType}\n$error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateTestReminder() async {
    setState(() {
      _isLoading = true;
      _status = 'Checking for a pending test reminder...';
    });
    try {
      await _initializeNotificationsIfNeeded();
      final pendingBefore = await _localNotifications
          .pendingNotificationRequests();
      final exists = pendingBefore.any(
        (notification) => notification.id == _testReminderId,
      );
      if (!exists) {
        if (!mounted) return;
        setState(() {
          _status =
              'No pending test reminder found.\n'
              'Schedule a reminder first, then update it.';
        });
        return;
      }
      final permissionGranted = await _ensureNotificationPermission();
      if (!permissionGranted) {
        if (!mounted) return;
        setState(() {
          _status = 'Notification permission is currently disabled.';
        });
        return;
      }
      await _initializeTimezoneIfNeeded();
      final newScheduledDate = tz.TZDateTime.now(
        tz.local,
      ).add(const Duration(minutes: 2));
      // Scheduling again with the same ID replaces the pending request.
      await _localNotifications.zonedSchedule(
        id: _testReminderId,
        title: 'GEM Updated Reminder Test',
        body: 'The test reminder was updated successfully.',
        scheduledDate: newScheduledDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'gem_schedule_test_channel',
            'GEM Scheduled Test',
            channelDescription: 'Temporary channel for schedule testing.',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'gem-schedule-test-updated',
      );
      final pendingAfter = await _localNotifications
          .pendingNotificationRequests();
      final isPending = pendingAfter.any(
        (notification) => notification.id == _testReminderId,
      );
      if (!mounted) return;
      setState(() {
        _status = isPending
            ? 'SUCCESS: Test reminder updated.\n'
                  'New schedule: about two minutes from now.'
            : 'Update request completed, but no pending reminder was found.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Could not update test reminder.\n'
            'Error type: ${error.runtimeType}\n$error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _cancelTestReminder() async {
    setState(() {
      _isLoading = true;
      _status = 'Cancelling the test reminder...';
    });
    try {
      await _initializeNotificationsIfNeeded();
      final pendingBefore = await _localNotifications
          .pendingNotificationRequests();
      final existedBefore = pendingBefore.any(
        (notification) => notification.id == _testReminderId,
      );
      await _localNotifications.cancel(id: _testReminderId);
      final pendingAfter = await _localNotifications
          .pendingNotificationRequests();
      final stillPending = pendingAfter.any(
        (notification) => notification.id == _testReminderId,
      );
      if (!mounted) return;
      setState(() {
        _status = !stillPending && existedBefore
            ? 'SUCCESS: Pending test reminder cancelled.'
            : !stillPending
            ? 'No pending test reminder remains.\n'
                  'It may already have been cancelled or delivered.'
            : 'The test reminder is still pending after cancellation.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status =
            'Could not cancel test reminder.\n'
            'Error type: ${error.runtimeType}\n$error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _testCameraScanner() async {
    setState(() {
      _isLoading = true;
      _status = 'Opening camera for QR test...';
    });
    try {
      bool resultReturned = false;
      final scannedValue = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Camera / QR Test'),
            content: SizedBox(
              width: 320,
              height: 360,
              child: MobileScanner(
                onDetect: (capture) {
                  if (resultReturned) return;
                  String? value;
                  for (final barcode in capture.barcodes) {
                    final rawValue = barcode.rawValue;
                    if (rawValue != null && rawValue.isNotEmpty) {
                      value = rawValue;
                      break;
                    }
                  }
                  if (value == null) return;
                  resultReturned = true;
                  Navigator.of(dialogContext).pop<String>(value);
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop<String>();
                },
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
      if (!mounted) return;
      setState(() {
        _status = scannedValue == null
            ? 'Camera test closed. No QR was scanned.'
            : 'SUCCESS: QR detected.\n$scannedValue';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'Camera test error: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _testGps() async {
    setState(() {
      _isLoading = true;
      _status = 'Checking location service and permission...';
    });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() {
          _status =
              'GPS is disabled.\n'
              'Enable Location in Android settings and try again.';
        });
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _status =
              'Location permission was denied.\n'
              'Allow location access in Android Settings and retry.';
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _status = 'Getting current location...';
      });
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (!mounted) return;
      setState(() {
        _status =
            'SUCCESS: Location received.\n'
            'Latitude: ${position.latitude}\n'
            'Longitude: ${position.longitude}\n'
            'Accuracy: ${position.accuracy.toStringAsFixed(1)} m';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'GPS test error: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _openBookingCheckout(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingCheckoutPage(
          apiService: BookingApiService(
            dio: _dio,
            baseUrl: 'http://127.0.0.1:8787',
            tokenProvider: () async {
              try {
                return await _getFirebaseIdToken();
              } catch (_) {
                return null;
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: const Text('GEM Setup Test')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_user_outlined, size: 56),
              const SizedBox(height: 20),
              const Text(
                'GEM Firebase Setup Test',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(l10n.welcomeMessage, textAlign: TextAlign.center),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                onPressed: () => _openBookingCheckout(context),
                icon: const Icon(Icons.confirmation_num),
                label: const Text(
                  'Book Tickets & Paymob Checkout',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading || widget.googleInitError != null
                    ? null
                    : _testGoogleSignIn,
                child: Text(
                  _isLoading ? 'Please wait...' : 'Test Google Sign-In',
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _testWorkerFirebaseAuth,
                child: const Text('Test Worker Firebase Auth'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _testWorkerFirestoreRead,
                child: const Text('Test Worker Firestore Read'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _testWorkerCreateProfile,
                child: const Text('Test Worker Create My Profile'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _testFirestoreRead,
                child: const Text('Test Direct Firestore Read'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _testLocalNotification,
                child: const Text('Test Local Notification'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _scheduleTestReminder,
                child: const Text('Schedule Test Reminder (1 minute)'),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _isLoading ? null : _updateTestReminder,
                child: const Text('Update Test Reminder (2 minutes)'),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _isLoading ? null : _cancelTestReminder,
                child: const Text('Cancel Test Reminder'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _testCameraScanner,
                child: const Text('Test Camera / QR'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _testGps,
                child: const Text('Test GPS'),
              ),
              const SizedBox(height: 20),
              SelectableText(_status, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
