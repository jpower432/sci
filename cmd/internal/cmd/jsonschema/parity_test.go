// SPDX-License-Identifier: Apache-2.0

package jsonschema

import (
	"bytes"
	"encoding/json"
	"os"
	"os/exec"
	"path/filepath"
	"reflect"
	"strings"
	"testing"

	"github.com/goccy/go-yaml"
	"github.com/santhosh-tekuri/jsonschema/v6"
)

type fixtureManifest struct {
	Fixtures []struct {
		Files       []string `yaml:"files"`
		Definition  string   `yaml:"definition"`
		Description string   `yaml:"description"`
		Schema      struct {
			Expect string `yaml:"expect"`
		} `yaml:"schema"`
	} `yaml:"fixtures"`
}

// cueOnlyBadFixtures lists `expect: invalid` fixtures in test/test-data/fixtures.yaml
// that only `cue vet` can reject because Draft 2020-12 JSON Schema cannot express the
// rule they violate. The test fails if any listed fixture is actually rejected by JSON
// Schema (meaning the entry is stale) or if any unlisted bad fixture passes.
// cueOnlyBadFixtures lists `expect: invalid` fixtures in test/test-data/fixtures.yaml
// that only `cue vet` can reject because Draft 2020-12 JSON Schema cannot express the
// rule they violate. The test fails if any listed fixture is actually rejected by JSON
// Schema (meaning the entry is stale) or if any unlisted bad fixture passes.
var cueOnlyBadFixtures = map[string]string{
	// Declared-once rules: exactly (or at most) one of two sibling locations may hold applicability groups.
	"test/test-data/bad-audit-log-coverage-no-controls-no-rationale.yaml":      "conditional-on-sibling: a guideline with no controls states a rationale",
	"test/test-data/bad-audit-log-finding-no-subject.yaml":                     "conditional-on-sibling: a finding names a control, a risk or both",
	"test/test-data/bad-audit-log-non-validation-cites-validation.yaml":        "conditional-on-sibling: only a Validation check cites a validation",
	"test/test-data/bad-audit-log-not-compliant-no-degree.yaml":                "conditional-on-sibling: a Not Compliant control finding states a degree",
	"test/test-data/bad-audit-log-residual-no-degree.yaml":                     "conditional-on-sibling: a Not Compliant control finding with a residual still states a degree",
	"test/test-data/bad-audit-log-owner-without-stakeholders.yaml":             "conditional-on-sibling: owner requires stakeholders",
	"test/test-data/bad-audit-log-plan-without-fidelity.yaml":                  "conditional-on-sibling: a verification with a plan has a fidelity check",
	"test/test-data/bad-audit-log-validation-check-no-method.yaml":             "conditional-on-sibling: a Validation check names a method",
	"test/test-data/bad-risk-catalog-criterion-no-bound.yaml":                  "conditional-on-sibling: an acceptance criterion sets at least one of min, max or values",
	"test/test-data/bad-control-catalog-applicability-groups-both.yaml":        "conditional-on-sibling: groups declared at top level and in metadata",
	"test/test-data/bad-control-catalog-applicability-groups-neither.yaml":     "conditional-on-sibling: controls listed with no applicability groups declared",
	"test/test-data/bad-guidance-applicability-groups-both-no-guidelines.yaml": "conditional-on-sibling: groups declared at top level and in metadata",
	"test/test-data/bad-guidance-applicability-groups-both.yaml":               "conditional-on-sibling: groups declared at top level and in metadata",
	// Uniqueness rules: CUE enforces unique IDs/ranks via struct keys or comprehensions.
	"test/test-data/bad-audit-log-control-decided-twice.yaml":                   "uniqueness: one control decided by two findings",
	"test/test-data/bad-audit-log-duplicate-finding-id.yaml":                    "uniqueness: duplicate finding id",
	"test/test-data/bad-audit-log-observation-id-duplicate.yaml":                "uniqueness: an observation id repeats a finding id",
	"test/test-data/bad-policy-scope-exclusion-selector-empty.yaml":             "conditional: a scope exclusion selector must set at least one field",
	"test/test-data/bad-risk-catalog-extends-list.yaml":                         "conditional: a register extends one parent; the generator rejects the maxItems that would express it",
	"test/test-data/bad-risk-catalog-extends-scope-asset-class-undeclared.yaml": "reference: a scope asset class names this register or the one it extends",
	"test/test-data/bad-risk-catalog-avoided-id-duplicate.yaml":                 "uniqueness: an avoided treatment id repeats another treatment id",
	"test/test-data/bad-risk-catalog-avoided-risk-undeclared.yaml":              "reference: an avoided treatment must name a declared risk",
	"test/test-data/bad-audit-log-duplicate-validation-id.yaml":                 "uniqueness: duplicate method validation id",
	"test/test-data/bad-audit-log-risk-decided-twice.yaml":                      "uniqueness: one risk decided by two findings",
	"test/test-data/bad-audit-log-evidence-id-repeated-in-list.yaml":            "uniqueness: duplicate evidence id within one evidence list",
	"test/test-data/bad-audit-log-evidence-id-reused.yaml":                      "uniqueness: one evidence id naming different items across verifications",
	"test/test-data/bad-capability-duplicate-id.yaml":                           "uniqueness: duplicate capability id",
	"test/test-data/bad-catalog-duplicate-group-id.yaml":                        "uniqueness: duplicate group id",
	"test/test-data/bad-control-catalog-applicability-group-duplicate.yaml":     "uniqueness: duplicate top-level applicability group id",
	"test/test-data/bad-guidance-applicability-group-duplicate.yaml":            "uniqueness: duplicate top-level applicability group id",
	"test/test-data/bad-control-catalog-duplicate-control-id.yaml":              "uniqueness: duplicate control id",
	"test/test-data/bad-evaluation-log-evidence-id-repeated-in-list.yaml":       "uniqueness: duplicate evidence id within one evidence list",
	"test/test-data/bad-evaluation-log-evidence-id-reused.yaml":                 "uniqueness: one evidence id naming different items across assessments",
	"test/test-data/bad-guidance-duplicate-id.yaml":                             "uniqueness: duplicate guideline id",
	"test/test-data/bad-lexicon-duplicate-term-id.yaml":                         "uniqueness: duplicate term id",
	"test/test-data/bad-mapping-duplicate-id.yaml":                              "uniqueness: duplicate mapping id",
	"test/test-data/bad-metadata-duplicate-applicability-group.yaml":            "uniqueness: duplicate applicability group id",
	"test/test-data/bad-metadata-duplicate-mapping-reference.yaml":              "uniqueness: duplicate mapping reference id",
	"test/test-data/bad-policy-retention-duplicate-anchor-id.yaml":              "uniqueness: duplicate retention anchor id",
	"test/test-data/bad-policy-retention-duplicate-obligation-id.yaml":          "uniqueness: duplicate retention obligation id",
	"test/test-data/bad-policy-retention-redeclared-collected-at.yaml":          "uniqueness: redeclared reserved collected-at anchor",
	"test/test-data/bad-principle-duplicate-id.yaml":                            "uniqueness: duplicate principle id",
	"test/test-data/bad-risk-catalog-duplicate-rank.yaml":                       "uniqueness: duplicate risk rank",
	"test/test-data/bad-risk-catalog-duplicate-asset-class-id.yaml":             "uniqueness: duplicate asset class id",
	"test/test-data/bad-risk-catalog-duplicate-classification-id.yaml":          "uniqueness: duplicate classification id",
	"test/test-data/bad-risk-catalog-stakeholders-duplicate-party.yaml":         "uniqueness: duplicate stakeholder party id",
	"test/test-data/bad-risk-catalog-stakeholders-duplicate-role.yaml":          "uniqueness: duplicate stakeholder role id",
	"test/test-data/bad-risk-duplicate-id.yaml":                                 "uniqueness: duplicate risk id",
	"test/test-data/bad-vector-duplicate-id.yaml":                               "uniqueness: duplicate vector id",

	// In-artifact reference rules: CUE validates set membership via list.Contains or equality.
	"test/test-data/bad-audit-log-coverage-control-not-verified.yaml":               "reference: guideline coverage controls must be verified controls",
	"test/test-data/bad-audit-log-coverage-finding-not-on-control.yaml":             "reference: guideline coverage findings must be findings on its controls",
	"test/test-data/bad-audit-log-fidelity-fail-without-finding.yaml":               "reference: a Not Satisfied fidelity check needs a finding on its control",
	"test/test-data/bad-audit-log-finding-control-not-verified.yaml":                "reference: finding control must be a verified control",
	"test/test-data/bad-audit-log-observation-control-undeclared.yaml":              "reference: an observation control reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-audit-log-reference-undeclared.yaml":                        "reference: policy reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-audit-log-unsatisfied-without-finding.yaml":                 "reference: a questioned verification needs a finding on its control",
	"test/test-data/bad-audit-log-validation-not-found.yaml":                        "reference: a cited validation must be declared in method-validations",
	"test/test-data/bad-audit-log-validation-other-method.yaml":                     "reference: a cited validation must cover the check's plan and method",
	"test/test-data/bad-audit-log-unknown-role.yaml":                                "reference: owner.accountable role must be declared in stakeholders",
	"test/test-data/bad-audit-log-evidence-source-undeclared.yaml":                  "reference: evidence source.reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-audit-log-unknown-consulted-role.yaml":                      "reference: owner.consulted role must be declared in stakeholders",
	"test/test-data/bad-audit-log-unknown-informed-role.yaml":                       "reference: owner.informed role must be declared in stakeholders",
	"test/test-data/bad-audit-log-unknown-responsible-role.yaml":                    "reference: owner.responsible role must be declared in stakeholders",
	"test/test-data/bad-capability-invalid-group.yaml":                              "reference: capability group must be declared in groups",
	"test/test-data/bad-control-invalid-applicability.yaml":                         "reference: assessment requirement applicability must be declared in applicability-groups",
	"test/test-data/bad-control-invalid-group.yaml":                                 "reference: control group must be declared in groups",
	"test/test-data/bad-evaluation-log-evidence-source-undeclared.yaml":             "reference: evidence source.reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-evaluation-log-mismatched-reference-id.yaml":                "reference: requirement reference-id must match parent control reference-id",
	"test/test-data/bad-evaluation-log-selection-reference-undeclared.yaml":         "reference: selection reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-guidance-applicability-without-applicability-groups.yaml":   "reference: guideline applicability requires metadata.applicability-groups declared",
	"test/test-data/bad-guidance-dangling-see-also.yaml":                            "reference: see-also must name a declared guideline id",
	"test/test-data/bad-guidance-invalid-applicability.yaml":                        "reference: guideline applicability must be declared in applicability-groups",
	"test/test-data/bad-guidance-invalid-group.yaml":                                "reference: guideline group must be declared in groups",
	"test/test-data/bad-no-groups.yaml":                                             "reference: control group requires groups declared",
	"test/test-data/bad-policy-residual-reference-undeclared.yaml":                  "reference: residual treatment reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-policy-scope-asset-id-duplicate.yaml":                       "uniqueness: scope asset ids must be unique",
	"test/test-data/bad-policy-scope-asset-reference-undeclared.yaml":               "reference: scope asset class reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-policy-binding-source-undeclared.yaml":                      "reference: a guidance binding's source reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-policy-implements-guidance-not-selected.yaml":               "reference: a control selection's implements must name a guidance catalog selected in requirements.guidance",
	"test/test-data/bad-policy-level-not-carried.yaml":                              "reference: requirements applicability levels must be carried by a scope asset",
	"test/test-data/bad-policy-justification-empty.yaml":                            "conditional: a selection justification names what it implements or mitigates",
	"test/test-data/bad-policy-residual-duplicate.yaml":                             "uniqueness: one residual per register treatment",
	"test/test-data/bad-policy-plan-criteria-undeclared.yaml":                       "reference: plan criteria reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-risk-catalog-treatment-risk-undeclared.yaml":                "reference: treatment risk must be a risk the register lists",
	"test/test-data/bad-risk-catalog-treatment-id-duplicate.yaml":                   "uniqueness: treatment ids must be unique across mitigated, accepted and shared",
	"test/test-data/bad-risk-catalog-accepted-target-unknown.yaml":                  "reference: acceptance target-id must name a mitigated treatment",
	"test/test-data/bad-risk-catalog-shared-unknown-party.yaml":                     "reference: shared risk party must be declared in stakeholders",
	"test/test-data/bad-risk-catalog-accepted-authority-unknown-role.yaml":          "reference: acceptance authority role must be declared in stakeholders",
	"test/test-data/bad-risk-catalog-criterion-id-duplicate.yaml":                   "uniqueness: criterion ids must be unique across the register",
	"test/test-data/bad-policy-accountable-without-assignment.yaml":                 "reference: accountable role requires a stakeholder assignment",
	"test/test-data/bad-policy-extends-undeclared.yaml":                             "reference: extends reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-policy-plan-reference-undeclared.yaml":                      "reference: assessment plan reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-policy-requirements-empty.yaml":                             "conditional: requirements must select from guidance or control catalogs",
	"test/test-data/bad-policy-selection-selects-nothing.yaml":                      "conditional: a requirements item must set applicability or entries",
	"test/test-data/bad-policy-justification-reference-undeclared.yaml":             "reference: justification implements/mitigates reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-policy-accepts-reference-undeclared.yaml":                   "reference: exclusion justification accepts reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-policy-exclusion-mitigates.yaml":                            "conditional: an exclusion's justification never sets mitigates",
	"test/test-data/bad-policy-selection-accepts.yaml":                              "conditional: a selection's justification never sets accepts",
	"test/test-data/bad-policy-selection-reference-undeclared.yaml":                 "reference: requirements item reference-id must be declared in metadata.mapping-references",
	"test/test-data/bad-policy-retention-undeclared-anchor.yaml":                    "reference: retention obligation anchor must be declared",
	"test/test-data/bad-policy-unknown-consulted-role.yaml":                         "reference: contacts.consulted role must be declared in stakeholders",
	"test/test-data/bad-policy-unknown-informed-role.yaml":                          "reference: contacts.informed role must be declared in stakeholders",
	"test/test-data/bad-policy-unknown-responsible-role.yaml":                       "reference: contacts.responsible role must be declared in stakeholders",
	"test/test-data/bad-policy-unknown-role.yaml":                                   "reference: owner role must be declared in stakeholders",
	"test/test-data/bad-principle-invalid-group.yaml":                               "reference: principle group must be declared in groups",
	"test/test-data/bad-risk-catalog-invalid-group.yaml":                            "reference: risk group must be declared in groups",
	"test/test-data/bad-risk-catalog-asset-owner-unknown-role.yaml":                 "reference: asset class owner role must be declared in stakeholders",
	"test/test-data/bad-risk-catalog-scope-asset-class-undeclared.yaml":             "reference: scope asset class must be declared in asset-classes",
	"test/test-data/bad-risk-catalog-undeclared-asset-class.yaml":                   "reference: risk asset class must be declared in asset-classes",
	"test/test-data/bad-risk-catalog-asset-sensitivity-undeclared.yaml":             "reference: asset class sensitivity must be declared in classifications",
	"test/test-data/bad-risk-catalog-undeclared-classification.yaml":                "reference: asset class classification must be declared in classifications",
	"test/test-data/bad-risk-catalog-classification-register-undeclared.yaml":       "reference: an asset class classification names this register or the one it extends",
	"test/test-data/bad-risk-catalog-group-register-undeclared.yaml":                "reference: a risk group names this register or the one it extends",
	"test/test-data/bad-risk-catalog-extends-asset-class-register-undeclared.yaml":  "reference: a risk asset class names this register or the one it extends",
	"test/test-data/bad-risk-catalog-extends-own-asset-class-undeclared.yaml":       "reference: a risk asset class named with the register's own id must be declared, also in a child register",
	"test/test-data/bad-risk-catalog-extends-own-classification-undeclared.yaml":    "reference: a classification named with the register's own id must be declared, also in a child register",
	"test/test-data/bad-risk-catalog-extends-own-group-undeclared.yaml":             "reference: a risk category named with the register's own id must be declared, also in a child register",
	"test/test-data/bad-risk-catalog-extends-own-scope-asset-class-undeclared.yaml": "reference: a scope asset class named with the register's own id must be declared, also in a child register",
	"test/test-data/bad-risk-catalog-extends-treatment-parent-risk.yaml":            "reference: treatment risk must be a risk the register lists; a child inherits none",
	"test/test-data/bad-risk-catalog-extends-accepted-target-parent.yaml":           "reference: acceptance target-id must name a mitigated treatment of this register; a child inherits none",
	"test/test-data/bad-risk-catalog-accepted-without-stakeholders.yaml":            "conditional-on-sibling: an acceptance requires stakeholders declaring its authority role",
	"test/test-data/bad-risk-catalog-asset-class-baseline-lowered.yaml":             "comparison: an asset class baseline impact is at least its classification's",
	"test/test-data/bad-policy-residual-acceptor-undeclared.yaml":                   "reference: a residual accepted-by role must be declared in stakeholders",
	"test/test-data/bad-risk-catalog-owner-without-stakeholders.yaml":               "reference: owner requires stakeholders declared",
	"test/test-data/bad-risk-catalog-risk-unknown-consulted-role.yaml":              "reference: risk owner.consulted role must be declared in stakeholders",
	"test/test-data/bad-risk-catalog-risk-unknown-informed-role.yaml":               "reference: risk owner.informed role must be declared in stakeholders",
	"test/test-data/bad-risk-catalog-risk-unknown-responsible-role.yaml":            "reference: risk owner.responsible role must be declared in stakeholders",
	"test/test-data/bad-risk-catalog-risk-unknown-role.yaml":                        "reference: risk owner role must be declared in stakeholders",
	"test/test-data/bad-risk-catalog-stakeholders-unknown-party.yaml":               "reference: assignment party must be declared in stakeholders.parties",
	"test/test-data/bad-risk-catalog-stakeholders-unknown-role.yaml":                "reference: assignment role must be declared in stakeholders.roles",
	"test/test-data/bad-threat-invalid-group.yaml":                                  "reference: threat group must be declared in groups",
	"test/test-data/bad-vector-invalid-group.yaml":                                  "reference: vector group must be declared in groups",

	// Cross-field conditionals: CUE `if` guards omitted by `cue def --out jsonschema`.
	"test/test-data/bad-multi-entry-mapping-both-ids.yaml":                   "conditional: exactly one of entry-id and reference-id per entry",
	"test/test-data/bad-multi-entry-mapping-empty-entry.yaml":                "conditional: exactly one of entry-id and reference-id per entry",
	"test/test-data/bad-multi-entry-mapping-no-id.yaml":                      "conditional: exactly one of entry-id and reference-id per entry",
	"test/test-data/bad-risk-catalog-extends-rating-partial.yaml":            "conditional: a rating sets impact, likelihood, severity and rationale together",
	"test/test-data/bad-risk-catalog-rating-partial.yaml":                    "conditional: a rating sets impact, likelihood, severity and rationale together",
	"test/test-data/bad-risk-catalog-rating-impact-only.yaml":                "conditional: a rating sets impact, likelihood, severity and rationale together",
	"test/test-data/bad-risk-catalog-rating-likelihood-only.yaml":            "conditional: a rating sets impact, likelihood, severity and rationale together",
	"test/test-data/bad-risk-catalog-rating-severity-only.yaml":              "conditional: a rating sets impact, likelihood, severity and rationale together",
	"test/test-data/bad-risk-catalog-risks-without-scope.yaml":               "conditional: risks listed require scope",
	"test/test-data/bad-enforcement-clear-failed.yaml":                       "conditional: clear disposition cannot cite failed assessment",
	"test/test-data/bad-evaluation-log-evidence-entry-id-not-artifact.yaml":  "conditional: evidence source.entry-id requires artifact type",
	"test/test-data/bad-evaluation-log-evidence-payload-with-digest.yaml":    "conditional: inline payload forbids source.digest",
	"test/test-data/bad-evaluation-log-config-selection-with-policy.yaml":    "conditional: a selection from configuration names no policy",
	"test/test-data/bad-evaluation-log-policy-selection-without-policy.yaml": "conditional: a selection from a Policy must name the policy",
	"test/test-data/bad-lifecycle.yaml":                                      "conditional: retired guideline forbids recommendations",
	"test/test-data/bad-policy-retention-collected-at-without-duration.yaml": "conditional: collected-at retention obligation requires duration",
	"test/test-data/bad-policy-scope-selector-empty.yaml":                    "conditional: scope asset selector sets at least one field",
	"test/test-data/bad-evaluation-log-steps-executed-exceeds-steps.yaml":    "conditional: steps-executed cannot exceed listed steps",
	"test/test-data/fragments/bad-evidence-payload-with-download-url.yaml":   "conditional: inline payload forbids source.download-url",
	"test/test-data/fragments/bad-evidence-payload-with-size.yaml":           "conditional: inline payload forbids source.size",
}

