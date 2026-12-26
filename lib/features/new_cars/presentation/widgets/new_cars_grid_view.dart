import 'package:carzo/core/helpers/extensions.dart';
import 'package:carzo/core/widgets/custom_car_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/constants.dart';
import '../../../../core/routes/routes.dart';
import '../../data/models/new_car_model.dart';

class NewCarsGridView extends StatelessWidget {
  const NewCarsGridView({super.key, required this.newCars});

  final List<NewCarModel> newCars;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: newCars.length,
      physics: const BouncingScrollPhysics(),
      padding: .only(bottom: 12.h, top: 10.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: MediaQuery.sizeOf(context).height * 0.28,
      ),
      itemBuilder: (_, index) {
        final car = newCars[index];
        return CustomCarCard(
          image: car.firstImage ?? "",
          title: car.carName ?? "Unknown",
          // The design shows a star rating here ("N/A" when unrated).
          type: car.rating ?? "N/A",
          typeIconAsset: "assets/svgs/star.svg",
          condition: car.condition ?? "New",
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
