<script>
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import {
  getParameterByName,
  updateHistory,
  removeParams,
  setUrlParams,
} from '~/lib/utils/url_utility';
import aiCatalogAgentsQuery from '../graphql/ai_catalog_agents.query.graphql';
import { AI_CATALOG_AGENTS_SHOW_ROUTE, AI_CATALOG_SHOW_QUERY_PARAM } from '../router/constants';
import CatalogItemDrawer from '../components/ai_catalog_drawer.vue';
import AiCatalogList from '../components/ai_catalog_list.vue';

export default {
  name: 'AiCatalogAgents',
  components: {
    CatalogItemDrawer,
    AiCatalogList,
  },
  apollo: {
    aiCatalogAgents: {
      query: aiCatalogAgentsQuery,
      update: (data) => data.aiCatalogAgents.nodes,
    },
  },
  data() {
    return {
      aiCatalogAgents: [],
      activeItem: null,
    };
  },
  computed: {
    isLoading() {
      return this.$apollo.queries.aiCatalogAgents.loading;
    },
  },

  created() {
    this.checkDrawerParams();
    if (typeof window !== 'undefined') {
      window.addEventListener('popstate', this.checkDrawerParams);
    }
  },
  beforeDestroy() {
    if (typeof window !== 'undefined') {
      window.removeEventListener('popstate', this.checkDrawerParams);
    }
  },
  methods: {
    formatId(id) {
      return getIdFromGraphQLId(id);
    },
    openDrawer(urlAgentId) {
      this.activeItem = this.getAgentFromId(urlAgentId);
      updateHistory({
        url: setUrlParams({ [AI_CATALOG_SHOW_QUERY_PARAM]: this.formatId(urlAgentId) }),
      });
    },
    closeDrawer() {
      this.activeItem = null;
      const queryParam = getParameterByName(AI_CATALOG_SHOW_QUERY_PARAM);
      if (queryParam) {
        updateHistory({
          url: removeParams([AI_CATALOG_SHOW_QUERY_PARAM]),
        });
      }
    },
    checkDrawerParams() {
      const urlAgentId = getParameterByName(AI_CATALOG_SHOW_QUERY_PARAM);
      if (urlAgentId) {
        this.activeItem = this.getAgentFromId(urlAgentId);
      } else {
        this.activeItem = null;
      }
    },
    getAgentFromId(id) {
      if (!id) return null;
      return this.aiCatalogAgents.find((agent) => agent.id?.toString() === id.toString()) || null;
    },
  },
  showRoute: AI_CATALOG_AGENTS_SHOW_ROUTE,
};
</script>

<template>
  <div>
    <ai-catalog-list :is-loading="isLoading" :items="aiCatalogAgents" @select-agent="openDrawer" />
    <catalog-item-drawer v-if="activeItem" :active-item="activeItem" @close-drawer="closeDrawer" />
  </div>
</template>
