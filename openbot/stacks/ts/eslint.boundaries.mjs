// Day-1 Hard Constraints Starter for TypeScript / React (agent-stack v2.2 / Inverse Pyramid Layer 2-3)
// Actionable error messages direct agents to fix root causes instead of adding suppressions or imperative hacks.
// Pair with `strict: true` in tsconfig.json, `fast-check` property-based tests, and `docs/FEATURE_MAP.md`.

export default [
  {
    files: ["src/**/*.{ts,tsx,js,jsx}"],
    rules: {
      "no-restricted-syntax": [
        "error",
        {
          selector: "CallExpression[callee.name='useEffect']",
          message:
            "Actionable fix: Do not call useEffect in product code. Derive state during render, move side effects to event handlers, or encapsulate inside an approved internal framework hook.",
        },
        {
          selector: "CallExpression[callee.name='setTimeout']",
          message:
            "Actionable fix: Avoid imperative setTimeout hacks to paper over state timing issues. Model explicit state transitions or await deterministic events instead.",
        },
        {
          selector: "CallExpression[callee.name='requestAnimationFrame']",
          message:
            "Actionable fix: Avoid imperative requestAnimationFrame patches in product components. Fix the underlying declarative render or state boundary.",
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
