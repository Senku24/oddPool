# toolkit.md — Skills, plugins, MCPs and agents for OddPool

> Which tool to use for which job. Inventoried 2026-12-21 from the skills, plugins, MCP servers and subagents installed in this Claude Code environment, filtered against `app.md` and `plan.md`.
> **Rule (agents.md §13):** before starting a task, find its category below and invoke the listed skill(s) first. If a listed tool is not available in your session, say so and continue with the next option — do not install new tools without the owner's approval.

**How to invoke**
- Skills: `Skill` tool with the exact name in the **Invoke** column (or the user types `/<name>`).
- Agents: `Agent` tool with the `subagent_type` shown. Only spawn when the owner asks, or a skill tells you to.
- MCP tools: call by tool name; load deferred tools with `ToolSearch` first.

**Precedence:** `agents.md` and `app.md` rules beat any skill. Many skills below were written for web, games or servers. Use their *method*, never their platform defaults (no React, no ARIA, no Postgres, no game engines in OddPool).

---

## 0 / Quick picker

| I am about to… | Use first | Then |
| -------------- | --------- | ---- |
| Start any new feature, screen or behavior | `superpowers:brainstorming` | `superpowers:writing-plans` |
| Design a screen or component | `kshv-taste:kshv-taste` | `frontend-design`, `design:design-critique` |
| Write SwiftUI | `swiftui-expert-skill` | `superpowers:test-driven-development` |
| Build, run or test in Simulator | `mobilebuildmcp` | iOS Simulator `control` tool |
| Design an animation | `agentic-council:motion-design` | `gamedev-game-feel-designer` |
| Change the conversion maths | `superpowers:test-driven-development` | `coding-skills:metamorphic-testing`, `coding-skills:parse-dont-validate` |
| Change persisted data | `backend-design:data-modeling-discipline` | `backend-design:migration-safety` |
| Make a hard decision | `decision-council:quick` (small) / `decision-council:convene` (big) | `design-council:design-council` for design taste |
| Fix a bug | `superpowers:systematic-debugging` | `superpowers:verification-before-completion` |
| Say "done" | `superpowers:verification-before-completion` | `superpowers:requesting-code-review` |

---

## 1 / Design skills (Phase 1, then every UI change)

| Invoke | Use when | OddPool notes |
| ------ | -------- | ------------- |
| **`kshv-taste:kshv-taste`** | **Primary design-taste skill.** Choosing type, colour, motion, icons, copy; deciding what to cut; fixing UI that looks AI-generated | Run on every screen mockup before review. Keeps the comic style deliberate, not decorative |
| `frontend-design` | Setting aesthetic direction, typography and distinctive layout for new UI | Use its thinking, apply it to SwiftUI or SVG mockups (not web CSS) |
| `design-council:design-council` | Get feedback from five design philosophies (Ive, Rams, Hadid, Ingels, Norman) on a design decision | Good for the strategy-panel layout and Flip's role |
| `design:design-critique` | Structured feedback on hierarchy, usability and consistency of a mockup | Every screen in `design/screens/` before owner review |
| `agentic-council:visual-audit` | Structured visual critique: hierarchy, contrast, spacing, type, colour | Final pass on each screen set |
| `agentic-council:design-system-architecture` | Token hierarchy (primitive → semantic → component), light/dark theming | P1-01 tokens → `design/tokens/tokens.json` |
| `design:design-system` | Audit or extend the design system, find hard-coded values, document component variants | P1-03 components; later, audit `App/DesignSystem` |
| `agentic-council:interaction-design` | Component state matrices (default, pressed, selected, disabled, error) and transitions | StrategyPanel, PoolChip, Deck buttons |
| `agentic-council:journey-mapping` | Map full flows: entry points, happy path, errors, friction | First-minute flow (`app.md` §03), pin-to-widget flow |
| `agentic-council:navigation-design` | Mobile navigation architecture, deep links, state preservation | Tabs + Deck + `oddpool://` links |
| `design:ux-copy` | Microcopy, empty states, errors, confirmation dialogs | P1-10 copy deck. Voice: brief, friendly, no jokes in errors |
| `design:accessibility-review` | Audit a design for contrast, touch targets, screen-reader order | P1-02 contrast audit; every screen before freeze |
| `agentic-council:a11y-audit` | Deeper accessibility audit incl. reduced motion | Translate WCAG/ARIA items to VoiceOver/Dynamic Type equivalents |
| `design:design-handoff` | Turn approved designs into dev specs (layout, tokens, states, motion) | P1-13 writing `design.md` |
| `design:user-research` / `design:research-synthesis` | Plan and synthesize the five-swimmer test | P10-07 |
| `gamedev-ui-designer` | Production UI system: grids, tokens, component states, iconography | Optional second opinion on token/grid system |

