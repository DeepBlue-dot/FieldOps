class ApiResponse<T> {
  const ApiResponse({required this.data, this.message});

  final T data;
  final String? message;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return ApiResponse(
      data: fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String?,
    );
  }
}

class ApiListResponse<T> {
  const ApiListResponse({required this.data});
  final T data;

  factory ApiListResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return ApiListResponse(data: fromJson(json['data'] as Map<String, dynamic>));
  }
}
