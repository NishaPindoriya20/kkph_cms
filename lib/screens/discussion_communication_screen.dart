import 'package:complain_management/cubit/get_message_cubit.dart';
import 'package:complain_management/cubit/send_message_cubit.dart';
import 'package:complain_management/cubit/user_details_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/complaint_model.dart';
import 'package:complain_management/model/message_model.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:complain_management/utils/uiutils.dart';
import 'package:complain_management/widgets/custom_button_widget.dart';
import 'package:complain_management/widgets/custom_textfield.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DiscussionCommunicationScreen extends StatefulWidget {
  const DiscussionCommunicationScreen({required this.complaintId, this.status, super.key});
  final int complaintId;
  final StatusType? status;

  static int? activeComplaintId;

  @override
  State<DiscussionCommunicationScreen> createState() => _DiscussionCommunicationScreenState();

  static Route<dynamic>? route(RouteSettings settings) {
    final args = settings.arguments! as Map<String, dynamic>;
    return MaterialPageRoute(
      builder: (_) => DiscussionCommunicationScreen(
        complaintId: args['complaintId'] as int,
        status: args['status'] as StatusType?,
      ),
    );
  }
}

class _DiscussionCommunicationScreenState extends State<DiscussionCommunicationScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    DiscussionCommunicationScreen.activeComplaintId = widget.complaintId;
    context.read<GetMessageCubit>().fetchMessages(
      complaintId: widget.complaintId,
    );
  }

  @override
  void dispose() {
    if (DiscussionCommunicationScreen.activeComplaintId == widget.complaintId) {
      DiscussionCommunicationScreen.activeComplaintId = null;
    }
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr('discussionCommunicationLbl'),

          style: TextStyle(fontSize: 18.sp(context)),
        ),
      ),

      body: Column(
        children: [
          _buildChatArea(),
          if (!context.read<UserDetailsCubit>().isSuperAdmin() && widget.status != StatusType.closed) _buildMessageInputSection(context),
        ],
      ),
    );
  }

  Container _buildMessageInputSection(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12.sp(context),
        vertical: 10.sp(context),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: CustomTextField(
              controller: _controller,
              fillColor: Theme.of(context).colorScheme.surface,
              borderType: CustomTextFormFieldBorder.outline,
              textColor: Theme.of(context).colorScheme.onSurface,
              hintText: context.tr('typeAMessageLbl'),
              borderColor: Theme.of(context).colorScheme.outline,
              borderRadius: 12.sp(context),
              contentPadding: EdgeInsets.symmetric(horizontal: 12.sp(context), vertical: 10.sp(context)),
            ),
          ),
          SizedBox(width: 8.sp(context)),

          BlocProvider(
            create: (context) => SendMessageCubit(),
            child: BlocConsumer<SendMessageCubit, SendMessageState>(
              listener: (context, state) {
                if (state is SendMessageSuccess) {
                  context.read<GetMessageCubit>().addMessageLocally(message: state.messageData);
                  _controller.clear();
                  _scrollToBottom();
                }
                if (state is SendMessageFailure) {
                  UiUtils.showCustomSnackBar(
                    context: context,
                    backgroundColor: Colors.red,
                    errorMessage: state.errorMessage,
                  );
                }
              },
              builder: (context, state) {
                return CustomButtonWidget(
                  height: 42.sp(context),
                  width: 90.sp(context),
                  isLoading: state is SendMessageProgress,
                  onTap: () {
                    if (_controller.text.isEmpty) {
                      UiUtils.showCustomSnackBar(
                        context: context,
                        backgroundColor: Colors.red,
                        errorMessage: context.trRead('pleaseEnterMessageLbl'),
                      );
                    } else {
                      context.read<SendMessageCubit>().sendMessage(
                        complaintId: widget.complaintId,
                        message: _controller.text,
                      );
                    }
                  },
                  text: context.tr('sendLbl'),
                  icon: Icons.send_rounded,
                  iconsize: 15.sp(context),
                  fontSize: 13.sp(context),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Expanded _buildChatArea() {
    return Expanded(
      child: BlocConsumer<GetMessageCubit, GetMessageState>(
        listener: (context, state) {
          if (state is GetMessageFetchSuccess) {
            _scrollToBottom();
          }
        },
        builder: (context, state) {
          if (state is GetMessageFetchProgress) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is GetMessageFetchFailure) {
            return Center(
              child: Text(
                state.errorMessage,
                style: TextStyle(color: Colors.red, fontSize: 13.sp(context)),
              ),
            );
          }

          if (state is GetMessageFetchSuccess) {
            if (state.messages.isEmpty) {
              return _buildEmptyState(context);
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<GetMessageCubit>().fetchMessages(
                  complaintId: widget.complaintId,
                );
              },
              child: ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 14.sp(context), vertical: 14.sp(context)),
                itemCount: state.messages.length,
                itemBuilder: (context, index) {
                  final item = state.messages[index];
                  return _buildChatBubble(context, item);
                },
              ),
            );
          }

          return _buildEmptyState(context);
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isSuperAdmin = context.read<UserDetailsCubit>().isSuperAdmin();
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_outlined,
            size: 32.sp(context),
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          SizedBox(height: 10.sp(context)),
          Text(
            (widget.status == StatusType.closed)
                ? context.tr('complaintClosedNoDiscussionHappenedLbl')
                : isSuperAdmin
                ? context.tr('noMessageLbl')
                : context.tr('noMessagesYetLbl'),

            style: TextStyle(
              fontSize: 14.sp(context),
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(BuildContext context, MessageModel message) {
    final isMine = message.isMine;
    final blueColor = Theme.of(context).colorScheme.primary;
    final primaryTextColor = Theme.of(context).colorScheme.onPrimary;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: 10.sp(context)),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 12.sp(context),
          vertical: 8.sp(context),
        ),
        decoration: BoxDecoration(
          color: isMine ? blueColor : primaryTextColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(isMine ? 12 : 2),
            bottomRight: Radius.circular(isMine ? 2 : 12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMine)
              Padding(
                padding: EdgeInsets.only(bottom: 2.sp(context)),
                child: Text(
                  message.userName,
                  style: TextStyle(
                    fontSize: 11.sp(context),
                    fontWeight: FontWeight.bold,
                    color: blueColor,
                  ),
                ),
              ),
            Text(
              message.message,
              style: TextStyle(
                fontSize: 15.sp(context),
                color: isMine ? primaryTextColor : Colors.black,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: 3.sp(context)),
            Text(
              message.createdAt,
              style: TextStyle(
                fontSize: 10.sp(context),
                color: isMine ? primaryTextColor.withValues(alpha: 0.7) : Colors.black.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
