import { GlAvatar, GlAvatarLink } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import { getLocationHash } from '~/lib/utils/url_utility';
import toast from '~/vue_shared/plugins/global_toast';
import NoteHeader from '~/notes/components/note_header.vue';
import TimelineEntryItem from '~/vue_shared/components/notes/timeline_entry_item.vue';
import DiscussionNote from 'ee/compliance_violations/components/discussion_note.vue';

jest.mock('~/lib/utils/url_utility', () => ({
  getLocationHash: jest.fn(),
}));
jest.mock('~/vue_shared/plugins/global_toast');

describe('DiscussionNote', () => {
  let wrapper;

  const mockNote = {
    id: 'gid://gitlab/Note/123',
    author: {
      id: 'gid://gitlab/User/456',
      name: 'John Doe',
      username: 'johndoe',
      avatarUrl: 'https://example.com/avatar.jpg',
      webUrl: 'https://example.com/johndoe',
    },
    bodyHtml: '<p>This is a discussion note</p>',
    createdAt: '2023-01-01T00:00:00Z',
  };

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(DiscussionNote, {
      propsData: {
        note: mockNote,
        ...props,
      },
    });
  };

  const findTimelineEntryItem = () => wrapper.findComponent(TimelineEntryItem);
  const findAvatar = () => wrapper.findComponent(GlAvatar);
  const findAvatarLink = () => wrapper.findComponent(GlAvatarLink);
  const findNoteHeader = () => wrapper.findComponent(NoteHeader);
  const findNoteBody = () => wrapper.find('.note-body');
  const findNoteText = () => wrapper.find('.note-text');
  const findActionsDropdown = () => wrapper.findByTestId('note-actions-dropdown');
  const findCopyLinkAction = () => wrapper.findByTestId('copy-link-action');
  const findDeleteNoteAction = () => wrapper.findByTestId('delete-note-action');

  beforeEach(() => {
    getLocationHash.mockReturnValue('');
    toast.mockClear();
  });

  describe('rendering', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders TimelineEntryItem with correct props', () => {
      const timelineItem = findTimelineEntryItem();

      expect(timelineItem.exists()).toBe(true);
      expect(timelineItem.attributes('id')).toBe('note_123');
      expect(timelineItem.classes()).toContain('note');
      expect(timelineItem.classes()).toContain('note-wrapper');
      expect(timelineItem.classes()).toContain('note-comment');
    });

    it('renders avatar with correct props', () => {
      const avatar = findAvatar();

      expect(avatar.exists()).toBe(true);
      expect(avatar.props()).toMatchObject({
        src: mockNote.author.avatarUrl,
        entityName: mockNote.author.username,
        alt: mockNote.author.name,
        size: 32,
      });
    });

    it('renders avatar link with correct props', () => {
      const avatarLink = findAvatarLink();

      expect(avatarLink.exists()).toBe(true);
      expect(avatarLink.attributes('href')).toBe(mockNote.author.webUrl);
      expect(avatarLink.attributes('data-user-id')).toBe('456');
      expect(avatarLink.attributes('data-username')).toBe(mockNote.author.username);
      expect(avatarLink.classes()).toContain('js-user-link');
    });

    it('renders note header with correct props', () => {
      const noteHeader = findNoteHeader();

      expect(noteHeader.exists()).toBe(true);
      expect(noteHeader.props()).toMatchObject({
        author: mockNote.author,
        createdAt: mockNote.createdAt,
        noteId: 123,
        noteUrl: '#note_123',
      });
    });

    it('renders note body with HTML content', () => {
      const noteText = findNoteText();

      expect(noteText.exists()).toBe(true);
      expect(noteText.html()).toContain('<p>This is a discussion note</p>');
      expect(noteText.classes()).toContain('note-text');
      expect(noteText.classes()).toContain('md');
    });

    it('renders actions dropdown with correct props', () => {
      const dropdown = findActionsDropdown();

      expect(dropdown.exists()).toBe(true);
      expect(dropdown.props()).toMatchObject({
        icon: 'ellipsis_v',
        textSrOnly: true,
        placement: 'bottom-end',
        category: 'tertiary',
        noCaret: true,
      });
      expect(dropdown.attributes('title')).toBe('More actions');
    });

    it('renders copy link action', () => {
      const copyAction = findCopyLinkAction();

      expect(copyAction.exists()).toBe(true);
    });

    it('renders delete note action', () => {
      const deleteAction = findDeleteNoteAction();

      expect(deleteAction.exists()).toBe(true);
      expect(deleteAction.props('variant')).toBe('danger');
    });

    it('has correct timeline structure', () => {
      expect(wrapper.find('.timeline-avatar').exists()).toBe(true);
      expect(wrapper.find('.timeline-content').exists()).toBe(true);
      expect(wrapper.find('[data-testid="note-wrapper"]').exists()).toBe(true);
      expect(wrapper.find('.note-header').exists()).toBe(true);
      expect(wrapper.find('.note-actions').exists()).toBe(true);
      expect(findNoteBody().exists()).toBe(true);
      expect(wrapper.find('.timeline-discussion-body').exists()).toBe(true);
    });
  });

  describe('note targeting', () => {
    beforeEach(() => {
      getLocationHash.mockReturnValue('note_123');
      createComponent();
    });

    it('applies target class when note is targeted', () => {
      expect(findTimelineEntryItem().classes()).toContain('target');
    });
  });

  describe('computed properties', () => {
    beforeEach(() => {
      createComponent();
    });

    it('computes noteId correctly', () => {
      expect(wrapper.vm.noteId).toBe(123);
    });

    it('computes authorId correctly', () => {
      expect(wrapper.vm.authorId).toBe(456);
    });

    it('computes noteAnchorId correctly', () => {
      expect(wrapper.vm.noteAnchorId).toBe('note_123');
    });

    it('computes noteUrl correctly', () => {
      expect(wrapper.vm.noteUrl).toBe('#note_123');
    });

    it('computes author correctly', () => {
      expect(wrapper.vm.author).toEqual(mockNote.author);
    });

    it('computes entryClass correctly for normal note', () => {
      const expectedClasses = {
        'note note-wrapper note-comment': true,
        target: false,
      };

      expect(wrapper.vm.entryClass).toEqual(expectedClasses);
    });

    it('computes entryClass correctly for targeted note', () => {
      getLocationHash.mockReturnValue('note_123');
      createComponent();

      const expectedClasses = {
        'note note-wrapper note-comment': true,
        target: true,
      };

      expect(wrapper.vm.entryClass).toEqual(expectedClasses);
    });
  });

  describe('note actions', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders actions dropdown with correct structure', () => {
      const dropdown = findActionsDropdown();
      const copyAction = findCopyLinkAction();
      const deleteAction = findDeleteNoteAction();

      expect(dropdown.exists()).toBe(true);
      expect(copyAction.exists()).toBe(true);
      expect(deleteAction.exists()).toBe(true);
    });

    it('has copyNoteLink method', () => {
      expect(typeof wrapper.vm.copyNoteLink).toBe('function');
    });

    it('has deleteNote method', () => {
      expect(typeof wrapper.vm.deleteNote).toBe('function');
    });

    it('computes fullNoteUrl correctly', () => {
      delete window.location;
      window.location = { href: 'https://example.com/compliance/violations/123' };

      expect(wrapper.vm.fullNoteUrl).toBe('https://example.com/compliance/violations/123#note_123');
    });
  });

  describe('edge cases', () => {
    it('handles missing author gracefully', () => {
      createComponent({
        note: {
          ...mockNote,
          author: null,
        },
      });

      expect(wrapper.vm.author).toEqual({});
      expect(wrapper.vm.authorId).toBeNull();
    });

    it('handles empty bodyHtml', () => {
      createComponent({
        note: {
          ...mockNote,
          bodyHtml: '',
        },
      });

      const noteText = findNoteText();
      expect(noteText.exists()).toBe(true);
      expect(noteText.text()).toBe('');
    });

    it('handles complex HTML in bodyHtml', () => {
      const complexHtml =
        '<div><p>Complex <strong>HTML</strong> with <a href="#">links</a></p><ul><li>List item</li></ul></div>';

      createComponent({
        note: {
          ...mockNote,
          bodyHtml: complexHtml,
        },
      });

      const noteText = findNoteText();
      expect(noteText.text()).toContain('Complex HTML with links');
      expect(noteText.text()).toContain('List item');
    });
  });

  describe('GraphQL ID handling', () => {
    it('correctly extracts numeric ID from GraphQL ID', () => {
      createComponent();

      expect(getIdFromGraphQLId(mockNote.id)).toBe(123);
      expect(getIdFromGraphQLId(mockNote.author.id)).toBe(456);
    });

    it('handles malformed GraphQL IDs', () => {
      createComponent({
        note: {
          ...mockNote,
          id: 'invalid-id',
          author: {
            ...mockNote.author,
            id: 'invalid-author-id',
          },
        },
      });

      expect(() => wrapper.vm.noteId).not.toThrow();
      expect(() => wrapper.vm.authorId).not.toThrow();
    });
  });
});
