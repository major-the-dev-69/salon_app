import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../components/app_scaffold.dart';
import 'base_controller.dart';

abstract class BaseView<T extends BaseController> extends GetView<T> {
  const BaseView({super.key});

  String? get title => null;
  bool get showAppBar => true;
  List<Widget>? get actions => null;
  Widget? get leading => null;
  Widget? get bottomNavigationBar => null;
  Widget? get floatingActionButton => null;

  Widget buildBody(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: title,
      isOnDashboard: !showAppBar,
      actions: actions,
      leading: leading,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body: buildBody(context),
    );
  }

}