// TestGeneratedSchemaRejectsBadFixtures runs every `expect: invalid` fixture in
// test/test-data/fixtures.yaml through the generated JSON Schema.
func TestGeneratedSchemaRejectsBadFixtures(t *testing.T) {
	if _, err := exec.LookPath("cue"); err != nil {
		t.Skip("cue binary not found on PATH; skipping test")
	}
	schemaDir := filepath.Join("..", "..", "..", "..")
	doc, err := NewGenerator(schemaDir).Generate()
	if err != nil {
		t.Fatalf("Generate failed: %v", err)
	}
	c := compilerFor(t, doc)

	manifestData, err := os.ReadFile(filepath.Join(schemaDir, "test", "test-data", "fixtures.yaml"))
	if err != nil {
		t.Fatalf("read fixtures.yaml: %v", err)
	}
	var manifest fixtureManifest
	if err := yaml.Unmarshal(manifestData, &manifest); err != nil {
		t.Fatalf("unmarshal fixtures.yaml: %v", err)
	}

	seen := make(map[string]bool)
	for _, row := range manifest.Fixtures {
		if row.Schema.Expect != "invalid" || len(row.Files) != 1 {
			continue
		}
		relPath := row.Files[0]
		seen[relPath] = true
		defName := strings.TrimPrefix(row.Definition, "#")
		if mapped, ok := strictHelpers[defName]; ok {
			defName = mapped
		}

		t.Run(filepath.Base(relPath), func(t *testing.T) {
			sch, err := c.Compile("schema.json#/$defs/" + defName)
			if err != nil {
				t.Fatalf("Compile %s: %v", defName, err)
			}
			err = sch.Validate(loadFixturePath(t, filepath.Join(schemaDir, relPath)))
			reason, isCueOnly := cueOnlyBadFixtures[relPath]
			if err == nil && !isCueOnly {
				t.Errorf("%s (%s) passed JSON Schema %s, but cue vet rejects it; if JSON Schema cannot express this rule, add it to cueOnlyBadFixtures in cmd/internal/cmd/jsonschema/parity_test.go", relPath, row.Description, defName)
			}
			if err != nil && isCueOnly {
				t.Errorf("%s is listed as CUE-only (%s), but JSON Schema rejected it: %v", relPath, reason, err)
			}
		})
	}

	for path := range cueOnlyBadFixtures {
		if !seen[path] {
			t.Errorf("cueOnlyBadFixtures entry %q is not an invalid single-file fixture in fixtures.yaml", path)
		}
	}
}

