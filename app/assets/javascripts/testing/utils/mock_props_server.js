const express = require('express');
const cors = require('cors');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = 3000;
const filename = path.join(__dirname, 'data', 'vue_shared_mock_props.json');

// Middleware
app.use(cors()); // Enable CORS for all origins
app.use(express.json()); // Parse JSON request bodies

// In-memory storage
let mockProps = [];

// Load existing data into memory when the server starts
if (fs.existsSync(filename)) {
  try {
    const data = fs.readFileSync(filename, 'utf-8');
    mockProps = JSON.parse(data);
  } catch (err) {
    console.error('[MockPropsServer] Error reading existing file:', err);
    mockProps = [];
  }
} else {
  console.log(`[MockPropsServer] File ${filename} not found. Creating a new one.`);
  fs.mkdirSync(path.dirname(filename), { recursive: true }); // Ensure directory exists
  fs.writeFileSync(filename, '[]', 'utf-8'); // Initialize with an empty array
}

// Save data to file
const saveDataToFile = () => {
  try {
    fs.writeFileSync(filename, JSON.stringify(mockProps, null, 2), 'utf-8');
    console.log('[MockPropsServer] Mock props saved to file.');
  } catch (err) {
    console.error('[MockPropsServer] Error writing to file:', err);
  }
};

// Endpoint to record mock props
app.post('/record-mock-props', (req, res) => {
  console.log('[MockPropsServer] Received POST request:', req.body);

  const { componentName, props, provide, url } = req.body;

  // Validate required fields
  if (!componentName || !url) {
    return res.status(400).json({ error: 'Missing required fields: componentName or url' });
  }

  // Sanitize and construct new entry
  const sanitizedProvide = typeof provide === 'object' && provide !== null ? provide : {};
  const newMockPropsData = {
    componentName,
    props,
    provide: sanitizedProvide,
    url,
    recordedAt: new Date().toISOString(),
  };

  // Add the new entry to in-memory storage
  mockProps.push(newMockPropsData);
  console.log('[MockPropsServer] Mock props recorded:', newMockPropsData);

  res.json({ message: 'Mock props recorded successfully' });
});

// Periodic save every 20 seconds
setInterval(() => {
  console.log('[MockPropsServer] Periodic save triggered.');
  saveDataToFile();
}, 20000);

// Graceful shutdown
const handleShutdown = (signal) => {
  console.log(`[MockPropsServer] ${signal} received. Saving data and shutting down...`);
  saveDataToFile();
  process.exit(0);
};

process.on('SIGINT', () => handleShutdown('SIGINT'));
process.on('SIGTERM', () => handleShutdown('SIGTERM'));

// Start the server
app.listen(PORT, () => {
  console.log(`[MockPropsServer] Server is running at http://localhost:${PORT}`);
});
