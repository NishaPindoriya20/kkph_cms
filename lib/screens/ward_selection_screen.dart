import 'package:complain_management/cubit/ward_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/ward_model.dart';

import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/widgets/custom_error_widget.dart';
import 'package:complain_management/widgets/custom_paginated_listview_widget.dart';
import 'package:complain_management/widgets/empty_list_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WardSelectionScreen extends StatefulWidget {
  const WardSelectionScreen({super.key});

  @override
  State<WardSelectionScreen> createState() => _WardSelectionScreenState();
  static Route<dynamic>? route(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (context) => WardCubit(),
        child: const WardSelectionScreen(),
      ),
    );
  }
}

class _WardSelectionScreenState extends State<WardSelectionScreen> {
  @override
  void initState() {
    context.read<WardCubit>().fetchWards();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('chooseWardLbl')),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.sp(context)),
        child: BlocBuilder<WardCubit, WardState>(
          builder: (context, state) {
            if (state is WardFetchProgress) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is WardFetchFailure) {
              return CustomErrorWidget(
                errorMessage: state.errorMessage,
                onRetry: () {
                  context.read<WardCubit>().fetchWards();
                },
              );
            }
            if (state is WardFetchSuccess) {
              if (state.wards.isEmpty) {
                return const EmptyListwidget(
                  emptyMsg: 'noWardsFoundLbl',
                  fontsize: 20,
                );
              }
              return PaginatedBlocListView<WardModel>(
                items: state.wards,
                hasMore: context.read<WardCubit>().hasMore(),
                isLoading: state.isLoading,
                isInitialLoad: false,
                onLoadMore: context.read<WardCubit>().loadMoreWards,
                itemBuilder: (context, item, index) {
                  return _buildRoomListWidget(context, item);
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Padding _buildRoomListWidget(BuildContext context, WardModel ward) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp(context)),
      child: GestureDetector(
        onTap: () {
          Navigator.pop(
            context,
            {
              'wardId': ward.id,
              'wardName': ward.name,
              'ward': ward,
            },
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(18.sp(context)),
            border: Border.all(color: Theme.of(context).colorScheme.surfaceDim.withValues(alpha: 0.6)),
          ),
          child: Padding(
            padding: EdgeInsets.all(12.sp(context)),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ward.name,
                      style: TextStyle(
                        fontSize: 16.sp(context),
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 4.sp(context)),
                    Row(
                      children: [
                        Text(
                          '${ward.rooms.length} ${context.tr('roomLbl')}',
                          style: TextStyle(
                            fontSize: 12.sp(context),
                            fontWeight: FontWeight.w400,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                          ),
                        ),

                        Text(
                          ' / ${ward.beds.length} ${context.tr('bedLbl')}',
                          style: TextStyle(
                            fontSize: 12.sp(context),
                            fontWeight: FontWeight.w400,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
