import { mount } from '@vue/test-utils';
import { nextTick } from 'vue';
import WorkItemDetailScrollButton from '~/work_items/components/work_item_detail_scroll_button.vue';

describe('WorkItemDetailScrollButton', () => {
  let wrapper;

  beforeEach(() => {
    wrapper = mount(WorkItemDetailScrollButton);
  });

  it('show buttons when scrolling', async () => {
    window.dispatchEvent(new Event('scroll'));
    await nextTick();
    expect(wrapper.find('.scrollContainer').isVisible()).toBe(true);
  });

  it('store button visibility in localStorage', () => {
    wrapper.vm.scrollToTop();
    expect(localStorage.getItem('scrollButtonsVisible')).toBe('true');
  });

  it('scroll to top when "Up Arrow" button is clicked', async () => {
    const scrollToSpy = jest.spyOn(window, 'scrollTo').mockImplementation(() => {});
    await wrapper.find('#scrollToTopBtn').trigger('click');
    expect(scrollToSpy).toHaveBeenCalledWith({ top: 0, behavior: 'smooth' });
    scrollToSpy.mockRestore();
  });

  it('scroll to bottom when "Down Arrow" button is clicked', async () => {
    const scrollToSpy = jest.spyOn(window, 'scrollTo').mockImplementation(() => {});
    await wrapper.find('#scrollToBottomBtn').trigger('click');
    expect(scrollToSpy).toHaveBeenCalledWith({
      top: document.body.scrollHeight,
      behavior: 'smooth',
    });
  });

  it('buttons should not hide when mouse hovering on buttons', async () => {
    await wrapper.vm.handleMouseEnterTop();
    window.dispatchEvent(new Event('scroll'));
    await nextTick();
    expect(wrapper.vm.showButtons).toBe(true);
  });

  it('buttons should hide after timeout if mouse not hovering on buttons', async () => {
      jest.useFakeTimers();
    wrapper.vm.handleScroll();
    expect(setTimeout).toHaveBeenCalledTimes(1);
    expect(wrapper.vm.showButtons).toBe(true);
    jest.advanceTimersByTime(1300);
    expect(wrapper.vm.showButtons).toBe(false);
    expect(localStorage.getItem('scrollButtonsVisible')).toBeNull();
       jest.useRealTimers();
  });
});
