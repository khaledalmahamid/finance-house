import 'package:equatable/equatable.dart';

/// Stores the current connectivity state.
class ConnectivityState extends Equatable {
  final bool isOnline;

  const ConnectivityState({required this.isOnline});

  const ConnectivityState.online() : isOnline = true;

  ConnectivityState copyWith({bool? isOnline}) {
    return ConnectivityState(isOnline: isOnline ?? this.isOnline);
  }

  @override
  List<Object> get props => [isOnline];
}
