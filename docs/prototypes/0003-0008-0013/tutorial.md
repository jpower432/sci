# Tutorial: one storage service through proposals 0003, 0008 and 0013

This walks one use case through the prototype of the three draft proposals: a cloud provider's
managed object storage service that holds TLP-classified data. It follows the order a risk owner
works in. Shared capabilities and threats come first, then the assets and what they are worth,
then the risks, rated before any control, and the treatment decided for each, then the Policy that
selects the controls and states the target residual the risk owner accepts, and last the audit of
that Policy version, which records the actual residual. Its results feed the next Policy version;
they never change a register rating.

Every artifact shown is checked in under [`examples/tlp-storage/`](../../../examples/tlp-storage/)
or `test/test-data/`, and validates against the prototype schema. The YAML excerpts are copied
from the files unchanged. Where the drafts fit, strain or contradict, see
[fit-and-strain.md](fit-and-strain.md). Where the model was pushed to its edges, see
[stress-test.md](stress-test.md). What changed between rounds is in [soa-delta.md](soa-delta.md).

## The flow

```
Layer 2 capabilities and threats (shared)  ─┐
Asset classes and classifications (value)  ─┴─► Risk register (RiskCatalog)
                                                 assets in scope, inherent ratings, risk criteria,
                                                 treatment per risk: mitigate, accept, share, avoid
                                                          │
Catalogs (controls, guidance) ─┐                          ▼
Obligations (laws, contracts) ─┴─► Policy: scope assets · requirements (all the controls) ·
                                           residuals (target, accepted by the risk owner) · plans
                                                          │  (Policy vN is a plan)
Evaluation logs (Layer 5) ─┐                              ▼
Enforcement logs (Layer 6) ┴─► Audit of Policy vN (Layer 7): findings, observations, actual residual
                                                          │
                              next Policy version (controls, residuals)
                              next register version: a treatment, if the risk owner revisits it

register ratings: control results in an audit never change them;
only a new assessment does, which an audit can prompt
```

Within one release, artifacts are published in this order: register, Policy, evaluation logs,
audit. Each cites only artifacts before it, by version. No RiskCatalog names a Policy.

- **Risk register.** The RiskCatalog is the output of the risk assessment. It lists the assets
  assessed, the risks they face rated as inherent risk (before any control, including controls
  already running), and the treatment decided for each risk.
- **Policy.** The Policy says what it governs (scope assets and the applicability groups they
  carry), what it requires and why (`requirements`, which select every control that carries a
  mitigation, not only new ones), the residual its controls leave for each register treatment it
  cites and who accepted it (`residuals`), and how the controls are assessed (`adherence`). It
  decides no treatment. A Policy needs no register: one with no `residuals` is valid.
- **Audit.** Findings carry a degree and a weight. Observations and strengths sit apart from
  findings. A risk finding carries the actual residual the audit of this Policy version found, for
  a register treatment.

Three levels of one risk sit in three places: the inherent rating in the register (no control),
the target residual in a Policy version (every control it selects, as planned) and the actual
residual in the audit of that Policy version (the controls as they actually performed). A Policy
version is a plan: it records which controls are planned. Evaluation and enforcement logs (Layers 5
and 6) are the evidence of whether they are live, and the audit (Layer 7) concludes the actual
residual from them. So a target residual is a claim, and the audit checks it.

## Files

| Step | File | Type |
|---|---|---|
| 2 | [org-risk-catalog.yaml](../../../examples/tlp-storage/org-risk-catalog.yaml) | RiskCatalog, shared context only |
| 3–4 | [storage-risk-catalog.yaml](../../../examples/tlp-storage/storage-risk-catalog.yaml) | RiskCatalog, the storage risk register |
| 5 | [storage-controls.yaml](../../../examples/tlp-storage/storage-controls.yaml) | ControlCatalog with TLP levels |
| 6 | [org-baseline-policy.yaml](../../../examples/tlp-storage/org-baseline-policy.yaml) | Policy, extended by the next two |
| 6 | [storage-policy-tlp-amber.yaml](../../../examples/tlp-storage/storage-policy-tlp-amber.yaml) | Policy for telemetry buckets |
| 6 | [storage-policy-tlp-red.yaml](../../../examples/tlp-storage/storage-policy-tlp-red.yaml) | Policy for customer export buckets |
| 7 | [eval-export-bucket-2026-12-15.yaml](../../../examples/tlp-storage/eval-export-bucket-2026-12-15.yaml) | EvaluationLog, Policy selection |
| 7 | [eval-dev-config-run-2026-12-15.yaml](../../../examples/tlp-storage/eval-dev-config-run-2026-12-15.yaml) | EvaluationLog, configuration selection |
| 8 | [audit-tlp-red-2026q4.yaml](../../../examples/tlp-storage/audit-tlp-red-2026q4.yaml) | AuditLog of the red Policy |

