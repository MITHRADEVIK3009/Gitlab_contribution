<script>
import { GlTooltipDirective, GlLink, GlIcon } from '@gitlab/ui';
import { __, sprintf } from '~/locale';
import UserAvatarLink from '~/vue_shared/components/user_avatar/user_avatar_link.vue';
import timeagoMixin from '~/vue_shared/mixins/timeago';
import { RELEASED_AT_ASC, RELEASED_AT_DESC } from '~/releases/constants';

export default {
  name: 'ReleaseBlockFooter',
  components: {
    GlIcon,
    GlLink,
    UserAvatarLink,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [timeagoMixin],
  props: {
    commit: {
      type: Object,
      required: false,
      default: null,
    },
    commitPath: {
      type: String,
      required: false,
      default: '',
    },
    tagName: {
      type: String,
      required: false,
      default: '',
    },
    tagPath: {
      type: String,
      required: false,
      default: '',
    },
    author: {
      type: Object,
      required: false,
      default: null,
    },
    releasedAt: {
      type: Date,
      required: false,
      default: null,
    },
    createdAt: {
      type: Date,
      required: false,
      default: null,
    },
    sort: {
      type: String,
      required: false,
      default: '',
    },
  },
  computed: {
    createdAtTimeAgo() {
      return this.timeFormatted(this.createdAt);
    },
    releasedAtTimeAgo() {
      return this.timeFormatted(this.releasedAt);
    },
    releasedAtEqualsCreatedAt() {
      return this.releasedAt === null || this.createdAt.getTime() == this.releasedAt.getTime();
    },
    createdAtDescription() {
      return this.releasedAtEqualsCreatedAt ? __('Created and released') : __('Created');
    },
    releasedAtDescription() {
      const now = new Date();
      const isFuture = now < new Date(this.releasedAt);
      return isFuture ? __('and will be released') : __('and released');
    },
    userImageAltDescription() {
      return this.author && this.author.username
        ? sprintf(__("%{username}'s avatar"), { username: this.author.username })
        : null;
    }
  },
};
</script>
<template>
  <div>
    <div
      v-if="commit"
      class="gl-float-left gl-mr-5 gl-display-flex gl-align-items-center js-commit-info"
    >
      <gl-icon ref="commitIcon" name="commit" class="gl-mr-2" />
      <div v-gl-tooltip.bottom :title="commit.title">
        <gl-link v-if="commitPath" :href="commitPath">
          {{ commit.shortId }}
        </gl-link>
        <span v-else>{{ commit.shortId }}</span>
      </div>
    </div>

    <div
      v-if="tagName"
      class="gl-float-left gl-mr-5 gl-display-flex gl-align-items-center js-tag-info"
    >
      <gl-icon name="tag" class="gl-mr-2" />
      <div v-gl-tooltip.bottom :title="__('Tag')">
        <gl-link v-if="tagPath" :href="tagPath">
          {{ tagName }}
        </gl-link>
        <span v-else>{{ tagName }}</span>
      </div>
    </div>

    <div
      v-if="createdAt || releasedAt || author"
      class="gl-float-left gl-display-flex gl-align-items-center js-author-date-info"
    >
      <span class="gl-text-secondary">{{ createdAtDescription }}&nbsp;</span>
      <template v-if="createdAt">
        <span
          v-gl-tooltip.bottom
          :title="tooltipTitle(createdAt)"
          class="gl-text-secondary gl-flex-shrink-0"
        >
          {{ createdAtTimeAgo }}&nbsp;
        </span>
      </template>

      <template v-if="releasedAt && !releasedAtEqualsCreatedAt">
        <span class="gl-text-secondary">{{ releasedAtDescription }}&nbsp; </span>
        <span
          v-gl-tooltip.bottom
          :title="tooltipTitle(releasedAt)"
          class="gl-text-secondary gl-flex-shrink-0"
        >
          {{ releasedAtTimeAgo }}&nbsp;
        </span>
      </template>

      <div v-if="author" class="gl-display-flex">
        <span class="gl-text-secondary">{{ __('by') }}&nbsp;</span>
        <user-avatar-link
          class="gl-my-n1 gl-display-flex"
          :link-href="author.webUrl"
          :img-src="author.avatarUrl"
          :img-alt="userImageAltDescription"
          :img-size="24"
          :tooltip-text="author.username"
          tooltip-placement="bottom"
        />
      </div>
    </div>
  </div>
</template>