// TestSchemaFieldByteOrder pins that Schema fields are declared in strictly
// increasing byte order of their JSON tag names so marshaled output keeps
// deterministic sorted key order.
func TestSchemaFieldByteOrder(t *testing.T) {
	typ := reflect.TypeOf(Schema{})
	prev := ""
	for i := range typ.NumField() {
		tag := typ.Field(i).Tag.Get("json")
		if tag == "-" || tag == "" {
			continue
		}
		name := strings.Split(tag, ",")[0]
		if prev != "" && prev >= name {
			t.Errorf("Schema field %s (%q) is not in strictly increasing byte order after %q", typ.Field(i).Name, name, prev)
		}
		prev = name
	}
}

func TestSchemaLookupNilSafe(t *testing.T) {
	var nilSchema *Schema
	if got := nilSchema.prop("anything"); got != nil {
		t.Errorf("nil.prop() = %v, want nil", got)
	}
	if got := nilSchema.RefName(); got != "" {
		t.Errorf("nil.RefName() = %q, want empty string", got)
	}
	if nilSchema.isBareRef() {
		t.Errorf("nil.isBareRef() = true, want false")
	}
}

func TestExtractHelperRulesErrorOnMissingGuards(t *testing.T) {
	tmp := t.TempDir()
	g := NewGenerator(tmp)
	if _, _, err := g.extractHelperRules(tmp); err == nil {
		t.Fatal("expected error for empty schema dir, got nil")
	}
}

