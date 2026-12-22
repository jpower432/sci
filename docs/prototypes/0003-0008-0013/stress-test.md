# Stress test: risk register as input, Policy as SoA, weighted findings

The second prototype made the flow one-way; the third changed it again (below). In round 2 the
register (RiskCatalog) held risks and their inherent ratings. The Policy held the applicability
evaluation (profile), the treatment decisions and their target residuals, the weights and the
scoring matrix. The audit recorded findings, with a degree, a weight and a band, and the actual
residual. These entries look for where the model gives.
Each entry gives the setup, the CUE result, what the schema checks, what a tool must check, a verdict
(holds, strains, breaks, or out of scope), and the proposal section it bears on. S, C, F and R ids
point to [fit-and-strain.md](fit-and-strain.md).

Every fixture is under `test/test-data/` and has a manifest row. Each was checked with
`cue vet -c=false -d '#<Def>' . test/test-data/<file>` from the repository root. "Valid" means that
command printed nothing and exited 0. Links between files were checked by hand.

Round 3 moved the treatment into the register (the Policy states only residuals), made scope a list
of assets that carry applicability groups, cut scoring to weight and degree, made guidance selections
obligations with a `binding`, and bounded acceptance criteria by `min`, `max` or `values`. Scenarios
1, 3, 5, 6, 7, 10, 11 and 12 and cases J1, J3, J4, J5, J8 and J13 were re-run against it. Each re-run
entry ends with a "Round 3" paragraph and its round 3 verdict. The earlier text is history: it keeps
its round's names (`profile`, `risks`, `basis`, `band`) and some fixtures it names were retired, as
marked. Round 3 text uses the final names: `requirements` with `guidance` and `controls`, `binding`
(Legal, Contractual, Organizational, Voluntary), scope asset `resources` and `applicability`, flat
`residuals`.

The 0003 review (proposal commit a504965, terms checked against ae4b390) made ratings inherent, made a residual name who accepted
it and when, added a classification-to-group mapping to the risk criteria, and made `extends`
context only, with qualified references. Scenarios 1, 7 and 8 were re-run against it and end with
a "0003 review" paragraph. The mapping was later dropped (2026-12-22); how to link a register's
categorization to a catalog's levels is an open question in 0003. Its terms: inherent (the register's rating), target residual (what a
Policy version states is left) and actual residual (what the audit of that Policy version finds).

The final review (2026-12-22) corrected the verdicts and paraphrases of J4, J7, J16 and J19, which
read as agreement where the proposals differ or decline; each ends with a "Final review verdict".
Its re-review corrected J3, J13, J14, J17 and J18 in place.
It also made the `tlp-storage` example follow the stated rules, which updates scenarios 11 and 12.

## Scenarios

**1. One register, three Policies, three treatments.**
Setup: `good-stress-1-shared-register.yaml` rates one risk, RISK-ACCESS-MISCONFIG (threat
CCC.Core.TH01), once, at High, for object storage, the data warehouse and the vector database.
`good-stress-1-policy-object-storage.yaml` mitigates it with one control (target Low),
`good-stress-1-policy-data-warehouse.yaml` mitigates it with two other controls (target Medium), and
`good-stress-1-policy-vector-db.yaml` accepts it at High with no profile.
Result: all four are valid. By hand: no register field names a Policy, and each Policy names the
register in its mapping-references.
Schema checks: each treatment's reference is declared, the Risk justifications name a declared
mitigation, and the acceptance authority is a declared role.
Tool must check: that the target is at or below the inherent rating and within tolerance (R10), and
that each Policy's asset classes are in the register (R12).
Verdict: **holds.** This is the #636 case, and nothing points backwards. One cost: the register gives
a single rating for all three services. The vector database accepts at High because its embeddings
are low-value, so the impact judgment ends up in the Policy's residual rationale instead of the
register. Rating it differently takes one of two routes: a register per scope (S1, and the
"one catalog per scope" ruling), or the risk split per asset class. 0003 UC2 argues against
the second route: customer records "stay one asset class" wherever they are stored.
Proposal: 0003 UC6 and UC9; 0008 Justification (Risk).
Round 3: the register holds the treatment (X1), and one register holds one decision set per scope.
`good-stress-1-shared-register.yaml` now has three scope assets, one per service, and mitigates the
risk (MIT-ACCESS). The object storage and data warehouse Policies carry that mitigation and state
their own residuals for it (Low, Medium). The vector database decides differently, so its acceptance
(ACC-ACCESS) is in `good-stress-1-vector-db-register.yaml`, which extends the shared register and
scopes one asset; the vector database Policy cites it. Before the fix, the vector database Policy cited
an ACC-ACCESS that no register declared, and every scope was empty.
All five are valid. Schema checks: residual and justification reference-ids are declared
(`_residualReferenceDeclared`, `_justificationReferenceDeclared`); the shared register's treatment
names a local risk (`_treatmentRiskDeclared`), a check skipped in the extending register; each scope
asset's class is the shared register's own (`_scopeAssetClassValidation`). Tool must check: that
ACC-ACCESS's risk exists in the parent, that each cited treatment exists and is a mitigation or
acceptance, and that each residual is within its category's max-severity.
Round 3 verdict: **strains.** Nothing points backwards, but a service that treats a shared risk
differently now needs a register of its own, where before it needed only its own Policy. And the
fixture shows a gap: the shared register scopes `vector-index` under MIT-ACCESS, and the extending
vector database register scopes the same asset under ACC-ACCESS. `extends` does not define what
happens when parent and child registers scope the same asset under different treatments, whether
the child's decision overrides the parent's for that asset or both apply. Today that is a tool rule
with no stated rule behind it.
The vector database's impact judgment still has nowhere to go but the residual rationale, unless its
register re-rates the parent's risk, which is scenario 8's `extends` strain.
0003 review: a child register inherits no risks, so the vector database register can no longer
accept the shared register's RISK-ACCESS-MISCONFIG. It now lists its own risk,
RISK-VECTOR-ACCESS-MISCONFIG, on the parent's `vector-embeddings` class and category (qualified
with the parent's id), unrated, and accepts that. All five files are valid. Schema checks: the
child's treatment names its own risk (`_treatmentRiskDeclared`, now run in a child too); its
references name the parent (`_riskGroupParent`, `_riskAssetClassParent`, `_scopeAssetClassParent`);
every residual names a declared `accepted-by` role (`_residualAcceptorDeclared`). Tool must check:
that the parent declares what the child names, that the child redeclares no parent id (R41), and
that each residual's acceptor holds the risk's accountable owner role (R38). R38 fails for all three
Policies: the shared register's risk has no owner, so the object storage and data warehouse
residuals fail it, and the vector database Policy's `security-owner` (security-lead) is not the
child's `risk-owner` (data-platform-lead). The fixture headers say these failures are intended.
And the overlap is still there: the parent register scopes `vector-index` under MIT-ACCESS, and the
child accepts the same scenario for the same asset under a new id. The new id only sidesteps R41.
README OQ 2 settles that a parent's treatment never applies in the child; it says nothing about
parent and child scoping the same asset. 0003 review verdict: **holds in CUE; strains.** It rests
on 0003 open question 12 (which register's scope governs an asset both scope), open question 45 (how a tool
matches role holders across files), and whether a child may list a parent's scenario under a new
id at all, which R41 does not cover.

