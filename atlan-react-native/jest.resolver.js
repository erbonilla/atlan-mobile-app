const resolveWorklets = require('react-native-worklets/jest/resolver');

// Reanimated 4.7 throws in Node when it starts as it would on a phone, so it
// starts from its web file instead.
module.exports = (request, options) => {
  const startsReanimated =
    request === './initializers' && /react-native-reanimated/.test(options.basedir);
  return resolveWorklets(request, {
    ...options,
    extensions: startsReanimated
      ? options.extensions.filter((extension) => !extension.includes('native'))
      : options.extensions,
  });
};
