import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/slot_selection_controller.dart';

class SlotSelectionView extends BaseView<SlotSelectionController> {
  const SlotSelectionView({super.key});

  @override
  String get title => 'select_slot'.tr;

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      return ListView(
        padding: EdgeInsets.all(AppDimens.padding16),
        children: [
          Text(
            'select_slot'.tr,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: AppDimens.spaceSmall),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: controller.slots.map((slot) {
              return ChoiceChip(
                label: Text(slot),
                selected: controller.selectedSlot.value == slot,
                onSelected: (_) => controller.selectedSlot.value = slot,
              );
            }).toList(),
          ),
          SizedBox(height: AppDimens.spaceLarge),
          Text(
            'select_professional'.tr,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: AppDimens.spaceSmall),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text('any_available'.tr),
                selected: controller.selectedWorker.value == null,
                onSelected: (_) => controller.selectedWorker.value = null,
              ),
              ...controller.workers.map(
                (w) => ChoiceChip(
                  label: Text(w.name),
                  selected: controller.selectedWorker.value?.id == w.id,
                  onSelected: (_) => controller.selectedWorker.value = w,
                ),
              ),
            ],
          ),
          SizedBox(height: AppDimens.spaceLarge),
          TextField(
            controller: controller.instructionsController,
            maxLines: 3,
            decoration: InputDecoration(labelText: 'special_instructions'.tr),
          ),
          SizedBox(height: AppDimens.spaceLarge),
          ElevatedButton(
            onPressed: controller.selectedSlot.value == null
                ? null
                : controller.proceedToSummary,
            child: Text('proceed'.tr),
          ),
        ],
      );
    });
  }
}
