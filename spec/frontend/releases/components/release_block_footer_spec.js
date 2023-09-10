import { GlLink, GlIcon } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import { cloneDeep } from 'lodash';
import { nextTick } from 'vue';
import originalOneReleaseQueryResponse from 'test_fixtures/graphql/releases/graphql/queries/one_release.query.graphql.json';
import { convertOneReleaseGraphQLResponse } from '~/releases/util';
import { RELEASED_AT_ASC, RELEASED_AT_DESC, CREATED_ASC, CREATED_DESC } from '~/releases/constants';
import { trimText } from 'helpers/text_helper';
import ReleaseBlockFooter from '~/releases/components/release_block_footer.vue';

// TODO: Encapsulate date helpers https://gitlab.com/gitlab-org/gitlab/-/issues/320883
const MONTHS_IN_MS = 1000 * 60 * 60 * 24 * 31;
const mockDateFutureOneMonth = new Date(new Date().getTime() + MONTHS_IN_MS);
const mockDatePastOneMonth = new Date(new Date().getTime() - MONTHS_IN_MS);
const mockDatePastTwoMonths = new Date(new Date().getTime() - 2 * MONTHS_IN_MS);

const originalRelease = convertOneReleaseGraphQLResponse(originalOneReleaseQueryResponse).data;

describe('Release block footer', () => {
  let wrapper;
  let release;

  const factory = async (props = {}) => {
    wrapper = mount(ReleaseBlockFooter, {
      propsData: {
        ...originalRelease,
        ...props,
      },
    });

    await nextTick();
  };

  beforeEach(() => {
    release = cloneDeep(originalRelease);
  });

  const commitInfoSection = () => wrapper.find('.js-commit-info');
  const commitInfoSectionLink = () => commitInfoSection().findComponent(GlLink);
  const tagInfoSection = () => wrapper.find('.js-tag-info');
  const tagInfoSectionLink = () => tagInfoSection().findComponent(GlLink);
  const authorDateInfoSection = () => wrapper.find('.js-author-date-info');

  describe('with all props provided', () => {
    beforeEach(() => factory());

    it('renders the commit icon', () => {
      const commitIcon = commitInfoSection().findComponent(GlIcon);

      expect(commitIcon.exists()).toBe(true);
      expect(commitIcon.props('name')).toBe('commit');
    });

    it('renders the commit SHA with a link', () => {
      const commitLink = commitInfoSectionLink();

      expect(commitLink.exists()).toBe(true);
      expect(commitLink.text()).toBe(release.commit.shortId);
      expect(commitLink.attributes('href')).toBe(release.commitPath);
    });

    it('renders the tag icon', () => {
      const commitIcon = tagInfoSection().findComponent(GlIcon);

      expect(commitIcon.exists()).toBe(true);
      expect(commitIcon.props('name')).toBe('tag');
    });

    it('renders the tag name with a link', () => {
      const commitLink = tagInfoSection().findComponent(GlLink);

      expect(commitLink.exists()).toBe(true);
      expect(commitLink.text()).toBe(release.tagName);
      expect(commitLink.attributes('href')).toBe(release.tagPath);
    });

    it('renders the author and creation time info', () => {
      expect(trimText(authorDateInfoSection().text())).toBe(
        `Created 1 year ago and released 1 year ago by ${release.author.username}`,
      );
    });

    describe('when the release created date and released date equal', () => {
      beforeEach(() => factory({ createdAt: mockDatePastOneMonth, releasedAt: mockDatePastOneMonth }));

      it('renders the created and released date only once', () => {
        expect(trimText(authorDateInfoSection().text())).toBe(
          `Created and released 1 month ago by ${release.author.username}`,
        );
      });
    });

    describe('when the release created date and released date differ', () => {
      describe('when the release released date is in the past', () => {
        beforeEach(() => factory({ createdAt: mockDatePastTwoMonths, releasedAt: mockDatePastOneMonth }));

        it('renders release created date and the released date in the past', () => {
          expect(trimText(authorDateInfoSection().text())).toBe(
            `Created 2 months ago and released 1 month ago by ${release.author.username}`,
          );
        });
      });
      describe('when the release released date is in the past, even before the created date', () => {
        beforeEach(() => factory({ createdAt: mockDatePastOneMonth, releasedAt: mockDatePastTwoMonths }));

        it('renders release created date and the released date in the past before the created date', () => {
          expect(trimText(authorDateInfoSection().text())).toBe(
            `Created 1 month ago and released 2 months ago by ${release.author.username}`,
          );
        });
      });

      describe('when the release released date is in the future', () => {
        beforeEach(() => factory({ createdAt: mockDatePastTwoMonths, releasedAt: mockDateFutureOneMonth }));

        it('renders release created date and the released date in the future', () => {
          expect(trimText(authorDateInfoSection().text())).toBe(
            `Created 2 months ago and will be released in 1 month by ${release.author.username}`,
          );
        });
      });
    });

    it("renders the author's avatar image", () => {
      const avatarImg = authorDateInfoSection().find('img');

      expect(avatarImg.exists()).toBe(true);
      expect(avatarImg.attributes('src')).toBe(release.author.avatarUrl);
    });

    it("renders a link to the author's profile", () => {
      const authorLink = authorDateInfoSection().findComponent(GlLink);

      expect(authorLink.exists()).toBe(true);
      expect(authorLink.attributes('href')).toBe(release.author.webUrl);
    });
  });


  describe('without any author info', () => {
    beforeEach(() => factory({ author: undefined }));

    it('renders the release created and released date without the author name', () => {
      expect(trimText(authorDateInfoSection().text())).toBe(`Created 1 year ago and released 1 year ago`);
    });
    it("does not render the author's avatar image", () => {
      const avatarImg = authorDateInfoSection().find('img');
      expect(avatarImg.exists()).toBe(false);
    });
    it("does not render a link to the author's profile", () => {
      const authorLink = authorDateInfoSection().findComponent(GlLink);
      expect(authorLink.exists()).toBe(false);
    });
  });

  describe('without a release released date', () => {
    beforeEach(() => factory({ releasedAt: undefined }));

    it('renders the release created date and released date as equal dates', () => {
      expect(trimText(authorDateInfoSection().text())).toBe(
        `Created and released 1 year ago by ${release.author.username}`,
      );
    });
  });

  describe('without any author info or a release released date', () => {
    beforeEach(() => factory({ author: undefined, releasedAt: undefined }));

    it('renders the release created date and released date as equal dates and without the author name', () => {
      expect(trimText(authorDateInfoSection().text())).toBe(
        `Created and released 1 year ago`,
      );
    });
  });

  describe('without any commit info', () => {
    beforeEach(() => factory({ commit: undefined }));

    it('does not render any commit info', () => {
      expect(commitInfoSection().exists()).toBe(false);
    });
  });

  describe('without a commit URL', () => {
    beforeEach(() => factory({ commitPath: undefined }));

    it('renders the commit SHA as plain text (instead of a link)', () => {
      expect(commitInfoSectionLink().exists()).toBe(false);
      expect(commitInfoSection().text()).toBe(release.commit.shortId);
    });
  });

  describe('without a tag name', () => {
    beforeEach(() => factory({ tagName: undefined }));

    it('does not render any tag info', () => {
      expect(tagInfoSection().exists()).toBe(false);
    });
  });

  describe('without a tag URL', () => {
    beforeEach(() => factory({ tagPath: undefined }));

    it('renders the tag name as plain text (instead of a link)', () => {
      expect(tagInfoSectionLink().exists()).toBe(false);
      expect(tagInfoSection().text()).toBe(release.tagName);
    });
  });
});
