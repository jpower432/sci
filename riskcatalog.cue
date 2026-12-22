// SPDX-License-Identifier: Apache-2.0

// Schema lifecycle: experimental | stable | deprecated
@gemara(status="experimental")
package gemara

import "list"

@go(gemara)

// A RiskCatalog is the risk register for a scope: the output of a risk assessment. It takes the threat
// model (threats, vectors) and the attack surface (capabilities, the asset classes worth protecting, and
// the capabilities each class relies on), and records the risks found, their inherent ratings (before any
// control), and the treatment decided for each. The Policies whose controls carry a treatment select all
// those controls, those already running as well as new ones, and state the residual they leave, which the
// risk owner accepts. An organization-level catalog may hold only the context — classifications, asset
// classes, risk categories and risk criteria — which scoped catalogs extend and rate against.
#RiskCatalog: {
	#Catalog
	metadata: type: "RiskCatalog"

	// groups narrows the base groups to risk categories with appetite and a severity tolerance
	groups?: [#RiskCategory, ...#RiskCategory]

	// scope lists the assets this assessment covers, each an instance of one of this catalog's asset classes or its parent's; required when risks are rated
	scope?: #Scope

	// classifications is the organization's data classification scheme
	classifications?: [#Classification, ...#Classification] @go(Classifications)

	// asset-classes lists classes of primary asset, not inventory items
	AC="asset-classes"?: [#AssetClass, ...#AssetClass] @go(AssetClasses)

	// risk-criteria make the organization's risk criteria checkable
	"risk-criteria"?: #RiskCriteria @go(RiskCriteria)

	// risks is a list of risks defined by this catalog
	risks?: [#Risk, ...#Risk] @go(Risks)

	// treatments records the treatment decided for each risk: mitigated, accepted, shared or avoided
	treatments?: #Treatments @go(Treatments,optional=nillable)

	// stakeholders defines the parties, roles, and standing role assignments for this catalog
	stakeholders?: #Stakeholders @go(Stakeholders,optional=nillable)

	// extends names the one RiskCatalog this register builds on. The child inherits the parent's context
	// (classifications, asset classes, risk categories and risk criteria), never its risks or treatments, and
	// may not redeclare a parent's id, a tool rule since it needs the parent. A register extends one parent, so
	// the list #Catalog declares holds exactly one element here. It is restated from the embedded #Catalog
	// (collections.cue) because a guard in this definition cannot name an embedded field, and the projection
	// drops a struct alias.
	extends?: [...#ArtifactMapping] @go(Extends)

	// a register extends one parent; the list type cannot be narrowed here because the JSON Schema generator
	// rejects the maxItems a one-element list exports
	if extends != _|_ {
		_singleParent: len(extends) & 1
	}

	// classification ids must be unique
	if classifications != _|_ {
		_uniqueClassificationIds: {for i, c in classifications {(c.id): i}}
	}

	// asset class ids must be unique
	if AC != _|_ {
		_uniqueAssetClassIds: {for i, a in AC {(a.id): i}}
	}

	// The catalog's own classifications, keyed as a reference names them: the catalog's id, then the entry id.
	_ownClassificationKeys: {if classifications != _|_ for c in classifications {"\(metadata.id)/\(c.id)": true}}

	// The catalog's own asset classes, keyed the same way.
	_ownAssetClassKeys: {if AC != _|_ for a in AC {"\(metadata.id)/\(a.id)": true}}

	// The catalog's own risk categories, keyed the same way.
	_ownGroupKeys: {if groups != _|_ for g in groups {"\(metadata.id)/\(g.id)": true}}

	// The catalog this one extends: the only other register a reference may name.
	_parentIds: {if extends != _|_ for e in extends {(e."reference-id"): true}}

	// A reference that can reach a parent names its register. One that names this catalog must name an entry this
	// catalog declares, checked whether or not it extends another (…Declared). Any other must name the catalog
	// this one extends (…Parent); whether the parent declares the entry is a tool rule, since it needs the parent.
	// The checks below apply this to an asset class's classification, a risk's group and asset classes, and a
	// scope asset's asset class.

	// an asset class's classification names a classification this catalog declares, or the catalog this one extends
	if AC != _|_ {
		for i, a in AC if a.classification != _|_ {
			if a.classification."reference-id" == metadata.id {
				_assetClassificationDeclared: "\(i)": true & _ownClassificationKeys["\(a.classification."reference-id")/\(a.classification."entry-id")"]
			}
			if a.classification."reference-id" != metadata.id {
				_assetClassificationParent: "\(i)": true & _parentIds[a.classification."reference-id"]
			}
		}
	}

	// a risk's group names a risk category this catalog declares, or the catalog this one extends; so does each of its asset classes, naming an asset class
	if risks != _|_ {
		for i, r in risks {
			if r.group."reference-id" == metadata.id {
				_riskGroupDeclared: "\(i)": true & _ownGroupKeys["\(r.group."reference-id")/\(r.group."entry-id")"]
			}
			if r.group."reference-id" != metadata.id {
				_riskGroupParent: "\(i)": true & _parentIds[r.group."reference-id"]
			}
		}
		for i, r in risks if r["asset-classes"] != _|_ for j, c in r["asset-classes"] {
			if c."reference-id" == metadata.id {
				_riskAssetClassDeclared: "\(i)_\(j)": true & _ownAssetClassKeys["\(c."reference-id")/\(c."entry-id")"]
			}
			if c."reference-id" != metadata.id {
				_riskAssetClassParent: "\(i)_\(j)": true & _parentIds[c."reference-id"]
			}
		}
	}

	// each scope asset's asset class names an asset class this catalog declares, or the catalog this one extends
	if scope != _|_ {
		if scope.assets != _|_ for i, a in scope.assets {
			if a."asset-class"."reference-id" == metadata.id {
				_scopeAssetClassDeclared: "assets[\(i)]": true & _ownAssetClassKeys["\(a."asset-class"."reference-id")/\(a."asset-class"."entry-id")"]
			}
			if a."asset-class"."reference-id" != metadata.id {
				_scopeAssetClassParent: "assets[\(i)]": true & _parentIds[a."asset-class"."reference-id"]
			}
		}
	}

	// in a catalog that extends nothing, an asset class's sensitivity values must be declared classification ids; whether they include the class's own classification is a tool rule; a catalog that extends another may use that catalog's levels, which are bare ids here, so that check is a tool rule
	if extends == _|_ {
		if AC != _|_ {
			let _sensitivityClassificationIds = [if classifications != _|_ for c in classifications {c.id}]
			for i, a in AC if a.dimensions != _|_ if a.dimensions.sensitivity != _|_ for j, level in a.dimensions.sensitivity {
				_assetSensitivityValidation: "\(i)_\(j)": _sensitivityClassificationIds & list.Contains(level)
			}
		}
	}

	// The order of the impact scale, so a check can compare two #Impact values.
	_impactRank: {Low: 0, Medium: 1, High: 2, Critical: 3}

	// The baseline impact of each classification this catalog declares, by classification id.
	_ownClassificationBaselines: {if classifications != _|_ for c in classifications {(c.id): c."baseline-impact"}}

	// an asset class's baseline-impact raises its classification's baseline and never lowers it: for each kind of
	// harm both set, the class's impact is at least the classification's. Checked when the classification is this
	// catalog's own; against a parent's classification it is a tool rule
	if AC != _|_ {
		for i, a in AC if a.classification != _|_ if a."baseline-impact" != _|_ if a.classification."reference-id" == metadata.id {
			let _base = _ownClassificationBaselines[a.classification."entry-id"]
			if _base != _|_ for k, v in a."baseline-impact" if _base[k] != _|_ {
				_baselineNotLowered: "\(i).\(k)": _impactRank[v] & >=_impactRank[_base[k]]
			}
		}
	}

	// the scope's high-water mark is a tool rule: per kind of harm, the highest criticality among the scope's
	// asset classes (FIPS 199 §3), which a tool computes from the scope's assets

	// when an asset class names an owner, stakeholders is required and the owner roles must be declared in stakeholders.roles, as for risk owners
	if AC != _|_ {
		for i, a in AC if a.owner != _|_ {
			stakeholders: #Stakeholders
		}
		if stakeholders != _|_ {
			let _validRoleIds = [for r in stakeholders.roles {r.id}]
			for i, a in AC if a.owner != _|_ {
				for j, roleId in a.owner.responsible {
					_assetOwnerValidationResp: "\(i)_\(j)": _validRoleIds & list.Contains(roleId)
				}
				for j, roleId in a.owner.accountable {
					_assetOwnerValidationAcct: "\(i)_\(j)": _validRoleIds & list.Contains(roleId)
				}
			}
		}
	}

	// when risks are listed, scope is required, risk ids must be unique, no two risks may share a rank, and any risk owner roles must be declared in stakeholders.roles
	if risks != _|_ {
		scope!: #Scope
		_uniqueRiskIds: {for i, r in risks {(r.id): "risks[\(i)]"}}
		// Each distinct rank value may appear at most once among risks that set rank (partial ranking allowed).
		// Keys are stringified ranks because CUE struct labels cannot be raw integers.
		_uniqueRiskRanks: {for i, r in risks if r.rank != _|_ {"\(r.rank)": "risks[\(i)]"}}

		for i, r in risks if r.owner != _|_ {
			stakeholders: #Stakeholders
		}

		if stakeholders != _|_ {
			let _validRoleIds = [for r in stakeholders.roles {r.id}]

			for i, r in risks if r.owner != _|_ {
				for j, roleId in r.owner.responsible {
					_riskOwnerValidationResp: "\(i)_\(j)": _validRoleIds & list.Contains(roleId)
				}
				for j, roleId in r.owner.accountable {
					_riskOwnerValidationAcct: "\(i)_\(j)": _validRoleIds & list.Contains(roleId)
				}
				if r.owner.consulted != _|_ {
					for j, roleId in r.owner.consulted {
						_riskOwnerValidationCons: "\(i)_\(j)": _validRoleIds & list.Contains(roleId)
					}
				}
				if r.owner.informed != _|_ {
					for j, roleId in r.owner.informed {
						_riskOwnerValidationInfo: "\(i)_\(j)": _validRoleIds & list.Contains(roleId)
					}
				}
			}
		}
	}

	// treatment ids must be unique across mitigated, accepted, shared and avoided, since a Policy names a treatment by id alone
	if treatments != _|_ {
		_uniqueTreatmentIds: {
			if treatments.mitigated != _|_ for i, m in treatments.mitigated {(m.id): "mitigated[\(i)]"}
			if treatments.accepted != _|_ for i, a in treatments.accepted {(a.id): "accepted[\(i)]"}
			if treatments.shared != _|_ for i, t in treatments.shared {(t.id): "shared[\(i)]"}
			if treatments.avoided != _|_ for i, v in treatments.avoided {(v.id): "avoided[\(i)]"}
		}
	}

	// every treatment names a risk in this catalog's risks, since a child register inherits no risks; this holds whether or not the catalog extends another
	if treatments != _|_ {
		let _localRiskIds = [if risks != _|_ for r in risks {r.id}]
		if treatments.mitigated != _|_ for i, m in treatments.mitigated {
			_treatmentRiskDeclared: "mitigated[\(i)]": _localRiskIds & list.Contains(m.risk)
		}
		if treatments.accepted != _|_ for i, a in treatments.accepted {
			_treatmentRiskDeclared: "accepted[\(i)]": _localRiskIds & list.Contains(a.risk)
		}
		if treatments.shared != _|_ for i, t in treatments.shared {
			_treatmentRiskDeclared: "shared[\(i)]": _localRiskIds & list.Contains(t.risk)
		}
		if treatments.avoided != _|_ for i, v in treatments.avoided {
			_treatmentRiskDeclared: "avoided[\(i)]": _localRiskIds & list.Contains(v.risk)
		}
	}

	// an acceptance's target-id names a mitigated treatment of this register, since a child register inherits no treatments
	if treatments != _|_ if treatments.accepted != _|_ {
		let _mitigatedIds = [if treatments.mitigated != _|_ for m in treatments.mitigated {m.id}]
		for i, a in treatments.accepted if a."target-id" != _|_ {
			_acceptedTargetDeclared: "accepted[\(i)]": _mitigatedIds & list.Contains(a."target-id")
		}
	}

	// every acceptance criterion states a bound: at least one of min, max or values
	if treatments != _|_ if treatments.accepted != _|_ {
		for i, a in treatments.accepted if a.criteria != _|_ for j, c in a.criteria {
			_criterionHasBound: "accepted[\(i)].criteria[\(j)]": len([for f, _ in c if f == "min" || f == "max" || f == "values" {1}]) & >0
		}
	}

	// acceptance criterion ids are unique across the whole register, so a Policy plan names one criterion by the register's reference-id and the criterion id
	if treatments != _|_ if treatments.accepted != _|_ {
		_uniqueCriterionIds: {for i, a in treatments.accepted if a.criteria != _|_ for j, c in a.criteria {(c.id): "accepted[\(i)].criteria[\(j)]"}}
	}

	// an acceptance needs stakeholders, and its authority, which is required, names declared roles; that the authority is the risk's owner or above it is the organization's rule, not checked here
	if treatments != _|_ if treatments.accepted != _|_ {
		stakeholders: #Stakeholders
		let _authorityRoleIds = [for r in stakeholders.roles {r.id}]
		for i, a in treatments.accepted for j, roleId in a.authority {
			_acceptedAuthorityDeclared: "accepted[\(i)]_\(j)": _authorityRoleIds & list.Contains(roleId)
		}
	}

	// a shared risk needs stakeholders, and its party must be a declared stakeholder party
	if treatments != _|_ if treatments.shared != _|_ {
		stakeholders: #Stakeholders
		let _partyIds = [for p in stakeholders.parties {p.id}]
		for i, t in treatments.shared {
			_sharedPartyDeclared: "shared[\(i)]": _partyIds & list.Contains(t.party)
		}
	}
}

// Classification is one level of a data classification scheme, with the
// baseline impact of harm to anything classified at that level.
#Classification: {
	id:                string
	title:             string
	description:       string
	"baseline-impact": #BaselineImpact @go(BaselineImpact)
}

// BaselineImpact rates the impact of each kind of harm before any context is known.
#BaselineImpact: {
	confidentiality?: #Impact
	integrity?:       #Impact
	availability?:    #Impact
}

// Impact is the consequence of a risk scenario if it happens, on its own scale.
// It is not a level of risk: #Severity combines impact with likelihood.
#Impact:
	// minor consequence if realized; manageable within normal operations
	"Low" |
	// moderate consequence if realized; may impair specific functions or objectives
	"Medium" |
	// severe consequence if realized; likely to disrupt core operations or objectives
	"High" |
	// extreme consequence if realized; threatens organizational viability or mission
	"Critical" @go(-)

// Harm is the security property a risk scenario harms.
#Harm: "Confidentiality" | "Integrity" | "Availability" @go(-)

// Likelihood is how likely a risk scenario is to happen, on its own scale.
#Likelihood: "Unlikely" | "Possible" | "Likely" | "Probable" @go(-)

// Reach describes who a harm reaches and whether it can be undone.
#Reach: {
	audience?:    "Internal" | "Known Recipient" | "Public"
	containment?: "Contained" | "Recoverable" | "Uncontained"
}

// AssetClass is a class of primary asset (information or a business process): a
// shape that many instances share. Instances appear later as evaluated resources
// that a policy's scope assigns to the class.
#AssetClass: {
	id:          string
	title:       string
	description: string

	// classification names a classification level, in this register or the one it extends
	classification?: #EntryMapping

	// baseline-impact raises the classification's baseline for this class, per kind of
	// harm, and is never lower than it; together with the classification it is the
	// class's criticality
	"baseline-impact"?: #BaselineImpact @go(BaselineImpact)

	// owner names the roles that own this asset class
	owner?: #RACI

	// dimensions categorize this class of asset: its technologies, regions, data classifications and users
	dimensions?: #Dimensions

	// capabilities are the Layer 2 capabilities this class relies on: its
	// supporting assets, and the routes threats reach it by. These links are the
	// attack surface: which capabilities reach this class.
	capabilities?: [#MultiEntryMapping, ...#MultiEntryMapping]
}

// Dimensions categorize an asset class; they never select requirements.
#Dimensions: {
	// technologies is an optional list of technology categories or services
	technologies?: [string, ...string]
	// geopolitical is an optional list of geopolitical regions
	geopolitical?: [string, ...string]
	// sensitivity is an optional list of data classification levels, as ids from the register's classification scheme
	sensitivity?: [string, ...string]
	// users is an optional list of user roles
	users?: [string, ...string]
	groups?: [string, ...string]
}

