import 'package:carzo/core/helpers/extensions.dart';
import 'package:carzo/core/widgets/custom_car_card.dart';
import 'package:carzo/features/recommend_for_you/data/models/all_cars_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/constants.dart';
import '../../../../core/routes/routes.dart';

/// Showroom's cars, as a sliver so it scrolls under the header.
class ShowroomCarsGridView extends StatelessWidget {
  const ShowroomCarsGridView({super.key, required this.cars});

  final List<AllCarsModel> cars;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: .only(top: 14.h, bottom: 20.h),
      sliver: SliverGrid.builder(
        itemCount: cars.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: MediaQuery.sizeOf(context).height * 0.28,
        ),
        itemBuilder: (_, index) {
          final car = cars[index];
          final image = car.url
              ?.map((u) => u.url)
              .whereType<String>()
              .firstOrNull;
          return CustomCarCard(
            image: image ?? "",
            title: car.carName ?? "Unknown",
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
      ),
    );
  }
}
