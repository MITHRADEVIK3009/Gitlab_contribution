import path from 'node:path';
// Load CJS Javascript Webpack Config
import javascriptWebpackConfig from './webpack.config.js';
import MiniCssExtractPlugin from 'mini-css-extract-plugin';
import { resolveCompilationTargets, resolveLoadPaths } from '../scripts/frontend/compile_css.mjs'


import { IS_PRODUCTION, ROOT_PATH, WEBPACK_PUBLIC_PATH } from './webpack.constants.js';
import { Logger } from 'sass';
// We respect cssbundling-rails to output to `app/assets/builds`
// Sprockets will postprocess .css files to resolve url() assets
const WEBPACK_CSS_OUTPUT_PATH = path.join(ROOT_PATH, 'app/assets/builds');
const WEBPACK_CSS_PUBLIC_PATH = '/assets/';
const TARGETS = resolveCompilationTargets()

// TODO: relative dot @imports might not be working
// TODO: partial imports might not be working
// TODO: validate node_modules `@` imports are working
export default [
  // javascriptWebpackConfig,
  // Compile CSS
  // TODO: conditionally add if `USE_NEW_CSS_PIPELINE` is set
  {
    mode: IS_PRODUCTION ? 'production' : 'development',

    context: ROOT_PATH,
    // Webpack v5 is nice
    // https://webpack.js.org/configuration/entry-context/#output-filename
    entry: Object.fromEntries(Object.entries(TARGETS).map(([entry, dest]) => [path.relative(WEBPACK_CSS_OUTPUT_PATH, dest), entry])),

    output: {
      // filename: '[name].output.css',
      // chunkFilename: '[name].chunk.[chunkhash].output.css',
      path: WEBPACK_CSS_OUTPUT_PATH,
      publicPath: WEBPACK_CSS_PUBLIC_PATH,
    },

    plugins: [new MiniCssExtractPlugin({
      filename: '[name]',
      chunkFilename: '[name].chunk.[chunkhash].css',
    })],

    module: {
      rules: [
        {
          // Use Asset Modules in Webpack v5
          // https://webpack.js.org/guides/asset-modules/
          test: /\.s[ac]ss$/i,
          sideEffects: true,
          use: [
            MiniCssExtractPlugin.loader,
            {
              loader: "css-loader",
              options: {
                url: false
              }
            },

            // Compiles Sass to CSS
            {
              loader: "sass-loader",
              options: {
                // sourceMap: true,
                // Disable Webpack ~ node_modules importing, rely on load paths
                // webpackImporter: false,
                sassOptions: {
                  includePaths: resolveLoadPaths(),
                  // Webpack defaults to `compressed` when NODE_ENV=production
                  style: 'expanded',
                  logger: Logger.silent
                },
              }
            }
          ],
        },
      ],
    },
  }
];
