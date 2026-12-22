// SPDX-License-Identifier: Apache-2.0

// Schema lifecycle: experimental | stable | deprecated
@gemara(status="experimental")
package gemara

import "list"

@go(gemara)

// Policy represents a policy document with metadata, contacts, scope, extends, requirements, implementation plan, residuals, and adherence requirements.
#Policy: {
	title:    string
	metadata: #Metadata
	metadata: type: "Policy"
	contacts:     #RACI
	stakeholders: #Stakeholders @go(Stakeholders)
	stakeholders: {
		assignments: [#RoleAssignment, ...#RoleAssignment]
	}
	scope: #Scope

	// extends names the one Policy this Policy builds on. This Policy inherits the parent's resolved requirement set
	// only, and may only add: new requirements, higher weights. It never excludes an inherited requirement or lowers
	// its weight; that needs an acceptance in the register. The parent's residuals, plans
	// and weights are not inherited: this Policy's own cover every requirement it governs. The add-only rules
	// need the parent and are tool rules.
	extends?: #ArtifactMapping

	// requirements is the Policy's requirement set: the obligations it adopts from guidance catalogs and the
	// controls it selects from control catalogs. It is what a Policy that extends this one inherits. These are
	// not Layer 2 assessment requirements, which a control catalog holds and an assessment plan names.
	// Within one item, entries, applicability and exclusions intersect (entries name candidates, or every
	// entry at the selected level when only applicability is set; applicability keeps candidates at a selected level; exclusions remove last).
	// Several items may name the same catalog; their results are united, and exclusions of any item for a
	// catalog apply to all. requirements is the only place that selects.
	requirements?: #Requirements

	"implementation-plan"?: #ImplementationPlan @go(ImplementationPlan)

	// residuals states the residual risk this Policy's controls leave for each register treatment it cites, and who accepted it; an audit of this Policy version records the actual residual against the same treatment
	residuals?: [#PolicyResidual, ...#PolicyResidual]

	adherence: #Adherence

	// The mapping-reference ids declared in this Policy's metadata, which a requirements item, a justification, a scope asset's class, a residual or a plan criterion must name.
	_declaredReferenceIDs: {for k, refs in metadata if k == "mapping-references" for r in refs {(r.id): true}}

	// the Policy this one extends must be declared in metadata.mapping-references
	if extends != _|_ {
		_extendsReferenceDeclared: true & _declaredReferenceIDs[extends."reference-id"]
	}

	// requirements must select from at least one guidance catalog or control catalog
	if requirements != _|_ {
		_requirementsSelectSomething: len([if requirements.guidance != _|_ {1}, if requirements.controls != _|_ {1}]) & >0
	}

	// a requirements item must set applicability or entries, or it selects nothing
	if requirements != _|_ {
		for k, items in requirements for i, item in items {
			_selectsSomething: "\(k)[\(i)]": len([if item.applicability != _|_ {1}, if item.entries != _|_ {1}]) & >0
		}
	}

	// every assessment plan's reference-id must be a mapping reference declared in metadata
	if adherence."assessment-plans" != _|_ {
		for i, p in adherence."assessment-plans" {
			_planReferenceDeclared: "\(i)": true & _declaredReferenceIDs[p."reference-id"]
		}
	}

	// a requirements item's reference-id must be a mapping reference declared in metadata
	if requirements != _|_ {
		for k, items in requirements for i, item in items {
			_selectionReferenceDeclared: "\(k)[\(i)]": true & _declaredReferenceIDs[item."reference-id"]
		}
	}

	// the reference-id a control justification implements, mitigates or accepts must be a mapping reference declared in metadata
	if requirements != _|_ {
		for k, items in requirements for i, item in items {
			if item.justification != _|_ {
				for f, m in item.justification if f == "implements" || f == "mitigates" {
					_justificationReferenceDeclared: "\(k)[\(i)].justification.\(f)": true & _declaredReferenceIDs[m."reference-id"]
				}
			}
			if item.entries != _|_ for e, entry in item.entries if entry.justification != _|_ {
				for f, m in entry.justification if f == "implements" || f == "mitigates" {
					_justificationReferenceDeclared: "\(k)[\(i)].entries[\(e)].justification.\(f)": true & _declaredReferenceIDs[m."reference-id"]
				}
			}

			// a guidance exclusion has no justification, only text, so it is skipped
			if item.exclusions != _|_ for e, exclusion in item.exclusions if exclusion.justification != _|_ {
				for f, m in exclusion.justification if f == "implements" || f == "accepts" {
					_justificationReferenceDeclared: "\(k)[\(i)].exclusions[\(e)].justification.\(f)": true & _declaredReferenceIDs[m."reference-id"]
				}
			}
		}
	}

	// The reference-ids of the guidance catalogs requirements.guidance selects: the obligations a control selection may implement.
	_selectedGuidanceIDs: {if requirements != _|_ for k, items in requirements if k == "guidance" for g in items {(g."reference-id"): true}}

	// a guidance selection's binding source names a mapping reference declared in metadata
	if requirements != _|_ {
		for k, items in requirements if k == "guidance" for i, g in items {
			if g.binding != _|_ for f, src in g.binding if f == "source" {
				_bindingSourceDeclared: "guidance[\(i)]": true & _declaredReferenceIDs[src."reference-id"]
			}
		}
	}

	// a control selection's implements names a guidance catalog selected in requirements.guidance, since guidance is the
	// obligation; only the reference-id is checked here, and whether the entry is in that catalog's resolved guidance selection is a tool rule
	if requirements != _|_ {
		for k, items in requirements if k == "controls" for i, item in items {
			if item.justification != _|_ {
				for f, m in item.justification if f == "implements" {
					_implementsGuidanceSelected: "controls[\(i)]": true & _selectedGuidanceIDs[m."reference-id"]
				}
			}
			if item.entries != _|_ for e, entry in item.entries if entry.justification != _|_ {
				for f, m in entry.justification if f == "implements" {
					_implementsGuidanceSelected: "controls[\(i)].entries[\(e)]": true & _selectedGuidanceIDs[m."reference-id"]
				}
			}
			if item.exclusions != _|_ for e, exclusion in item.exclusions {
				for f, m in exclusion.justification if f == "implements" {
					_implementsGuidanceSelected: "controls[\(i)].exclusions[\(e)]": true & _selectedGuidanceIDs[m."reference-id"]
				}
			}
		}
	}

	// a selection's justification never sets accepts, since only an exclusion relies on a register acceptance
	if requirements != _|_ {
		for k, items in requirements for i, item in items {
			if item.justification != _|_ {
				_acceptsOnExclusionOnly: "\(k)[\(i)]": len([for f, _ in item.justification if f == "accepts" {1}]) & 0
			}
			if item.entries != _|_ for e, entry in item.entries if entry.justification != _|_ {
				_acceptsOnExclusionOnly: "\(k)[\(i)].entries[\(e)]": len([for f, _ in entry.justification if f == "accepts" {1}]) & 0
			}
		}
	}

	// an exclusion's justification never sets mitigates, since mitigates names a mitigation the selection carries and
	// an excluded entry carries none; an exclusion names the register acceptance it relies on in accepts
	if requirements != _|_ {
		for k, items in requirements for i, item in items {
			if item.exclusions != _|_ for e, exclusion in item.exclusions if exclusion.justification != _|_ {
				_exclusionNamesNoMitigation: "\(k)[\(i)].exclusions[\(e)]": len([for f, _ in exclusion.justification if f == "mitigates" {1}]) & 0
			}
		}
	}

	// a selection's justification, on an item or an entry, names what the selection implements or mitigates; an
	// exclusion's justification may give text alone, since its reason may be the catalog's own (such as a level's description)
	if requirements != _|_ {
		for k, items in requirements for i, item in items {
			if item.justification != _|_ {
				_justificationNamesSomething: "\(k)[\(i)]": len([for f, _ in item.justification if f == "implements" || f == "mitigates" {1}]) & >0
			}
			if item.entries != _|_ for e, entry in item.entries if entry.justification != _|_ {
				_justificationNamesSomething: "\(k)[\(i)].entries[\(e)]": len([for f, _ in entry.justification if f == "implements" || f == "mitigates" {1}]) & >0
			}
		}
	}

	// every scope asset's asset class names a RiskCatalog declared in metadata.mapping-references; whether the class exists there is a tool rule
	for dk, assets in scope if dk == "assets" for i, a in assets {
		_scopeAssetReferenceDeclared: "\(i)": true & _declaredReferenceIDs[a."asset-class"."reference-id"]
	}

	// The applicability groups the scope assets carry: the applicability decisions a requirements level applies by.
	// Whether an exclusion in scope.out removes every resource of an asset is a tool rule, so exclusions do not change this set.
	_scopeApplicability: {for dk, assets in scope if dk == "assets" for a in assets if a.applicability != _|_ for l in a.applicability {(l): true}}

	// when the scope names assets, every applicability level a requirements item selects must be one some scope asset carries
	for dk, _ in scope if dk == "assets" if requirements != _|_ {
		for k, items in requirements for i, item in items if item.applicability != _|_ for j, level in item.applicability {
			_levelCarriedByAsset: "\(k)[\(i)].applicability[\(j)]": true & _scopeApplicability[level]
		}
	}

	// every residual's treatment names a RiskCatalog declared in metadata.mapping-references; whether the treatment exists in that register and is a mitigation or acceptance is a tool rule
	if residuals != _|_ {
		for i, r in residuals {
			_residualReferenceDeclared: "\(i)": true & _declaredReferenceIDs[r.treatment."reference-id"]
		}
	}

	// a Policy states one residual per register treatment
	if residuals != _|_ {
		_uniqueResidualTreatment: {for i, r in residuals {"\(r.treatment."reference-id")/\(r.treatment."entry-id")": "residuals[\(i)]"}}
	}

	// a residual's accepted-by is a role declared in stakeholders.roles; that a party holding it is one the register assigns to the risk's accountable owner is a tool rule, since it needs the register
	if residuals != _|_ {
		let _residualRoleIds = [for r in stakeholders.roles {r.id}]
		for i, r in residuals {
			_residualAcceptorDeclared: "\(i)": _residualRoleIds & list.Contains(r."accepted-by")
		}
	}

	// the acceptance criteria an assessment plan measures name a RiskCatalog declared in metadata.mapping-references; whether the criterion exists there is a tool rule
	if adherence."assessment-plans" != _|_ {
		for i, p in adherence."assessment-plans" if p.criteria != _|_ for j, c in p.criteria {
			_planCriteriaReferenceDeclared: "\(i)_\(j)": true & _declaredReferenceIDs[c."reference-id"]
		}
	}

	// every role named in a RACI slot must be declared in stakeholders.roles, and every accountable role must have an assignment
	if len(stakeholders.roles) > 0 {
		let _validRoleIds = [for r in stakeholders.roles {r.id}]
		let _assignedRoleIds = [for a in stakeholders.assignments {a."role-id"}]

		for j, roleId in contacts.responsible {
			_policyRoleValidationResp: "\(j)": _validRoleIds & list.Contains(roleId)
		}
		for j, roleId in contacts.accountable {
			_policyRoleValidationAcct: "\(j)":    _validRoleIds & list.Contains(roleId)
			_policyAccountableValidation: "\(j)": _assignedRoleIds & list.Contains(roleId)
		}
		if contacts.consulted != _|_ {
			for j, roleId in contacts.consulted {
				_policyRoleValidationCons: "\(j)": _validRoleIds & list.Contains(roleId)
			}
		}
		if contacts.informed != _|_ {
			for j, roleId in contacts.informed {
				_policyRoleValidationInfo: "\(j)": _validRoleIds & list.Contains(roleId)
			}
		}
	}
}

// Scope says what is governed: the assets. It supplies facts about the governed assets and never selects requirements.
// A Policy and a RiskCatalog share it. In a Policy, a scope asset's asset class is from a RiskCatalog the Policy
// references; in a RiskCatalog, the scope lists the assets the register assesses, and each asset's class is one of
// the catalog's own, named with the catalog's own id as reference-id, or, in a register that extends another, the
// parent's. A scope asset's applicability is read only in a Policy, where it is the applicability decision; a
// register does not read it.
#Scope: {
	// assets are the governed assets: resources selected as instances of an asset class, with the applicability groups they carry
	assets?: [#ScopeAsset, ...#ScopeAsset]

	// out carves resources out of the in-scope assets, each with the reason. Which assets an exclusion overlaps is
	// decided by a tool against the real resources, so an exclusion names no asset.
	out?: [#ScopeExclusion, ...#ScopeExclusion]

	// The checks below are skipped when assets fails its own validation, so an invalid asset reports only its own error.
	if assets != _|_ {
		// scope asset ids are unique, so an asset can be named within the scope
		_scopeAssetIdsUnique: {for i, a in assets {(a.id): "assets[\(i)]"}}

		// a scope asset's selector must set at least one field
		for i, a in assets {
			_resourceSelectorValidation: "assets[\(i)]": len([if a.resources.uris != _|_ {1}, if a.resources.ids != _|_ {1}, if a.resources.environments != _|_ {1}]) & >0
		}
	}

	// a scope exclusion's selector must set at least one field
	if out != _|_ {
		for i, x in out {
			_resourceSelectorValidation: "out[\(i)]": len([if x.resources.uris != _|_ {1}, if x.resources.ids != _|_ {1}, if x.resources.environments != _|_ {1}]) & >0
		}
	}
}

// ScopeExclusion carves resources out of the in-scope assets and says why.
#ScopeExclusion: {
	// resources selects the resources taken out of scope; a resource matches when it matches every field set here
	resources: #ResourceSelector

	// reason states why the resources are out of scope
	reason: string
}

// ScopeAsset is one governed asset: the real resources a selector picks, as instances of one asset class,
// with the applicability groups they carry. Facts about the asset, such as its dimensions and data
// classification, belong to its asset class in the register.
#ScopeAsset: {
	// id names this asset within the scope
	id: string

	// asset-class names the asset class the selected resources are instances of; the capabilities exposing the asset come from that class
	"asset-class": #EntryMapping @go(AssetClass)

	// resources selects the real resources; a resource matches when it matches every field set here
	resources: #ResourceSelector

	// applicability lists the ids of the applicability groups this asset carries: the applicability decision. A requirements level applies because an in-scope asset carries it.
	// The ids are bare, with no catalog namespace, so one matches a level of that id in any catalog requirements selects from.
	applicability?: [string, ...string] @go(Applicability)
}

