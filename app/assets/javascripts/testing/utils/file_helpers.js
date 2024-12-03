const fs = require('fs').promises;
const path = require('path');

// Recursively adds `recordMockProps` to all Vue component files in a directory
async function addRecordMockPropsToComponents(directoryPath) {
  const files = await fs.readdir(directoryPath);

  for (const file of files) {
    const filePath = path.join(directoryPath, file);
    const stats = await fs.lstat(filePath);

    if (stats.isDirectory()) {
      // Recursively process subdirectories
      await addRecordMockPropsToComponents(filePath);
    } else if (path.extname(file) === '.vue') {
      let fileContent = await fs.readFile(filePath, 'utf-8');

      // Calculate relative path from the current file to the `record_mock_props.js`
      const pathParts = filePath.split(path.sep);
      const vueSharedIndex = pathParts.indexOf('vue_shared');
      const numberOfFoldersBack = vueSharedIndex !== -1 ? pathParts.length - vueSharedIndex - 1 : 0;
      const relativePath = '../'.repeat(numberOfFoldersBack - 1) + 'record_mock_props';

      const importStatement = `import recordMockProps from '${relativePath}';\n`;

      // Check and inject `recordMockProps`
      if (!fileContent.includes('recordMockProps(this);')) {
        fileContent = injectImportStatement(fileContent, importStatement);
        fileContent = injectMountedMethod(fileContent);
        await fs.writeFile(filePath, fileContent);
        console.log(`[FileHelpers] Updated ${filePath} with recordMockProps.`);
      }
    }
  }
}

// Recursively removes `recordMockProps` from all Vue component files in a directory
async function removeRecordMockPropsFromComponents(directoryPath) {
  const files = await fs.readdir(directoryPath);

  for (const file of files) {
    const filePath = path.join(directoryPath, file);
    const stats = await fs.lstat(filePath);

    if (stats.isDirectory()) {
      // Recursively process subdirectories
      await removeRecordMockPropsFromComponents(filePath);
    } else if (path.extname(file) === '.vue') {
      let fileContent = await fs.readFile(filePath, 'utf-8');

      // Step 1: Remove import statement
      const importRegex = /\nimport recordMockProps from '.*record_mock_props';\n/;
      fileContent = fileContent.replace(importRegex, '');

      // Step 2: Remove or clean the `mounted` method
      fileContent = cleanMountedMethod(fileContent);

      // Step 3: Fix empty export blocks
      const emptyExportRegex = /^export default {\n};/gm;
      fileContent = fileContent.replace(emptyExportRegex, 'export default {};');

      await fs.writeFile(filePath, fileContent);
      console.log(`[FileHelpers] Cleaned ${filePath}.`);
    }
  }
}

// Inject the import statement for `recordMockProps`
function injectImportStatement(fileContent, importStatement) {
  const scriptTagIndex = fileContent.indexOf('<script>');
  const scriptEndTagIndex = fileContent.indexOf('</script>');

  if (
    scriptTagIndex !== -1 &&
    !fileContent.slice(scriptTagIndex, scriptEndTagIndex).includes(importStatement)
  ) {
    return (
      fileContent.slice(0, scriptTagIndex + 8) +
      '\n' +
      importStatement +
      fileContent.slice(scriptTagIndex + 8)
    );
  }
  return fileContent;
}

// Inject the `mounted` method if it does not already exist
function injectMountedMethod(fileContent) {
  const mountedIndex = fileContent.indexOf('mounted() {');
  if (mountedIndex !== -1) {
    const methodBodyStartIndex = fileContent.indexOf('{', mountedIndex) + 1;
    const methodEndIndex = fileContent.indexOf('}', mountedIndex);
    if (!fileContent.slice(mountedIndex, methodEndIndex).includes('recordMockProps(this);')) {
      return (
        fileContent.slice(0, methodBodyStartIndex) +
        '\n    recordMockProps(this);\n' +
        fileContent.slice(methodBodyStartIndex)
      );
    }
  } else {
    const nameIndex = fileContent.indexOf('name:');
    if (nameIndex !== -1) {
      const nextCommaIndex = fileContent.indexOf(',', nameIndex);
      const insertPosition = nextCommaIndex + 1;
      const mountedMethod = `\n  mounted() {\n    recordMockProps(this);\n  },`;
      return (
        fileContent.slice(0, insertPosition) + mountedMethod + fileContent.slice(insertPosition)
      );
    }
  }
  return fileContent;
}

// Clean the `mounted` method by removing the `recordMockProps` call or the entire method if empty
function cleanMountedMethod(fileContent) {
  const mountedMatch = fileContent.match(/^\s*(?:async\s+)?mounted\(\) {/m);
  if (mountedMatch) {
    const mountedIndex = mountedMatch.index;
    const methodBodyStartIndex = fileContent.indexOf('{', mountedIndex) + 1;
    const methodEndIndex = fileContent.indexOf('}', mountedIndex);
    const methodBody = fileContent.slice(methodBodyStartIndex, methodEndIndex).trim();

    if (methodBody === 'recordMockProps(this);') {
      const mountedMethodRegex = /^\s*mounted\(\) {\n\s*recordMockProps\(this\);\n\s*},\n?/m;
      return fileContent.replace(mountedMethodRegex, '');
    }
    return fileContent.replace(/^\s+recordMockProps\(this\);\n+/gm, '');
  }
  return fileContent;
}

module.exports = {
  addRecordMockPropsToComponents,
  removeRecordMockPropsFromComponents,
};
