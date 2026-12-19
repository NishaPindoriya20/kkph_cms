import 'dart:io';

import 'package:complain_management/cubit/complete_work_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';

import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_textfield.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class CompleteTaskBottomSheet extends StatefulWidget {
  const CompleteTaskBottomSheet({
    required this.complaintId,
    super.key,
  });

  final int complaintId;

  static Future<CompleteTaskResult?> show(
    BuildContext context, {
    required int complaintId,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider(
        create: (_) => CompleteTaskCubit(),
        child: CompleteTaskBottomSheet(
          complaintId: complaintId,
        ),
      ),
    );
  }

  @override
  State<CompleteTaskBottomSheet> createState() => _CompleteTaskBottomSheetState();
}

class _CompleteTaskBottomSheetState extends State<CompleteTaskBottomSheet> {
  final TextEditingController discriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  List<File> selectedImages = [];
  File? selectedVideo;

  Future<void> pickImages() async {
    final images = await _picker.pickMultiImage();

    if (images.isNotEmpty) {
      setState(() {
        selectedImages.addAll(
          images.map((e) => File(e.path)),
        );
      });
    }
  }

  Future<void> pickVideo() async {
    final video = await _picker.pickVideo(
      source: ImageSource.gallery,
    );

    if (video != null) {
      setState(() {
        selectedVideo = File(video.path);
      });
    }
  }

  // List<File> buildProof() {
  //   final list = <File>[];

  //   if (selectedImages.isNotEmpty) {
  //     list.addAll(selectedImages);
  //   }

  //   if (selectedVideo != null) {
  //     list.add(selectedVideo!);
  //   }