Three fixtures fill gaps the example leaves: `good-stress-j1-one-threat-four-risks.yaml`
(capabilities and threats), `good-risk-catalog-avoided.yaml` (an avoided risk) and
`good-audit-log-observations.yaml` (observations). All are under `test/test-data/`.

## 1. Shared capabilities and threats

Capabilities and threats live in Layer 2 catalogs, so many registers can share them. A register
links them to what it protects. An asset class names the capabilities it relies on, which are the
routes threats reach it by:

```yaml
  - id: customer-personal-data
    title: Customer personal data
    description: Names, addresses and contact details of customers.
    capabilities:
      - reference-id: web-business-capabilities
        entries:
          - entry-id: CAP-VPN-ACCESS
```

Each risk can name the threats behind it:

```yaml
    threats:
      - reference-id: web-business-threats
        entries:
          - entry-id: THR-PROD-NETWORK-ACCESS
```

(`good-stress-j1-one-threat-four-risks.yaml`.) These links are the attack surface. No single
artifact holds it: capabilities sit in Layer 2 catalogs and asset classes in the register. Whether
a listed threat reaches an asset class's capabilities is a tool check. The TLP example sets
neither.

## 2. Assets and their value

The organization keeps one RiskCatalog that rates nothing. It holds the context every scoped
register's assessment uses: classifications, asset classes, risk categories and risk criteria.

**Classifications** give a baseline impact per kind of harm:

```yaml
  - id: customer-personal
    title: Customer Personal
    description: Personal information about customers
    baseline-impact:
      confidentiality: Critical
      integrity: High
      availability: High
```

**Asset classes** are kinds of primary asset. Each carries a classification, which is its value
for rating, and `dimensions` that describe it:

```yaml
  - id: customer-exports
    title: Customer Exports
    description: Bulk exports of customer records produced for download
    classification:
      reference-id: tlp-org-risk-context
      entry-id: customer-personal
    owner:
      responsible: [data-owner]
      accountable: [data-owner]
    dimensions:
      technologies:
        - Managed object storage
      sensitivity:
        - customer-personal
```

The classification is a reference that names its register, here the organization context's own
id. A register that extends this one names the same classification with this id, so a pipeline
resolving it knows which register defines it. A reference with the register's own id must name an
entry it declares (`_assetClassificationDeclared`); any other must name the register it extends
(`_assetClassificationParent`).

An asset class can set its own `baseline-impact` to raise its classification's where its business
function says so. It never lowers it: the schema compares the two when the classification is the
register's own (`_baselineNotLowered`), and a tool does when it is the parent's. The result is the
class's criticality.

`dimensions` keeps main's fields: technologies, geopolitical, sensitivity, users and groups. They
describe the class and never select requirements. `sensitivity` values are classification ids from
the scheme, and the schema checks that they are declared. Telemetry is classified `confidential`.

**Risk criteria** hold the scales, the matrix and score mappings. A tool computes a Policy scope's
high-water mark: per kind of harm, the highest criticality among the scope's asset classes (FIPS 199
§3 takes the maximum across a system's information types).

The register does not say which control level a classification calls for. The Policy author puts
the level on the scope asset, and a reviewer checks it against the class's classification. How to
link the two is an open question in 0003.

**Risk categories** state an appetite and a tolerance:

```yaml
  - id: CAT-SECURITY
    title: Security Risk
    description: Risks arising from unauthorized access, data breaches, or exploitation of system vulnerabilities
    # appetite is the category's attitude to risk; max-severity is the tolerance ceiling
    # residuals are judged against. A residual above it is out of tolerance, which a tool derives.
    appetite: Low
    max-severity: Medium
```

`appetite` is optional, with main's values (Minimal, Low, Moderate, High). It states attitude only.
`max-severity` is the tolerance on the `#Severity` scale, and the only thing a residual is judged
against. A residual is within tolerance when its severity is at most this; that is derived by a
tool, not stated.

