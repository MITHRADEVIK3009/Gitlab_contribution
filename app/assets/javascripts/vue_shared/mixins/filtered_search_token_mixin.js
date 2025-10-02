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
    getValue(entity, attribute) {
      return entity[attribute];
    },
  },
  props: {
    config: {
      type: Object,
      required: true,
    },
    value: {
      type: Object,
      required: true,
    },
    active: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      entities: this.config[this.initialField] || [],
      loading: false,
    };
  },
  computed: {
    defaultEntities() {
      return this.config[this.defaultField] || [];
    },
  },
};