**2. Weights and scoring with no register.**
Setup: `good-stress-2-weights-no-register.yaml`, an OSPS Baseline style Policy. One item selects
Maturity Level 1 at weight Medium. It has a full scoring matrix and no `risks`.
Result: valid.
Schema checks: a Policy that sets weights must declare scoring (`_weightNeedsScoring`), and the matrix
is complete, has no duplicate cells, and uses only defined degrees.
Tool must check: nothing new.
Verdict: **holds.** A minor cost: a Policy that uses one weight must still write all 16 cells
(`_scoreMatrixComplete`).
Proposal: the weighted-findings design (W5, W6), which no proposal yet carries. It belongs in 0013
Findings and beside 0008 Selection.
Round 3 (not re-run): the matrix and `_weightNeedsScoring` were removed (X4). The fixture now sets a
weight and no scoring, and still validates; its description still says it declares scoring.

**3. One requirement, two items, two weights.**
Setup: `good-stress-3-two-items-two-weights.yaml`. Item A selects `tlp-red` at High, which includes
TLP.KEY.AR02. Item B names TLP.KEY.AR02 with weight Low, meaning to lower it.
Result: valid. Because the highest weight wins across items (a controller ruling; 0008 OQ 14),
TLP.KEY.AR02 stays High, and B's weight does nothing without any warning.
Schema checks: nothing. Which items reach a requirement depends on the catalog.
Tool must check: the effective weight of each requirement, after resolving the selection.
Verdict: **strains.** Across items, a weight can only go up. An entry override within one item can
lower a weight, but adding `entries` to item A narrows what it selects, because entries and
applicability intersect. Lowering one requirement under a level therefore means listing every
requirement at that level.
Under W11 the same holds between a child and the Policy it extends: the child may give an inherited
requirement a higher weight than the parent's, never a lower one. Lowering one needs an exception
against the parent's risk acceptance, so this scenario's "lower it" intent has no add-only route.
Proposal: W5 (weight comment in `policy.cue`); W11; 0008 Selection (intersection within an item).
Round 3 verdict: **strains**, unchanged. Weights are still placed per item or entry, and the highest wins
(X4 kept W5). The fixture's scope is now one asset whose `applicability` is `tlp-red`, so item A's
level is carried by an asset (`_levelCarriedByAsset`). A new gap shows here: the level check runs only when the scope
names assets, so a Policy with `scope: {}` may select any level unchecked.

**4. A control whose requirements are weighted Medium and Critical.**
Setup: `good-stress-4-policy-mixed-weights.yaml` weights OSPS-AC-01.01 Medium and OSPS-AC-01.02
Critical. Its matrix is the red example's, where the weight sets a floor under the band. In
`good-stress-4-audit-mixed-weights.yaml`, the Medium requirement fails at degree Minor and the
Critical one passes.
Result: valid with the finding at weight Medium, band Medium. It would be just as valid at
Critical/Critical.
Schema checks: a degree together with a weight requires a band (`_bandRequired`).
Tool must check: that the weight follows the rule, and that the band matches the matrix.
Verdict: **broke the first weight rule; strains under the new one.** The first rule took the highest
weight among the control's verified requirements. Under it, a requirement that passed set the score
for one that failed, and under this matrix a Minor miss on a Medium requirement scored Critical. The
controller's ruling, made because of this scenario, takes the highest weight among the control's
requirements that **did not pass**. The `#AuditFinding.weight` comment, this fixture (now Medium) and
the red audit's F-KEY-ROTATION comment say so. Two gaps remain:
- "Did not pass" needs a definition. The closest is 0013 rule 2's trigger: an outcome other than
  Satisfied or Not Applicable, or a fidelity check that is Not Satisfied or Undetermined. Without it,
  a Satisfied verification whose cadence check failed sets no weight.
- Degree is stated per control and weight per requirement, so the two can come from different
  requirements. If the Critical requirement fails at Minor and the Medium one at Total, the finding
  scores Critical × Total. Taking the highest per-requirement band would avoid that.

