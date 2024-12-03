// Function to sanitize props: limit object depth and array size
function sanitizeProps(data, maxDepth = 3, maxArrayItems = 2, currentDepth = 0) {
  if (currentDepth >= maxDepth || typeof data !== 'object' || data === null) {
    return Array.isArray(data) ? [] : {}; // Return an empty array or object
  }

  if (Array.isArray(data)) {
    return data
      .slice(0, maxArrayItems) // Limit array size
      .map((item) => sanitizeProps(item, maxDepth, maxArrayItems, currentDepth + 1));
  }

  const sanitizedObject = {};
  for (const [key, value] of Object.entries(data)) {
    sanitizedObject[key] = sanitizeProps(value, maxDepth, maxArrayItems, currentDepth + 1);
  }

  return sanitizedObject;
}

// Retrieve injected values from a Vue component
function getInjectedValues(component) {
  const injectedValues = {};
  const injectOptions = component.$options.inject;

  if (!injectOptions) {
    console.warn('[recordMockProps] No injections found for this component.');
    return injectedValues;
  }

  Object.keys(injectOptions).forEach((key) => {
    injectedValues[key] = component[key];
  });

  return injectedValues;
}

// Record mock props and send them to a mock props server
export default function recordMockProps(component) {
  if (!component) {
    console.error('[recordMockProps] Component is missing.');
    return;
  }

  const componentName = component.$options.name || 'UnknownComponent';
  const props = sanitizeProps(component.$props); // Deep copy and sanitize props
  const injectedValues = getInjectedValues(component);
  const provide = sanitizeProps(injectedValues);
  const url = typeof window !== 'undefined' ? window.location.href : 'Unknown URL';

  const mockPropDetails = {
    componentName,
    props,
    provide,
    url,
    recordedAt: new Date().toISOString(),
  };

  console.log(`[recordMockProps] Recording: ${componentName} at ${url}`);

  // Send data to the mock props server
  fetch('http://localhost:3000/record-mock-props', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(mockPropDetails),
  })
    .then((response) => {
      if (!response.ok) {
        console.error(
          `[recordMockProps] Failed to send mock props: ${response.status} ${response.statusText}`,
        );
      } else {
        console.log('[recordMockProps] Mock props recorded successfully.');
      }
    })
    .catch((error) => {
      console.error('[recordMockProps] Error sending mock props:', error);
    });
}
