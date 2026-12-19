import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/ward_model.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:material_ui/material_ui.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    this.selectedDate,
    this.selectedWardId = 0,
    this.selectedRoomIds = const [],
    this.selectedWardName = '',
    this.selectedRoomNames = const [],
    this.selectedWard,
  });

  final String? selectedDate;
  final int selectedWardId;
  final List<int> selectedRoomIds;
  final String selectedWardName;
  final List<String> selectedRoomNames;
  final WardModel? selectedWard;

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  final ValueNotifier<String?> selectedDateNotifier = ValueNotifier(null);
  final ValueNotifier<int> selectedWardIdNotifier = ValueNotifier(0);
  final ValueNotifier<List<int>> selectedRoomIdsNotifier = ValueNotifier([]);
  final ValueNotifier<String> selectedWardNameNotifier = ValueNotifier('');
  final ValueNotifier<List<String>> selectedRoomNamesNotifier = ValueNotifier([]);

  WardModel? selectedWard;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    selectedDateNotifier.value = widget.selectedDate ?? '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    selectedWardIdNotifier.value = widget.selectedWardId;
    selectedRoomIdsNotifier.value = List<int>.from(widget.selectedRoomIds);

    selectedWardNameNotifier.value = widget.selectedWardName;
    selectedRoomNamesNotifier.value = List<String>.from(widget.selectedRoomNames);

    selectedWard = widget.selectedWard;
  }

  @override
  void dispose() {
    selectedDateNotifier.dispose();
    selectedWardIdNotifier.dispose();
    selectedRoomIdsNotifier.dispose();
    selectedWardNameNotifier.dispose();
    selectedRoomNamesNotifier.dispose();

    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final initialDate = selectedDateNotifier.value != null ? DateTime.parse(selectedDateNotifier.value!) : now;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 10, now.month, now.day),
      builder: (context, child) {
        final theme = Theme.of(context);

        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: theme.primaryColor,
              onPrimary: theme.colorScheme.onPrimary,
            ),
            datePickerTheme: DatePickerThemeData(
              backgroundColor: theme.scaffoldBackgroundColor,
              headerBackgroundColor: theme.primaryColor,
              headerForegroundColor: theme.colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      selectedDateNotifier.value = '${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}';
    }
  }

  bool get _hasFilters {
    return widget.selectedDate != null || widget.selectedWardId != 0 || widget.selectedRoomIds.isNotEmpty;
  }

  void _applyFilters() {
    Navigator.pop(
      context,
      {
        'date': selectedDateNotifier.value,
        'wardId': selectedWardIdNotifier.value,
        'roomIds': selectedRoomIdsNotifier.value,
        'wardName': selectedWardNameNotifier.value,
        'roomNames': selectedRoomNamesNotifier.value,
        'ward': selectedWard,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),

            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.sp(context)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDateSelector(context),

                    SizedBox(height: 14.sp(context)),

                    _buildWardSelector(context),

                    SizedBox(height: 14.sp(context)),

                    _buildRoomSelector(context),
                  ],
                ),
              ),
            ),

            _buildBottomActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(16.sp(context)),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(bottom: BorderSide(color: colorScheme.outline)),
      ),
      child: Column(
        children: [
          Container(
            width: 42.sp(context),
            height: 4.sp(context),
            decoration: BoxDecoration(color: colorScheme.onSurfaceVariant.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(10)),
          ),

          SizedBox(height: 16.sp(context)),

          Row(
            children: [
              Container(
                width: 44.sp(context),
                height: 44.sp(context),
                decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(14)),
                child: Icon(Icons.tune_rounded, color: theme.primaryColor, size: 22.sp(context)),
              ),

              SizedBox(width: 12.sp(context)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('filterOptionsLbl'),
                      style: TextStyle(fontSize: 19.sp(context), fontWeight: FontWeight.w700, color: colorScheme.onSurface),
                    ),
                    SizedBox(height: 3.sp(context)),
                    Text(
                      context.tr('refineComplaintsByDateAndLocation'),
                      style: TextStyle(fontSize: 12.sp(context), color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ValueListenableBuilder<String?>(
      valueListenable: selectedDateNotifier,
      builder: (context, date, child) {
        return _buildSelectorCard(
          context: context,
          icon: Icons.calendar_month_rounded,
          title: context.tr('selectDateLbl'),
          value: date ?? context.tr('chooseDateLbl'),
          isSelected: date != null,
          onTap: _pickDate,
          trailing: Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
        );
      },
    );
  }

  Widget _buildWardSelector(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: selectedWardNameNotifier,
      builder: (context, wardName, child) {
        return _buildSelectorCard(
          context: context,
          icon: Icons.location_city_rounded,
          title: context.tr('selectWardLbl'),
          value: wardName.isEmpty ? context.tr('chooseWardLbl') : wardName,
          isSelected: wardName.isNotEmpty,
          onTap: () async {
            final result = await Navigator.pushNamed(context, Routes.wardSelectionScreen) as Map<String, dynamic>?;

            if (result == null) return;

            selectedWard = result['ward'] as WardModel;

            selectedWardIdNotifier.value = selectedWard!.id;
            selectedWardNameNotifier.value = selectedWard!.name;

            // Reset rooms when ward changes.
            selectedRoomIdsNotifier.value = [];
            selectedRoomNamesNotifier.value = [];
          },
          trailing: Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
        );
      },
    );
  }

  Widget _buildRoomSelector(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: selectedWardIdNotifier,
      builder: (context, wardId, child) {
        final enabled = wardId != 0;

        return ValueListenableBuilder<List<String>>(
          valueListenable: selectedRoomNamesNotifier,
          builder: (context, roomNames, child) {
            final colorScheme = Theme.of(context).colorScheme;

            return _buildSelectorCard(
              context: context,
              icon: Icons.meeting_room_rounded,
              title: context.tr('selectRoomLbl'),
              value: !enabled
                  ? context.tr('selectWardFirstLbl')
                  : roomNames.isEmpty
                  ? context.tr('chooseRoomLbl')
                  : roomNames.join(', '),
              isSelected: roomNames.isNotEmpty,
              enabled: enabled,
              onTap: !enabled
                  ? null
                  : () async {
                      if (selectedWard == null) return;

                      final result =
                          await Navigator.pushNamed(
                                context,
                                Routes.roomSelectionScreen,
                                arguments: {'ward': selectedWard, 'selectedRoomIds': selectedRoomIdsNotifier.value},
                              )
                              as Map<String, dynamic>?;

                      if (result == null) return;

                      selectedRoomIdsNotifier.value = List<int>.from(result['roomIds'] as List<int>);

                      selectedRoomNamesNotifier.value = List<String>.from(result['roomNames'] as List<String>);
                    },
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: enabled ? colorScheme.onSurfaceVariant : colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSelectorCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
    required bool isSelected,
    required VoidCallback? onTap,
    required Widget trailing,
    bool enabled = true,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final primaryColor = theme.primaryColor;

    final backgroundColor = !enabled
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.35)
        : isSelected
        ? primaryColor.withValues(alpha: 0.07)
        : colorScheme.surfaceContainerHighest.withValues(alpha: 0.45);

    final borderColor = !enabled
        ? colorScheme.outlineVariant.withValues(alpha: 0.3)
        : isSelected
        ? primaryColor.withValues(alpha: 0.45)
        : colorScheme.outlineVariant;

    return GestureDetector(
      onTap: onTap,

      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.sp(context)),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: isSelected ? 1.2 : 1),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 44.sp(context),
              height: 44.sp(context),
              decoration: BoxDecoration(
                color: isSelected ? primaryColor.withValues(alpha: 0.13) : colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 21.sp(context),
                color: !enabled
                    ? colorScheme.onSurfaceVariant.withValues(alpha: 0.4)
                    : isSelected
                    ? primaryColor
                    : colorScheme.onSurfaceVariant,
              ),
            ),

            SizedBox(width: 12.sp(context)),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.sp(context),
                      fontWeight: FontWeight.w500,
                      color: !enabled ? colorScheme.onSurfaceVariant.withValues(alpha: 0.5) : colorScheme.onSurfaceVariant,
                    ),
                  ),

                  SizedBox(height: 4.sp(context)),

                  Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp(context),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: !enabled
                          ? colorScheme.onSurfaceVariant.withValues(alpha: 0.45)
                          : isSelected
                          ? colorScheme.onSurface
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: 8.sp(context)),

            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.sp(context)).copyWith(bottom: 16.sp(context)),
      child: Row(
        children: [
          Expanded(
            child: CustomButtonWidget(
              height: 46,
              borderRadius: 14,
              butttonColor: Colors.transparent,
              bordercolor: colorScheme.outline,
              textColor: colorScheme.onSurface,
              width: context.width,
              onTap: () {
                if (!_hasFilters) {
                  Navigator.pop(context);
                  return;
                }

                Navigator.pop(
                  context,
                  {'date': null, 'wardId': 0, 'roomIds': <int>[], 'wardName': '', 'roomNames': <String>[], 'ward': null},
                );
              },
              text: context.tr('clearLbl'),
            ),
          ),

          SizedBox(width: 12.sp(context)),

          Expanded(
            flex: 2,
            child: CustomButtonWidget(
              height: 46,
              borderRadius: 14,
              butttonColor: theme.primaryColor,
              bordercolor: theme.primaryColor,
              width: context.width,
              onTap: _applyFilters,
              text: context.tr('applyLbl'),
            ),
          ),
        ],
      ),
    );
  }
}
// import 'package:complain_management/localization/localization_extension.dart';
// import 'package:complain_management/model/ward_model.dart';

