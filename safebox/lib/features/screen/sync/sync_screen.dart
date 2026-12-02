// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:safebox/app/theme/app_colors.dart';
// import 'package:safebox/presentation/theme/design_tokens.dart';
// import 'package:safebox/shared/custom_controls/blockable_scaffold.dart';
// import 'package:safebox/shared/custom_controls/sync/device_card.dart';
// import 'package:safebox/shared/custom_controls/disabled_widget.dart';
// import 'package:safebox/shared/custom_controls/empty_list_info.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/domain/entities/device.dart';
// import 'package:safebox/domain/entities/sync_result_type.dart';
// import 'package:safebox/features/screen/sync/favorite_devices_screen.dart';
// import 'package:safebox/features/screen/sync/qr_code_view.dart';
// import 'package:safebox/core/utils/snackbar_provider.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/data/sync/pairing/device_persistence.dart';
// import 'package:safebox/data/sync/transport/discoverer.dart';
// import 'package:safebox/data/sync/engine/synchronizer.dart';

// class SyncScreen extends StatefulWidget {
//   final Synchronizer synchronizer;
//   const SyncScreen({super.key, required this.synchronizer});

//   @override
//   State<SyncScreen> createState() => _SyncScreenState();
// }

// class _SyncScreenState extends State<SyncScreen> with TickerProviderStateMixin {
//   late AnimationController _circleController;
//   final _discoverer = Discoverer();
//   bool _isDiscover = false;
//   bool _isSyncStarted = false;
//   List<Device> _devices = [];
//   static const _defaultCountdown = 10;
//   int _countdownSeconds = _defaultCountdown;
//   Timer? _countdownTimer;
//   StreamSubscription<Device>? _discoverSub;
//   Set<String> _favorites = {};
//   bool _isDiscoverHasBeenInvoked = false;

//   @override
//   void initState() {
//     super.initState();
//     _circleController = AnimationController(
//       duration: const Duration(seconds: _defaultCountdown),
//       vsync: this,
//     );
//     _loadFavorites();
//   }

//   Future<void> _loadFavorites() async {
//     final favorites = await DevicePersistence.getFavorites();
//     setState(() => _favorites = favorites.map((x) => x.id).toSet());
//   }

//   Future<void> _stopDiscover() async {
//     await _discoverSub?.cancel();
//     _discoverSub = null;

//     _discoverer.cancelDiscover();

//     _countdownTimer?.cancel();
//     _countdownTimer = null;

//     if (_circleController.isAnimating) {
//       _circleController.stop();
//     }

//     if (mounted) {
//       setState(() {
//         _isDiscover = false;
//         _isDiscoverHasBeenInvoked = true;
//       });
//     }
//   }

//   Future<void> _startDiscover(AppLocalizations strings) async {
//     setState(() {
//       _isDiscover = true;
//       _devices = [];
//       _countdownSeconds = _defaultCountdown;
//     });

//     _circleController.value = 1.0;
//     _circleController.animateTo(
//       0.0,
//       duration: Duration(seconds: _defaultCountdown),
//       curve: Curves.linear,
//     );

//     _countdownTimer?.cancel();
//     _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (mounted) {
//         setState(() {
//           if (_countdownSeconds > 0) {
//             _countdownSeconds--;
//           } else {
//             _stopDiscover();
//           }
//         });
//       }
//     });

//     _discoverSub = _discoverer.streamDevices().listen(
//       (newDevice) {
//         if (mounted) {
//           setState(() {
//             if (!_devices.contains(newDevice)) {
//               _devices.add(newDevice);
//             }
//           });
//         }
//       },
//       onError: (e) {
//         if (mounted) {
//           SnackBarProvider.showError(context, e);
//           _stopDiscover();
//         }
//       },
//       onDone: () => _stopDiscover(),
//     );
//   }

//   @override
//   void dispose() {
//     _stopDiscover();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final strings = AppLocalizations.of(context);

