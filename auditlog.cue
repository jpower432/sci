// SPDX-License-Identifier: Apache-2.0

// Schema lifecycle: experimental | stable | deprecated
@gemara(status="experimental")
package gemara

import "list"

@go(gemara)

// AuditLog records an audit's work in three steps. It verifies each requirement
// the audited Policy governs, finds by deciding compliance once per control
// objective or risk, and concludes with one opinion on the target.
#AuditLog: AL={
	#Log
	metadata: type: "AuditLog"

	// owner defines the RACI roles responsible for managing the audit
	owner?: #RACI @go(Owner)

	// stakeholders defines the parties, roles, and assignments for this audit
	stakeholders?: #Stakeholders @go(Stakeholders,optional=nillable)

	// opinion is the audit's conclusion in one word
	opinion: #Opinion

	// summary is that conclusion in prose, against the objectives
	summary: string

	// policy is the single versioned artifact the evidence was compared against.
	// It also defines scope, so the completeness claim has a governed set.
	policy: #ArtifactMapping

	// objectives are what this audit set out to establish
	objectives: [string, ...string]

	// verifications are one entry per requirement the policy governs
	verifications: [#VerificationLog, ...#VerificationLog] @go(Verifications,type=[]*VerificationLog)

	// method-validations are the validations of assessment methods this audit
	// relied on, declared once and cited from fidelity checks
	MV="method-validations"?: [#MethodValidation, ...#MethodValidation] @go(MethodValidations,type=[]*MethodValidation)

	// findings are the audit's decisions about control objectives and risks
	findings?: [...#AuditFinding] @go(Findings,type=[]*AuditFinding)

	// observations are what the audit noted that decides nothing: observations and strengths, kept apart from findings
	observations?: [#Observation, ...#Observation] @go(Observations,type=[]*Observation)

	// coverage records how the audit judged each guideline the policy adopted
	coverage?: [#GuidelineCoverage, ...#GuidelineCoverage] @go(Coverage,type=[]*GuidelineCoverage)

	// The mapping-reference ids declared in this log's metadata, and the log's own
	// id, which a reference-id may also name.
	//
	// The declared ids are field names, so a mapping reference with no id leaves
	// them incomplete and the checks wait until the id is supplied; the missing id
	// is reported where it is missing. They are read by iterating metadata's
	// fields, because selecting mapping-references directly fails as a whole when
	// any one entry is invalid, and every reference would then be reported as
	// undeclared.
	_declaredReferenceIDs: {
		for k, refs in metadata if k == "mapping-references" for r in refs {(r.id): true}
		for k, v in metadata if k == "id" {(v): true}
	}

	// The checks below are assignments rather than conditions. An assignment
	// involving an incomplete item stays incomplete and waits, while a condition
	// fails on it and hides every other error in the log.

	// The policy is read from this log's metadata, so its reference-id must be
	// declared there or be the log's own id.
	_referenceDeclared: "policy \(policy."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[policy."reference-id"]

	// controls the audit verified, keyed "reference-id/entry-id". Aliases of one
	// catalog are not resolved.
	_verifiedControls: {
		for v in verifications
		if v."effective-requirement".control != _|_ {
			"\(v."effective-requirement".control."reference-id")/\(v."effective-requirement".control."entry-id")": true
		}
	}

	// controls findings decide, keyed the same way
	_findingControls: {
		if len(_hasFindings) > 0 {
			for f in findings
			if f.control != _|_ {
				"\(f.control."reference-id")/\(f.control."entry-id")": true
			}
		}
	}

	// the ids of the findings on each control, keyed by the control. A finding id
	// repeated is reported by its own check and does not conflict here.
	_findingsByControl: {
		if len(_hasFindings) > 0 {
			for f in findings
			if f.control != _|_ {
				"\(f.control."reference-id")/\(f.control."entry-id")": (f.id): true
			}
		}
	}

	// whether the log declares method-validations at all, read from the log's
	// own field names so one invalid validation does not make the list look absent
	_hasValidations: [for k, _ in AL if k == "method-validations" {true}]

	// whether the log declares findings or coverage, read the same way
	_hasFindings: [for k, _ in AL if k == "findings" {true}]
	_hasCoverage: [for k, _ in AL if k == "coverage" {true}]

	// the validation ids declared in method-validations
	_validationIDs: {
		if len(MV) > 0 {
			for i, _ in MV {(MV[i].id): true}
		}
	}

	// the method uses each validation covers, keyed "id|plan|method" where plan is
	// empty if the use names none
	_validationUses: {
		if len(_hasValidations) > 0 {
			for m in MV
			for u in m.methods {
				let pk = {
					if u.plan != _|_ {v: "\(u.plan."reference-id")/\(u.plan."entry-id")"}
					if u.plan == _|_ {v: ""}
				}
				"\(m.id)|\(pk.v)|\(u.method."reference-id")/\(u.method."entry-id")": true
			}
		}
	}

	// The outcomes and determinations that a reader would question, the fidelity
	// aspects, and the status that needs a degree. These are lookups rather than
	// comparisons, because comparing a value that is not yet concrete fails the
	// bare definition, while a lookup waits. Each table mirrors an enum: _questionedOutcomes
	// lists the questioned values of #Determination (the outcome and each check's
	// determination), _validationAspect and _otherAspects split #FidelityAspect, and
	// _notCompliant is the #ComplianceStatus value that needs a degree. A value added
	// to one of those enums must be added to its table here, or the rules that read the
	// table skip it silently.
	_questionedOutcomes: {"Not Satisfied": true, "Undetermined": true}
	_validationAspect: {"Validation": true}
	_otherAspects: {"Method": true, "Executor": true, "Cadence": true, "Parameters": true}
	_notCompliant: {"Not Compliant": true}

	// Each verification is checked against the rest of the log: its references are
	// declared, a verification a reader would question has a finding, and its
	// fidelity checks and evidence are consistent.
	if len(verifications) > 0 {
		for i, v in verifications {
			let req = v."effective-requirement"

			// A requirement's control, requirement and plan are read from this log's
			// metadata, so each reference-id must be declared there or be the log's
			// own id.
			if req.control != _|_ {
				_referenceDeclared: "verifications[\(i)] control \(req.control."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[req.control."reference-id"]
			}
			if req.requirement != _|_ {
				_referenceDeclared: "verifications[\(i)] requirement \(req.requirement."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[req.requirement."reference-id"]
			}
			if req.plan != _|_ {
				_referenceDeclared: "verifications[\(i)] plan \(req.plan."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[req.plan."reference-id"]
			}

			// Assessments name where each assessment is recorded, so their reference-id
			// must be declared or be the log's own id.
			if v.assessments != _|_ {
				for a in v.assessments {
					_referenceDeclared: "verifications[\(i)] assessment \(a."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[a."reference-id"]
				}
			}

			// A fidelity check's method names the policy that declares it, so its
			// reference-id must be declared or be the log's own id.
			if v.fidelity != _|_ {
				for c in v.fidelity
				if c.method != _|_ {
					_referenceDeclared: "verifications[\(i)] fidelity method \(c.method."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[c.method."reference-id"]
				}
			}

			// A verification that is not Satisfied or Not Applicable, or that has a
			// fidelity check that is Not Satisfied or Undetermined, is one a reader
			// would question, so a finding on its requirement's control must decide it.
			let questionedChecks = [
				if v.fidelity != _|_ for c in v.fidelity
				if _questionedOutcomes[c.determination] != _|_ {c},
			]
			if _questionedOutcomes[v.outcome] != _|_ || len(questionedChecks) > 0 {
				_verificationNeedsFinding: "verifications[\(i)] needs a finding on control \(req.control."reference-id")/\(req.control."entry-id")": true & _findingControls["\(req.control."reference-id")/\(req.control."entry-id")"]
			}

			// A verification bound to an assessment plan records at least one fidelity
			// check, because the plan says how the evidence should have been produced.
			if req.plan != _|_
			if v.fidelity == _|_ {
				_planNeedsFidelity: "verifications[\(i)]": error("verification \(i) has a plan and needs at least one fidelity check")
			}

			if v.fidelity != _|_ {
				for k, c in v.fidelity {
					// A Validation check names the method whose validation it judges.
					if _validationAspect[c.aspect] != _|_
					if c.method == _|_ {
						_validationNeedsMethod: "verifications[\(i)].fidelity[\(k)]": error("a Validation check needs a method")
					}

					// Only a Validation check cites a validation.
					if _otherAspects[c.aspect] != _|_
					if c.validation != _|_ {
						_validationOnlyOnValidationCheck: "verifications[\(i)].fidelity[\(k)]": error("only a Validation check cites a validation")
					}

					if c.validation != _|_ {
						// A validation can be cited only where the audit declares method-validations.
						if len(_hasValidations) == 0 {
							_validationExists: "verifications[\(i)].fidelity[\(k)] cites validation \(c.validation), and the audit declares no method-validations": error("a validation is cited but the audit declares no method-validations")
						}

						// A cited validation is declared in method-validations.
						_validationExists: "verifications[\(i)].fidelity[\(k)] cites validation \(c.validation), which is not declared in method-validations": true & _validationIDs[c.validation]

						// A cited validation covers the check's use: the verification's plan,
						// or no plan, together with the check's method.
						if c.method != _|_
						if _validationIDs[c.validation] != _|_ {
							let pk = {
								if req.plan != _|_ {v: "\(req.plan."reference-id")/\(req.plan."entry-id")"}
								if req.plan == _|_ {v: ""}
							}
							_validationMethodMatches: "verifications[\(i)].fidelity[\(k)] cites validation \(c.validation), which does not cover this plan and method": true & _validationUses["\(c.validation)|\(pk.v)|\(c.method."reference-id")/\(c.method."entry-id")"]
						}
					}
				}
			}
		}

		// Within one evidence list an id appears once: listing an item twice in the
		// same place says nothing. Every rule here skips an item with no id, which
		// the schema already reports where the id is missing.
		for i, v in verifications
		if v.evidence != _|_ {
			let positions = {
				for k, item in v.evidence
				if item.id != _|_ {
					(item.id): "\(k)": k
				}
			}
			for id, ks in positions
			if len(ks) > 1 {
				_evidenceIDRepeatedInList: "\(i)": (id): error("evidence id \(id) appears more than once in one evidence list")
			}
		}

		// Across the log an evidence id names exactly one evidence item. The same
		// item may appear under its id in another verification's evidence, which is
		// how one artifact supports several verifications; two different items may
		// not share an id. Each occurrence is compared with the first occurrence of
		// its id, so a log where many verifications cite one item validates in linear
		// time.
		_evidenceByID: {
			for i, v in verifications
			if v.evidence != _|_
			for k, item in v.evidence
			if item.id != _|_ {
				(item.id): "verifications.\(i).evidence.\(k)": item
			}
		}
		for id, occurrences in _evidenceByID {
			let at = [for o, _ in occurrences {o}]
			let items = [for o in occurrences {o}]
			for n, item in items
			if n > 0 {
				_evidenceIDReuse: "evidence id \(id) names two different evidence items in this log: \(at[n]) differs from \(at[0])": true & (item == items[0])
			}
		}

		// An evidence source names where the evidence came from, so its reference-id
		// must be a mapping reference declared in this log's metadata, or the log's
		// own id.
		for v in verifications
		if v.evidence != _|_
		for item in v.evidence
		if item.id != _|_
		if item.source != _|_ {
			_evidenceSourceDeclared: "evidence \(item.id) names a source that is not declared in metadata.mapping-references": true & _declaredReferenceIDs[item.source."reference-id"]
		}
	}

	// Finding ids are unique, because guideline coverage cites them, and an
	// observation's id is unique among them too.
	_uniqueFindingIds: {
		for i, f in findings {(f.id): "findings[\(i)]"}
		for k, obs in AL if k == "observations" for i, o in obs {(o.id): "observations[\(i)]"}
	}

	// Each control objective is decided once. Aliases of one catalog are not
	// resolved, so two aliases count as two controls.
	_controlDecidedOnce: {for i, f in findings if f.control != _|_ {"\(f.control."reference-id")/\(f.control."entry-id")": "findings[\(i)]"}}

	// Each risk is decided once where it is the finding's only subject. A
	// finding that also names a control decides the control and may share a risk.
	_riskDecidedOnce: {for i, f in findings if f.risk != _|_ if f.control == _|_ {"\(f.risk."reference-id")/\(f.risk."entry-id")": "findings[\(i)]"}}

	// Each finding names a subject the audit verified, its references are
	// declared, and a Not Compliant control finding states a degree.
	_findingChecks: {
		if len(_hasFindings) > 0 {
			for i, f in findings {
				// A finding names a control, a risk or both.
				if f.control == _|_
				if f.risk == _|_ {
					_findingHasSubject: "findings[\(i)]": error("a finding names a control, a risk or both")
				}

				// A finding's control is one the audit verified.
				if f.control != _|_ {
					_findingControlVerified: "findings[\(i)] decides control \(f.control."reference-id")/\(f.control."entry-id"), which the audit did not verify": true & _verifiedControls["\(f.control."reference-id")/\(f.control."entry-id")"]
					_referenceDeclared: "findings[\(i)] control \(f.control."reference-id") is not declared in metadata.mapping-references":                       true & _declaredReferenceIDs[f.control."reference-id"]
				}

				// A finding's risk and response are read from this log's metadata, so each
				// reference-id must be declared there or be the log's own id.
				if f.risk != _|_ {
					_referenceDeclared: "findings[\(i)] risk \(f.risk."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[f.risk."reference-id"]
				}
				if f.response != _|_ {
					_referenceDeclared: "findings[\(i)] response \(f.response."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[f.response."reference-id"]
				}

				// A residual's treatment and assessed risk are read from this log's
				// metadata, so each reference-id must be declared there or be the log's
				// own id.
				if f.residual != _|_ {
					_referenceDeclared: "findings[\(i)] residual treatment \(f.residual.treatment."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[f.residual.treatment."reference-id"]
					if f.residual."assessed-risk" != _|_ {
						_referenceDeclared: "findings[\(i)] residual assessed-risk \(f.residual."assessed-risk"."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[f.residual."assessed-risk"."reference-id"]
					}
				}

				// A Not Compliant finding that names a control states a degree, with or
				// without a residual.
				if _notCompliant[f.status] != _|_
				if f.control != _|_
				if f.degree == _|_ {
					_degreeRequired: "findings[\(i)]": error("a Not Compliant control finding needs a degree")
				}
			}
		}
	}

	// An observation's control is read from this log's metadata, as a finding's is,
	// so its reference-id must be declared there or be the log's own id.
	for k, obs in AL if k == "observations" for i, o in obs if o.control != _|_ {
		_referenceDeclared: "observations[\(i)] control \(o.control."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[o.control."reference-id"]
	}

	// Each guideline's controls are verified, its findings are findings on those
	// controls, and its references are declared.
	_coverageChecks: {
		if len(_hasCoverage) > 0 {
			for i, g in coverage {
				// A guideline is read from this log's metadata, so its reference-id must be
				// declared there or be the log's own id.
				_referenceDeclared: "coverage[\(i)] guideline \(g.guideline."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[g.guideline."reference-id"]

				let controlKeys = [if g.controls != _|_ for c in g.controls {"\(c."reference-id")/\(c."entry-id")"}]

				if g.controls != _|_ {
					for c in g.controls {
						// A guideline's controls are controls the audit verified.
						_coverageControlVerified: "coverage[\(i)] names control \(c."reference-id")/\(c."entry-id"), which the audit did not verify": true & _verifiedControls["\(c."reference-id")/\(c."entry-id")"]
						_referenceDeclared: "coverage[\(i)] control \(c."reference-id") is not declared in metadata.mapping-references":              true & _declaredReferenceIDs[c."reference-id"]
					}
				}

				// A guideline's findings are findings on its controls.
				if g.findings != _|_ {
					_coverageFindingIDs: "\(i)": {
						for ck in controlKeys
						if _findingsByControl[ck] != _|_
						for fid, _ in _findingsByControl[ck] {(fid): true}
					}
					for id in g.findings {
						_coverageFindingOnControl: "coverage[\(i)] names finding \(id), which is not a finding on one of its controls": true & _coverageFindingIDs["\(i)"][id]
					}
				}

				// A guideline can't be tested, so one with no controls says why in a
				// rationale.
				if g.controls == _|_
				if g.rationale == _|_ {
					_rationaleRequired: "coverage[\(i)]": error("a guideline with no controls needs a rationale")
				}
			}
		}
	}

	// Validation ids are unique, because fidelity checks cite them.
	_uniqueValidationIds: {for i, m in MV {(m.id): "method-validations[\(i)]"}}

	// A method validation's methods and corpus are read from this log's metadata,
	// so each reference-id must be declared there or be the log's own id.
	_validationChecks: {
		if len(_hasValidations) > 0 {
			for i, m in MV {
				_referenceDeclared: "method-validations[\(i)] corpus \(m.corpus."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[m.corpus."reference-id"]
				for u in m.methods {
					_referenceDeclared: "method-validations[\(i)] method \(u.method."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[u.method."reference-id"]
					if u.plan != _|_ {
						_referenceDeclared: "method-validations[\(i)] plan \(u.plan."reference-id") is not declared in metadata.mapping-references": true & _declaredReferenceIDs[u.plan."reference-id"]
					}
				}
			}
		}
	}

	// when an owner is declared, stakeholders must be defined and every role named in owner must be declared in stakeholders.roles
	if owner != _|_ {
		stakeholders: #Stakeholders
		let _validRoleIds = [for r in stakeholders.roles {r.id}]

		for j, roleId in owner.responsible {
			_auditOwnerValidationResp: "\(j)": _validRoleIds & list.Contains(roleId)
		}
		for j, roleId in owner.accountable {
			_auditOwnerValidationAcct: "\(j)": _validRoleIds & list.Contains(roleId)
		}
		if owner.consulted != _|_ {
			for j, roleId in owner.consulted {
				_auditOwnerValidationCons: "\(j)": _validRoleIds & list.Contains(roleId)
			}
		}
		if owner.informed != _|_ {
			for j, roleId in owner.informed {
				_auditOwnerValidationInfo: "\(j)": _validRoleIds & list.Contains(roleId)
			}
		}
	}
}

// Determination is the auditor's judgment of one verification or fidelity check.
#Determination:
	// Satisfied: the evidence meets the requirement, or the check found the work done as the policy prescribed.
	"Satisfied" |
	// Not Satisfied: the evidence does not meet the requirement, or the check found a divergence from what the policy prescribed.
	"Not Satisfied" |
	// Not Applicable: the requirement's evaluations found a precondition of it false (EvaluationLog Not Applicable); an exclusion in the Policy's requirements is not a verification at all.
	"Not Applicable" |
	// Undetermined: the auditor could not decide from the evidence.
	"Undetermined" @go(-)

// ComplianceStatus is the audit's decision about one control objective or risk.
#ComplianceStatus: "Compliant" | "Not Compliant" | "Not Applicable" | "Undetermined" @go(-)

// Opinion is the audit's conclusion on the target in one word.
#Opinion: "Passed" | "Passed with Conditions" | "Failed" | "Undetermined" @go(-)

// VerificationLog records the audit's check of one requirement the policy governs.
#VerificationLog: {
	// effective-requirement is what the policy required, resolved at audit time
	"effective-requirement": #EffectiveRequirement @go(EffectiveRequirement)

	// outcome is whether the evidence satisfied the requirement
	outcome: #Determination

	// rationale says what in the evidence established the outcome, where the
	// evidence doesn't say so itself
	rationale?: string

	// assessments names the assessments the outcome rests on
	assessments?: [#EvidenceMapping, ...#EvidenceMapping] @go(Assessments)

	// evidence records the data sources that support this verification
	evidence?: [#Evidence, ...#Evidence] @go(Evidence,type=[]Evidence)
	evidence?: [#_EvidenceStrict, ...#_EvidenceStrict]

	// fidelity records whether the evidence was obtained the way the policy
	// prescribed, one entry per thing checked
	fidelity?: [#FidelityCheck, ...#FidelityCheck] @go(Fidelity)
}

// EffectiveRequirement is a requirement as it applied to the target at audit time.
#EffectiveRequirement: {
	// control names the control the requirement belongs to
	control: #EntryMapping

	// requirement names the assessment requirement
	requirement: #EntryMapping

	// text is the requirement's text as it applied
	text: string

	// applicability is the applicability that selected the requirement
	applicability?: [string, ...string]

	// constraints are the policy's constraints in force on the requirement
	constraints?: [#EffectiveConstraint, ...#EffectiveConstraint] @go(Constraints)

	// plan names the assessment plan bound to this requirement, in the same shape
	// as AssessmentLog.plan from gemaraproj/gemara#506
	plan?: #EntryMapping @go(Plan,optional=nillable)

	// weight is copied from the audited Policy, like applicability
	weight?: #Weight
}

// EffectiveConstraint is a constraint of the policy in force on a requirement.
#EffectiveConstraint: {
	id:   string
	text: string
}

// FidelityAspect is what a fidelity check examined about how the evidence was
// produced. Values may be added in a minor release.
#FidelityAspect:
	// Method: the method was one the plan, or the policy's fallback, accepts.
	"Method" |
	// Executor: the executor matches the one the plan names.
	"Executor" |
	// Cadence: the run fell inside the requirement's cadence.
	"Cadence" |
	// Parameters: the values were within the plan's accepted values.
	"Parameters" |
	// Validation: the method had a validation the auditor found sufficient.
	"Validation" @go(-)

// FidelityCheck records whether one thing about how evidence was produced matched
// what the policy prescribed.
#FidelityCheck: {
	// aspect is what this check examined
	aspect: #FidelityAspect

	// method names the accepted method this check concerns, where it concerns one.
	// reference-id names the policy and entry-id names the method. The plan comes
	// from the verification's effective-requirement.plan.
	method?: #EntryMapping @go(Method,optional=nillable)

	// validation is the id of the method validation this check relied on. It
	// appears only on a Validation check. A Validation check without one records
	// that no validation was found.
	validation?: string

	// determination is the auditor's judgment of this check
	determination: #Determination

	// required and evidenced are stated for divergences: what the policy
	// prescribed, and what the evidence showed instead
	required?:  string
	evidenced?: string
}

// MethodValidation is the record of how one assessment method was validated: the
// method, the validator, the time, the corpus and every case run. It holds facts.
// Whether the validation was enough is the citing fidelity check's determination.
#MethodValidation: {
	// id identifies this validation within the audit, for fidelity checks to cite
	id: string

	// methods are the uses of the validated method this validation covers. One
	// method, such as a scanner, is often declared under several plans, and one
	// validation covers all of them.
	methods: [#MethodUse, ...#MethodUse] @go(Methods)

	// validated-by is who ran the validation
	"validated-by": #Actor @go(ValidatedBy)

	// date is when the validation was completed
	date: #Datetime

	// corpus names the reference or test corpus and its version
	corpus: #ArtifactMapping

	// cases are every case the method ran on, including the ones it got right
	cases: [#ValidationCase, ...#ValidationCase] @go(Cases)

	// held-out-from-authoring states whether the method's authors could see the
	// corpus while writing or tuning the method
	"held-out-from-authoring"?: bool @go(HeldOutFromAuthoring)
}

// MethodUse names one accepted method where a policy declares it: under a plan,
// or among the policy's own evaluation-methods when plan is absent.
#MethodUse: {
	plan?:  #EntryMapping @go(Plan,optional=nillable)
	method: #EntryMapping
}

// ValidationCase is one case a method ran on, with the known answer and the
// method's answer.
#ValidationCase: {
	// id identifies the case within the corpus
	id: string

	// exercises says what the case tests: the input kind, path or condition
	exercises: string

	// expected is the known right answer. Needs Review is allowed, for a case
	// whose right answer is to hand it to a person. Unknown is not a known answer.
	expected: #Result & ("Passed" | "Failed" | "Needs Review" | "Not Applicable")

	// actual is what the method returned
	actual: #Result & ("Passed" | "Failed" | "Needs Review" | "Not Applicable" | "Unknown")
}

// Finding is the core of a decision about a control objective or risk.
// Stand-in for the finding core in gemaraproj/gemara#626, as 0013 proposes to
// change it: no severity, and degree added. Weight comes from a Policy, so it
// sits on #AuditFinding. Ranking findings by weight and degree is a tool view.
#Finding: {
	// description explains the finding and, where the audit accepted a divergence,
	// why
	description: string

	// control names the control objective the finding decides
	control?: #EntryMapping @go(Control,optional=nillable)

	// degree is how far the control fell short
	degree?: #Degree

	// disposition says where the finding stands
	disposition?: "Open" | "Resolved" | "Waived"

	// recommendations records corrective actions for this finding
	recommendations?: [#Recommendation, ...#Recommendation] @go(Recommendations)
}

// AuditFinding is the audit's decision about one control objective or one risk. It
// decides from the verifications and doesn't restate them.
#AuditFinding: {
	#Finding

	// status is the audit's decision
	status: #ComplianceStatus

	// id uniquely identifies this finding
	id: string

	// weight is copied from the audited Policy: the highest weight among this
	// control's requirements that did not pass
	weight?: #Weight

	// response names the enforcement action behind the current disposition
	response?: #EntryMapping @go(Response,optional=nillable)

	// risk names the risk this finding decides
	risk?: #EntryMapping @go(Risk,optional=nillable)

	// residual records the actual residual risk the auditor found for one risk
	residual?: #ActualResidual @go(Residual,optional=nillable)
}

// ActualResidual is the residual risk an audit of one Policy version found remains on the
// log's one target, next to the target residual that Policy version states. It is per
// target: a view across the Policy's governed targets is a tool roll-up. It counts the
// controls as they actually performed, and it never changes a register rating, which is
// inherent. Whether it is within tolerance is derived, not stated: the actual is at most
// the max-severity of the risk's category in the register, a tool rule.
#ActualResidual: {
	// treatment names the RiskCatalog treatment (mitigated or accepted) the
	// audited Policy's residual points at; the Policy's residual for it was the target
	treatment: #EntryMapping

	// assessed-risk names the RiskCatalog risk this actual residual is about; it informs no register rating
	"assessed-risk"?: #EntryMapping @go(AssessedRisk,optional=nillable)

	// target-residual is the residual the audited Policy version states for this treatment
	"target-residual"?: #Severity @go(TargetResidual)

	// actual is the residual the audit found
	actual: #Severity

	// likelihood is how likely the residual is to be realized
	likelihood?: #Likelihood

	// rationale says how the auditor reached the actual
	rationale: string
}

// Observation is something the audit noted that decides no control objective or risk: an observation, or a strength.
#Observation: {
	// id uniquely identifies this observation among the log's findings and observations
	id: string

	// description states what the audit noted
	description: string

	// type says whether this is an observation or a strength
	type: #ObservationType

	// control names the control objective the observation is about, if any
	control?: #EntryMapping @go(Control,optional=nillable)
}

// ObservationType says whether an observation is a plain observation or a strength.
#ObservationType: "Observation" | "Strength" @go(-)

// GuidelineCoverage records how the audit judged one guideline the policy adopted.
// A guideline can't be tested, so it is judged through the controls the audit
// relied on to support it.
#GuidelineCoverage: {
	// guideline names the guideline
	guideline: #EntryMapping

	// statement says how the audit judged the guideline
	statement: string

	// controls are the verified controls the audit relied on to support the guideline
	controls?: [#EntryMapping, ...#EntryMapping] @go(Controls)

	// findings are the ids of findings on those controls
	findings?: [string, ...string]

	// rationale says why a guideline with no controls was judged as it was
	rationale?: string
}

// Recommendation provides a corrective action for a finding
#Recommendation: {
	// id uniquely identifies this recommendation
	id?: string

	// text describes the recommended corrective action
	text: string

	// required indicates whether this recommendation is a mandatory corrective action
	required: *false | bool @gemara(default=false)
}
