import 'package:complain_management/cubit/public_config_cubit.dart';
import 'package:complain_management/localization/app_localization.dart';
import 'package:complain_management/localization/language_cubit.dart';
import 'package:complain_management/localization/localization_extension.dart';
import 'package:complain_management/model/language_model.dart';
import 'package:complain_management/routes/routes.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InitialLanguageSelectionScreen extends StatefulWidget {
  const InitialLanguageSelectionScreen({super.key});

  @override
  State<InitialLanguageSelectionScreen> createState() => _InitialLanguageSelectionScreenState();
  static Route<dynamic>? route(RouteSettings routeSettings) {
    return CupertinoPageRoute(builder: (_) => const InitialLanguageSelectionScreen());
  }
}

class _InitialLanguageSelectionScreenState extends State<InitialLanguageSelectionScreen> {
  //var currLang = '';
  late final ValueNotifier<String> _currLangNotifier;
  late final List<Language> _supportedLanguages;
  @override
  void initState() {
    //_supportedLanguages = context.read<LanguageCubit>().languageList;
_supportedLanguages =
    context.read<PublicConfigCubit>().languageList;
    final currentCode = context.read<AppLocalizationCubit>().state.languageCode;
    _currLangNotifier = ValueNotifier<String>(currentCode);
    super.initState();
  }

  @override
  void dispose() {
    _currLangNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppLocalizationCubit, AppLocalizationState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            title: Text(
              context.tr('selectLanguageLbl'),
              style: TextStyle(fontSize: context.sp(22), fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ValueListenableBuilder(
              valueListenable: _currLangNotifier,
              builder: (context, currLanguage, child) {
                return ListView.separated(
                  shrinkWrap: true,

                  itemBuilder: (context, i) {
                    final language = _supportedLanguages[i];

                    return Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.7)),
                        borderRadius: BorderRadius.circular(10),
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                      child: RadioGroup(
                        groupValue: currLanguage,
                        onChanged: (value) async {
                          if (value == null) return;

                          _currLangNotifier.value = value;

                          await context.read<AppLocalizationCubit>().changeLanguage(language.code);
                        },
                        child: RadioListTile<String>(
                          value: language.code,

                          title: Text(
                            language.name,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Theme.of(context).colorScheme.primary),
                          ),
                          activeColor: Theme.of(context).colorScheme.primary,
                          fillColor: WidgetStateProperty.all(Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (_, i) => SizedBox(height: context.sp(10)),
                  itemCount: _supportedLanguages.length,
                );
              },
            ),
          ),

          floatingActionButton: _confirmAndContinueButton,
        );
      },
    );
  }

  FloatingActionButton get _confirmAndContinueButton => FloatingActionButton(
    onPressed: () {
      final selectedLang = _currLangNotifier.value;
      if (selectedLang.isNotEmpty) {
        context.read<AppLocalizationCubit>().completeLanguageSelection();

        Navigator.of(context).pushReplacementNamed(Routes.loginScreen);
      }
    },
    backgroundColor: Theme.of(context).canvasColor,
    foregroundColor: Theme.of(context).primaryColor,
    child: const Icon(Icons.check),
  );
}
