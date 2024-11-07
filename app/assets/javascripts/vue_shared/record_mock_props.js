export default function recordMockProps(component, url) {
  const componentName = component.$options.name;
  const propsCopy = JSON.parse(JSON.stringify(component.$props));

  // Define the mock prop details
  const mockPropDetails = {
    componentName,
    props: propsCopy,
    url,
  };

  // Send data to the server
  fetch('http://localhost:3000/record-mock-props', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(mockPropDetails),
  })
    .then((response) => {
      if (!response.ok) {
        throw new Error('Failed to send mock props');
      }
      return response.json();
    })
    .then((data) => {
      console.log('Mock props recorded successfully:', data);
    })
    .catch((error) => {
      console.error('Error sending mock props:', error);
    });
}