## 3. Threat landscape and inherent risk

The storage service's RiskCatalog is its risk register. It extends the organization context, which
is its one parent:

```yaml
extends:
  - reference-id: tlp-org-risk-context
```

The decided design is a single mapping, the same shape as a Policy's `extends`
(`extends: {reference-id: ...}`). The prototype keeps the one-element list `#Catalog` declares and
enforces one parent with a check, because the JSON Schema generator cannot express a list limit.
Which shape is published is an open question.

The child inherits the parent's context only: classifications, asset classes, risk categories and
risk criteria. It never inherits the parent's risks or treatments, and it may not redeclare a
parent's id; that needs the parent, so it is a tool rule.

It lists the assets it assesses: real resources, matched as instances of an organization asset
class.

```yaml
scope:
  assets:
    - id: "export-buckets"
      asset-class:
        reference-id: "tlp-org-risk-context"
        entry-id: "customer-exports"
      resources:
        ids:
          - "export-bucket-*"
        environments:
          - "production"
```

The second asset is `telemetry-buckets`. The capabilities exposing each asset come from its class.
An asset's `reference-id` names this register or the one it extends: with this register's id the
schema checks the class is declared here (`_scopeAssetClassDeclared`); otherwise it must be the
parent (`_scopeAssetClassParent`), and a tool checks the class exists there.
Then each risk is rated once for this scope:

```yaml
  - id: RISK-EXPORT-DISCLOSURE
    title: Disclosure of Customer Exports
    description: A customer export bucket is made readable by unauthorized parties.
    group:
      reference-id: tlp-org-risk-context
      entry-id: CAT-SECURITY
    asset-classes:
      - reference-id: tlp-org-risk-context
        entry-id: customer-exports
    harm: Confidentiality
    consequence: Regulatory notification, customer harm, and loss of trust.
    impact: Critical
    likelihood: Possible
    severity: High
    method: Organization matrix, risk-criteria version 1.0.0
    rationale: Exports hold customer personal data, and with no control counted, public exposure is plausible through a misconfigured bucket or a stolen key.
    owner:
      responsible: [risk-owner]
      accountable: [risk-owner]
```

- `severity` is the inherent level of risk for this scope, before any control, including controls
  already running. The Policy selects all those controls and its target residual counts them, so
  each control is counted once. Critical impact and Possible likelihood give High under the
  organization's matrix. Whether the cell matches is a tool check.
- Control results in an audit never change a rating; it changes only through a new assessment,
  which an audit can prompt.
- A rating is all or nothing. Set any of `impact`, `likelihood` or `severity` and all three plus
  `rationale` are required. An unrated risk is valid.
- `consequence` is the prose narrative. `impact` is the `#Impact` rating.
- `scope` is required once risks are listed.
- `group` and `asset-classes` name the parent, so the schema checks only that the parent is the
  register this one extends (`_riskGroupParent`, `_riskAssetClassParent`). Whether the parent
  declares `CAT-SECURITY` and `customer-exports` is a tool rule. A reference with this register's
  own id is checked here even though it extends another (`_riskGroupDeclared`,
  `_riskAssetClassDeclared`).
- `owner` names the accountable role. A Policy's residual names the role that accepted it, and a
  tool checks that its holder is this risk's accountable owner (step 6).

The other risks are RISK-TELEMETRY-TAMPER (Low), RISK-EXPORT-LOG-LOSS (Low), RISK-KEY-COMPROMISE
(Medium) and RISK-STORAGE-VULN (Medium).

## 4. Treatment decisions

The register records the treatment decided for each risk, in four lists: `mitigated`, `accepted`,
`shared` and `avoided`. Treatment ids are unique across all four, because a Policy names a
treatment by id alone. Every treatment names a risk of this register, checked here
(`_treatmentRiskDeclared`): a register that extends another inherits no risks, so it treats only
its own.

**Mitigated.** A mitigation lists no controls. The controls that carry it are the Policy control
selections whose justification `mitigates` it (step 6).

```yaml
    - id: MIT-STORAGE-VULN
      risk: RISK-STORAGE-VULN
      description: Scan the service weekly and remediate findings that fall outside the accepted bound.
```

**Accepted, within criteria.** What that mitigation leaves is accepted below CVSS 7.0:

