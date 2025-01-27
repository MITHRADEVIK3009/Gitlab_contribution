<script>
import {
  GlBadge,
  GlLoadingIcon,
  GlTable,
  GlTooltipDirective,
  GlButton,
  GlModalDirective,
  GlIcon,
} from '@gitlab/ui';
// eslint-disable-next-line no-restricted-imports
import { mapActions, mapState } from 'vuex';
import Sortable from 'sortablejs';
import { __, s__ } from '~/locale';
import toast from '~/vue_shared/plugins/global_toast';
import { GROUP_BADGE, PROJECT_BADGE } from '../constants';
import Badge from './badge.vue';

export default {
  name: 'BadgeList',
  components: {
    Badge,
    GlBadge,
    GlLoadingIcon,
    GlTable,
    GlButton,
    GlIcon,
  },
  directives: {
    GlModal: GlModalDirective,
    GlTooltip: GlTooltipDirective,
  },
  i18n: {
    edit: __('Edit'),
    delete: __('Delete'),
    emptyGroupMessage: s__('Badges|This group has no badges. Add an existing badge or create one.'),
    emptyProjectMessage: s__('Badges|This project has no badges. Start by adding a new badge.'),
    successReorderMessage: s__('Badges|Badges reordered.'),
    failedReorderMessage: s__('Badges|Failed to reorder badges. Please try again.'),
  },
  data() {
    return {
      orderBeforeDragging: [],
    };
  },
  computed: {
    ...mapState(['badges', 'isLoading', 'kind']),
    isGroupBadge() {
      return this.kind === GROUP_BADGE;
    },
    emptyMessage() {
      return this.isGroupBadge
        ? this.$options.i18n.emptyGroupMessage
        : this.$options.i18n.emptyProjectMessage;
    },
    fields() {
      return [
        {
          key: 'name',
          label: __('Name'),
          tdClass: '!gl-align-middle gl-relative',
        },
        {
          key: 'badge',
          label: __('Badge'),
          tdClass: '!gl-align-middle',
        },
        {
          key: 'url',
          label: __('URL'),
          tdClass: '!gl-align-middle',
        },
        {
          key: 'actions',
          label: __('Actions'),
          thAlignRight: true,
          tdClass: 'gl-text-right',
        },
      ];
    },
    hasOrderChanged() {
      const currentOrder = this.sortable.toArray();
      if (currentOrder.length !== this.orderBeforeDragging.length) return true;
      return currentOrder.some((item, index) => item !== this.orderBeforeDragging[index]);
    },
  },
  mounted() {
    this.sortable = Sortable.create(this.getTableBodyElement(), {
      ghostClass: 'ghost-badge',
      handle: '.badge-drag-handle',
      onStart: (event) => {
        this.orderBeforeDragging = this.sortable.toArray();
        event.target.classList.add('dragging');
      },
      onEnd: this.reordered,
    });
  },
  methods: {
    ...mapActions(['editBadge', 'updateBadgeInModal', 'reorderBadges']),
    badgeKindText(item) {
      if (item.kind === PROJECT_BADGE) {
        return s__('Badges|Project Badge');
      }

      return s__('Badges|Group Badge');
    },
    canEditBadge(item) {
      return item.kind === this.kind;
    },
    reordered(event) {
      event.target.classList.remove('dragging');

      if (!this.hasOrderChanged) return;

      const tableRows = this.getTableBodyElement().querySelectorAll('tr');
      const badgeIds = Array.from(tableRows).map(({ dataset }) => dataset.id);

      this.reorderBadges({ badgeIds })
        .then(() => {
          toast(this.$options.i18n.successReorderMessage);
        })
        .catch(() => {
          this.sortable.sort(this.orderBeforeDragging);
          toast(this.$options.i18n.failedReorderMessage);
        });
    },
    getTableBodyElement() {
      return this.$refs.table.$el.querySelector('tbody');
    },
    getTableBodyRowAttr(item) {
      return { 'data-id': item?.id };
    },
  },
};
</script>

<template>
  <div data-testid="badge-list-content">
    <gl-table
      ref="table"
      :empty-text="emptyMessage"
      :fields="fields"
      :items="badges"
      :tbody-tr-attr="getTableBodyRowAttr"
      primary-key="id"
      stacked="md"
      show-empty
      class="b-table-fixed settings-badges-list"
      data-testid="badge-list"
    >
      <template #cell(name)="{ item }">
        <span
          class="gl-absolute -gl-left-7 gl-bottom-0 gl-top-0 gl-flex gl-w-7 gl-items-center gl-justify-center"
        >
          <gl-icon name="grip" variant="subtle" class="badge-drag-handle gl-cursor-grab" />
        </span>
        <label v-gl-tooltip class="label-bold str-truncated mb-0" :title="item.name">{{
          item.name
        }}</label>
        <gl-badge>{{ badgeKindText(item) }}</gl-badge>
      </template>

      <template #cell(badge)="{ item }">
        <div class="overflow-hidden">
          <badge :image-url="item.renderedImageUrl" :link-url="item.renderedLinkUrl" />
        </div>
      </template>

      <template #cell(url)="{ item }">
        <span v-gl-tooltip :title="item.linkUrl" class="str-truncated">
          {{ item.linkUrl }}
        </span>
      </template>

      <template #cell(actions)="{ item }">
        <div
          v-if="canEditBadge(item)"
          class="table-action-buttons gl-flex gl-justify-end gl-gap-2"
          data-testid="badge-actions"
        >
          <gl-button
            v-gl-tooltip
            :disabled="item.isDeleting"
            category="tertiary"
            icon="pencil"
            size="medium"
            :title="$options.i18n.edit"
            :aria-label="$options.i18n.edit"
            data-testid="edit-badge-button"
            @click="editBadge(item)"
          />
          <gl-button
            v-gl-tooltip
            v-gl-modal.delete-badge-modal
            :disabled="item.isDeleting"
            category="tertiary"
            icon="remove"
            size="medium"
            :title="$options.i18n.delete"
            :aria-label="$options.i18n.delete"
            data-testid="delete-badge"
            @click="updateBadgeInModal(item)"
          />
          <gl-loading-icon v-show="item.isDeleting" size="sm" :inline="true" />
        </div>
      </template>
    </gl-table>

    <gl-loading-icon v-if="isLoading" size="md" class="gl-pb-5" />
  </div>
</template>