// ResourceSelector matches resources by fields they already carry. Each list is a set of patterns, and a field matches when any pattern in its list matches.
#ResourceSelector: {
	// uris are patterns on the resource uri, such as https://github.com/ossf/*; * matches any run of characters including /
	uris?: [string, ...string]

	// ids are patterns on the resource id
	ids?: [string, ...string]

	// environments are exact environment names
	environments?: [string, ...string]
}

// Requirements is the Policy's requirement set: the obligations it adopts and the controls it selects. A Policy that
// extends this one inherits it. These are not Layer 2 assessment requirements.
#Requirements: {
	// guidance selects obligations from guidance catalogs. Each selection says why it binds here, and
	// a control selection's implements names one of these catalogs. A Policy that only mandates guidance selects
	// guidelines here and no controls.
	guidance?: [#GuidanceSelection, ...#GuidanceSelection]

	// controls selects from control catalogs
	controls?: [#ControlSelection, ...#ControlSelection]
}

// GuidanceSelection selects obligations from one guidance catalog. Entries, applicability and exclusions combine as in
// #ControlSelection. It has no weight and no justification: guidance implements nothing, it is what controls implement.
#GuidanceSelection: {
	// reference-id names the adopted guidance catalog in this artifact's mapping-references
	"reference-id": string @go(ReferenceId)

	// applicability selects the applicability groups to adopt from the catalog. Each id must match
	// a group the catalog declares. A guideline is in play when any of its applicability ids is
	// selected.
	applicability?: [string, ...string] @go(Applicability)

	// entries names the candidate guidelines; when omitted, every guideline of the catalog is a candidate
	entries?: [#GuidanceEntry, ...#GuidanceEntry]

	// exclusions remove guidelines last, after entries and applicability have selected
	exclusions?: [#GuidanceExclusion, ...#GuidanceExclusion]

	// Constraints allow policy authors to define ad hoc minimum requirements (e.g., "review at least annually").
	constraints?: [#Constraint, ...#Constraint]

	// binding says why this obligation applies here: a law, a contract (including one that flows a duty down), an
	// organizational mandate such as a charter, or a voluntary adoption
	binding!: #Binding
}

// GuidanceEntry names one guideline of the catalog.
#GuidanceEntry: {
	"entry-id": string @go(EntryId)
}

// GuidanceExclusion removes one guideline of the catalog and says why. A guideline implements and mitigates
// nothing, so the reason is text alone.
#GuidanceExclusion: {
	"entry-id": string @go(EntryId)

	// text states why the guideline does not apply here
	text: string
}

// Binding says why an obligation applies to this Policy's scope.
#Binding: {
	// mode is what makes the obligation bind
	mode: #BindingMode

	// source cites the law, contract clause or other instrument that imposes the obligation
	source?: #EntryMapping

	// text states why the obligation applies here
	text: string
}