```yaml
    - id: ACC-VULN-BELOW-7
      target-id: MIT-STORAGE-VULN
      risk: RISK-STORAGE-VULN
      justification: Findings scored below 7.0 are fixed in the platform's regular release cycle, which is accepted instead of out-of-band patching.
      authority:
        - risk-owner
      # The bound follows CVSS's own bands: 6.9 is the top of Medium, so a finding under 7.0 is inside
      # this acceptance and one at 7.0 or above (High or Critical) is not. The red Policy's vulnerability
      # scanning plan names this criterion and records the measured cvss-score.
      criteria:
        - id: CRIT-CVSS-BELOW-7
          description: Accepted only for findings with a CVSS score below 7.0.
          parameter: cvss-score
          max: 6.9
      review:
        frequency: P6M
        next-review: "2027-06-21T00:00:00Z"
```

- `target-id` names the mitigation whose remainder this acceptance covers. It must be one of this
  register's mitigations, whether or not the register extends another.
- `justification` and `authority` are required. `authority` names declared stakeholder roles, so
  an acceptance needs `stakeholders`.
- A criterion is a bound on a named parameter: `min`, `max` (both inclusive) or `values`, at least
  one of them. A bound that excludes a value is written as the step below it, so "under 7.0" is
  `max: 6.9`. The register holds only the bound. It names no Policy, so the Policy plan that
  measures the criterion names it (step 6). Criterion ids are unique across the register.

RISK-EXPORT-LOG-LOSS is accepted outright (ACC-LOG-STREAMING), bounded by CRIT-LOG-RETENTION with
`min: 365`.

**Shared.** The party must be a declared stakeholder party. A share has no residual of its own.

```yaml
  shared:
    - id: SHR-EXPORT-BREACH-COST
      risk: RISK-EXPORT-DISCLOSURE
      party: cyber-insurer
      agreement:
        reference-id: cyber-insurance-agreement
      justification: The insurer carries the financial cost of a notified breach of customer exports.
```

**Avoided.** The example avoids nothing. `good-risk-catalog-avoided.yaml` ends the activity behind
a risk:

```yaml
  avoided:
    - id: AVD-PUBLIC-SHARE
      risk: RISK-PUBLIC-SHARE
      justification: Public share links are switched off for the service, so no bucket can be shared publicly.
```

That no in-scope asset still carries an asset class the avoided risk harms is a tool rule.

A risk may carry more than one treatment kind. RISK-EXPORT-DISCLOSURE is mitigated and shared;
RISK-STORAGE-VULN is mitigated, with the remainder accepted. A register holds one decision set per
risk, so scopes that treat a risk differently use separate, scoped registers. The red and amber Policies
treat no risk differently, so they share this one.

## 5. The catalog's levels

The control catalog declares `tlp-clear`, `tlp-amber` and `tlp-red` as top-level
`applicability-groups`. Each assessment requirement lists every level it binds at. Nothing is
computed from the order of the levels.

A stacking requirement lists all three:

```yaml
      - id: TLP.ENC.AR01
        text: Objects MUST be encrypted at rest.
        applicability: [tlp-clear, tlp-amber, tlp-red]
```

A replacing pair lists one level each, so a red bucket is held to 90 days and not also to 180:

```yaml
      - id: TLP.KEY.AR01
        text: Encryption keys MUST be rotated within 180 days.
        applicability: [tlp-amber]
      - id: TLP.KEY.AR02
        text: Encryption keys MUST be rotated within 90 days.
        applicability: [tlp-red]
```

TLP.ENC.AR02 states a precondition in its text: "If cross-region replication is configured".
Step 7 uses it.

## 6. The Policy

Three Policies govern the service: an organization baseline, and red and amber Policies that
extend it.

### Scope: assets and their applicability

The red Policy governs the export buckets. Its scope asset names the same resources as the
register's, and adds the applicability decision:

```yaml
  assets:
    - id: "export-buckets"
      asset-class:
        reference-id: "tlp-org-risk-context"
        entry-id: "customer-exports"
      resources:
        ids:
          - "export-bucket-*"
        environments:
          - "production"
      applicability:
        - "tlp-red"
```

- `applicability` lists the applicability groups the asset carries. A level applies because an
  in-scope asset carries it, so a level needs no justification. When the scope names assets, every
  level a requirements item selects must be one some asset carries (`_levelCarriedByAsset`).
