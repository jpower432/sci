# Proposal changes from round 3

What the three drafts must change to match round 3, per proposal and section. The round 2 edits
are already in the working copies of the enhancements repositories; this file's git history lists
them. Round 3's edits go into the same working copies, uncommitted.

Each row gives the change, its kind, and a cross-reference. **Decision** means the user decided
it, and the proposal states it as design. **OQ** means no decision is behind it, and the proposal
states it as an open question, never as a rule. The cross-reference column cites decision ids (X
in the round 3 design, N and C in the field-name review) and finding ids (S, C, F, R in
[fit-and-strain.md](fit-and-strain.md); scenario and J numbers in
[stress-test.md](stress-test.md)). These ids stay in this file: proposal text never cites them,
and points to the prototype branch once per proposal.

Names used throughout, as the proposals should write them: `requirements` (with `guidance` and
`controls`), `binding`, scope asset `resources` and `applicability`, `scope.out` exclusions with a
`reason`, flat `residuals`, `treatments` with `mitigated`, `accepted`, `shared` and `avoided`.

## 0003 Assets, risk assessment and residual risk

### README

| Section | Change | Kind | Ref |
|---|---|---|---|
| Summary, Motivation | The register records the treatment decided for each risk: mitigate, accept, share or avoid, with authority, criteria and review. The Policy decides no treatment. It selects the controls that carry a treatment and states the residual they leave. Replace round 2's "the Policy treats". | Decision | X1, X3, N10 |
| Goals | The register rates risk with controls in place counted and decides treatment; the Policy states residuals; the audit's actual residual points at the same register treatment. | Decision, superseded by the 0003 review (D2: ratings are inherent) | X1, X3, X7 |
| Principles (references point one way) | Kept. An acceptance criterion holds only a bound; the Policy plan that measures it names it, so no register names a Policy. | Decision | X8 |
| Data flow | Diagram: shared capabilities and threats, asset classes and classifications into the register (assets in scope, ratings with controls counted, treatments); register, catalogs and obligations into the Policy (scope assets, requirements, residuals, plans); logs into the audit. | Decision, superseded by the 0003 review (D2: ratings are inherent) | X1, X3, X6 |
| Terms | Ratings count the controls in place; drop round 2's "inherent". Tolerance is `max-severity` on the severity scale. Within tolerance is derived, not stated. `appetite` is optional, with main's values, and states attitude only. | Decision, superseded by the 0003 review (D2: ratings are inherent) | X7, X10, C2 |
| Terms | One treatment decision per risk per register: a system that treats a risk differently uses its own scoped register. State it as the accepted consequence. | Decision | spec consequence |
| Terms | A risk may carry more than one treatment kind in one register (mitigate and share; mitigate and accept the remainder). The prototype allows it; ISO/IEC 27005 combines options. | OQ | ruling, not a user decision |
| What tools work out | New tool rules: a cited treatment exists and is a mitigation or acceptance; no in-scope asset carries an asset class an avoided risk harms; a residual is within its category's `max-severity`. | Decision | X3, X10, N10, R29, R33 |
| What tools work out | Further tool rules the prototype states: each mitigation is carried by some Policy's control; a plan's criteria exist and their parameters match the plan's. | OQ | R31, R34 |
| Schema Compatibility | RiskCatalog gains `treatments` and asset scope; `extends` names one parent, a single mapping like a Policy's; an acceptance needs a `justification`; `#Dimensions` moves to asset classes. Policy loses `risks`, gains `residuals`. List the migration. | Decision | X1, X6, X13, N12, N13 |
| Schema Compatibility | The register's `extends` shape: the prototype keeps the one-element list `#Catalog` declares, enforced by a check, because the JSON Schema generator cannot express a list limit. Whether the published shape is the single mapping or the list. | OQ | N13 shape, controller ruling |
| Drawbacks | More registers: a service that decides differently needs an extending register. | Decision | spec consequence, S33 |
| Test Plan | Fixtures for treatments, avoided risks, acceptance without justification, criteria without a bound, two register parents. | Decision | X1, X15, N10, N12, N13 |
| Implementation History | Round 3 entry with the one pointer to the prototype branch. | — | — |
| Open questions | What `extends` means when parent and child registers scope the same asset under different treatments: the child overrides, or both apply. | OQ | S33, scenario 1 |
| Open questions | A numeric tolerance (`max-score`) beside `max-severity`. | OQ | X10 |
| Open questions | Which audit results a re-rating takes, with controls in place counted, now that the "count it twice" argument no longer holds. | OQ, superseded by the 0003 review (D2: ratings are inherent; settled in README OQ 4) | X7, S27, scenario 7 |
| Open questions | A Policy pinned to an older register version whose treatment changed. | OQ | S27, R37, scenario 7 |