**Do not use for OddPool art:** `comic-book-style`, `cartoon-style`, `vector-style`, `stylized-style`, `minimalist-style` and the other `*-style` skills. They are **Blender 3D** art-direction skills. Flip and the icon are hand-authored 2D SVG vectors (`agents.md` §9).

---

## 2 / Animation and motion

| Invoke | Use when | OddPool notes |
| ------ | -------- | ------------- |
| **`agentic-council:motion-design`** | Define the motion language: transition specs, micro-interactions, choreography, reduced-motion alternatives | P1-09 motion spec for press (90 ms), strategy change (200 ms), lane resolve (450–700 ms), stamp (220 ms), deck slide (180 ms) |
| `gamedev-game-feel-designer` | Tune "feel": easing curves, squash and stretch, haptic timing | Flip's push-off/turn/landing and the save stamp. No hit-stop or screen shake |
| `kshv-taste:kshv-taste` | Decide whether a motion earns its place | Cut anything that doesn't explain direction or wall position |
| `swiftui-expert-skill` | Implement with SwiftUI animation APIs, `PhaseAnimator`/`KeyframeAnimator`, transitions, performance | Phase 4 `LaneView` + `FlipShape` |
| `design:accessibility-review` | Check Reduce Motion fallbacks | Every animation needs its fallback from `app.md` §06 |

**Not for OddPool:** `animation`, `rigging` (Blender 3D animation). Plugin `animation-studio` (renders MP4 films) is not installed. It could later make an App Store preview video, but only with owner approval.

---

## 3 / iOS and mobile app development

| Invoke / tool | Use when | OddPool notes |
| ------------- | -------- | ------------- |
| **`swiftui-expert-skill`** | Writing, reviewing or refactoring SwiftUI: `@Observable`, view composition, layouts, safe areas, lists, localization, performance | **Default for all Swift UI code** (Phases 4–9) |
| **`mobilebuildmcp`** skill + **MobileBuildMCP** MCP (`mcp__mobilebuildmcp__*`) | Build, run, test, screenshot and UI-snapshot in the iOS Simulator; read build settings and schemes | Call `session_show_defaults` before the first build. Use instead of raw `xcodebuild` when available. In a git worktree use an absolute `projectPath` and don't persist (docs/ios-simulator.md §3) |
| `mobilebuildmcp-cli` | Same via CLI | When the MCP is not connected |
| **iOS Simulator `control` tool** (`mcp__Claude_Code_iOS_Simulator__control`) | Visually check the running app: `attach` first, then launch, inspect, tap, screenshot, dark mode | Visual QA of Convert, Deck landscape, Dynamic Type |
| `agentic-council:platform-audit` | Audit against iOS HIG + App Store risk | Before every phase gate; pair with `Apple_Guidelines.md` |
| `agentic-council:navigation-design` | Deep links, state restoration | P7-05 `DeepLinkRouter` |
| `agentic-council:i18n-review` | Locale strategy, number formatting, string externalization | Decimal-comma parsing, String Catalogs |
| `gamedev-ios-engineer` | Native iOS performance, CADisplayLink, thermal, ProMotion | Only if lane animation has frame-rate trouble. Ignore StoreKit/Game Center parts |
| Agent `agentic-council:Pathfinder` | Mobile/native-app lens on a plan or design | Second opinion on architecture or UX for iPhone |
| `run` | Launch and screenshot the app to confirm a change works | After UI changes |