  //   return list;
  // }
  List<File> buildProof() {
    final list = <File>[...selectedImages];

    if (selectedVideo != null) {
      list.add(selectedVideo!);
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.only(top: 12.sp(context), left: 20.sp(context), right: 20.sp(context), bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 50.sp(context),
                  height: 5.sp(context),
                  decoration: BoxDecoration(color: theme.colorScheme.surfaceDim, borderRadius: BorderRadius.circular(3.sp(context))),
                ),
              ),
              SizedBox(height: 24.sp(context)),

              // Title & Subtitle
              Text(
                context.tr('completeTaskLbl'),
                style: TextStyle(fontSize: 22.sp(context), fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
              ),
              SizedBox(height: 6.sp(context)),
              Text(
                context.tr('provideEvidenceMsgLbl'),
                style: TextStyle(fontSize: 14.sp(context), color: theme.colorScheme.onSurface.withValues(alpha: 0.6), height: 1.3),
              ),
              SizedBox(height: 20.sp(context)),

              // Section: Upload Images
              _buildSectionHeader('uploadImagesLbl'),
              SizedBox(height: 4.sp(context)),
              _buildPickImageWidget(context, theme),
              SizedBox(height: 16.sp(context)),

              // Section: Upload Video
              _buildSectionHeader('uploadVideoLbl'),
              SizedBox(height: 4.sp(context)),
              _buildPickVideoWidget(context, theme),
              SizedBox(height: 16.sp(context)),

              // Section: Completion Notes
              _buildSectionHeader('completionNotesLbl'),
              SizedBox(height: 4.sp(context)),
              _buildNoteWidget(context, theme),

              SizedBox(height: 20.sp(context)),

              // Bottom Action Buttons Footer
              _buildButtonsWidget(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButtonsWidget(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CustomButtonWidget(
            height: 40,
            width: context.width,
            onTap: () {
              Navigator.of(context).pop();
            },
            text: context.tr('cancelLbl'),
            fontSize: 15,
          ),
        ),

        SizedBox(width: context.sp(10)),

        BlocConsumer<CompleteTaskCubit, CompleteTaskState>(
          listener: (context, state) {
            if (state is CompleteTaskSuccess) {
              final result = CompleteTaskResult(
                completionNote: discriptionController.text.trim(),
                proofImages: selectedImages.asMap().entries.map((entry) {
                  return TechnicianImageModel(
                    id: entry.key,
                    image: entry.value.path,
                  );
                }).toList(),
                videoUrl: selectedVideo?.path ?? '',
              );

              Navigator.pop(context, result);

              UiUtils.showCustomSnackBar(
                context: context,
                backgroundColor: Colors.green,
                errorMessage: context.trRead('taskCompletedSuccessfully'),
              );
            }
            // if (state is CompleteTaskSuccess) {
            //   Navigator.pop(context);
            //   if (homeGlobalKey.currentState != null) {
            //     homeGlobalKey.currentState?.updateAnalyticsLocally(oldStatus: StatusType.inProgress, newStatus: StatusType.completed);
            //   }
            //   if (taskGlobalKey.currentState != null) {
            //     if (taskGlobalKey.currentState != null) {
            //       taskGlobalKey.currentState?.updateTaskStatusLocally(
            //         complaintId: widget.complaintId,
            //         newStatus: StatusType.completed,
            //         completionNote: discriptionController.text.trim(),
            //         proofImages: selectedImages.asMap().entries.map((entry) {
            //           return TechnicianImageModel(
            //             id: entry.key,
            //             image: entry.value.path,
            //           );
            //         }).toList(),
            //         videoUrl: selectedVideo?.path ?? '',
            //       );
            //     }
            //   }

            //   UiUtils.showCustomSnackBar(context: context, backgroundColor: Colors.green, errorMessage: context.trRead('taskCompletedSuccessfully'));
            // }

            if (state is CompleteTaskFailure) {
              UiUtils.showCustomSnackBar(context: context, backgroundColor: Colors.red, errorMessage: context.trRead(state.errorMessage));
            }
          },
          builder: (context, state) {
            return Expanded(
              child: CustomButtonWidget(
                height: 40,
                isLoading: state is CompleteTaskProgress,
                width: context.width,
                onTap: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;

                  context.read<CompleteTaskCubit>().completeTask(
                    complaintId: widget.complaintId,
                    completionNote: discriptionController.text.trim(),
                    proof: buildProof(),
                  );
                },
                text: context.tr('submitLbl'),
                fontSize: 15,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildNoteWidget(BuildContext context, ThemeData theme) {
    return CustomTextField(
      controller: discriptionController,

      hintText: context.trRead('enterCompletionNotesLbl'),
      maxLines: 3,
      textColor: theme.colorScheme.onSurface,
      borderColor: theme.colorScheme.surfaceDim,
      borderType: CustomTextFormFieldBorder.outline,
      fillColor: theme.colorScheme.surface,
      borderRadius: context.sp(12),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return context.trRead('enterNoteLbl');
        }
        return null;
      },
    );
  }

  Widget _buildPickVideoWidget(BuildContext context, ThemeData theme) {
    return GestureDetector(
      onTap: pickVideo,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(context.sp(16)),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(context.sp(12)),
          border: Border.all(color: theme.colorScheme.surfaceDim),
        ),
        child: selectedVideo == null
            ? Column(
                children: [
                  Icon(Icons.video_library_outlined, size: context.sp(40), color: theme.colorScheme.primary),
                  SizedBox(height: context.sp(8)),
                  Text(context.tr('tapToSelectVideo')),
                ],
              )
            : Row(
                children: [
                  Icon(Icons.video_file, size: context.sp(40), color: theme.colorScheme.primary),

                  SizedBox(width: context.sp(12)),

                  Expanded(child: Text(selectedVideo!.path.split('/').last, maxLines: 1, overflow: TextOverflow.ellipsis)),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedVideo = null;
                      });
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildPickImageWidget(BuildContext context, ThemeData theme) {
    return GestureDetector(
      onTap: pickImages,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(context.sp(16)),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(context.sp(12)),
          border: Border.all(color: theme.colorScheme.surfaceDim),
        ),
        child: Column(
          children: [
            if (selectedImages.isEmpty) ...[
              Icon(Icons.image_outlined, size: context.sp(40), color: theme.colorScheme.primary),
              SizedBox(height: context.sp(8)),
              Text(
                context.tr('tapToSelectImages'),
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
            ],

            if (selectedImages.isNotEmpty) ...[
              SizedBox(
                height: context.sp(180),

                child: Column(
                  children: [
                    GestureDetector(
                      onTap: pickImages,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: context.sp(16), vertical: context.sp(8)),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(context.sp(22)),
                          border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
                        ),
                        child: Text(
                          context.tr('addMoreImagesLbl'),
                          style: TextStyle(color: theme.colorScheme.primary),
                        ),
                      ),
                    ),
                    SizedBox(height: context.sp(10)),
                    Expanded(
                      child: ListView.separated(
                        itemCount: selectedImages.length,
                        separatorBuilder: (_, _) => SizedBox(height: context.sp(10)),
                        itemBuilder: (context, index) {
                          return Container(
                            padding: EdgeInsets.all(context.sp(8)),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(context.sp(12)),
                              border: Border.all(color: theme.colorScheme.surfaceDim),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(context.sp(6)),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.surface,
                                    borderRadius: BorderRadius.circular(context.sp(12)),
                                    border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(context.sp(8)),
                                    child: Image.file(selectedImages[index], width: context.sp(50), height: context.sp(50), fit: BoxFit.cover),
                                  ),
                                ),

                                SizedBox(width: context.sp(12)),

                                Expanded(
                                  child: Text(selectedImages[index].path.split('/').last, maxLines: 2, overflow: TextOverflow.ellipsis),
                                ),

                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      selectedImages.removeAt(index);
                                    });
                                  },
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      context.tr(title),
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6), letterSpacing: 0.5),
    );
  }
}

class CompleteTaskResult {
  const CompleteTaskResult({
    required this.completionNote,
    required this.proofImages,
    required this.videoUrl,
  });

  final String completionNote;
  final List<TechnicianImageModel> proofImages;
  final String videoUrl;
}

// import 'dart:io';

// import 'package:complain_management/cubit/complete_work_cubit.dart';
// import 'package:complain_management/localization/localization_extension.dart';
// import 'package:complain_management/model/complaint_model.dart';
// import 'package:complain_management/screens/task_screen.dart';
// import 'package:complain_management/screens/home_page.dart';
// import 'package:complain_management/utils/num_extension.dart';
// import 'package:complain_management/utils/uiutils.dart';
// import 'package:complain_management/widgets/custom_button_widget.dart';
// import 'package:complain_management/widgets/custom_textfield.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:image_picker/image_picker.dart';

// class CompleteTaskBottomSheet extends StatefulWidget {
//   const CompleteTaskBottomSheet({
//     required this.complaintId,
//     super.key,
//   });

//   final int complaintId;

//   static Future<void> show(
//     BuildContext context, {
//     required int complaintId,
//   }) {
//     return showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (_) => BlocProvider(
//         create: (_) => CompleteTaskCubit(),
//         child: CompleteTaskBottomSheet(
//           complaintId: complaintId,
//         ),
//       ),
//     );
//   }

//   @override
//   State<CompleteTaskBottomSheet> createState() => _CompleteTaskBottomSheetState();
// }

// class _CompleteTaskBottomSheetState extends State<CompleteTaskBottomSheet> {
//   final TextEditingController discriptionController = TextEditingController();
//   final ImagePicker _picker = ImagePicker();
//   final _formKey = GlobalKey<FormState>();

//   List<File> selectedImages = [];
//   File? selectedVideo;

//   Future<void> pickImages() async {
//     final images = await _picker.pickMultiImage();

//     if (images.isNotEmpty) {
//       setState(() {
//         selectedImages.addAll(
//           images.map((e) => File(e.path)),
//         );
//       });
//     }
//   }

//   Future<void> pickVideo() async {
//     final video = await _picker.pickVideo(
//       source: ImageSource.gallery,
//     );

//     if (video != null) {
//       setState(() {
//         selectedVideo = File(video.path);
//       });
//     }
//   }

//   List<File> buildProof() {
//     final list = <File>[];

//     if (selectedImages.isNotEmpty) {
//       list.addAll(selectedImages);
//     }

//     if (selectedVideo != null) {
//       list.add(selectedVideo!);
//     }

//     return list;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return SingleChildScrollView(
//       child: Container(
//         decoration: BoxDecoration(
//           color: theme.scaffoldBackgroundColor,
//           borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
//         ),
//         padding: EdgeInsets.only(
//           top: 12.sp(context),
//           left: 20.sp(context),
//           right: 20.sp(context),
//           bottom: MediaQuery.of(context).viewInsets.bottom + 24,
//         ),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Drag Handle
//               Center(
//                 child: Container(
//                   width: 50.sp(context),
//                   height: 5.sp(context),
//                   decoration: BoxDecoration(
//                     color: theme.colorScheme.surfaceDim,
//                     borderRadius: BorderRadius.circular(3.sp(context)),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 24.sp(context)),

//               // Title & Subtitle
//               Text(
//                 context.tr('completeTaskLbl'),
//                 style: TextStyle(
//                   fontSize: 22.sp(context),
//                   fontWeight: FontWeight.bold,
//                   color: theme.colorScheme.onSurface,
//                 ),
//               ),
//               SizedBox(height: 6.sp(context)),
//               Text(
//                 context.tr('provideEvidenceMsgLbl'),
//                 style: TextStyle(
//                   fontSize: 14.sp(context),
//                   color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
//                   height: 1.3,
//                 ),
//               ),
//               SizedBox(height: 20.sp(context)),

//               // Section: Upload Images
//               _buildSectionHeader('uploadImagesLbl'),
//               SizedBox(height: 4.sp(context)),
//               _buildPickImageWidget(context, theme),
//               SizedBox(height: 16.sp(context)),

//               // Section: Upload Video
//               _buildSectionHeader('uploadVideoLbl'),
//               SizedBox(height: 4.sp(context)),
//               _buildPickVideoWidget(context, theme),
//               SizedBox(height: 16.sp(context)),

//               // Section: Completion Notes
//               _buildSectionHeader('completionNotesLbl'),
//               SizedBox(height: 4.sp(context)),
//               _buildNoteWidget(context, theme),

//               SizedBox(height: 20.sp(context)),

//               // Bottom Action Buttons Footer
//               _buildButtonsWidget(context),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildButtonsWidget(BuildContext context) {
//     return Row(
//               children: [
//                 Expanded(
//                   child: CustomButtonWidget(
//                     height: 40,
//                     width: context.width,
//                     onTap: () {
//                       Navigator.of(context).pop();
//                     },
//                     text: context.tr('cancelLbl'),
//                     fontSize: 15,
//                   ),
//                 ),

//                 SizedBox(width: context.sp(10)),

//                 BlocConsumer<CompleteTaskCubit, CompleteTaskState>(
//                   listener: (context, state) {
//                     if (state is CompleteTaskSuccess) {
//                       Navigator.pop(context);
//                       if (homeGlobalKey.currentState != null) {
//                         homeGlobalKey.currentState?.updateAnalyticsLocally(
//                           oldStatus: StatusType.inProgress,
//                           newStatus: StatusType.completed,
//                         );
//                       }
//                       if (taskGlobalKey.currentState != null) {
//                         if (taskGlobalKey.currentState != null) {
//                           taskGlobalKey.currentState?.updateTaskStatusLocally(
//                             complaintId: widget.complaintId,
//                             newStatus: StatusType.completed,
//                             completionNote: discriptionController.text.trim(),
//                             proofImages: selectedImages.asMap().entries.map((entry) {
//                               return TechnicianImageModel(
//                                 id: entry.key,
//                                 image: entry.value.path,
//                               );
//                             }).toList(),
//                             videoUrl: selectedVideo?.path ?? '',
//                           );
//                         }
//                       }

//                       UiUtils.showCustomSnackBar(context: context, backgroundColor: Colors.green, errorMessage: context.trRead('taskCompletedSuccessfully'));
//                     }

//                     if (state is CompleteTaskFailure) {
//                       UiUtils.showCustomSnackBar(context: context, backgroundColor: Colors.red, errorMessage: context.trRead(state.errorMessage));
//                     }
//                   },
//                   builder: (context, state) {
//                     return Expanded(
//                       child: CustomButtonWidget(
//                         height: 40,
//                         isLoading: state is CompleteTaskProgress,
//                         width: context.width,
//                         onTap: () {
//                           if (!(_formKey.currentState?.validate() ?? false)) return;

//                           context.read<CompleteTaskCubit>().completeTask(
//                             complaintId: widget.complaintId,
//                             completionNote: discriptionController.text.trim(),
//                             proof: buildProof(),
//                           );
//                         },
//                         text: context.tr('submitLbl'),
//                         fontSize: 15,
//                       ),
//                     );
//                   },
//                 ),
//               ],
//             );
//   }

//   Widget _buildNoteWidget(BuildContext context, ThemeData theme) {
//     return CustomTextField(
//               controller: discriptionController,

//               hintText: context.trRead('enterCompletionNotesLbl'),
//               maxLines: 3,
//               textColor: theme.colorScheme.onSurface,
//               borderColor: theme.colorScheme.surfaceDim,
//               borderType: CustomTextFormFieldBorder.outline,
//               fillColor: theme.colorScheme.surface,
//               borderRadius: context.sp(12),
//               validator: (value) {
//                 if (value == null || value.isEmpty) {
//                   return context.trRead('enterNoteLbl');
//                 }
//                 return null;
//               },
//             );
//   }

//   Widget _buildPickVideoWidget(BuildContext context, ThemeData theme) {
//     return GestureDetector(
//               onTap: pickVideo,
//               child: Container(
//                 width: double.infinity,
//                 padding: EdgeInsets.all(context.sp(16)),
//                 decoration: BoxDecoration(
//                   color: theme.colorScheme.surface,
//                   borderRadius: BorderRadius.circular(context.sp(12)),
//                   border: Border.all(
//                     color: theme.colorScheme.surfaceDim,
//                   ),
//                 ),
//                 child: selectedVideo == null
//                     ? Column(
//                         children: [
//                           Icon(
//                             Icons.video_library_outlined,
//                             size: context.sp(40),
//                             color: theme.colorScheme.primary,
//                           ),
//                           SizedBox(height: context.sp(8)),
//                           Text(context.tr('tapToSelectVideo')),
//                         ],
//                       )
//                     : Row(
//                         children: [
//                           Icon(
//                             Icons.video_file,
//                             size: context.sp(40),
//                             color: theme.colorScheme.primary,
//                           ),

//                           SizedBox(width: context.sp(12)),

//                           Expanded(
//                             child: Text(
//                               selectedVideo!.path.split('/').last,
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),

//                           IconButton(
//                             onPressed: () {
//                               setState(() {
//                                 selectedVideo = null;
//                               });
//                             },
//                             icon: const Icon(
//                               Icons.delete,
//                               color: Colors.red,
//                             ),
//                           ),
//                         ],
//                       ),
//               ),
//             );
//   }

//   Widget _buildPickImageWidget(BuildContext context, ThemeData theme) {
//     return GestureDetector(
//               onTap: pickImages,
//               child: Container(
//                 width: double.infinity,
//                 padding: EdgeInsets.all(context.sp(16)),
//                 decoration: BoxDecoration(
//                   color: theme.colorScheme.surface,
//                   borderRadius: BorderRadius.circular(context.sp(12)),
//                   border: Border.all(
//                     color: theme.colorScheme.surfaceDim,
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     if (selectedImages.isEmpty) ...[
//                       Icon(
//                         Icons.image_outlined,
//                         size: context.sp(40),
//                         color: theme.colorScheme.primary,
//                       ),
//                       SizedBox(height: context.sp(8)),
//                       Text(
//                         context.tr('tapToSelectImages'),
//                         style: TextStyle(
//                           color: theme.colorScheme.onSurface,
//                         ),
//                       ),
//                     ],

//                     if (selectedImages.isNotEmpty) ...[
//                       SizedBox(
//                         height: context.sp(180),

//                         child: Column(
//                           children: [
//                             GestureDetector(
//                               onTap: pickImages,
//                               child: Container(
//                                 padding: EdgeInsets.symmetric(horizontal: context.sp(16), vertical: context.sp(8)),
//                                 decoration: BoxDecoration(
//                                   color: theme.colorScheme.surface,
//                                   borderRadius: BorderRadius.circular(context.sp(22)),
//                                   border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
//                                 ),
//                                 child: Text(
//                                   context.tr('addMoreImagesLbl'),
//                                   style: TextStyle(
//                                     color: theme.colorScheme.primary,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             SizedBox(height: context.sp(10)),
//                             Expanded(
//                               child: ListView.separated(
//                                 itemCount: selectedImages.length,
//                                 separatorBuilder: (_, _) => SizedBox(height: context.sp(10)),
//                                 itemBuilder: (context, index) {
//                                   return Container(
//                                     padding: EdgeInsets.all(context.sp(8)),
//                                     decoration: BoxDecoration(
//                                       color: theme.colorScheme.surface,
//                                       borderRadius: BorderRadius.circular(context.sp(12)),
//                                       border: Border.all(
//                                         color: theme.colorScheme.surfaceDim,
//                                       ),
//                                     ),
//                                     child: Row(
//                                       children: [
//                                         Container(
//                                           padding: EdgeInsets.all(context.sp(6)),
//                                           decoration: BoxDecoration(
//                                             color: theme.colorScheme.surface,
//                                             borderRadius: BorderRadius.circular(context.sp(12)),
//                                             border: Border.all(
//                                               color: theme.colorScheme.primary.withValues(alpha: 0.15),
//                                             ),
//                                           ),
//                                           child: ClipRRect(
//                                             borderRadius: BorderRadius.circular(context.sp(8)),
//                                             child: Image.file(
//                                               selectedImages[index],
//                                               width: context.sp(50),
//                                               height: context.sp(50),
//                                               fit: BoxFit.cover,
//                                             ),
//                                           ),
//                                         ),

//                                         SizedBox(width: context.sp(12)),

//                                         Expanded(
//                                           child: Text(
//                                             selectedImages[index].path.split('/').last,
//                                             maxLines: 2,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         ),

//                                         IconButton(
//                                           onPressed: () {
//                                             setState(() {
//                                               selectedImages.removeAt(index);
//                                             });
//                                           },
//                                           icon: const Icon(
//                                             Icons.delete,
//                                             color: Colors.red,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             );
//   }

//   Widget _buildSectionHeader(String title) {
//     return Text(
//       context.tr(title),
//       style: TextStyle(
//         fontSize: 12,
//         fontWeight: FontWeight.bold,
//         color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
//         letterSpacing: 0.5,
//       ),
//     );
//   }
// }
