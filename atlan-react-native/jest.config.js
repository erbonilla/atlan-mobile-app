// The club's own time zone, so no result depends on the machine that runs the tests.
process.env.TZ = 'America/Costa_Rica';

/** @type {import('jest').Config} */
module.exports = {
  preset: 'jest-expo',
  resolver: './jest.resolver.js',
  setupFiles: ['./jest.setup.js'],
  // The first test in a file also compiles the whole app, which is slow on a busy machine.
  testTimeout: 60000,
  moduleNameMapper: { '^@/(.*)$': '<rootDir>/src/$1' },
};