**Installed plugins (added 2026-12-21, owner-approved):**

| Plugin | Why |
| ------ | --- |
| **SwiftUI App Design** (UXKIN) — use for designing/reviewing SwiftUI screens in Phases 4–9 | SwiftUI screens and flows checked on small and large iPhones, Dynamic Type, dark mode. Optional MCP with 300+ real iOS app journeys. Skills: `swiftui-screens`, `swiftui-flows`, `swiftui-review` |
| **swift-lsp** (Anthropic) — active automatically when editing Swift | SourceKit-LSP diagnostics, go-to-definition and references while editing Swift |

**Not applicable:** `iphone-widget-builder` builds widgets for the *Claude* app, not WidgetKit. Use `swiftui-expert-skill` + `Apple_Guidelines.md` §6 for OddPool widgets. Unity, Godot, Unreal, React Native and Android skills are not used.

---

## 4 / Core logic, data and "backend" (on-device only)

OddPool has **no server**. "Backend" here means `OddPoolCore` (conversion engine) and `App/Persistence` (local JSON store).

| Invoke | Use when | OddPool notes |
| ------ | -------- | ------------- |
| **`superpowers:test-driven-development`** | Before any feature or bug-fix code | Mandatory for `OddPoolCore` (`agents.md` §7) |
| `backend-design:think-before-coding` | Six-step design before writing a component | Use for `ConversionEngine`, `LibraryStore` actor |
| `backend-design:error-handling-as-design` | Design the error path first | Typed `ValidationError`, decode/write failure recovery |
| `coding-skills:parse-dont-validate` | Make illegal states unrepresentable | `Distance` (ticks), validated `Pool`/`SourceSet` initializers |
| `coding-skills:floating-point` | Any temptation to use `Double` for distance | Reinforces the integer-ticks rule |
| `coding-skills:unicode-pitfalls` | Parsing user text, localized decimals, ⅓ glyph | P3-02 parser |
| `coding-skills:metamorphic-testing` | Testing a solver/optimizer without a full oracle | Property tests in P3-08 |
| `coding-skills:mutation-testing` | Checking whether the test suite really catches bugs | Run on the solver after P3 |
| `coding-skills:module-depth` / `coding-skills:connascence` | Judging abstraction and coupling | Keep Core deep; features decoupled |
| `backend-design:data-modeling-discipline` | Designing persisted structures | `library.json` schema v1 (`plan.md` §8) |
| `backend-design:migration-safety` | Any `schemaVersion` bump | Migration + test + `docs/data/schema.md` |
| `backend-design:testing-with-discernment` | Deciding what is worth testing | Avoid tests that mock the code under test |
| `backend-design:boring-by-default` | Someone proposes new tech (Core Data, SwiftData, a package) | Default answer: Codable JSON, no deps |
| `agentic-council:testing-strategy` / `10x-Team:qa-engineer` | Test pyramid and QA plan | `plan.md` §10 |
| Agent `backend-design:schema-reviewer` | Review a schema/model change | On persistence PRs |

**Not applicable:** Supabase, Vercel, Render, Postman and Upstash plugins/MCPs, `index-design`, `expand-contract`, `query-plans` and other database-server skills. No network, no server (`agents.md` §3).

---

## 5 / Decision-making and councils

