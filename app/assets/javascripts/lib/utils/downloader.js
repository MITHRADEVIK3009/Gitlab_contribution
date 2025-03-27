/**
 * Helper function to trigger a download.
 *
 * - If the `fileName` is `_blank` it will open the file in a new tab.
 * - If `fileData` is provided, it will inline the content and use data URLs to
 *   download the file. In this case the `url` property will be ignored. Please
 *   note that `fileData` needs to be Base64 encoded.
 */
export default ({ fileName, url, fileData }) => {
  let href = url;

  if (fileData) {
    href = `data:text/plain;base64,${fileData}`;
  }

  const anchor = document.createElement('a');
  anchor.download = fileName;
  anchor.href = href;
  anchor.click();
};

export const downloadBlob = (reportData) => {
  const blob = new Blob([reportData], { type: 'application/json' });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = 'amazon_q_health_check_report.json';
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  URL.revokeObjectURL(url);
};
