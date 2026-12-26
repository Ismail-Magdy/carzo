import 'package:carzo/core/helpers/extensions.dart';
import 'package:carzo/core/widgets/custom_car_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/constants.dart';
import '../../../../core/routes/routes.dart';
import '../../data/models/search_car_model.dart';

class SearchResultsGridView extends StatelessWidget {
  const SearchResultsGridView({super.key, required this.cars});

  final List<SearchCarModel> cars;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: cars.length,
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: .onDrag,
      // Bottom padding keeps the last row clear of the floating nav bar.
      padding: .only(top: 10.h, bottom: 110.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: MediaQuery.sizeOf(context).height * 0.28,
      ),
      itemBuilder: (_, index) {
        final car = cars[index];
        return CustomCarCard(
          image: car.image ?? "",
          title: car.carName ?? "Unknown",
          // The design shows the car's condition with the status icon.
          type: car.condition ?? "N/A",
          typeIconAsset: "assets/svgs/car_status.svg",
          condition: car.condition,
          location: car.dealershipName ?? "Unknown",
          price: car.price?.toString() ?? "N/A",
          itemId: car.carId?.toString() ?? "",
          status: car.status,
          onTap: () {
            carDetailsStatus = car.status ?? "New";
            carDetailsId = car.carId.toString();
            context.pushNamed(Routes.carDetailsScreen);
          },
        );
      },
    );
  }
}