// RiskCriteria hold the numeric values of the organization's scales, the matrix
// that combines impact and likelihood into a level of risk, and the mappings that
// carry external scores onto #Severity. Recorded, not applied.
#RiskCriteria: {
	version: string

	// scales give each shared level a numeric value, so a method can compute
	// with the ratings Gemara records. The level names stay the shared ones.
	scales?: {
		impact: [#ImpactValue, ...#ImpactValue]
		likelihood: [#LikelihoodValue, ...#LikelihoodValue]
	}

	// matrix maps impact × likelihood onto #Severity, so a risk's `method`
	// can point at it and a tool can check a rating against it
	matrix?: [#MatrixCell, ...#MatrixCell]

	// score-mappings carry a named external scale, such as CVSS, onto
	// #Severity, recorded once instead of per tool
	"score-mappings"?: [#ScoreMapping, ...#ScoreMapping] @go(ScoreMappings)
}

// ImpactValue gives one impact level its numeric value.
#ImpactValue: {
	level: #Impact
	value: number
}

// LikelihoodValue gives one likelihood level its numeric value.
#LikelihoodValue: {
	level: #Likelihood
	value: number
}

// MatrixCell maps one impact and likelihood pair onto a severity.
#MatrixCell: {
	impact:     #Impact
	likelihood: #Likelihood
	severity:   #Severity
}

