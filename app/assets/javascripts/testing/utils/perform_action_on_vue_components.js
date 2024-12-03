const fs = require('fs').promises;
const path = require('path');

const CODEBASE_DIRECTORY = path.resolve('../gitlab-development-kit/gitlab/');

// Helper function to determine if a directory should be skipped
const shouldSkipDirectory = (dirName) =>
  ['node_modules', 'vendor', 'tmp', 'storybook', 'spec', 'public'].includes(dirName);

// Utility function to perform an action on each Vue component file
async function performActionOnAllVueComponents(callback, directory = CODEBASE_DIRECTORY) {
  const directoriesToProcess = [directory];

  while (directoriesToProcess.length > 0) {
    const currentDirectory = directoriesToProcess.pop();

    try {
      const files = await fs.readdir(currentDirectory);

      for (const file of files) {
        const filePath = path.join(currentDirectory, file);

        // Skip specific directories
        if (shouldSkipDirectory(file)) {
          continue;
        }

        try {
          const stats = await fs.lstat(filePath);

          // Resolve symbolic links
          let resolvedPath = filePath;
          if (stats.isSymbolicLink()) {
            resolvedPath = await fs.realpath(filePath);
            try {
              await fs.access(resolvedPath);
            } catch {
              console.warn(`[VueComponents] Skipping broken symlink: ${resolvedPath}`);
              continue;
            }
          }

          // Process directories and Vue files
          if ((await fs.stat(resolvedPath)).isDirectory()) {
            directoriesToProcess.push(resolvedPath);
          } else if (path.extname(file) === '.vue') {
            await callback({ filePath: resolvedPath, directory: currentDirectory });
          }
        } catch (err) {
          if (err.code === 'ENOENT') {
            console.warn(`[VueComponents] File not found: ${filePath}`);
          } else {
            console.error(`[VueComponents] Error processing file: ${filePath}`, err);
          }
        }
      }
    } catch (err) {
      console.error(`[VueComponents] Error reading directory: ${currentDirectory}`, err);
    }
  }
}

module.exports = {
  performActionOnAllVueComponents,
};
