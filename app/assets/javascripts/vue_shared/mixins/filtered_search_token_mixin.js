/**
 * Mixin with
 */

import { getIdFromGraphQLId } from '~/graphql_shared/utils';

export default {
  methods: {
    displayValue(Entity, attribute) {
      const prefix = this.config.skipIdPrefix
        ? ''
        : `${this.getEntityIdProperty(Entity)}${this.$options.separator}`;
      return `${prefix}${Entity[attribute]}`;
    },
    getEntityIdProperty(Entity) {
      return getIdFromGraphQLId(Entity.id);
    },
  },
};
