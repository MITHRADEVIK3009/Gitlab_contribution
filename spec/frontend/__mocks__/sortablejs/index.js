const Sortablejs = jest.createMockFromModule('sortablejs');

Sortablejs.create = jest.fn(() => ({ destroy: () => {} }));

export default Sortablejs;
export const Sortable = Sortablejs;
export class MultiDrag {}
