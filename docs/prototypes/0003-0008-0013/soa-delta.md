# What changed in rounds 2 and 3 and the 0003 review

The first prototype built 0003, 0008 and 0013 together. The second made the flow one-way and added
weighted findings: register, then Policy, then evaluation logs, then audit. The third moved
treatment into the register and cut scoring back. The 0003 review, against ISO/IEC 27001,
ISO/IEC 27005 and the NIST RMF, made ratings inherent and named who accepts a residual. Ids S, C,
F and R point to [fit-and-strain.md](fit-and-strain.md); scenario numbers point to
[stress-test.md](stress-test.md).

## 0003 follow-up: the categorization mapping dropped

The review's categorization mapping (D3, below) was dropped as over-complication.
`risk-criteria.applicability-mappings`, `#ApplicabilityMapping`, `#LevelGroups`, and their checks
`_levelClassificationDeclared` and `_mappingCatalogDeclared` are gone, with their three fixtures.
The organization context lost the mapping and the mapping reference it used; the store register
example lost its mapping, its `risk-criteria` and the control catalog reference only the mapping
used.

Applicability now comes from three places, and using more than one is normal (SP 800-53B
tailoring): categorization (a level a scope asset carries, as a fact), obligations (`guidance` and
`implements`) and risk assessment (`mitigates` tailors up, `accepts` tailors down). The Policy
author puts the level on the scope asset; a reviewer checks it against the class's classification.
How to link a register's categorization to a catalog's rigor levels is an open question in 0003.
Classifications, baseline impact, raise-never-lower and the high-water mark stay.

## 0003 review: inherent ratings, accepted residuals, categorization, context-only extends

Ported from proposal 0003 at enhancements commit a504965; terms and framing checked against
ae4b390. Its examples are fixtures here, copied verbatim (`good-proposal-0003-*.yaml`), and
validate.

**What moved, and why.** Each control is counted once, in the Policy, and each step of the flow is
something a tool can compute from the one before:

- **Inherent ratings** (D2). A register rates inherent risk: no control is counted, including ones
  already running. The Policy selects all the controls for its scope, not only new ones, and its
  residual is the target residual for that Policy version. A Policy version is a plan; evaluation
  and enforcement logs (Layers 5 and 6) are the evidence of whether its controls are live, and the
  audit of that version (Layer 7) concludes the actual residual from them. So a target residual is
  a claim the audit checks. Control results in an audit never change a rating; it
  changes only through a new assessment, which an audit can prompt; the risk owner can revisit a
  treatment at any time, in a new register version. This replaces round 3's ratings that counted
  controls already in place (C5 reopened and settled the other way). Rating values are unchanged except where
  the proposal changed them; rationales that counted a control were reworded.
- **Accepted residuals** (D1). A Policy residual records `accepted-by`, a role the Policy declares
  (`_residualAcceptorDeclared`), and `accepted`, a `#Datetime`; both required. That the role's
  holder is the register risk's accountable owner is a tool rule (0003 open question 45 asks how a tool
  matches holders across files). An acceptance's `authority` is required, so an acceptance needs
  `stakeholders` (`_acceptedAuthorityDeclared`).
- **Categorization mapping** (D3, since dropped; see above). `risk-criteria.applicability-mappings` lists, per
  classification, the exact applicability groups of a named control catalog a Policy must select
  (`#ApplicabilityMapping`, `#LevelGroups`). Listed, never ordered (0008). CUE checks the levels
  name declared classifications (`_levelClassificationDeclared`) and the catalog a declared
  mapping reference (`_mappingCatalogDeclared`). That the groups exist in the catalog, that a
  Policy's selection for each scope asset includes them, and the scope's high-water mark (per kind
  of harm, the maximum across the asset classes in the Policy's scope, in the role of FIPS 199 §3's
  system categorization without modelling a system) are tool rules.
- **Context-only extends** (D4). A child register inherits classifications, asset classes, risk
  categories and risk criteria, never risks or treatments. An asset class's `classification` and a
  risk's `group` and `asset-classes` became `#EntryMapping`s. A reference with the register's own
  id names a declared entry (`…Declared`), checked in every register, child or not; any other must
  name the parent (`…Parent`). Treatments always name the register's own risks and mitigations.
  That a child redeclares no parent id, and that the parent declares what a child names, are tool
  rules.