//     return BlockableScaffold(
//       blocked: _isSyncStarted,
//       title: strings.discoverDevices,
//       actions: [
//         IconButton(
//           icon: Icon(Icons.favorite, color: Colors.pink.shade400),
//           onPressed: () async {
//             await Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => FavoriteDevicesScreen(
//                   discoverer: _discoverer,
//                   onSelect: (device) =>
//                       _initiateSyncWithDevice(device, strings),
//                 ),
//               ),
//             );
//             await _loadFavorites();
//           },
//         ),
//         IconButton(
//           icon: const Icon(Icons.qr_code),
//           onPressed: () async {
//             final device = await Navigator.push<Device>(
//               context,
//               MaterialPageRoute(builder: (context) => const QrCodeView()),
//             );
//             if (device != null && device.lastIp.isNotEmpty) {
//               await _initiateSyncWithDevice(device, strings);
//               await DevicePersistence.saveFavorite(device);
//             }
//           },
//         ),
//       ],
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsetsGeometry.all(0.0),
//           child: DisabledWidget(
//             justDisable: true,
//             useBottomPadding: false,
//             isActive: !_isSyncStarted,
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 IconButton(
//                   onPressed: _isDiscover
//                       ? _stopDiscover
//                       : () => _startDiscover(strings),
//                   icon: Container(
//                     width: 256.0,
//                     height: 256.0,
//                     padding: const EdgeInsets.all(AppSpacing.sm),
//                     child: _isDiscover
//                         ? Stack(
//                             alignment: Alignment.center,
//                             children: [
//                               AnimatedBuilder(
//                                 animation: _circleController,
//                                 builder: (context, _) => Transform.scale(
//                                   scale: 6.0,
//                                   child: CircularProgressIndicator(
//                                     strokeWidth: 1.0,
//                                     value: _isDiscover
//                                         ? _circleController.value
//                                         : 0.0,
//                                   ),
//                                 ),
//                               ),
//                               Positioned(
//                                 bottom: AppSpacing.xxl,
//                                 child: const Icon(
//                                   Icons.pause,
//                                   size: AppIconSize.xl,
//                                 ),
//                               ),
//                               if (_isDiscover)
//                                 Positioned.fill(
//                                   child: Center(
//                                     child: AnimatedSwitcher(
//                                       duration: const Duration(
//                                         milliseconds: 300,
//                                       ),
//                                       transitionBuilder: (child, animation) {
//                                         return FadeTransition(
//                                           opacity: animation,
//                                           child: ScaleTransition(
//                                             scale: animation,
//                                             child: child,
//                                           ),
//                                         );
//                                       },
//                                       child: Text(
//                                         key: ValueKey(_countdownSeconds),
//                                         _countdownSeconds.toString(),
//                                         style: AppTextStyles.heading1.copyWith(
//                                           fontSize: 48.0,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                             ],
//                           )
//                         : CircleAvatar(
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const Padding(
//                                   padding: EdgeInsetsGeometry.only(top: 10.0),
//                                   child: Icon(
//                                     Icons.play_arrow,
//                                     size: AppIconSize.xl * 3,
//                                   ),
//                                 ),
//                                 Text(
//                                   strings.discover,
//                                   style: AppTextStyles.caption,
//                                 ),
//                               ],
//                             ),
//                           ),
//                   ),
//                 ),
//                 const SizedBox(height: AppSpacing.sm),

//                 if (_devices.isEmpty && _isDiscoverHasBeenInvoked) ...[
//                   EmptyListInfo(
//                     title: strings.emptyList,
//                     description: strings.emptyListDevicesTip,
//                     icon: Icons.sensors_off,
//                   ),
//                 ] else if (_devices.isNotEmpty) ...[
//                   Text(strings.discoveredCountMessage(_devices.length)),
//                   const SizedBox(height: 16.0),
//                   ListView.builder(
//                     shrinkWrap: true,
//                     itemCount: _devices.length,
//                     itemBuilder: (context, index) {
//                       final device = _devices[index];
//                       final isFavorite = _favorites.contains(device.id);
//                       return Card(
//                         margin: const EdgeInsets.symmetric(
//                           vertical: AppSpacing.xs,
//                           horizontal: AppSpacing.sm,
//                         ),
//                         child: ListTile(
//                           leading: IconButton(
//                             icon: Icon(
//                               isFavorite
//                                   ? Icons.favorite
//                                   : Icons.favorite_border,
//                               color: isFavorite
//                                   ? Colors.pink.shade400
//                                   : Colors.grey,
//                             ),
//                             onPressed: () async {
//                               if (isFavorite) {
//                                 await DevicePersistence.removeFavorite(device);
//                               } else {
//                                 await DevicePersistence.saveFavorite(device);
//                               }
//                               _loadFavorites();
//                             },
//                           ),
//                           title: Row(
//                             spacing: AppSpacing.lg,
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(AppSpacing.sm),
//                                 decoration: BoxDecoration(
//                                   color: Colors.blue.withAlpha(25),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: Icon(
//                                   DeviceCard.getIconOfType(device.type),
//                                   color: Colors.blue,
//                                   size: AppIconSize.lg,
//                                 ),
//                               ),
//                               Expanded(
//                                 child: Text(
//                                   _devices[index].lastIp,
//                                   style: AppTextStyles.body,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           trailing: IconButton(
//                             icon: Icon(
//                               Icons.sync,
//                               color: context.colors.success,
//                               size: AppIconSize.lg,
//                             ),
//                             onPressed: () => _initiateSyncWithDevice(
//                               _devices[index],
//                               strings,
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _initiateSyncWithDevice(
//     Device device,
//     AppLocalizations strings,
//   ) async {
//     setState(() {
//       _isSyncStarted = true;
//     });
//     try {
//       if (mounted) {
//         SnackBarProvider.showInfo(
//           context,
//           strings.syncStartedMessage(device.toSmartString()),
//         );
//       }
//       final result = await widget.synchronizer.initSyncWith(device.lastIp);
//       if (mounted) {
//         switch (result.type) {
//           case SyncResultType.done:
//             SnackBarProvider.showSuccess(
//               context,
//               strings.passwordsSynchronized,
//             );
//             break;
//           case SyncResultType.cancelled:
//             SnackBarProvider.showWarning(context, strings.syncTypeCancel);
//             break;
//           case SyncResultType.error:
//             SnackBarProvider.showError(
//               context,
//               strings.errorMsg(result.message),
//             );
//             break;
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         SnackBarProvider.showError(context, e);
//       }
//     } finally {
//       setState(() {
//         _isSyncStarted = false;
//       });
//     }
//   }
// }
