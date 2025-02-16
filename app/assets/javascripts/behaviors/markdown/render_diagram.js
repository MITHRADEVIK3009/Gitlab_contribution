/**
 * Adds "Copy to clipboard" button to Kroki and PlantUML diagrams.
 *
 * @param {Array<Element>} els - Array of Kroki and PlantUML `<a>` elements
 */
export function renderDiagram(els) {
  els.forEach((el) => {
    // Skip this diagram if it's already been wrapped.
    const parentEl = el.parentElement;
    if (parentEl && parentEl.classList.contains('diagram-wrapper')) return;

    const wrapperEl = document.createElement('div');
    wrapperEl.classList.add('gl-relative', 'diagram-wrapper');
    el.replaceWith(wrapperEl);
    wrapperEl.appendChild(el);
    wrapperEl.insertBefore(document.createElement('copy-code'), el);
  });
}