// ScoreMapping carries one named external scale onto #Severity.
#ScoreMapping: {
	id:          string
	description: string
	ranges: [#ScoreRange, ...#ScoreRange]
}

// ScoreRange maps a span of external scores onto a severity.
#ScoreRange: {
	min?:     number
	max?:     number
	severity: #Severity
}

// RiskCategory describes a grouping of risks, the organization's appetite for them, and its tolerance
#RiskCategory: {
	#Group

	// appetite is the organization's attitude to risk of this category: how much it is willing to pursue or keep.
	// max-severity is the tolerance that bounds it.
	appetite?: #RiskAppetite @go(Appetite)

	// max-severity is the risk tolerance: the highest severity the organization will accept within this
	// category, on the ordinal #Severity scale. A quantitative score reaches it through risk-criteria
	// score-mappings. A residual is within tolerance when its severity is at most this, a tool rule.
	"max-severity"?: #Severity @go(MaxSeverity) @yaml("max-severity,omitempty")
}

// Severity defines the level of risk: impact combined with likelihood
#Severity:
	// acceptable with routine management
	"Low" |
	// requires management attention and a treatment decision
	"Medium" |
	// requires prompt treatment by senior management
	"High" |
	// requires immediate treatment; may halt the activity
	"Critical" @go(-)