- The asset class must come from a declared RiskCatalog. Whether the class exists there is a tool
  rule.
- Facts about the asset, such as its dimensions and classification, belong to its class in the
  register. Whether `tlp-red` suits a `customer-personal` class is checked in review (step 2).
- Scope never selects requirements.

`scope.out` carves resources out and says why. The example uses none.
`good-policy-scope-exclusion.yaml` does:

```yaml
  out:
    # carves part of the source-repositories asset out; which assets an exclusion overlaps is a tool rule
    - resources:
        uris:
          - "https://github.com/ossf/*-sandbox"
      reason: "Sandbox repositories hold no released code and are not governed by this Policy."
```

### Requirements: guidance and controls

`requirements` is the Policy's requirement set. It is what an extending Policy inherits. These are
not Layer 2 assessment requirements. It has two lists. `guidance` adopts obligations. `controls`
selects controls.

The baseline adopts one guideline, SG-3, and selects two requirements by id:

```yaml
requirements:
  guidance:
    # The guideline is the obligation. It is the organization's own guidance, so it binds by the
    # organization's own mandate.
    - reference-id: org-security-guidance
      entries:
        - entry-id: SG-3
      binding:
        mode: Organizational
        text: Organization security guidance requires data at rest to be protected, and every storage service adopts it.
  controls:
    - reference-id: tlp-storage-controls
      entries:
        # Both requirements bind at every TLP level, so the baseline adopts them for every storage service.
        - entry-id: TLP.ENC.AR01
          justification:
            text: Encryption at rest is how storage services protect data at rest.
            implements:
              reference-id: org-security-guidance
              entry-id: SG-3
        # the catalog carries the reason for this one, so the entry needs no justification
        - entry-id: TLP.ACC.AR01
```

- A guidance selection is an obligation. `binding` says why it applies here: its `mode` is Legal,
  Contractual, Organizational or Voluntary, with an optional `source` clause and a `text`. It has
  no weight and no justification. A guidance exclusion gives text only.
- A control justification names what the selection `implements`, `mitigates`, or both, plus
  `text`. `implements` names a guideline in a guidance catalog that this Policy's
  `requirements.guidance` selects. `mitigates` names a register mitigation. An exclusion's
  justification instead names the register acceptance it relies on, in `accepts`.
- An item must set `applicability`, `entries`, or both. There is no whole-catalog default.

The red Policy extends the baseline and adopts the `tlp-red` level. Item A selects the level at
weight High and excludes one requirement under the register's acceptance:

```yaml
    # item A: every requirement at the red level, minus the one the accepted risk covers; weight High is the default for the item
    - reference-id: tlp-storage-controls
      weight: High
      applicability:
        - tlp-red
      # red applies because the customer-exports asset in scope carries tlp-red in its applicability
      exclusions:
        - entry-id: TLP.ACC.AR03
          justification:
            text: Streaming access logs to a separate account is not built for export buckets, and the remaining log-loss risk is accepted.
            accepts:
              reference-id: "tlp-storage-risk-assessment"
              entry-id: "ACC-LOG-STREAMING"
```

An exclusion always needs a justification. It may name the acceptance it relies on in `accepts`, or
give text alone when the reason is the catalog's own. That is a planned acceptance, not an
exception (`Waived`). The schema checks that an exclusion never sets `mitigates` and a selection
never sets `accepts` (`_exclusionNamesNoMitigation`, `_acceptsOnExclusionOnly`). Whether the named
treatment is an acceptance needs the register, so it is a tool rule.

Item B ties a requirement item A already selects to a register mitigation, and raises its weight:

```yaml
    # item B: no new selection. TLP.KEY.AR02 is already selected by item A; this item raises its
    # weight and names the mitigation it serves
    - reference-id: tlp-storage-controls
      entries:
        - entry-id: TLP.KEY.AR02
          weight: Critical
          justification:
            text: A rotated key limits how long a disclosed export link or key stays useful, which the disclosure treatment relies on.
            mitigates:
              reference-id: "tlp-storage-risk-assessment"
              entry-id: "MIT-EXPORT-DISCLOSURE"
```