A related design strain: a Not Compliant finding that named a control escaped `_degreeRequired` if
it also carried a `residual`. In a scratch copy of this audit, the finding with degree, weight and
band swapped for a residual validated. The finding's kind was inferred from whether a residual was
present, while 0013 rule 4 lets a finding name "a control, a risk or both". The red example's
F-EXPORT-RESIDUAL names both (S8).
After review, resolved (W12, user decision): rule 5 is strict. Every Not Compliant finding that
names a control states a degree, with or without a residual. `bad-audit-log-residual-no-degree.yaml`
is the scratch case, now rejected by `_degreeRequired`. Whether to relax the rule for a finding that
names a control and a risk is 0013 OQ 2, with the gap the exemption opened: two findings on
different controls could each carry a residual for the same risk, with different actuals.
Proposal: 0013 Findings and Validation rules 2, 4, 5 and 6.
Round 3 (not re-run): `band` and `_bandRequired` were removed. The finding keeps degree Minor and
weight Medium; the weight rule and its two gaps are unchanged.

**5. A child Policy ties an inherited rule to its own mitigation.**
Setup: `good-stress-5-extend-reweight.yaml` extends `examples/tlp-storage/org-baseline-policy.yaml`
(W10), which selects TLP.ENC.AR01. To say that TLP.ENC.AR01 treats its MIT-KEY-COMPROMISE, the child
selects it in its own profile with a Risk justification and weight Critical. The baseline never set
a weight.
Result: valid.
Schema checks: the Risk justification names a declared mitigation (`_entryRiskMitigated`); `extends`
names a Policy declared in mapping-references (`_extendsReferenceDeclared`).
Tool must check (W11): that the requirement is verified once even though it arrives twice; that the
child excludes no inherited requirement and lowers no inherited weight; that the parent is a Policy;
and that the chain of `extends` is single-parent and acyclic.
Verdict: **answered by W10/W11.** The earlier question, whose weight and whose matrix score a
requirement that is both inherited and the child's own, now has an answer: the child's. Its weights
and scoring matrix score every requirement it governs, inherited or not. Raising a weight and adding
a mitigation are adds, so this fixture is legal. Lowering the weight would not be, and the schema
cannot see it, because it needs the parent. That is a tool rule.
After review, W11 was revised (user decision): the child inherits only the parent's resolved
requirement set. The parent's risks, treatments, plans, weights and scoring are not inherited. Under
the first wording the child inherited the parent's risks, yet the Risk-justification checks see only
the child's own, so a child citing a parent's mitigation was rejected (final review I-1). Under the
revised W11 that rejection is right: the child's own treatments cover what it governs. The cost is
that a child restates plans for inherited requirements it wants planned; a tool may copy them (R28).
The baseline here has no risks, plans or scoring, so the fixture needed no change.
Proposal: W10 and W11, for 0013 Findings (weight source); 0008 Definitions (extends).
Round 3 verdict: **holds.** The child's justification and residual name MIT-KEY-COMPROMISE in
`tlp-storage-risk-assessment`, which no register declared until this round; it is now a mitigation in
`examples/tlp-storage/storage-risk-catalog.yaml`, which also fixes `good-policy-extends.yaml` and its
two bad copies. Schema checks: `_justificationReferenceDeclared`, `_residualReferenceDeclared`,
`_extendsReferenceDeclared`. Tool must check: as before, plus that MIT-KEY-COMPROMISE exists in the
register and is a mitigation. The baseline now adopts guideline SG-3 as an obligation (X14) and its
TLP.ENC.AR01 implements it. Open: whether the child's inherited requirement set includes the parent's
guidance selections, and so whether the child may name SG-3 in `implements` without selecting it
again; `_implementsGuidanceSelected` sees only the child's own `requirements.guidance` (S38).

**6. Risk justifications pointing the wrong way.**
Setup: an exclusion justified by a mitigation id. The existing fixture
`bad-policy-exclusion-risk-not-accepted.yaml` (retired in round 3) was exactly this case, so no
stress copy was added.
Result: rejected.
`_exclusionRiskAccepted."catalogs[0].exclusions[0]": invalid value ["ACC-NO-REPLICATION"] (does not satisfy list.Contains("MIT-KEY-EXPOSURE"))`.
The same direction error at item level, in `good-stress-6-item-risk-cites-acceptance.yaml` (an item
adds TLP.ACC.AR02 with a Risk justification that names an accepted risk), is valid.
Schema checks: exclusions must name an accepted risk and entries a mitigated one. An item may name
either (`_itemRiskDeclared`).
Tool must check: the direction of item-level Risk justifications.
Verdict: **holds** for entries and exclusions. **Strains** at item level, which is S10 unchanged.
Proposal: 0008 Justification.
Round 3: the direction checks are gone. `_exclusionRiskAccepted`, `_entryRiskMitigated` and
`_itemRiskDeclared` left with the Policy's `risks` (Task 1), and their bad fixtures were retired:
`mitigates` names a register treatment by id, and whether it is a mitigation or an acceptance needs
the register, a separate file. The stress fixture cited ACC-TELEMETRY-TAMPER, which no register
declared; it now cites the register's acceptance ACC-LOG-STREAMING, and is valid.
Round 3 verdict: **strains, more than before.** S10 now covers entries and exclusions as well as
items: by the same rule, an entry that mitigates an acceptance, or an exclusion that mitigates a
mitigation, validates (only the item-level case has a fixture).
All three directions are tool rules.

