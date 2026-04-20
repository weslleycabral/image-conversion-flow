export default {
  multipass: true,
  floatPrecision: 2,
  js2svg: {
    pretty: false,
  },
  plugins: [
    "preset-default",
    "removeMetadata",
    "removeComments",
    "removeEditorsNSData",
    "removeDesc",
    "removeTitle",
    "removeDimensions",
    {
      name: "cleanupIds",
      params: {
        remove: true,
        minify: true,
        force: true,
      },
    },
    {
      name: "convertPathData",
      params: {
        floatPrecision: 2,
      },
    },
    {
      name: "convertTransform",
      params: {
        floatPrecision: 2,
      },
    },
  ],
};
