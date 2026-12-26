import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/helpers/constants.dart';
import '../../../../core/helpers/shared_pref_helper.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_fonts.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_common_app_bar.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../../data/models/sell_personal_car_request.dart';
import '../../helpers/sell_car_validators.dart';
import '../../manager/sell_car_cubit.dart';
import '../../manager/sell_car_state.dart';
import '../widgets/brand_picker_sheet.dart';
import '../widgets/car_images_picker.dart';
import '../widgets/sell_car_dialogs.dart';
import '../widgets/sell_form_field.dart';

/// Picks one photo from [source]; replaceable in tests.
typedef PickCarImage = Future<XFile?> Function(ImageSource source);

/// "Sell Personal Car" form (Five.pdf): photos, 12 fields, Sell Now.
class SellPersonalCarScreen extends StatefulWidget {
  const SellPersonalCarScreen({super.key, this.pickImage});

  /// Defaults to [ImagePicker].
  final PickCarImage? pickImage;

  /// Most photos one advertisement can carry.
  static const int maxImages = 5;

  @override
  State<SellPersonalCarScreen> createState() => _SellPersonalCarScreenState();
}

class _SellPersonalCarScreenState extends State<SellPersonalCarScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<XFile> _images = [];

  final _brand = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _kilometers = TextEditingController();
  final _transmission = TextEditingController();
  final _fuel = TextEditingController();
  final _color = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _city = TextEditingController();
  final _location = TextEditingController();
  final _phone = TextEditingController();

  late final List<TextEditingController> _controllers = [
    _brand,
    _model,
    _year,
    _kilometers,
    _transmission,
    _fuel,
    _color,
    _description,
    _price,
    _city,
    _location,
    _phone,
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _addImage() async {
    final source = await showImageSourceSheet(context);
    if (source == null) return;
    final pick =
        widget.pickImage ??
        (source) => ImagePicker().pickImage(
          source: source,
          imageQuality: 80,
          maxWidth: 1600,
        );
    final image = await pick(source);
    if (image == null || !mounted) return;
    setState(() => _images.add(image));
  }

  Future<void> _pickBrand() async {
    final brand = await showBrandPickerSheet(context, selected: _brand.text);
    if (brand != null) _brand.text = brand;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final fieldsValid = _formKey.currentState!.validate();
    if (_images.isEmpty) {
      SellCarDialogs.showFailure(context, "Please add at least one image");
      return;
    }
    if (!fieldsValid) return;

    context.read<SellCarCubit>().sellPersonalCar(
      SellPersonalCarRequest(
        brand: _brand.text.trim(),
        model: _model.text.trim(),
        year: int.parse(_year.text.trim()),
        kilometers: int.parse(_kilometers.text.trim()),
        transmissionType: _transmission.text.trim(),
        fuel: _fuel.text.trim(),
        color: _color.text.trim(),
        description: _description.text.trim(),
        price: int.parse(_price.text.trim()),
        city: _city.text.trim(),
        location: _location.text.trim(),
        phoneNumber: _phone.text.trim(),
        sellerEmail: SharedPrefHelper.getString(SharedPrefKeys.userEmail),
        imagePaths: [for (final image in _images) image.path],
      ),
    );
  }

  void _onStateChanged(BuildContext context, SellCarState<bool> state) {
    final navigator = Navigator.of(context);
    state.whenOrNull(
      loading: () => SellCarDialogs.showLoading(context),
      success: (_) {
        navigator.pop(); // loading
        navigator.pop(); // back to the Sell Car hub, as in the design
        SellCarDialogs.showSuccess(navigator.context);
      },
      failure: (error) {
        navigator.pop(); // loading
        SellCarDialogs.showFailure(
          context,
          error.message ?? "Something went wrong, please try again.",
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];

    return BlocListener<SellCarCubit, SellCarState<bool>>(
      listener: _onStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.mainBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              const CustomCommonAppBar(text: "Sell Personal Car"),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    keyboardDismissBehavior: .onDrag,
                    padding: .symmetric(horizontal: 18.w, vertical: 16.h),
                    children: [
                      Center(
                        child: Text(
                          "Enter Car Details",
                          style: AppFonts.font16DarkSemiBold,
                        ),
                      ),
                      verticalSpace(16),
                      const SellFormLabel("Car images"),
                      CarImagesPicker(
                        images: _images,
                        maxImages: SellPersonalCarScreen.maxImages,
                        onAdd: _addImage,
                        onRemove: (index) =>
                            setState(() => _images.removeAt(index)),
                      ),
                      verticalSpace(14),
                      SellFormField(
                        label: "Brand",
                        hintText: "Select brand",
                        iconAsset: "assets/svgs/car-brand.svg",
                        controller: _brand,
                        readOnly: true,
                        onTap: _pickBrand,
                        suffix: const Icon(
                          Icons.expand_circle_down_outlined,
                          color: AppColors.drawerColor,
                        ),
                        validator: SellCarValidators.required(
                          "Please select the brand.",
                        ),
                      ),
                      SellFormField(
                        label: "Model",
                        hintText: "Car model",
                        iconAsset: "assets/svgs/car-model.svg",
                        controller: _model,
                        validator: SellCarValidators.required(
                          "Please enter the model.",
                        ),
                      ),
                      SellFormField(
                        label: "Year",
                        hintText: "Year of car manufacture",
                        iconAsset: "assets/svgs/calendar.svg",
                        controller: _year,
                        keyboardType: .number,
                        inputFormatters: [
                          ...digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        validator: SellCarValidators.year,
                      ),
                      SellFormField(
                        label: "Kilometers",
                        hintText: "Number of kilometers car driven",
                        iconAsset: "assets/svgs/walk-car.svg",
                        controller: _kilometers,
                        keyboardType: .number,
                        inputFormatters: digitsOnly,
                        validator: SellCarValidators.kilometers,
                      ),
                      SellFormField(
                        label: "Transmission Type",
                        hintText: "Car transmission type",
                        iconAsset: "assets/svgs/transmission-type.svg",
                        controller: _transmission,
                        validator: SellCarValidators.required(
                          "Please enter the transmission type.",
                        ),
                      ),
                      SellFormField(
                        label: "Fuel",
                        hintText: "Car fuel",
                        iconAsset: "assets/svgs/Petrol-fuel.svg",
                        controller: _fuel,
                        validator: SellCarValidators.required(
                          "Please enter the fuel type.",
                        ),
                      ),
                      SellFormField(
                        label: "Color",
                        hintText: "Car color",
                        iconAsset: "assets/svgs/car-color.svg",
                        controller: _color,
                        validator: SellCarValidators.required(
                          "Please enter the color.",
                        ),
                      ),
                      SellFormField(
                        label: "Description",
                        hintText: "Description",
                        iconAsset: "assets/svgs/edit-pen.svg",
                        controller: _description,
                        keyboardType: .multiline,
                        maxLines: 4,
                        validator: SellCarValidators.required(
                          "Please describe the car.",
                        ),
                      ),
                      SellFormField(
                        label: "Price",
                        hintText: "Car price",
                        iconAsset: "assets/svgs/money.svg",
                        controller: _price,
                        keyboardType: .number,
                        inputFormatters: digitsOnly,
                        validator: SellCarValidators.price,
                      ),
                      SellFormField(
                        label: "City",
                        hintText: "Car city",
                        iconAsset: "assets/svgs/city.svg",
                        controller: _city,
                        validator: SellCarValidators.required(
                          "Please enter the city.",
                        ),
                      ),
                      SellFormField(
                        label: "Location",
                        hintText: "Car location",
                        iconAsset: "assets/svgs/location.svg",
                        controller: _location,
                        keyboardType: .url,
                        maxLines: 2,
                        validator: SellCarValidators.required(
                          "Please enter the location.",
                        ),
                      ),
                      SellFormField(
                        label: "Phone Number",
                        hintText: "Owner's mobile phone number",
                        iconAsset: "assets/svgs/call.svg",
                        controller: _phone,
                        fieldType: FieldType.phoneNumber,
                        inputFormatters: [
                          ...digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        validator: SellCarValidators.phone,
                      ),
                      verticalSpace(8),
                      CustomButton(text: "Sell Now", onPressed: _submit),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
