class ServiceResult<T> {
  final T? data;
  final String? error;
  final bool fromCache;

  const ServiceResult({
    this.data,
    this.error,
    this.fromCache = false,
  });

  factory ServiceResult.success(
    T data, {
    bool fromCache = false,
  }) {
    return ServiceResult<T>(
      data: data,
      fromCache: fromCache,
    );
  }

  factory ServiceResult.failure(
    String error, {
    T? data,
    bool fromCache = false,
  }) {
    return ServiceResult<T>(
      data: data,
      error: error,
      fromCache: fromCache,
    );
  }

  bool get hasData => data != null;
}