// RiskAppetite defines the acceptable level of exposure for a risk category
#RiskAppetite:
	// organization is willing to accept higher cost to minimize risk
	"Minimal" |
	// organization favors caution but permits limited risk
	"Low" |
	// organization tolerates residual risk when justified by value
	"Moderate" |
	// organization is willing to operate with less restrictive controls
	"High" @go(-)

// A Risk represents the potential for negative impact resulting from one or more threats.
#Risk: {
	// id allows this risk to be referenced by other elements
	id: string

	// title describes the risk
	title: string

	// description explains the risk scenario
	description: string

	// group names the risk category this risk belongs to, in this register or the one it extends
	group: #EntryMapping @go(Group)

	// asset-classes name the asset classes this scenario harms, in this register or the one it extends
	"asset-classes"?: [#EntryMapping, ...#EntryMapping] @go(AssetClasses)

	// harm is the security property this scenario harms
	harm?: #Harm @go(Harm)

	// consequence describes the business or operational consequence, in prose
	consequence?: string @go(Consequence)

	// impact rates the consequence if the scenario happens, on the shared impact scale
	impact?: #Impact @go(Impact)

	// likelihood rates how likely the scenario is to happen
	likelihood?: #Likelihood @go(Likelihood)

	// reach describes who the harm reaches and whether it can be undone
	reach?: #Reach @go(Reach)

	// scale says how much is at stake, such as a record count
	scale?: string @go(Scale)

	// severity is the inherent level of risk for this catalog's scope, before any control: the Policy selects all the
	// controls and states the residual they leave. It is a rating of the risk, not a residual. Control results in an
	// audit never change it; it changes only through a new assessment, which an audit can prompt.
	severity?: #Severity @go(Severity)

	// method names how the ratings were combined, such as the matrix in risk-criteria
	method?: string @go(Method)

	// evidence links the artifacts the rating was made from, such as a scan,
	// a threat model, or the result of an external method
	evidence?: [#ArtifactMapping, ...#ArtifactMapping] @go(Evidence)

	// rationale explains why the ratings were chosen; where impact is below the
	// baseline of the asset class, it says why
	rationale?: string @go(Rationale)

	// a rating is all or nothing: when any of impact, likelihood or severity is set, all three and the rationale are required
	if impact != _|_ || likelihood != _|_ || severity != _|_ {
		impact!:     #Impact
		likelihood!: #Likelihood
		severity!:   #Severity
		rationale!:  string
	}

	// rank optionally orders risks for the same catalog (e.g. when several share the same severity).
	// Lower values mean higher relative importance. Omitted when the four severity levels are enough.
	// When set, each value must be unique among all risks in the catalog that specify rank.
	rank?: int @go(Rank) @yaml("rank,omitempty")

	// owner defines the RACI roles responsible for managing this risk
	owner?: #RACI @go(Owner)

	// threats link this risk to Layer 2 threats. When listed, they narrow the scenario to
	// some of the threats that reach its asset classes' capabilities; when omitted, the
	// scenario covers all of them. Whether a listed threat reaches those capabilities is a
	// tool check, since the threat and capability catalogs are separate files.
	"threats"?: [#MultiEntryMapping, ...#MultiEntryMapping] @go(Threats)
}

// Treatments records the treatment decided for each risk in this register: mitigated with controls,
// accepted, shared with another party, or avoided. A register holds one treatment decision per risk, so scopes
// that treat a risk differently use separate, scoped registers. The residual a treatment leaves is
// stated by the Policy whose controls carry it, never here.
#Treatments: {
	// mitigated lists risks treated with controls; the controls are the Policy control selections whose justification mitigates names this treatment
	mitigated?: [#MitigatedRisk, ...#MitigatedRisk]

	// accepted lists risks accepted, with the authority, limits and review that bound the acceptance.
	// An accepted risk may justify a Policy control exclusion (tailoring down).
	accepted?: [#AcceptedRisk, ...#AcceptedRisk]

	// shared lists risks shared with another party, such as an insurer or a provider
	shared?: [#SharedRisk, ...#SharedRisk]

	// avoided lists risks avoided by ending the activity or removing the asset that gives rise to them
	avoided?: [#AvoidedRisk, ...#AvoidedRisk]
}

// MitigatedRisk records the decision to treat a risk with controls.
#MitigatedRisk: {
	// id uniquely identifies this treatment among all of the register's treatments, so a Policy and an acceptance can name it
	id: string

	// risk is the id of a risk in this register's risks; a register that extends another inherits none of its risks
	risk: string

	// description says how the risk is to be mitigated, in prose
	description?: string
}

// AcceptedRisk documents a risk the organization has chosen to accept,
// optionally linking it to a mitigation when the acceptance covers what
// is left after partial mitigation.
#AcceptedRisk: {
	// id uniquely identifies this treatment among all of the register's treatments
	id: string

	// target-id optionally names the mitigated treatment whose remainder this acceptance covers; when set it must match the id of an entry in this register's treatments.mitigated
	"target-id"?: string

	// risk is the id of a risk in this register's risks
	risk: string

	// justification explains why the risk is accepted
	justification: string

	// authority lists the stakeholder role ids that accepted the risk; it is required, since an acceptance with no
	// authority says nothing about who accepted the risk
	authority: [string, ...string]

	// criteria bound what is accepted; outside them the acceptance does not apply. A Policy's
	// assessment plan names the criteria it measures, since a register never references a Policy.
	criteria?: [#AcceptanceCriterion, ...#AcceptanceCriterion]

	// review says when the acceptance is revisited
	review?: #RiskReview
}

// SharedRisk records a risk shared with another party, by insurance, contract or
// outsourcing. The risk owner stays accountable. A share has no residual of its
// own: the risk is the owner's still, and the owner's other treatments carry it.
#SharedRisk: {
	// id uniquely identifies this treatment among all of the register's treatments
	id: string

	// risk is the id of a risk in this register's risks
	risk: string

	// party is the id of a stakeholder party the risk is shared with
	party: string

	// agreement cites the contract, policy or service agreement that carries the share
	agreement?: #ArtifactMapping

	// justification explains why the risk is shared
	justification: string
}

// AvoidedRisk records the decision to avoid a risk: to end the activity or remove the asset that gives rise to it.
// That no in-scope asset still carries an asset class the risk harms is a tool rule.
#AvoidedRisk: {
	// id uniquely identifies this treatment among all of the register's treatments
	id: string

	// risk is the id of a risk in this register's risks
	risk: string

	// justification explains why the risk is avoided and how: the activity ended or the asset removed
	justification: string
}

// AcceptanceCriterion bounds an acceptance: the acceptance holds while the named parameter is within
// min and max, or is one of values. The register holds only the bound; the Policy assessment plan
// that measures it names the criterion.
#AcceptanceCriterion: {
	// id is unique across the register's acceptance criteria, so a Policy assessment plan can name it
	id: string

	// parameter names the measured quantity; that it matches a parameter id of the Policy plan naming this criterion is a tool rule
	parameter: string

	// min is the lowest accepted value, inclusive, as in #ScoreRange
	min?: number

	// max is the highest accepted value, inclusive, as in #ScoreRange; a bound that excludes a value is written as the
	// step just below it on the parameter's own scale, such as 6.9 for a CVSS score under 7.0
	max?: number

	// values is the set of accepted values, for a parameter that is not a number
	values?: [string, ...string]

	// description states the bound in prose
	description?: string
}

// RiskReview says when and how often an acceptance is revisited.
#RiskReview: {
	frequency?:     string
	"next-review"?: #Datetime @go(NextReview)
}
