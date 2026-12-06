module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    // 2 = error (blocks commit), 1 = warning, 0 = disabled
    'type-enum': [
      2,
      'always',
      ['feat', 'fix', 'chore', 'docs', 'refactor', 'style', 'test', 'perf', 'ci', 'build', 'revert'],
    ],
    'subject-case': [2, 'never', ['start-case', 'pascal-case', 'upper-case']], // Enforce lowercase subject
    'subject-empty': [2, 'never'], // Require a commit subject
    'type-empty': [2, 'never'], // Require a commit type
    'header-max-length': [2, 'always', 72], // Block headers longer than 72 characters
    // Uncomment the line below if you ALWAYS want to require a scope, e.g., feat(auth): ...
    // 'scope-empty': [2, 'never'], 
  },
};

