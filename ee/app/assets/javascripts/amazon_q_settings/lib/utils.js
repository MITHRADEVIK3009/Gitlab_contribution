import { AMAZONQ_HEALTH_CHECK_CATEGORIES, HealthCheckStatus } from './constants';

export const probesByCategory = (steps) => {
  // 1. Filter categories to only keep ones that have matching probe keys
  const relevantCategories = AMAZONQ_HEALTH_CHECK_CATEGORIES.filter((category) =>
    category.values.some((value) => steps.some((step) => step.key === value)),
  );

  // 2. Map the filtered categories to include their matching steps
  const res = relevantCategories.map((category) => ({
    ...category,
    probes: steps
      .filter((step) => category.values.includes(step.key))
      .map((step) => ({
        name: step.key,
        status: step.value.status,
        message: step.value.message,
      })),
  }));

  return res;
};

export const computeSuccessState = (steps) => {
  if (steps.length === 0) {
    return HealthCheckStatus.FAILED;
  }

  const failed = steps.find((step) => step.value.status === HealthCheckStatus.FAILED);
  const error = steps.find((step) => step.value.status === HealthCheckStatus.ERROR);

  if (error) {
    return HealthCheckStatus.ERROR;
  }
  if (failed) {
    return HealthCheckStatus.FAILED;
  }
  return HealthCheckStatus.PASSED;
};
