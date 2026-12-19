import 'dart:io';
import 'package:complain_management/cubit/create_complaints_cubit.dart';
import 'package:complain_management/cubit/get_department_cubit.dart';

import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/department_model.dart';
import 'package:complain_management/model/ward_model.dart';
import 'package:complain_management/routes/routes.dart';

import 'package:complain_management/screens/widgets/audio_record_widget.dart';
import 'package:complain_management/screens/widgets/dashed_border_painter.dart';
import 'package:complain_management/screens/widgets/image_picker_widget.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_image_widget.dart';
import 'package:complain_management/widgets/custom_textfield.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ComplaintsFormScreen extends StatefulWidget {
  const ComplaintsFormScreen({super.key});

  @override
  State<ComplaintsFormScreen> createState() => _ComplaintsFormScreenState();

  static Route<dynamic>? route(RouteSettings settings) {
    return CupertinoPageRoute(
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => DepartmentCubit(),
          ),
        ],
        child: const ComplaintsFormScreen(),
      ),
    );
  }
}

class _ComplaintsFormScreenState extends State<ComplaintsFormScreen> {
  final _formKey = GlobalKey<FormState>();

  /// Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  /// ValueNotifiers
  final ValueNotifier<List<File>> imagesNotifier = ValueNotifier([]);
  final ValueNotifier<File?> videoNotifier = ValueNotifier<File?>(null);
  final ValueNotifier<File?> audioNotifier = ValueNotifier<File?>(null);
  final ValueNotifier<String?> selectedDepartmentNotifier = ValueNotifier<String?>(null);

  /// Selected Ward Object and Child String ID Notifiers for Dropdowns
  final ValueNotifier<WardModel?> selectedWardNotifier = ValueNotifier<WardModel?>(null);
  final ValueNotifier<String?> selectedRoomNotifier = ValueNotifier<String?>(null);
  final ValueNotifier<String?> selectedBedNotifier = ValueNotifier<String?>(null);