// BindingMode is what makes an obligation bind.
#BindingMode:
	// a law or regulation imposes it
	"Legal" |
	// a contract imposes it, including one that flows a duty down
	"Contractual" |
	// the organization's own mandate imposes it, such as a charter or an internal policy
	"Organizational" |
	// the organization adopts it by choice, with nothing imposing it
	"Voluntary" @go(-)

// ControlSelection selects from one control catalog. Several items may name the same
// catalog: entries, applicability and exclusions intersect within one item, results are united
// across items, and exclusions of any item for a catalog apply to all.
#ControlSelection: {
	// reference-id names the adopted catalog in this artifact's mapping-references
	"reference-id": string @go(ReferenceId)

	// applicability selects the applicability groups to adopt from the catalog. Each id must match
	// a group the catalog declares. A requirement is in play when any of its applicability ids is
	// selected.
	applicability?: [string, ...string] @go(Applicability)

	// entries names the candidate entries; when omitted, every entry of the catalog is a candidate
	entries?: [#ControlEntry, ...#ControlEntry]

	// exclusions remove entries last, after entries and applicability have selected
	exclusions?: [#ControlExclusion, ...#ControlExclusion]

	// constraints allow policy authors to define ad hoc minimum requirements (e.g., "review at least annually")
	constraints?: [#Constraint, ...#Constraint]

	// weight is how much this requirement matters in this Policy's scope; an entry's weight overrides its item's; a requirement reached by several items takes the highest
	weight?: #Weight

	// justification explains why this item selects what it does; it covers every entry the item selects
	justification?: #ControlJustification
}

// ControlEntry names one entry of the catalog, with an optional reason for selecting it.
#ControlEntry: {
	"entry-id": string @go(EntryId)

	// weight is how much this requirement matters in this Policy's scope; an entry's weight overrides its item's; a requirement reached by several items takes the highest
	weight?: #Weight

	// justification adds to the item's: a mitigates here counts this entry toward that treatment as well
	justification?: #ControlJustification
}

// ControlExclusion removes one entry of the catalog; it always states why.
#ControlExclusion: {
	"entry-id":     string @go(EntryId)
	justification!: #ControlJustification
}

