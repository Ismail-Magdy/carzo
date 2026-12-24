import 'package:carzo/core/routes/routes.dart';
import 'package:carzo/features/service_companies/data/models/company_type.dart';

/// One card of Our Services (Two.pdf) and the screen it opens.
class OurService {
  const OurService({
    required this.title,
    required this.imageAsset,
    required this.route,
    this.arguments,
  });

  final String title;
  final String imageAsset;
  final String route;
  final Object? arguments;

  /// The seven services, in the design's order.
  static const List<OurService> all = [
    OurService(
      title: "New Cars",
      imageAsset: "assets/images/photos/new-cars-image.png",
      route: Routes.newCarsScreen,
    ),
    OurService(
      title: "Used Cars",
      imageAsset: "assets/images/photos/used-car.png",
      route: Routes.usedCarsScreen,
    ),
    OurService(
      title: "Sell Car",
      imageAsset: "assets/images/photos/sell-car.png",
      route: Routes.sellCarScreen,
    ),
    OurService(
      title: "Car\nShowrooms",
      imageAsset: "assets/images/photos/carn-showrooms.png",
      route: Routes.carShowroomsScreen,
    ),
    OurService(
      title: "Insurance\nCompanies",
      imageAsset: "assets/images/photos/insurancen-companies.png",
      route: Routes.serviceCompaniesScreen,
      arguments: CompanyType.insurance,
    ),
    OurService(
      title: "Maintenance\nCompanies",
      imageAsset: "assets/images/photos/maintenance-companies.png",
      route: Routes.serviceCompaniesScreen,
      arguments: CompanyType.maintenance,
    ),
    OurService(
      title: "Rescue\nCompanies",
      imageAsset: "assets/images/photos/rescue-companies.png",
      route: Routes.serviceCompaniesScreen,
      arguments: CompanyType.rescue,
    ),
  ];
}
