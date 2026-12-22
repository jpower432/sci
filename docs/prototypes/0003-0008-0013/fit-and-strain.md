# Fit and strain: proposals 0003, 0008 and 0013 built together

The prototype builds the Design Details of three drafts in the gemara CUE schema, made consistent
with each other, and walks one use case through them ([tutorial.md](tutorial.md)). These notes
record where the drafts fit, where they strain, and where they contradict. Drafts read on
2026-12-21:

- **0003** Assets, risk assessment and residual risk: README and parts 1–3, since merged into one
  README. References below use the merged README's use cases, sections and open-question numbers.
- **0008** Applicability and cross-artifact selection: README, working copy.
- **0013** Verifications, findings and opinion in the AuditLog: README.

Each item names the proposal and section, what the draft says, what the prototype did (a design
decision, or a file), and what it costs. Strains lead with the items most
likely to change a proposal. "The schema" means the prototype's CUE.

**Round 2.** The second round makes the flow one-way: register, Policy, evaluation logs, audit
(design W1–W11; summary in [soa-delta.md](soa-delta.md)). Items it removed or changed are marked
"Round 2" in place; the first-round text stays below the mark. New items take the next free id and
cite the [stress-test.md](stress-test.md) scenario behind them (numbers 1–12, and cases J1–J19
from the #636 discussion).

**Round 3.** The third round moves treatment into the register, makes scope a list of assets with
the applicability groups they carry, and cuts scoring to weight and degree (summary in
[soa-delta.md](soa-delta.md)). Items it changed are marked "Round 3" in place, using the round 3
field names: `requirements` (with `guidance` and `controls`), `binding`, scope asset `resources` and
`applicability`, flat `residuals`. Earlier text is history and keeps the names of its round, such
as `profile`, `risks` and `basis`. New items are S33–S38 and R29–R37.

**0003 review.** After an adversarial review of 0003 against ISO/IEC 27001, ISO/IEC 27005 and the
NIST RMF (proposal commit a504965): ratings are inherent, a residual records who accepted it and
when, the register's risk criteria map classifications to control levels, and a child register
inherits context only, with qualified references (summary in [soa-delta.md](soa-delta.md)). Items
it changed are marked "0003 review" in place. New rules are R38–R42. The mapping was later dropped
(2026-12-22) as over-complication, which retires R39; how to link a register's categorization to a
catalog's levels is an open question in 0003.

## Fits

**F1. Actual residual moves to the finding.**
0003 (Actual residual) puts `#ActualResidual` on `#AuditResult`; 0013 (Relationship to 0003) removes
`#AuditResult` and moves the field to `#AuditFinding`. The prototype did that and added
`assessed-risk`, naming the RiskCatalog risk the actual informs, which closes the
monitor-and-review loop without a catalog pointing at a Policy. Cost: `assessed-risk` is in neither
draft.
Round 2, changed: the link holds, but its comment ("the RiskCatalog risk whose rating this actual
informs") overstates it. The actual residual feeds the next Policy. Only exposure and threat
evidence feed the next register version, because a register that took in a control failure would
count it twice against an inherent rating. See S27 (scenario 7).
Round 3, changed: `#ActualResidual.treatment` names a register treatment, the same one the
Policy's residual names. `assessed-risk` stays, with the same wording. Ratings now count controls in
place (C5), so the "count it twice" argument no longer settles what feeds the register (S27).
0003 review, changed: ratings are inherent again, and an audit never feeds a register rating. The
audit of a Policy version records the actual residual against that version's target residual, and
it feeds the next Policy version. `assessed-risk` is reworded: it names
the risk the actual is about and informs no rating (0003 open question 53, settled).

**F2. The audit carries the resolved selection.**
0008 Open Question 8 asks whether a log should carry the resolved selection, and notes that an
audit needs it. 0013 verifications are one per governed requirement, so the AuditLog is where the
resolved set lands. Cost: in the example it is derived by hand and nothing checks it (R2).

**F3. Imported rules are verified.**
0013 says "every requirement the policy governs"; 0008 brings imported Policies in whole. The red
audit verifies the baseline's TLP.ENC.AR01 and TLP.ACC.AR01 and judges the baseline's guideline
SG-3 under `coverage`. Cost: a Policy cannot tailor down an imported rule; accepting the risk of a
baseline requirement needs a different baseline.
Round 2, changed: `extends` replaces `imports` (W10). The child inherits the parent's resolved
requirement set only (W11, revised after review), and the audit verifies it. The parent's risks,
treatments, plans, weights and scoring are not inherited; the child's own cover every requirement it
governs. Not tailoring down is now a decision, not a gap
(W11): extension is add-only, and removing an inherited requirement needs an exception against the
parent's risk acceptance. 0013 should say an inherited requirement that the child also selects is
verified once (scenario 5).
Round 3, changed: treatments are in the register, so a child inherits none in any case. The
parent's residuals, plans and weights are not inherited. Whether the inherited requirement set
includes the parent's guidance selections is open (S38).

**F4. Plan pointer.**
0008 Addressing gives pointers as `reference-id` + `entry-id`. The current 0013 draft already has
`plan?: #EntryMapping` on `#EffectiveRequirement`, and `AssessmentLog.plan` exists on `main`. The
prototype uses the same shape. No cost.

**F5. `Not Applicable` in the audit.**
0008 Logs reflect the decision defines run-time `Not Applicable` and warns that SoA readers mean an
exclusion. 0013 uses `Not Applicable` in `#Determination` and `#ComplianceStatus` without defining
either. The prototype documents `#Determination: Not Applicable` as the evaluation's precondition
finding and says an exclusion is not a verification at all. Cost: 0013 should state it, and
`#ComplianceStatus: Not Applicable` is still undefined.

**F6. Tailoring up versus intersection.**
0008 Selection intersects within an item, so one item cannot add a requirement outside its level.
Several items per catalog, united, with exclusions from any item applied last, give 0008's
tailoring up. Cost: 0008 shows one item per catalog and states no union rule. It should state one,
and say whether an exclusion reaches across items.

**F7. Selection recorded once, with its source.**
0008 Logs and Design Details ask for one optional selection field, with the Policy absent for a
configuration run. `#RunSelection` carries `source: Policy | Configuration`. The prototype checks
`policy` is present for Policy and absent for Configuration. Cost: none beyond 0008's own "CUE
cannot check" that tools set it.

**F8. Groups move to the top level; vectors lose applicability.**
0008 Schema changes and Schema Compatibility. Top-level `applicability-groups` on Control and
Guidance catalogs, exactly-once and at-most-once rules, and the deprecated metadata path still
validate. Vector applicability had no meaningful use in fixtures, so the change cost two retired
bad fixtures.

**F9. Asset rules in scope.**
0003 `asset-rules` become `scope.resources`. 0008 Definitions makes scope who is governed,
and resources say which instances are. An accepted risk's `scope` can now narrow by resource. No
cost beyond the rename.
Round 3, changed: `scope.resources` is gone. Scope is `assets`: each names a register asset
class, selects real `resources`, and lists the `applicability` groups it carries. Register
treatments have no `scope`; the register itself is scoped.

**F10. Acceptance and tailoring down.**
0003 UC7 bounds an acceptance by plan, parameter, operator and value. 0008 Justification
excludes an entry "justified by an accepted risk". The red Policy's exclusion names
ACC-LOG-STREAMING, and its criterion's parameter is checked against the plan. The two drafts meet
without change.
Round 3, changed: the acceptance and its criteria are in the register. A criterion is a bound
(`min`, `max` or `values`) on a named parameter, and the Policy plan that measures it names it in
`criteria`, so the link runs Policy to register. The exclusion's justification `mitigates` the
acceptance. That the criterion exists and its parameter matches the plan's are now tool rules (R31).
Final review, changed: the exclusion names the acceptance in `accepts`, and `mitigates` names
mitigations only. CUE checks where each field appears (`_acceptsOnExclusionOnly`,
`_exclusionNamesNoMitigation`); which kind of treatment each names is R29.

**F11. The #636 cycle is resolved.** (Round 2, scenario 1.)
The question on gemara#636: choosing `tlp-red` is an impact judgment, so does the Policy feed the
register? The impact lives in the register as an assessment output, a classification's baseline
impact. The Policy cites it with a Facts justification and writes nothing back. Residual depends on
the selected controls, so it lives where controls are selected, in the Policy. No RiskCatalog
names a Policy. Cost: none in the schema; 0008's Facts basis should say it may cite a register
classification.
Round 3: still holds. A level applies because a scope asset carries it, with no justification
to cite the classification. The asset class carries the classification in the register.

**F12. One register, several treatments.** (Round 2, scenario 1, J7, J3.)
One register risk (CCC.Core.TH01 across object storage, data warehouse and vector database) is
treated three ways by three Policies, each with its own controls and target. All validate. This is
why treatment stays in the Policy. Cost: the register gives one inherent rating for all three
(S28).
Round 3, reversed: treatment moved to the register. Two of the three services share the register's
mitigation and state their own residuals for it. The third decides differently, so it needs its own
register that extends the shared one (S33).

**F13. Weights without a register.** (Round 2, scenario 2.)
An OSPS Baseline style Policy with weights, a scoring matrix and no `risks` validates. The register
is optional. Cost: one weight still needs all 16 matrix cells (S24).
Round 3: holds, and the matrix is gone, so the cost is too. A Policy with `implements`-only
justifications and no `residuals` validates.

## Strains

**S1. The risk assessment moved out of the Policy.**
0003 (Summary, and Use cases: "All five live in the `Policy`") rate each risk in
the Policy; Alternatives (Assessment, treatment and residual risk) rejects likelihood in the RiskCatalog. 0008 Justification and
Inputs also place the assessment "in the Policy's `risks`". The prototype makes the RiskCatalog
the scoped assessment, rating each risk once on `#Risk`. The Policy only treats.
Cost: 0003's Principle 2 now means one rating per assessed scope, not per Policy. UC9 (rate for a
different deployment) becomes a second system RiskCatalog, not a second Policy. `#RiskAssessment`,
its `asset-classes` narrowing and the `assessment` field on treatments are gone: a risk rated
differently per asset class must be split into two risks. 0003 UC11 steps 3–4 now read the
risk's own rating. 0008's "recorded in the Policy's `risks`" must say the Policy records treatment
and the RiskCatalog records the rating.
Round 2, changed: the RiskCatalog is now named the risk register, the output of the risk
assessment, with inherent ratings only (W1). The costs above stand. The Policy is the SoA plus
treatment decisions (W2), which matches #636.
Round 3, changed: treatment moved to the register too. The Policy states only residuals, one per
register treatment it cites.

**S2. A shared scenario cannot be rated by reference.**
0003 UC2 shares a scenario across projects and lets each one rate it. In the prototype the
organization catalog holds context, and each system catalog lists and rates its own risks.
`#Risk` has no field that points at a parent's risk, so a system that rates a shared scenario
restates it (`storage-risk-catalog.yaml` defines all four of its risks). Cost: shared scenarios
drift between systems. Keeping UC2 needs a pointer on `#Risk`, or a rule that a child may rate a
parent risk under the same id.
Round 2, reframed (scenario 8, J6): a commenter on #636 says threats are shared and risks are specific.
A scoped register shares the parent's threats and asset classes, not its risks, and rates its own.
That holds. What `extends` means for risks does not: nothing says whether a child inherits the
parent's risks, or what a reused id means. In scenario 8 a scoped register defines a risk under the
organization's id with a different rating, and both validate. A Policy citing the scoped register
cannot tell whether the organization risk is also in play.
Round 3: unchanged, and now treatments raise the same question (S33).
0003 review, resolved: a child inherits the parent's context only, never its risks or treatments,
and may not redeclare a parent's id (a tool rule, R41). A system that rates a shared scenario lists
it as its own risk under its own id; the stress 1 vector database register now does this. The cost
named first stands: shared scenarios can drift between systems.

**S3. `#Risk` changes are not additive.**
0003 README (Schema Compatibility) says no field changes type or meaning and `#Risk.severity`
keeps its meaning; its Design Details keep the free-text `impact`. The prototype renames the
narrative to `consequence` so `impact` can be the `#Impact` rating. It makes a rating all or
nothing and redefines `severity` as the level of risk for the catalog's scope with controls in place counted. Cost: every
existing RiskCatalog that sets `severity` alone, or uses `impact` as prose, now fails. Migrated
fixtures dropped `severity` instead of inventing ratings. RiskCatalog is experimental, so a minor
release can carry this, but 0003's compatibility section must change.
Round 2, changed: `severity` is now the inherent level of risk, with no control counted (W1). That
contradicts 0003's Implementation History (C5).
Round 3, changed: `severity` counts controls in place again (C5 resolved).
0003 review, changed: `severity` is the inherent level of risk again, before any control (C5).
`group` became an `#EntryMapping`, a third break to every register that sets it, and a risk's
`asset-classes` and an asset class's `classification` became `#EntryMapping`s too. Fixtures were
migrated by naming the register that declares each entry.

**S4. No whole-catalog default breaks v1 Policy migration.**
0008 Selection says each item "must select something" and "There is no default that takes the
whole catalog". 0008 Schema Compatibility treats the Policy change as a minor release and says
nothing about migration. Every v1 Policy that imported a catalog with no applicability selected
all of it. The prototype narrowed migrated fixtures to named entries, inventing `A.9.1.1` in
`good-policy.yaml`. Cost: migration cannot be mechanical, because a tool cannot choose the entries
for the author. 0008 should say so, or allow an explicit whole-catalog form.

**S5. Risk-cited controls versus imported rules.**
0008 Justification: controls a Policy names for a risk "must already be in the profile". 0008
Definitions: rules from imported Policies "are not part of its profile". Read together, a Policy
cannot name an imported baseline control as a mitigation. The prototype checks that each
mitigation's control `reference-id` is a catalog its own profile adopts
(`_mitigationControlsInProfile`), so a Policy with no profile cannot cite controls at all. Cost:
false rejections where the control is in the resolved selection through an import. 0008 should say
"in the resolved selection, imports included".
Round 2, resolved: mitigations list no controls (W4), so `_mitigationControlsInProfile` is gone, and
`imports` is replaced by `extends` (W10). A child ties an inherited requirement to its own
mitigation by selecting it again with a Risk justification, which is an add and legal under W11
(scenario 5). The cost moves to S20: the requirement is selected twice.
After review (W11 revised): a child inherits no risks, so the Risk-justification checks
(`_entryRiskMitigated`, `_exclusionRiskAccepted`, `_itemRiskDeclared`), which see only the child's
own `risks`, are right. A child cannot cite the parent's mitigation, and needs no such citation:
its own treatments cover what it governs. This resolves final review I-1 with no schema change.
Round 3: the Risk-justification checks left with the Policy's `risks`. `mitigates` names a
register treatment, checked only as a declared reference.

**S6. Tailoring up across a replacing pair.**
0008 Justification: tailoring up "adds entries by id". 0008 Membership: CCC levels replace, so "a
red system is held to the stricter version, not both". The prototype unites profile items, so
an amber Policy that adds the red-only TLP.KEY.AR02 also keeps the amber-only TLP.KEY.AR01, and
selects both halves. The schema cannot forbid it without the catalog. The example added TLP.ACC.AR02
instead to avoid it. Cost: here the result is only redundant (90 days meets 180), but a
non-monotone pair would bind both halves. 0008 needs a rule: adding by id one half of a replacing
pair drops the other, or the tool reports it.

**S7. Classification no longer names its groups.**
0003 UC1 and `#Classification.applicability` let a level name the groups it calls for. The
README's advisory checks depend on it: a tool reports an import that selects fewer groups than its
data's classification calls for. The prototype drops the field. The Policy's Facts justification
cites the level (`customer-personal`), and nothing links that level to `tlp-red`. Cost: the
advisory check has no input, and gemara#706 has nothing to compare. Related, `sensitivity` has
two conventions: 0003 says its values "should be classification ids" (`customer-personal`,
which the examples use); 0008 Membership pairs the bare level `sensitivity: red` with `tlp-red`.
The drafts should pick one.
Round 3, changed: `sensitivity` sits on the asset class in the register and its values must be
declared classification ids. The level is the scope asset's `applicability`. Still nothing links an
asset class's classification to the level an asset of that class carries (R8).
Mapping dropped (2026-12-22): the 0003 review's mapping briefly closed this gap with a tool check
(R39). It was dropped, so the gap is back: the Policy author puts the level on the scope asset, and
a reviewer checks it against the class's classification. 0003 asks how to link the two.

**S8. Finding status for a risk is undefined.**
0013 Findings: an `#AuditFinding` decides "one control objective or one risk", with a
`#ComplianceStatus`. 0013 rule 6 decides each control once. The red Policy's disclosure treatment
relies on two controls. Rotation failed, and the residual finding sits on TLP.EXP, which passed:
`status: Compliant` beside `within-tolerance: false`. A risk-only finding was allowed, but then
"Compliant" would have to mean something for a risk. Cost: 0013 should define status for a risk
subject, for example within tolerance, or tie a residual finding to no status.
Round 2: unchanged. See S23 for the related question of what kind a finding is.
Round 3: unchanged, except `within-tolerance` is gone; tolerance is derived from `max-severity`.

**S9. Where an audit finding's severity comes from.**
0013 rule 5: a Not Compliant finding states a `severity`. 0003 UC11 defines risk-adjusted
severity for the EnforcementLog's validated finding (`#AssessmentFinding`). Its Layer 7 example does
not say how an audit finding's severity is set. Neither draft says whether the audit copies the
enforcement value, derives its own by the UC11 rule, or judges it. The example copies UC11's result
(High) onto F-KEY-ROTATION. Cost: two auditors' tools can record different severities for the same
finding. 0013 or 0003 (UC11) should say which.
Round 2, resolved: `#AuditFinding.severity` is gone (W7). A Not Compliant control finding states a
`degree`; its `weight` comes from the Policy and its `band` from the Policy's matrix. UC11 stays on
the EnforcementLog. The open parts of the new rule are S22 and S25.
After review (W13): severity leaves findings everywhere, including the #626 core and enforcement
findings. The prototype's `#Finding` stand-in shows the #626 core as 0013 proposes it: no
`severity`, `degree` added. `weight` and `band` sit on `#AuditFinding`, where a Policy is in view.
This resolves final review I-4, where the stand-in carried all three and differed from 0013.
Round 3, changed: `band` and the matrix are removed. A finding carries `degree` and `weight`;
ranking is a tool view.

**S10. Item-level Risk justification has no direction.**
0008 Justification ties additions to mitigated risks and exclusions to accepted risks. It says
nothing about a Risk basis on a whole profile item. The prototype lets an item-level `risk` name
either an accepted or a mitigated risk (`_itemRiskDeclared`). Cost: one relaxed check. 0008 should
say which, or forbid Risk at item level.
Round 2: unchanged. Scenario 6: an item that adds a requirement may cite an accepted risk
(`good-stress-6-item-risk-cites-acceptance.yaml` validates); entries and exclusions are checked.
Round 3, widened: the entry and exclusion checks are gone too. Whether `mitigates` names a
mitigation or an acceptance needs the register, so every direction is a tool rule (R23, R29).

**S11. Mapping-target applicability had a real use.**
0008 What can carry applicability: a mapping target is "a relationship" and carries none. The
removed field held real data: `good-mapping-document.yaml` gave CRA 2.1 one strength for
`manufacturer` and another for `open-source-steward`. 0008 calls a role an obligation input, which
has no home on a mapping. The prototype removed the field and retired the data into
`bad-mapping-target-applicability.yaml`. Cost: role-dependent strength needs one MappingDocument
per role, or prose.

**S12. 0003's findings use cases rest on a closed pull request.**
0003 (the Summary's table, then a parts table) and UC10 depend on gemara#482 for `#ConflictResolution`;
`#AssessmentFinding.resolution` uses it. gemara#482 is closed. The prototype skips UC10 and every
EnforcementLog change (out of scope for the prototype). Cost: 0003 needs another basis for settling disagreeing
logs, or UC10 leaves the proposal.

**S13. Constraints on guidelines have no verification home.**
0008 Definitions: the Policy's constraints add to its rules. 0013 attaches constraints to a
requirement (`#EffectiveRequirement.constraints`). A constraint on a guideline, which the prototype
puts on a guidance profile item, has no requirement, and `#GuidelineCoverage` has no `constraints`.
Cost: an audit cannot record whether a guideline constraint held, except in `statement` prose.
Round 3: unchanged. `#GuidanceSelection` keeps `constraints`, as main's `#GuidanceImport` has
them, so a guideline constraint can still be written; it still cannot be verified. (An earlier
round 3 commit dropped the field with no decision behind it; the final fix wave restored it.)

**S14. Appetite and tolerance read alike.**
0003 README Terms names `max-severity` as the tolerance, and Design Details (Treatment and acceptance) keeps `appetite` as the broader
qualitative statement. The doc comments blur that: `#RiskCategory.appetite` "defines the acceptable
level of risk" and `max-severity` is "the highest severity the organization will accept", so both
say "accept". They also sit on different scales, `#RiskAppetite` (Minimal…High) and `#Severity`
(Low…Critical), so a residual cannot be compared with appetite. The example's comment says appetite
is the category's qualitative stance and `max-severity` the ceiling residuals are judged against.
Cost: small. The schema's doc comments should say only `max-severity` judges a residual.
Round 3, resolved: `appetite` is optional with main's values, and its comment says it is attitude
and `max-severity` the tolerance. A residual is judged against `max-severity` only.

**S15. RiskCatalog's name no longer matches its content.**
0003 README Summary: a RiskCatalog "describes the kinds of thing worth protecting". In the prototype
it is the scoped risk assessment. The prototype keeps the name and rewrites the top comment. Cost: a
reader expecting a shared catalog of scenarios finds an organization-specific, scope-bound
assessment.
Round 2, changed: the top comment now calls it the risk register for a scope, the output of a risk
assessment (W1). The name still says "catalog".
Round 3: the top comment adds the treatment decided for each risk.

**S16. `#SharedRisk` prose and sketch disagree.**
0003 UC8: "a share has no residual of its own". The Design Details sketch gives
`#SharedRisk` a `residual?`. The prototype follows the prose: no residual, with a comment. 0003's audit example (UC14) also names a shared entry as the `treatment` of an
actual residual, which has nothing to compare, so the prototype's `#ActualResidual.treatment` names
only a mitigated or accepted entry. Cost: a one-line fix in 0003's Treatment and acceptance sketch and one in UC14.
Round 3: unchanged, now for register treatments.

**S17. Assessment-log `applicability` is easy to misread.**
0008 Logs reflect the decision: each assessment keeps the groups its requirement belongs to; the
field is not the selection. The prototype's own example logs first listed only the selected level,
such as `tlp-red` for TLP.ENC.AR01, which binds at all three. They now list every group. CUE cannot
check the field without the catalog. Cost: the name invites the misreading, and C4 adds a third
meaning. The field's documentation should say it is not the selection.

**S18. Three granularities of "control".**
0003 treatments name the controls a Policy relies on, 0008 profile entries select controls
or requirements by id (`entry-id` can be either), and 0013 findings decide each control once (rule
6). The same word names a control id in one, a control or requirement id in another, and a control
in the third. The prototype chose control ids for treatment `controls` (`TLP.EXP`, not
`TLP.EXP.AR01`), because a finding decides a control and a control stands for all its
requirements; profile entries keep either. Cost: a reader cannot tell from the field alone whether
a requirement-level mitigation is meant, and a treatment cannot say that only some requirements of
a control carry the mitigation. The drafts should name the unit.
Round 2, partly resolved: treatments no longer name controls (W4). A Risk justification on a
profile entry, which may name a requirement, ties it to a mitigation. Two units remain: weight is
set per requirement and degree per control, so a control finding mixes them (S22).
Round 3: `mitigates` replaces the Risk justification and may name a requirement. Unchanged
otherwise.

**S19. A mitigation can treat nothing.** (Round 2, scenario 11.)
W4 removed `#MitigatedRisk.controls`. A Risk justification on a profile entry is now the only link
from a control to the risk it treats, and the controls that treat a risk are a view derived from
the profile. Nothing checks that each mitigation is named by a justification:
`_mitigationJustified` was dropped, because CUE reads a profile element that fails to unify as
absent, so the check could never fire. `good-policy-risks.yaml` (retired in round 3) mitigates
a risk no justification names, and so did the red example until it gained item B. The red
residual's rationale still relies on TLP.EXP.AR01, which no justification ties to the mitigation. Cost: a treatment can claim a
target residual with no controls behind it (R19).
Round 3, changed: the mitigation is in the register and its controls in Policies, so the check
spans files and cannot be a schema rule. The storage register's MIT-KEY-COMPROMISE is carried by no
example Policy.
Final review: the examples now follow the rule. The red Policy's item C ties TLP.EXP.AR01 to
MIT-EXPORT-DISCLOSURE and TLP.KEY.AR02 to MIT-KEY-COMPROMISE, and the amber Policy's item C ties
TLP.KEY.AR01 and TLP.VUL.AR01 to the two mitigations whose risks also harm telemetry.

**S20. One requirement, two reasons, two selections.** (Round 2, scenarios 12 and 5, J14.)
A profile element has one justification. The red Policy's item A selects TLP.KEY.AR02 by level
(Facts). To say that it also treats MIT-EXPORT-DISCLOSURE, item B selects it again with a Risk
justification. A child that ties an inherited requirement to its own mitigation does the same, and
so does a control that meets an obligation and treats a risk. Cost: duplicate selections, and the
second one can change the weight without warning (S21). 0008 could allow a list of justifications,
or annotations on requirements already selected.
Round 3, eased: one justification may name both `implements` and `mitigates`, so a control that
meets an obligation and treats a risk needs one selection. A level-selected requirement still needs a
second item to carry a mitigation (the red Policy's items B and C).

**S21. Weights only go up.** (Round 2, scenarios 3 and 12; W11.)
A requirement reached by several items takes the highest weight (a controller ruling; 0008 OQ 14).
An entry override can lower a
weight only inside its own item, and adding `entries` to an item narrows its selection, because
entries and applicability intersect. Lowering one requirement under a level means listing every
requirement at that level. Under W11 a child may give an inherited requirement a higher weight than
the parent's, never a lower one. In
scenario 3 an item meant to lower a weight does nothing, and nothing reports it. Cost: either a
per-requirement override that beats "highest wins", or weights stated apart from selection.

**S22. Weight and degree come from different units.** (Round 2, scenario 4.)
A control finding's weight is the highest weight among the control's requirements that did not
pass. That is the controller's ruling: the first rule used all verified requirements, and a passed
Critical requirement inflated a Minor miss. Two gaps remain. "Did not pass" is undefined; the
nearest is 0013 rule 2's trigger (an outcome other than Satisfied or Not Applicable, or a fidelity
check that is Not Satisfied or Undetermined). And degree is per control while weight is per
requirement: if the Critical requirement fails at Minor and the Medium one at Total, the finding
scores Critical × Total. A band taken per requirement would avoid that.

**S23. A finding's kind is inferred.** (Round 2, scenario 4; S8.)
A Not Compliant finding needs a degree unless it has a `residual`, which makes it a risk finding.
0013 rule 4 lets a finding name "a control, a risk or both", and the red example's
F-EXPORT-RESIDUAL names both. A Not Compliant finding that names a control escapes
`_degreeRequired` by carrying a residual. Cost: 0013 should make a finding one kind, or require a
degree whenever a Not Compliant finding names a control.
After review, resolved (W12): rule 5 is strict. A Not Compliant finding that names a control states
a degree, with or without a residual (`bad-audit-log-residual-no-degree.yaml`). Relaxing it for a
finding that names a control and a risk is 0013 OQ 2, together with the gap that two such findings
could carry different residuals for one risk.

**S24. The scoring matrix has no required shape.** (Round 2, scenarios 10 and 2.)
The schema checks a matrix for completeness, unique cells and defined degrees. An inverted matrix,
where Low weight at Total scores Critical and Critical weight scores Low, is valid. A check with
rank lookup tables is probably expressible but was not tried. Separately, a Policy that uses one
weight must still write all 16 cells. Cost: a design call on monotonicity, and possibly a partial
matrix covering only the weights a Policy uses.
Round 3, retired: the matrix is removed.

**S25. Unweighted findings cannot be ranked.** (Round 2, scenario 9.)
A Policy with no weights yields findings with a degree and no weight or band. Degree says how far a
control fell short, not how much that matters. Before W7 every Not Compliant finding had a
severity. Cost: findings from unweighted Policies cannot be compared. A default weight, or a
statement that degree alone is enough, would settle it.
Round 3: with no band, every finding is ranked by weight and degree in a tool view. Findings
from unweighted Policies still carry only a degree.

**S26. The attack surface has no single artifact.** (Round 2, W8; J16.)
The risk assessment takes the threat model (Layer 2 threats, VectorCatalog vectors) and the attack
surface (capabilities, asset classes, and `#AssetClass.capabilities`). Capabilities sit in Layer 2
catalogs and asset classes in the RiskCatalog; no artifact holds the analysis. That is enough for
J16: capabilities on asset classes separate mobile-only from server-only threats. Cost: whether a
listed threat reaches an asset class's capabilities is a tool rule (R26), and the TLP example sets
neither capabilities nor threats.
Round 3: unchanged. The capabilities exposing a scope asset come from its asset class.

**S27. One-way only by version.** (Round 2, scenario 7; F1.)
By id the chain is circular: a re-rated register cites the audit as evidence, the audit cites the
Policy, the Policy cites the register. Version pins make it acyclic, and `version` is required on
every mapping reference. Cost: a Policy citing an old register version is stale and nothing says
so (R25). The drafts should say which audit outputs feed the next register version (exposure and
threat evidence) and which feed the next Policy (actual residual), and reword `assessed-risk`.
Round 3, sharper: a new register version can change a treatment, not only a rating, so a Policy
pinned to the old version may state residuals for treatments that changed (scenario 7). Ratings are
ratings that count controls in place, so whether a re-rating takes the audit's control
results is open again.
0003 review, resolved for ratings: they are inherent and never take audit results. The risk owner
may still change a treatment in a new register version after an audit; whether that version may
cite the audit, an edge running against the flow, is the proposal's README OQ 8.

**S28. One inherent rating for every scope.** (Round 2, scenario 1, J1.)
A register rates a risk once. In scenario 1 the vector database accepts the shared risk at High
because its embeddings are low-value, so the impact judgment lands in the Policy's residual
rationale, not the register. `#Risk` has no scope of its own: "not the warehouse" is said only
through asset classes. Cost: rating differently means a register per scope (S1) or splitting the
asset class, which 0003 UC2 argues against. 0003 should say a risk's reach is carried by
asset classes only, or give `#Risk` a narrowing scope.
Round 3: the rating counts controls in place, still one per register. A register per scope is now the
standard route for a differing treatment as well (S33).
0003 review: the rating is inherent, still one per register.

**S29. The SoA cannot record pending decisions.** (Round 2, J13.)
An ISO 27001 SoA records a decision for every control. 0008 Non-Goals keeps "decisions not yet
made" out of the published Policy, and a requirement not selected is absent. Cost: reading the
Policy as an SoA needs either a way to record pending decisions or a statement that the published
Policy holds only decisions made.
Round 3: unchanged. Neither `requirements` nor the register records a pending decision.

**S30. Supporting another party's obligation.** (Round 2, J12.)
A supplier that is not a GDPR controller selects controls because its users are. Obligation reads
as the owner's own duty, and Facts or Catalog lose the reason. Cost: 0008 needs a basis for it, or
a statement that Obligation covers it.
Round 3: the bases are gone. A guidance selection's `binding.mode` (Legal, Contractual,
Organizational, Voluntary) states why an obligation binds; supporting someone else's obligation fits
none of them cleanly.

**S31. A risk sits in one category.** (Round 2, J18.)
A risk that is both Security and Compliance has one `group` and is judged against one
`max-severity`. Cost: minor. 0003 should allow more than one category or say which one judges.

**S32. Detectability has no field.** (Round 2, J2.)
An organization that rates consequence × probability × detectability must still set impact and
likelihood, and detectability goes into `rationale`. 0003 dropped detectability on purpose
(Implementation History). Cost: minor, and out of scope for the flow.

**S33. A differing treatment needs its own register.** (Round 3, scenario 1.)
A register holds one decision set per risk. A service that treats a shared risk differently needs
a register that extends the shared one and holds its own treatment, where before it needed only
its own Policy. `extends` does not say what happens when parent and child registers scope the same
asset under different treatments: whether the child's decision overrides the parent's or both
apply. Cost: more registers, and an undefined rule (R32).
0003 review, resolved: a child treats only its own risks (`_treatmentRiskDeclared` and
`_acceptedTargetDeclared` now run in a child too), so a parent's treatment never applies in the
child. The cost of more registers stands.

**S34. A level check that runs only when the scope names assets.** (Round 3, scenario 3.)
`_levelCarriedByAsset` runs only when the scope has `assets`. A Policy with `scope: {}` may select
any level unchecked, and most migrated fixtures have empty scopes. `scope.out` names no asset, so a
level carried only by an asset whose resources are all excluded still counts as carried. Cost: two
tool rules (R30).

**S35. A selection justified by the catalog's own reason has no field.** (Round 3.)
A selection's justification must name `implements` or `mitigates`; only an exclusion may give text
alone. A selection whose reason is the catalog author's ("this level is for this kind of data")
either omits its justification, as the baseline's TLP.ACC.AR01 does, or moves the reason to a YAML
comment, as migrated fixtures did. A weight has no rationale field either. Cost: reasons the SoA
reader wants are lost or sit in comments.

**S36. A binding cannot cite a whole document or a legal role.** (Round 3, J8.)
`binding.source` is an `#EntryMapping`, so a contract or charter cited as a whole has no entry to
name. `binding` cannot say which legal role (CRA manufacturer, GDPR controller) triggers the
obligation, except in `text`. Eleven fixtures that cite a foundation charter guess
`mode: Organizational`. Cost: an open question on a whole-document source.

**S37. Criteria are measured, but the measurement has no field.** (Round 3, scenario J4.)
The red Policy's scanning plan names CRIT-CVSS-BELOW-7 and declares a `cvss-score` parameter. The
measured value (6.4) is only in the audit verification's `rationale`; neither the evaluation log nor
the audit has a structured field for it. The amber Policy selects TLP.VUL.AR01 and has no plan for
the criterion, though the acceptance covers telemetry too. Cost: whether a criterion held is read
from prose, and a criterion that no plan measures is unreported (R31).

**S38. Inherited guidance.** (Round 3, scenario 5.)
A control's `implements` must name a guidance catalog the Policy's own `requirements.guidance`
selects. A child that extends a baseline cannot implement the parent's guideline without selecting
it again, and nothing says whether the inherited requirement set includes guidance selections.

## Contradictions

**C1. Two levels on one scale.**
0003 (The website policy) imports `applicability: [tlp-amber, tlp-red]`, and the README advisory
check says "more is fine". 0008 Membership: a Policy "selects the level that holds … one level per
scale"; CCC replaces, so selecting both binds both rotation intervals. The prototype's examples use
one level per Policy. The schema does not enforce it, because a catalog does not declare its scales
(0008 Open Question 9). Cost: 0003's website example and advisory must change.

**C2. 0003's addressing predates 0008's.**
0003's register and policy examples use `imports.catalogs`, which 0008 Addressing moves into the profile, and
`#MultiEntryMapping` entries named by `reference-id`, which 0008 deprecates. `#Classification.applicability`
uses `reference-id` for a group id, which is neither an entry nor a mapping reference. The prototype
uses 0008's shapes throughout and drops classification applicability. Cost: 0003's YAML
examples and sketches need rewriting before either proposal lands.

**C3. What `scope.out` means.**
0003 (Design Details, Assets in policy scope): listing an asset class under `scope.out` "is how a policy says its
requirements don't apply to it"; Alternatives (Assessment, treatment and residual risk) repeats it. 0008 Definitions: scope is who is
governed, and applicability is decided only in the profile. The prototype reads `scope.out` as "not
governed by this Policy" (`#Scope` comment: never selects). The outcome is the same, since 0003
UC11 step 2 drops findings on out-of-scope resources. The record differs: under 0008, a
governed kind that a requirement does not fit needs an exclusion with a justification. Cost: 0003's
wording.
Round 3, changed: `scope.out` is a list of exclusions, each with `resources` and a `reason`, and
names no asset. "Not governed" is now explicit, with the reason recorded.

**C4. An applicability field on the AuditLog.**
0008 Design Details (Logs): "Add no applicability field to EnforcementLog or AuditLog". 0013
`#EffectiveRequirement` has `applicability?`. The prototype keeps 0013's field and documents it as
"the applicability that selected the requirement". That is a third meaning beside 0008's assessment
log meaning (S17) and the profile's. Cost: 0013 should drop it, or 0008 should allow it with a stated
meaning.

**C5. Inherent or controls counted.** (Round 2, scenario 7.)
0003's Implementation History says a rating with controls in place counted replaces inherent, and its Terms leave inherent
risk out on purpose. W1 and the `#Risk.severity` comment say inherent: before any Policy's
treatment. Cost: one term has to win. If controls are counted, the rating depends on controls already in
place, so the register would need the audit's control results, which S27 says it must not take.
Round 3, resolved: ratings count the controls in place (`#Risk.severity`
comment). The cost named here stands: see S27.
0003 review, settled the other way: ratings are inherent (D2). The Policy selects all the controls
for its scope, those already running included, and its residual is the target residual for that Policy version; the
audit of that version records the actual residual. The register needs no control results, so the cost named here is gone. The new
cost: an assessor sets aside controls already running, and every control that lowers a risk has to
be selected in a Policy to count.

## Rules the schema cannot carry

Each rule below is stated by a proposal and left to tools by the prototype, because it needs a
second artifact or a resolution step.

- **R1. Alias resolution.** 0013 Validation rules 6 and 8, and "every rule that compares controls,
  risks or methods resolves catalog aliases first". The prototype keys on `reference-id` as
  written, so two aliases count as two controls.
- **R2. Coverage completeness.** 0013 Validation rules: whether verifications cover every
  requirement the Policy governs. This needs the Policy, its imports and the catalogs (0008 Open
  Question 8). Round 2: its parent under `extends`, not its imports.
- **R3. Fidelity method in plan.** 0013 Fidelity checks: a check's method is one the plan, or the
  Policy's fallback, accepts.
- **R4. Controls in the resolved selection.** 0008 Justification. The schema checks only that a
  mitigation's control comes from a catalog the Policy's own profile adopts.
  Round 2, resolved: mitigations list no controls (W4). Replaced by R19.
- **R5. Imported profiles.** 0008 Definitions. An imported Policy's profile is invisible to every
  check on the importing Policy (S5).
  Round 2, changed: the parent's profile under `extends` is invisible the same way. The add-only
  rules are R21. After review (W11 revised): only the parent's requirement set is inherited, so its
  risks, plans and scoring never need to be visible.
- **R6. Replacing-pair exclusivity under tailoring up.** 0008 Membership, with profile items united (S6).
- **R7. One level per scale.** 0008 Membership. Needs declared scales (0008 Open Question 9).
- **R8. Scope agrees with the selected level.** 0008 Membership, gemara#706.
- **R9. Profile ids exist.** 0008 Selection. Applicability ids are groups the catalog declares, and
  entry ids are entries in it. An assessment plan's `entry-id` is a requirement the profile put in
  play ("cannot bring back what it left out"). The schema does check that a plan's `reference-id`
  is a declared mapping reference (`_planReferenceDeclared`); that it names a catalog the profile
  adopts is left to tools.
  Round 3: `profile` is `requirements`. A control's `implements` must name a guidance catalog
  `requirements.guidance` selects (`_implementsGuidanceSelected`); that the guideline is in that
  catalog's resolved selection is left to tools.
- **R10. Residual against rating.** 0003 UC6. A target residual is at or below the register's
  severity (Round 2: the inherent severity), `within-tolerance` agrees with the category's `max-severity` (in the parent catalog),
  and an acceptance that refines a mitigation is not lower than it (README advisory). An audit's
  `target` equals the Policy's residual. Final review: the field is `target-residual`.
  Round 3: `within-tolerance` is removed. A residual is within tolerance when its severity is at most
  its category's `max-severity`, derived by a tool. A Policy residual is at or below the register's
  severity, which then counted controls in place.
  0003 review: at or below the register's inherent severity, which is the natural bound now.
- **R11. Parent ids under `extends`.** 0003 Design Details. Categories, classifications and
  asset classes a child names from its parent, including the asset classes its own `scope` lists.
  A catalog that extends nothing has its `scope.in/out.asset-classes` checked against its own
  `asset-classes` (`_scopeAssetClassValidation`).
  Round 3: a register's scope assets name their class with the register's own id as reference-id;
  a register that extends another may use the parent's classes, a tool rule. The schema checks only
  that such an asset's `reference-id` is the register's own id or a declared mapping reference
  (`_scopeAssetClassReferenceDeclared`). Also left to tools: a
  treatment's risk and an acceptance's `target-id` in the parent register.
  0003 review, changed: references that can reach a parent name their register. With the register's
  own id the schema checks the entry is declared (`…Declared`), in a child too; otherwise it checks
  the reference names the parent (`…Parent`). Whether the parent declares the entry is the tool
  rule left. A treatment's risk and an acceptance's `target-id` are always the register's own.
- **R12. Policy scope against the RiskCatalog.** 0003 Assets in policy scope. A Policy's `scope.in.asset-classes`,
  `capabilities` and resource rule classes name entries a referenced RiskCatalog declares. The
  schema checks only a RiskCatalog's own scope against its own asset classes (R11).
  Round 3: a Policy scope asset's class exists in the referenced register. The schema checks only
  that the register is declared (`_scopeAssetReferenceDeclared`).
- **R13. Resource matching.** 0003 UC3.
- **R14. Risk-adjusted severity.** 0003 UC11.
- **R15. Selection recorded when applied.** 0008 Design Details (Logs), which already says CUE
  cannot check it.
- **R16. Assessment-log groups match the catalog.** 0008 Logs reflect the decision (S17).
- **R17. Justifications that are needed.** 0008 Justification lists when one is needed. The schema
  makes item and entry justifications optional, because whether a catalog already states the reason
  is in another file. Only exclusions require one. Round 3: see S35.
- **R18. Rating against criteria.** 0003 UC5. Impact and likelihood give the severity under
  the matrix that `method` names.

Added in round 2:

- **R19. Each mitigation is named by a Risk justification.** W4 (S19, scenario 11). The schema
  cannot see a profile element that fails to unify, so `_mitigationJustified` was dropped.
  Round 3: the rule spans the register and every Policy that references it.
- **R20. Weight and band agree with the Policy.** W5–W7 (scenarios 4 and 9). A verification's
  `weight` is the requirement's effective weight in the Policy. A control finding's `weight` is the
  highest weight among the control's requirements that did not pass. Its `band` is the Policy
  matrix's cell for that weight and degree. A finding has no weight when the Policy sets none.
  Most of this can be checked within one audit log, because the verifications on the same control
  carry `weight` and `outcome`; only "matches the Policy" needs a second file. Not tried.
  Round 3: `band` is removed; the weight rule stands.
- **R21. `extends` is add-only.** W10, W11 (scenario 5). The parent is a Policy
  (`#ArtifactMapping` cannot check the type). The child excludes no inherited requirement and lowers
  no inherited weight. Each Policy has at most one parent and the chain is acyclic. An inherited
  requirement that the child also selects is verified once.
- **R22. Effective weight.** W5 (scenario 3). Resolve the selection, then give each requirement its
  entry's weight, else its item's, and the highest across items. Report an item whose weight has
  no effect.
- **R23. Direction of item-level Risk justifications.** 0008 Justification (S10, scenario 6).
  Round 3: covers entries and exclusions too; see R29.
- **R24. Matrix monotonicity.** W6 (S24, scenario 10), if the design requires it. Probably
  expressible in CUE; not tried. Round 3, retired: no matrix.
- **R25. Stale register version.** Scenario 7 (S27). A Policy that cites an older register version
  than the latest, and whether its targets still hold against the new rating.
- **R26. Threats reach the asset class.** W8 (S26, J16). A risk's threats reach a capability its
  asset classes rely on.
- **R27. Child register ids.** Scenario 8 (S2). Whether a risk id that a child register reuses is
  meant to replace the parent's risk. Undefined until 0003 says what `extends` means for risks.
  0003 review: settled. A child may not redeclare a parent id; see R41.
- **R28. Plans for inherited requirements.** W11 revised (scenario 5). The parent's plans are not
  inherited, so a child restates a plan for each inherited requirement it wants planned. A tool may
  copy the parent's plans into the child.

Added in round 3:

- **R29. A cited treatment exists and has the right kind.** A justification's `mitigates` on a
  selection names a register mitigation; an exclusion's `accepts` (final review) names an
  acceptance. A Policy residual and an
  audit's actual residual name a mitigation or an acceptance, never a share or an avoidance. The
  schema checks only that the register is declared.
- **R30. Levels carried by assets.** When the scope names no assets, every selected level is
  unchecked (S34). Whether a `scope.out` exclusion removes every resource of an asset, so that its
  levels no longer count, needs the real resources.
- **R31. Criteria exist and are measured.** A plan's `criteria` name criteria in the register, and
  each criterion's `parameter` matches one of the plan's parameters. A criterion no plan measures is
  reported (S37).
- **R32. One decision set per scope.** A register holds one decision set per risk; a service that
  decides differently uses an extending register. What applies when parent and child registers
  scope the same asset under different treatments is undefined (S33).
  0003 review: defined. A child inherits no treatments, so only the child's apply in the child.
- **R33. Avoided risks stay avoided.** No in-scope asset carries an asset class the avoided risk
  harms.
- **R34. Each mitigation is carried.** Each register mitigation is named by at least one Policy
  justification's `mitigates` (R19, scenario 11).
- **R35. Sensitivity includes the classification.** An asset class's `dimensions.sensitivity`
  includes its own `classification`.
- **R36. Authority without stakeholders.** In a register with no stakeholders, whether an
  acceptance's `authority` roles exist.
  0003 review, retired: `authority` is required and an acceptance needs `stakeholders`, so the
  schema checks the roles (`_acceptedAuthorityDeclared`).
- **R37. Stale treatment.** A Policy that cites an older register version whose treatment has since
  changed or gone (S27, scenario 7).

Added in the 0003 review:

- **R38. The residual's acceptor owns the risk.** A Policy residual's `accepted-by` role is held by
  a party the register assigns to the treated risk's accountable owner. Roles and parties are local
  to each file, so the prototype's examples match by party id (0003 open question 45). A risk with
  no accountable owner fails this rule. All three stress 1 Policies fail it, by design: the shared
  register's risk has no owner, and the vector database Policy and its register name different
  parties.
- **R39. Selection covers the classification.** Retired (2026-12-22) with the applicability
  mapping it read. A reviewer checks a scope asset's level against its class's classification.
- **R40. High-water mark.** Per kind of harm, the highest criticality among the asset classes in
  the Policy's scope. It plays the role of FIPS 199 §3's system categorization without modelling a
  system: Gemara has no system structure, only resources a tool sees. Computed and reported; what
  it is checked against is 0003 open question 25.
- **R41. Child references and ids.** A child's reference into its parent names an entry the parent
  declares, and a child redeclares no parent id (classification, asset class, risk category or
  risk).
- **R42. Baseline against a parent's classification.** An asset class's `baseline-impact` is no
  lower than its classification's when the classification is the parent's. Against its own
  register's classification the schema checks it (`_baselineNotLowered`). The proposal at a504965 called the
  whole check advisory; it is being updated to make it a schema rule, and this a tool rule.

Added in the final review:

- **R43. Audit coverage.** An AuditLog judges one target against one Policy version, so its actual
  residuals are per target; a view across the Policy's governed targets is a tool roll-up. For each
  governed target, and each target residual of the audited version whose risk names an asset class
  the target is an instance of, there is an actual residual on a finding, or the pair is reported
  unassessed. Governed targets are the resources the Policy's scope selectors match and no
  `scope.out` exclusion matches, learned from outside Gemara: an inventory, or the targets of
  evaluation and enforcement logs. Gemara's part is the scope selectors that label those resources
  with asset classes.
- **R44. Audit target in scope.** An AuditLog's target falls within its Policy's scope: a scope
  asset's `resources` selector matches it and no `scope.out` exclusion does.
- **R45. Aliases across files.** R1 within one file, extended: aliases in different files are
  matched by the referenced artifact's `metadata.id` and `version`, not by the alias string.

## CUE and JSON Schema tooling limits

These shaped the schema and are not proposal strains. They matter to anyone who validates with
the generated JSON Schema instead of CUE.

- **Hidden-field checks are invisible in JSON Schema.** Every new cross-field, uniqueness and
  conditional rule is a hidden CUE field (`_selectionPolicyNamed`, `_entryIdentifiedOnce`, the 0013
  rules, and in round 3 `_treatmentRiskDeclared`, `_criterionHasBound`, `_levelCarriedByAsset`).
  JSON Schema accepts the bad fixtures listed in `cueOnlyBadFixtures`. A JSON Schema consumer gets types, not rules.
- **No `oneOf`.** `matchN` and struct disjunctions break the projection and the JSON Schema
  generator. "Exactly one of `entry-id` or `reference-id`" is a hidden count, not a schema
  alternative.
- **Conditionals on enums move up.** An `if` on a non-defaulted enum inside a definition empties
  that definition in JSON Schema. The selection's source rules live on `#EvaluationLog`, not
  `#RunSelection`. In round 2, "basis Risk requires `risk`" lived on `#Policy`, not on the
  justification type.
- **No `!=` on strings.** cue2openapi rejects it, so `#ValidationCase.expected` and `actual` list
  their allowed values. They no longer follow new `#Result` values.
- **Embedded fields are not visible to guards.** `extends` is restated on `#RiskCatalog`. A struct
  alias fails the Go projection.
- **One register parent is a check, not a type.** `#RiskCatalog.extends` stays a list, as `#Catalog`
  declares it. Narrowing it to one element exports `maxItems`, which the JSON Schema generator
  rejects, so `_singleParent` enforces one parent in CUE only. A Policy's `extends` is a single
  mapping. The user decided the register's `extends` takes that same single-mapping shape; the
  proposals state that design and carry the published shape as an open question.
- **Required markers.** `#Scope` has no `!` members, so under `-c=false` a plain field does not
  force presence, and "scope is required when risks are listed" uses `scope!`. `#MultiEntryMapping.entries!` keeps `entries` required once its items are
  all optional.
- **Ordering an enum.** `#Impact` has no order in CUE, so `_baselineNotLowered` compares positions
  in a lookup table (`_impactRank`). A new `#Impact` value would need a row there.
- **Guards over invalid lists.** A guard such as `if list != _|_` treats a list with one invalid
  element as absent, so the 0013 checks detect presence from the artifact's field names. Enum tests
  use lookup tables, which skip future enum values silently.