**7. The register is re-rated after the audit.**
Setup: `good-stress-7-register-rerated.yaml` is version 1.1.0 of the storage register.
RISK-EXPORT-DISCLOSURE moves from Possible/High to Likely/Critical, and the Q4 audit is cited as
evidence. The red Policy still cites version 1.0.0, with a target of Medium.
Result: valid.
Schema checks: `version` is required on every mapping reference, so the pin that keeps the flow
one-way within a release is always written down.
Tool must check: that a Policy citing an old register version is stale, and that its target against
the new rating is still sound (R10).
Verdict: **strains.** By id the chain is circular: the register cites the audit, which cites the
Policy, which cites the register. Only the version pins make it acyclic. The audit's headline result
(rotation failed, actual High) is a control result and is not an input to an inherent rating. A
register that took it in would count the control failure twice. So `assessed-risk` ("the RiskCatalog
risk whose rating this actual informs", F1) overstates the link: the actual residual feeds the next
Policy, and only exposure or threat evidence feeds the register. 0003's Implementation History also
says inherent risk was replaced by a rating that counts controls in place, and its Terms leave inherent risk out on purpose, while W1
and `#Risk.severity` say inherent. The two have to
pick one term.
Proposal: 0003 README (Terms, Implementation History) and UC14; 0013 Relationship to 0003.
Round 3: `good-stress-7-register-rerated.yaml` now carries the 1.0.0 register's assets and
treatments unchanged, so the red Policy's residuals still name treatments that exist in 1.1.0. It is
valid. The terms question is settled: ratings count the controls in place (X7). Round 3 verdict:
**strains, more sharply.** With the treatment in the register, a new register version can change the
treatment decision, not only the rating, and a Policy pinned to 1.0.0 then states residuals for
treatments the latest register version may have dropped or changed. The version pin is still the only thing
that keeps the chain acyclic, and the `assessed-risk` point stands.
0003 review: the settled rule (README OQ 4) is that a rating takes nothing from an audit and
changes only when threats, assets or risk criteria change. The fixture's other four risks now match
the example (inherent rationales, accountable owners). Its re-rating rests on "exposure evidence",
and exposure is on neither OQ 4's list nor recorded anywhere structured: what the attack surface
gives likelihood is 0003 open question 19, still open. And it cites the audit itself as `evidence`, the
upstream edge README OQ 8 leaves open, framed there for a treatment change, not a rating. The audit
of red Policy 1.0.0 finds actual residual High against target Medium, and that feeds red Policy
1.1.0, not the register. 0003 review verdict: **strains, on three questions:** whether exposure
evidence is a change in threats or assets under OQ 4's settled list, how exposure is recorded
(open question 19), and whether a register version may cite an audit at all (OQ 8). CUE cannot tell a
re-rating on exposure from one taken from a control result.

**8. A scoped register extends the organization register.**
Setup: `good-stress-8-org-register.yaml` holds the asset class customer-records and an organization
risk RISK-ACCESS-MISCONFIG from CCC.Core.TH01. `good-stress-8-scoped-register.yaml` extends it, uses
the same asset class and threat, and defines its own risk under the same id with a different rating.
Result: both are valid.
Schema checks: ids are unique within each file. A catalog that extends another may use the parent's
asset classes and groups without a check.
Tool must check: parent ids (R11), and whether the duplicate id is meant to replace the parent's risk.
Verdict: **holds** for the rule from the #636 discussion (threats are shared, risks are specific). The system
register shares the parent's threat and asset class and rates only its own risks. **Strains** on
`extends`: nothing says whether a child inherits the parent's risks, or what a reused id means, so a
Policy citing `stress-scoped-register` cannot tell whether the organization risk is also in play (S2).
Proposal: 0003 UC2 and Design Details (`extends`).
Round 3 (not re-run): both registers gained scope assets (the organization one matches `*`, the
system one `s3://*`). The `extends` question now covers treatments too (scenario 1, S33).
0003 review: the scoped register now names the parent's asset class and category with the parent's
id, and still defines its own risk with the same id as the organization's risk,
RISK-ACCESS-MISCONFIG. Both files are
valid: CUE sees one file at a time. The decided rule is that a child may not redeclare a parent's
id, so a tool rejects the pair (R41). This is the proposal's test-plan case "a child register that
redeclares a parent's risk id". 0003 review verdict: **holds**, with the rule a tool's.

**9. A Not Compliant finding against an unweighted Policy.**
Setup: `good-stress-9-unweighted-not-compliant.yaml`. The finding has a degree (Major) and no weight
or band.
Result: valid.
Schema checks: a Not Compliant control finding requires a degree (`_degreeRequired`). A band is
required only when a weight is set.
Tool must check: that the weight is absent because the Policy sets none.
Verdict: **holds, at a cost.** Before W7, rule 5 gave every Not Compliant finding a severity. Now an
unweighted Policy's findings carry only a degree, which says how far short the control fell, not how
much that matters. Findings from different audits cannot be ranked against each other.
Proposal: 0013 Validation rule 5.
Round 3 (not re-run): there is no band to require. Every finding is ranked by weight and degree in a
tool view, and this one still has only a degree.

**10. A scoring matrix that is not monotone.**
Setup: `good-stress-10-matrix-not-monotone.yaml` (retired in round 3). At Major and Total, Low weight scores Critical and
Critical weight scores Low.
Result: valid.
Schema checks: completeness, uniqueness and defined degrees only.
Tool must check: monotonicity, unless the schema takes it on.
Verdict: **strains.** The schema accepts an inverted matrix. A check is probably expressible with
rank lookup tables, the same way `_notCompliant` is written, but this was not tried. Whether every
matrix must be monotone is a design call. It is the usual expectation.
Proposal: W6, for 0013 Findings.
Round 3 verdict: **out of scope.** The scoring matrix, bands and `_weightNeedsScoring` were removed (X4),
and `good-stress-10-matrix-not-monotone.yaml` was retired with them (Task 2). Scoring is weight plus
degree; ranking is a tool view, so monotonicity is a property of a tool's view, not of the schema.

**11. A mitigation that treats nothing.**
Setup: the existing `good-policy-risks.yaml` (retired in round 3) mitigates MIT-ACCESS-01, and no Risk justification
names it. No new fixture was added.
Result: valid.
Schema checks: nothing. `_mitigationJustified` was dropped because CUE treats a profile element that
fails to unify as absent, so the check could not fire.
Tool must check: that each mitigation is named by at least one Risk justification.
Verdict: **strains.** W4 made the profile the only link from a control to a risk, and that link runs
one way and goes unchecked. A treatment can claim a target residual with no controls behind it.
Proposal: 0003 Design Details (Treatment and acceptance; Residual and plan criteria); 0008 Justification.
Round 3: `good-policy-risks.yaml` was retired (Task 1). The example now shows the case: the storage
register's MIT-KEY-COMPROMISE is named by no example Policy (only by stress 5 and
`good-policy-extends.yaml`). Round 3 verdict: **strains, and cannot become a schema rule.** The
mitigation is in the register and the controls that carry it are in Policies, separate files, so
"each mitigation is carried by some Policy's control" is a tool rule over the register and every
Policy that references it.
Final review: the example no longer leaves the gap. The red Policy ties TLP.KEY.AR02 to
MIT-KEY-COMPROMISE and the amber Policy ties TLP.KEY.AR01 to it, each with a residual. The verdict
stands: the check is still a tool rule.