Item C does the same for three more requirements: TLP.VUL.AR01 for MIT-STORAGE-VULN, TLP.EXP.AR01
for MIT-EXPORT-DISCLOSURE, and TLP.KEY.AR02 for MIT-KEY-COMPROMISE. TLP.KEY.AR02 carries two
mitigations, and a justification names one, so it is named in both items B and C. A justification
belongs to one selection, so a level-selected requirement needs a second item to carry a mitigation
(stress scenario 12). The controls that carry a mitigation are a view derived from these
justifications. Nothing in the schema checks that every mitigation has one (stress scenario 11); a
tool that reads the register and its Policies together does. In this example every mitigation is
carried: the amber Policy's item C ties TLP.KEY.AR01 and TLP.VUL.AR01 to the two mitigations whose
risks also harm telemetry. The amber Policy has no plan for the CVSS criterion, so its residual for
MIT-STORAGE-VULN relies on remediation alone.

**Weights.** `weight` (Low, Medium, High, Critical) says how much a requirement matters in this
Policy's scope. An item sets a default; an entry overrides it. A requirement reached by several
items takes the highest weight, so item B raises TLP.KEY.AR02 from High to Critical. There is no
scoring matrix: ranking findings by weight and degree is a tool view.

**Tailoring up (amber).** Within one item, entries, applicability and exclusions intersect, so an
amber item cannot also name a red-only requirement. Several items for one catalog are united. The
amber Policy's item B adds TLP.ACC.AR02, a red-only requirement, for a mitigation:

```yaml
    # item B: one requirement only the red level carries, added for the tampering risk
    - reference-id: tlp-storage-controls
      entries:
        - entry-id: TLP.ACC.AR02
          weight: High
          justification:
            text: A year of retained access logs lets a reviewer detect altered telemetry.
            mitigates:
              reference-id: "tlp-storage-risk-assessment"
              entry-id: "MIT-TELEMETRY-TAMPER"
```

Tailoring up with TLP.KEY.AR02 instead would have selected both halves of the replacing pair. The
schema cannot stop that without reading the catalog.

**Extends.** `extends` names one Policy. The child inherits the parent's resolved requirement set
only, and may only add: requirements, higher weights. The parent's residuals, plans and weights are
not inherited. The schema checks that the parent is a declared mapping reference; the add-only
rules need the parent, so tools check them.

### Residuals

For each register treatment it cites, the Policy states the residual its controls leave, and the
risk owner accepts it. This is the target the audit checks:

```yaml
  - treatment:
      reference-id: "tlp-storage-risk-assessment"
      entry-id: "MIT-STORAGE-VULN"
    severity: Medium
    likelihood: Unlikely
    rationale: Weekly scans leave open only findings below CVSS 7.0, which the register accepts (ACC-VULN-BELOW-7) until the next platform release.
    accepted-by: risk-owner
    accepted: "2026-12-01T00:00:00Z"
```

The register must be a declared mapping reference, and a Policy states one residual per treatment.
`accepted-by` and `accepted` are required, and `accepted-by` must be a role the Policy declares
(`_residualAcceptorDeclared`). That a party holding it is the party the register assigns to the
risk's accountable owner needs both files, so it is a tool rule: here `risk-owner` is held by
`security-lead` in both. Whether the treatment exists and is a mitigation or acceptance is a tool
rule. So is tolerance: the MIT-EXPORT-DISCLOSURE residual is Medium, within CAT-SECURITY's
`max-severity` of Medium. The residual counts the controls the Policy ties to the treatment with
`mitigates`, because the register's rating counts none. A control inherited from the baseline
through `extends` counts only when this Policy ties it to the treatment with its own `mitigates`.

### Assessment plans that name criteria

The scanning plan measures the register's acceptance bound:

```yaml
    - id: PLAN-VULN-SCAN
      reference-id: tlp-storage-controls
      entry-id: TLP.VUL.AR01
      frequency: weekly
      evaluation-methods:
        - id: EM-VULN-SCAN
          type: Behavioral
          mode: Automated
          description: Scan the storage service and record the highest CVSS score among open findings.
      # This plan measures the register's acceptance bound CRIT-CVSS-BELOW-7 (cvss-score, max 6.9).
      # A finding under 7.0 is inside the acceptance; one at 7.0 or above is not, and must be remediated
      # under MIT-STORAGE-VULN.
      criteria:
        - reference-id: tlp-storage-risk-assessment
          entry-id: CRIT-CVSS-BELOW-7
      parameters:
        - id: cvss-score
          label: Highest CVSS score among open findings
          description: The highest CVSS v3 base score among open findings, measured at each scan and compared by the acceptance criterion.
```