| Invoke | Use when |
| ------ | -------- |
| `decision-council:quick` | Small or time-sensitive decisions (3 advisors), e.g. "tabs vs segmented control" |
| `decision-council:convene` | Significant decisions with real uncertainty, e.g. design tool, iPad support, scope cuts. Produces a scored recommendation |
| `decision-council:debrief` | After a council: challenge, decide, record |
| `three-pillars:council` | Multi-perspective deliberation with historical thinkers (Feynman, Rams, Munger, Taleb…) |
| `agentic-council:council` | Technical council (Architect, Craftsman, Skeptic, Advocate, Artisan, Pathfinder…) for architecture or cross-cutting reviews |
| `design-council:design-council` | Design-specific panel (Ive, Rams, Hadid, Ingels, Norman) |
| `agentic-council:mvp-scoping` / `founderos:scope-mvp` | Cutting scope if the schedule slips (`plan.md` §2 slip rule) |
| `agentic-council:edge-case-enumeration` | Before finalizing a feature spec (pools, parser, deck interruption) |
| `agentic-council:failure-mode-analysis` | Persistence, widget snapshot, deep links |
| `agentic-council:adr-template` / `engineering:architecture` | Writing an ADR in `docs/decisions/` |

Councils advise. **The owner decides.** Record outcomes as ADRs.

### Delegates for `/council` (owner rule, 2026-12-21)

- **Never use Gemini** as a council delegate.
- Seat 1: Claude Opus. Seats 2 and 3: two **different OpenAI/GPT models** (for example two GPT flagship variants via `codex-dispatch`).
- If no OpenAI/GPT model is reachable (usage limit, outage), fill the empty seats with **separate Claude subagents** (fresh context each), and tell each one to be strictly critical: find problems, not praise.
- Report a seat that could not run as `no score`; never invent one.

---

## 6 / Process: planning, execution, review (superpowers)

| Invoke | Use when |
| ------ | -------- |
| `superpowers:brainstorming` | Before any creative or feature work |
| `superpowers:writing-plans` | Turning a phase/task into a step-by-step implementation plan |
| `superpowers:executing-plans` | Executing that plan inline |
| `superpowers:subagent-driven-development` / `superpowers:dispatching-parallel-agents` | Independent tasks in parallel (only if the owner wants agents) |
| `superpowers:using-git-worktrees` | Isolated branch for a phase |
| `superpowers:systematic-debugging` | Any bug or failing test, before proposing a fix |
| `superpowers:verification-before-completion` | Before claiming anything is done or passing |
| `superpowers:requesting-code-review` / `superpowers:receiving-code-review` | Review loop |
| `superpowers:finishing-a-development-branch` | Deciding how to merge a finished branch |
| `code-review` (`/code-review`) | Correctness review of the current diff |
| `simplify` (`/simplify`) | Clean-up pass on changed code |
| `security-review` / `secrets-scan` | Before release: no secrets, no accidental network code |
| `three-pillars:tp-design-audit` | Check a detailed design against the codebase before implementing |
| `gate-check` | "Can we move to the next phase?" PASS/CONCERNS/FAIL against `plan.md` gates |
| `scope-check` | Detect scope creep against `app.md` |

---

## 7 / Product, launch and App Store

| Invoke | Use when |
| ------ | -------- |
| `founderos:brand-and-naming` / `naming` | Fallback if "OddPool" is unavailable on the App Store |
| `founderos:positioning-and-gtm` | App Store description and positioning |
| `founderos:launch-plan` | Sequencing TestFlight → five-swimmer test → review |
| `founderos:customer-interviews` | Running the five-swimmer test honestly |
| `marketing:content-creation` / `design:ux-copy` | Store copy, screenshot captions |
| `release-checklist` / `engineering:deploy-checklist` | Phase 10 pre-release checklist |
| `write-changelog` | What's New text |
| `agentic-council:compliance-review` / `agentic-council:data-classification` | Confirming "Data Not Collected" and the privacy policy |

---

## 8 / Research and documentation

