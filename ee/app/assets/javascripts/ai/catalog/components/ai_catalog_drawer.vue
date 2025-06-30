<script>
import { GlButton, GlSkeletonLoader, GlLink, GlDrawer, GlTooltipDirective } from '@gitlab/ui';
import { s__, __ } from '~/locale';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import { DRAWER_Z_INDEX } from '~/lib/utils/constants';
import { getContentWrapperHeight } from '~/lib/utils/dom_utils';
import { getBaseURL } from '~/lib/utils/url_utility';
import { AI_CATALOG_AGENTS_SHOW_ROUTE } from '../router/constants';

export default {
  name: 'CatalogItemDrawer',
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  components: {
    GlButton,
    GlSkeletonLoader,
    GlLink,
    GlDrawer,
  },
  props: {
    activeItem: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      copyTooltipText: this.$options.i18n.copyTooltipText,
      isLoading: false,
    };
  },
  computed: {
    headerReference() {
      return this.activeItem.id && `catalog#${this.activeItem.id}`;
    },
    getDrawerHeight() {
      return `calc(${getContentWrapperHeight()} + var(--top-bar-height))`;
    },
    agentPath() {
      const id = this.formatId(this.activeItem.id);
      const route = this.$router.resolve({
        name: this.$options.showRoute,
        params: { id },
      });
      return `${getBaseURL()}${route.href}`;
    },
  },
  methods: {
    formatId(id) {
      return getIdFromGraphQLId(id);
    },
    handleCopyToClipboard() {
      this.copyTooltipText = this.$options.i18n.copiedTooltipText;
    },
  },
  i18n: {
    loading: __('Loading...'),
    copyTooltipText: s__('AICatalog|Copy item URL'),
    copiedTooltipText: __('Copied'),
    openTooltipText: s__('AICatalog|Open in full page'),
    closeDrawer: __('Close drawer'),
    catalogItem: s__('AICatalog|Catalog Item'),
    lastUpdated: __('Last updated'),
    available: __('Available'),
    createdBy: __('Created by'),
    system: __('System'),
    contentPlaceholder: s__('AICatalog|Content placeholder'),
  },
  DRAWER_Z_INDEX,
  showRoute: AI_CATALOG_AGENTS_SHOW_ROUTE,
};
</script>
<template>
  <gl-drawer
    open
    :z-index="$options.DRAWER_Z_INDEX"
    :header-height="getDrawerHeight"
    header-sticky
    class="gl-w-full gl-leading-reset lg:gl-w-[480px] xl:gl-w-[768px] min-[1440px]:gl-w-[912px]"
    @close="$emit('close-drawer')"
  >
    <template #title>
      <div class="gl-text gl-flex gl-w-full gl-items-center gl-gap-x-2 xl:gl-px-4">
        <gl-link
          :to="{ name: $options.showRoute, params: { id: formatId(activeItem.id) } }"
          class="gl-mr-2 gl-text-sm gl-font-bold gl-text-default"
        >
          {{ headerReference }}
        </gl-link>
        <gl-button
          v-gl-tooltip
          :title="copyTooltipText"
          category="tertiary"
          icon="link"
          size="small"
          :aria-label="copyTooltipText"
          :data-clipboard-text="agentPath"
          @click="handleCopyToClipboard"
        />
        <gl-button
          v-gl-tooltip
          :to="{ name: $options.showRoute, params: { id: formatId(activeItem.id) } }"
          :title="$options.i18n.openTooltipText"
          category="tertiary"
          icon="maximize"
          size="small"
          :aria-label="$options.i18n.openTooltipText"
        />
      </div>
    </template>
    <template #default>
      <div class="!gl-pt-0 xl:!gl-px-6">
        <section>
          <div>
            <div v-if="isLoading" class="gl-p-5 xl:gl-px-6">
              <gl-skeleton-loader />
            </div>
            <div v-else>
              <div class="gl-pt-5">
                <div class="gl-block gl-flex-row gl-items-start gl-gap-3 sm:!gl-flex">
                  <div class="gl-relative gl-z-2 gl-mb-1 gl-flex gl-min-w-0 gl-grow-2">
                    <div class="gl-mt-3 sm:!gl-hidden">
                      <h2 class="gl-heading-1 !gl-m-0 gl-w-full gl-wrap-anywhere">
                        <span>{{ activeItem.name || $options.i18n.loading }}</span>
                      </h2>
                    </div>
                  </div>
                </div>
                <div>
                  <h2
                    class="gl-heading-1 !gl-m-0 gl-mt-3 gl-hidden gl-w-full gl-wrap-anywhere sm:!gl-block"
                  >
                    <span>{{ activeItem.name || $options.i18n.loading }}</span>
                  </h2>
                </div>
              </div>
            </div>
          </div>
        </section>
      </div>
    </template>
  </gl-drawer>
</template>