// import 'package:complain_management/routes/routes.dart';

// import 'package:complain_management/utils/num_extension.dart';
// import 'package:complain_management/widgets/custom_button_widget.dart';
// import 'package:flutter/material.dart';

// class FilterBottomSheet extends StatefulWidget {
//   const FilterBottomSheet({
//     super.key,
//     this.selectedDate,
//     this.selectedWardId = 0,
//     this.selectedRoomIds = const [],
//     this.selectedWardName = '',
//     this.selectedRoomNames = const [],
//     this.selectedWard,
//   });
//   final String? selectedDate;
//   final int selectedWardId;
//   final List<int> selectedRoomIds;
//   final String selectedWardName;
//   final List<String> selectedRoomNames;
//   final WardModel? selectedWard;

//   @override
//   State<FilterBottomSheet> createState() => _FilterBottomSheetState();
// }

// class _FilterBottomSheetState extends State<FilterBottomSheet> {
//   final ValueNotifier<String?> selectedDateNotifier = ValueNotifier(null);
//   final ValueNotifier<int> selectedWardIdNotifier = ValueNotifier(0);
//   final ValueNotifier<List<int>> selectedRoomIdsNotifier = ValueNotifier([]);
//   final ValueNotifier<String> selectedWardNameNotifier = ValueNotifier('');
//   final ValueNotifier<List<String>> selectedRoomNamesNotifier = ValueNotifier([]);
//   WardModel? selectedWard;