`criteria` names register criteria, so the link runs from Policy to register. The schema checks
that the register is declared. That the criterion exists, and that its `parameter` matches one of
the plan's parameters, are tool rules.

## 7. Evaluation

**A run under the red Policy.** The export bucket's EvaluationLog records the selection once:

```yaml
selection:
  source: Policy
  policy:
    reference-id: storage-policy-tlp-red
  catalogs:
    - reference-id: tlp-storage-controls
      applicability:
        - tlp-red
```

With `source: Policy`, `policy` is required. Requirements the selection leaves out are absent
from the log. TLP.KEY.AR01 is not at `tlp-red`, and TLP.ACC.AR03 is excluded, so neither has an
entry. Absent means filtered, not `Not Applicable`.

**The `Not Applicable` precondition.** Replication is not configured on this bucket, so the
precondition in TLP.ENC.AR02's text is false:

```yaml
        description: Verify that replicas are encrypted with a customer-managed key.
        result: Not Applicable
        message: Cross-region replication is not configured on the bucket, so the precondition of the requirement is false
```

The evaluator found a precondition of the requirement false on this target and named it. It is
not a Statement of Applicability exclusion; that is the requirements' job. Rotation fails: "The
key was last rotated 134 days ago".

**A run chosen by configuration.** A development bucket is evaluated with no Policy. The run's
own configuration picked `tlp-clear`:

```yaml
selection:
  source: Configuration
  catalogs:
    - reference-id: tlp-storage-controls
      applicability:
        - tlp-clear
```

With `source: Configuration`, `policy` is forbidden. Each assessment's `applicability` is not the
selection: it lists every group the requirement belongs to, copied from the catalog.

## 8. The audit

The AuditLog audits the red Policy for one export bucket, `export-bucket-main`, Q4 2026. It names one
`policy` and one `target`, and records verifications, findings, observations and an opinion. An
AuditLog is one target against one Policy version, so everything it concludes is for that bucket.
The target must fall within the Policy's scope, a tool rule: it matches the `export-bucket-*`
selector.

**Verifications are the resolved selection.** The file's header works the set out by hand from the
catalog, the inherited baseline and the red requirements: seven requirements, one verification
each. Nothing checks that they are the right seven; that needs the Policy, its parent and the
catalog. Each verification copies the requirement's weight from the Policy:

```yaml
      requirement:
        reference-id: tlp-storage-controls
        entry-id: TLP.KEY.AR02
      text: "Encryption keys MUST be rotated within 90 days."
      weight: Critical
      plan:
        reference-id: storage-policy-tlp-red
        entry-id: PLAN-KEY-ROTATION
```

A verification bound to a plan carries at least one fidelity check, and a validation it cites must
cover its plan and method (0013 rules 3 and 8). The TLP.VUL.AR01 verification reports the
criterion: the highest open CVSS score is 6.4, under 7.0, so every open finding is inside
ACC-VULN-BELOW-7. The measured value sits in `rationale`; there is no structured field for it.

**Control findings: degree and weight.** TLP.KEY.AR02 is Not Satisfied, so a finding on its control
decides it:

```yaml
  - id: F-KEY-ROTATION
    control:
      reference-id: tlp-storage-controls
      entry-id: TLP.KEY
    risk:
      reference-id: tlp-storage-risk-assessment
      entry-id: RISK-KEY-COMPROMISE
    status: Not Compliant
    degree: Major
    # weight is the highest weight the red Policy gives the requirements of TLP.KEY that did not pass:
    # only TLP.KEY.AR02, which failed, and its entry sets Critical.
    weight: Critical
```

- `degree` (Minor, Moderate, Major, Total) is the auditor's judgment of how far the control fell
  short. Every Not Compliant finding that names a control states one, with or without a residual.
- `weight` is copied from the Policy: the highest weight among the control's requirements that did
  not pass. Whether it matches the Policy is a tool rule.
- No finding carries a severity or a band.

**Observations.** What the audit noted that decides nothing is kept apart from findings. The
example has none. `good-audit-log-observations.yaml` records one observation on a control and one
strength:

```yaml
observations:
  - id: OBS-DO-01
    type: Observation
    description: "The user guide does not say who reviews it."
    control:
      reference-id: OSPS
      entry-id: OSPS-DO-01
  - id: STR-01
    type: Strength
    description: "Evidence was collected automatically for every requirement."
```

