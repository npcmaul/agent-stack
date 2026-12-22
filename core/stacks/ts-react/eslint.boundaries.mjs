// Day-1 Hard Constraints Starter for TypeScript / React (agent-stack v3.1 - @swe branch)
// Actionable errors force root-cause fixes instead of suppressions or imperative hacks.
// Pair with root DESIGN.md, `strict: true` tsconfig, fast-check, and agent-browser CLI verification.

export default [
  {
    files: ["src/**/*.{ts,tsx,js,jsx}"],
    rules: {
      "no-restricted-syntax": [
        "error",
        {
          selector:
            "CallExpression[callee.name='useEffect'], CallExpression[callee.property.name='useEffect']",
          message:
            "Actionable fix: Do not call useEffect in product code. Derive state during render, move side effects to event handlers, or encapsulate inside an approved framework hook.",
        },
        {
          selector:
            "CallExpression[callee.name='setTimeout'], CallExpression[callee.property.name='setTimeout']",
          message:
            "Actionable fix: Avoid imperative setTimeout hacks to paper over state timing issues. Model explicit state transitions or await deterministic events instead.",
        },
        {
          selector:
            "CallExpression[callee.name='requestAnimationFrame'], CallExpression[callee.property.name='requestAnimationFrame']",
          message:
            "Actionable fix: Avoid imperative requestAnimationFrame patches in product components. Use motion/react (LazyMotion) or declarative CSS transitions instead.",
        },
      ],
      "no-restricted-imports": [
        "error",
        {
          patterns: [
            {
              group: ["**/server/*", "**/main/*", "../server/*", "../main/*"],
              message:
                "Actionable fix: Keep runtime boundaries physically separated. Never import server/main-process modules into UI/renderer code.",
            },
          ],
        },
      ],
    },
  },
];