**12. One requirement with two reasons.**
Setup: in `examples/tlp-storage/storage-policy-tlp-red.yaml`, item A selects TLP.KEY.AR02 by level
(Facts). Item B selects it again only to carry a Risk justification for MIT-EXPORT-DISCLOSURE, and
its weight, Critical, wins over A's High without any warning.
Result: valid (manifest row for the example).
Schema checks: each justification on its own.
Tool must check: the effective weight (scenario 3).
Verdict: **strains.** Each profile element has exactly one justification, so a requirement that is in
play for one reason and treats a risk for another has to be selected twice. The second selection also
changes the weight. The same shape comes back in 5 and J14.
Proposal: 0008 Justification; W4, W5.
Round 3 verdict: **strains, eased for obligations.** A justification may now name both `implements` and
`mitigates` (X5), so a requirement that meets an obligation and carries a mitigation needs one
selection. A requirement selected by level still needs a second item to carry a mitigation, because a
level-selected item has no per-entry justification without narrowing to entries. The red Policy now
does this twice: item B (TLP.KEY.AR02, MIT-EXPORT-DISCLOSURE) and item C (TLP.VUL.AR01,
MIT-STORAGE-VULN). Item B still changes the weight; item C does not.
Final review: item C also ties TLP.EXP.AR01 to MIT-EXPORT-DISCLOSURE and TLP.KEY.AR02 to
MIT-KEY-COMPROMISE. TLP.KEY.AR02 now carries two mitigations, so it is named in items B and C, one
justification each: the case of 0008 open question 13.

## Cases from the #636 discussion

Cases J1–J19 are taken from one commenter on gemaraproj/gemara #636, #797, #754, #653 and
#637/#638, in paraphrase. They use the same entry format as the scenarios. A case with no fixture
gives the reason under Result. Cases not re-run in round 3 keep round 2's justification terms
(Obligation, Facts, Catalog bases and `references`). In round 3 an obligation is a guidance
selection with a `binding`, and a control names it with `implements`.

**J1. One threat, four risks limited by business unit (#636).**
Setup: `good-stress-j1-one-threat-four-risks.yaml`. The threat "unauthorized access to the production
network" (capability VPN access) gives four risks: personal data extraction, false invoices,
financial data extraction and fraudulent orders. Each harms one asset class.
Result: valid.
Schema checks: the risks' asset classes and groups are declared.
Tool must check: which unit holds which class, through each unit Policy's `scope.resources` (R12, R13).
Verdict: **strains.** `#Risk` has no unit or scope of its own, so "not the warehouse" can be said only
through asset classes. When two units hold the same kind of data and only one is exposed, there are
two routes: split the class, which 0003 UC2 argues against, or give each unit its own
register (S1). The per-unit Policies that share the register hold, as in scenario 1.
Proposal: 0003 UC2 and Design Details (asset classes).
Round 3: the register's scope is now seven assets, one per class each unit holds (website, invoicing,
shipping, warehouse), so which unit holds which class is in the register, and no customer-personal-data
asset matches warehouse resources. Valid. Round 3 verdict: **strains, eased.** A risk still names
asset classes, not assets, so when two units hold the same class and only one is exposed, the routes
are the same as before: split the class, or a register per unit.