Ids are unique across findings and observations, and an observation's control must cite a declared
reference.

**Risk findings: actual residual against the target.** The audit of red Policy 1.0.0 records the
actual residual on a finding of its own, pointing at the same register treatment as the Policy's
target residual:

```yaml
    residual:
      treatment:
        reference-id: tlp-storage-risk-assessment
        entry-id: MIT-EXPORT-DISCLOSURE
      assessed-risk:
        reference-id: tlp-storage-risk-assessment
        entry-id: RISK-EXPORT-DISCLOSURE
      target-residual: Medium
      actual: High
      likelihood: Possible
```

The target residual was Medium, within CAT-SECURITY's `max-severity` of Medium. The actual is High,
above it. Whether a residual is within tolerance is derived by a tool, not stated. The finding sits
on TLP.EXP, which passed and carries this mitigation, so its status is Compliant and it needs no
degree; the out-of-tolerance residual sits beside that status (S8). The opinion is `Passed with
Conditions`.

The actual residual is per target. The red Policy states four target residuals, and the audit
records an actual for each on this bucket: export disclosure High against Medium, key compromise
Medium against Low (on F-KEY-ROTATION), and log loss and vulnerabilities at their targets. A tool
checks this coverage: for each target the Policy governs and each target residual, an actual on a
finding, or the pair is reported unassessed, where a target residual pairs only with targets that
are instances of an asset class its risk names. The governed buckets are the resources the scope
selectors match, learned from outside Gemara, from an inventory or the targets of evaluation logs.
A view across all the export buckets is a tool roll-up over one audit per bucket.

## 9. The next release

The audit's results feed the next Policy, in a later release:

- **The next Policy version** takes the actual residual. The audit of red Policy 1.0.0 finds actual
  residual High against target Medium for RISK-EXPORT-DISCLOSURE (rotation at 134 days), so Policy
  1.1.0 must change the controls or the target residual the owner accepts.
- **The register's ratings do not change.** They are inherent and count no control, so control
  results have nothing to change in them. An audit that found the assessment itself wrong, such as a
  missed threat, would prompt a reassessment, and only that changes a rating. The actual High is at
  most the inherent High, as it must be.
- **A treatment may change.** The risk owner can revisit a treatment at any time, including after
  an audit, in a new register version. Whether that version may cite the audit is open.

`assessed-risk` names the register risk the actual residual is about; it informs no rating. The loop
closes without the register naming a Policy. Within a release the flow stays one-way only because
every mapping reference pins a version (stress scenario 7).

## What the schema checked, and what it left to tools

Inside one file the schema checked:

- declared references, including the parent Policy, scope asset classes, residuals, plan criteria
  and binding sources;
- in a register, every reference that can reach a parent (a classification, a risk's group and
  asset classes, a scope asset's class): with the register's own id it names a declared entry,
  otherwise it names the parent, in a register that extends another or not;
- an asset class's baseline impact no lower than its own classification's;
- a residual's `accepted-by` role declared, and `accepted-by`, `accepted` and an acceptance's
  `authority` present;
- that a control's `implements` names a selected guidance catalog;
- that a selection's justification names `implements` or `mitigates`, never `accepts`, and an
  exclusion's never `mitigates`;
- that each selected level is carried by a scope asset, when the scope names assets;
- one residual per treatment;
- unique treatment and criterion ids in a register, treatments naming local risks, an acceptance's
  `target-id`, a bound on every criterion, declared authority roles and shared parties, and one
  register parent;
- the selection's source and policy, a degree on Not Compliant control findings, unique finding and
  observation ids, and every one-file rule of 0013.

Everything that needs a second file is left to tools: resolving the selection; the add-only rules
of `extends`; whether a cited treatment exists and has the right kind; which controls carry a
mitigation; residuals against tolerance; criteria against plan parameters; avoided risks against
scope; weight against the Policy; resource matching; the parent's ids and that a child redeclares
none of them; a residual's acceptor against the risk's accountable owner; the scope's high-water
mark; method
membership in a plan; an actual residual for each governed target and each target residual whose
risk names the target's asset class, or an unassessed report; an audit's target within its Policy's scope; and aliases in different files
matched by the referenced artifact's `metadata.id` and `version`. [fit-and-strain.md](fit-and-strain.md) lists each one under "Rules the schema cannot carry".
