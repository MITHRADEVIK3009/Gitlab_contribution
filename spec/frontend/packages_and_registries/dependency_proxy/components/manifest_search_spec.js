import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

import ManifestSearchAndSort from '~/packages_and_registries/dependency_proxy/components/manifest_search.vue';

describe('ManifestSearchAndSort.vue', () => {
    let wrapper;
    const getSearchBox = () => wrapper.findByTestId('manifest-search-box');
    const getSortDropdown = () => wrapper.findByTestId('manifest-sort-direction');
    function createComponent(props) {
        return shallowMountExtended(ManifestSearchAndSort, {
            propsData: {
                sort: 'CREATED_ASC',
                fileName: 'hello',
                ...props
            }
        })
    }
    it('emits search event when search box value changes', async () => {
        wrapper = createComponent();
        const searchBox = getSearchBox();
        await searchBox.vm.$emit('input', 'test');
        expect(wrapper.emitted('search')).toEqual([['test']]);
    });

    describe('sort emit', () => {
        describe.each([
            { testId: 'created-sort-item', prefix: 'CREATED' },
            { testId: 'version-sort-item', prefix: 'VERSION' },
            { testId: 'name-sort-item', prefix: 'NAME' }
        ])('sort option is clicked', ({ testId, prefix }) => {
            it(`emits ${prefix}_ASC when ${testId} is clicked and current sort direction is ASC`, () => {
                wrapper = createComponent({
                    sort: 'CREATED_ASC'
                });
                const option = wrapper.findByTestId(testId);
                option.trigger('click');
                expect(wrapper.emitted('sort')).toEqual([[`${prefix}_ASC`]]);
            });

            it(`emits ${prefix}_DESC when ${testId} is clicked and current sort direction is DESC`, () => {
                wrapper = createComponent({
                    sort: 'CREATED_DESC'
                });
                const option = wrapper.findByTestId(testId);
                option.trigger('click');
                expect(wrapper.emitted('sort')).toEqual([[`${prefix}_DESC`]]);
            });
        });

        it.each([
            ['CREATED_ASC', 'CREATED_DESC', true],
            ['CREATED_DESC', 'CREATED_ASC', false]
        ])('sort emits %s when initialSort is %s and sortDirectionChange emits %s', (expected, initial, emit) => {
            wrapper = createComponent({
                sort: initial
            });
            const sort = getSortDropdown();
            sort.vm.$emit('sortDirectionChange', emit);
            expect(wrapper.emitted('sort')).toEqual([[expected]]);
        });
    });

    describe.each([
        { sortPrefix: 'CREATED', text: ManifestSearchAndSort.i18n.cached },
        { sortPrefix: 'VERSION',  text: ManifestSearchAndSort.i18n.version },
        { sortPrefix: 'NAME', text: ManifestSearchAndSort.i18n.name }
    ])('sort dropdown bindings', ({ sortPrefix, text }) => {
        describe(`sort value is: ${sortPrefix}_ASC`, () => {
            beforeEach(() => {
                wrapper = createComponent({
                    sort: `${sortPrefix}_ASC`
                });
            });
            it(`binds isAscending to true`, () => {
                expect(getSortDropdown().props().isAscending).toEqual(true);
            });
            it(`sets dropdown text to ${text}`, () => {
                expect(getSortDropdown().props().text).toEqual(text);
            });
        });

        describe(`sort value is: ${sortPrefix}_DESC`, () => {
            beforeEach(() => {
                wrapper = createComponent({
                    sort: `${sortPrefix}_DESC`
                });
            });
            it(`binds isAscending to false`, () => {
                expect(getSortDropdown().props().isAscending).toEqual(false);
            });
            it(`sets dropdown text to ${text}`, () => {
                expect(getSortDropdown().props().text).toEqual(text);
            });
        });
    });

    describe('search box bindings', () => {
        it('binds value to fileName prop', () => {
            wrapper = createComponent({
                fileName: 'myFileName'
            });
            expect(getSearchBox().props().value).toEqual('myFileName');
        });

        it('binds correct placeholder', () => {
            wrapper = createComponent();
            expect(getSearchBox().props().placeholder).toEqual(ManifestSearchAndSort.i18n.searchPlaceHolder);
        });

        it('binds correct debounce', () => {
            wrapper = createComponent();
            expect(getSearchBox().props().debounce).toEqual(wrapper.vm.$data.debounce);
        });
    });
});
