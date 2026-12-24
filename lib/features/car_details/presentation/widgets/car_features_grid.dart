import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../data/models/car_details_model.dart';

/// One cell of the "Car Features" grid.
class CarFeature {
  const CarFeature(this.label, this.value, this.iconAsset);

  final String label;
  final String? value;
  final String iconAsset;
}

/// Features shown for a car, in the design's order: 21 for new cars
/// (Two.pdf) and the short list for used cars / personal ads (Six.pdf).
List<CarFeature> carFeaturesFor(CarDetailsModel car) {
  const svg = "assets/svgs";
  final brand = CarFeature("Car Brand", car.brand, "$svg/car-brand.svg");
  final model = CarFeature("Car Model", car.model, "$svg/car-model.svg");
  final price = CarFeature("Price", car.price, "$svg/moneys.svg");
  final year = CarFeature(
    "Manufacture Year",
    car.manufactureYear,
    "$svg/calendar.svg",
  );
  final transmission = CarFeature(
    "Transmission Type",
    car.transmissionType,
    "$svg/transmission-type.svg",
  );
  final fuel = CarFeature("Car Fuel", car.fuelType, "$svg/car-fuel.svg");
  final color = CarFeature("Color", car.color, "$svg/car-color.svg");

  if (car.isUsed) {
    return [
      brand,
      model,
      price,
      year,
      CarFeature(
        "Driven Kilometers",
        car.drivenKilometers,
        "$svg/walk-car.svg",
      ),
      transmission,
      fuel,
      color,
    ];
  }

  return [
    brand,
    model,
    price,
    year,
    CarFeature("Liters/100 KM", car.litersPer100Km, "$svg/walk-car.svg"),
    transmission,
    CarFeature("Engine Capacity", car.engineCapacity, "$svg/car-engine.svg"),
    CarFeature("Max Speed", car.maxSpeed, "$svg/max-speed.svg"),
    fuel,
    CarFeature("Origin Country", car.originCountry, "$svg/country-flag.svg"),
    CarFeature(
      "Assembly Country",
      car.assemblyCountry,
      "$svg/country-of-assembly.svg",
    ),
    CarFeature("Horses Number", car.horsePower, "$svg/horse.svg"),
    CarFeature("Seat Numbers", car.seatsNumber, "$svg/seats-number.svg"),
    CarFeature(
      "Car Acceleration",
      car.acceleration,
      "$svg/car-acceleration.svg",
    ),
    CarFeature("Drivetrain", car.drivetrain, "$svg/car-traction1.svg"),
    CarFeature("Trunk Capacity", car.trunkCapacity, "$svg/trunk capacity.svg"),
    CarFeature(
      "Ground Clearance",
      car.groundClearance,
      "$svg/ground-clearance.svg",
    ),
    CarFeature("Overall Height", car.overallHeight, "$svg/Overall-height.svg"),
    CarFeature("Overall Length", car.overallLength, "$svg/Overall-length.svg"),
    CarFeature("Total Width", car.totalWidth, "$svg/ruler.svg"),
    color,
  ];
}

/// Three-column grid of [CarFeature] cells.
class CarFeaturesGrid extends StatelessWidget {
  const CarFeaturesGrid({super.key, required this.features});

  final List<CarFeature> features;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: .zero,
      itemCount: features.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
        mainAxisExtent: 118.h,
      ),
      itemBuilder: (context, index) =>
          _CarFeatureCell(feature: features[index]),
    );
  }
}

class _CarFeatureCell extends StatelessWidget {
  const _CarFeatureCell({required this.feature});

  final CarFeature feature;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .all(10.r),
      decoration: BoxDecoration(
        color: AppColors.secondaryGreyColor,
        borderRadius: .circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisAlignment: .center,
        children: [
          // Icon
          Container(
            width: 32.r,
            height: 32.r,
            decoration: const BoxDecoration(
              color: AppColors.whiteColor,
              shape: .circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                feature.iconAsset,
                width: 18.r,
                colorFilter: const .mode(AppColors.primaryColor, .srcIn),
              ),
            ),
          ),
          verticalSpace(8),
          // Label (shrinks instead of overflowing with large fonts)
          Flexible(
            child: Text(
              feature.label,
              maxLines: 2,
              overflow: .ellipsis,
              style: AppFonts.font12GreyRegular,
            ),
          ),
          verticalSpace(2),
          // Value
          Text(
            feature.value ?? "N/A",
            maxLines: 1,
            overflow: .ellipsis,
            style: AppFonts.font12DarkBold,
          ),
        ],
      ),
    );
  }
}
