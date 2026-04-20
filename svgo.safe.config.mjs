export default {
  multipass: true,
  js2svg: {
    pretty: false,
  },
  plugins: [
    "preset-default",
    "removeMetadata",
    "removeComments",
    "removeEditorsNSData",
    "removeDesc",
    {
      name: "cleanupIds",
      active: false,
    },
    {
      name: "removeViewBox",
      active: false,
    },
  ],
};