  /// Focus Nodes
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode descriptionFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    context.read<DepartmentCubit>().fetchDepartments();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    descriptionController.dispose();
    imagesNotifier.dispose();
    videoNotifier.dispose();
    audioNotifier.dispose();
    selectedDepartmentNotifier.dispose();
    selectedWardNotifier.dispose();
    selectedRoomNotifier.dispose();
    selectedBedNotifier.dispose();
    nameFocusNode.dispose();
    phoneFocusNode.dispose();
    descriptionFocusNode.dispose();
    super.dispose();
  }

  Future<void> _pickProductImages() async {
    final images = await ImagePickerHelper.pickMultipleImages();
    if (images.isEmpty) return;

    const maxImages = 5;
    final remaining = maxImages - imagesNotifier.value.length;

    if (remaining <= 0) return;

    imagesNotifier.value = [
      ...imagesNotifier.value,
      ...images.take(remaining),
    ];

    if (images.length > remaining) {
      UiUtils.showCustomSnackBar(
        context: context,
        errorMessage: context.trRead('youCanUploadAMaximumOf5Images'),
      );
    }
  }

  Future<void> _pickVideo() async {
    final video = await ImagePickerHelper.pickVideo();
    if (video == null) return;
    videoNotifier.value = video;
  }

  void _removeVideo() {
    videoNotifier.value = null;
  }

  Future<void> _openWardSelectionScreen() async {
    final result = await Navigator.pushNamed(context, Routes.wardSelectionScreen) as Map<String, dynamic>?;

    if (result == null) return;

    if (result['ward'] is WardModel) {
      final selectedWard = result['ward'] as WardModel;
      if (selectedWardNotifier.value?.id != selectedWard.id) {
        selectedWardNotifier.value = selectedWard;

        selectedRoomNotifier.value = null;
        selectedBedNotifier.value = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          context.tr('complaintsFormLbl'),
          style: TextStyle(
            fontSize: 18.sp(context),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.all(16.sp(context)),
                child: Column(
                  spacing: 16.sp(context),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSelectDepartmentWidget(),
                    _buildSelectWardTile(),
                    _buildRoomAndBedRow(context),
                    _buildComplaitantNameWidget(context),
                    _buildMobileNumberWidget(context),
                    _buildDescriptionWidget(context),
                    _buildOptionalMediaList(context),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.sp(context)),
              child: BlocProvider(
                create: (context) => CreateComplaintsCubit(),
                child: BlocConsumer<CreateComplaintsCubit, CreateComplaintsState>(
                  listener: (context, state) {
                    // TODO: implement listener
                  },
                  builder: (context, state) {
                    return CustomButtonWidget(
                      height: 45.sp(context),
                      width: context.width,
                      isLoading: state is CreateComplaintsProgress,
                      onTap: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          if (selectedWardNotifier.value == null) {
                            UiUtils.showCustomSnackBar(
                              context: context,
                              errorMessage: context.trRead('pleaseSelectWardLbl'),
                            );
                            return;
                          }

                          context.read<CreateComplaintsCubit>().createComplaints(
                            complaintDepartmentId: int.parse(selectedDepartmentNotifier.value ?? '0'),
                            complaintWardId: selectedWardNotifier.value?.id ?? 0,
                            complainantName: nameController.text,
                            description: descriptionController.text,
                            images: imagesNotifier.value,
                            audioUrl: audioNotifier.value,
                            videoUrl: videoNotifier.value,
                            complainantPhone: phoneController.text,
                            complaintRoomId: int.tryParse(selectedRoomNotifier.value ?? '') ?? 0,
                            complaintBedId: int.tryParse(selectedBedNotifier.value ?? '') ?? 0,
                          );
                        }
                      },
                      text: context.tr('submitComplaintLbl'),
                      icon: Icons.send_rounded,
                      iconsize: 18.sp(context),
                      fontSize: 16.sp(context),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectWardTile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label: 'wardLbl', isRequired: true),
        ValueListenableBuilder<WardModel?>(
          valueListenable: selectedWardNotifier,
          builder: (context, selectedWard, child) {
            return GestureDetector(
              onTap: _openWardSelectionScreen,

              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.sp(context), vertical: 14.sp(context)),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12.sp(context)),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedWard != null ? selectedWard.name : context.tr('selectWardLbl'),
                        style: TextStyle(
                          fontSize: 14.sp(context),
                          color: selectedWard != null ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14.sp(context),
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRoomAndBedRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRoomSelectionWidget(),
        SizedBox(width: 12.sp(context)),
        _buildBedSelectionWidget(),
      ],
    );
  }

  Expanded _buildRoomSelectionWidget() {
    return Expanded(
      child: ValueListenableBuilder<WardModel?>(
        valueListenable: selectedWardNotifier,
        builder: (context, selectedWard, child) {
          final rooms = selectedWard?.rooms ?? [];

          return ValueListenableBuilder<String?>(
            valueListenable: selectedRoomNotifier,
            builder: (context, selectedRoom, child) {
              final isEnabled = selectedWard != null && rooms.isNotEmpty;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldLabel(label: 'roomsLbl'),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRoom,
                    style: TextStyle(
                      fontSize: 14.sp(context),
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    hint: Text(
                      context.tr('selectRoomLbl'),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                        fontSize: 14.sp(context),
                      ),
                    ),
                    items: isEnabled
                        ? rooms.map((room) {
                            return DropdownMenuItem<String>(
                              value: room.id.toString(),
                              child: Text(room.name),
                            );
                          }).toList()
                        : null,
                    onChanged: isEnabled
                        ? (value) {
                            if (selectedRoomNotifier.value != value) {
                              selectedRoomNotifier.value = value;
                              selectedBedNotifier.value = null;
                            }
                          }
                        : null,
                    decoration: _modernInputDecoration(),
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: isEnabled ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Expanded _buildBedSelectionWidget() {
    return Expanded(
      child: ValueListenableBuilder<WardModel?>(
        valueListenable: selectedWardNotifier,
        builder: (context, selectedWard, child) {
          return ValueListenableBuilder<String?>(
            valueListenable: selectedRoomNotifier,
            builder: (context, selectedRoomIdStr, child) {
              final roomId = int.tryParse(selectedRoomIdStr ?? '') ?? 0;
              var availableBeds = <Beds>[];

              if (selectedWard != null) {
                if (roomId != 0) {
                  final roomIndex = selectedWard.rooms.indexWhere((r) => r.id == roomId);
                  if (roomIndex != -1) {
                    availableBeds = selectedWard.rooms[roomIndex].beds;
                  }
                } else {
                  availableBeds = selectedWard.beds;
                }
              }

              return ValueListenableBuilder<String?>(
                valueListenable: selectedBedNotifier,
                builder: (context, selectedBed, child) {
                  final isEnabled = availableBeds.isNotEmpty;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(label: 'bedLbl'),
                      DropdownButtonFormField<String>(
                        initialValue: selectedBed,
                        style: TextStyle(
                          fontSize: 14.sp(context),
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        hint: Text(
                          context.tr('selectBedLbl'),
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                            fontSize: 14.sp(context),
                          ),
                        ),
                        items: isEnabled
                            ? availableBeds.map((bed) {
                                return DropdownMenuItem<String>(
                                  value: bed.id.toString(),
                                  child: Text(bed.name),
                                );
                              }).toList()
                            : null,
                        onChanged: isEnabled
                            ? (value) {
                                selectedBedNotifier.value = value;
                              }
                            : null,
                        decoration: _modernInputDecoration(),
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: isEnabled ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, {required String title, required IconData icon}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6.sp(context)),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8.sp(context)),
          ),
          child: Icon(icon, size: 18.sp(context), color: colorScheme.primary),
        ),
        SizedBox(width: 10.sp(context)),
        Text(
          title,
          style: TextStyle(
            fontSize: 15.sp(context),
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Column _buildOptionalMediaList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          title: context.tr('optionalMediaLbl'),
          icon: Icons.perm_media_outlined,
        ),
        SizedBox(height: 16.sp(context)),
        _buildImageGrid(context: context),
        SizedBox(height: 16.sp(context)),
        _buildVideoWidget(context: context),
        SizedBox(height: 16.sp(context)),
        _buildAudioWidget(context),
      ],
    );
  }

  Column _buildDescriptionWidget(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label: 'descriptionLbl', isRequired: true),
        _buildTextField(
          controller: descriptionController,
          maxLines: 3,
          hintText: 'describeProblemLbl',
          focusNode: descriptionFocusNode,
          validator: (p0) {
            if (p0?.isEmpty ?? true) {
              return context.trRead('pleaseEnterDescriptionLbl');
            }
            return null;
          },
          keyboardType: TextInputType.multiline,
        ),
      ],
    );
  }

  Column _buildMobileNumberWidget(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label: 'mobileNumberLbl'),
        _buildTextField(
          controller: phoneController,
          hintText: '+91 9876543210',
          focusNode: phoneFocusNode,
          nextFocus: descriptionFocusNode,
          keyboardType: TextInputType.phone,
          prefixIcon: Icon(Icons.phone_outlined, color: Theme.of(context).colorScheme.primary, size: 20.sp(context)),
          validator: (value) {
            if (value == null || value.trim().length < 10) {
              return context.trRead('pleaseEnterValidPhoneNumberLbl');
            }
            return null;
          },
        ),
      ],
    );
  }

  Column _buildComplaitantNameWidget(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label: 'complainantNameLbl', isRequired: true),
        _buildTextField(
          controller: nameController,
          hintText: 'enterNameLbl',
          focusNode: nameFocusNode,
          nextFocus: phoneFocusNode,
          prefixIcon: Icon(Icons.person_outline_rounded, color: Theme.of(context).colorScheme.primary, size: 20.sp(context)),
          validator: (p0) {
            if (p0?.isEmpty ?? true) {
              return context.trRead('pleaseEnterNameLbl');
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    FocusNode? focusNode,
    FocusNode? nextFocus,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction? textInputAction,
    Widget? prefixIcon,
    String? Function(String?)? validator,
    int? maxLines,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return CustomTextField(
      controller: controller,
      hintText: context.tr(hintText),
      hintFontSize: 14.sp(context),
      hintColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
      labelFontSize: 12.sp(context),
      textColor: colorScheme.onSurface,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.sp(context), vertical: 14.sp(context)),
      fillColor: colorScheme.surface,
      borderType: CustomTextFormFieldBorder.outline,
      borderColor: colorScheme.outlineVariant.withValues(alpha: 0.6),
      borderRadius: 12.sp(context),
      prefixIcon: prefixIcon,
      maxLines: maxLines ?? 1,
      textInputAction: textInputAction,
      keyboardType: keyboardType,
      focusNode: focusNode,
      nextFocus: nextFocus,
      validator: validator,
    );
  }

  Widget _buildSelectDepartmentWidget() {
    return BlocBuilder<DepartmentCubit, DepartmentState>(
      builder: (context, state) {
        var departments = <DepartmentModel>[];
        final isLoading = state is DepartmentFetchProgress;

        if (state is DepartmentFetchSuccess) {
          departments = state.departments;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel(label: 'departmentLbl', isRequired: true),
            ValueListenableBuilder<String?>(
              valueListenable: selectedDepartmentNotifier,
              builder: (context, selectedDepartment, child) {
                return DropdownButtonFormField<String>(
                  initialValue: selectedDepartment,
                  style: TextStyle(
                    fontSize: 14.sp(context),
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  hint: Text(
                    isLoading ? context.tr('loadingLbl') : context.tr('selectDepartmentLbl'),
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                      fontSize: 14.sp(context),
                    ),
                  ),
                  icon: isLoading
                      ? SizedBox(
                          width: 14.sp(context),
                          height: 14.sp(context),
                          child: const CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  items: departments.map((dept) {
                    return DropdownMenuItem<String>(
                      value: dept.id.toString(),
                      child: Text(dept.name),
                    );
                  }).toList(),
                  onChanged: isLoading
                      ? null
                      : (value) {
                          selectedDepartmentNotifier.value = value;
                        },
                  decoration: _modernInputDecoration(),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return context.trRead('pleaseSelectDepartmentLbl');
                    }
                    return null;
                  },
                );
              },
            ),
            if (state is DepartmentFetchFailure) ...[
              SizedBox(height: 4.sp(context)),
              Text(
                context.tr(state.errorMessage),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12.sp(context),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Column _buildAudioWidget(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('audioVoiceNoteLbl'),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 13.sp(context),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.sp(context)),
        RecordAudioWidget(
          onAudioRecorded: (file) {
            audioNotifier.value = file;
          },
        ),
      ],
    );
  }

  Widget _buildFieldLabel({required String label, bool isRequired = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.sp(context)),
      child: RichText(
        text: TextSpan(
          text: context.tr(label),
          style: TextStyle(
            fontSize: 13.5.sp(context),
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.85),
          ),
          children: [
            if (isRequired)
              TextSpan(
                text: ' *',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }

  InputDecoration _modernInputDecoration() {
    final colorScheme = Theme.of(context).colorScheme;
    return InputDecoration(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.sp(context), vertical: 14.sp(context)),
      fillColor: colorScheme.surface,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.sp(context)),
        borderSide: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.sp(context)),
        borderSide: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.sp(context)),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
      ),
    );
  }

  Widget _buildVideoWidget({required BuildContext context}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('videoLbl'),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 13.sp(context),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.sp(context)),
        ValueListenableBuilder<File?>(
          valueListenable: videoNotifier,
          builder: (context, video, child) {
            if (video == null) {
              return GestureDetector(
                onTap: _pickVideo,
                child: _buildAddMediaContainer(title: 'addVideoLbl', icon: Icons.videocam_outlined),
              );
            }
            return _buildVideoTile(video);
          },
        ),
      ],
    );
  }

  Widget _buildVideoTile(File video) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(12.sp(context)),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.sp(context)),
        border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 44.sp(context),
            height: 44.sp(context),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10.sp(context)),
            ),
            child: Icon(Icons.play_circle_fill_rounded, color: colorScheme.primary, size: 24.sp(context)),
          ),
          SizedBox(width: 12.sp(context)),
          Expanded(
            child: Text(
              video.path.split('/').last,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.sp(context)),
            ),
          ),
          SizedBox(width: 8.sp(context)),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _removeVideo,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: EdgeInsets.all(6.sp(context)),
                child: Icon(Icons.close_rounded, color: colorScheme.error, size: 20.sp(context)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGrid({required BuildContext context}) {
    return ValueListenableBuilder(
      valueListenable: imagesNotifier,
      builder: (context, productImages, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('imagesLbl'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13.sp(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${productImages.length}/5',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 12.sp(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.sp(context)),
            if (productImages.isEmpty)
              GestureDetector(
                onTap: _pickProductImages,
                child: _buildAddMediaContainer(title: 'addImagesLbl', icon: Icons.image_outlined),
              )
            else
              _buildImagesGrid(images: productImages, context: context),
          ],
        );
      },
    );
  }

  Widget _buildImagesGrid({required BuildContext context, required List<File> images}) {
    const maxImages = 5;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12.sp(context)),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: EdgeInsets.all(10.sp(context)),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10.sp(context),
            mainAxisSpacing: 10.sp(context),
          ),
          itemCount: images.length < maxImages ? images.length + 1 : images.length,
          itemBuilder: (context, index) {
            if (index == images.length && images.length < maxImages) {
              return GestureDetector(
                onTap: _pickProductImages,
                child: _buildAddMoreTile(),
              );
            }
            return _buildImageTile(context: context, image: images[index], index: index);
          },
        ),
      ),
    );
  }

  Widget _buildAddMoreTile() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12.sp(context)),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_outlined, color: colorScheme.primary, size: 22.sp(context)),
          SizedBox(height: 4.sp(context)),
          Text(
            context.tr('addMoreLbl'),
            style: TextStyle(
              fontSize: 11.sp(context),
              fontWeight: FontWeight.w600,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageTile({required BuildContext context, required File image, required int index}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.sp(context)),
            border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11.sp(context)),
            child: CustomImageWidget(
              imagePath: image.path,
              height: double.infinity,
              width: double.infinity,
            ),
          ),
        ),
        Positioned(
          top: 4.sp(context),
          right: 4.sp(context),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                final list = [...imagesNotifier.value];
                list.removeAt(index);
                imagesNotifier.value = list;
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: EdgeInsets.all(4.sp(context)),
                decoration: BoxDecoration(
                  color: colorScheme.surface.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Icon(Icons.close, color: colorScheme.error, size: 14.sp(context)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddMediaContainer({required String title, required IconData icon}) {
    final theme = Theme.of(context);
    return CustomPaint(
      painter: DashedBorderPainter(
        color: theme.colorScheme.primary.withValues(alpha: 0.4),
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12.sp(context)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.sp(context)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(10.sp(context)),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: theme.colorScheme.primary,
                  size: 24.sp(context),
                ),
              ),
              SizedBox(height: 8.sp(context)),
              Text(
                context.tr(title),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13.sp(context),
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