//   @override
//   void initState() {
//     super.initState();

//     final now = DateTime.now();

//     selectedDateNotifier.value = widget.selectedDate ?? '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

//     selectedWardIdNotifier.value = widget.selectedWardId;
//     selectedRoomIdsNotifier.value = List<int>.from(widget.selectedRoomIds);

//     selectedWardNameNotifier.value = widget.selectedWardName;
//     selectedRoomNamesNotifier.value = List<String>.from(widget.selectedRoomNames);
//     selectedWard = widget.selectedWard;
//   }

//   Future<void> _pickDate() async {
//     final now = DateTime.now();

//     final initialDate = selectedDateNotifier.value != null ? DateTime.parse(selectedDateNotifier.value!) : now;

//     final pickedDate = await showDatePicker(
//       context: context,
//       initialDate: initialDate,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(now.year + 10, now.month, now.day),
//       builder: (context, child) {
//         return Theme(
//           data: Theme.of(context).copyWith(
//             colorScheme: ColorScheme.light(
//               primary: Theme.of(context).primaryColor,
//               onPrimary: Theme.of(context).colorScheme.onPrimary,
//             ),
//             datePickerTheme: DatePickerThemeData(
//               backgroundColor: Theme.of(context).colorScheme.onPrimary,
//               headerBackgroundColor: Theme.of(context).primaryColor,
//               headerForegroundColor: Theme.of(context).colorScheme.onPrimary,
//             ),
//           ),
//           child: child!,
//         );
//       },
//     );

