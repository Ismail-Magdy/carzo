import 'package:carzo/features/car_details/data/models/car_details_model.dart';
import 'package:carzo/features/car_details/manager/car_details_cubit.dart';
import 'package:carzo/features/car_details/manager/car_details_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'car_details_test_data.dart';

void main() {
  test('starts idle', () {
    final cubit = CarDetailsCubit(FakeCarDetailsRepo(successResult({})));
    expect(cubit.state, const CarDetailsState<CarDetailsModel>.idle());
  });

  test('emits loading then success with the car', () async {
    final repo = FakeCarDetailsRepo(successResult(newCarJson));
    final cubit = CarDetailsCubit(repo);
    final states = <CarDetailsState<CarDetailsModel>>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.emitCarDetails('12');
    await pumpEventQueue();

    expect(repo.requestedIds, ['12']);
    expect(states.first, const CarDetailsState<CarDetailsModel>.loading());
    states.last.maybeWhen(
      success: (car) => expect(car.carName, 'Tesla Model S'),
      orElse: () => fail('expected success, got ${states.last}'),
    );
    await sub.cancel();
    await cubit.close();
  });

  test('emits loading then failure with the API message', () async {
    final cubit = CarDetailsCubit(
      FakeCarDetailsRepo(failureResult('notFoundError')),
    );
    final states = <CarDetailsState<CarDetailsModel>>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.emitCarDetails('999');
    await pumpEventQueue();

    expect(states.first, const CarDetailsState<CarDetailsModel>.loading());
    states.last.maybeWhen(
      failure: (error) => expect(error.message, 'notFoundError'),
      orElse: () => fail('expected failure, got ${states.last}'),
    );
    await sub.cancel();
    await cubit.close();
  });
}