| Invoke / tool | Use when |
| ------------- | -------- |
| **Mobbin MCP** (`search_screens`, `search_flows`) | Real iOS app screens/flows for design reference (converters, fitness, timers, widgets). Inspiration only. Never copy (Guideline 4.1) |
| `firecrawl` / `firecrawl_scrape` / `firecrawl_search` | Reading Apple docs/HIG pages and re-verifying `Apple_Guidelines.md` [verify] items |
| `anthropic-skills:deep-research` / `research-workflow` | Multi-source research reports |
| `context-network` | Keeping the `context.md` network healthy as the repo grows |
| `engineering:documentation` / `agentic-council:documentation-plan` | README, `docs/data/schema.md`, support page |
| `claude-artifacts` MCP + Claude Browser | Publishing private design-review pages; previewing HTML/SVG mockups in the browser pane |
| `dataviz` | Any chart (e.g. pace visuals) |

---

## 9 / Agent roster (spawn only when the owner asks)

| `subagent_type` | Lens | Use for |
| --------------- | ---- | ------- |
| `agentic-council:Artisan` | Visual design, design systems, motion | Design reviews |
| `agentic-council:Advocate` | UX, accessibility | Accessibility and flow review |
| `agentic-council:Pathfinder` | Mobile/native apps | iOS architecture and UX |
| `agentic-council:Craftsman` | Testing, code quality | Test strategy, code review |
| `agentic-council:Skeptic` | Risk, devil's advocate | Pre-gate risk review |
| `agentic-council:Architect` | System design | Module boundaries |
| `three-pillars:council-rams` | Simplicity, user-centered design | "Less but better" pass |
| `10x-Team:principal-architect` | Architecture | Hard-to-reverse structural decisions |
| `backend-design:schema-reviewer` | Schema discipline | Persistence changes |
| `Explore` / `Plan` | Codebase search / implementation planning | Large searches; planning a phase |

---

## 10 / Phase → toolkit map

| Phase | Core tools |
| ----- | ---------- |
| P1 Design | `superpowers:brainstorming`, **`kshv-taste:kshv-taste`**, `frontend-design`, `agentic-council:design-system-architecture`, `agentic-council:motion-design`, `design:ux-copy`, `design:accessibility-review`, `design:design-critique`, `design-council:design-council`, Mobbin MCP, `design:design-handoff` → `design.md` |
| P2 Setup | `mobilebuildmcp`, `swiftui-expert-skill`, `backend-design:boring-by-default` |
| P3 Core | `superpowers:test-driven-development`, `coding-skills:parse-dont-validate`, `coding-skills:floating-point`, `coding-skills:metamorphic-testing`, `coding-skills:unicode-pitfalls` |
| P4 Signature | `swiftui-expert-skill`, `agentic-council:motion-design`, `gamedev-game-feel-designer`, iOS Simulator tool |
| P5 Persistence | `backend-design:data-modeling-discipline`, `backend-design:error-handling-as-design`, `backend-design:migration-safety` |
| P6 Deck/Share | `swiftui-expert-skill`, `agentic-council:interaction-design` |
| P7 Widgets | `swiftui-expert-skill`, `agentic-council:navigation-design`, `agentic-council:failure-mode-analysis`, `Apple_Guidelines.md` §6 |
| P8 Pace/Settings | `superpowers:test-driven-development`, `design:ux-copy` |
| P9 Polish/QA | `agentic-council:platform-audit`, `design:accessibility-review`, `agentic-council:visual-audit`, `kshv-taste:kshv-taste`, `agentic-council:testing-strategy` |
| P10 Release | `release-checklist`, `security-review`, `agentic-council:compliance-review`, `founderos:positioning-and-gtm`, `founderos:customer-interviews` |

---

## 11 / Maintaining this file

- When a skill, plugin or MCP is added, removed or proves useless, update this file in the same commit and say why.
- Never add a tool that breaks `agents.md` §3: nothing that adds network calls, analytics or third-party code to the shipping app.
- Re-inventory at each phase gate (skills change often).