### Assets and classification (UC1 to UC4, once part 1)

| Section | Change | Kind | Ref |
|---|---|---|---|
| UC3, Design Details (Assets in policy scope, Resource rules) | Scope is a list of assets: `{id, asset-class, resources, applicability?}`. Units, asset classes, capabilities and resource rules leave `#Scope`; `#ResourceRule` goes; `#ResourceSelector` stays. The same scope serves the register, where `asset-class` names the register's own class. | Decision | X6, X12, N6, N7 |
| Design Details (Assets in policy scope) | `scope.out` is a list of exclusions, each `{resources, reason}`. It names no asset. | Decision | N8 |
| Open questions | How an exclusion relates to in-scope assets: the prototype leaves overlap to a tool, so a level still counts as carried when exclusions remove all of an asset's resources. | OQ | N8 |
| Design Details (Classification levels and asset classes) | `#AssetClass.dimensions` holds main's `#Dimensions`; `sensitivity` values are classification ids and include the class's own classification. Policy scope assets carry no dimensions. | Decision | X13 |
| UC1, UC4 | A level applies because an in-scope asset carries it in `applicability`; it needs no justification. The capabilities exposing an asset come from its asset class. | Decision | X6 |
| Example register | Add scope assets and treatments; acceptance criteria as bounds. | Decision | X1, X6, X15 |
| Open questions | A Policy with no scope assets selects any level unchecked; whether to require assets when a level is selected. | OQ | S34, R30, scenario 3 |
| Open questions | Whether one level per scale must hold across assets with different `applicability`. | OQ | C1, R7 |

### Assessment, treatment and residual risk (UC5 to UC9, once part 2)