// ControlJustification states why a control selection or exclusion was made. gemaraproj/gemara#641 covers a rationale on exclusions; this widens it to selections. It is named for the control selection because #Justification already belongs to the EnforcementLog.
// A selection's justification names at least one of implements or mitigates and never sets accepts; an exclusion's
// never sets mitigates, may name the acceptance it relies on in accepts, and may give text alone.
// Facts about the governed items need no justification: a level applies because an in-scope asset carries it.
#ControlJustification: {
	// implements names the guideline the selection implements, in a guidance catalog this Policy selects in requirements.guidance
	implements?: #EntryMapping

	// mitigates names a mitigated treatment in a RiskCatalog this Policy references, whose controls this selection is;
	// an exclusion never sets it
	mitigates?: #EntryMapping

	// accepts names, on an exclusion only, the accepted treatment in a RiskCatalog this Policy references that the
	// exclusion relies on: a planned acceptance, not an exception
	accepts?: #EntryMapping

	// text states the reason
	text: string
}

// ImplementationPlan defines when and how the policy becomes active.
#ImplementationPlan: {
	"notification-process"?: string                 @go(NotificationProcess)
	"evaluation-timeline":   #ImplementationDetails @go(EvaluationTimeline)
	"enforcement-timeline":  #ImplementationDetails @go(EnforcementTimeline)
}

