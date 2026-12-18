// import 'dart:io';

// import 'package:complain_management/cubit/update_profle_cubit.dart';
// import 'package:complain_management/cubit/user_details_cubit.dart';
// import 'package:complain_management/localization/localization_extension.dart';
// import 'package:complain_management/utils/num_extension.dart';
// import 'package:complain_management/utils/uiutils.dart';
// import 'package:complain_management/widgets/custom_button_widget.dart';
// import 'package:complain_management/widgets/custom_textfield.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:image_picker/image_picker.dart';

// class EditProfileScreen extends StatefulWidget {
//   const EditProfileScreen({super.key});

//   @override
//   State<EditProfileScreen> createState() => _EditProfileScreenState();
//   static Route<dynamic>? route(RouteSettings settings) {
//     return CupertinoPageRoute(
//       builder: (_) => BlocProvider(
//         create: (context) => UpdateProfileCubit(),
//         child: const EditProfileScreen(),
//       ),
//     );
//   }
// }

// class _EditProfileScreenState extends State<EditProfileScreen> {
//   final ValueNotifier<File?> _selectedImageNotifier = ValueNotifier<File?>(null);

//   final ImagePicker _picker = ImagePicker();
//   TextEditingController? _nameController;
//   TextEditingController? _emailController;

//   @override
//   void dispose() {
//     _nameController?.dispose();
//     _emailController?.dispose();

//     _selectedImageNotifier.dispose();
//     super.dispose();
//   }

//   Future<void> _pickImage() async {
//     final image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
//     if (image != null) {
//       _selectedImageNotifier.value = File(image.path);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(context.tr('editprofileLbl'))),
//       body: Padding(
//         padding: EdgeInsets.all(context.sp(16)),
//         child: BlocConsumer<UserDetailsCubit, UserDetailsState>(
//           listener: (context, state) {},
//           builder: (context, state) {
//             if (state is UserDetailsFetchSuccess) {
//               final userProfile = state.userDetail;
//               _nameController ??= TextEditingController(text: userProfile.name);
//               _emailController ??= TextEditingController(text: userProfile.email);

//               final theme = Theme.of(context).colorScheme;

//               return Column(
//                 children: [
//                   Expanded(
//                     child: SingleChildScrollView(
//                       child: Column(
//                         children: [
//                           SizedBox(height: 30.sp(context)),
//                           Container(
//                             padding: EdgeInsets.all(6.sp(context)),
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               border: Border.all(color: theme.primary.withValues(alpha: 0.25)),
//                             ),
//                             child: Stack(
//                               alignment: Alignment.bottomRight,
//                               children: [
//                                 // Circular image
//                                 Container(
//                                   width: context.width * (context.isMobile ? 0.35 : 0.3),
//                                   height: context.width * (context.isMobile ? 0.35 : 0.3),
//                                   decoration: BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     border: Border.all(color: theme.primary),
//                                   ),
//                                   child: ValueListenableBuilder(
//                                     valueListenable: _selectedImageNotifier,
//                                     builder: (context, selectedImage, child) {
//                                       return ClipRRect(
//                                         borderRadius: BorderRadius.circular(1000),
//                                         child: selectedImage != null
//                                             ? Image.file(selectedImage, fit: BoxFit.cover)
//                                             : (userProfile.profileImage.isNotEmpty
//                                                   ? Image.network(
//                                                       userProfile.profileImage,
//                                                       fit: BoxFit.cover,
//                                                       errorBuilder: (context, error, stackTrace) {
//                                                         return ColoredBox(
//                                                           color: Theme.of(context).colorScheme.surfaceDim,
//                                                           child: Icon(Icons.person, size: 50.sp(context)),
//                                                         );
//                                                       },
//                                                     )
//                                                   : ColoredBox(
//                                                       color: Theme.of(context).colorScheme.surfaceDim,
//                                                       child: Icon(Icons.person, size: 50.sp(context)),
//                                                     )),
//                                       );
//                                     },
//                                   ),
//                                 ),

//                                 //Edit icon
//                                 Positioned(
//                                   bottom: 0,
//                                   right: 0,
//                                   child: InkWell(
//                                     onTap: _pickImage,
//                                     child: Container(
//                                       padding: EdgeInsets.all(7.sp(context)),
//                                       decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).colorScheme.primary),
//                                       child: Icon(Icons.edit, color: Theme.of(context).colorScheme.onPrimary, size: 20.sp(context)),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),

//                           SizedBox(height: 30.sp(context)),
//                           CustomTextField(
//                             controller: _nameController,
//                             hintText: context.tr('enterNameLbl'),
//                             hintStyle: TextStyle(fontSize: 19.sp(context)),
//                             fillColor: Theme.of(context).colorScheme.surface,
//                             borderType: CustomTextFormFieldBorder.outline,
//                             borderRadius: context.sp(12),
//                             textColor: Theme.of(context).colorScheme.onSurface,
//                           ),
//                           SizedBox(height: 20.sp(context)),
//                           CustomTextField(
//                             controller: _emailController,
//                             hintText: context.tr('enterEmailLbl'),
//                             hintStyle: TextStyle(fontSize: 19.sp(context)),
//                             fillColor: Theme.of(context).colorScheme.surface,
//                             borderType: CustomTextFormFieldBorder.outline,
//                             borderRadius: context.sp(12),
//                             textColor: Theme.of(context).colorScheme.onSurface,
//                           ),
//                           SizedBox(height: 20.sp(context)),
//                         ],
//                       ),
//                     ),
//                   ),
//                   Padding(
//                     padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
//                     child: BlocConsumer<UpdateProfileCubit, UpdateProfileState>(
//                       listener: (context, state) {
//                         if (state is UpdateProfileFetchSuccess) {
//                           context.read<UserDetailsCubit>().updateProfile(newUserDetails: state.updateProfile);

//                           Navigator.of(context).pop();
//                         }

//                         if (state is UpdateProfileFetchFailure) {
//                           UiUtils.showCustomSnackBar(context: context, backgroundColor: theme.error, errorMessage: state.errorMessage);
//                         }
//                       },
//                       builder: (context, state) {
//                         return CustomButtonWidget(
//                           isLoading: state is UpdateProfileFetchProgress,
//                           height: 40.sp(context),
//                           text: context.tr('saveLbl'),
//                           width: context.width,
//                           onTap: () async {
//                             context.read<UpdateProfileCubit>().updateUserDetails(
//                               name: _nameController!.text.trim(),
//                               email: _emailController!.text.trim(),

//                               imageUrl: _selectedImageNotifier.value?.path ?? '',
//                             );
//                           },
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               );
//             }
//             return const Center(child: CircularProgressIndicator());
//           },
//         ),
//       ),
//     );
//   }
// }
