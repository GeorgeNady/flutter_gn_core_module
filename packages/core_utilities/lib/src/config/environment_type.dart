/// Standard deployment environment tiers.
enum EnvironmentType {
  dev,
  staging,
  uat,
  production;

  bool get isProduction => this == EnvironmentType.production;

  bool get isDebugFriendly =>
      this == EnvironmentType.dev || this == EnvironmentType.staging;
}