// ImplementationDetails specifies the timeline for policy implementation.
#ImplementationDetails: {
	start: #Datetime
	end?:  #Datetime
	notes: string
}

// Adherence defines evaluation methods, assessment plans, enforcement methods, retention obligations, and non-compliance notifications.
#Adherence: {
	"evaluation-methods"?: [#AcceptedMethod & {type: #EvaluationMethodType}, ...#AcceptedMethod & {type: #EvaluationMethodType}] @go(EvaluationMethods)
	"assessment-plans"?: [#AssessmentPlan, ...#AssessmentPlan] @go(AssessmentPlans)
	"enforcement-methods"?: [#AcceptedMethod & {type: #EnforcementMethodType}, ...#AcceptedMethod & {type: #EnforcementMethodType}] @go(EnforcementMethods)

	// retention-anchors declares the events, other than collected-at, from which retention obligations measure their duration
	RA="retention-anchors"?: [#RetentionAnchor, ...#RetentionAnchor] @go(RetentionAnchors)

	// retention-obligations lists the preservation and disposal requirements this policy adopts from external records schedules
	RO="retention-obligations"?: [#RetentionObligation, ...#RetentionObligation] @go(RetentionObligations)

	"non-compliance"?: string @go(NonCompliance)

	// retention anchor ids must be unique, and none may redeclare collected-at
	if RA != _|_ {
		// collected-at is pre-seeded so that a declaration shadowing it collides like a duplicate id
		_uniqueRetentionAnchorIds: {(#CollectedAtAnchor): #CollectedAtAnchor, for i, a in RA {(a.id): "retention-anchors[\(i)]"}}
	}

	// retention obligation ids must be unique, each obligation's anchor must be collected-at or a declared retention anchor, and an obligation measured from collected-at must state a duration
	if RO != _|_ {
		_uniqueRetentionObligationIds: {for i, o in RO {(o.id): "retention-obligations[\(i)]"}}

		let _declaredAnchors = [if RA != _|_ for a in RA {a.id}]
		let _validAnchorIds = list.Concat([[#CollectedAtAnchor], _declaredAnchors])

		// Unify the valid anchor list with a list.Contains constraint to require each obligation to measure from collected-at or a declared anchor
		for i, o in RO {
			_anchorValidation: "\(i)": _validAnchorIds & list.Contains(o.anchor)

			// An obligation measured from collected-at must state its period; only a declared
			// anchor may stand without one, meaning the obligation runs to the anchor itself
			if o.anchor == #CollectedAtAnchor if o.duration == _|_ {
				_collectedAtWithoutDuration: "\(o.id)": error("retention obligation \(o.id) is measured from collected-at and must state a duration")
			}
		}
	}
}

// AssessmentPlan defines how a specific assessment requirement is evaluated.
#AssessmentPlan: {
	id: string

	// reference-id names the adopted catalog in this artifact's mapping-references
	"reference-id": string @go(ReferenceId)

	// entry-id names the requirement in that catalog this plan evaluates: an assessment requirement, or a
	// guideline, checked by a manual or attestation method
	"entry-id": string @go(EntryId)
	frequency:  string

	// criteria are the register acceptance criteria this plan measures
	criteria?: [#EntryMapping, ...#EntryMapping]
	"evaluation-methods": [#AcceptedMethod & {type: #EvaluationMethodType}, ...#AcceptedMethod & {type: #EvaluationMethodType}] @go(EvaluationMethods)
	"evidence-requirements"?: string @go(EvidenceRequirements)
	parameters?: [#Parameter, ...#Parameter]
}

// AcceptedMethod defines a method for evaluation or enforcement.
#AcceptedMethod: {
	id:           string
	type:         #MethodType
	mode:         #ModeType
	required:     *false | bool @gemara(default=false)
	description?: string
	executor?:    #Actor
}

#ModeType:              "Manual" | "Automated"                           @go(-)
#MethodType:            "Behavioral" | "Intent" | "Remediation" | "Gate" @go(-)
#EvaluationMethodType:  "Intent" | "Behavioral"                          @go(-)
#EnforcementMethodType: "Gate" | "Remediation"                           @go(-)

// Parameter defines a configurable parameter for assessment or enforcement activities.
#Parameter: {
	id:          string
	label:       string
	description: string
	"accepted-values"?: [string, ...string] @go(AcceptedValues)

	// value is the parameter's value, such as a configured setting or a measured score, which a register acceptance criterion bounds
	value?: number | string
}

// Constraint defines a prescriptive requirement that applies to a specific guidance or control.
#Constraint: {
	// Unique ID for this constraint to enable Layer 5/6 tracking
	id: string
	// Names the entry of the selected catalog that this constraint applies to
	"entry-id": string @go(EntryId)
	// The prescriptive requirement/constraint text
	text: string
}

// RetentionDuration is a records-retention period: an ISO 8601 duration limited to date
// components (e.g. P7Y, P18M, P1Y2M3W4D). Records schedules do not express retention below
// day precision, so a sub-day period such as PT1H is rejected. Because of that it is not a
// general-purpose duration, and frequency or freshness windows need a type of their own.
#RetentionDuration: =~"^P(?:\\d+Y(?:\\d+M)?(?:\\d+W)?(?:\\d+D)?|\\d+M(?:\\d+W)?(?:\\d+D)?|\\d+W(?:\\d+D)?|\\d+D)$" @go(RetentionDuration)

// CollectedAtAnchor is the retention anchor Gemara resolves from the evidence itself,
// so it is understood without a declaration and a policy may not redeclare it.
#CollectedAtAnchor: "collected-at" @go(-)

// RetentionAnchor declares an event from which a retention duration is measured.
// Policies declare the anchors they use rather than drawing on a fixed vocabulary,
// because records schedules anchor to events Gemara cannot enumerate.
#RetentionAnchor: {
	// id is referenced by a retention obligation's anchor field; it must not be collected-at
	id: string

	// title names the anchoring event at a glance
	title: string

	// description explains when the event occurs and who determines it
	description: string

	// defined-by cites the schedule or record that defines the event
	"defined-by"?: #EntryMapping @go(DefinedBy,optional=nillable)
}

// RetentionKind states whether an obligation sets a floor or a ceiling.
#RetentionKind: "minimum" | "maximum" @go(-)

// RetentionObligation is a typed preservation or disposal requirement adopted
// from an external records schedule.
#RetentionObligation: {
	// id allows evidence citations to reference this obligation
	id: string

	// kind states whether this obligation sets a floor or a ceiling
	kind: #RetentionKind

	// implements cites the entry in the external schedule that this obligation puts into
	// effect, in the sense the implements relationship has in a mapping document
	implements: #EntryMapping

	// anchor names the event from which duration is measured. collected-at is
	// resolved by Gemara from the evidence itself; any other value must match a
	// declared retention-anchors id, and duration is then advisory, with the
	// citation's effective instant being authoritative.
	anchor: #CollectedAtAnchor | string

	// duration is the period measured from the anchor. Omit it when the obligation runs to
	// the anchor itself, such as keeping records until a support period ends, rather than
	// writing a zero period. A zero period stays valid, since a ceiling of P0D from
	// collected-at means the evidence is disposed of when it is collected. An obligation
	// measured from collected-at always states a duration.
	duration?: #RetentionDuration

	// applies-to optionally narrows this obligation to specific assessment requirements
	"applies-to"?: [string, ...string] @go(AppliesTo)
}

// Weight says how much a requirement matters in a Policy's scope.
#Weight: "Low" | "Medium" | "High" | "Critical" @go(-)

// Degree says how far a finding falls short of a requirement.
#Degree: "Minor" | "Moderate" | "Major" | "Total" @go(-)

// PolicyResidual is the residual risk this Policy's controls leave for one register treatment: the target, accepted by
// the risk owner. It counts the controls this Policy ties to the treatment with mitigates, including ones already
// running, since the register's rating counts none; an inherited control counts only when this Policy ties it with its
// own mitigates.
// Whether it is within tolerance is derived, not stated: its severity is at most the max-severity of the
// risk's category in the register, a tool rule.
#PolicyResidual: {
	// treatment names a mitigated or accepted treatment in a RiskCatalog this Policy references
	treatment: #EntryMapping

	// severity is the target residual level of risk after the treatment
	severity: #Severity

	// likelihood is how likely the residual is to be realized
	likelihood?: #Likelihood

	// rationale explains how the target was judged
	rationale: string

	// accepted-by is the stakeholder role that accepted this residual; that its holder is the register risk's accountable
	// owner is a tool rule
	"accepted-by": string @go(AcceptedBy)

	// accepted is when the residual was accepted
	accepted: #Datetime

	// evidence links the artifacts the residual was judged from
	evidence?: [#ArtifactMapping, ...#ArtifactMapping]
}