- **Criticality.** An asset class's `baseline-impact` raises its classification's and never lowers
  it. CUE checks it when the classification is the register's own (`_baselineNotLowered`); against
  a parent's classification it is a tool rule. At a504965 the proposal left the whole check to
  tools, as an advisory; it is being updated to make it a schema rule for the register's own
  classification and a tool rule, not an advisory, against a parent's (0003 open question 20).

**Cut.** The `extends == _|_` guards on the register's reference checks; the rule that `groups` is
required when a register that extends nothing lists risks (the own-id group check covers it);
`_scopeAssetClassCatalogIDs`, which let a child's scope asset name any declared mapping reference.

**Renamed checks.** `_assetClassificationValidation`, `_riskAssetClassValidation`,
`_groupValidation` and `_scopeAssetClassValidation` became `…Declared`;
`_scopeAssetClassReferenceDeclared` became `_scopeAssetClassParent`.

**Example data.** The tlp-storage register's risks gained an accountable owner (`risk-owner`, held
by `security-lead`, as in both Policies); its header and rationales say inherent; every residual
gained `accepted-by` and `accepted`; the organization context gained the classification mapping
(`confidential` to `tlp-amber`, `customer-personal` to `tlp-red`), since dropped. Fixtures: references qualified;
`good-risk-catalog-extends-treatment` became two bad fixtures, since a child treats only its own
risks; the stress 1 vector database register lists its own unrated risk; seven fixtures lost an
asset class baseline that sat below its classification (and the duplicate-classification fixture's
second entry now repeats the first's baseline, so it fails only on the duplicate id). New bad fixtures pin each own-id check in a
child register (`bad-risk-catalog-extends-own-*`).

**Strains removed:** S2 and the open question on what `extends` means for register risks;
C5 (inherent or controls counted), settled as inherent; the unchecked level against classification (one
half: the mapping is recorded, the check is a tool's; reopened when the mapping was dropped). **Added:** a residual's acceptor matched by
party id across files; the scope's high-water mark computed but checked against nothing (0003
open question 25); rules R38–R42 in [fit-and-strain.md](fit-and-strain.md).

**Still CUE-only.** Every new reference check, `_baselineNotLowered` and
`_acceptedAuthorityDeclared` with no stakeholders; JSON Schema carries the required
`accepted-by`, `accepted` and `authority`, and the `#EntryMapping` shapes.

## Round 3: treatment in the register, asset scope, weight and degree

**What moved, and why.** The model follows how a risk owner works. Capabilities and threats are
shared. The register catalogs the assets, their value and the capabilities that expose them, rates
risk with controls in place counted (inherent since the 0003 review), and decides the treatment. The Policy chooses the requirements that carry that
decision and states the residual they leave. So:

- Treatment (mitigated, accepted, shared, and now avoided) moved from the Policy to the register.
  A Policy has no `risks`; it has `residuals`, one per register treatment it cites.
- Scope is a list of assets: resources matched as instances of a register asset class, each with
  the applicability groups it carries. A level applies because an asset carries it. `#Dimensions`
  moved onto asset classes in the register.
- A justification names what a control `implements` (a selected guideline) or `mitigates` (a
  register treatment). Guidance selections are obligations, each with a `binding`.
- Acceptance criteria are bounds (`min`, `max`, `values`), and a Policy plan names the criteria it
  measures. Ratings count the controls in place (replaced by inherent ratings in the 0003 review).

**Cut.** The scoring matrix, degree definitions, `band`, `#AssessmentPlan.priority`, the
Policy's `risks` and its direction checks, `within-tolerance`, and the criterion `operator`.

**Names and churn.** `profile` became `requirements`, with `guidance` and `controls`. `binds` became
`binding` (Legal, Contractual, Organizational, Voluntary). A scope asset has `resources` and
`applicability`, and `scope.out` holds exclusions with a reason. `residuals` are flat. A register
extends one parent, like a Policy; the prototype keeps a one-element list with a check, since the
JSON Schema generator cannot express a list limit, and the published shape is open. An acceptance needs a `justification`. The AuditLog gained
`observations` for observations and strengths. Kept from main to cut churn: `target-id` and the
`appetite` enum, now optional beside `max-severity`. Kept from earlier rounds: `weight`, `degree`,
`implements`, `mitigates` and plan `criteria`.

**Strains removed:** S14 (appetite and tolerance), S24 (matrix shape), C5 (inherent or controls counted).
**Widened:** S10 (every `mitigates` direction is a tool rule) and S19 (a mitigation no Policy
carries is a cross-file rule). **Added:** S33–S38 and tool rules R29–R37: a register per differing
decision, the level check with no assets, catalog-reason selections, whole-document binding sources,
unmeasured criteria, inherited guidance. **Open:** what `extends` means for register risks and
treatments, and the questions above.

**Still CUE-only.** One register parent: the list type stays, because the JSON Schema generator
rejects the `maxItems` a one-element list exports, so `_singleParent` enforces it. The new reference,
uniqueness and bound checks are hidden fields, also CUE-only.

## Round 2 (history)

### What changed and why

- **The RiskCatalog is the risk register** (W1): the output of the risk assessment, with inherent
  ratings only. ISO 31000 and ISO 27005 separate assessment from treatment.
- **The Policy keeps treatment** (W2): it is the SoA plus treatment decisions. On #636 one register
  is shared by several Policies, each treating the same risk its own way.
- **One-way flow** (W3): no RiskCatalog names a Policy. This settles the #636 cycle (F11).
- **Mitigations list no controls** (W4): a Risk justification on a profile entry is the only link
  from a control to a risk. One link, not two that can disagree.
- **Weights in the profile** (W5): on an item, overridable per entry. Across items the highest wins
  (controller ruling; 0008 OQ 14).
- **Scoring in the Policy** (W6): `adherence.scoring`, a 16-cell weight × degree matrix.
- **Findings use degree, weight and band** (W7): `severity` is gone. A control finding's weight is
  the highest among its requirements that did not pass (controller ruling; 0013 OQ 1).
- **Every Not Compliant control finding states a degree** (W12), with or without a residual.
- **Severity leaves findings everywhere** (W13): the #626 core drops `severity` and carries
  `degree`; `weight` and `band` sit on `#AuditFinding`. Risk severity lives only on `#Risk`.
- **Attack surface and threat model are named as inputs** (W8): no new artifact.
- **`extends` replaces `imports`** (W10, W11): one parent, add-only, and the child inherits only
  the parent's resolved requirement set. Its own risks, treatments, plans, weights and scoring cover
  everything it governs. A baseline is a floor; removing a requirement needs an exception against
  the parent's risk acceptance.

### Strains removed

- S5: mitigation controls versus imported rules. No controls on mitigations, no imports.
- S9: where a finding's severity comes from. The Policy's weights and matrix decide, and the #626
  core carries no severity (W13).
- S23: a finding's kind was inferred from whether it had a residual. Rule 5 is now strict (W12);
  the exemption is a 0013 open question.
- S18, in part: treatments no longer name controls.
- R4: controls in the resolved selection.
- The #636 cycle (F11).

### Strains added

- S19: a mitigation can treat nothing, and nothing checks it (scenario 11).
- S20: a requirement with two reasons is selected twice (scenarios 5, 12, J14).
- S21: weights only go up, across items and under `extends` (scenario 3).
- S22: weight is per requirement and degree per control; "did not pass" is undefined (scenario 4).
- S24, S25: the matrix may be inverted; unweighted findings cannot be ranked (scenarios 9, 10).
- S26: the attack surface has no single artifact (W8, J16).
- S27, C5: the flow is one-way only by version pins, and whether ratings count controls in place is unresolved
  (scenario 7).
- S28–S32: one rating for every scope, no pending decisions in the SoA, supporting others'
  obligations, one category per risk, no detectability (scenario 1, J1, J2, J12, J13, J18).
- R19–R28: new tool rules, including weight and band against the Policy, the add-only rules, and
  plans a child restates for inherited requirements.

### What stays open

- What `extends` means for register risks (S2, scenario 8).
- What status means for a risk finding (S8).
- Direction of item-level Risk justifications (S10, scenario 6).
- Everything in the first round's contradictions C1–C4.

The full list of proposed changes is the closing list of [stress-test.md](stress-test.md).
