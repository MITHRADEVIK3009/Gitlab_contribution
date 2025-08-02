export const mockGraphQLResponse = {
  data: {
    project: {
      jobs: {
        nodes: [
          { refName: 'main' },
          { refName: 'feature-x' },
          { refName: 'release' },
          { refName: 'main' },
          { refName: null },
        ],
      },
    },
  },
};
