// const fs = require('fs');
// const path = require('path');

// Read the JSON file
const jsonFilePath = path.join(__dirname, 'vue_shared_mock_props.json');
const jsonData = JSON.parse(fs.readFileSync(jsonFilePath, 'utf8'));

// Function to count properties in an object
const countProps = (obj) => Object.keys(obj || {}).length;

// Reduce to ensure only one instance per componentName remains
const componentData = jsonData.reduce((acc, item) => {
  const existing = acc[item.componentName];
  const currentPropsCount = countProps(item.props);
  const existingPropsCount = existing ? countProps(existing.props) : 0;

  if (!existing || currentPropsCount > existingPropsCount) {
    acc[item.componentName] = {
      props: item.props,
      url: item.url,
    };
  }

  return acc;
}, {});

// Generate the JavaScript file content
const outputContent = `/* eslint-disable @gitlab/require-i18n-strings */

const mockProps = ${JSON.stringify(componentData, null, 2)};

export default mockProps;
`;

// Write the output to a new file
const outputFilePath = path.join(__dirname, 'mock_props.js');
fs.writeFileSync(outputFilePath, outputContent);

console.log('mock_props.js has been generated successfully.');