**J2. Consequence × probability × detectability, 1–4 each (#636).**
Setup: a register that rates C×P×D.
Result: no fixture. The shape is already covered by `bad-risk-catalog-rating-severity-only.yaml`.
Schema checks: a rating is all or nothing, so impact, likelihood, severity and rationale come together
(S3).
Tool must check: a severity reached through a `risk-criteria.score-mappings` range named in `method`.
Verdict: **strains** for a C×P×D organization. It must still set impact and likelihood, and
detectability has no field, so it ends up in `rationale`. 0003 dropped detectability on purpose
(Implementation History). **Out of scope** for the flow.
Proposal: 0003 Design Details (Risk criteria).

**J3. Delegate as a fourth treatment (#636).**
Setup: a risk delegated rather than shared.
Result: no fixture. No new shape.
Schema checks: `shared` names a declared party.
Tool must check: nothing new.
Verdict: **declined, with a reason.** 0003 drops delegated risk. Its Alternatives entry
'Transferred and delegated risk' says no common standard defines it, and sharing covers handing a
risk to another party. A unit inside the organization that treats the risk differently uses its own
scoped register that extends the shared one (scenario 1, round 3), not only its own Policy.
Proposal: 0003 UC8 and Alternatives ('Transferred and delegated risk').
Round 3 verdict: Shared: **holds.** `shared` is a register treatment with a declared party (`_sharedPartyDeclared`),
and a risk may carry several treatment kinds in one register (the storage register mitigates and
shares RISK-EXPORT-DISCLOSURE).

**J4. Residual drives the decision (#636).**
Setup: the residual is derived from the rating and the controls, then the treatment is decided.
Result: no fixture. Covered by the red example.
Schema checks: the target residual's shape.
Tool must check: the derivation from controls (a method; R10, R18).
Verdict: **holds.** The order is register, then the Policy's decision and target, then the audit's
actual. Under W4 the controls are a derived view.
Proposal: 0003 UC6.
Round 3 verdict: **holds** was overstated. The order is now: the register's rating and treatment, the
Policy's residual for that treatment, then the audit's actual residual pointing at the same
treatment. The storage example shows a mitigation with a bounded acceptance of what it leaves (MIT-STORAGE-VULN,
ACC-VULN-BELOW-7 with `target-id`); the red Policy's scanning plan measures the acceptance's
CRIT-CVSS-BELOW-7 (`cvss-score`, `max: 6.9`). A finding under 7.0 is inside the acceptance, one at 7.0
or above is not.
Final review verdict: **differs, by design.** The commenter's order is residual first, then the decision.
0003's is the decision (in the register), then the residual (in the Policy), as ISO/IEC 27001 6.1.3
orders treatment after assessment. The case fits the schema; it does not follow the commenter's order.

**J5. Assets protected by law, such as GDPR personal data (#636).**
Setup: personal data as a classification with a baseline impact.
Result: no fixture. Covered by `examples/tlp-storage/org-risk-catalog.yaml` (`customer-personal`).
Schema checks: an asset class's classification is declared.
Tool must check: that the classification calls for the level selected (S7).
Verdict: **holds**, with S7's gap. The Policy selects with a Facts justification and adopts the law
with an Obligation one.
Proposal: 0003 UC1.
Round 3 verdict: **holds**, with S7's gap. `customer-personal` is a classification; the asset class
`customer-exports` carries it as `classification` and in `dimensions.sensitivity` (declared-id check,
`_assetSensitivityValidation`); the red Policy's asset of that class carries `tlp-red` in its `applicability`.
Adopting the law itself is a guidance selection with `binding.mode: Legal`. Nothing ties the
class's classification to the level an asset carries: a tool rule.
Mapping dropped (2026-12-22): **holds**, with S7's gap. The Policy author puts the level on the scope
asset, and a reviewer checks it against the class's classification. 0003 asks how to link the two.

**J6. An organization register plus project registers (#636).**
Setup: as scenario 8.
Result: valid. See scenario 8.
Schema checks: as scenario 8.
Tool must check: as scenario 8 (R11).
Verdict: **holds**, with scenario 8's `extends` strain.
Proposal: 0003 UC2 and Design Details (`extends`).

**J7. Several Policies share one risk, each with its own controls; the Policy is where the
organization decides what to do about a risk (#636).**
Setup: as scenario 1.
Result: valid. See scenario 1.
Schema checks: as scenario 1.
Tool must check: as scenario 1 (R10, R12).
Verdict: **holds.**
Proposal: 0003 UC6; 0008 Justification (Risk).
Final review verdict: **holds in part, differs by design.** Several Policies share one risk, each with
its own controls and target residual: that holds. The commenter also put the decision on the risk in the
Policy. 0003 puts the treatment decision in the register and keeps the controls and their
`mitigates` link in the Policy, so a Policy that needs a different treatment needs its own register.
0003's "Treatment in the Policy" alternative records the disagreement.

**J8. Role-based applicability: CRA roles, GDPR controller or processor (#797).**
Setup: different roles bring different controls.
Result: no fixture. This concerns 0008, not the flow.
Schema checks: Obligation justifications.
Tool must check: nothing new.
Verdict: **out of scope** (0008). It fits through Obligation justifications, as one Policy per role or
as a role Policy it extends. With one parent, a product that must follow both its business unit's
Policy and a role Policy can extend only one of them (0008 open question). `#Dimensions.users` holds user roles, so scope cannot state a legal role.
S11 covers role-dependent mapping strength.
Proposal: 0008 Applicability groups (a role is an obligation input) and Non-Goals.
Round 3 verdict: **out of scope** still. A role-triggered obligation is a guidance selection whose
`binding` (mode Legal, text) says why it applies; `binding` cannot say which legal role triggers it
other than in text (S36). `#Dimensions.users` moved to asset classes (X13) and still holds user roles, not
legal roles.

**J9. Sector carve-out re-imposed by contract (#797).**
Setup: an automotive-only device is outside the CRA, and a customer contract re-imposes the
obligation.
Result: no fixture. No new shape.
Schema checks: references in the justification are declared.
Tool must check: nothing new.
Verdict: **holds.** The requirements are selected with an Obligation justification citing the
contract. The carve-out goes in that justification's text. An exclusion cannot record it, because an
exclusion removes an entry a selected level includes; it cannot record that a catalog was not adopted.
Proposal: 0008 Justification (Obligation).

**J10. A framework adopted voluntarily, such as EBIOS-RM (#797).**
Setup: a framework no one requires.
Result: no fixture. No new shape.
Schema checks: Obligation justifications.
Tool must check: nothing new.
Verdict: **holds.** 0008 counts a voluntary framework as an Obligation. Used as the risk method,
EBIOS-RM goes in the register's `method` and `risk-criteria`.
Proposal: 0008 Justification.

**J11. Contractual obligations and flow-down to suppliers (#797).**
Setup: a subcontractor receives a duty, and pushes duties onto its own suppliers.
Result: no fixture. No new shape.
Schema checks: Obligation justifications.
Tool must check: nothing new.
Verdict: **holds** for receiving: 0008 Justification describes flow-down. **Out of scope** for
pushing, which is the supplier's own Policy, or a supplier-management requirement in the pusher's.
Proposal: 0008 Justification.

**J12. Supporting other parties' obligations (#797).**
Setup: a supplier that is not a GDPR controller selects controls because its users are.
Result: no fixture. No schema shape decides it.
Schema checks: the basis is one of four values.
Tool must check: nothing.
Verdict: **strains** (0008). Obligation reads as the owner's own duty, and Facts or Catalog lose the
reason.
Proposal: 0008 Justification (basis list).

**J13. Not applicable versus not yet determined (#797, raised by a second commenter; the first agreed).**
Setup: a requirement not yet evaluated.
Result: no fixture. Nothing can be written.
Schema checks: none. A requirement that is not selected is absent.
Tool must check: pending decisions, in the tools that produce the Policy.
Verdict: **strains** the "Policy as SoA" claim. 0008 Non-Goals keeps pending decisions out of the
published Policy, while an ISO 27001 SoA records a decision for every control. At audit time,
`Undetermined` and `Not Applicable` are separate determinations (F5).
Proposal: 0008 Non-Goals ('Decisions not yet made') and open question 17.
Round 3 verdict: **strains**, unchanged. Neither `requirements` nor the register can record a pending decision.

**J14. Overlapping regulations, one risk evaluation for many (#797).**
Setup: one control point meets GDPR, NIS2 and CRA, and one risk evaluation serves CRA, NIS2 and ISO
27001.
Result: no fixture. No new shape.
Schema checks: a control justification's `implements` names a declared mapping reference, in a
guidance catalog `requirements.guidance` selects.
Tool must check: nothing new.
Verdict: **holds in part.** The register depends on no obligation, so one risk evaluation serves CRA,
NIS2 and ISO 27001. A justification's `implements` names one guideline. One control point meets
several regulations through a harmonized guidance set that implements them, or through one
selection per guideline. One justification may name both `implements` and `mitigates`, so a control
that meets an obligation and treats a risk needs one selection. A second is needed only for a
second mitigation, or to tie a level-selected requirement to a mitigation (scenario 12). A control
that protects assets under Policies outside one `extends` chain is open (0003 open question
40). Keywords such as `gdpr-controller` implying Reporting belong with J15.
Proposal: 0008 Justification and Meeting obligations through a harmonized set; 0003 open
question 40.

**J15. Recursive and inherited applicability (#797).**
Setup: a guideline inheriting applicability from its principle, and keywords implying other keywords.
Result: no fixture. Layer 1 catalogs.
Schema checks: none here.
Tool must check: none here.
Verdict: **out of scope.**
Proposal: 0008 What can carry applicability.

**J16. Filtering third-party vectors and threats by architecture and market (#754).**
Setup: a server plus mobile devices, some sold in the EU, with generic threat and vector catalogs.
Result: no fixture. J1 shows the register shape.
Schema checks: a risk's `threats` mappings are well formed.
Tool must check: that a listed threat reaches the asset class's capabilities.
Verdict: **holds.** The filter moves from the import into the risk assessment. 0008 Non-Goals
declines selecting by applicability in catalog `imports` (it names #754). 0008 Inputs says whether a
threat is relevant to a kind of asset "is part of the risk assessment, never an applicability
group". 0008 Selection splits EU-market devices into their own Policy. Capabilities on asset classes
separate mobile-only from server-only threats, and vectors are reached through threats (F8).
Proposal: 0008 Non-Goals, Inputs to the decision and Selection; 0003 Design Details.
Final review verdict: **declined, deferred.** The request was an import filter, with a validation
error for out-of-scope ids. 0008 declines both and defers them to labels and proposal 0009. What
holds is the substitute: relevance is decided in the risk assessment.

**J17. A Policy-wide group filter in scope (#653).**
Setup: `scope.in.groups` in place of applicability on each import.
Result: no fixture. Scope never selects.
Schema checks: none in scope. Round 3 restored `#Dimensions.groups` as on main, but `#Dimensions` now
categorizes asset classes in the register, so it still selects nothing.
Tool must check: nothing.
Verdict: **out of scope.** Scope never selects (0008 Definitions). A Policy has no `risks`. A scope
asset's `applicability` says why a level is selected, and the level binds every asset the Policy
governs. Selection stays in `requirements`.
Proposal: 0008 Definitions.

**J18. More than one tag per entry (#653).**
Setup: an entry or risk that belongs to two groups, and applicability on risks shared between
mobile and backend (#653).
Result: no fixture. One `group` per entry is a type fact.
Schema checks: a catalog entry's `group` is one string; a risk's `group` is one `#EntryMapping` to a
risk category.
Tool must check: nothing.
Verdict: **out of scope** for catalogs. A minor **strain** for the register: a risk that is both
Security and Compliance sits in one category and is judged against one `max-severity`.
Applicability on risks is **declined, with a reason**. 0008 (What can carry applicability) gives
risks none, because relevance is part of the risk assessment: asset classes and capabilities say
what a risk harms (J16). Multi-valued tags are the Labels Non-Goal.
Proposal: 0003 Design Details (Treatment and acceptance, `#RiskCategory`) and open question 32; 0008 What can carry
applicability and Non-Goals (Labels).

**J19. Citing a source clause, such as CRA Annex I I.2.a (#637, #638).**
Setup: a catalog entry cites the clause it comes from, with a machine-usable locator.
Result: no fixture. The request is about catalog entries (Layer 1), not Policies.
Schema checks: none here.
Tool must check: none here.
Verdict: **out of scope** for the flow. #638's `#Citation`, a mapping reference plus optional
`locators` (`text`, `href`), which the commenter agreed to on #638, answers it. An earlier verdict
suggested `entry-id: "Annex I I.2.a"` on a Policy reference; that changed the request and conflicts
with `#Citation`. For a Policy, 0008 open question 27 recommends typing `binding.source` as
`#Citation` once #638 lands.
Proposal: 0008 Justification (open question 27).

## Changes the scenarios argue for

- **design (user decision, W12):** require a degree whenever a Not Compliant finding names a control,
  with or without a residual. The prototype now does this. Whether to relax it for a finding that
  names a control and a risk, and how each risk gets one residual if so, is 0013 OQ 2. (4, S8; 0013
  Findings, Validation rules 4, 5 and 6.)
- **design (user decision, W13):** severity leaves findings everywhere. The #626 core carries
  `degree`; `weight` sits on `#AuditFinding` (round 3 removed `band`, X4); an enforcement finding uses degree. (S9; 0013
  Relationship to #626; 0003 Validated findings.)
- **design (controller ruling):** a control finding's weight is the highest weight among its requirements that did
  not pass. The prototype now does this. 0013 should define "did not pass" (rule 2's trigger), and
  should say whether the band is taken per requirement so that weight and degree come from one
  requirement. (4; 0013 Findings, Validation rules 2 and 6; S18.)
- **design (user decision, W11):** the child inherits only the parent's resolved requirement set;
  its own residuals, plans and weights cover every requirement it governs, inherited or not (round 3:
  treatments are in the register). Open: whether the inherited set includes the parent's guidance
  selections, so a child may `implement` an inherited guideline without selecting it again. 0013 should say the audit verifies an inherited requirement once. Tools must check that
  the parent is a Policy, the child excludes no inherited requirement, lowers no weight, and that
  `extends` chains are single-parent and acyclic. A tool may copy the parent's plans for inherited
  requirements. (5, 3; W10, W11 for 0013 Findings; 0008 Definitions.)
- **design:** let a profile element carry several reasons (a list of justifications), or allow
  annotations on requirements already selected. Round 3 eased J14 (one justification may implement and
  mitigate); 5 and 12 still re-select a level-selected requirement to carry a mitigation. (0008 Justification.)
- **design:** a weight rule that can lower a weight. Either an explicit per-requirement override that
  beats "highest wins", or weights stated apart from selection. As it stands, lowering one requirement
  under a level means listing every entry at that level. (3, 12; W5, 0008 Selection.)
- **retired (round 3, X4):** whether a scoring matrix must be monotone. The matrix is gone; ranking is
  a tool view. (10, 2.)
- **design:** state as a tool rule that each register mitigation is named by at least one Policy
  justification's `mitigates`. It spans the register and its Policies, so it cannot be a schema rule.
  A treatment with no controls behind it should be reported (the storage register's
  MIT-KEY-COMPROMISE was one, until the final review tied it). (11; 0003 Design Details (Treatment and acceptance); 0008
  Justification.)
- **design:** say as tool rules which way `mitigates` points: an entry or item that adds a
  requirement names a mitigation, an exclusion an acceptance. Round 3 removed the schema's direction
  checks for entries and exclusions with the Policy's `risks`, so S10 now covers all three. (6; 0008
  Justification.) Final review: decided. An exclusion names an acceptance in `accepts`, and
  `mitigates` names mitigations only; CUE checks where each field appears, and the kind each names
  stays a tool rule.
- **decided (X7):** the register's ratings count controls in place. 0003 review, replaced: ratings
  are inherent (D2). (7.)
- **design:** say what a Policy pinned to an older register version means when the new version
  changes a treatment, now that treatments are in the register. (7; 0003 open question 5.)
- **design:** say which audit outputs feed the next register version (exposure and threat evidence)
  and which feed the next Policy (actual residual). Reword `assessed-risk` to match. (7, F1; 0003
  UC14; 0013 Relationship to 0003.) 0003 review: decided. The audit of a Policy version feeds the
  next Policy version; no rating takes an audit result; `assessed-risk` reworded. Whether a register
  version may cite the audit stays open (README OQ 8).
- **design:** let a risk sit in more than one category, or say which category's `max-severity`
  judges it. (J18; 0003 Design Details (Treatment and acceptance).)
- **design:** define what `extends` means for risks: whether they are inherited, and what a reused id
  means. (8, J6, S2; 0003 UC2 and Design Details.) 0003 review: decided. Context only, never
  risks or treatments; a child may not redeclare a parent id.
- **design:** say that a risk's reach within the scope is carried by asset classes only, or let a
  risk name scope assets. Round 3's register scope assets show which unit holds which class, but a
  risk still names classes. (J1; 0003 Design Details; open question 12.)
- **design:** say whether a Policy with no scope assets may select any applicability level; the
  level-carried check runs only when the scope names assets. (3; 0008 Selection.)
- **design (round 3 consequence):** a system that treats a shared risk differently needs its own
  register, extending the shared one. Say so in 0003, with what an extending register may treat, and
  define what `extends` means when parent and child registers scope the same asset under different
  treatments (child overrides, or both apply). (1; 0003 Design Details (`extends`), UC6.)
- **design (round 3):** say whether a selection justified only by the catalog's own reason may give
  text alone, as an exclusion may, and where a weight's rationale goes. (S35; 0008 Justification.)
- **open question (field review):** whether `binding.source` may cite a whole document, such as a
  contract or charter with no entries. (J8, S36; 0008 Justification.)
- **design (round 3):** say where a measured criterion value is recorded, and report a criterion no
  plan measures. (J4, S37; 0003 UC7; 0013 Verifications.)
- **design:** decide whether degree alone is enough for an unweighted Policy, or whether such a
  Policy needs a default weight, so that findings stay comparable. (9; 0013 Validation rule 5.)
- **design:** if the Policy is to be read as an SoA, decide whether pending decisions can be
  recorded. (J13; 0008 Non-Goals.)
- **design:** a justification basis for supporting others' obligations, or a statement that
  Obligation covers it. (J12; 0008 Justification.)
