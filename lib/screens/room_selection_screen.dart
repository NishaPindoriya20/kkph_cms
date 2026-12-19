import 'package:complain_management/model/ward_model.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/empty_list_widget.dart';
import 'package:material_ui/material_ui.dart';

class RoomSelectionScreen extends StatefulWidget {
  const RoomSelectionScreen({required this.ward, required this.selectedRoomIds, super.key});

  final WardModel ward;
  final List<int> selectedRoomIds;

  @override
  State<RoomSelectionScreen> createState() => _RoomSelectionScreenState();

  static Route<dynamic>? route(RouteSettings settings) {
    final args = settings.arguments! as Map<String, dynamic>;
    return MaterialPageRoute(
      builder: (_) => RoomSelectionScreen(
        ward: args['ward'] as WardModel,
        selectedRoomIds: args['selectedRoomIds'] as List<int>,
      ),
    );
  }
}

class _RoomSelectionScreenState extends State<RoomSelectionScreen> {
  late final ValueNotifier<List<int>> selectedRoomIdsNotifier;

  @override
  void initState() {
    super.initState();
    selectedRoomIdsNotifier = ValueNotifier(List<int>.from(widget.selectedRoomIds));
  }

  @override
  void dispose() {
    selectedRoomIdsNotifier.dispose();
    super.dispose();
  }

  void _toggleRoom(int roomId) {
    final ids = List<int>.from(selectedRoomIdsNotifier.value);
    if (ids.contains(roomId)) {
      ids.remove(roomId);
    } else {
      ids.add(roomId);
    }
    selectedRoomIdsNotifier.value = ids;
  }

  void _onConfirmSelection() {
    final selectedIds = selectedRoomIdsNotifier.value;
    final selectedNames = widget.ward.rooms.where((room) => selectedIds.contains(room.id)).map((room) => room.name).toList();

    Navigator.pop(context, {
      'roomIds': selectedIds,
      'roomNames': selectedNames,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasNoRooms = widget.ward.rooms.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.ward.name,
          style: TextStyle(
            fontSize: 16.sp(context),
            fontWeight: FontWeight.w500,
            color: colorScheme.onPrimary.withValues(alpha: 0.8),
          ),
        ),
      ),
      floatingActionButton: hasNoRooms
          ? null
          : FloatingActionButton(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              onPressed: _onConfirmSelection,
              child: const Icon(Icons.check),
            ),
      body: hasNoRooms
          ? Center(
              child: EmptyListwidget(emptyMsg: 'noRoomsFoundLbl', fontsize: 20.sp(context)),
            )
          : ValueListenableBuilder<List<int>>(
              valueListenable: selectedRoomIdsNotifier,
              builder: (context, selectedRoomIds, _) {
                return ListView.builder(
                  padding: EdgeInsets.all(16.sp(context)),
                  itemCount: widget.ward.rooms.length,
                  itemBuilder: (context, index) {
                    final room = widget.ward.rooms[index];
                    final isSelected = selectedRoomIds.contains(room.id);

                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.sp(context)),
                      child: GestureDetector(
                        onTap: () => _toggleRoom(room.id),

                        child: Container(
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(16.sp(context)),
                            border: Border.all(
                              color: isSelected ? colorScheme.primary : colorScheme.outline,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          padding: EdgeInsets.all(14.sp(context)),
                          child: Row(
                            children: [
                              // Room Details
                              Expanded(
                                child: Text(
                                  '${room.name} ',
                                  style: TextStyle(
                                    fontSize: 15.sp(context),
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ),

                              // Circular Selection Indicator
                              Container(
                                width: 20.sp(context),
                                height: 20.sp(context),
                                decoration: BoxDecoration(
                                  color: isSelected ? colorScheme.primary : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected ? colorScheme.primary : colorScheme.onSurface.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: isSelected
                                    ? Icon(
                                        Icons.check,
                                        size: 16.sp(context),
                                        color: colorScheme.onPrimary,
                                      )
                                    : null,
                              ),
                            ],
                          ),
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