//     if (pickedDate != null) {
//       selectedDateNotifier.value = '${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}';
//     }
//   }

//   @override
//   void dispose() {
//     selectedDateNotifier.dispose();
//     selectedWardIdNotifier.dispose();
//     selectedRoomIdsNotifier.dispose();

//     selectedWardNameNotifier.dispose();
//     selectedRoomNamesNotifier.dispose();

//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return Container(
//       decoration: BoxDecoration(
//         color: theme.colorScheme.surface,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       padding: EdgeInsets.only(
//         top: 16.sp(context),
//         left: 20.sp(context),
//         right: 20.sp(context),
//         bottom: MediaQuery.of(context).viewInsets.bottom + 24.sp(context),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildDragHandleWidget(context, theme),
//           SizedBox(height: 16.sp(context)),

//           _filterOptionTitle(context),
//           Divider(color: theme.dividerColor),
//           SizedBox(height: 8.sp(context)),

//           // Date Selector
//           _buildDateWidget(context, theme),
//           SizedBox(height: 16.sp(context)),
//           // Ward Selector
//           _buildWardSelector(),
//           SizedBox(height: 16.sp(context)),
//           // Room Selector
//           _buildRoomSelector(),
//           SizedBox(height: 20.sp(context)),

//           // Action  Buttons
//           _buildButtonsWidget(context, theme),
//         ],
//       ),
//     );
//   }

//   Widget _buildWardSelector() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           context.tr('selectWardLbl'),
//           style: TextStyle(
//             fontWeight: FontWeight.w600,
//             fontSize: 14.sp(context),
//           ),
//         ),
//         SizedBox(height: 8.sp(context)),
//         GestureDetector(
//           onTap: () async {
//             final result =
//                 await Navigator.pushNamed(
//                       context,
//                       Routes.wardSelectionScreen,
//                     )
//                     as Map<String, dynamic>?;

//             if (result == null) return;

//             selectedWard = result['ward'] as WardModel;

//             selectedWardIdNotifier.value = selectedWard!.id;
//             selectedWardNameNotifier.value = selectedWard!.name;

//             selectedRoomIdsNotifier.value = [];
//             selectedRoomNamesNotifier.value = [];
//           },
//           child: Container(
//             width: double.infinity,
//             padding: EdgeInsets.all(12.sp(context)),
//             decoration: BoxDecoration(
//               border: Border.all(color: Theme.of(context).colorScheme.outline),

//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: ValueListenableBuilder<String>(
//               valueListenable: selectedWardNameNotifier,
//               builder: (context, wardName, child) {
//                 return Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         wardName.isEmpty ? context.tr('chooseWardLbl') : wardName,
//                       ),
//                     ),
//                     const Icon(Icons.arrow_forward_ios, size: 16),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildRoomSelector() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           context.tr('selectRoomLbl'),
//           style: TextStyle(
//             fontWeight: FontWeight.w600,
//             fontSize: 14.sp(context),
//           ),
//         ),
//         SizedBox(height: 8.sp(context)),
//         ValueListenableBuilder<int>(
//           valueListenable: selectedWardIdNotifier,
//           builder: (context, wardId, child) {
//             return GestureDetector(
//               onTap: wardId == 0
//                   ? null
//                   : () async {
//                       if (selectedWard == null) return;

//                       final result =
//                           await Navigator.pushNamed(
//                                 context,
//                                 Routes.roomSelectionScreen,
//                                 arguments: {
//                                   'ward': selectedWard,
//                                   'selectedRoomIds': selectedRoomIdsNotifier.value,
//                                 },
//                               )
//                               as Map<String, dynamic>?;
//                       if (result == null) return;

//                       selectedRoomIdsNotifier.value = List<int>.from(result['roomIds'] as List<int>);