| Section | Change | Kind | Ref |
|---|---|---|---|
| Use cases intro | UC5–UC8 all live in the register; the Policy's part is the residual and the controls. | Decision | X1, X3 |
| UC5 | Rate risk with controls in place counted. Closes the open question on what the rating counts. | Decision, superseded by the 0003 review (D2: ratings are inherent) | X7 |
| UC6 | The register decides to mitigate. Policy control selections whose justification `mitigates` the treatment are its controls; the Policy states the residual. | Decision | X1, X2, X3 |
| UC7 | Acceptance in the register: required `justification`, `authority`, `review`, `target-id` naming the mitigation whose remainder it covers. A criterion is `{id, parameter, min?, max?, values?, description?}` with at least one bound, both bounds inclusive; "below CVSS 7.0" is `max: 6.9`. A Policy plan names the criteria it measures. | Decision | X8, X15, N12, C1 |
| UC8 | Share in the register; a share has no residual. | Decision | X1 |
| New use case or UC8 sibling | Avoid: `{id, risk, justification}` for an ended activity or removed asset. | Decision | N10 |
| UC9 | A deployment that rates or treats differently uses its own register. | Decision | spec consequence |
| Example policies | Rewrite: no `risks`; `requirements` with `implements`/`mitigates` justifications; scope assets with `applicability`; flat `residuals`; no scoring; a plan naming a criterion. | Decision | X1–X6, N1–N3, N11 |
| Design Details (Treatment, residual and acceptance) | Move to `riskcatalog.cue`: `#Treatments` with four lists; treatment ids unique across them; `risk` names a risk of this register, or of the register it extends (that case is a tool rule). `#ComparisonOperator` removed. Policy side: `#PolicyResidual {treatment, severity, likelihood?, rationale, evidence?}`; `#ResidualRisk` and `within-tolerance` removed. `#RiskAppetite` kept, optional. | Decision | X1, X3, X10, X15, N10, N11, C2 |
| Alternatives | Treatment in the Policy (round 2's design) and why it moved. | Decision | X1 |
| Open questions | Where a measured criterion value is recorded; a criterion no plan measures. | OQ | S37, R31 |
| Open questions | A mitigation no Policy carries: tool rule only, since it spans files. | OQ | S19, R34, scenario 11 |

### Findings, weaknesses and severity (UC10 to UC14, once part 3)

| Section | Change | Kind | Ref |
|---|---|---|---|
| UC11, UC12 | The controls of a treatment are the Policy selections whose `mitigates` names it. | Decision | X2 |
| UC14, audit example | Findings carry `degree` and `weight`; no `band`. The actual residual names the register treatment the Policy's residual names; within tolerance is derived. | Decision | X3, X4, X10 |
| Design Details (Fixed priority on a plan) | Remove `#AssessmentPlan.priority`; ranking is a tool view. Close the open question on plan priority and weight. | Decision | X4 |
| Open questions | What an audit feeds back to the register, under ratings that count controls in place. | OQ, superseded by the 0003 review (D2: ratings are inherent; settled in README OQ 4) | X7, S27 |

## 0008 Applicability

| Section | Change | Kind | Ref |
|---|---|---|---|
| Summary, Goals | `profile` becomes `requirements`: the Policy's requirement set, with `guidance` and `controls`, and what an extending Policy inherits. Say it is not Layer 2 assessment requirements. Scoring is weight only. | Decision | N1, N2, X4 |
| Definitions | Scope is the governed assets, each carrying the applicability groups it gives as the reason a level is selected; a level binds every asset the Policy governs. `scope.out` excludes resources with a reason. Scope never selects. | Decision | X6, N6–N8 |
| Inputs to the decision | Risk input is the register's treatments; facts are the assets' `applicability`. | Decision | X1, X6 |
| Justification | Bases go. A control justification is `{implements?, mitigates?, text}`; a selection's names at least one of `implements` and `mitigates`. `implements` names a guideline in a guidance catalog the Policy selects; `mitigates` names a register treatment. | Decision | X5, X14, N5 |
| Justification | An exclusion may give `text` alone (a catalog reason). The prototype chose this; the design left it to the builder. | OQ | spec "left to the builder" |
| Justification | A selection whose only reason is the catalog's own, and a weight's rationale, have no field. | OQ | S35 |
| Justification, Meeting obligations | A guidance selection is an obligation: `{reference-id, applicability?, entries?, exclusions?, constraints?, binding}` with `binding {mode, source?, text}`, mode Legal, Contractual, Organizational or Voluntary. No weight, no justification. `constraints` carries over from main's `#GuidanceImport` unchanged. | Decision | X14, N3 |
| Justification, Meeting obligations | A guidance exclusion gives `text` only, with no `implements` or `mitigates`. The prototype does this. | OQ | controller ruling |
| Justification | Whether `binding.source` may cite a whole document (a contract or charter with no entries). | OQ | field review, S36 |
| Justification | Which way `mitigates` points (a selection names a mitigation, an exclusion an acceptance) is a tool rule for every element, not only items. | OQ (widens OQ 12) | S10, R23, R29, scenario 6 |
| Applicability groups, Membership | A level applies because an in-scope asset carries it. `sensitivity` is on the register's asset class. | Decision | X6, X13 |
| Selection | Items under `requirements.guidance` and `requirements.controls`; every selected level is one an in-scope asset carries. A Policy with no scope assets is 0003 open question 16. | Decision | X6, N2 |
| Extending a Policy | The parent's residuals, plans and weights are not inherited; treatments are in the register. | Decision | X1, X3 |
| Extending a Policy | Whether the inherited requirement set includes the parent's guidance selections, so a child may implement an inherited guideline. | OQ | S38, scenario 5 |
| Weights and scoring | Remove the matrix, degree definitions and bands. `weight` (Low, Medium, High, Critical) on control items and entries only; ranking is a tool view. | Decision | X4, N4 |
| Weights and scoring | A requirement reached by several items takes the highest weight. | OQ (controller ruling; OQ 14 stays) | S21, scenario 3 |
| Design Details (Schema changes) | Type list: `#Requirements`, `#ControlSelection`, `#ControlEntry`, `#ControlExclusion`, `#ControlJustification`, `#GuidanceSelection`, `#GuidanceEntry`, `#GuidanceExclusion`, `#Binding`, `#BindingMode`, `#ScopeAsset`, `#ScopeExclusion`. | Decision | N1–N3, N6–N8 |
| Open questions | Close the matrix-shape and scoring-placement questions (no matrix). | Decision | X4 |
| Open questions | A role that triggers an obligation can be stated only in `binding.text`. | OQ | S36, J8 |

## 0013 Verifications, findings and opinion

| Section | Change | Kind | Ref |
|---|---|---|---|
| Summary, Goals, Findings | Remove `band`. Findings carry `degree` (core) and `weight` (copied from the Policy). Ranking by weight and degree is a tool view. | Decision | X4, N4 |
| Validation rule 5 | Drop "degree and weight state a band"; keep "every Not Compliant control finding states a degree". | Decision | X4 |
| `#ActualResidual` | `treatment` names the register treatment (mitigated or accepted) that the Policy's residual names; that residual is the target. | Decision | X3 |
| `#ActualResidual` | Decide whether the audit's actual residual keeps `within-tolerance`, or derives it as the Policy's residual does (actual at most the category's `max-severity`, a tool rule). The prototype removes it, extending the Policy-side decision to the audit. | OQ | X10 (Policy side); controller ruling (audit side) |
| `#AuditLog` | Add `observations: [{id, description, type: Observation or Strength, control?}]`, apart from findings. | Decision | C3 |
| `#AuditLog`, Validation rules | Decide whether observation ids share one namespace with finding ids, and whether an observation's control must cite a declared reference, as a finding's must. The prototype checks both. | OQ | builder choice; controller ruling |
| Tool checks | Remove the band check; keep weight against the Policy. | Decision | X4 |
| Relationship to 0003 | Register decides treatment; Policy states the target residual; audit records the actual, pointing at the same treatment. | Decision | X1, X3 |
| Test Plan | An observations fixture; no band fixtures. | Decision | C3, X4 |
| Test Plan | Bad fixtures for a duplicate observation id and an undeclared observation control, if the rules above are adopted. | OQ | follows the OQ above |
| Open questions | Findings from unweighted Policies carry only a degree (OQ 4, band part gone). | OQ | S25, scenario 9 |
| Open questions | `assessed-risk` wording, now that ratings count controls in place. | OQ, superseded by the 0003 review (D2: ratings are inherent; settled in README OQ 4) | X7, S27 |

## 0003 review (enhancements a504965, framing ae4b390)

The 0003 revision after the ISO/IEC 27001, ISO/IEC 27005 and NIST RMF review came first this
time, and the prototype followed it ([soa-delta.md](soa-delta.md), "0003 review"). The proposal's
store register, website and invoicing policies and two evaluation logs are fixtures, copied
verbatim (`good-proposal-0003-*.yaml`), and validate. Three levels, named this way everywhere:
inherent (the register's rating, before any control), target residual (what a Policy version
states is left) and actual residual (what the audit of that Policy version finds). A Policy version
is a plan; evaluation and enforcement logs (Layers 5 and 6) are the evidence; the audit (Layer 7)
concludes the actual residual, so a target residual is a claim the audit checks.

Where the prototype still differs from the proposal:

| Proposal | Prototype | Why |
|---|---|---|
| `extends` is a single `#ArtifactMapping` | one-element list with `_singleParent` | JSON Schema generator; 0003 open question 18 |
| baseline never lowered: a tool check only, listed as an advisory a tool reports | CUE error against the register's own classification (`_baselineNotLowered`) | `_impactRank` orders `#Impact`, so "no order in CUE" no longer holds; the proposal is being updated to make it a schema rule, and a tool rule (not an advisory) against a parent's classification |
| reference checks shown for classification only, "the others follow the same pattern" | `…Declared` and `…Parent` for classification, group, risk asset classes and scope asset class | the pattern applied to each |
| `_residualAcceptorDeclared` restates `stakeholders: #Stakeholders` | not restated | a Policy already requires `stakeholders` |

Open questions the prototype leaves exactly as they were: exposure per capability, `assessed` on a
rating, review durations, provider and common controls, an `accepts` field (decided in the final
review, below), dropping `scale`,
`reach` or `rank`, and 0003's UC10, UC11 and UC13.

Proposal passages the port made stale (all fixed by enhancements 544ac14; listed so the proposal
and this branch stay in step):

| Proposal passage | Change | Kind |
|---|---|---|
| README, "The prototype predates four changes ... need a prototype round" | The prototype implements this revision; say so | Decision |
| README Test Plan, "Added in this revision and not yet checked against a prototype" | Each case has a bad fixture in the prototype | Decision |
| Open question 20 (then part 1 OQ 11), the prototype's baseline rule | Settled: `_baselineNotLowered` for the register's own classification, a tool rule against a parent's | Decision |
| Design Details (Classification levels and asset classes), baseline "a tool check, not a schema rule: `#Impact` has no order in CUE" | A schema rule for the register's own classification; drop the "no order" reason | Decision |
| README, advisory checks list, baseline never lowered | Move from advisory to a tool rule against a parent's classification | Decision |

## Final review (2026-12-22)

The maintainer's decisions on the final adversarial review, as the prototype implements them:

| Decision | Prototype | Proposals |
|---|---|---|
| An exclusion names the register acceptance it relies on in `accepts`; `mitigates` names mitigations only. A planned acceptance is not an exception (`Waived`) | `#ControlJustification.accepts`; `_acceptsOnExclusionOnly`, `_exclusionNamesNoMitigation`; declared-reference check covers `accepts` | 0003 open question 41 and 0008 OQ 12 settled |
| A level any in-scope asset carries binds every asset the Policy governs | No schema change | 0008 Definitions and Membership; 0003 open question 17 settled |
| An inherited control counts toward the child's target residual only when the child ties it with its own `mitigates` | No shape change; the `#PolicyResidual` comment now says so | 0003 (open question 40) aligned with 0008 Extending a Policy |
| The actual residual is per target; `#ActualResidual.target` is `target-residual` | Field renamed; `bad-audit-log-residual-target-renamed.yaml` | 0013 |
| Tool rules: audit coverage per governed target and target residual, the audit target within the Policy's scope, and aliases across files matched by `metadata.id` and `version` | R43, R44, R45 in [fit-and-strain.md](fit-and-strain.md) | 0003 What tools work out; 0008 Addressing; 0013 |
| Gemara models no system topology; the high-water mark is the maximum across a Policy's scope's asset classes | R40 reworded | 0003 Non-Goals, UC1 and Assets in policy scope |

The `tlp-storage` example now follows the stated rules: every control a residual relies on is tied
to the treatment by `mitigates`, MIT-KEY-COMPROMISE is carried in both Policies, the amber Policy
states residuals for every risk that harms telemetry and its `accepted-by` is the register's
`risk-owner` role, each lowered impact gives its reason, and the audit records an actual residual
for each of the red Policy's four target residuals on its one target.

## Categorization mapping dropped (2026-12-22)

The maintainer dropped the register's classification-to-level mapping as over-complication, and
made it an open question.

| Change | Prototype | Proposals |
|---|---|---|
| No `risk-criteria.applicability-mappings`, `#ApplicabilityMapping` or `#LevelGroups` | Removed from `riskcatalog.cue` with `_levelClassificationDeclared`, `_mappingCatalogDeclared` and their three fixtures; the tlp-storage organization context and the store register example lose the mapping and the references only it used | 0003: open question 13 now asks how to link the register's categorization to a catalog's rigor levels, recommending review for now, with an organization-authored `MappingDocument` as the direction if automation needs it; 0003 open questions 24, 26 and 27 reworded |
| A reviewer checks a scope asset's level against its class's classification; no tool rule does | R39 retired; S7's gap is back | 0008: Inputs gains a table of the three sources of applicability (categorization, obligations, risk assessment); Selection, Membership and Schema changes drop the check; open question 7 narrowed |
| Classifications, baseline impact, raise-never-lower and the high-water mark stay | `_baselineNotLowered` unchanged; the high-water mark stays a tool rule (R40) | 0003 open question 25 unchanged |