func TestNormalizeArrayLength(t *testing.T) {
	one := 1
	s := &Schema{
		Properties: map[string]*Schema{
			"list": {Type: "array", MinLength: &one},
			"name": {Type: "string", MinLength: &one},
		},
	}
	s.walk(normalizeArrayLength)

	if l := s.prop("list"); l.MinItems == nil || *l.MinItems != 1 || l.MinLength != nil {
		t.Errorf("array: want minItems 1 and no minLength, got minItems=%v minLength=%v", l.MinItems, l.MinLength)
	}
	if n := s.prop("name"); n.MinLength == nil || n.MinItems != nil {
		t.Errorf("string: want minLength kept, got minItems=%v minLength=%v", n.MinItems, n.MinLength)
	}
}

func compilerFor(t *testing.T, doc *Schema) *jsonschema.Compiler {
	t.Helper()
	b, err := json.Marshal(doc)
	if err != nil {
		t.Fatalf("marshal schema: %v", err)
	}
	parsed, err := jsonschema.UnmarshalJSON(bytes.NewReader(b))
	if err != nil {
		t.Fatalf("unmarshal schema doc: %v", err)
	}
	c := jsonschema.NewCompiler()
	if err := c.AddResource("schema.json", parsed); err != nil {
		t.Fatalf("AddResource: %v", err)
	}
	return c
}

func loadFixturePath(t *testing.T, path string) any {
	t.Helper()
	data, err := os.ReadFile(path)
	if err != nil {
		t.Fatalf("read fixture: %v", err)
	}
	var raw any
	if err := yaml.Unmarshal(data, &raw); err != nil {
		t.Fatalf("unmarshal yaml: %v", err)
	}
	b, err := json.Marshal(raw)
	if err != nil {
		t.Fatalf("marshal fixture: %v", err)
	}
	v, err := jsonschema.UnmarshalJSON(bytes.NewReader(b))
	if err != nil {
		t.Fatalf("unmarshal fixture: %v", err)
	}
	return v
}