//                       selectedRoomNamesNotifier.value = List<String>.from(result['roomNames'] as List<String>);
//                     },
//               child: Container(
//                 width: double.infinity,
//                 padding: EdgeInsets.all(12.sp(context)),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Theme.of(context).colorScheme.outline),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: ValueListenableBuilder<List<String>>(
//                   valueListenable: selectedRoomNamesNotifier,
//                   builder: (context, roomNames, child) {
//                     return Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             wardId == 0
//                                 ? context.tr('selectWardFirstLbl')
//                                 : roomNames.isEmpty
//                                 ? context.tr('chooseRoomLbl')
//                                 : roomNames.join(', '),
//                           ),
//                         ),
//                         const Icon(Icons.arrow_forward_ios, size: 16),
//                       ],
//                     );
//                   },
//                 ),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildButtonsWidget(BuildContext context, ThemeData theme) {
//     return Row(
//       children: [
//         Expanded(
//           child: CustomButtonWidget(
//             height: 40,
//             borderRadius: 10,
//             butttonColor: Colors.transparent,
//             bordercolor: Colors.red,
//             textColor: Colors.red,
//             width: context.width,

//             onTap: () {
//               if (widget.selectedDate == null && widget.selectedWardId == 0 && widget.selectedRoomIds.isEmpty) {
//                 Navigator.pop(context);
//                 return;
//               }

//               Navigator.pop(context, {
//                 'date': null,
//                 'wardId': 0,
//                 'roomIds': <int>[],
//                 'wardName': '',
//                 'roomNames': <String>[],
//                 'ward': null,
//               });
//             },
//             text: context.tr('clearLbl'),
//           ),
//         ),
//         SizedBox(width: 10.sp(context)),
//         Expanded(
//           child: CustomButtonWidget(
//             height: 40,
//             borderRadius: 10,
//             butttonColor: theme.primaryColor,
//             bordercolor: theme.primaryColor,
//             width: context.width,
//             onTap: () {
//               Navigator.pop(
//                 context,
//                 {
//                   'date': selectedDateNotifier.value,
//                   'wardId': selectedWardIdNotifier.value,
//                   'roomIds': selectedRoomIdsNotifier.value,
//                   'wardName': selectedWardNameNotifier.value,
//                   'roomNames': selectedRoomNamesNotifier.value,
//                   'ward': selectedWard,
//                 },
//               );
//             },
//             text: context.tr('applyLbl'),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDateWidget(BuildContext context, ThemeData theme) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           context.tr('selectDateLbl'),
//           style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp(context)),
//         ),
//         SizedBox(height: 8.sp(context)),
//         GestureDetector(
//           onTap: _pickDate,

//           child: Container(
//             padding: EdgeInsets.symmetric(horizontal: 16.sp(context), vertical: 14.sp(context)),
//             decoration: BoxDecoration(
//               border: Border.all(color: Theme.of(context).colorScheme.outline),
//               //color: theme.colorScheme.surface,
//               borderRadius: BorderRadius.circular(12.sp(context)),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 ValueListenableBuilder<String?>(
//                   valueListenable: selectedDateNotifier,
//                   builder: (context, date, child) {
//                     return Text(
//                       date ?? context.tr('chooseDateLbl'),
//                       style: TextStyle(
//                         color: date == null ? theme.colorScheme.onSurface.withValues(alpha: 0.7) : theme.colorScheme.onSurface,
//                       ),
//                     );
//                   },
//                 ),
//                 Icon(Icons.calendar_today_rounded, color: theme.primaryColor, size: 20.sp(context)),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _filterOptionTitle(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           context.tr('filterOptionsLbl'),
//           style: TextStyle(fontSize: 18.sp(context), fontWeight: FontWeight.bold),
//         ),
//         IconButton(
//           icon: const Icon(Icons.close_rounded),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ],
//     );
//   }

//   Widget _buildDragHandleWidget(BuildContext context, ThemeData theme) {
//     return Center(
//       child: Container(
//         width: 50.sp(context),
//         height: 4.sp(context),
//         decoration: BoxDecoration(
//           color: theme.hintColor.withValues(alpha: 0.3),
//           borderRadius: BorderRadius.circular(2.sp(context)),
//         ),
//       ),
//     );
//   }
// }
